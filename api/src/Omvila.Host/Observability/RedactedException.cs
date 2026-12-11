namespace Omvila.Host.Observability;

/// <summary>
/// Metninde kişisel veri bulunan istisnanın günlüğe giden maskeli kopyası (<see cref="LogRedaction"/>). Özgün tür adı
/// ve yığın izi <see cref="ToString"/> metninde (maskeli) durur.
/// </summary>
internal sealed class RedactedException : Exception
{
    private readonly string text;

    public RedactedException()
        : this(string.Empty, string.Empty)
    {
    }

    public RedactedException(string message)
        : this(message, message)
    {
    }

    public RedactedException(string message, Exception innerException)
        : base(message, innerException)
    {
        text = message;
    }

    public RedactedException(string message, string text)
        : base(message)
    {
        this.text = text;
    }

    public override string ToString() => text;
}
