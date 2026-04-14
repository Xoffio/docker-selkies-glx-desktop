# ARG SELKIES_BRANCH=main
ARG SELKIES_BRANCH=v1.6.2

# FROM ghcr.io/selkies-project/selkies/py-build:${SELKIES_BRANCH} AS selkies-py
# FROM ghcr.io/selkies-project/selkies/gst-web:${SELKIES_BRANCH} AS selkies-web
FROM ghcr.io/selkies-project/selkies-gstreamer/py-build:${SELKIES_BRANCH} AS selkies-py
FROM ghcr.io/selkies-project/selkies-gstreamer/gst-web:${SELKIES_BRANCH} AS selkies-web

FROM rockylinux:9

# Install essential dependencies
RUN dnf update -y && \
    dnf install --setopt=install_weak_deps=False --allowerasing -y \
    dnf-utils \
    gcc \
    gcc-c++ \
    ca-certificates \
    curl \
    git \
    gzip \
    epel-release \
    tar && \
    dnf clean all && \
    rm -rf /var/cache/dnf /var/log/dnf* /var/log/yum* /tmp/* /var/tmp/*

RUN dnf config-manager --set-enabled crb
RUN dnf install -y \
        https://mirrors.rpmfusion.org/free/el/rpmfusion-free-release-$(rpm -E %rhel).noarch.rpm \
        https://mirrors.rpmfusion.org/nonfree/el/rpmfusion-nonfree-release-$(rpm -E %rhel).noarch.rpm

# Install GST-Python dependencies, Meson, and Ninja
RUN dnf install --setopt=install_weak_deps=False -y \
    python3-pip \
    python3-xlib \
    python3-setuptools \
    jq \
    python3-devel && \
    pip3 install --no-cache-dir meson ninja gitlint tomli && \
    dnf clean all && \
    rm -rf /var/cache/dnf /var/log/dnf* /var/log/yum* /tmp/* /var/tmp/*

# Get GStream component
COPY --from=gstreamer /opt/selkies-latest.tar.gz /tmp/selkies-latest.tar.gz
RUN tar -xzvf /tmp/selkies-latest.tar.gz -C /opt && \
    rm /tmp/selkies-latest.tar.gz

# Get the Python component
RUN SELKIES_VERSION="$(curl -fsSL "https://api.github.com/repos/selkies-project/selkies/releases/latest" | jq -r '.tag_name' | sed 's/[^0-9\.\-]*//g')" && \
  cd /tmp && curl -O -fsSL "https://github.com/selkies-project/selkies/releases/download/v${SELKIES_VERSION}/selkies_gstreamer-${SELKIES_VERSION}-py3-none-any.whl" \
  && pip3 install --no-cache-dir --force-reinstall "selkies_gstreamer-${SELKIES_VERSION}-py3-none-any.whl" "websockets<14.0" \
  && rm -f "selkies_gstreamer-${SELKIES_VERSION}-py3-none-any.whl"

# COPY --from=selkies-py /opt/pypi/dist/*.whl /tmp/
# RUN dnf install -y libxkbcommon-devel
# RUN dnf config-manager --set-enabled crb
# RUN dnf install -y libevdev-devel
# RUN dnf install -y libxkbcommon-devel 2>/dev/null | tail -3 && rpm -q libxkbcommon
# RUN pip3 install --no-cache-dir \
#         "websockets>=13.0" \
#         "gputil" \
#         "prometheus_client" \
#         "msgpack" \
#         "pynput" \
#         "psutil" \
#         "watchdog" \
#         "Pillow" \
#         "python-xlib @ https://github.com/selkies-project/python-xlib/archive/master.zip" \
#         "pixelflux" \
#         "pcmflux" \
#         "xkbcommon==0.3.0" \
#         "distro" \
#         "pulsectl" \
#         "pasimple" \
#         "aioice>=0.10.1,<1.0.0" \
#         "av" \
#         "cffi>=1.0.0" \
#         "cryptography>=44.0.0" \
#         "google-crc32c>=1.1" \
#         "pyee>=13.0.0" \
#         "pylibsrtp>=0.10.0" \
#         "pyopenssl>=25.0.0" \
#         "aiohttp>=3.7.0" \
#         "aiofiles>=25.1.0" && \
#     pip3 install --no-cache-dir --force-reinstall --no-deps /tmp/*.whl && \
#     rm /tmp/*.whl
# RUN pip3 install --no-cache-dir aiohttp Pillow
# RUN pip3 install --no-cache-dir "xkbcommon==0.3.0" && \
#     pip3 install --no-cache-dir --force-reinstall --no-deps /tmp/*.whl && \
#     rm /tmp/*.whl

