FROM node:24-bookworm-slim

ENV NODE_ENV=production \
    DSH_HOME=/root/.dsh \
    DSH_TELEMETRY_DISABLED=1

RUN apt-get update \
    && apt-get install -y --no-install-recommends bash ca-certificates curl git openssh-client procps python3 ripgrep unzip \
    && rm -rf /var/lib/apt/lists/*

# Official DeepSeek Harness distribution (npm), pinned version.
ARG DSH_VERSION=0.2.2-rc.5
RUN corepack enable pnpm \
    && COREPACK_ENABLE_DOWNLOAD_PROMPT=0 corepack prepare pnpm@latest --activate \
    && pnpm --version \
    && npm install --global @deepseek-ai/dsh@${DSH_VERSION} --omit=dev --no-audit --no-fund \
    && npm cache clean --force

COPY dsh-server-host-page.js host-page.patch.yml proxy.mjs entrypoint.sh /opt/dsh-official/
RUN chmod +x /opt/dsh-official/entrypoint.sh && mkdir -p /root/.dsh /root/workspace

EXPOSE 3080
ENTRYPOINT ["/opt/dsh-official/entrypoint.sh"]
