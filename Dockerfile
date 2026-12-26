FROM debian:trixie-slim

ENV DEBIAN_FRONTEND=noninteractive \
    LANG=C.UTF-8 \
    ENV PULSE_SERVER=unix:/run/user/1000/pulse/native

# Install Mopidy 3.x, audio-only GStreamer plugins, PulseAudio client
RUN apt-get update && apt-get install -y --no-install-recommends \
    mopidy \
    gstreamer1.0-tools \
    gstreamer1.0-plugins-base \
    gstreamer1.0-plugins-good \
    gstreamer1.0-pulseaudio \
    libpulse0 \
    python3-pip \
    python3-setuptools \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Install Mopidy-Iris only (Mopidy 3.x already from apt)
RUN python3 -m pip install --break-system-packages --no-deps --no-cache-dir \
    Mopidy-Iris==3.69.3

# Clean up docs, man, locales
RUN rm -rf /usr/share/doc /usr/share/man /usr/share/locale \
           /usr/share/icons /usr/share/fonts /usr/share/pixmaps

# Create mount points
RUN mkdir -p /config /data /music /tmp/pulse

EXPOSE 6680 6600

CMD ["/usr/bin/mopidy", "--config", "/config/mopidy.conf"]
