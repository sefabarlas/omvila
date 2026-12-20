using System.Text.RegularExpressions;
using Microsoft.AspNetCore.Routing;
using Microsoft.Extensions.DependencyInjection;
using Omvila.Infrastructure.Security;
using Omvila.TestKit;

namespace Omvila.Api.IntegrationTests;

// Kural: dilim-01 kabul kriterleri 13 (Staff ile ayar 403; şube yöneticisi başka şubeye 404) ve 14 (otomatik izolasyon:
// başka markanın kimlikleri her uçta 404), roller-yetkiler.md § Uygulama kuralları (izin yoksa 403, başka şube 404),
// ADR-0006. Uç listesi uygulamadan okunur: yeni uç eklenince bu testler onu da kapsar.
[Trait("Category", "Integration")]
[Collection(PostgresTests.Name)]
public sealed partial class IsolationAndPermissionTests(PostgresFixture db) : IAsyncLifetime
{
    private OmvilaApiFactory _factory = null!;
    private ManageApi _api = null!;
    private string _defne = null!;
    private Dictionary<string, string> _kaanIds = null!;
    private Dictionary<string, string> _defneIds = null!;
    private int _requests;

    public async ValueTask InitializeAsync()
    {
        await ManageApi.ResetAsync(db);
        _factory = new OmvilaApiFactory(db);
        _api = new ManageApi(_factory, db);
        _defne = await _api.SignupAsync("+905324187705", "Kuaför Defne");
        _defneIds = await SeedBrandAsync(_defne);
        var kaan = await _api.SignupAsync("+905330000001", "Berber Kaan");
        _kaanIds = await SeedBrandAsync(kaan);
    }

    public async ValueTask DisposeAsync() => await _factory.DisposeAsync();

    [Fact]
    public async Task EveryManageEndpointWithAnId_Returns404_ForAnotherBrandsIds()
    {
        var failures = new List<string>();
        var endpoints = ManageEndpoints().Where(e => RouteParameters(e.Pattern).Any(p => !PlatformParameters.ContainsKey(p))).ToList();
        endpoints.Count.ShouldBeGreaterThanOrEqualTo(19, "kimlikli manage uçları bulunamadı");
        foreach (var (method, pattern) in endpoints)
        {
            var path = Fill(pattern, _kaanIds);
            var result = await SendAsync(method, path, _defne);
            if (result.Status != 404)
            {
                failures.Add($"{method} {pattern} → {result.Status}");
            }
        }

        foreach (var path in new[]
                 {
                     $"/api/v1/manage/services?branchId={_kaanIds["branchId"]}", $"/api/v1/manage/staff?branchId={_kaanIds["branchId"]}",
                     $"/api/v1/manage/approval-queue?branchId={_kaanIds["branchId"]}",
                 })
        {
            var result = await SendAsync("GET", path, _defne);
            if (result.Status != 404)
            {
                failures.Add($"GET {path} → {result.Status}");
            }
        }

        failures.ShouldBeEmpty();
    }

    [Fact]
    public async Task ListEndpoints_NeverReturnAnotherBrandsIds()
    {
        var foreign = _kaanIds.Values.ToHashSet(StringComparer.Ordinal);
        foreach (var (method, pattern) in ManageEndpoints().Where(e => string.Equals(e.Method, "GET", StringComparison.Ordinal)))
        {
            var result = await SendAsync(method, Fill(pattern, _defneIds), _defne);
            var leaked = foreign.Where(id => result.Text.Contains(id, StringComparison.OrdinalIgnoreCase)).ToList();
            leaked.ShouldBeEmpty($"{pattern} başka markanın kimliğini döndü");
        }
    }

    [Fact]
    public async Task StaffRole_GetsForbidden_OnEveryEndpointItsRoleLacks()
    {
        var staffToken = await _api.AddMemberAndSignInAsync(_defne, "+905382741905", "Staff", _defneIds["branchId"]);
        var granted = (await _api.GetAsync("/api/v1/manage/session", staffToken)).Body.GetProperty("permissions")
            .EnumerateArray().Select(p => p.GetString()!).ToHashSet(StringComparer.Ordinal);
        var failures = new List<string>();

        var denied = ManageEndpointsWithPermission().Where(e => !granted.Contains(e.Permission)).ToList();
        denied.Count.ShouldBeGreaterThanOrEqualTo(15, "personelin izni olmayan uçlar bulunamadı");
        foreach (var (method, pattern, permission) in denied)
        {
            var result = await SendAsync(method, Fill(pattern, _defneIds), staffToken);
            if (result.Status != 403)
            {
                failures.Add($"{method} {pattern} ({permission}) → {result.Status}");
            }
        }

        failures.ShouldBeEmpty();
        (await SendAsync("PUT", "/api/v1/manage/brand/settings", staffToken)).Status.ShouldBe(403, "kabul kriteri 13");
    }

