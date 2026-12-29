using NodaTime;
using Omvila.Modules.Platform.Domain;
using Omvila.SharedKernel;

namespace Omvila.Modules.Platform.Tests;

// Kural: docs/alan/durum-makinesi.md § 8 (Abonelik) — tablodaki her geçiş; T-118 (dönem, vade, gecikme günü).
public sealed class SubscriptionTests
{
    private const int TrialDays = 14;
    private const int Grace = 7;
    private static readonly Guid Brand = Guid.Parse("0193a8f0-0000-7000-8000-0000000000b1");
    private static readonly Guid OtherPlan = Guid.Parse("0193a8f0-0000-7000-8000-0000000000d2");
    private static readonly LocalDate SignupDay = new(2026, 11, 25);
    private static readonly LocalDate TrialEnd = SignupDay.PlusDays(TrialDays);
    private static readonly Instant Now = Instant.FromUtc(2026, 11, 25, 9, 0);

    [Fact]
    public void StartTrial_SetsTrialingPeriodAndFixedCodes()
    {
        var subscription = Trial();

        subscription.Status.ShouldBe(SubscriptionStatus.Trialing);
        subscription.TrialEndsOn.ShouldBe(new LocalDate(2026, 12, 9));
        subscription.CurrentPeriodStart.ShouldBe(SignupDay);
        subscription.CurrentPeriodEnd.ShouldBe(TrialEnd);
        subscription.TransferCode.ShouldBe("ABN-KD-1125");
        subscription.CreditTransferCode.ShouldBe("KNT-KD-1125");
        subscription.PaymentMethod.ShouldBeNull();
    }

    // Kural: T-188 — deneme bitiş e-postası süreyi genel ayardan değil abonelikten okur.
    [Fact]
    public void TrialLengthDays_ComesFromSubscription() => Trial().TrialLengthDays().ShouldBe(TrialDays);

    [Fact]
    public void MarkPastDue_TrialOver_StartsFirstPaidPeriodAtTrialEnd()
    {
        var subscription = Trial();

        subscription.MarkPastDue(TrialEnd).IsSuccess.ShouldBeTrue();

        subscription.Status.ShouldBe(SubscriptionStatus.PastDue);
        subscription.PastDueSince.ShouldBe(TrialEnd);
        subscription.CurrentPeriodStart.ShouldBe(TrialEnd);
        subscription.CurrentPeriodEnd.ShouldBe(new LocalDate(2027, 1, 8));
        subscription.ReadOnlyOn(Grace).ShouldBe(TrialEnd.PlusDays(Grace));
    }

    [Fact]
    public void MarkPastDue_LateJobRun_CountsGraceFromDueDate()
    {
        var subscription = Trial();

        subscription.MarkPastDue(TrialEnd.PlusDays(3)).IsSuccess.ShouldBeTrue();

        subscription.PastDueSince.ShouldBe(TrialEnd, "gecikme vadeden sayılır");
    }

    [Fact]
    public void MarkPastDue_TrialNotOver_ReturnsInvalidStateTransition()
    {
        var subscription = Trial();

        subscription.MarkPastDue(TrialEnd.PlusDays(-1)).Error!.Code.ShouldBe(ErrorCodes.InvalidStateTransition);
        subscription.Status.ShouldBe(SubscriptionStatus.Trialing);
    }

    [Fact]
    public void MarkPastDue_ActivePeriodOver_StartsNextPeriod()
    {
        var subscription = Active(TrialEnd);
        var nextStart = new LocalDate(2027, 1, 9);

        subscription.MarkPastDue(nextStart.PlusDays(-1)).IsSuccess.ShouldBeFalse("dönem son günü hâlâ ödenmiş");
        subscription.MarkPastDue(nextStart).IsSuccess.ShouldBeTrue();

        subscription.Status.ShouldBe(SubscriptionStatus.PastDue);
        subscription.CurrentPeriodStart.ShouldBe(nextStart);
        subscription.PastDueSince.ShouldBe(nextStart);
    }

