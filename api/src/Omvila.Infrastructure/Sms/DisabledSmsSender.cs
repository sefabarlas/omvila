namespace Omvila.Infrastructure.Sms;

/// <summary>SMS kapalı (<c>Sms:Provider</c> boş; canlıya çıkışta böyle, T-177): mesaj gönderilmez.</summary>
internal sealed class DisabledSmsSender : ISmsSender
{
    public const string Reason = "sms_disabled";

    public Task<SmsSendResult> SendAsync(SmsMessage message, CancellationToken ct) =>
        Task.FromResult(new SmsSendResult(Succeeded: false, ProviderMessageId: null, FailureReason: Reason, IsPermanent: true));
}
