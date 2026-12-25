namespace Omvila.Infrastructure.Security;

/// <summary>Uç, marka askıdayken de çalışır (api-kurallari.md § Askıdaki marka). İşaretsiz manage ucu askıda 403 brand_suspended döner.</summary>
public sealed record AllowedWhileSuspendedMetadata;