    [Fact]
    public void MarkReadOnly_AfterGraceDays_FromPastDue()
    {
        var subscription = Trial();
        subscription.MarkPastDue(TrialEnd);

        subscription.MarkReadOnly(TrialEnd.PlusDays(Grace - 1), Grace).IsSuccess.ShouldBeFalse();
        subscription.MarkReadOnly(TrialEnd.PlusDays(Grace), Grace).IsSuccess.ShouldBeTrue();

        subscription.Status.ShouldBe(SubscriptionStatus.ReadOnly);
        subscription.ReadOnlySince.ShouldBe(TrialEnd.PlusDays(Grace));
        subscription.ReadOnlyOn(Grace).ShouldBeNull();
    }

    [Fact]
    public void MarkReadOnly_NotPastDue_ReturnsInvalidStateTransition() =>
        Trial().MarkReadOnly(TrialEnd.PlusDays(30), Grace).Error!.Code.ShouldBe(ErrorCodes.InvalidStateTransition);

    [Fact]
    public void Activate_FromTrialing_PaidPeriodStartsGivenDay()
    {
        var subscription = Trial();

        subscription.Activate(TrialEnd, SubscriptionPaymentMethod.BankTransfer).IsSuccess.ShouldBeTrue();

        subscription.Status.ShouldBe(SubscriptionStatus.Active);
        subscription.CurrentPeriodStart.ShouldBe(TrialEnd);
        subscription.CurrentPeriodEnd.ShouldBe(new LocalDate(2027, 1, 8));
        subscription.TrialEndsOn.ShouldBeNull();
        subscription.PaymentMethod.ShouldBe(SubscriptionPaymentMethod.BankTransfer);
    }

    [Fact]
    public void Activate_FromPastDue_ClearsPastDue()
    {
        var subscription = Trial();
        subscription.MarkPastDue(TrialEnd);

        subscription.Activate(subscription.CurrentPeriodStart, SubscriptionPaymentMethod.BankTransfer).IsSuccess.ShouldBeTrue();

        subscription.Status.ShouldBe(SubscriptionStatus.Active);
        subscription.PastDueSince.ShouldBeNull();
    }

    [Fact]
    public void Activate_FromReadOnly_ReturnsInvalidStateTransition_ReactivateSucceeds()
    {
        var subscription = ReadOnly();

        subscription.Activate(TrialEnd, SubscriptionPaymentMethod.BankTransfer).Error!.Code.ShouldBe(ErrorCodes.InvalidStateTransition);
        subscription.Reactivate(TrialEnd, SubscriptionPaymentMethod.BankTransfer).IsSuccess.ShouldBeTrue();

        subscription.Status.ShouldBe(SubscriptionStatus.Active);
        subscription.ReadOnlySince.ShouldBeNull();
        subscription.PastDueSince.ShouldBeNull();
    }

    [Fact]
    public void Reactivate_NotReadOnly_ReturnsInvalidStateTransition() =>
        Trial().Reactivate(TrialEnd, SubscriptionPaymentMethod.BankTransfer).Error!.Code.ShouldBe(ErrorCodes.InvalidStateTransition);

    [Fact]
    public void RecordPayment_PicksTransitionByStatus()
    {
        var active = Active(TrialEnd);
        active.RecordPayment(TrialEnd, SubscriptionPaymentMethod.BankTransfer, Now).IsSuccess.ShouldBeTrue();
        active.CurrentPeriodStart.ShouldBe(TrialEnd, "aktifken dönem değişmez");

        var readOnly = ReadOnly();
        readOnly.RecordPayment(TrialEnd, SubscriptionPaymentMethod.BankTransfer, Now).IsSuccess.ShouldBeTrue();
        readOnly.Status.ShouldBe(SubscriptionStatus.Active);

        var cancelled = Cancelled();
        cancelled.RecordPayment(TrialEnd, SubscriptionPaymentMethod.BankTransfer, Now).Error!.Code.ShouldBe(ErrorCodes.InvalidStateTransition);
    }

