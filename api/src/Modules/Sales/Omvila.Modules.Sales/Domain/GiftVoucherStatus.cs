namespace Omvila.Modules.Sales.Domain;

/// <summary>Hediye çekinin durumu (alan-modeli.md § GiftVoucher; C4).</summary>
internal enum GiftVoucherStatus
{
    /// <summary>Kullanılabilir.</summary>
    Active,

    /// <summary>Bakiye bitti ("Kullanıldı").</summary>
    Redeemed,

    /// <summary>Son kullanma günü geçti ("Süresi doldu").</summary>
    Expired,

    /// <summary>Kullanılmadan iptal edildi; satış tahsilatı iade işaretlendi.</summary>
    Cancelled,
}
