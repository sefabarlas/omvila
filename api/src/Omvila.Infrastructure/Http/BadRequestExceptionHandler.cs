using Microsoft.AspNetCore.Diagnostics;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Extensions.Logging;
using Omvila.SharedKernel;

namespace Omvila.Infrastructure.Http;

/// <summary>
/// İstemcinin bozuk isteği (okunamayan JSON gövde, bağlanamayan parametre, sınırı aşan gövde) sunucu hatası değildir:
/// <see cref="BadHttpRequestException"/> 500 <c>try_again</c> yerine 400 <c>validation_failed</c> olur. Sözleşmede 413 yanıtı
/// olmadığından sınırı aşan gövde de 400'dür ve <c>errors.body = [too_large]</c> taşır (yükleme ucunda dosya alanı,
/// <see cref="UploadLimit"/>). Günlük Information düzeyindedir; ileti ve gövde içeriği yazılmaz.
/// </summary>
internal sealed partial class BadRequestExceptionHandler(
    IProblemDetailsService problemDetails, ILogger<BadRequestExceptionHandler> logger) : IExceptionHandler
{
    public async ValueTask<bool> TryHandleAsync(HttpContext httpContext, Exception exception, CancellationToken cancellationToken)
    {
        if (exception is not BadHttpRequestException bad)
        {
            return false;
        }

        LogBadRequest(logger, bad.StatusCode, httpContext.Request.Method, httpContext.GetEndpoint()?.DisplayName);
        var problem = new ProblemDetails { Status = StatusCodes.Status400BadRequest, Extensions = { ["code"] = ErrorCodes.ValidationFailed } };
        if (bad.StatusCode == StatusCodes.Status413PayloadTooLarge)
        {
            // Yükleme ucunda (UploadLimit) hata dosya alanındadır; diğer uçlarda gövdenin kendisi.
            var field = httpContext.GetEndpoint()?.Metadata.GetMetadata<UploadLimit>()?.Field ?? "body";
            problem.Extensions["errors"] = new Dictionary<string, string[]>(StringComparer.Ordinal) { [field] = ["too_large"] };
        }

        httpContext.Response.StatusCode = StatusCodes.Status400BadRequest;
        return await problemDetails.TryWriteAsync(new ProblemDetailsContext { HttpContext = httpContext, Exception = exception, ProblemDetails = problem });
    }

    [LoggerMessage(Level = LogLevel.Information, Message = "Bad request ({StatusCode}) {Method} {Endpoint}")]
    private static partial void LogBadRequest(ILogger logger, int statusCode, string method, string? endpoint);
}
