using Omvila.SharedKernel;

namespace Omvila.Modules.Identity.Contracts;

/// <summary>
/// "Hesabı sil" kodu (OtpChallenge.Purpose AccountDeletion; sözleşme manageRequestAccountDeletionOtp). İşletme sahibinin kapatma talebi
/// (manageRequestBrandClosure, Platform) kodu bununla doğrular: kod kullanıcının kendi giriş numarasına gönderilmiş olmalıdır (R1, T-179).
/// </summary>
public interface IOwnAccountCodes
{
    /// <summary>Kodu doğrular; hatalıysa 422 otp_invalid, süresi dolmuşsa otp_expired, başka numaranın koduysa otp_invalid.</summary>
    /// <param name="userId">Oturumdaki kullanıcı.</param>
    /// <param name="otpId">Kod kaydı.</param>
    /// <param name="code">Altı hane.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<Result> VerifyAsync(Guid userId, Guid otpId, string code, CancellationToken ct);
}