# Get the Web component
COPY --from=selkies-web /usr/share/nginx/html /opt/gst-web

# -----

RUN dnf install -y \
        gstreamer1 \
        gstreamer1-devel \
        gstreamer1-plugins-base \
        gstreamer1-plugins-good \
        gstreamer1-plugins-bad-free \
        gstreamer1-plugins-ugly-free \
        gstreamer1-plugins-base-devel \
        libnice \
        libnice-devel \
        libnice-gstreamer1

RUN dnf install -y \
    python3-gobject \
    python3-gobject-devel \
    gobject-introspection \
    gobject-introspection-devel \
    opus \
    libsrtp \
    libX11 \
    libXdamage \
    libXfixes \
    x264-libs \ 
    xsel

RUN dnf install -y xorg-x11-server-Xvfb

# Install TURN dependencies
RUN dnf install -y coturn

# Configure coTURN script
COPY start-turnserver.sh /etc/start-turnserver.sh
RUN chmod 755 /etc/start-turnserver.sh

# Nginx dependencies and config
RUN mkdir -p /etc/nginx/sites-available /etc/nginx/sites-enabled /etc/nginx/conf.d
RUN dnf install -y nginx httpd-tools nmap-ncat && dnf clean all
RUN mkdir -p /etc/ssl/private \
    && openssl req -x509 -nodes -days 3650 -newkey rsa:2048 \
       -keyout /etc/ssl/private/ssl-cert-snakeoil.key \
       -out /etc/ssl/certs/ssl-cert-snakeoil.pem \
       -subj '/CN=localhost' \
    && chmod 644 /etc/ssl/certs/ssl-cert-snakeoil.pem \
    && chmod 640 /etc/ssl/private/ssl-cert-snakeoil.key \
    && chown ubuntu:ubuntu /etc/ssl/private/ssl-cert-snakeoil.key /etc/ssl/certs/ssl-cert-snakeoil.pem || true
RUN mkdir -p /var/log/nginx && \
    chown -R nginx:nginx /var/log/nginx

# Install PipeWire and WirePlumber (available on Rocky 9)
RUN dnf install -y \
        pipewire \
        pipewire-alsa \
        pipewire-jack-audio-connection-kit \
        pipewire-pulseaudio \
        pipewire-utils \
        wireplumber \
    && dnf clean all && rm -rf /var/cache/dnf/* /var/log/* /tmp/* /var/tmp/*

# DBUS
RUN dnf install -y --allowerasing \
    dbus \
    dbus-x11
# dbus-daemon to the below address is required during startup
ENV DBUS_SYSTEM_BUS_ADDRESS="unix:path=${XDG_RUNTIME_DIR:-/tmp}/dbus-system-bus"


# system req
RUN dnf install -y xclip xsel && dnf clean all

RUN dnf install -y \
    @xfce \
    xfce4-session \
    && dnf clean all


# Ngix setup
RUN (sed -i -e 's/\/var\/log\/nginx\/access\.log/\/dev\/stdout/g' -e 's/\/var\/log\/nginx\/error\.log/\/dev\/stderr/g' /etc/nginx/nginx.conf || true) \
    && (sed -i 's/\/run\/nginx\.pid/\/tmp\/nginx\.pid/g' /etc/nginx/nginx.conf || true) \
    && (echo "error_log /dev/stderr;" >> /etc/nginx/nginx.conf || true) \
    # Create NGINX sites-available directory (Rocky does not have it by default)
    && mkdir -p /etc/nginx/sites-available /etc/nginx/sites-enabled /etc/nginx/conf.d

RUN dnf install -y procps-ng && dnf clean all

# Supervisord
RUN dnf install -y supervisor
COPY supervisord.conf /etc/supervisord.conf
RUN chmod -f 755 /etc/supervisord.conf



ENV XDG_RUNTIME_DIR=/tmp/runtime-user

COPY selkies-gstreamer-entrypoint.sh /etc/selkies-gstreamer-entrypoint.sh
RUN chmod -f 755 /etc/selkies-gstreamer-entrypoint.sh

COPY entrypoint.sh /etc/entrypoint.sh
RUN chmod -f 755 /etc/entrypoint.sh

RUN mkdir -p /var/log/coturn && chown root:root /var/log/coturn

# RUN chmod +x /entrypoint.sh
# CMD ["/entrypoint.sh"]
ENTRYPOINT ["/usr/bin/supervisord"]
