using System.Net;
using Omvila.Infrastructure.Http;

namespace Omvila.Infrastructure.Tests;

// Kural: guvenlik-kvkk.md § Hız sınırı — IP başına sınırda IPv6 adresleri /64 önekine göre sayılır (tek bir /64 sınırsız
// anahtar vermez); IPv4 ve IPv4'e eşlenmiş IPv6 tam adresle.
public sealed class ClientIpPartitionTests
{
    [Fact]
    public void Ipv4_IsKeyedByFullAddress()
    {
        ClientIpPartition.Key(IPAddress.Parse("203.0.113.7")).ShouldBe("203.0.113.7");
        ClientIpPartition.Key(IPAddress.Parse("203.0.113.8")).ShouldBe("203.0.113.8");
    }

    [Fact]
    public void Ipv4MappedIpv6_IsKeyedAsIpv4()
    {
        ClientIpPartition.Key(IPAddress.Parse("::ffff:203.0.113.7")).ShouldBe("203.0.113.7");
    }

    [Fact]
    public void Ipv6_SameSlash64_SharesKey()
    {
        var a = ClientIpPartition.Key(IPAddress.Parse("2001:db8:1234:5678::1"));
        var b = ClientIpPartition.Key(IPAddress.Parse("2001:db8:1234:5678:ffff:eeee:dddd:cccc"));

        a.ShouldBe(b);
        a.ShouldBe("2001:db8:1234:5678::/64");
    }

    [Fact]
    public void Ipv6_DifferentSlash64_HasDifferentKey()
    {
        ClientIpPartition.Key(IPAddress.Parse("2001:db8:1234:5679::1")).ShouldBe("2001:db8:1234:5679::/64");
    }

    [Fact]
    public void Ipv6_ScopeIdIsIgnored()
    {
        ClientIpPartition.Key(IPAddress.Parse("fe80::1%3")).ShouldBe(ClientIpPartition.Key(IPAddress.Parse("fe80::2%7")));
    }

    [Fact]
    public void MissingAddress_IsUnknown() => ClientIpPartition.Key(null).ShouldBe("unknown");
}
