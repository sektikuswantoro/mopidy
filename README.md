# Mopidy Trixie Slim

Custom ARM64 image based on Debian Trixie with Mopidy 3.4.2, Mopidy-Iris 3.69.3, GStreamer audio plugins, `equalizer-nbands`, `rglimiter`, and PulseAudio output support.

## Pull

```bash
docker pull ghcr.io/sektikuswantoro/mopidy:trixie-slim
```

## Audio features

- Mopidy 3.4.2
- Mopidy-Iris 3.69.3
- GStreamer `equalizer-nbands` parametric EQ (up to 64 bands)
- GStreamer `rglimiter`
- `pulsesink` for PulseAudio/PipeWire-compatible audio sockets

The image does not set EQ gains or mount audio sockets. Configure them in Mopidy's existing config and Compose deployment. For a host socket bind-mounted to `/tmp/pulse/native`, use `pulsesink server=unix:/tmp/pulse/native`.

## Build locally

```bash
docker build -t local/mopidy:trixie-slim .
```

## GitHub Actions

Pushes to `main` build and publish the ARM64 image to GHCR as `trixie-slim` and `latest`. GitHub Actions uses the repository-scoped `GITHUB_TOKEN`; no PAT secret needed.
