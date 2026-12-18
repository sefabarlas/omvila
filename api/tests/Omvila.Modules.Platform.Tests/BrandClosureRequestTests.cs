using NodaTime;
using Omvila.Modules.Platform.Domain;
using Omvila.SharedKernel;

namespace Omvila.Modules.Platform.Tests;

// Kural: durum-makinesi.md § 10 (BrandClosureRequest.Status: Pending → Completed / Rejected; ret nedeni zorunlu; R1, T-179)
public sealed class BrandClosureRequestTests
{
    private static readonly Instant Now = Instant.FromUtc(2026, 12, 17, 11, 20);
    private static readonly Guid Admin = Guid.Parse("0193a8f0-0000-7000-8000-0000000000e1");

    [Fact]
    public void Create_IsPending_BlankEmailIsNull()
    {
        var request = New(" ");
        request.Status.ShouldBe(BrandClosureRequestStatus.Pending);
        request.NotifyEmail.ShouldBeNull();
        request.ResolvedUtc.ShouldBeNull();
    }

    [Fact]
    public void Complete_FromPending_RecordsResolver()
    {
        var request = New("salon@example.com");
        request.Complete(Admin, Now).IsSuccess.ShouldBeTrue();
        request.Status.ShouldBe(BrandClosureRequestStatus.Completed);
        request.ResolvedByUserId.ShouldBe(Admin);
        request.ResolvedUtc.ShouldBe(Now);
        request.Message.ShouldBeNull();
    }

    [Fact]
    public void Reject_NeedsMessage_ThenStoresTrimmedMessage()
    {
        var request = New("salon@example.com");
        request.Reject(Admin, "  ", Now).Error!.Code.ShouldBe(ErrorCodes.ValidationFailed);
        request.Status.ShouldBe(BrandClosureRequestStatus.Pending);
        request.Reject(Admin, " Sahip vazgeçti. ", Now).IsSuccess.ShouldBeTrue();
        request.Status.ShouldBe(BrandClosureRequestStatus.Rejected);
        request.Message.ShouldBe("Sahip vazgeçti.");
    }

    [Fact]
    public void ResolvedRequest_CannotChangeAgain()
    {
        var completed = New(null);
        completed.Complete(Admin, Now);
        completed.Reject(Admin, "Geç kaldı.", Now).Error!.Code.ShouldBe(ErrorCodes.InvalidStateTransition);
        completed.Complete(Admin, Now).Error!.Code.ShouldBe(ErrorCodes.InvalidStateTransition);
    }

    private static BrandClosureRequest New(string? email) => BrandClosureRequest.Create(
        Guid.Parse("0193a8f0-0000-7000-8000-0000000000f1"), Guid.Parse("0193a8f0-0000-7000-8000-0000000000b1"),
        Guid.Parse("0193a8f0-0000-7000-8000-0000000000a1"), email, Now.Minus(Duration.FromHours(1)));
}
