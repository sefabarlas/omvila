using System.Globalization;
using System.Net;
using System.Text;
using System.Text.Encodings.Web;
using System.Text.Unicode;

namespace Omvila.Infrastructure.Email;

/// <summary>
/// OMVILA e-postalarının ortak görünümü (tasarım: bildirim-dagitim/Eposta*, brif docs/eposta-tasarim-brifi.md): gri zemin üzerinde
/// 600 px beyaz kart; logo, başlık, paragraflar, özet kutusu, satır listesi, not kutusu, butonlar ve altbilgi. HTML yalnız
/// tablolar ve satır içi stille kurulur (e-posta istemcileri stil sayfası ve CSS değişkeni okumaz); renkler
/// <see cref="EmailColors"/>'tan (tasarım tokenlarından üretilir). Aynı içerik düz metin olarak da yazılır. Değerler HTML'de kaçırılır.
/// </summary>
public sealed class EmailBuilder
{
    /// <summary>İşletmeye giden e-postaların altbilgisi. Bu e-postalar kapatılamaz; tercih cümlesi yazılmaz.</summary>
    public const string OwnerFooter = "OMVILA · İşletme hesabınızla ilgili bilgilendirme.";

    private const string Font = "'Plus Jakarta Sans',Arial,Helvetica,sans-serif";
    private static readonly HtmlEncoder Html = HtmlEncoder.Create(UnicodeRanges.All);

    private readonly string _heading;
    private readonly string _preview;
    private string? _brandName;
    private string? _brandLine;
    private readonly StringBuilder _body = new();
    private readonly StringBuilder _text = new();
    private readonly List<(string Label, string Value)> _rows = [];
    private readonly List<(string Label, Uri Url, bool Primary)> _buttons = [];

    public EmailBuilder(string heading, string preview)
    {
        _heading = heading;
        _preview = preview;
        _text.AppendLine(heading).AppendLine();
    }

    /// <summary>
    /// Müşteriye salon adına giden e-posta (tasarım EpostaOnay): başlıkta OMVILA logosu yerine salonun baş harfleri, adı ve
    /// adres satırı. Gönderen adı <see cref="Build"/>'e ayrıca verilir.
    /// </summary>
    public EmailBuilder ForBrand(string brandName, string? addressLine)
    {
        _brandName = brandName;
        _brandLine = addressLine;
        return this;
    }

    /// <summary>Gövde paragrafı. İlk paragraf başlığın altındaki giriş metnidir.</summary>
    public EmailBuilder Paragraph(string text)
    {
        Flush();
        _body.Append(Cell("18px 32px 0", $"font-size:16px;line-height:24px;color:{EmailColors.Metin}")).Append(E(text)).Append("</td></tr>");
        _text.AppendLine(text).AppendLine();
        return this;
    }

    /// <summary>Öne çıkan özet kutusu: küçük büyük harfli etiket, büyük değer ve isteğe bağlı iki açıklama satırı.</summary>
    public EmailBuilder Summary(EmailTone tone, string label, string value, string? detail = null, string? note = null)
    {
        Flush();
        var (background, color) = tone switch
        {
            EmailTone.Marka => (EmailColors.ZeminMarka, EmailColors.MetinTers),
            EmailTone.Notr => (EmailColors.DurumIptalZemin, EmailColors.DurumIptalMetin),
            _ => (EmailColors.UyariZemin, EmailColors.Uyari),
        };
        _body.Append("<tr><td style=\"padding:20px 32px 0\"><table role=\"presentation\" width=\"100%\" cellpadding=\"0\" cellspacing=\"0\"><tr>")
            .Append(CultureInfo.InvariantCulture, $"<td style=\"padding:24px;border-radius:20px;background:{background};color:{color}\">")
            .Append("<div style=\"font-size:12px;line-height:16px;font-weight:800;letter-spacing:.06em;text-transform:uppercase\">").Append(E(label)).Append("</div>")
            .Append("<div style=\"font-size:40px;line-height:46px;font-weight:800;letter-spacing:-.03em;margin-top:8px\">").Append(E(value)).Append("</div>");
        if (detail is not null)
        {
            _body.Append("<div style=\"font-size:16px;line-height:22px;font-weight:700;margin-top:4px\">").Append(E(detail)).Append("</div>");
        }

        if (note is not null)
        {
            _body.Append("<div style=\"font-size:14px;line-height:20px;margin-top:2px\">").Append(E(note)).Append("</div>");
        }

        _body.Append("</td></tr></table></td></tr>");
        _text.Append(label).Append(": ").AppendLine(value);
        AppendLineIf(detail);
        AppendLineIf(note);
        _text.AppendLine();
        return this;
    }

