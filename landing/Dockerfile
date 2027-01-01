# Build from the repository root so Vite can import the V2 media.
FROM node:24-bookworm-slim AS build
WORKDIR /site
COPY landing/package.json landing/package-lock.json ./landing/
RUN npm --prefix landing ci --include=dev --no-audit --no-fund

# Dockerfile.dockerignore limits the context to the site's sources and media.
COPY landing/ ./landing/
COPY v2/game/kinetic.svg ./v2/game/
COPY v2/game/previews/ ./v2/game/previews/
COPY v2/concepts/landing/ ./v2/concepts/landing/
COPY v2/concepts/round-2/maps/ ./v2/concepts/round-2/maps/
COPY v2/concepts/round-2/characters/trio/ ./v2/concepts/round-2/characters/trio/
COPY v2/concepts/round-2/equipment/ ./v2/concepts/round-2/equipment/
COPY v2/concepts/round-2/storyboard/early-start-01.png ./v2/concepts/round-2/storyboard/
RUN npm --prefix landing run build

FROM caddy:2-alpine
ENV XDG_DATA_HOME=/tmp/data XDG_CONFIG_HOME=/tmp/config
COPY landing/Caddyfile /etc/caddy/Caddyfile
COPY --from=build /site/landing/dist/ /srv/
USER 10001:10001
EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=5s --start-period=5s --retries=3 \
  CMD wget -q -O /dev/null http://127.0.0.1:8080/ || exit 1
