using System.Text.Json;
using Omvila.Modules.Sales.Domain;
using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Features.Products;

/// <summary>
/// manageUpdateProduct gövdesi: alanın hiç gelmemesi ile <c>null</c> gelmesi farklıdır (manufacturer, barcode, saleCommissionPercent null ile
/// temizlenir; api-kurallari.md). Tip uyuşmazlığı alan hatası olur.
/// </summary>
internal static class ProductPatch
{
    public static (ProductDraft Draft, bool? IsActive, Dictionary<string, string[]> Errors) Read(JsonElement body, Currency currency)
    {
        var errors = new Dictionary<string, string[]>(StringComparer.Ordinal);
        if (body.ValueKind != JsonValueKind.Object)
        {
            errors["body"] = ["invalid_format"];
            return (new ProductDraft(), null, errors);
        }

        var draft = new ProductDraft(
            HasName: Has(body, "name"),
            Name: Text(body, "name", errors),
            HasManufacturer: Has(body, "manufacturer"),
            Manufacturer: Text(body, "manufacturer", errors),
            HasBarcode: Has(body, "barcode"),
            Barcode: Text(body, "barcode", errors),
            HasPrice: Has(body, "price"),
            Price: Price(body, currency, errors),
            HasSaleCommissionPercent: Has(body, "saleCommissionPercent"),
            SaleCommissionPercent: Number<decimal>(body, "saleCommissionPercent", errors, v => v.TryGetDecimal(out var d) ? d : null),
            LowStockThreshold: Number<int>(body, "lowStockThreshold", errors, v => v.TryGetInt32(out var i) ? i : null));
        if (Has(body, "lowStockThreshold") && draft.LowStockThreshold is null)
        {
            errors.TryAdd("lowStockThreshold", ["required"]);
        }

        bool? isActive = null;
        if (body.TryGetProperty("isActive", out var active))
        {
            if (active.ValueKind is JsonValueKind.True or JsonValueKind.False)
            {
                isActive = active.GetBoolean();
            }
            else
            {
                errors["isActive"] = ["invalid_format"];
            }
        }

        return (draft, isActive, errors);
    }

    private static bool Has(JsonElement body, string name) => body.TryGetProperty(name, out _);

    private static string? Text(JsonElement body, string name, Dictionary<string, string[]> errors)
    {
        if (!body.TryGetProperty(name, out var value) || value.ValueKind == JsonValueKind.Null)
        {
            return null;
        }

        if (value.ValueKind == JsonValueKind.String)
        {
            return value.GetString();
        }

        errors[name] = ["invalid_format"];
        return null;
    }

    private static T? Number<T>(JsonElement body, string name, Dictionary<string, string[]> errors, Func<JsonElement, T?> parse)
        where T : struct
    {
        if (!body.TryGetProperty(name, out var value) || value.ValueKind == JsonValueKind.Null)
        {
            return null;
        }

        var parsed = value.ValueKind == JsonValueKind.Number ? parse(value) : null;
        if (parsed is null)
        {
            errors[name] = ["invalid_format"];
        }

        return parsed;
    }

    private static Money? Price(JsonElement body, Currency currency, Dictionary<string, string[]> errors)
    {
        if (!body.TryGetProperty("price", out var value) || value.ValueKind == JsonValueKind.Null)
        {
            return null;
        }

        if (value.ValueKind != JsonValueKind.Object
            || !value.TryGetProperty("amountMinor", out var amount) || !amount.TryGetInt64(out var minor)
            || !value.TryGetProperty("currency", out var code) || code.ValueKind != JsonValueKind.String)
        {
            errors["price"] = ["invalid_format"];
            return null;
        }

        if (!string.Equals(code.GetString(), currency.ToString(), StringComparison.Ordinal))
        {
            errors["price.currency"] = ["invalid_format"];
            return null;
        }

        return new Money(minor, currency);
    }
}
