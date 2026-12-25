# Mopidy PipeWire Raspberry Pi

Lightweight ARM64 Docker image for running Mopidy on Raspberry Pi and sending audio to **PipeWire on the host** through its PulseAudio-compatible socket (`pipewire-pulse`). PipeWire stays on the host; the container uses GStreamer `pulsesink` as a client.

## Pull image

```bash
docker pull ghcr.io/sektikuswantoro/mopidy-pipewire-raspberry:trixie-slim
```

The image targets `linux/arm64`. `latest` is also published.

## Included

- Debian Trixie slim
- Mopidy 3.4.2
- Mopidy-Iris 3.69.3
- GStreamer `pulsesink`, `equalizer-nbands`, and `rglimiter`
- Parametric EQ with up to 64 bands; image ships no forced EQ profile

## Raspberry Pi host setup

Install PipeWire and its PulseAudio protocol compatibility service on the Pi host. Start the user services and confirm the socket exists. Replace UID `1000` if your audio user has a different UID.

```bash
sudo apt update
sudo apt install -y pipewire pipewire-pulse wireplumber
systemctl --user enable --now pipewire pipewire-pulse wireplumber

test -S /run/user/1000/pulse/native && echo "PipeWire Pulse socket ready"
```

For Raspberry Pi OS Lite/headless, enable lingering so user services stay up after logout and start at boot:

```bash
sudo loginctl enable-linger "$USER"
```

## Docker Compose example

```yaml
services:
  mopidy:
    image: ghcr.io/sektikuswantoro/mopidy-pipewire-raspberry:trixie-slim
    container_name: mopidy
    restart: unless-stopped
    user: "1000:1000" # Match host user that owns the PipeWire socket
    environment:
      PULSE_SERVER: unix:/tmp/pulse/native
      TZ: Asia/Jakarta
    ports:
      - "6680:6680"
      - "6600:6600"
    volumes:
      - ./config:/config
      - ./data:/data
      - /path/to/music:/music:ro
      - /run/user/1000/pulse/native:/tmp/pulse/native
```

Replace `/path/to/music` and UID as needed. The host socket must exist before Mopidy starts. Do not map `/dev/snd` for this socket-based setup; host PipeWire owns hardware routing.

Mopidy reads `/config/mopidy.conf`. Minimal audio and persistent state configuration:

```ini
[core]
restore_state = true
data_dir = /data/mopidy

[audio]
output = audioconvert ! audioresample ! equalizer-nbands num-bands=5 band0::freq=60.0 band0::bandwidth=40.0 band0::gain=3.0 band1::freq=120.0 band1::bandwidth=60.0 band1::gain=2.0 band2::freq=1000.0 band2::bandwidth=500.0 band2::gain=0.0 band3::freq=4000.0 band3::bandwidth=2000.0 band3::gain=0.0 band4::freq=10000.0 band4::bandwidth=4000.0 band4::gain=-1.0 ! rglimiter ! audioconvert ! pulsesink server=unix:/tmp/pulse/native
```

These EQ gains are a conservative example, not speaker calibration. Lower gains if audio clips or the speaker sounds strained. Keep `./data` persistent to retain Mopidy state after container recreation.

Open Iris at `http://<raspberry-pi-address>:6680`.

## Verify

```bash
docker compose up -d
docker logs -f mopidy
```

If audio fails, verify the host socket, container user UID, bind mount destination, and `PULSE_SERVER` path. They must refer to the same socket.

## Build locally

```bash
docker build -t local/mopidy-pipewire-raspberry:trixie-slim .
```

GitHub Actions builds and publishes the ARM64 image to GHCR on pushes to `main`.
