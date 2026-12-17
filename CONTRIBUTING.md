# Contributing to MacOps Toolkit

Thank you for your interest in improving MacOps Toolkit.

## Getting started

1. Fork the repository.
2. Clone your fork.
3. Create a feature or bug-fix branch.
4. Make focused changes.
5. Run the automated tests.
6. Open a pull request.

## Development dependencies

```bash
brew install shellcheck bats-core
```

## Validation

```bash
/bin/bash -n scripts/mac-maintenance.sh
shellcheck -s bash scripts/mac-maintenance.sh
bats tests/
```

## Coding guidelines

- Maintain compatibility with macOS Bash 3.2 where practical.
- Quote shell variables appropriately.
- Avoid hardcoded usernames and personal directory paths.
- Keep diagnostics separate from maintenance operations.
- Do not introduce destructive operations without explicit consent.
- Add tests for new functionality.
- Document new dependencies and behaviour.

## Commit conventions

Examples:

- feat: introduce a new feature
- fix: correct unexpected behaviour
- docs: improve documentation
- test: add or update tests
- ci: improve continuous integration
- refactor: restructure existing code

## Pull requests

Include:

- A description of the problem
- The proposed solution
- Testing performed
- Compatibility considerations
- Any potential risks

Never include credentials, access tokens or unredacted maintenance logs.
