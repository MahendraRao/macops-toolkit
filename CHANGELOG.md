# Changelog

Notable changes to MacOps Toolkit will be documented here.

## [Unreleased]

### Added

- Bash-based macOS maintenance engine
- Homebrew diagnostics, upgrades and cleanup
- NVM runtime and npm prefix validation
- npm global package diagnostics
- Vercel CLI maintenance
- Claude Code, Codex and Supabase version checks
- Optional MCP connectivity diagnostics
- Local maintenance logs
- Disk utilization reporting
- Initial Bats automated test suite
- GitHub Actions macOS CI workflow
- Project documentation and contribution guidelines
- MIT License

### Changed

- Improved NVM runtime selection and PATH validation
- Updated GitHub Actions Checkout from v4 to v6

### Fixed

- Incorrect selection of Homebrew Node.js during NVM maintenance
- ShellCheck handling of dynamically sourced NVM dependencies
