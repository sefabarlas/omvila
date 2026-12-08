namespace Omvila.Modules.Sales.Domain;

/// <summary>Tahsilat yöntemi (alan-modeli.md § Payment). Card salonun kendi POS'udur; OMVILA kart ödemesi almaz.</summary>
internal enum PaymentMethod
{
    Cash,
    Card,
    Transfer,
    PackageRedemption,

    /// <summary>Sadakat hediyesi kalemi (0 TL'lik kayıt; C6).</summary>
    LoyaltyReward,
}
