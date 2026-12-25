using System.Text.Json.Serialization;
using Omvila.Infrastructure.WhatsApp;

namespace Omvila.Modules.Identity.Features.ManageSession;

/// <summary>Sözleşme ManageSession.</summary>
internal sealed record ManageSessionResponse(
    SessionUser User,
    SessionBrand Brand,
    SessionMembership Membership,
    IReadOnlyList<string> Permissions,
    IReadOnlyList<SessionBranch> Branches,
    SessionSubscription Subscription,
    SessionSmsCredits? SmsCredits,
    BrandMessageChannels MessageChannels,
    bool GoogleCalendarEnabled,
    [property: JsonIgnore(Condition = JsonIgnoreCondition.Never)] SessionSuspension? Suspension);
