# syntax=docker/dockerfile:1
# Rezervasyon sayfası: Next.js standalone çıktısı. Derleme bağlamı depo köküdür (pnpm çalışma alanı):
#   docker build -f web/rezervasyon/Dockerfile .
#   docker run -e API_URL=https://api.test.omvila.com.tr -e SITE_URL=https://www.test.omvila.com.tr …
# İmaj ortamdan bağımsızdır (ADR-0013): adresler sunucu tarafı ortam değişkenidir (API_URL, SITE_URL,
# PRIVACY_NOTICE_VERSION), çalışma zamanında okunur; tarayıcı payını kök düzen verir (src/lib/runtime-config.ts).

FROM node:22-alpine AS build
RUN corepack enable
WORKDIR /repo
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml tsconfig.base.json ./
COPY packages/api-client-ts/package.json packages/api-client-ts/
COPY packages/design-tokens/package.json packages/design-tokens/
COPY packages/ui-web/package.json packages/ui-web/
COPY web/rezervasyon/package.json web/rezervasyon/
RUN --mount=type=cache,id=pnpm-store,target=/root/.local/share/pnpm/store \
    pnpm install --frozen-lockfile --filter @omvila/rezervasyon...
COPY packages/api-client-ts packages/api-client-ts
COPY packages/design-tokens packages/design-tokens
COPY packages/ui-web packages/ui-web
COPY web/rezervasyon web/rezervasyon
ENV NEXT_TELEMETRY_DISABLED=1
RUN pnpm --filter @omvila/rezervasyon build

FROM node:22-alpine AS runtime
WORKDIR /app
ENV NODE_ENV=production \
    NEXT_TELEMETRY_DISABLED=1 \
    HOSTNAME=0.0.0.0 \
    PORT=3000
# Standalone çıktı depo kökünü izler (outputFileTracingRoot): sunucu web/rezervasyon/server.js altında.
COPY --from=build --chown=node:node /repo/web/rezervasyon/.next/standalone ./
COPY --from=build --chown=node:node /repo/web/rezervasyon/.next/static ./web/rezervasyon/.next/static
COPY --chmod=0755 deploy/web/baslat.sh /usr/local/bin/omvila-baslat
# Kök olmayan kullanıcı (node imajındaki "node").
USER node
EXPOSE 3000
HEALTHCHECK --interval=10s --timeout=3s --start-period=10s --retries=3 \
  CMD wget -q --spider http://127.0.0.1:3000/ || exit 1
# API_URL ve SITE_URL yoksa veya biçimi bozuksa kapsayıcı açılmaz (deploy/web/baslat.sh).
CMD ["/usr/local/bin/omvila-baslat", "API_URL", "SITE_URL", "--", "node", "web/rezervasyon/server.js"]
