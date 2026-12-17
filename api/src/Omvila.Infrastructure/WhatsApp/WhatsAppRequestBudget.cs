using Microsoft.Extensions.Options;
using NodaTime;

namespace Omvila.Infrastructure.WhatsApp;

/// <summary>
/// Verimor WhatsApp API'sine giden istek bütçesi (T-177): sağlayıcı IP başına dakikada 60 istek kabul eder; gönderim ve teslim
/// sorgusu aynı sınırı paylaşır. Kayan bir dakikalık pencerede <see cref="VerimorWhatsAppProviderOptions.MaxRequestsPerMinute"/>
/// isteğe izin verir. Tekil (singleton): istekleri yalnız worker süreci gönderir ve işler tek örnekte çalışır (advisory lock).
/// </summary>
public sealed class WhatsAppRequestBudget(IClock clock, IOptions<VerimorWhatsAppProviderOptions> options)
{
    /// <summary>Sağlayıcı sınırının penceresi; sınıra takılan mesaj bu kadar sonra yeniden denenir.</summary>
    public static readonly Duration Window = Duration.FromMinutes(1);

    private readonly Queue<Instant> _taken = new();
    private readonly Lock _gate = new();

    /// <summary>Pencerede yer varsa bir istek ayırır ve true döner; yoksa false (istek gönderilmez).</summary>
    public bool TryTake()
    {
        lock (_gate)
        {
            var now = clock.GetCurrentInstant();
            while (_taken.Count > 0 && _taken.Peek() <= now - Window)
            {
                _taken.Dequeue();
            }

            if (_taken.Count >= options.Value.MaxRequestsPerMinute)
            {
                return false;
            }

            _taken.Enqueue(now);
            return true;
        }
    }
}
