namespace Omvila.Modules.Scheduling.Features.CustomerSms;

/// <summary>Sözleşme CustomerSmsOptions ("SMS gönder" penceresi).</summary>
/// <param name="CreditBalance">Kalan SMS kontörü.</param>
/// <param name="Templates">Şablonlar sabit sırada (hatırlatma, bağlantı, kapora).</param>
internal sealed record CustomerSmsOptions(int CreditBalance, IReadOnlyList<CustomerSmsTemplateOption> Templates);
