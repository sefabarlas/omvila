using System.Net;
using System.Net.Sockets;

namespace Omvila.Infrastructure.Http;

/// <summary>
/// IP başına hız sınırının bölüm anahtarı (guvenlik-kvkk.md § Hız sınırı). IPv6'da bir istemci genellikle bütün bir /64'e
/// sahiptir; tam adresle bölümlemek sınırsız anahtar verir. Bu yüzden IPv6 /64 önekiyle, IPv4 ve IPv4'e eşlenmiş IPv6
/// tam adresle sayılır.
/// </summary>
public static class ClientIpPartition
{
    public static string Key(IPAddress? address)
    {
        if (address is null)
        {
            return "unknown";
        }

        if (address.IsIPv4MappedToIPv6)
        {
            address = address.MapToIPv4();
        }

        if (address.AddressFamily != AddressFamily.InterNetworkV6)
        {
            return address.ToString();
        }

        var bytes = address.GetAddressBytes();
        Array.Clear(bytes, 8, 8);
        return $"{new IPAddress(bytes)}/64";
    }
}
