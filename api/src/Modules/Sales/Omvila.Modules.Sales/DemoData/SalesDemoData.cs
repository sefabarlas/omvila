using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Modules.Catalog.Contracts;
using Omvila.Modules.Sales.Contracts;
using Omvila.Modules.Sales.Domain;
using Omvila.Modules.Sales.Infrastructure;
using Omvila.Modules.Tenancy.Contracts;
using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.DemoData;

/// <summary>
/// Demo verisi (<c>--role=seed</c>; acik-sorular.md T-74, T-114) için Sales yazma yolu: paket tanımı, paket satışı (tahsilat ve
/// satış primi), tamamlamanın seans kullanımı, tahsilatları ve hizmet primi, gün kapatma, sadakat kartı, hediye çeki. Kayıtlar domain metodlarıyla ve
/// üretimdeki sınıflarla (<see cref="AppointmentPayments"/>, <see cref="PackageSessions"/>) yazılır; yalnız "şimdi" verilen ana
/// sabitlenir: geçmiş randevunun tahsilatı kendi gününe, kasaya ve prim dönemine düşer. Çağıranın transaction'ında ve markanın
/// kiracı bağlamında çalışır.
/// </summary>
public sealed partial class SalesDemoData
{
    private readonly SalesDbContext _db;
    private readonly ITenantQueries _tenants;
    private readonly IStaffServiceAssignments _assignments;
    private readonly IIdGenerator _ids;
    private readonly Customers.Contracts.ICustomerDirectory _customers;

    internal SalesDemoData(
        SalesDbContext db, ITenantQueries tenants, IStaffServiceAssignments assignments, IIdGenerator ids, Customers.Contracts.ICustomerDirectory customers)
    {
        _db = db;
        _tenants = tenants;
        _assignments = assignments;
        _ids = ids;
        _customers = customers;
    }

    /// <summary>Paket tanımı ekler; kimliğini döner.</summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="input">Tanım.</param>
    /// <param name="now">Oluşturma anı.</param>
    /// <param name="ct">İptal belirteci.</param>
    public async Task<Guid> AddPackageAsync(Guid brandId, DemoPackage input, Instant now, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(input);
        var package = Package.Create(
            _ids,
            brandId,
            new PackageDraft(
                input.Name, input.Price, [new PackageDraftItem(input.ServiceId, input.SessionCount)], input.ValidityDays, input.SaleCommissionPercent,
                IsAvailableAllBranches: true, IsActive: true),
            now);
        _db.Packages.Add(package);
        await _db.SaveChangesAsync(ct);
        return package.Id;
    }

    /// <summary>
    /// Paket satar (PackageSales gibi): müşteri paketi, pakete tahsisli tahsilat ve satış primi (pakete özel oran ?? satan
    /// personelin şubedeki oranı). Dönüş: müşteri paketinin tek kalemi (demo paketleri tek hizmetlidir).
    /// </summary>
    /// <param name="input">Satış.</param>
    /// <param name="ct">İptal belirteci.</param>
    public async Task<Guid> SellPackageAsync(DemoPackageSale input, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(input);
        var package = await _db.Packages.Include(p => p.Items).SingleAsync(p => p.Id == input.PackageId && p.BrandId == input.BrandId, ct);
        var staffPercent = await _tenants.GetBranchSellerCommissionPercentAsync(input.BrandId, input.SoldByStaffId, input.BranchId, ct)
            ?? throw new DomainException("Demo paketini satan personel şubede değil.");
        var sold = CustomerPackage.Sell(_ids, package, input.BranchId, input.BrandCustomerId, input.SoldByStaffId, input.SaleDate, userId: null, input.SoldUtc);
        if (!sold.IsSuccess)
        {
            throw new DomainException($"Demo paketi satılamadı: {sold.Error.Code}");
        }

        var customerPackage = sold.Value;
        _db.CustomerPackages.Add(customerPackage);
        _db.Payments.Add(Payment.RecordPackageSale(
            _ids, input.BrandId, input.BranchId, input.BrandCustomerId, customerPackage.Id, AppointmentPayments.ToDomain(input.Method), package.Price,
            userId: null, input.SoldUtc));
        var percent = CommissionEntry.SalePercent(package.SaleCommissionPercentOverride, staffPercent);
        if (percent > 0)
        {
            _db.CommissionEntries.Add(CommissionEntry.AccrueSale(
                _ids, input.BrandId, input.BranchId, input.SoldByStaffId, customerPackage.Id, package.Price, percent, input.SaleDate, input.SoldUtc));
        }

        await _db.SaveChangesAsync(ct);
        return customerPackage.Items.Single().Id;
    }

