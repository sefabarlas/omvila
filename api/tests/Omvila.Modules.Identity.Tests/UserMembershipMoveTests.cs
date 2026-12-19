using NodaTime;
using Omvila.Modules.Identity.Domain;
using Omvila.SharedKernel;

namespace Omvila.Modules.Identity.Tests;

// Kural: T-182 — personelin telefonu değişince üyelik yeni kullanıcıya taşınır ve Invited olur; Owner ve devre dışı üyelik taşınmaz.
public sealed class UserMembershipMoveTests
{
    private static readonly Guid Brand = Guid.Parse("0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5a01");
    private static readonly Guid NewUser = Guid.Parse("0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5a02");

    [Fact]
    public void ActiveStaff_MovesToNewUser_AndWaitsForFirstSignIn()
    {
        var membership = Create("Staff", MembershipStatus.Active);

        membership.MoveTo(NewUser).IsSuccess.ShouldBeTrue();

        membership.UserId.ShouldBe(NewUser);
        membership.Status.ShouldBe(MembershipStatus.Invited);
        membership.ActivatedUtc.ShouldBeNull();
    }

    [Theory]
    [InlineData("Owner", "Active")]
    [InlineData("Staff", "Disabled")]
    public void OwnerOrDisabled_CannotMove(string role, string status)
    {
        var membership = Create(role, Enum.Parse<MembershipStatus>(status));

        var moved = membership.MoveTo(NewUser);

        moved.IsSuccess.ShouldBeFalse();
        moved.Error.Code.ShouldBe(ErrorCodes.InvalidStateTransition);
        membership.UserId.ShouldNotBe(NewUser);
    }

    private static UserMembership Create(string role, MembershipStatus status) => UserMembership.Create(
        Guid.Parse("0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5a03"), Guid.Parse("0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5a04"), Brand, role, [Brand],
        Guid.Parse("0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5a05"), status, Instant.FromUtc(2026, 12, 19, 10, 0));
}
