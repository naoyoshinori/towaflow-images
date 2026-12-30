# TowaFlow Container Environment (`/etc/agent-env.md`)

## User & Permissions

- You run as the non-root user `towaflow` (UID/GID `1000`, no `sudo`).
- System directories and `/opt/venv` are read-only; `/home/towaflow`, `/workspace`, and `/mnt` are writable.

## Working Directories

- `/workspace`: Standard host project mount point when configured in `compose.yaml` (`working_dir: /workspace`).
- `/home/towaflow`: Writable container home (persisted via a fixed-name Docker volume such as `towaflow-agent-home`) and default `WORKDIR` when running without host mounts.

## Preinstalled Toolchain

- **CLI**: `git`, `gh`, `rg`, `fd`, `jq`, `sqlite3`, `unzip`, `zip`, `zstd`, `tree`, `file`, `patch`, `less`, `wget`, `curl`, `pdftotext` (`poppler-utils`), `node`, `npm`, `tsc`, `python`, `uv`, `uvx`, `towaflow-runner`.
- **Python (`/opt/venv`)**:
  - Office & PDF: `openpyxl`, `python-docx`, `python-pptx`, `pypdf`, `pdfplumber`, `reportlab`, `pillow`
  - Parsing & Data: `pyyaml`, `beautifulsoup4`, `lxml`, `charset-normalizer`, `pandas`, `matplotlib`
  - Browser & Fonts: `playwright` with Chromium (`PLAYWRIGHT_BROWSERS_PATH=/opt/ms-playwright`) and Japanese Gothic font (`fonts-ipafont-gothic`)

## Installing Additional Tools & Packages

Do not run `apt-get` or write to `/opt/venv`. Install extra tools under `$HOME` (`~/.local/bin` is already on `PATH`):

```bash
# Project-local or scratch Python virtual environment
uv venv ~/venv && uv pip install --python ~/venv/bin/python <package>

# Standalone Python CLI tools (installed into ~/.local/bin)
uv tool install <tool>

# Node CLI tools under ~/.local
npm install --prefix ~/.local <package>
```
