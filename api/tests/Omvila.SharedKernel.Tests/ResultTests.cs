using Omvila.SharedKernel;

namespace Omvila.SharedKernel.Tests;

public sealed class ResultTests
{
    [Fact]
    public void Success_HasValue_AndNoError()
    {
        Result<int> result = 42;

        result.IsSuccess.ShouldBeTrue();
        result.Value.ShouldBe(42);
        result.Error.ShouldBeNull();
    }

    [Fact]
    public void Failure_ExposesError_AndReadingValueThrows()
    {
        Result<int> result = Error.Conflict(ErrorCodes.SlotTaken);

        result.IsSuccess.ShouldBeFalse();
        result.Error.Code.ShouldBe("slot_taken");
        result.Error.Kind.ShouldBe(ErrorKind.Conflict);
        Should.Throw<DomainException>(() => result.Value);
    }

    [Fact]
    public void Validation_CarriesFieldErrors()
    {
        var error = Error.Validation("businessName", "required");

        error.Code.ShouldBe(ErrorCodes.ValidationFailed);
        error.FieldErrors["businessName"].ShouldBe(["required"]);
    }

    [Fact]
    public void Unavailable_IsTryAgain()
    {
        var error = Error.Unavailable();

        error.Code.ShouldBe(ErrorCodes.TryAgain);
        error.Kind.ShouldBe(ErrorKind.Unavailable);
    }

    [Fact]
    public void UpgradeRequired_IsAppUpdateRequired_WithMeta()
    {
        var error = Error.UpgradeRequired(new Dictionary<string, object?>(StringComparer.Ordinal) { ["minimumVersion"] = "1.1.0" });

        error.Code.ShouldBe(ErrorCodes.AppUpdateRequired);
        error.Kind.ShouldBe(ErrorKind.UpgradeRequired);
        error.Meta["minimumVersion"].ShouldBe("1.1.0");
    }

    [Fact]
    public void Error_WithCodeOutsideContract_ThrowsDomainException() =>
        Should.Throw<DomainException>(() => Error.Conflict("made_up_code"));
}
