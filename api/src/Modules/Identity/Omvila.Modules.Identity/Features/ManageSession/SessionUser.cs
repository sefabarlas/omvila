namespace Omvila.Modules.Identity.Features.ManageSession;

internal sealed record SessionUser(Guid Id, string FullName, string PhoneMasked, string[] SeenHints);
