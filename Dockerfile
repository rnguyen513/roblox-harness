FROM ubuntu:24.04@sha256:534baea6a22c03a63003dbc8dbe78fe34bc0d7e595d9a9dc9834884ff530eb55

ARG DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates curl unzip xz-utils python3 python3-venv \
    xvfb x11vnc openbox xdotool x11-utils dbus-x11 fonts-dejavu-core \
    libasound2t64 libcups2t64 libdbus-1-3 libfontconfig1 libfreetype6 \
    libgl1 libegl1 libgnutls30t64 libgssapi-krb5-2 libkrb5-3 libopengl0 \
    libpulse0 libsdl2-2.0-0 libudev1 libunwind8 libvulkan1 \
    libx11-6 libxcomposite1 libxcursor1 libxext6 libxfixes3 libxi6 \
    libxinerama1 libxrandr2 libxrender1 libxxf86vm1 mesa-vulkan-drivers \
    && rm -rf /var/lib/apt/lists/*

ARG KOMBUCHA_VERSION=stable+20261003141031
ARG ROJO_VERSION=7.7.1
ARG NOVNC_VERSION=1.7.0
WORKDIR /opt/roblox
RUN mkdir -p .tools/bin .tools/downloads && \
    curl -fsSL --retry 3 "https://github.com/vinegarhq/kombucha/releases/download/${KOMBUCHA_VERSION}/kombucha-${KOMBUCHA_VERSION}.tar.xz" \
      | tar -xJ -C .tools && \
    ln -s "kombucha-${KOMBUCHA_VERSION}" .tools/wine && \
    curl -fsSL --retry 3 "https://github.com/rojo-rbx/rojo/releases/download/v${ROJO_VERSION}/rojo-${ROJO_VERSION}-linux-x86_64.zip" -o /tmp/rojo.zip && \
    unzip /tmp/rojo.zip -d .tools/bin && chmod +x .tools/bin/rojo && \
    curl -fsSL --retry 3 "https://github.com/rojo-rbx/rojo/releases/download/v${ROJO_VERSION}/Rojo.rbxm" -o .tools/Rojo.rbxm && \
    curl -fsSL --retry 3 "https://github.com/novnc/noVNC/archive/refs/tags/v${NOVNC_VERSION}.tar.gz" | tar -xz -C .tools && \
    ln -s "noVNC-${NOVNC_VERSION}" .tools/novnc && rm /tmp/rojo.zip

COPY scripts/requirements.lock /opt/roblox/requirements.lock
RUN python3 -m venv /opt/roblox/venv && /opt/roblox/venv/bin/pip install --no-cache-dir -r requirements.lock

ARG STUDIO_VERSION=0.741.19.7411056
ARG STUDIO_BUILD=version-76e1a02649ad4f35
COPY scripts/install_studio.py /opt/roblox/scripts/install_studio.py
RUN python3 scripts/install_studio.py --version "${STUDIO_VERSION}" --build "${STUDIO_BUILD}" && \
    rm -rf .tools/downloads && \
    mkdir -p .tools/studio/current/ClientSettings && \
    printf '%s\n' '{"FFlagDebugGraphicsPreferVulkan":true,"FFlagDebugGraphicsDisableVulkan":false,"FFlagDebugGraphicsPreferD3D11":false,"FFlagDebugGraphicsDisableD3D11":true}' \
      > .tools/studio/current/ClientSettings/ClientAppSettings.json

# Wine 11's X11 driver loads this keyboard-layout library dynamically.
RUN apt-get update && apt-get install -y --no-install-recommends libxkbregistry0 && rm -rf /var/lib/apt/lists/*
RUN usermod -l ryan -d /home/ryan -m ubuntu && groupmod -n ryan ubuntu && \
    mkdir -p /state /workspace && chown ryan:ryan /state /workspace && \
    chmod -R a+rX /opt/roblox
COPY container/ /opt/roblox/container/
RUN chmod +x /opt/roblox/container/*.sh
ENV DISPLAY=:99 XDG_SESSION_TYPE=x11 WINEPREFIX=/state/wine WINEDEBUG=-all \
    WINEDLLOVERRIDES="dxdiagn,winemenubuilder.exe,mscoree,mshtml=" \
    WEBVIEW2_ADDITIONAL_BROWSER_ARGUMENTS=--disable-gpu \
    NVIDIA_VISIBLE_DEVICES=all NVIDIA_DRIVER_CAPABILITIES=graphics,utility,compute,display \
    PATH="/opt/roblox/.tools/bin:/opt/roblox/.tools/wine/bin:/opt/roblox/venv/bin:${PATH}" \
    USER=ryan
USER ryan
WORKDIR /workspace
EXPOSE 6080
HEALTHCHECK --interval=15s --timeout=5s --start-period=60s --retries=3 \
  CMD python /opt/roblox/container/healthcheck.py
ENTRYPOINT ["/opt/roblox/container/entrypoint.sh"]
