# pkg cross-compiles every target from one host, so the build stage always runs on the
# builder's own platform and only the runtime stage follows the requested one.
FROM --platform=$BUILDPLATFORM node:26-bookworm-slim AS build

WORKDIR /src

COPY package.json package-lock.json ./
RUN npm ci --no-audit --no-fund

COPY tsconfig.json ./
COPY scripts ./scripts
COPY src ./src
RUN npm run package

FROM debian:bookworm-slim

LABEL org.opencontainers.image.source="https://github.com/Navino16/flixpatrol-top10"
LABEL org.opencontainers.image.description="Sync FlixPatrol Top 10 lists to Floppy or mdblist"
LABEL org.opencontainers.image.licenses="GPL-3.0"

WORKDIR /app

# Create non-root user with a real home directory. pkg's native-module extractor
# (used by `impit`) writes `.node` files under $HOME at runtime, so without an
# existing home directory the binary aborts with "impit couldn't load native bindings".
RUN groupadd -g 1000 flixpatrol && \
    useradd -u 1000 -g flixpatrol -s /bin/sh -m -d /home/flixpatrol flixpatrol && \
    mkdir -p /app/config && \
    chown -R flixpatrol:flixpatrol /app /home/flixpatrol

ARG TARGETARCH
COPY --from=build --chmod=755 /src/bin/flixpatrol-top10-linux-${TARGETARCH} /app/flixpatrol-top10

USER flixpatrol

VOLUME /app/config

ENTRYPOINT ["/app/flixpatrol-top10"]
