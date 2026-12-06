namespace Omvila.Modules.Scheduling.Features.Appointments;

/// <summary>Sözleşme Money girdisi; alanlar eksik gelebilir (biçim denetimi uçta).</summary>
/// <param name="AmountMinor">Kuruş.</param>
/// <param name="Currency">Para birimi (TRY).</param>
internal sealed record ManageMoneyInput(long? AmountMinor, string? Currency);
