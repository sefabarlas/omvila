# syntax=docker/dockerfile:1
# Platform paneli: Vite derlemesi + statik sunucu. Derleme bağlamı depo köküdür (pnpm çalışma alanı):
#   docker build -f web/platform-panel/Dockerfile .
#   docker run -e API_URL=https://api.test.omvila.com.tr …
# İmaj ortamdan bağımsızdır (ADR-0013): API kökü derlemede gömülmez, kapsayıcı ortamındaki API_URL'den /config.js olarak verilir.
# Statik sunucu Caddy: kenardaki ters vekille aynı yapılandırma dili, tek ikili, SPA geri düşüşü için
# try_files yeterli; nginx'e göre ek modül veya betik gerekmez.

FROM node:22-alpine AS build
RUN corepack enable
WORKDIR /repo
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml tsconfig.base.json ./
COPY packages/api-client-ts/package.json packages/api-client-ts/
COPY packages/design-tokens/package.json packages/design-tokens/
COPY packages/ui-web/package.json packages/ui-web/
COPY web/platform-panel/package.json web/platform-panel/
RUN --mount=type=cache,id=pnpm-store,target=/root/.local/share/pnpm/store \
    pnpm install --frozen-lockfile --filter @omvila/platform-panel...
COPY packages/api-client-ts packages/api-client-ts
COPY packages/design-tokens packages/design-tokens
COPY packages/ui-web packages/ui-web
COPY web/platform-panel web/platform-panel
RUN pnpm --filter @omvila/platform-panel build

FROM caddy:2-alpine AS runtime
COPY web/platform-panel/Caddyfile /etc/caddy/Caddyfile
COPY --chmod=0755 deploy/web/baslat.sh /usr/local/bin/omvila-baslat
COPY --from=build /repo/web/platform-panel/dist /srv
# Kök olmayan kullanıcı; 8080 ayrıcalıksız port (TLS kenardaki Caddy'de).
RUN chown -R 65534:65534 /config /data
USER 65534:65534
EXPOSE 8080
HEALTHCHECK --interval=10s --timeout=3s --retries=3 \
  CMD wget -q --spider http://127.0.0.1:8080/ || exit 1
# API_URL yoksa veya biçimi bozuksa kapsayıcı açılmaz (deploy/web/baslat.sh).
CMD ["/usr/local/bin/omvila-baslat", "API_URL", "--", "caddy", "run", "--config", "/etc/caddy/Caddyfile", "--adapter", "caddyfile"]
