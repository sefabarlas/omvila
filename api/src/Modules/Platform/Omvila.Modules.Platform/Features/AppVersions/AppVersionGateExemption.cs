namespace Omvila.Modules.Platform.Features.AppVersions;

/// <summary>Ucu 426 denetiminden muaf tutar (publicGetAppVersionPolicy: güncelleme ekranı kuralı okuyabilmeli).</summary>
internal sealed class AppVersionGateExemption
{
    public static readonly AppVersionGateExemption Instance = new();

    private AppVersionGateExemption()
    {
    }
}