    [Fact]
    public void Cancel_FromReadOnlyAndActive_OthersInvalid()
    {
        var readOnly = ReadOnly();
        readOnly.Cancel(TrialEnd.PlusDays(40), Now).IsSuccess.ShouldBeTrue();
        readOnly.Status.ShouldBe(SubscriptionStatus.Cancelled);
        readOnly.CancelledOn.ShouldBe(TrialEnd.PlusDays(40));
        readOnly.CancelledUtc.ShouldBe(Now);

        Active(TrialEnd).Cancel(TrialEnd, Now).IsSuccess.ShouldBeTrue();
        Trial().Cancel(TrialEnd, Now).Error!.Code.ShouldBe(ErrorCodes.InvalidStateTransition);
        var pastDue = Trial();
        pastDue.MarkPastDue(TrialEnd);
        pastDue.Cancel(TrialEnd, Now).Error!.Code.ShouldBe(ErrorCodes.InvalidStateTransition);
        Cancelled().Cancel(TrialEnd, Now).Error!.Code.ShouldBe(ErrorCodes.InvalidStateTransition);
    }

    [Fact]
    public void IsReadOnlyExpired_AfterConfiguredDays()
    {
        var subscription = ReadOnly();
        var since = subscription.ReadOnlySince!.Value;

        subscription.IsReadOnlyExpired(since.PlusDays(29), 30).ShouldBeFalse();
        subscription.IsReadOnlyExpired(since.PlusDays(30), 30).ShouldBeTrue();
    }

    [Fact]
    public void IsDueForArchive_OnceAfterCancelledDays()
    {
        var subscription = Cancelled();
        var on = subscription.CancelledOn!.Value;

        subscription.IsDueForArchive(on.PlusDays(29), 30).ShouldBeFalse();
        subscription.IsDueForArchive(on.PlusDays(30), 30).ShouldBeTrue();
        subscription.MarkBrandArchived(Now);
        subscription.IsDueForArchive(on.PlusDays(31), 30).ShouldBeFalse();
    }

    [Fact]
    public void MarkBrandArchived_NotCancelled_Throws() =>
        Should.Throw<DomainException>(() => Trial().MarkBrandArchived(Now));

    [Fact]
    public void TrialEndingNotice_WindowAndOnce()
    {
        var subscription = Trial();

        subscription.IsDueForTrialEndingNotice(TrialEnd.PlusDays(-4), 3).ShouldBeFalse();
        subscription.IsDueForTrialEndingNotice(TrialEnd.PlusDays(-3), 3).ShouldBeTrue();
        subscription.IsDueForTrialEndingNotice(TrialEnd, 3).ShouldBeFalse("deneme bitti");
        subscription.MarkTrialEndingNotified(Now);
        subscription.IsDueForTrialEndingNotice(TrialEnd.PlusDays(-2), 3).ShouldBeFalse();
    }

    // Kural: brif C3 (T-143): salt okunura ReadOnlyNoticeDays kala bir kez; ödeme gelince yeni gecikme dönemi için sıfırlanır.
    [Fact]
    public void ReadOnlyNotice_WindowOncePerPastDuePeriod()
    {
        var subscription = Trial();
        subscription.MarkPastDue(TrialEnd);
        var due = subscription.ReadOnlyOn(Grace)!.Value;

        subscription.IsDueForReadOnlyNotice(due.PlusDays(-2), Grace, 1).ShouldBeFalse();
        subscription.IsDueForReadOnlyNotice(due.PlusDays(-1), Grace, 1).ShouldBeTrue();
        subscription.IsDueForReadOnlyNotice(due, Grace, 1).ShouldBeFalse("salt okunur günü geldi");
        subscription.MarkReadOnlySoonNotified(Now);
        subscription.IsDueForReadOnlyNotice(due.PlusDays(-1), Grace, 1).ShouldBeFalse();

        subscription.Activate(TrialEnd, SubscriptionPaymentMethod.BankTransfer);
        subscription.ReadOnlySoonNotifiedUtc.ShouldBeNull();
        Trial().IsDueForReadOnlyNotice(TrialEnd.PlusDays(-1), Grace, 1).ShouldBeFalse("gecikmede değil");
    }

