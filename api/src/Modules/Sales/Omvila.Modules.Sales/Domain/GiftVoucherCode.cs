using System.Security.Cryptography;
using System.Text;

namespace Omvila.Modules.Sales.Domain;

/// <summary>
/// Hediye çeki kodu (dilim-09 § Kapsam): 8 karakter, karışmayan harf ve rakamlar (0, O, 1, I yok); "7K4M-Q2PX" biçiminde gösterilir.
/// Arama büyük/küçük harf, boşluk ve tireden bağımsızdır. Benzersizlik marka içinde veritabanı indeksiyle sağlanır.
/// </summary>
internal class GiftVoucherCode
{
    public const int Length = 8;

    public const string Alphabet = "23456789ABCDEFGHJKLMNPQRSTUVWXYZ";

    public virtual string New() => RandomNumberGenerator.GetString(Alphabet, Length);

    /// <summary>Gösterim biçimi: dört karakterden sonra tire.</summary>
    public static string Display(string code)
    {
        ArgumentNullException.ThrowIfNull(code);
        return code.Length == Length ? $"{code[..4]}-{code[4..]}" : code;
    }

    /// <summary>Girilen kodu saklanan biçime çevirir (büyük harf, boşluk ve tire yok); biçime uymuyorsa null.</summary>
    public static string? Normalize(string? input)
    {
        if (string.IsNullOrWhiteSpace(input))
        {
            return null;
        }

        var builder = new StringBuilder(Length);
        foreach (var ch in input)
        {
            if (ch is '-' or ' ')
            {
                continue;
            }

            var upper = char.ToUpperInvariant(ch);
            if (!Alphabet.Contains(upper, StringComparison.Ordinal))
            {
                return null;
            }

            builder.Append(upper);
        }

        return builder.Length == Length ? builder.ToString() : null;
    }

    /// <summary>Kod parçası araması için büyük harf ve tiresiz/boşluksuz metin.</summary>
    public static string Fragment(string input)
    {
        ArgumentNullException.ThrowIfNull(input);
        return new string([.. input.Where(c => c is not ('-' or ' ')).Select(char.ToUpperInvariant)]);
    }
}