    /// <summary>Etiket–değer satırı; art arda gelen satırlar tek listede çizilir.</summary>
    public EmailBuilder Row(string label, string value)
    {
        FlushButtons();
        _rows.Add((label, value));
        return this;
    }

    /// <summary>Not kutusu (açık sarı); başlık verilirse küçük büyük harfle üstte yazılır.</summary>
    public EmailBuilder Note(string text, string? title = null)
    {
        Flush();
        _body.Append("<tr><td style=\"padding:16px 32px 0\"><table role=\"presentation\" width=\"100%\" cellpadding=\"0\" cellspacing=\"0\"><tr>")
            .Append(CultureInfo.InvariantCulture, $"<td style=\"padding:14px 16px;border-radius:14px;background:{EmailColors.UyariZemin};color:{EmailColors.Metin};font-size:14px;line-height:20px\">");
        if (title is not null)
        {
            _body.Append(CultureInfo.InvariantCulture, $"<div style=\"font-size:12px;line-height:16px;font-weight:800;letter-spacing:.04em;text-transform:uppercase;color:{EmailColors.Uyari};margin-bottom:4px\">")
                .Append(E(title)).Append("</div>");
        }

        _body.Append(E(text)).Append("</td></tr></table></td></tr>");
        _text.AppendLine(title is null ? text : $"{title}: {text}").AppendLine();
        return this;
    }

    /// <summary>Buton; art arda gelenler yan yana. İlki birincil (koyu yeşil), ikincil buton açık gri.</summary>
    public EmailBuilder Button(string label, Uri url, bool primary = true)
    {
        ArgumentNullException.ThrowIfNull(url);
        FlushRows();
        _buttons.Add((label, url, primary));
        return this;
    }

    public EmailMessage Build(string to, string subject, string eventCode, string footer = OwnerFooter, string? fromName = null)
    {
        Flush();
        _text.AppendLine("--").AppendLine(footer);
        var html = new StringBuilder()
            .Append("<!doctype html><html lang=\"tr\"><head><meta charset=\"utf-8\"><meta name=\"viewport\" content=\"width=device-width\"><title>")
            .Append(E(_heading)).Append("</title></head>")
            .Append(CultureInfo.InvariantCulture, $"<body style=\"margin:0;padding:0;background:{EmailColors.ZeminIkincil};font-family:{Font}\">")
            .Append("<div style=\"display:none;max-height:0;overflow:hidden\">").Append(E(_preview)).Append("</div>")
            .Append(CultureInfo.InvariantCulture, $"<table role=\"presentation\" width=\"100%\" cellpadding=\"0\" cellspacing=\"0\" style=\"background:{EmailColors.ZeminIkincil}\"><tr><td align=\"center\" style=\"padding:28px 12px\">")
            .Append(CultureInfo.InvariantCulture, $"<table role=\"presentation\" width=\"600\" cellpadding=\"0\" cellspacing=\"0\" style=\"width:100%;max-width:600px;background:{EmailColors.ZeminYukseltilmis};border-radius:20px;color:{EmailColors.Metin};font-family:{Font}\">")
            .Append("<tr><td style=\"padding:28px 32px 0\">")
            .Append(Header())
            .Append("</td></tr>")
            .Append("<tr><td style=\"padding:18px 32px 0\"><h1 style=\"margin:0;font-size:28px;line-height:34px;font-weight:800;letter-spacing:-.03em\">")
            .Append(E(_heading)).Append("</h1></td></tr>")
            .Append(_body)
            .Append("<tr><td style=\"height:28px;line-height:28px\">&nbsp;</td></tr>")
            .Append(CultureInfo.InvariantCulture, $"<tr><td style=\"padding:20px 32px;background:{EmailColors.Zemin};border-top:1px solid {EmailColors.Cizgi};border-radius:0 0 20px 20px;font-size:12px;line-height:18px;color:{EmailColors.MetinIkincil}\">")
            .Append(E(footer)).Append("</td></tr></table></td></tr></table></body></html>");
        return new EmailMessage(to, subject, _text.ToString(), html.ToString(), eventCode, fromName);
    }

