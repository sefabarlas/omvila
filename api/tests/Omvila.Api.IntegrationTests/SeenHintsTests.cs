using Omvila.TestKit;

namespace Omvila.Api.IntegrationTests;

// Kural: sözleşme manageMarkHintSeen ve ManageSession.user.seenHints (T-184): kayıt oturumdaki kullanıcıya bağlıdır, izin gerekmez,
// tekrar çağrı 204 ve tek kayıt; bilinmeyen ipucu 400; jetonsuz 401; başka kullanıcının oturumunu etkilemez.
[Trait("Category", "Integration")]
[Collection(PostgresTests.Name)]
public sealed class SeenHintsTests(PostgresFixture db) : IAsyncLifetime
{
    private const string SessionPath = "/api/v1/manage/session";
    private const string OwnerPhone = "+905324187706";
    private const string StaffPhone = "+905382741907";

    private OmvilaApiFactory _factory = null!;
    private ManageApi _api = null!;
    private string _owner = null!;

    public async ValueTask InitializeAsync()
    {
        await ManageApi.ResetAsync(db);
        _factory = new OmvilaApiFactory(db);
        _api = new ManageApi(_factory, db);
        _owner = await _api.SignupAsync(OwnerPhone, "Kuaför Defne");
    }

    public async ValueTask DisposeAsync() => await _factory.DisposeAsync();

    [Fact]
    public async Task Session_NewUser_HasEmptySeenHints()
    {
        var session = await _api.GetAsync(SessionPath, _owner);

        session.Status.ShouldBe(200, session.Body.ToString());
        session.Body.GetProperty("user").GetProperty("seenHints").GetArrayLength().ShouldBe(0);
    }

    [Fact]
    public async Task Mark_IsIdempotent_AndShowsInSession()
    {
        (await Mark("CalendarSwipe", _owner)).Status.ShouldBe(204);
        (await Mark("CalendarSwipe", _owner)).Status.ShouldBe(204);
        (await Mark("Waitlist", _owner)).Status.ShouldBe(204);

        var hints = (await _api.GetAsync(SessionPath, _owner)).Body.GetProperty("user").GetProperty("seenHints");
        hints.EnumerateArray().Select(h => h.GetString()).ShouldBe(["CalendarSwipe", "Waitlist"]);
    }

    [Fact]
    public async Task Mark_UnknownHint_Returns400()
    {
        var response = await Mark("Tutorial", _owner);

        response.Status.ShouldBe(400, response.Body.ToString());
    }

    [Fact]
    public async Task Mark_WithoutToken_Returns401() => (await Mark("Checkout", token: null)).Status.ShouldBe(401);

    [Fact]
    public async Task Mark_StaffRole_IsOwnRecordOnly()
    {
        var branchId = (await _api.GetAsync(SessionPath, _owner)).Body.GetProperty("branches")[0].GetProperty("id").GetString()!;
        var staff = await _api.AddMemberAndSignInAsync(_owner, StaffPhone, "Staff", branchId);

        (await Mark("WalkInQueue", staff)).Status.ShouldBe(204);

        (await _api.GetAsync(SessionPath, staff)).Body.GetProperty("user").GetProperty("seenHints")[0].GetString().ShouldBe("WalkInQueue");
        (await _api.GetAsync(SessionPath, _owner)).Body.GetProperty("user").GetProperty("seenHints").GetArrayLength().ShouldBe(0);
    }

    private Task<ManageApi.Response> Mark(string hint, string? token) =>
        _api.SendAsync(HttpMethod.Put, $"/api/v1/manage/me/hints/{hint}", body: null, token);
}
