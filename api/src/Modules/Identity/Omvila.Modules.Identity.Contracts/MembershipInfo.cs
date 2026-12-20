namespace Omvila.Modules.Identity.Contracts;

/// <summary>Personel listesinde gösterilen üyelik özeti.</summary>
/// <param name="Role">Owner, BranchManager, Staff.</param>
/// <param name="Status">Invited ("Davet gönderildi"), Active, Disabled.</param>
/// <param name="PhoneMasked">0532 *** ** 05.</param>
/// <param name="PhoneE164">Tam numara; yalnız staff.manage izniyle istemciye gider (T-182).</param>
public sealed record MembershipInfo(string Role, string Status, string PhoneMasked, string PhoneE164);
