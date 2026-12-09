using NodaTime;
using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Domain;

/// <summary>
/// Sadakat kartı kuralı (alan-modeli.md § LoyaltyProgram; dilim-08; C6). Marka başına bir satır, bütün şubelerde geçerli.
/// Değişiklik ve kapanış damgaları ve hakları silmez; kapalıyken damga düşmez ve hediye önerilmez.
/// </summary>
internal sealed class LoyaltyProgram
{
    private List<Guid> _eligibleServiceIds = [];

    private LoyaltyProgram()
    {
    }

    public Guid Id { get; private set; }

    public Guid BrandId { get; private set; }

    public bool IsEnabled { get; private set; }

    /// <summary>"Hedef": kaç tamamlanan randevuda bir hediye hakkı.</summary>
    public int StampTarget { get; private set; }

    /// <summary>Hediye hizmet; doğan hak bu hizmete bağlanır.</summary>
    public Guid? RewardServiceId { get; private set; }

    public LoyaltyEligibleScope EligibleScope { get; private set; }

    public IReadOnlyList<Guid> EligibleServiceIds => _eligibleServiceIds;

    /// <summary>"Hediyenin geçerliliği" (gün); null = süresiz.</summary>
    public int? RewardValidityDays { get; private set; }

    public Instant CreatedUtc { get; private set; }

    public Instant? UpdatedUtc { get; private set; }

    public Guid? UpdatedByUserId { get; private set; }

    public uint Version { get; private set; }

    // Kural: dilim-08 § Kapsam (marka başına bir kural)
    public static LoyaltyProgram Create(IIdGenerator ids, Guid brandId, LoyaltyProgramDraft draft, Guid? userId, Instant now)
    {
        ArgumentNullException.ThrowIfNull(ids);
        var program = new LoyaltyProgram { Id = ids.New(), BrandId = brandId, CreatedUtc = now };
        program.Apply(draft, userId, now);
        return program;
    }

    // Kural: dilim-08 § Kapsam (kural değişirse damgalar ve haklar korunur)
    public void Update(LoyaltyProgramDraft draft, Guid? userId, Instant now) => Apply(draft, userId, now);

    /// <summary>
    /// Randevu damga verir mi: kural açık, hediye kalemi dışında en az bir kalem var ve "Seçili hizmetler"de bunlardan biri seçili.
    /// </summary>
    /// <param name="nonRewardServiceIds">Hediye uygulanmayan tamamlanan kalemlerin hizmetleri.</param>
    // Kural: dilim-08 kabul kriteri 2, 3, 7
    public bool GivesStamp(IReadOnlyCollection<Guid> nonRewardServiceIds)
    {
        ArgumentNullException.ThrowIfNull(nonRewardServiceIds);
        if (!IsEnabled || nonRewardServiceIds.Count == 0)
        {
            return false;
        }

        return EligibleScope == LoyaltyEligibleScope.AllServices || nonRewardServiceIds.Any(_eligibleServiceIds.Contains);
    }

    /// <summary>Hakkın son kullanım günü (bu gün dahil); süresizse null.</summary>
    // Kural: dilim-08 kabul kriteri 10
    public LocalDate? RewardExpiresOn(LocalDate earnedOn) =>
        RewardValidityDays is { } days ? earnedOn.PlusDays(days) : null;

    private void Apply(LoyaltyProgramDraft draft, Guid? userId, Instant now)
    {
        ArgumentNullException.ThrowIfNull(draft);
        if (draft.StampTarget is < PlatformDefaults.LoyaltyStampTargetMin or > PlatformDefaults.LoyaltyStampTargetMax)
        {
            throw new DomainException("Sadakat hedefi 2–50 olmalı.");
        }

        if (draft.IsEnabled && draft.RewardServiceId is null)
        {
            throw new DomainException("Açık sadakat kuralında hediye hizmet zorunlu.");
        }

        if (draft.EligibleScope == LoyaltyEligibleScope.SelectedServices && draft.EligibleServiceIds.Count == 0)
        {
            throw new DomainException("Seçili hizmetler boş olamaz.");
        }

        if (draft.RewardValidityDays is { } days && !PlatformDefaults.LoyaltyRewardValidityDayOptions.Contains(days))
        {
            throw new DomainException("Hediye geçerliliği 90, 180 veya 365 gün olmalı.");
        }

        IsEnabled = draft.IsEnabled;
        StampTarget = draft.StampTarget;
        RewardServiceId = draft.RewardServiceId;
        EligibleScope = draft.EligibleScope;
        _eligibleServiceIds = draft.EligibleScope == LoyaltyEligibleScope.SelectedServices ? [.. draft.EligibleServiceIds.Distinct()] : [];
        RewardValidityDays = draft.RewardValidityDays;
        UpdatedByUserId = userId;
        UpdatedUtc = now;
    }
}
