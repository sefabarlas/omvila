using Microsoft.EntityFrameworkCore;
using Omvila.Modules.Identity.Contracts;
using Omvila.Modules.Identity.Domain;
using Omvila.Modules.Identity.Infrastructure;

namespace Omvila.Modules.Identity.Security;

internal sealed class UserProfiles(IdentityDbContext db) : IUserProfiles
{
    public string? ValidateFullName(string? input, out string normalized)
    {
        normalized = PersonName.Normalize(input);
        return PersonName.Validate(normalized);
    }

    // users markaya ait değildir (RLS yok); kimlik jetondan gelir.
    public Task<string?> GetPhoneAsync(Guid userId, CancellationToken ct) =>
        db.Users.AsNoTracking().Where(u => u.Id == userId).Select(u => (string?)u.PhoneE164).SingleOrDefaultAsync(ct);

    public async Task RenameAsync(Guid userId, string fullName, CancellationToken ct)
    {
        if (PersonName.Validate(fullName) is not null || !string.Equals(PersonName.Normalize(fullName), fullName, StringComparison.Ordinal))
        {
            throw new ArgumentException("Ad doğrulanmış ve normalleştirilmiş olmalı.", nameof(fullName));
        }

        var user = await db.Users.SingleAsync(u => u.Id == userId, ct);
        user.Rename(fullName);
        await db.SaveChangesAsync(ct);
    }
}
