namespace Omvila.Modules.Tenancy.Features.MyProfile;

/// <summary>Sözleşme MyProfile.</summary>
internal sealed record MyProfileResponse(
    Guid StaffId,
    string FullName,
    string? Title,
    string? PhotoUrl,
    string Phone,
    bool CanEditTitle,
    string Version);