    // Kural: brif C4, C5 (T-143): arşiv günü CancelledOn + CancelledArchiveDays; uyarı ArchiveNoticeDays kala bir kez.
    [Fact]
    public void ArchiveNotice_WindowAndOnce()
    {
        var subscription = Cancelled();
        var archivesOn = subscription.CancelledOn!.Value.PlusDays(30);

        subscription.ArchivesOn(30).ShouldBe(archivesOn);
        subscription.IsDueForArchiveNotice(archivesOn.PlusDays(-8), 30, 7).ShouldBeFalse();
        subscription.IsDueForArchiveNotice(archivesOn.PlusDays(-7), 30, 7).ShouldBeTrue();
        subscription.IsDueForArchiveNotice(archivesOn, 30, 7).ShouldBeFalse("arşiv günü geldi");
        subscription.MarkArchiveSoonNotified(Now);
        subscription.IsDueForArchiveNotice(archivesOn.PlusDays(-6), 30, 7).ShouldBeFalse();
        ReadOnly().ArchivesOn(30).ShouldBeNull();
    }

    // Kural: durum-makinesi.md § 8 (kapatma talebi onaylandı → Cancelled; R1, T-179)
    [Fact]
    public void CloseOnRequest_FromEveryOpenStatus_CancelsAtOnce_CancelledStaysUnchanged()
    {
        var pastDue = Trial();
        pastDue.MarkPastDue(TrialEnd);
        var today = SignupDay.PlusDays(3);
        foreach (var subscription in new[] { Trial(), Active(SignupDay), pastDue, ReadOnly() })
        {
            subscription.CloseOnRequest(today, Now).ShouldBeTrue();
            subscription.Status.ShouldBe(SubscriptionStatus.Cancelled);
            subscription.ArchivesOn(30).ShouldBe(today.PlusDays(30));
        }

        var cancelled = Cancelled();
        var archivesOn = cancelled.ArchivesOn(30);
        cancelled.CloseOnRequest(today, Now).ShouldBeFalse();
        cancelled.ArchivesOn(30).ShouldBe(archivesOn);
    }

    // Kural: kisisel-veri-envanteri.md § 7 E5 (arşivden ArchivedBrandDeletionDays sonra, bir kez)
    [Fact]
    public void BrandDataErasure_DueDeletionDaysAfterArchive_Once()
    {
        var subscription = Cancelled();
        subscription.IsDueForBrandDataErasure(Now, 90).ShouldBeFalse("arşivlenmedi");
        Should.Throw<DomainException>(() => subscription.MarkBrandDataErased(Now));

        subscription.MarkBrandArchived(Now);
        subscription.IsDueForBrandDataErasure(Now + Duration.FromDays(90) - Duration.FromSeconds(1), 90).ShouldBeFalse();
        subscription.IsDueForBrandDataErasure(Now + Duration.FromDays(90), 90).ShouldBeTrue();

        subscription.MarkBrandDataErased(Now + Duration.FromDays(90));
        subscription.MarkBrandDataErased(Now + Duration.FromDays(91));
        subscription.BrandDataErasedUtc.ShouldBe(Now + Duration.FromDays(90));
        subscription.IsDueForBrandDataErasure(Now + Duration.FromDays(91), 90).ShouldBeFalse();
    }

