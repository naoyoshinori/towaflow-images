# towaflow-images

Multi-architecture (`linux/amd64`, `linux/arm64`) Docker images for TowaFlow, published to GitHub Container Registry (GHCR).

## Images

| Image | Description |
| --- | --- |
| `ghcr.io/naoyoshinori/towaflow-base` | Base runtime image (Debian Trixie, Node 26, Python 3.13, Playwright Chromium, common CLI tools, Office/PDF/data Python packages, `towaflow-runner`, non-root `towaflow` user, `/etc/agent-env.md`). |
| `ghcr.io/naoyoshinori/towaflow-antigravity` | `towaflow-base` with the Antigravity CLI (`agy`) preinstalled. |

Tags follow SemVer (`<X.Y.Z>`, `<X.Y>`, `latest`).

## Usage

```yaml
services:
  agent:
    image: ghcr.io/naoyoshinori/towaflow-antigravity:0.1
    working_dir: /workspace
    ipc: host
    shm_size: "1gb"
    volumes:
      - "${TOWAFLOW_WORK_DIR}:/workspace"
      - towaflow_home:/home/towaflow

volumes:
  towaflow_home:
    name: towaflow-agent-home
```

Omit `"${TOWAFLOW_WORK_DIR}:/workspace"` and `working_dir` to run in `/home/towaflow` without host project mounts.

## Volumes & Operations

- **`/home/towaflow` (fixed-name Docker volume)**: Declare a fixed `name:` (for example `towaflow-agent-home`) so resident Workspace projects (`towaflow-ws-<id>`) and ephemeral probes (`run --rm`) share the same authenticated home directory across Linux, macOS, and Windows without host UID/GID or NTFS permission workarounds.
- **`/workspace` (host bind mount)**: Mounts your project directory so you can edit and commit files directly from the host. The container runs as non-root `towaflow` (UID/GID `1000`, no `sudo`).
- **In-container environment doc**: Preinstalled tools and Python packages are documented at `/etc/agent-env.md` (`$AGENT_ENV_DOC`, read-only so named volume mounts never mask image updates).

Common day-to-day commands:

```bash
# Pull the latest base image (existing credentials in towaflow-agent-home are preserved)
docker pull ghcr.io/naoyoshinori/towaflow-antigravity:0.1

# Reset container-stored credentials and home state cleanly (host workspaces are untouched)
docker volume rm towaflow-agent-home
```

## Authentication

### API keys

Forward provider API keys from your host environment by listing them in both `security.pass_env` (`config.toml`) and `environment:` in your Container Profile Compose YAML (for example `GEMINI_API_KEY`, `ANTHROPIC_API_KEY`, `OPENAI_API_KEY`, `GH_TOKEN`).

### OAuth / Subscription login (first-time setup)

Because TowaFlow runs `towaflow-runner` non-interactively, sign in once into the shared named volume from your terminal:

```bash
docker run --rm -it   -v towaflow-agent-home:/home/towaflow   --entrypoint bash   ghcr.io/naoyoshinori/towaflow-antigravity:0.1   -lc "agy login --no-browser"
```

Open the printed URL in your host browser and complete login. Credentials persist inside `towaflow-agent-home` across container restarts, Workspace recreations, and image upgrades.

## License

MIT — see [LICENSE](LICENSE).
