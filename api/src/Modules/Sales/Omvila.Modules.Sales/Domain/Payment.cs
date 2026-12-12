using NodaTime;
using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Domain;

/// <summary>
/// Tahsilat kaydı (alan-modeli.md § Payment). OMVILA para almaz: bu, salonun kendi tahsilatının kaydıdır. Kapora havalesi
/// ("Kapora geldi", durum-makinesi.md A3), "Tamamla ve ödeme al" satırları (A11) ve iade işareti ("Salon iade etti", V7;
/// <see cref="RefundedAmountMinor"/>, <see cref="PaymentStatus.Refunded"/> / <see cref="PaymentStatus.PartiallyRefunded"/>).
/// </summary>
internal sealed class Payment
{
    public const int ReferenceMaxLength = 100;

    private readonly List<PaymentAllocation> _allocations = [];

    private Payment()
    {
    }

    public Guid Id { get; private set; }

    public Guid BrandId { get; private set; }

    public Guid BranchId { get; private set; }

    public Guid? BrandCustomerId { get; private set; }

    public PaymentMethod Method { get; private set; }

    public long AmountMinor { get; private set; }

    public string CurrencyCode { get; private set; } = string.Empty;

    /// <summary>Kapora havalesi.</summary>
    public bool IsDeposit { get; private set; }

    /// <summary>0 TL'lik kayıt (paketten düşüm veya sadakat hediyesi): tahsilat toplamlarına tutar katmaz.</summary>
    public bool IsZeroRecord => Method is PaymentMethod.PackageRedemption or PaymentMethod.LoyaltyReward;

    /// <summary>
    /// Salonun o an aldığı para mı: 0 TL'lik kayıtlar ve hediye çekiyle ödeme (para çek satılırken alındı; C4) değildir. Kasa toplamları ve
    /// net tahsilat yalnız bunları sayar.
    /// </summary>
    public bool IsCollection => !IsZeroRecord && Method != PaymentMethod.GiftVoucher;

    public PaymentStatus Status { get; private set; }

    /// <summary>Salonun iade ettiğini işaretlediği tutar (≤ <see cref="AmountMinor"/>).</summary>
    public long RefundedAmountMinor { get; private set; }

    /// <summary>İadenin işaretlendiği an; kasada iade bu anın şube yerel gününe düşülür (W3).</summary>
    public Instant? RefundedUtc { get; private set; }

    public Instant PaidUtc { get; private set; }

    public Guid? CollectedByUserId { get; private set; }

    /// <summary>Havale açıklama kodu vb.</summary>
    public string? Reference { get; private set; }

    public uint Version { get; private set; }

    public IReadOnlyList<PaymentAllocation> Allocations => _allocations;

    /// <summary>
    /// Kapora havalesi: <c>Method = Transfer</c>, <c>IsDeposit</c>, <c>Status = Recorded</c>, tutarın tamamı randevuya tahsis edilir.
    /// </summary>
    // Kural: durum-makinesi.md A3 (Payment(Method=Transfer, IsDeposit) + tahsis)
    public static Payment RecordDeposit(
        IIdGenerator ids, Guid brandId, Guid branchId, Guid brandCustomerId, Guid appointmentId, Money amount, string? reference, Guid? userId, Instant now)
    {
        ArgumentNullException.ThrowIfNull(ids);
        if (amount.AmountMinor <= 0)
        {
            throw new DomainException("Kapora tutarı sıfırdan büyük olmalı.");
        }

        var cleaned = string.IsNullOrWhiteSpace(reference) ? null : reference.Trim();
        if (cleaned is { Length: > ReferenceMaxLength })
        {
            throw new DomainException("Tahsilat referansı çok uzun.");
        }

        var payment = new Payment
        {
            Id = ids.New(),
            BrandId = brandId,
            BranchId = branchId,
            BrandCustomerId = brandCustomerId,
            Method = PaymentMethod.Transfer,
            AmountMinor = amount.AmountMinor,
            CurrencyCode = amount.Currency.ToString(),
            IsDeposit = true,
            Status = PaymentStatus.Recorded,
            RefundedAmountMinor = 0,
            PaidUtc = now,
            CollectedByUserId = userId,
            Reference = cleaned,
        };
        payment._allocations.Add(PaymentAllocation.Create(ids.New(), brandId, payment.Id, AllocationTargetType.Appointment, appointmentId, amount.AmountMinor));
        return payment;
    }

