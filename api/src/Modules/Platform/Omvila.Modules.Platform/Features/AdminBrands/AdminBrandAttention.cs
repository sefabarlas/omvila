namespace Omvila.Modules.Platform.Features.AdminBrands;

/// <summary>Sözleşme AdminBrandAttention: dikkat işareti ve nedenini yazan değerler; işaretle ilgisi olmayan alan yazılmaz.</summary>
internal sealed record AdminBrandAttention(
    string Reason,
    int? Days = null,
    IReadOnlyList<string>? MissingSteps = null,
    bool? HasAppointments = null,
    int? RecentAppointmentCount = null,
    double? WeeklyAppointmentAverage = null,
    int? FailedMessageCount = null,
    int? AttemptedMessageCount = null);
