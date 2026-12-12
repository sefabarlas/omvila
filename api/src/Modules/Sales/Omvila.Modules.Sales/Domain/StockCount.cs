using NodaTime;
using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Domain;

/// <summary>
/// Stok sayımı (alan-modeli.md § StockCount; C3): sayılan her ürün için beklenen (defter) ve sayılan adet. Farkı olan ürüne fark kadar
/// <see cref="ProductStockMovementKind.Counted"/> hareketi yazılır (çağıran); gönderilmeyen ürün değişmez.
/// </summary>
internal sealed class StockCount
{
    public const int NoteMaxLength = 200;

    private readonly List<StockCountLine> _lines = [];

    private StockCount()
    {
    }

    public Guid Id { get; private set; }

    public Guid BrandId { get; private set; }

    public Guid BranchId { get; private set; }

    public Instant CountedUtc { get; private set; }

    public Guid? ByUserId { get; private set; }

    public string? Note { get; private set; }

    public IReadOnlyList<StockCountLine> Lines => _lines;

    /// <summary>
    /// Sayım: en az bir satır, ürün tekrarı yok, sayılan ≥ 0; not ≤ 200. Değilse 400 validation_failed.
    /// </summary>
    // Kural: dilim-11 kabul kriteri 8
    public static Result<StockCount> Record(
        IIdGenerator ids, Guid brandId, Guid branchId, IReadOnlyList<(Guid ProductId, int Expected, int Counted)> lines, string? note, Guid? userId,
        Instant now)
    {
        ArgumentNullException.ThrowIfNull(ids);
        ArgumentNullException.ThrowIfNull(lines);
        var errors = new Dictionary<string, string[]>(StringComparer.Ordinal);
        if (lines.Count == 0)
        {
            errors["lines"] = ["required"];
        }
        else if (lines.Select(l => l.ProductId).Distinct().Count() != lines.Count)
        {
            errors["lines"] = ["duplicate"];
        }

        if (lines.Any(l => l.Counted < 0 || l.Counted > PlatformDefaults.ProductMaxMovementQuantity))
        {
            errors["lines.countedQuantity"] = ["out_of_range"];
        }

        var cleaned = string.IsNullOrWhiteSpace(note) ? null : note.Trim();
        if (cleaned is { Length: > NoteMaxLength })
        {
            errors["note"] = ["too_long"];
        }

        if (errors.Count > 0)
        {
            return Error.Validation(errors);
        }

        var count = new StockCount { Id = ids.New(), BrandId = brandId, BranchId = branchId, CountedUtc = now, ByUserId = userId, Note = cleaned };
        foreach (var (productId, expected, counted) in lines)
        {
            count._lines.Add(new StockCountLine(ids.New(), brandId, count.Id, productId, expected, counted));
        }

        return count;
    }
}