    /// <summary>
    /// "Tamamla ve ödeme al" satırı (A11): salonda alınan nakit, salonun kendi POS'u (Card) veya havale. <c>IsDeposit = false</c>,
    /// <c>Status = Recorded</c>, tutarın tamamı randevuya tahsis edilir. Paketten düşüm (PackageRedemption) bu yolla yazılmaz.
    /// </summary>
    // Kural: durum-makinesi.md A11 ("tahsilatlar kaydedilir"); alan-modeli.md § PaymentAllocation
    public static Payment RecordCollected(
        IIdGenerator ids, Guid brandId, Guid branchId, Guid brandCustomerId, Guid appointmentId, PaymentMethod method, Money amount, Guid? userId, Instant now)
    {
        ArgumentNullException.ThrowIfNull(ids);
        if (method is not (PaymentMethod.Cash or PaymentMethod.Card or PaymentMethod.Transfer))
        {
            throw new DomainException("Salonda alınan tahsilat nakit, kart veya havale olmalı.");
        }

        if (amount.AmountMinor <= 0)
        {
            throw new DomainException("Tahsilat tutarı sıfırdan büyük olmalı.");
        }

        var payment = new Payment
        {
            Id = ids.New(),
            BrandId = brandId,
            BranchId = branchId,
            BrandCustomerId = brandCustomerId,
            Method = method,
            AmountMinor = amount.AmountMinor,
            CurrencyCode = amount.Currency.ToString(),
            IsDeposit = false,
            Status = PaymentStatus.Recorded,
            RefundedAmountMinor = 0,
            PaidUtc = now,
            CollectedByUserId = userId,
        };
        payment._allocations.Add(PaymentAllocation.Create(ids.New(), brandId, payment.Id, AllocationTargetType.Appointment, appointmentId, amount.AmountMinor));
        return payment;
    }

    /// <summary>
    /// Paket satışı (manageSellPackage): salonda alınan nakit, salonun kendi POS'u veya havale; tutar paket fiyatıdır ve tamamı
    /// müşteri paketine tahsis edilir (Kasa'da "Fön paketi · 5 seans").
    /// </summary>
    // Kural: alan-modeli.md § PaymentAllocation (TargetType CustomerPackage); sözleşme manageSellPackage
    public static Payment RecordPackageSale(
        IIdGenerator ids, Guid brandId, Guid branchId, Guid brandCustomerId, Guid customerPackageId, PaymentMethod method, Money amount, Guid? userId, Instant now)
    {
        var payment = RecordCollected(ids, brandId, branchId, brandCustomerId, customerPackageId, method, amount, userId, now);
        payment._allocations.Clear();
        payment._allocations.Add(PaymentAllocation.Create(
            ids.New(), brandId, payment.Id, AllocationTargetType.CustomerPackage, customerPackageId, amount.AmountMinor));
        return payment;
    }

    /// <summary>
    /// Hediye çeki satışı (manageSellGiftVoucher; C4): salonda alınan nakit, salonun kendi POS'u veya havale; tutar çekin tutarıdır ve
    /// tamamı çeke tahsis edilir (Kasa'da "Hediye çeki satışı · 7K4M-Q2PX"). Satış müşterisiz olabilir.
    /// </summary>
    // Kural: dilim-09 § Kapsam (satış); alan-modeli.md § PaymentAllocation (TargetType GiftVoucher)
    public static Payment RecordGiftVoucherSale(
        IIdGenerator ids, Guid brandId, Guid branchId, Guid? purchaserBrandCustomerId, Guid giftVoucherId, PaymentMethod method, Money amount, Guid? userId,
        Instant now)
    {
        var payment = RecordCollected(ids, brandId, branchId, Guid.Empty, giftVoucherId, method, amount, userId, now);
        payment.BrandCustomerId = purchaserBrandCustomerId;
        payment._allocations.Clear();
        payment._allocations.Add(PaymentAllocation.Create(
            ids.New(), brandId, payment.Id, AllocationTargetType.GiftVoucher, giftVoucherId, amount.AmountMinor));
        return payment;
    }

