#!/bin/bash
# set -e

# Wait for XDG_RUNTIME_DIR
until [ -d "${XDG_RUNTIME_DIR}" ]; do sleep 0.5; done

export DISPLAY="${DISPLAY:-:20}"
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/tmp}"

if [ ! -e "/tmp/.X${DISPLAY#:}-lock" ]; then
  echo "Starting Xvfb on display ${DISPLAY}..."
  Xvfb "$DISPLAY" -screen 0 1920x1080x24 &
  sleep 1
fi

sleep 2

# Start KDE desktop environment
export XDG_SESSION_ID="${DISPLAY#*:}"
export QT_LOGGING_RULES="${QT_LOGGING_RULES:-*.debug=false;qt.qpa.*=false}"
/usr/bin/dbus-launch --exit-with-session /usr/bin/xfce4-session &

echo "Session Running. Press [Return] to exit."
read
