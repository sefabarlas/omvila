using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Contracts;

/// <summary>Bir çekten düşülecek tutar.</summary>
/// <param name="GiftVoucherId">Çek.</param>
/// <param name="Amount">Tutar (sıfırdan büyük, randevunun para biriminde).</param>
public sealed record GiftVoucherUse(Guid GiftVoucherId, Money Amount);