    [Fact]
    public async Task BranchManager_OtherBranchIsNotFound_OnEveryBranchScopedEndpoint()
    {
        var kadikoy = await PostIdAsync(_defne, "/api/v1/manage/branches", new { name = "Kadıköy", addressLine = "Cad. 1", district = "Kadıköy", city = "İstanbul" });
        var manager = await _api.AddMemberAndSignInAsync(_defne, "+905383333333", "BranchManager", kadikoy);
        var failures = new List<string>();

        // Yönetici Merkez'i (defneIds.branchId) görmez: şubeye bağlı her uçta 404 (varlık sızdırılmaz).
        foreach (var (method, pattern) in ManageEndpoints().Where(e => RouteParameters(e.Pattern).Contains("branchId", StringComparer.Ordinal)))
        {
            var result = await SendAsync(method, Fill(pattern, _defneIds), manager);
            if (result.Status is not (404 or 403))
            {
                failures.Add($"{method} {pattern} → {result.Status}");
            }
            else if (string.Equals(method, "GET", StringComparison.Ordinal) && result.Status != 404)
            {
                failures.Add($"{method} {pattern} → {result.Status} (okuma 404 olmalı)");
            }
        }

        failures.ShouldBeEmpty();
        (await SendAsync("GET", $"/api/v1/manage/branches/{_defneIds["branchId"]}", manager)).Status.ShouldBe(404, "kabul kriteri 13");
    }

    // Markaya ait olmayan rota parametreleri (platform verisi; her marka aynı değeri kullanır). hint: kullanıcının ipucu adı (T-184).
    private static readonly Dictionary<string, string> PlatformParameters = new(StringComparer.Ordinal)
    {
        ["industryCode"] = "hair_salon",
        ["hint"] = "CalendarSwipe",
    };

    private IEnumerable<(string Method, string Pattern)> ManageEndpoints() =>
        ManageEndpointsWithPermission().Select(e => (e.Method, e.Pattern)).Concat(RouteEndpoints()
            .Where(e => e.Metadata.GetMetadata<PermissionMetadata>() is null)
            .SelectMany(e => Methods(e).Select(m => (m, e.RoutePattern.RawText!))))
            .Distinct();

    private IEnumerable<(string Method, string Pattern, string Permission)> ManageEndpointsWithPermission() =>
        RouteEndpoints()
            .Where(e => e.Metadata.GetMetadata<PermissionMetadata>() is not null)
            .SelectMany(e => Methods(e).Select(m => (m, e.RoutePattern.RawText!, e.Metadata.GetMetadata<PermissionMetadata>()!.Permission)));

    // Kimlik doğrulama uçları (/manage/auth) kapsam dışıdır: marka verisi taşımazlar.
    private IEnumerable<RouteEndpoint> RouteEndpoints()
    {
        using var _ = _factory.CreateClient();
        return _factory.Services.GetServices<EndpointDataSource>().SelectMany(s => s.Endpoints).OfType<RouteEndpoint>()
            .Where(e => e.RoutePattern.RawText?.StartsWith("/api/v1/manage/", StringComparison.Ordinal) == true
                && !e.RoutePattern.RawText.StartsWith("/api/v1/manage/auth/", StringComparison.Ordinal));
    }

    private static IEnumerable<string> Methods(RouteEndpoint e) =>
        e.Metadata.GetMetadata<Microsoft.AspNetCore.Routing.HttpMethodMetadata>()?.HttpMethods ?? [];

    private static IEnumerable<string> RouteParameters(string pattern) => RouteParameter().Matches(pattern).Select(m => m.Groups["name"].Value);