    // Kural: T-192 — deneme planı seçim sayılmaz; seçim hemen geçerli, denemenin süresi ve durumu değişmez.
    [Fact]
    public void SelectPlan_InTrial_SetsPlanCycleAndKeepsTrial()
    {
        var subscription = Trial();
        subscription.PlanSelectedUtc.ShouldBeNull();
        subscription.CanSelectPlan.ShouldBeTrue();

        subscription.SelectPlan(OtherPlan, BillingCycle.Yearly, periodInvoiced: false, Now).IsSuccess.ShouldBeTrue();

        subscription.PlanId.ShouldBe(OtherPlan);
        subscription.BillingCycle.ShouldBe(BillingCycle.Yearly);
        subscription.PlanSelectedUtc.ShouldBe(Now);
        subscription.Status.ShouldBe(SubscriptionStatus.Trialing);
        subscription.CurrentPeriodEnd.ShouldBe(TrialEnd);
        subscription.CanSelectPlan.ShouldBeTrue("ilk ödemeye kadar değiştirilebilir");
    }

    [Fact]
    public void SelectPlan_PastDue_RecalculatesPeriodOnlyWhenNotInvoiced()
    {
        var notInvoiced = Trial();
        notInvoiced.MarkPastDue(TrialEnd);
        notInvoiced.SelectPlan(OtherPlan, BillingCycle.Yearly, periodInvoiced: false, Now).IsSuccess.ShouldBeTrue();
        notInvoiced.CurrentPeriodEnd.ShouldBe(new LocalDate(2027, 12, 8));
        notInvoiced.Status.ShouldBe(SubscriptionStatus.PastDue);
        notInvoiced.PastDueSince.ShouldBe(TrialEnd, "gecikme süresi seçimle uzamaz");

        var invoiced = Trial();
        invoiced.MarkPastDue(TrialEnd);
        invoiced.SelectPlan(OtherPlan, BillingCycle.Yearly, periodInvoiced: true, Now).IsSuccess.ShouldBeTrue();
        invoiced.CurrentPeriodEnd.ShouldBe(new LocalDate(2027, 1, 8));
    }

    [Fact]
    public void SelectPlan_AfterFirstPaymentOrCancelled_ReturnsInvalidStateTransition()
    {
        var paid = Trial();
        paid.RecordPayment(TrialEnd, SubscriptionPaymentMethod.BankTransfer, Now);
        paid.PlanSelectedUtc.ShouldBe(Now, "ödenen deneme planı seçilmiş sayılır");
        paid.SelectPlan(OtherPlan, BillingCycle.Monthly, periodInvoiced: false, Now).Error!.Code.ShouldBe(ErrorCodes.InvalidStateTransition);
        paid.MarkPastDue(paid.CurrentPeriodEnd.PlusDays(1)).IsSuccess.ShouldBeTrue();
        paid.CanSelectPlan.ShouldBeFalse("sonraki gecikmelerde planı platform ekibi değiştirir");

        Cancelled().CanSelectPlan.ShouldBeFalse();
    }

    [Fact]
    public void RecordPayment_InvoicedCycle_WinsOverChangedPlan()
    {
        var subscription = Trial();
        subscription.MarkPastDue(TrialEnd);
        subscription.SelectPlan(OtherPlan, BillingCycle.Yearly, periodInvoiced: true, Now);

        subscription.RecordPayment(TrialEnd, SubscriptionPaymentMethod.BankTransfer, Now, BillingCycle.Monthly).IsSuccess.ShouldBeTrue();

        subscription.CurrentPeriodEnd.ShouldBe(new LocalDate(2027, 1, 8), "aylık fatura ödendi, bir aylık dönem açılır");
        subscription.BillingCycle.ShouldBe(BillingCycle.Yearly, "yeni dönem sonraki faturadan");
    }

