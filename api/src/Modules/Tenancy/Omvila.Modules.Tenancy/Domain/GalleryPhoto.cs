namespace Omvila.Modules.Tenancy.Domain;

/// <summary>Salon galerisinde bir fotoğraf (T-165): kimlik dosya kimliğidir, adres herkese açık uca gider.</summary>
internal sealed record GalleryPhoto(Guid Id, string Url);