    private static string Fill(string pattern, Dictionary<string, string> ids) =>
        RouteParameter().Replace(pattern, m => ids.TryGetValue(m.Groups["name"].Value, out var id) || PlatformParameters.TryGetValue(m.Groups["name"].Value, out id)
            ? id
            : throw new InvalidOperationException($"Test verisinde '{m.Groups["name"].Value}' yok: {pattern} için SeedBrandAsync'e ekleyin."));

    private async Task<(int Status, string Text)> SendAsync(string method, string path, string token)
    {
        var headers = new Dictionary<string, string>(StringComparer.Ordinal)
        {
            ["If-Match"] = "W/\"1\"",
            ["Idempotency-Key"] = $"0193a8f0-0000-7000-8000-{++_requests:D12}",
        };
        var body = method is "GET" or "DELETE" ? null : new { };
        var result = await _api.SendAsync(new HttpMethod(method), path, body, token, headers);
        return (result.Status, result.Body.ValueKind == System.Text.Json.JsonValueKind.Undefined ? string.Empty : result.Body.GetRawText());
    }

    // Her markaya ait rota parametresi için bir kimlik: şube, kategori, hizmet, personel, özel gün, izin, müşteri kartı, randevu,
    // kapıda sıra bileti.
    // İki marka aynı numarayı ekler: global kişi ortaktır, kartlar ayrıdır.
    private async Task<Dictionary<string, string>> SeedBrandAsync(string token)
    {
        var ids = await SeedBrandDataAsync(token);
        ids["userId"] = (await _api.GetAsync("/api/v1/manage/session", token)).Body.GetProperty("user").GetProperty("id").GetString()!;
        return ids;
    }

    private async Task<Dictionary<string, string>> SeedBrandDataAsync(string token)
    {
        var session = (await _api.GetAsync("/api/v1/manage/session", token)).Body;
        var branchId = session.GetProperty("branches")[0].GetProperty("id").GetString()!;
        var ownerStaffId = session.GetProperty("membership").GetProperty("staffId").GetString()!;
        var categoryId = await PostIdAsync(token, "/api/v1/manage/service-categories", new { name = "Saç" });
        var serviceId = await PostIdAsync(token, "/api/v1/manage/services", new
        {
            categoryId,
            name = "Saç kesimi",
            durationMinutes = 45,
            price = new { amountMinor = 45000, currency = "TRY" },
            priceDisplay = "Fixed",
            deposit = new { mode = "Inherit" },
            isOnlineBookable = true,
            staffIds = new[] { ownerStaffId },
        });
        var staffId = await PostIdAsync(token, "/api/v1/manage/staff",
            new { fullName = "Mert Demir", role = "Staff", calendarColor = "#B4532A", branchIds = new[] { branchId }, sendInvite = false });
        var overrideId = await PostIdAsync(token, $"/api/v1/manage/branches/{branchId}/overrides", new { fromDate = "2027-01-01", kind = "Holiday", isClosed = true });
        var brandCustomerId = await PostIdAsync(token, "/api/v1/manage/customers", new { fullName = "Selin Öztürk", phone = "+905550004418" });
        var appointment = await _api.SendAsync(HttpMethod.Post, "/api/v1/manage/appointments", new
        {
            branchId,
            brandCustomerId,
            channel = "Phone",
            startUtc = "2026-12-03T10:00:00Z",
            items = new[] { new { serviceId, staffId = ownerStaffId } },
            notifyCustomer = false,
            allowOutsideWorkingHours = true,
        }, token, new Dictionary<string, string>(StringComparer.Ordinal) { ["Idempotency-Key"] = $"0193a8f0-0000-7000-8000-{++_requests:D12}" });
        appointment.Status.ShouldBe(201, appointment.Body.ToString());
        var appointmentId = appointment.Body.GetProperty("appointment").GetProperty("id").GetString()!;

        // Değerlendirme: tamamla ucu (T-88) ve /d/ gönderimi bu testin konusu değil; satır doğrudan yazılır.
        var brandId = session.GetProperty("brand").GetProperty("id").GetString()!;
        var (packageId, customerPackageId) = await SeedPackageAsync(token, serviceId, branchId, ownerStaffId, brandCustomerId);
        return new Dictionary<string, string>(StringComparer.Ordinal)
        {
            ["invoiceId"] = await SeedInvoiceAsync(brandId),
            ["photoId"] = await SeedGalleryPhotoAsync(token),
            ["importId"] = await PreviewImportAsync(token),
            ["entryId"] = await WaitlistEntryAsync(token, branchId, brandCustomerId, serviceId),
            ["packageId"] = packageId,
            ["customerPackageId"] = customerPackageId,
            ["usageId"] = await SeedSessionUsageAsync(brandId, customerPackageId, appointmentId),
            ["branchId"] = branchId,
            ["brandCustomerId"] = brandCustomerId,
            ["appointmentId"] = appointmentId,
            ["reviewId"] = await SeedReviewAsync(brandId, branchId, appointmentId, brandCustomerId),
            ["categoryId"] = categoryId,
            ["serviceId"] = serviceId,
            ["staffId"] = staffId,
            ["overrideId"] = overrideId,
            ["timeOffId"] = await SeedTimeOffAsync(token, staffId),
            ["ticketId"] = await PostIdAsync(token, "/api/v1/manage/walk-in-tickets", new { branchId, fullName = "Okan Er" }),
            ["giftVoucherId"] = await SeedGiftVoucherAsync(token, branchId),
            ["productId"] = await SeedProductAsync(token, branchId),
            ["productSaleId"] = await SeedProductSaleAsync(token, branchId),
        };
    }