    [Fact]
    public void BillingCalendar_YearlyPeriodEndsDayBeforeAnniversary() =>
        BillingCalendar.PeriodEnd(new LocalDate(2026, 12, 9), BillingCycle.Yearly).ShouldBe(new LocalDate(2027, 12, 8));

    internal static Subscription Trial() =>
        Subscription.StartTrial(
            Guid.Parse("0193a8f0-0000-7000-8000-0000000000c1"), Brand, Guid.Parse("0193a8f0-0000-7000-8000-0000000000d1"), SignupDay,
            TrialDays, new TransferCodes("ABN-KD-1125", "KNT-KD-1125"), Now);

    private static Subscription Active(LocalDate periodStart)
    {
        var subscription = Trial();
        subscription.Activate(periodStart, SubscriptionPaymentMethod.BankTransfer);
        return subscription;
    }

    // Kural: K3 (T-189), dilim-13 kabul kriteri 7 — "9 günü kalan deneme, 5 gün askı, yine 9 gün".
    [Fact]
    public void PauseAndResume_Trial_KeepsRemainingDaysAndLength()
    {
        var subscription = Trial();
        var suspended = TrialEnd.PlusDays(-9);

        subscription.Pause(suspended);
        subscription.Pause(suspended.PlusDays(2));
        subscription.CountingDay(suspended.PlusDays(5)).ShouldBe(suspended, "askıda gün sayılmaz");
        subscription.Resume(suspended.PlusDays(5));

        subscription.PausedOn.ShouldBeNull();
        subscription.TrialEndsOn.ShouldBe(TrialEnd.PlusDays(5));
        Period.DaysBetween(subscription.CountingDay(suspended.PlusDays(5)), subscription.TrialEndsOn!.Value).ShouldBe(9);
        subscription.TrialLengthDays().ShouldBe(TrialDays);
        subscription.Resume(suspended.PlusDays(30));
        subscription.TrialEndsOn.ShouldBe(TrialEnd.PlusDays(5), "süresi durmayan abonelik kaymaz");
    }

    [Fact]
    public void PauseAndResume_PastDue_ShiftsGrace_KeepsInvoicedPeriodStart_PaidPeriodGetsTheDays()
    {
        var subscription = Trial();
        subscription.MarkPastDue(TrialEnd);
        var periodEnd = subscription.CurrentPeriodEnd;

        subscription.Pause(TrialEnd.PlusDays(2));
        subscription.Resume(TrialEnd.PlusDays(12));

        subscription.ReadOnlyOn(Grace).ShouldBe(TrialEnd.PlusDays(Grace + 10));
        subscription.CurrentPeriodStart.ShouldBe(TrialEnd, "fatura dönem başıyla eşleşir; kaysa ikinci fatura kesilirdi");
        subscription.RecordPayment(subscription.CurrentPeriodStart, SubscriptionPaymentMethod.BankTransfer, Now).IsSuccess.ShouldBeTrue();
        subscription.CurrentPeriodEnd.ShouldBe(periodEnd.PlusDays(10));
    }

    [Fact]
    public void CloseOnRequest_WhilePaused_CancelsAndCountsAgain()
    {
        var subscription = Trial();
        subscription.Pause(SignupDay.PlusDays(1));

        subscription.CloseOnRequest(SignupDay.PlusDays(3), Now).ShouldBeTrue();

        subscription.PausedOn.ShouldBeNull();
        subscription.IsDueForArchive(SignupDay.PlusDays(33), 30).ShouldBeTrue();
    }

    private static Subscription ReadOnly()
    {
        var subscription = Trial();
        subscription.MarkPastDue(TrialEnd);
        subscription.MarkReadOnly(TrialEnd.PlusDays(Grace), Grace);
        return subscription;
    }

    private static Subscription Cancelled()
    {
        var subscription = ReadOnly();
        subscription.Cancel(TrialEnd.PlusDays(Grace + 30), Now);
        return subscription;
    }
}
