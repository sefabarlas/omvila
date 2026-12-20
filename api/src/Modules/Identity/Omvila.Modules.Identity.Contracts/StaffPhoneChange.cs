namespace Omvila.Modules.Identity.Contracts;

/// <summary>Personelin giriş telefonunun değişmesi (T-182; sözleşme StaffUpdate.phone).</summary>
/// <param name="BrandId">Marka.</param>
/// <param name="BrandName">Davet SMS'indeki salon adı.</param>
/// <param name="StaffId">Personel.</param>
/// <param name="PhoneE164">Yeni numara.</param>
/// <param name="FullName">Yeni kullanıcı oluşursa adı.</param>
/// <param name="SendInvite">"Davet SMS'i gönder".</param>
public sealed record StaffPhoneChange(Guid BrandId, string BrandName, Guid StaffId, string PhoneE164, string FullName, bool SendInvite);
