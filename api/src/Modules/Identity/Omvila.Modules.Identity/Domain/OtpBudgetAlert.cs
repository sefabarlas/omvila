using NodaTime;
using Omvila.Modules.Identity.Contracts;

namespace Omvila.Modules.Identity.Domain;

/// <summary>
/// Platform geneli OTP bütçesi alarmının son gönderimi (T-167): pencere ve düzey başına tek satır. Alarm, son gönderimden bu
/// yana pencere süresi geçmediyse yeniden gönderilmez. Satır koşullu upsert ile yazılır (OtpBudget); markaya ait değildir.
/// </summary>
internal sealed class OtpBudgetAlert
{
    private OtpBudgetAlert()
    {
    }

    public OtpBudgetWindow WindowKind { get; private set; }

    public OtpBudgetLevel Level { get; private set; }

    public Instant LastAlertUtc { get; private set; }
}
