using Omvila.Infrastructure.Email;
using Omvila.Modules.Notifications.Contracts;

namespace Omvila.Modules.Customers.Features.DataExports;

/// <summary>
/// "Tüm verileri dışa aktar" e-postası (owner.data_export_ready; T-121; tasarım EpostaA6, görünüm <see cref="EmailBuilder"/>).
/// Alıcı isteği yapanın verdiği adrestir.
/// </summary>
internal static class DataExportEmail
{
    public const string Subject = "Verileriniz indirilmeye hazır";

    public static EmailMessage Build(string to, string brandName, Uri link, int validityDays) =>
        new EmailBuilder(Subject, $"Bağlantı {validityDays} gün geçerli.")
            .Paragraph($"Merhaba, {brandName} için istediğiniz veri arşivi hazır. Müşteriler, randevular ve ödemeler CSV dosyaları olarak tek arşivdedir.")
            .Summary(EmailTone.Marka, "Bağlantı geçerli", $"{validityDays} gün", "Süre dolunca arşiv silinir")
            .Row("musteriler.csv", "Müşteri kartları")
            .Row("randevular.csv", "Randevular")
            .Row("odemeler.csv", "Tahsilatlar")
            .Button("Arşivi indir", link)
            .Note("Bağlantıyı paylaşmayın; dosyada müşterilerinizin kişisel verileri var. Bu isteği siz yapmadıysanız bize yazın.")
            .Build(to, Subject, NotificationEvents.OwnerDataExportReady);
}
