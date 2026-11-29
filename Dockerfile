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

ARG KOMBUCHA_VERSION=stable+20261018103513
ARG KOMBUCHA_SHA256=1a5aa35e74907cba8f366edffab2c45444c255cb3dba3cd25dad0a824d7f6e4d
ARG ROJO_VERSION=7.7.1
ARG ROJO_SHA256=00feb4fa0829a1dd72b49df2639da519a352bfe13cadcd83969e2ba2bb5693c4
ARG ROJO_PLUGIN_SHA256=50a8d83db87deab4d65fd6100eb74396de232355b1ae89c641035d02c49db6f4
ARG NOVNC_VERSION=1.7.0
ARG NOVNC_SHA256=b1003a11b6e6e8d8f7f5e5586daae7f8ca651d8aee0aa155ff9ac841c48f52c6
WORKDIR /opt/roblox
RUN mkdir -p .tools/bin .tools/downloads && \
    curl -fsSL --retry 3 "https://github.com/vinegarhq/kombucha/releases/download/${KOMBUCHA_VERSION}/kombucha-${KOMBUCHA_VERSION}.tar.xz" \
      -o /tmp/kombucha.tar.xz && \
    echo "${KOMBUCHA_SHA256}  /tmp/kombucha.tar.xz" | sha256sum -c - && \
    tar -xJf /tmp/kombucha.tar.xz -C .tools && \
    ln -s "kombucha-${KOMBUCHA_VERSION}" .tools/wine && \
    curl -fsSL --retry 3 "https://github.com/rojo-rbx/rojo/releases/download/v${ROJO_VERSION}/rojo-${ROJO_VERSION}-linux-x86_64.zip" -o /tmp/rojo.zip && \
    echo "${ROJO_SHA256}  /tmp/rojo.zip" | sha256sum -c - && \
    unzip /tmp/rojo.zip -d .tools/bin && chmod +x .tools/bin/rojo && \
    curl -fsSL --retry 3 "https://github.com/rojo-rbx/rojo/releases/download/v${ROJO_VERSION}/Rojo.rbxm" -o .tools/Rojo.rbxm && \
    echo "${ROJO_PLUGIN_SHA256}  .tools/Rojo.rbxm" | sha256sum -c - && \
    curl -fsSL --retry 3 "https://github.com/novnc/noVNC/archive/refs/tags/v${NOVNC_VERSION}.tar.gz" -o /tmp/novnc.tar.gz && \
    echo "${NOVNC_SHA256}  /tmp/novnc.tar.gz" | sha256sum -c - && \
    tar -xzf /tmp/novnc.tar.gz -C .tools && \
    ln -s "noVNC-${NOVNC_VERSION}" .tools/novnc && rm /tmp/rojo.zip /tmp/kombucha.tar.xz /tmp/novnc.tar.gz

COPY scripts/requirements.lock /opt/roblox/requirements.lock
RUN python3 -m venv /opt/roblox/venv && /opt/roblox/venv/bin/pip install --no-cache-dir -r requirements.lock

ARG STUDIO_VERSION=0.748.0.7481526
ARG STUDIO_BUILD=version-8d7a1009c17e4ff8
COPY scripts/install_studio.py /opt/roblox/scripts/install_studio.py
RUN python3 scripts/install_studio.py --version "${STUDIO_VERSION}" --build "${STUDIO_BUILD}" && \
    rm -rf .tools/downloads && \
    mkdir -p .tools/studio/current/ClientSettings && \
    printf '%s\n' '{"FFlagDebugGraphicsPreferVulkan":true,"FFlagDebugGraphicsDisableVulkan":false,"FFlagDebugGraphicsPreferD3D11":false,"FFlagDebugGraphicsDisableD3D11":true}' \
      > .tools/studio/current/ClientSettings/ClientAppSettings.json

# Wine 11's X11 driver loads this keyboard-layout library dynamically.
RUN apt-get update && apt-get install -y --no-install-recommends libxkbregistry0 && rm -rf /var/lib/apt/lists/*
ARG HOST_UID=1000
ARG HOST_GID=1000
RUN groupmod -g "${HOST_GID}" -n roblox ubuntu && \
    usermod -u "${HOST_UID}" -g roblox -l roblox -d /home/roblox -m ubuntu && \
    mkdir -p /state /workspace && chown roblox:roblox /state /workspace && \
    chmod -R a+rX /opt/roblox
COPY container/ /opt/roblox/container/
RUN chmod +x /opt/roblox/container/*.sh
ARG WEBVIEW2_VERSION=144.0.3719.92
ARG WEBVIEW2_SHA256=74d0bbcd2396ac37e89e47e8ce37a598fbb3206abd8bc6fb1f7de24b3fe924cd
COPY scripts/download_webview.py /opt/roblox/scripts/download_webview.py
RUN python3 /opt/roblox/scripts/download_webview.py --version "${WEBVIEW2_VERSION}" \
    --sha256 "${WEBVIEW2_SHA256}" --ca /opt/roblox/container/microsoft-root-2011.pem \
    --output /opt/roblox/.tools/webview2.exe
ENV WEBVIEW2_VERSION=${WEBVIEW2_VERSION}
ARG FIREFOX_VERSION=153.8.0esr
ARG FIREFOX_SHA256=a252c83e79b5520d452c6d49917c4ab3482ba9f35f856477b6c545efc5c493ac
RUN apt-get update && apt-get install -y --no-install-recommends \
    libgtk-3-0t64 libdbus-glib-1-2 libnss3 libx11-xcb1 libxt6t64 \
    xdg-utils desktop-file-utils && rm -rf /var/lib/apt/lists/* && \
    curl -fsSL --retry 3 "https://archive.mozilla.org/pub/firefox/releases/${FIREFOX_VERSION}/linux-x86_64/en-US/firefox-${FIREFOX_VERSION}.tar.xz" \
      -o /tmp/firefox.tar.xz && \
    echo "${FIREFOX_SHA256}  /tmp/firefox.tar.xz" | sha256sum -c - && \
    tar -xJf /tmp/firefox.tar.xz -C /opt/roblox/.tools && rm /tmp/firefox.tar.xz && \
    mkdir -p /opt/roblox/.tools/firefox/distribution && \
    printf '%s\n' '{"policies":{"DisableAppUpdate":true,"DontCheckDefaultBrowser":true}}' \
      > /opt/roblox/.tools/firefox/distribution/policies.json && \
    cp /opt/roblox/container/roblox-browser.desktop /opt/roblox/container/roblox-studio-auth.desktop /usr/share/applications/ && \
    update-desktop-database /usr/share/applications
ENV DISPLAY=:99 XDG_SESSION_TYPE=x11 WINEPREFIX=/state/wine WINEDEBUG=-all \
    WINEDLLOVERRIDES="dxdiagn,winemenubuilder.exe,mscoree,mshtml=" \
    WEBVIEW2_ADDITIONAL_BROWSER_ARGUMENTS=--disable-gpu \
    NVIDIA_VISIBLE_DEVICES=all NVIDIA_DRIVER_CAPABILITIES=graphics,utility,compute,display \
    PATH="/opt/roblox/.tools/bin:/opt/roblox/.tools/wine/bin:/opt/roblox/venv/bin:${PATH}" \
    USER=roblox HOME=/home/roblox
USER roblox
WORKDIR /workspace
EXPOSE 6080
HEALTHCHECK --interval=15s --timeout=5s --start-period=60s --retries=3 \
  CMD python /opt/roblox/container/healthcheck.py
ENTRYPOINT ["/opt/roblox/container/entrypoint.sh"]
