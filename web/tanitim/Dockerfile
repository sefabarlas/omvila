# syntax=docker/dockerfile:1
# Tanıtım sitesi: Next.js statik çıktı (out/) + Caddy statik sunucu (salon paneliyle aynı desen).
# Derleme bağlamı depo köküdür (pnpm çalışma alanı):
#   docker build -f web/tanitim/Dockerfile \
#     --build-arg NEXT_PUBLIC_SITE_URL=https://omvila.com.tr \
#     --build-arg NEXT_PUBLIC_VERI_SORUMLUSU_AD=… --build-arg NEXT_PUBLIC_VERI_SORUMLUSU_ADRES=… \
#     --build-arg NEXT_PUBLIC_VERI_SORUMLUSU_EPOSTA=… .
#   docker run -e API_URL=https://api.test.omvila.com.tr -e PANEL_URL=https://salon.test.omvila.com.tr …
# Derlemede gömülenler (NEXT_PUBLIC_*) ortamdan bağımsız olmalıdır (ADR-0013): kanonik kök, veri sorumlusu, iletişim.
# API ve panel adresi kapsayıcı ortamından okunur (Caddyfile: /config.json, /giris, /kayit).

FROM node:22-alpine AS build
RUN corepack enable
WORKDIR /repo
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml tsconfig.base.json ./
COPY packages/api-client-ts/package.json packages/api-client-ts/
COPY packages/design-tokens/package.json packages/design-tokens/
COPY packages/ui-web/package.json packages/ui-web/
COPY web/tanitim/package.json web/tanitim/
RUN --mount=type=cache,id=pnpm-store,target=/root/.local/share/pnpm/store \
    pnpm install --frozen-lockfile --filter @omvila/tanitim...
COPY packages/api-client-ts packages/api-client-ts
COPY packages/design-tokens packages/design-tokens
COPY packages/ui-web packages/ui-web
COPY web/tanitim web/tanitim
ARG NEXT_PUBLIC_SITE_URL
ARG NEXT_PUBLIC_NOINDEX
# KVKK aydınlatma metnindeki veri sorumlusu (depoda yazılmaz; sunucudaki ortam dosyasından).
ARG NEXT_PUBLIC_VERI_SORUMLUSU_AD
ARG NEXT_PUBLIC_VERI_SORUMLUSU_ADRES
ARG NEXT_PUBLIC_VERI_SORUMLUSU_EPOSTA
# İletişim sayfasında telefon ve vergi bilgisi (isteğe bağlı).
ARG NEXT_PUBLIC_ILETISIM_TELEFON
ARG NEXT_PUBLIC_ILETISIM_VERGI
ENV NEXT_PUBLIC_SITE_URL=${NEXT_PUBLIC_SITE_URL} \
    NEXT_PUBLIC_NOINDEX=${NEXT_PUBLIC_NOINDEX} \
    NEXT_PUBLIC_VERI_SORUMLUSU_AD=${NEXT_PUBLIC_VERI_SORUMLUSU_AD} \
    NEXT_PUBLIC_VERI_SORUMLUSU_ADRES=${NEXT_PUBLIC_VERI_SORUMLUSU_ADRES} \
    NEXT_PUBLIC_VERI_SORUMLUSU_EPOSTA=${NEXT_PUBLIC_VERI_SORUMLUSU_EPOSTA} \
    NEXT_PUBLIC_ILETISIM_TELEFON=${NEXT_PUBLIC_ILETISIM_TELEFON} \
    NEXT_PUBLIC_ILETISIM_VERGI=${NEXT_PUBLIC_ILETISIM_VERGI} \
    NEXT_TELEMETRY_DISABLED=1
RUN test -n "$NEXT_PUBLIC_SITE_URL" || (echo "NEXT_PUBLIC_SITE_URL derleme argümanı zorunlu" >&2 && exit 1)
# Demo veri sorumlusuyla imaj çıkmasın (lib/kvkk.ts yerel varsayılanı).
RUN test -n "$NEXT_PUBLIC_VERI_SORUMLUSU_AD" && test -n "$NEXT_PUBLIC_VERI_SORUMLUSU_ADRES" && test -n "$NEXT_PUBLIC_VERI_SORUMLUSU_EPOSTA" \
    || (echo "NEXT_PUBLIC_VERI_SORUMLUSU_AD, _ADRES ve _EPOSTA derleme argümanları zorunlu (KVKK aydınlatma metni)" >&2 && exit 1)
RUN pnpm --filter @omvila/tanitim build

FROM caddy:2-alpine AS runtime
COPY web/tanitim/Caddyfile /etc/caddy/Caddyfile
COPY --chmod=0755 deploy/web/baslat.sh /usr/local/bin/omvila-baslat
COPY --from=build /repo/web/tanitim/out /srv
# Kök olmayan kullanıcı; 8080 ayrıcalıksız port (TLS kenardaki Caddy'de).
RUN chown -R 65534:65534 /config /data
USER 65534:65534
EXPOSE 8080
HEALTHCHECK --interval=10s --timeout=3s --retries=3 \
  CMD wget -q --spider http://127.0.0.1:8080/ || exit 1
# API_URL ve PANEL_URL yoksa veya biçimi bozuksa kapsayıcı açılmaz (deploy/web/baslat.sh).
CMD ["/usr/local/bin/omvila-baslat", "API_URL", "PANEL_URL", "--", "caddy", "run", "--config", "/etc/caddy/Caddyfile", "--adapter", "caddyfile"]