    /// <summary>
    /// Randevusuz ürün satışı (manageSellProducts; C3): salonda alınan nakit, salonun kendi POS'u veya havale; tutarın tamamı ürün satışına
    /// tahsis edilir (Kasa'da "Ürün satışı · Onarıcı şampuan ×2"). Satış müşterisiz olabilir.
    /// </summary>
    // Kural: dilim-11 kabul kriteri 3; alan-modeli.md § PaymentAllocation (TargetType ProductSale)
    public static Payment RecordProductSale(
        IIdGenerator ids, Guid brandId, Guid branchId, Guid? brandCustomerId, Guid productSaleId, PaymentMethod method, Money amount, Guid? userId,
        Instant now)
    {
        var payment = RecordCollected(ids, brandId, branchId, Guid.Empty, productSaleId, method, amount, userId, now);
        payment.BrandCustomerId = brandCustomerId;
        payment._allocations.Clear();
        payment._allocations.Add(PaymentAllocation.Create(
            ids.New(), brandId, payment.Id, AllocationTargetType.ProductSale, productSaleId, amount.AmountMinor));
        return payment;
    }

    /// <summary>
    /// "Tamamla ve ödeme al"da ürün de satıldıysa (C3): tahsilatın <paramref name="amountMinor"/> kadarı randevu tahsisinden ürün satışına
    /// geçer. Tahsilatın tamamı ürüne giderse randevu tahsisi kalkar (Kasa'da "Ürün satışı" satırı olur).
    /// </summary>
    // Kural: sözleşme manageCompleteAppointment (productLines: ödeme önce ürün satışına, kalanı randevuya)
    public void ShiftToProductSale(IIdGenerator ids, Guid productSaleId, long amountMinor)
    {
        ArgumentNullException.ThrowIfNull(ids);
        var appointment = _allocations.SingleOrDefault(a => a.TargetType == AllocationTargetType.Appointment);
        if (appointment is null || amountMinor <= 0 || amountMinor > appointment.AmountMinor)
        {
            throw new DomainException("Ürün payı randevu tahsisinden büyük olamaz.");
        }

        _allocations.Remove(appointment);
        if (appointment.AmountMinor > amountMinor)
        {
            _allocations.Add(PaymentAllocation.Create(
                ids.New(), BrandId, Id, AllocationTargetType.Appointment, appointment.TargetId, appointment.AmountMinor - amountMinor));
        }

        _allocations.Add(PaymentAllocation.Create(ids.New(), BrandId, Id, AllocationTargetType.ProductSale, productSaleId, amountMinor));
    }

    /// <summary>
    /// Ürün iadesinin bu tahsilattan düşülen payı (C3): iade tutarı birikir, durum PartiallyRefunded veya Refunded olur. Tek seferlik
    /// <see cref="MarkRefunded"/>'dan ayrıdır; günü <see cref="ProductReturnRefund"/> satırı taşır, <see cref="RefundedUtc"/> yazılmaz.
    /// </summary>
    // Kural: dilim-11 kabul kriteri 9; T-175 (7)
    public void MarkProductReturn(long amountMinor)
    {
        if (Status is not (PaymentStatus.Recorded or PaymentStatus.PartiallyRefunded) || RefundedUtc is not null)
        {
            throw new DomainException("Ürün iadesi yalnız kayıtlı veya kısmen iade edilmiş tahsilata yazılır.");
        }

        if (amountMinor <= 0 || RefundedAmountMinor + amountMinor > AmountMinor)
        {
            throw new DomainException("İade tutarı tahsilat tutarını aşamaz ve sıfırdan büyük olmalı.");
        }

        RefundedAmountMinor += amountMinor;
        Status = RefundedAmountMinor == AmountMinor ? PaymentStatus.Refunded : PaymentStatus.PartiallyRefunded;
    }

    /// <summary>
    /// Hediye çekiyle ödeme (C4): <c>Method = GiftVoucher</c>, tutar çekten düşülen tutar, randevuya tahsis, <c>Reference</c> = çek kodu.
    /// Tahsilat toplamlarına girmez (<see cref="IsCollection"/>).
    /// </summary>
    // Kural: dilim-09 kabul kriteri 4
    public static Payment RecordGiftVoucherRedemption(
        IIdGenerator ids, Guid brandId, Guid branchId, Guid brandCustomerId, Guid appointmentId, Money amount, string voucherCode, Guid? userId, Instant now)
    {
        ArgumentNullException.ThrowIfNull(ids);
        if (amount.AmountMinor <= 0)
        {
            throw new DomainException("Çekten düşülen tutar sıfırdan büyük olmalı.");
        }

        var payment = new Payment
        {
            Id = ids.New(),
            BrandId = brandId,
            BranchId = branchId,
            BrandCustomerId = brandCustomerId,
            Method = PaymentMethod.GiftVoucher,
            AmountMinor = amount.AmountMinor,
            CurrencyCode = amount.Currency.ToString(),
            IsDeposit = false,
            Status = PaymentStatus.Recorded,
            RefundedAmountMinor = 0,
            PaidUtc = now,
            CollectedByUserId = userId,
            Reference = voucherCode,
        };
        payment._allocations.Add(PaymentAllocation.Create(ids.New(), brandId, payment.Id, AllocationTargetType.Appointment, appointmentId, amount.AmountMinor));
        return payment;
    }

