# MacOps Toolkit

[![MacOps CI](https://github.com/MahendraRao/macops-toolkit/actions/workflows/ci.yml/badge.svg)](https://github.com/MahendraRao/macops-toolkit/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
![Platform](https://img.shields.io/badge/platform-macOS-black)
![Shell](https://img.shields.io/badge/shell-Bash-blue)
![Status](https://img.shields.io/badge/status-in%20development-orange)

Local-first maintenance and developer environment diagnostics for macOS.

MacOps Toolkit brings repeatable automation, diagnostics and structured
maintenance practices to macOS development environments.

Built with Bash. Designed for developers, DevOps engineers, SREs and
Mac users who want greater visibility into their development tools.

## Why MacOps?

Maintaining a development environment often involves multiple package
managers, runtime versions, conflicting executable paths and repetitive
maintenance commands.

MacOps Toolkit consolidates these operations into a single maintenance
engine while keeping users in control of system changes.

## Current features

- Homebrew diagnostics and package maintenance
- NVM runtime and npm prefix validation
- Node.js executable path inspection
- Global npm package diagnostics
- Vercel CLI maintenance for supported NVM installations
- Claude Code version detection
- Codex and Supabase CLI version checks
- Optional Claude and Codex MCP diagnostics
- npm cache verification
- Disk utilization reporting
- Local maintenance logs
- Automated Bash validation and testing

## Requirements

- macOS
- Bash 3.2 or later
- Git for cloning the repository
- Internet access for online checks and updates

### Optional integrations

The following tools are relevant to specific checks:

- Homebrew
- NVM and Node.js
- npm, pnpm and Corepack
- Claude Code
- OpenAI Codex CLI
- Vercel CLI
- Supabase CLI

MacOps is under active development. Behaviour on machines without
these optional integrations is still being tested.

## Getting started

Clone the repository:

```bash
git clone https://github.com/MahendraRao/macops-toolkit.git
cd macops-toolkit
```

Until the first merge into main, switch to the development branch:

```bash
git switch feature/cli-foundation
```

Review the script before running it:

```bash
less scripts/mac-maintenance.sh
```

Display available options:

```bash
bash scripts/mac-maintenance.sh --help
```

Run diagnostics:

```bash
bash scripts/mac-maintenance.sh --check
```

## Usage

| Command | Description |
|---|---|
| `--check` | Run environment diagnostics |
| `--maintain` | Perform supported maintenance and updates |
| `--check --mcp` | Run diagnostics with MCP status |
| `--maintain --mcp` | Run maintenance with MCP status |
| `--help` | Display available options |

### Standard maintenance

```bash
bash scripts/mac-maintenance.sh --maintain
```

### Full maintenance

```bash
bash scripts/mac-maintenance.sh --maintain --mcp
```

Maintenance mode can upgrade installed Homebrew packages, clean
Homebrew caches and update the existing NVM-managed Vercel CLI.
Review the source and available updates before proceeding.

## Safety and limitations

- Diagnostics are the default mode.
- Maintenance requires an explicit flag.
- The script does not request sudo privileges itself.
- Legacy Node.js installations are reported, not deleted.
- The npx cache is not automatically deleted.
- NVM runtime versions are not automatically upgraded.
- Homebrew-managed runtimes may be upgraded by Homebrew.
- Project builds and deployments are not performed.
- MCP configuration and authentication are not intentionally changed.
- No AI subscription is required for core maintenance.

Individual package managers may prompt for approval or perform their
own network and installation operations.

## Logs

Maintenance logs are stored locally:

```text
~/Library/Logs/mac-dev-maintenance/
```

Open the log directory:

```bash
open "$HOME/Library/Logs/mac-dev-maintenance"
```

Logs may contain local paths, usernames, package versions and account
information. Review and redact them before sharing.

## Testing

Install development dependencies:

```bash
brew install shellcheck bats-core
```

Run validation:

```bash
/bin/bash -n scripts/mac-maintenance.sh
shellcheck -s bash scripts/mac-maintenance.sh
bats tests/
```

The initial test suite validates syntax, script availability,
help output and argument handling. It does not exercise real upgrades.

## Project structure

```text
macops-toolkit/
├── .github/workflows/ci.yml
├── scripts/mac-maintenance.sh
├── tests/maintenance.bats
├── README.md
├── LICENSE
├── CONTRIBUTING.md
├── SECURITY.md
└── CHANGELOG.md
```

## Roadmap

- [x] Bash maintenance engine
- [x] Homebrew diagnostics
- [x] NVM environment validation
- [x] Local logging
- [x] Automated CLI tests
- [x] GitHub Actions CI
- [ ] Independent Linux and macOS CI jobs
- [ ] Modular command-line interface
- [ ] Structured JSON reports
- [ ] Selective package updates
- [ ] Native SwiftUI desktop application
- [ ] Scheduled maintenance
- [ ] Optional AI-assisted diagnostics
- [ ] Installation and uninstallation utilities

## Contributing

Contributions, suggestions and bug reports are welcome.

Read [CONTRIBUTING.md](CONTRIBUTING.md) before submitting changes.

## Security

Please review [SECURITY.md](SECURITY.md) before reporting security issues.

## Author

**Mahendra Rao**

[GitHub](https://github.com/MahendraRao)

## License

Distributed under the [MIT License](LICENSE).
