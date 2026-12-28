# towaflow-images

Multi-architecture (`linux/amd64`, `linux/arm64`) Docker images for TowaFlow, published to GitHub Container Registry (GHCR).

## Images

| Image | Description |
| --- | --- |
| `ghcr.io/naoyoshinori/towaflow-base` | Base runtime image (Debian Trixie, Node 26, Python 3.13, Playwright Chromium, common CLI tools, Office/PDF/data Python packages, `towaflow-runner`, non-root `towaflow` user). |
| `ghcr.io/naoyoshinori/towaflow-antigravity` | `towaflow-base` with the Antigravity CLI (`agy`) preinstalled. |

Tags follow SemVer (`<X.Y.Z>`, `<X.Y>`, `latest`).

## Usage

```yaml
services:
  agent:
    image: ghcr.io/naoyoshinori/towaflow-antigravity:0.1
    working_dir: /workspace
    volumes:
      - "${TOWAFLOW_WORK_DIR}:/workspace"
```

Omit `volumes` and `working_dir` to run in `/home/towaflow` without host mounts.

## License

MIT — see [LICENSE](LICENSE).