    // OMVILA e-postasında koyu kare içinde "OM" ve "OMVILA"; salon adına giden e-postada salonun baş harfleri, adı ve adresi.
    private string Header()
    {
        var (badge, background, color) = _brandName is null
            ? ("OM", EmailColors.ZeminMarka, EmailColors.MetinTers)
            : (Initials(_brandName), EmailColors.Avatar2Zemin, EmailColors.Avatar2Metin);
        var header = new StringBuilder()
            .Append(CultureInfo.InvariantCulture, $"<table role=\"presentation\" cellpadding=\"0\" cellspacing=\"0\"><tr><td width=\"36\" height=\"36\" align=\"center\" style=\"width:36px;height:36px;border-radius:10px;background:{background};color:{color};font-size:13px;font-weight:800\">")
            .Append(E(badge)).Append("</td><td style=\"padding-left:10px\">");
        if (_brandName is null)
        {
            header.Append("<div style=\"font-size:15px;font-weight:800;letter-spacing:.04em\">OMVILA</div>");
        }
        else
        {
            header.Append("<div style=\"font-size:15px;font-weight:800\">").Append(E(_brandName)).Append("</div>");
            if (_brandLine is not null)
            {
                header.Append(CultureInfo.InvariantCulture, $"<div style=\"font-size:13px;color:{EmailColors.MetinIkincil}\">").Append(E(_brandLine)).Append("</div>");
            }
        }

        return header.Append("</td></tr></table>").ToString();
    }

    private static string Initials(string name)
    {
        var letters = name.Split(' ', StringSplitOptions.RemoveEmptyEntries).Take(2).Select(w => char.ToUpper(w[0], CultureInfo.GetCultureInfo("tr-TR")));
        return string.Concat(letters);
    }

    private static string E(string value) => Html.Encode(value);

    private static string Cell(string padding, string style) => $"<tr><td style=\"padding:{padding};{style}\">";

    private void AppendLineIf(string? line)
    {
        if (line is not null)
        {
            _text.AppendLine(line);
        }
    }

    private void Flush()
    {
        FlushRows();
        FlushButtons();
    }

    private void FlushRows()
    {
        if (_rows.Count == 0)
        {
            return;
        }

        _body.Append("<tr><td style=\"padding:16px 32px 0\"><table role=\"presentation\" width=\"100%\" cellpadding=\"0\" cellspacing=\"0\">");
        foreach (var (label, value) in _rows)
        {
            var border = $"padding:10px 0;border-bottom:1px solid {EmailColors.Cizgi};font-size:14px;line-height:20px";
            _body.Append(CultureInfo.InvariantCulture, $"<tr><td style=\"{border};color:{EmailColors.MetinIkincil}\">").Append(E(label)).Append("</td>")
                .Append(CultureInfo.InvariantCulture, $"<td align=\"right\" style=\"{border};font-weight:700;text-align:right\">").Append(E(value)).Append("</td></tr>");
            _text.Append(label).Append(": ").AppendLine(value);
        }

        _body.Append("</table></td></tr>");
        _text.AppendLine();
        _rows.Clear();
    }

    private void FlushButtons()
    {
        if (_buttons.Count == 0)
        {
            return;
        }

        _body.Append("<tr><td style=\"padding:22px 32px 0\"><table role=\"presentation\" cellpadding=\"0\" cellspacing=\"0\"><tr>");
        foreach (var (label, url, primary) in _buttons)
        {
            var (background, color) = primary ? (EmailColors.Marka, EmailColors.MarkaUstu) : (EmailColors.ZeminIkincil, EmailColors.Metin);
            _body.Append(CultureInfo.InvariantCulture, $"<td style=\"padding-right:8px\"><a href=\"{WebUtility.HtmlEncode(url.AbsoluteUri)}\" ")
                .Append(CultureInfo.InvariantCulture, $"style=\"display:inline-block;padding:12px 18px;border-radius:12px;background:{background};color:{color};font-size:15px;line-height:20px;font-weight:700;text-decoration:none\">")
                .Append(E(label)).Append("</a></td>");
            _text.Append(label).Append(": ").AppendLine(url.AbsoluteUri);
        }

        _body.Append("</tr></table></td></tr>");
        _text.AppendLine();
        _buttons.Clear();
    }
}
