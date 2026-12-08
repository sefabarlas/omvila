namespace Omvila.Modules.Identity.Features.AdminAuth;

/// <summary>Sözleşme AdminAuthResult: erişim jetonu gövdede; yenileme jetonu omvila_admin_rt çerezinde (refreshToken yazılmaz).</summary>
internal sealed record AdminAuthResult(string AccessToken, int ExpiresInSeconds, string? RefreshToken = null);
