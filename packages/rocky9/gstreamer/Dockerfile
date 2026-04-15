FROM rockylinux:9

# Install essential dependencies
RUN dnf update -y && \
    dnf install --setopt=install_weak_deps=False --allowerasing -y \
    dnf-utils \
    gcc \
    gcc-c++ \
    make \
    ca-certificates \
    curl \
    git \
    gzip \
    pkgconf-pkg-config \
    tar \
    xz && \
    dnf clean all && \
    rm -rf /var/cache/dnf /var/log/dnf* /var/log/yum* /tmp/* /var/tmp/*

# Install build dependencies
RUN dnf install -y epel-release && \
    dnf config-manager --set-enabled crb && \
    dnf update -y && \
    dnf install --setopt=install_weak_deps=False --allowerasing -y \
    autoconf \
    automake \
    binutils \
    bison \
    flex \
    gettext \
    libtool \
    nasm \
    valgrind \
    yasm \
    gmp-devel \
    gsl-devel \
    libgcrypt-devel \
    gobject-introspection-devel \
    glib-networking \
    glib2-devel \
    libgudev-devel \
    alsa-lib-devel \
    jack-audio-connection-kit-devel \
    opus-devel \
    pulseaudio-libs-devel \
    openssl-devel \
    libva-devel \
    libvpx-devel \
    libdrm-devel \
    mesa-libEGL-devel \
    mesa-libGL-devel \
    mesa-libGLES-devel \
    libglvnd-devel \
    wayland-protocols-devel \
    wayland-devel \
    libX11-devel \
    libxcb-devel \
    libXdamage-devel \
    libXfixes-devel \
    libXv-devel \
    libXtst-devel \
    libXext-devel \
    libaom-devel \
    # svt-av1 \
    cmake ninja-build \
    && dnf clean all && \
    rm -rf /var/cache/dnf /var/log/dnf* /var/log/yum* /tmp/* /var/tmp/*

# Install the rest of build dependencies
RUN dnf install -y \
    https://mirrors.rpmfusion.org/free/el/rpmfusion-free-release-9.noarch.rpm \
    https://mirrors.rpmfusion.org/nonfree/el/rpmfusion-nonfree-release-9.noarch.rpm && \
    dnf install --setopt=install_weak_deps=False -y \
    x264-devel \
    x265-devel \
    openh264-devel \
    svt-av1-devel && \
    dnf clean all && \
    rm -rf /var/cache/dnf /var/log/dnf* /var/log/yum* /tmp/* /var/tmp/*

# Install GST-Python dependencies, Meson, and Ninja
RUN dnf install --setopt=install_weak_deps=False -y \
    python3-pip \
    python3-devel \
    python3-gobject-devel && \
    pip3 install --no-cache-dir meson ninja gitlint tomli && \
    dnf clean all && \
    rm -rf /var/cache/dnf /var/log/dnf* /var/log/yum* /tmp/* /var/tmp/*

RUN git clone --depth 1 --branch v2.3.0 https://gitlab.com/AOMediaCodec/SVT-AV1.git && \
    cd SVT-AV1 && \
    cmake -B build -G Ninja \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX=/usr \
    -DBUILD_SHARED_LIBS=ON \
    -DBUILD_TESTING=OFF \
    -DBUILD_APPS=OFF && \
    ninja -C build && \
    ninja -C build install && \
    ldconfig && \
    cd .. && rm -rf SVT-AV1

# GStreamer monorepo build with prefix for standalone install
WORKDIR /src
ARG GSTREAMER_VERSION="1.24.12"

# Clone first as a separate step so it gets cached
RUN git clone --single-branch --depth 1 --branch "${GSTREAMER_VERSION}" \
    "https://gitlab.freedesktop.org/gstreamer/gstreamer.git"

# Install Rust + cargo-c
RUN curl --proto '=https' --tlsv1.2 -fsSL "https://sh.rustup.rs" | sh -s -- -y && \
    . "$HOME/.cargo/env" && \
    cargo install cargo-c

RUN dnf install -y webrtc-audio-processing-devel libnice-devel libsrtp-devel orc-devel

RUN . "$HOME/.cargo/env" && \
    mkdir -p /opt/gstreamer && \
    cd /src/gstreamer && \
    meson setup --prefix /opt/gstreamer --buildtype=release \
    -Dauto_features=disabled \
    -Dgst-plugins-bad:aom=enabled \
    -Dgst-plugins-bad:svtav1=enabled \
    -Ddoc=disabled -Ddevtools=disabled -Dexamples=disabled -Dgst-examples=disabled -Dnls=disabled -Dtests=disabled -Dqt5=disabled -Dqt6=disabled -Dpython=enabled -Dgst-python:plugin=enabled -Dgstreamer:coretracers=enabled -Dgstreamer:ptp-helper-permissions=none -Dintrospection=enabled -Dorc=enabled -Dwebrtc=enabled -Dgst-plugins-bad:webrtcdsp=enabled -Dtls=enabled -Dgst-plugins-bad:dtls=enabled -Dgst-plugins-good:rtp=enabled -Dgst-plugins-bad:rtp=enabled -Dgst-plugins-good:rtpmanager=enabled -Dgst-plugins-bad:srtp=enabled -Dgst-plugins-bad:sctp=enabled -Dgst-plugins-bad:sdp=enabled -Dlibnice=enabled -Dtools=enabled -Dgpl=enabled -Dbase=enabled -Dgood=enabled -Dbad=enabled -Dugly=enabled -Drs=enabled -Dlibav=disabled -Dgst-plugins-base:gl=enabled -Dgst-plugins-base:gl-graphene=enabled -Dgst-plugins-bad:gl=enabled -Dgst-plugins-base:app=enabled -Dgst-plugins-base:audioconvert=enabled -Dgst-plugins-base:audiotestsrc=enabled -Dgst-plugins-base:compositor=enabled -Dgst-plugins-base:drm=enabled -Dgst-plugins-base:encoding=enabled -Dgst-plugins-base:gio=enabled -Dgst-plugins-base:gio-typefinder=enabled -Dgst-plugins-base:overlaycomposition=enabled -Dgst-plugins-base:playback=enabled -Dgst-plugins-base:rawparse=enabled -Dgst-plugins-base:subparse=enabled -Dgst-plugins-base:tcp=enabled -Dgst-plugins-good:udp=enabled -Dgst-plugins-good:soup=enabled -Dgst-plugins-good:asm=enabled -Dgst-plugins-base:typefind=enabled -Dgst-plugins-base:videoconvertscale=enabled -Dgst-plugins-base:videorate=enabled -Dgst-plugins-base:videotestsrc=enabled -Dgst-plugins-base:volume=enabled -Dgst-plugins-base:opus=enabled -Dgst-plugins-bad:opus=enabled -Dgst-plugins-good:pulse=enabled -Dgst-plugins-base:alsa=enabled -Dgst-plugins-good:jack=enabled -Dgst-plugins-base:x11=enabled -Dgst-plugins-bad:x11=enabled -Dgst-plugins-base:xi=enabled -Dgst-plugins-base:xshm=enabled -Dgst-plugins-good:ximagesrc=enabled -Dgst-plugins-good:ximagesrc-xshm=enabled -Dgst-plugins-good:ximagesrc-xfixes=enabled -Dgst-plugins-good:ximagesrc-xdamage=enabled -Dgst-plugins-good:ximagesrc-navigation=enabled -Dgst-plugins-bad:qsv=enabled -Dgst-plugins-bad:va=enabled -Dgst-plugins-bad:drm=enabled -Dgst-plugins-bad:udev=enabled -Dgst-plugins-bad:nvcodec=enabled -Dgst-plugins-good:v4l2=enabled -Dgst-plugins-good:v4l2-gudev=enabled -Dgst-plugins-bad:v4l2codecs=enabled -Dgst-plugins-bad:openh264=enabled -Dgst-plugins-good:vpx=enabled -Dgst-plugins-ugly:x264=enabled -Dgst-plugins-bad:x265=enabled -Dgst-plugins-rs:webrtc=enabled -Dgst-plugins-rs:webrtchttp=enabled -Dgst-plugins-rs:rtp=enabled -Dgst-plugins-rs:rav1e=enabled \
    builddir 2>&1 || { \
    echo "=== MESON ERRORS ==="; \
    grep -E "ERROR|error|Could not|NOT found|Unknown option|Invalid" ./builddir/meson-logs/meson-log.txt | head -50; \
    echo "=== FULL LOG TAIL ==="; \
    tail -50 ./builddir/meson-logs/meson-log.txt; \
    exit 1; \
    }
# Build and install
RUN . "$HOME/.cargo/env" && \
    cd gstreamer && \
    ninja -C builddir && \
    meson install -C builddir && \
    rm -rf builddir && \
    rustup self uninstall -y

RUN PYTHON_VERSION="$(python3 -c 'import sys; print(f"{sys.version_info.major}.{sys.version_info.minor}")')" && \
    cat > /opt/gstreamer/gst-env << EOF 
#!/bin/bash
export GSTREAMER_PATH="\${GSTREAMER_PATH:-\$(cd \$(dirname \${BASH_SOURCE[0]:-\${(%):-%x}}) && pwd)}"
export PATH="\${GSTREAMER_PATH}/bin\${PATH:+:\${PATH}}"
export LD_LIBRARY_PATH="\${GSTREAMER_PATH}/lib64\${LD_LIBRARY_PATH:+:\${LD_LIBRARY_PATH}}"
export GST_PLUGIN_PATH="\${GSTREAMER_PATH}/lib64/gstreamer-1.0\${GST_PLUGIN_PATH:+:\${GST_PLUGIN_PATH}}"
export GST_PLUGIN_SYSTEM_PATH="\${XDG_DATA_HOME:-\${HOME:-~}/.local/share}/gstreamer-1.0/plugins:/usr/lib64/gstreamer-1.0\${GST_PLUGIN_SYSTEM_PATH:+:\${GST_PLUGIN_SYSTEM_PATH}}"
export GI_TYPELIB_PATH="\${GSTREAMER_PATH}/lib64/girepository-1.0:/usr/lib64/girepository-1.0\${GI_TYPELIB_PATH:+:\${GI_TYPELIB_PATH}}"
export PYTHONPATH="\${GSTREAMER_PATH}/lib64/python${PYTHON_VERSION}/site-packages\${PYTHONPATH:+:\${PYTHONPATH}}"
EOF
RUN chmod +x /opt/gstreamer/gst-env

# # Bundle external shared-library dependencies into /opt/gstreamer/lib64
# # so the tarball is self-contained (no need to install x264-libs, libnice, etc.)
# RUN set -e && \
#     TARGET_LIB=/opt/gstreamer/lib64 && \
#     # Collect all .so paths our binaries/libs depend on
#     find /opt/gstreamer -type f \( -name '*.so*' -o -executable \) -print0 | \
#     xargs -0 ldd 2>/dev/null | \
#     grep '=> /' | awk '{print $3}' | sort -u | \
#     while read -r lib; do \
#         # Skip libs already inside our prefix
#         case "$lib" in /opt/gstreamer/*) continue ;; esac; \
#         # Skip glibc/ld/vdso/kernel-level libs (must match the host)
#         basename="$(basename "$lib")"; \
#         case "$basename" in \
#             ld-linux*|libc.so*|libm.so*|libdl.so*|librt.so*|libpthread.so*|\
#             libstdc++.so*|libgcc_s.so*|linux-vdso*|libmvec.so*|libresolv.so*|\
#             libnss_*|libnsl*) continue ;; \
#         esac; \
#         # Copy if not already present
#         [ ! -f "$TARGET_LIB/$basename" ] && cp -v "$lib" "$TARGET_LIB/" || true; \
#     done && \
#     ldconfig -n "$TARGET_LIB" && echo "Bundled shared libraries:" && ls -l "$TARGET_LIB"

COPY bundle-libs.sh /tmp/bundle-libs.sh
RUN chmod +x /tmp/bundle-libs.sh && \
    /tmp/bundle-libs.sh /opt/gstreamer/lib64 /opt/gstreamer && \
    rm /tmp/bundle-libs.sh

# Bundle build result to tarball
RUN cd /opt && tar -czvf selkies-latest-static.tar.gz gstreamer
