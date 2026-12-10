using System.Text;
using Microsoft.AspNetCore.Http;
using Microsoft.Extensions.Options;
using Omvila.Infrastructure.Sms;

namespace Omvila.Infrastructure.Tests;

// Kural: T-03 Verimor teslim raporu, a3 madde 18 — X-Verimor-Signature: sha256=<hex> ham gövde üzerinden, sabit zamanlı;
// imzasız, tutmayan veya gizlisi boş 401. Yalnız outbound ve bizim message_custom_id'li son durumlar rapor olur.
public sealed class VerimorSmsDeliveryReportVerifierTests
{
    private const string Secret = "unit_verimor_secret";

    private static readonly VerimorSmsDeliveryReportVerifier Verifier = Create(Secret);

    [Fact]
    public void ValidSignature_ParsesDeliveredAndFailedReports()
    {
        var result = Verify("""
            [
              {"type":"outbound","campaign_id":1,"message_id":"11","message_custom_id":"a1","dest":"90532123****","status":"DELIVERED","gsm_error":"0","sent_at":"2026-12-10T09:00:00.000+03:00","done_at":"2026-12-10T09:00:05.000+03:00"},
              {"type":"outbound","campaign_id":1,"message_id":"12","message_custom_id":"a2","dest":"90532123****","status":"NOT_DELIVERED","gsm_error":"1","sent_at":null,"done_at":"2026-12-10T09:01:00.000+03:00"}
            ]
            """);

        result.Status.ShouldBe(SmsDeliveryReportVerificationStatus.Valid);
        result.Reports.ShouldBe([
            new SmsDeliveryReport("a1", true, null),
            new SmsDeliveryReport("a2", false, "verimor_not_delivered"),
        ]);
    }

    [Fact]
    public void InterimInboundAndForeignRecords_AreSkipped()
    {
        var result = Verify("""
            [
              {"type":"outbound","message_id":"11","message_custom_id":"a1","status":"WAITING"},
              {"type":"outbound","message_id":"12","message_custom_id":"a2","status":"SENT"},
              {"type":"outbound","message_id":"13","message_custom_id":null,"status":"DELIVERED"},
              {"type":"outbound","message_id":"14","message_custom_id":"a4","status":"SOMETHING_NEW"},
              {"type":"inbound","message_id":"15","source_addr":"90532123****","content":"metin"},
              {"type":"outbound","message_id":"16","message_custom_id":"a6","status":"EXPIRED"}
            ]
            """);

        result.Status.ShouldBe(SmsDeliveryReportVerificationStatus.Valid);
        result.Reports.ShouldHaveSingleItem().ShouldBe(new SmsDeliveryReport("a6", false, "verimor_expired"));
    }

    [Fact]
    public void MissingSignature_IsUnauthorized()
    {
        var body = """[{"type":"outbound","message_custom_id":"a1","status":"DELIVERED"}]"""u8;

        Verifier.Verify(new HeaderDictionary(), body).Status.ShouldBe(SmsDeliveryReportVerificationStatus.Unauthorized);
    }

    [Fact]
    public void SignatureOfAnotherBody_IsUnauthorized()
    {
        var headers = new HeaderDictionary
        {
            [VerimorSmsDeliveryReportVerifier.SignatureHeader] =
                VerimorSmsDeliveryReportVerifier.Sign(Secret, """[{"type":"outbound","message_custom_id":"a1","status":"NOT_DELIVERED"}]"""u8),
        };

        Verifier.Verify(headers, """[{"type":"outbound","message_custom_id":"a1","status":"DELIVERED"}]"""u8).Status
            .ShouldBe(SmsDeliveryReportVerificationStatus.Unauthorized);
    }

    [Fact]
    public void SignatureWithAnotherSecret_IsUnauthorized()
    {
        var body = """[{"type":"outbound","message_custom_id":"a1","status":"DELIVERED"}]"""u8;
        var headers = new HeaderDictionary { [VerimorSmsDeliveryReportVerifier.SignatureHeader] = VerimorSmsDeliveryReportVerifier.Sign("other", body) };

        Verifier.Verify(headers, body).Status.ShouldBe(SmsDeliveryReportVerificationStatus.Unauthorized);
    }

    [Fact]
    public void EmptySecret_RejectsEvenMatchingSignature()
    {
        var body = """[{"type":"outbound","message_custom_id":"a1","status":"DELIVERED"}]"""u8;
        var headers = new HeaderDictionary { [VerimorSmsDeliveryReportVerifier.SignatureHeader] = VerimorSmsDeliveryReportVerifier.Sign(string.Empty, body) };

        Create(string.Empty).Verify(headers, body).Status.ShouldBe(SmsDeliveryReportVerificationStatus.Unauthorized);
    }

    [Theory]
    [InlineData("""{"type":"outbound","message_custom_id":"a1","status":"DELIVERED"}""")]
    [InlineData("""[1,2]""")]
    [InlineData("""not json""")]
    public void SignedButUnexpectedBody_IsMalformed(string body) =>
        Verify(body).Status.ShouldBe(SmsDeliveryReportVerificationStatus.Malformed);

    private static VerimorSmsDeliveryReportVerifier Create(string secret) =>
        new(Options.Create(new VerimorSmsProviderOptions { WebhookSecret = secret }));

    private static SmsDeliveryReportVerification Verify(string body)
    {
        var bytes = Encoding.UTF8.GetBytes(body);
        var headers = new HeaderDictionary { [VerimorSmsDeliveryReportVerifier.SignatureHeader] = VerimorSmsDeliveryReportVerifier.Sign(Secret, bytes) };
        return Verifier.Verify(headers, bytes);
    }
}