    /// <summary>
    /// Tamamlanan randevunun seans kullanımı (varsa) ve tahsilatları + hizmet primi (<see cref="IAppointmentPayments"/> ile aynı
    /// kurallar), <paramref name="completedUtc"/> anında.
    /// </summary>
    /// <param name="request">Tahsilat ve prim girdisi.</param>
    /// <param name="reservation">Paketten düşülen kalemin seans talebi; yoksa null.</param>
    /// <param name="completedUtc">Tamamlama anı.</param>
    /// <param name="ct">İptal belirteci.</param>
    public async Task RecordCompletionAsync(
        AppointmentCompletionRequest request, PackageSessionReservation? reservation, Instant completedUtc, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(request);
        var clock = new AtClock(completedUtc);
        if (reservation is not null && !(await new PackageSessions(_db, _ids, clock).ReserveAsync(reservation, ct)).IsSuccess)
        {
            throw new DomainException("Demo randevusunda paket seansı ayrılamadı.");
        }

        await new AppointmentPayments(_db, _tenants, _assignments, new Features.ProductSales.AppointmentProductSales(_db, _tenants, _ids), _ids, clock)
            .RecordCompletionAsync(request, ct);
    }

    /// <summary>
    /// Hediye çeki satar (GiftVoucherSales gibi; dilim-09 § Demo verisi): çek, çeke tahsisli satış tahsilatı, prim yok. Son günü
    /// <paramref name="today"/>'den önceyse çek Expired yazılır (ExpireGiftVouchers işinin sonucu). Dönüş: çek kimliği.
    /// </summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="branchId">Satış şubesi.</param>
    /// <param name="purchaserBrandCustomerId">Satın alan (isteğe bağlı).</param>
    /// <param name="amount">Tutar.</param>
    /// <param name="validityDays">Geçerlilik.</param>
    /// <param name="method">Satış tahsilatının yöntemi.</param>
    /// <param name="saleDate">Satış günü (şubenin yerel günü).</param>
    /// <param name="soldUtc">Satış anı.</param>
    /// <param name="today">Bugün (şubenin yerel günü).</param>
    /// <param name="ct">İptal belirteci.</param>
    public async Task<Guid> SellGiftVoucherAsync(
        Guid brandId, Guid branchId, Guid? purchaserBrandCustomerId, Money amount, int validityDays, CollectedPaymentMethod method, LocalDate saleDate,
        Instant soldUtc, LocalDate today, CancellationToken ct)
    {
        var sold = GiftVoucher.Sell(_ids, brandId, branchId, new GiftVoucherCode().New(), amount, validityDays, saleDate, purchaserBrandCustomerId, null, soldUtc);
        if (!sold.IsSuccess)
        {
            throw new DomainException("Demo hediye çeki satılamadı.");
        }

        var voucher = sold.Value;
        voucher.ExpireIfPast(today);
        _db.GiftVouchers.Add(voucher);
        _db.Payments.Add(Payment.RecordGiftVoucherSale(
            _ids, brandId, branchId, purchaserBrandCustomerId, voucher.Id, AppointmentPayments.ToDomain(method), amount, null, soldUtc));
        await _db.SaveChangesAsync(ct);
        return voucher.Id;
    }

    /// <summary>Tamamlanan randevuda çek kullanımı (<see cref="IGiftVouchers"/> ile aynı kurallar), <paramref name="at"/> anında.</summary>
    /// <param name="batch">Kullanım.</param>
    /// <param name="at">Kullanım anı.</param>
    /// <param name="ct">İptal belirteci.</param>
    public async Task RedeemGiftVoucherAsync(GiftVoucherRedemptionBatch batch, Instant at, CancellationToken ct)
    {
        if (!(await new GiftVouchers(_db, _ids, new AtClock(at)).RedeemAsync(batch, ct)).IsSuccess)
        {
            throw new DomainException("Demo hediye çeki kullanılamadı.");
        }
    }

