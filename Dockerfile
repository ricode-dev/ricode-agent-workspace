ARG BASE_IMAGE=azka2606/ricode-workspace:latest
FROM ${BASE_IMAGE}

ARG CODEX_VERSION=latest
ARG CLAUDE_VERSION=latest

# Use Codex's native installer; place its standalone payload outside /root/.codex
# so mounting a volume at /root/.codex does not shadow the installed binary.
RUN curl -fsSL https://chatgpt.com/codex/install.sh -o /tmp/codex-install.sh \
    && CODEX_HOME=/usr/local/share/codex \
       CODEX_INSTALL_DIR=/usr/local/bin \
       CODEX_NON_INTERACTIVE=true \
       sh /tmp/codex-install.sh --release "${CODEX_VERSION}" \
    && rm /tmp/codex-install.sh \
    && codex --version

# Use Claude Code's native installer; expose it on the inherited system PATH.
RUN curl -fsSL https://claude.ai/install.sh -o /tmp/claude-install.sh \
    && bash /tmp/claude-install.sh "${CLAUDE_VERSION}" \
    && ln -s /root/.local/bin/claude /usr/local/bin/claude \
    && rm /tmp/claude-install.sh \
    && claude --version

RUN curl -fsSL https://herdr.dev/install.sh -o /tmp/herdr-install.sh \
    && HERDR_INSTALL_DIR=/usr/local/bin sh /tmp/herdr-install.sh \
    && rm /tmp/herdr-install.sh \
    && herdr --version

# Install the Antigravity CLI (agy) with its official bootstrapper into
# /usr/local/bin so it stays on the inherited system PATH.
RUN curl -fsSL https://antigravity.google/cli/install.sh -o /tmp/antigravity-install.sh \
    && bash /tmp/antigravity-install.sh --dir /usr/local/bin \
    && rm /tmp/antigravity-install.sh \
    && agy --version

# Persist per-tool state (configs, auth tokens, conversation history) so it
# survives container restarts. For persistence across container recreation,
# pair these paths with named volumes, e.g.:
#   docker run -v ricode-codex:/root/.codex \
#              -v ricode-claude:/root/.claude \
#              -v ricode-herdr:/root/.config/herdr \
#              -v ricode-gemini:/root/.gemini \
#              -v ricode-antigravity:/root/.config/antigravity ...
# Note: Claude Code's ~/.claude.json is a single file and cannot be covered
# by VOLUME; bind-mount it separately if needed.
VOLUME ["/root/.codex", "/root/.claude", "/root/.config/herdr", "/root/.gemini", "/root/.config/antigravity"]

# Inherit /workspace, SSH, Tini, ENTRYPOINT, and CMD from ricode-workspace.
