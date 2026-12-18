using Microsoft.EntityFrameworkCore;
using Omvila.Modules.Identity.Contracts;
using Omvila.Modules.Identity.Domain;
using Omvila.Modules.Identity.Infrastructure;
using Omvila.SharedKernel;

namespace Omvila.Modules.Identity.Security;

/// <summary><see cref="IOwnAccountCodes"/>: amaç AccountDeletion, telefon kullanıcının kendi numarası.</summary>
internal sealed class OwnAccountCodes(IdentityDbContext db, OtpService otp) : IOwnAccountCodes
{
    public async Task<Result> VerifyAsync(Guid userId, Guid otpId, string code, CancellationToken ct)
    {
        var phone = await db.Users.Where(u => u.Id == userId && u.IsActive).Select(u => u.PhoneE164).SingleOrDefaultAsync(ct);
        if (phone is null)
        {
            return Error.Unauthorized();
        }

        var verified = await otp.VerifyAsync(otpId, code, OtpPurpose.AccountDeletion, ct);
        if (!verified.IsSuccess)
        {
            return verified.Error;
        }

        return string.Equals(verified.Value.PhoneE164, phone, StringComparison.Ordinal)
            ? Result.Success()
            : Error.Unprocessable(ErrorCodes.OtpInvalid);
    }
}