    private Task<string> SeedReviewAsync(string brandId, string branchId, string appointmentId, string brandCustomerId) =>
        _api.ScalarAsync<string>($"""
            INSERT INTO reviews.reviews (id, brand_id, branch_id, appointment_id, brand_customer_id, rating, service_names, is_published, created_utc)
            VALUES (gen_random_uuid(), '{brandId}', '{branchId}', '{appointmentId}', '{brandCustomerId}', 4, ARRAY['Saç kesimi'], true, now())
            RETURNING id::text
            """);

    // Seans kullanımı: "Seans geri ver" ucunun usageId'si (T-164); izolasyon testi için satır doğrudan yazılır.
    private Task<string> SeedSessionUsageAsync(string brandId, string customerPackageId, string appointmentId) =>
        _api.ScalarAsync<string>($"""
            INSERT INTO sales.package_session_usages (id, brand_id, customer_package_item_id, appointment_id, appointment_item_id, used_utc)
            SELECT gen_random_uuid(), '{brandId}', id, '{appointmentId}', gen_random_uuid(), now()
            FROM sales.customer_package_items WHERE customer_package_id = '{customerPackageId}' LIMIT 1
            RETURNING id::text
            """);

    // Fatura: fiyatlı planda AdvanceSubscriptionStatuses keser (T-118); izolasyon testi için satır doğrudan yazılır.
    private Task<string> SeedInvoiceAsync(string brandId) =>
        _api.ScalarAsync<string>($"""
            INSERT INTO platform.subscription_invoices (id, brand_id, subscription_id, invoice_number, period_start, period_end, amount_minor, tax_minor, currency, status, issued_utc, due_on)
            SELECT gen_random_uuid(), brand_id, id, 'OMV-2026-' || right(replace(brand_id::text, '-', ''), 6), current_period_start, current_period_end, 100000, 0, 'TRY', 'Issued', now(), current_period_start
            FROM platform.subscriptions WHERE brand_id = '{brandId}'
            RETURNING id::text
            """);

    // İçe aktarma önizlemesi (çok parçalı CSV); commit ucunun importId'si.
    private async Task<string> PreviewImportAsync(string token)
    {
        using var csv = new MultipartFormDataContent { { new StringContent("Ad;Telefon\nDerya Şahin;05550002118\n"), "file", "musteriler.csv" } };
        var import = await _api.SendRawAsync(HttpMethod.Post, "/api/v1/manage/customers/imports", csv, token,
            new Dictionary<string, string>(StringComparer.Ordinal) { ["Idempotency-Key"] = $"0193a8f0-0000-7000-8000-{++_requests:D12}" });
        import.Status.ShouldBe(201, import.Text);
        return import.Json.GetProperty("importId").GetString()!;
    }

    private Task<string> WaitlistEntryAsync(string token, string branchId, string brandCustomerId, string serviceId) =>
        PostIdAsync(token, "/api/v1/manage/waitlist", new
        {
            branchId,
            brandCustomerId,
            preferences = new { serviceIds = new[] { serviceId }, acceptOtherStaff = true, dates = Array.Empty<string>(), timeWindows = Array.Empty<string>() },
        });