    /// <summary>
    /// Sadakat kuralı (açık, Tüm hizmetler, süresiz) ve kartlar (dilim-08 § Demo verisi). Damgalar tamamlanan randevulardan, eksik kalanı
    /// tek düzeltmeyle; hedefe ulaşan kart hakka döner. Bildirim yazılmaz.
    /// </summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="stampTarget">Hedef.</param>
    /// <param name="rewardServiceId">Hediye hizmet.</param>
    /// <param name="paperCardReason">Düzeltme nedeni.</param>
    /// <param name="cards">Kartlar.</param>
    /// <param name="today">Markanın yerel günü.</param>
    /// <param name="now">Yazılma anı.</param>
    /// <param name="ct">İptal belirteci.</param>
    public async Task AddLoyaltyAsync(
        Guid brandId, int stampTarget, Guid rewardServiceId, string paperCardReason, IReadOnlyList<DemoLoyaltyCard> cards, LocalDate today, Instant now,
        CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(cards);
        var program = LoyaltyProgram.Create(
            _ids, brandId, new LoyaltyProgramDraft(true, stampTarget, rewardServiceId, LoyaltyEligibleScope.AllServices, [], null), null, now);
        _db.LoyaltyPrograms.Add(program);
        foreach (var card in cards)
        {
            var visits = card.CompletedAppointmentIds.Take(card.Stamps).ToList();
            _db.LoyaltyStampEntries.AddRange(visits.Select(id => LoyaltyStampEntry.Earn(_ids, brandId, card.BrandCustomerId, id, now)));
            if (card.Stamps > visits.Count)
            {
                _db.LoyaltyStampEntries.Add(LoyaltyStampEntry.Adjust(_ids, brandId, card.BrandCustomerId, card.Stamps - visits.Count, paperCardReason, null, now));
            }

            LoyaltyLedger.Settle(_db, _ids, program, card.BrandCustomerId, card.Stamps, today, now);
        }

        await _db.SaveChangesAsync(ct);
    }

    /// <summary>
    /// Günü kapatır (CashDays gibi): beklenen nakit o günün şubedeki nakit tahsilatları − nakit iadeleri (W3); sayılan
    /// beklenen + <paramref name="differenceMinor"/>. Dönüş: beklenen nakit (kuruş).
    /// </summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="branchId">Şube.</param>
    /// <param name="day">Şube yerel günü.</param>
    /// <param name="zone">Şubenin saat dilimi.</param>
    /// <param name="differenceMinor">Sayılan − beklenen (kuruş).</param>
    /// <param name="note">Fark açıklaması.</param>
    /// <param name="closedUtc">Kapanış anı.</param>
    /// <param name="ct">İptal belirteci.</param>
    public async Task<long> CloseCashDayAsync(
        Guid brandId, Guid branchId, LocalDate day, DateTimeZone zone, long differenceMinor, string? note, Instant closedUtc, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(zone);
        var start = zone.AtStartOfDay(day).ToInstant();
        var end = zone.AtStartOfDay(day.PlusDays(1)).ToInstant();
        var entries = await _db.Payments.AsNoTracking()
            .Where(p => p.BrandId == brandId && p.BranchId == branchId && p.PaidUtc >= start && p.PaidUtc < end)
            .Select(p => new CashEntry(p.Method, p.AmountMinor, p.IsDeposit, p.Status))
            .ToListAsync(ct);
        var refunded = await _db.Payments.AsNoTracking()
            .Where(p => p.BrandId == brandId && p.BranchId == branchId && p.Method == PaymentMethod.Cash
                && p.RefundedUtc != null && p.RefundedUtc >= start && p.RefundedUtc < end)
            .SumAsync(p => p.RefundedAmountMinor, ct);
        var expected = CashDayTotals.Calculate(entries, refunded).ExpectedCashMinor;
        var currency = PlatformDefaults.DefaultCurrency;
        var closed = CashDayClose.Close(
            _ids, brandId, branchId, day, closedUtc.InZone(zone).Date, new Money(expected, currency), new Money(expected + differenceMinor, currency), note,
            userId: null, closedUtc);
        if (!closed.IsSuccess)
        {
            throw new DomainException($"Demo kasa günü kapatılamadı: {closed.Error.Code}");
        }

        _db.CashDayCloses.Add(closed.Value);
        await _db.SaveChangesAsync(ct);
        return expected;
    }

    /// <summary>Verilen anda duran saat (geçmiş tahsilat, seans ve prim kayıtları için).</summary>
    private sealed class AtClock(Instant at) : IClock
    {
        public Instant GetCurrentInstant() => at;
    }
}
