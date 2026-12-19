using Omvila.Modules.Customers.Contracts;

namespace Omvila.Modules.Customers.Features.Me;

/// <summary>Sözleşme MeMessageChannelUpdate.</summary>
internal sealed record MeMessageChannelUpdate(Guid? BrandId, MessageChannel? Channel);