    /// <summary>Paket tanımı ve müşteriye satılmış paketi (packageId, customerPackageId).</summary>
    private async Task<(string PackageId, string CustomerPackageId)> SeedPackageAsync(
        string token, string serviceId, string branchId, string staffId, string brandCustomerId)
    {
        var packageId = await PostIdAsync(token, "/api/v1/manage/packages", new
        {
            name = "Kesim paketi",
            price = new { amountMinor = 120000, currency = "TRY" },
            items = new[] { new { serviceId, sessionCount = 3 } },
            validityDays = 90,
            isAvailableAllBranches = true,
            isActive = true,
        });
        var customerPackageId = await PostIdAsync(token, $"/api/v1/manage/customers/{brandCustomerId}/packages",
            new { packageId, branchId, soldByStaffId = staffId, paymentMethod = "Cash" });
        return (packageId, customerPackageId);
    }

    private Task<string> SeedProductAsync(string token, string branchId) =>
        PostIdAsync(token, "/api/v1/manage/products", new
        {
            name = "Onarıcı şampuan 250 ml",
            price = new { amountMinor = 42000, currency = "TRY" },
            initialStock = new { branchId, quantity = 3 },
        });

    private async Task<string> SeedTimeOffAsync(string token, string staffId) =>
        (await _api.SendAsync(HttpMethod.Post, $"/api/v1/manage/staff/{staffId}/time-off",
            new { type = "Leave", isAllDay = true, fromDate = "2026-12-02" }, token)).Body.GetProperty("timeOff").GetProperty("id").GetString()!;

    private async Task<string> SeedProductSaleAsync(string token, string branchId)
    {
        var productId = await PostIdAsync(token, "/api/v1/manage/products", new { name = "Saç maskesi", price = new { amountMinor = 38000, currency = "TRY" } });
        return await PostIdAsync(token, "/api/v1/manage/product-sales", new
        {
            branchId,
            lines = new[] { new { productId, quantity = 1 } },
            payments = new[] { new { method = "Cash", amount = new { amountMinor = 38000, currency = "TRY" } } },
        });
    }

    private Task<string> SeedGiftVoucherAsync(string token, string branchId) =>
        PostIdAsync(token, "/api/v1/manage/gift-vouchers", new { branchId, amount = new { amountMinor = 100000, currency = "TRY" }, validityDays = 365, paymentMethod = "Cash" });

    private async Task<string> PostIdAsync(string token, string path, object body)
    {
        var result = await _api.SendAsync(HttpMethod.Post, path, body, token,
            new Dictionary<string, string>(StringComparer.Ordinal) { ["Idempotency-Key"] = $"0193a8f0-0000-7000-8000-{++_requests:D12}" });
        result.Status.ShouldBe(201, $"{path}: {result.Body}");
        return result.Body.GetProperty("id").GetString()!;
    }

    // Galeri fotoğrafı (T-165): çok parçalı ekleme ucu markanın sürümünü (If-Match) ister.
    private async Task<string> SeedGalleryPhotoAsync(string token)
    {
        var etag = (await _api.GetAsync("/api/v1/manage/brand", token)).ETag!;
        using var bitmap = new SkiaSharp.SKBitmap(800, 600);
        bitmap.Erase(new SkiaSharp.SKColor(20, 133, 122));
        using var data = bitmap.Encode(SkiaSharp.SKEncodedImageFormat.Jpeg, 90);
        using var form = new MultipartFormDataContent();
        var content = new ByteArrayContent(data.ToArray());
        content.Headers.ContentType = new System.Net.Http.Headers.MediaTypeHeaderValue("image/jpeg");
        form.Add(content, "photo", "galeri.jpg");
        var result = await _api.SendRawAsync(HttpMethod.Post, "/api/v1/manage/brand/gallery", form, token,
            new Dictionary<string, string>(StringComparer.Ordinal) { ["If-Match"] = etag });
        result.Status.ShouldBe(200);
        return result.Json.GetProperty("gallery")[0].GetProperty("id").GetString()!;
    }

    [GeneratedRegex(@"\{(?<name>\w+)(?::[^}]*)?\}", RegexOptions.CultureInvariant, matchTimeoutMilliseconds: 100)]
    private static partial Regex RouteParameter();
}