    /// <summary>
    /// Paketten düşülen kalemin 0 TL'lik kaydı (W1): <c>Method = PackageRedemption</c>, tutar 0, randevuya 0 tahsis. Kasada
    /// tutar toplamına girmez; randevunun ödemeleri arasında "Paketten" görünür.
    /// </summary>
    // Kural: docs/acik-sorular.md W1, T-86 (1)
    public static Payment RecordPackageRedemption(
        IIdGenerator ids, Guid brandId, Guid branchId, Guid brandCustomerId, Guid appointmentId, Currency currency, Guid? userId, Instant now) =>
        RecordZero(ids, PaymentMethod.PackageRedemption, brandId, branchId, brandCustomerId, appointmentId, currency, userId, now);

    /// <summary>Sadakat hediyesi kalemi: 0 TL'lik kayıt ve randevu tahsisi (Kasa'da "Hediye · 0 ₺"; dilim-08, C6).</summary>
    // Kural: alan-modeli.md § LoyaltyProgram, LoyaltyStampEntry, LoyaltyReward (hediye kasada 0 TL kayıt)
    public static Payment RecordLoyaltyReward(
        IIdGenerator ids, Guid brandId, Guid branchId, Guid brandCustomerId, Guid appointmentId, Currency currency, Guid? userId, Instant now) =>
        RecordZero(ids, PaymentMethod.LoyaltyReward, brandId, branchId, brandCustomerId, appointmentId, currency, userId, now);

    private static Payment RecordZero(
        IIdGenerator ids, PaymentMethod method, Guid brandId, Guid branchId, Guid brandCustomerId, Guid appointmentId, Currency currency, Guid? userId, Instant now)
    {
        ArgumentNullException.ThrowIfNull(ids);
        var payment = new Payment
        {
            Id = ids.New(),
            BrandId = brandId,
            BranchId = branchId,
            BrandCustomerId = brandCustomerId,
            Method = method,
            AmountMinor = 0,
            CurrencyCode = currency.ToString(),
            IsDeposit = false,
            Status = PaymentStatus.Recorded,
            RefundedAmountMinor = 0,
            PaidUtc = now,
            CollectedByUserId = userId,
        };
        payment._allocations.Add(PaymentAllocation.Create(ids.New(), brandId, payment.Id, AllocationTargetType.Appointment, appointmentId, 0));
        return payment;
    }

    /// <summary>
    /// "Salon iade etti" (V7) ve paket iadesi (S-10, W9): salonun kendi yaptığı iadenin işareti, para hareketi değildir. Tek kez ve yalnız
    /// <c>Recorded</c> kayıtta; tutarın tamamıysa <c>Refunded</c>, azsa <c>PartiallyRefunded</c>. Çağıran (randevu kuralı)
    /// tutarı ve tek seferliği önceden denetler; buraya aykırı girdi gelmesi programcı hatasıdır.
    /// </summary>
    // Kural: durum-makinesi.md § 6 (Recorded → PartiallyRefunded / Refunded); V7
    public void MarkRefunded(Money amount, Instant now)
    {
        if (Status != PaymentStatus.Recorded)
        {
            throw new DomainException("Yalnız kayıtlı tahsilat iade işaretlenir.");
        }

        if (!string.Equals(amount.Currency.ToString(), CurrencyCode, StringComparison.Ordinal) || amount.AmountMinor <= 0 || amount.AmountMinor > AmountMinor)
        {
            throw new DomainException("İade tutarı tahsilat tutarını aşamaz ve sıfırdan büyük olmalı.");
        }

        RefundedAmountMinor = amount.AmountMinor;
        RefundedUtc = now;
        Status = amount.AmountMinor == AmountMinor ? PaymentStatus.Refunded : PaymentStatus.PartiallyRefunded;
    }
}
