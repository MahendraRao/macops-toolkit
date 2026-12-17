#!/bin/bash
# Mac development environment maintenance v1.1 (macOS; Bash 3.2+).
# Default: diagnostics only. --maintain explicitly permits updates and cache verification.
# No sudo, no legacy file deletion, no MCP changes, no deployment, no log upload.
umask 077

MODE=check
MCP=0
usage() {
  cat <<'HELP'
Usage: bash mac-maintenance.sh [--check | --maintain] [--mcp]
  --check      Default: inspect installed tools, available updates and disk space.
  --maintain   Update Homebrew, upgrade installed packages, clean Homebrew,
               update the existing NVM-managed Vercel CLI, verify npm cache,
               and run diagnostics. Some upgrades may prompt.
  --mcp        Also display Claude/Codex MCP status (terminal only; not logged).
  --help       Show help.
Logs: ~/Library/Logs/mac-dev-maintenance/
No sudo, automatic NVM runtime upgrades, npx-cache deletion, legacy-node
deletion, project builds, deployments, authentication or MCP config changes.
HELP
}

REQUESTED_MODE=""

for arg in "$@"; do
  case "$arg" in
    --check|--maintain)
      requested="${arg#--}"

      if [ -n "$REQUESTED_MODE" ] &&
         [ "$REQUESTED_MODE" != "$requested" ]; then
        printf 'Error: --check and --maintain cannot be used together.\n' >&2
        exit 2
      fi

      REQUESTED_MODE="$requested"
      MODE="$requested"
      ;;

    --mcp)
      MCP=1
      ;;

    -h|--help)
      usage
      exit 0
      ;;

    *)
      printf 'Unknown option: %s\n' "$arg" >&2
      usage >&2
      exit 2
      ;;
  esac
done
if [ "$(uname -s)" != Darwin ]; then
  echo "This script is intended for macOS. No changes made." >&2
  exit 2
fi
if [ "$(id -u)" -eq 0 ]; then
  echo "Run as your normal user, not with sudo." >&2
  exit 2
fi

LOG_DIR="$HOME/Library/Logs/mac-dev-maintenance"
mkdir -p "$LOG_DIR" || exit 1
LOG="$(mktemp "$LOG_DIR/maintenance-$(date +%Y%m%d-%H%M%S).XXXXXX")" || exit 1
exec > >(tee -a "$LOG") 2>&1
FAIL=0
WARN=0
section() { printf '\n========== %s ==========\n' "$*"; }
run() {
  printf '\n+ '; printf '%s ' "$@"; printf '\n'
  "$@"
  local rc=$?
  if [ "$rc" -ne 0 ]; then
    printf 'FAILED (exit %s): %s\n' "$rc" "$1"
    FAIL=$((FAIL+1))
  fi
  return "$rc"
}
check() {
  printf '\n+ '; printf '%s ' "$@"; printf '\n'
  "$@"
  local rc=$?
  if [ "$rc" -ne 0 ]; then
    printf 'CHECK NOTICE (exit %s): review output above.\n' "$rc"
    WARN=$((WARN+1))
  fi
  return 0
}
has() { command -v "$1" >/dev/null 2>&1; }
notice() { printf 'NOTICE: %s\n' "$*"; WARN=$((WARN+1)); }
tool_version() {
  if has "$1"; then check "$1" --version; else notice "$1 is not on PATH"; fi
}

section "Start: $MODE (v1.1)"
date
printf 'Architecture: %s\n' "$(uname -m)"
printf 'Log: %s\n' "$LOG"
printf 'No sudo or automatic legacy cleanup.\n'

# Support a Homebrew install that is not yet on the noninteractive shell PATH.
if [ -x /opt/homebrew/bin/brew ]; then
  BREW=/opt/homebrew/bin/brew
  case ":$PATH:" in *:/opt/homebrew/bin:*) ;; *) export PATH="$PATH:/opt/homebrew/bin" ;; esac
  case ":$PATH:" in *:/opt/homebrew/sbin:*) ;; *) export PATH="$PATH:/opt/homebrew/sbin" ;; esac
elif has brew; then
  BREW="$(command -v brew)"
else
  BREW=""
fi

# NVM is a shell function, not an executable. Load in this subprocess only.
export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"
NVM_OK=0
NVM_PREFIX=""
NVM_VERSION=""
section "NVM setup"
if [ -s "$NVM_DIR/nvm.sh" ]; then
  # NVM is an external dependency resolved at runtime.
  # shellcheck source=/dev/null
  . "$NVM_DIR/nvm.sh" --no-use
  rc=$?
  if [ "$rc" -eq 0 ] && command -v nvm >/dev/null 2>&1 && nvm use default; then
    # nvm use can replace an existing NVM PATH entry in-place instead of
    # moving it ahead of Homebrew. Resolve the requested runtime explicitly.
    selected_node="$(nvm which default 2>/dev/null || true)"
    case "$selected_node" in
      "$NVM_DIR"/versions/node/*/bin/node)
        selected_bin="${selected_node%/node}"
        NVM_PREFIX="${selected_bin%/bin}"
        NVM_VERSION="${NVM_PREFIX##*/}"
        if [ -x "$selected_bin/node" ] && [ -x "$selected_bin/npm" ]; then
          case "$PATH" in "$selected_bin":*|"$selected_bin") ;; *) export PATH="$selected_bin:$PATH" ;; esac
          hash -r
          if [ "$(command -v node)" = "$selected_bin/node" ] &&
             [ "$(command -v npm)" = "$selected_bin/npm" ] &&
             [ "$(node -v)" = "$NVM_VERSION" ] &&
             [ "$(nvm current)" = "$NVM_VERSION" ] &&
             [ "$(npm prefix -g 2>/dev/null)" = "$NVM_PREFIX" ]; then
            NVM_OK=1
            printf 'Verified NVM runtime: %s | npm prefix: %s\n' "$NVM_VERSION" "$NVM_PREFIX"
          fi
        fi
        ;;
    esac
  fi
fi
if [ "$NVM_OK" -ne 1 ]; then
  notice "NVM default could not be selected; no npm global updates will be attempted."
fi

section "Homebrew"
if [ -n "$BREW" ]; then
  if [ "$MODE" = maintain ]; then
    if run "$BREW" update; then
      check "$BREW" outdated
      if run "$BREW" upgrade; then
        run "$BREW" cleanup || :
      else
        notice "Skipping explicit cleanup after failed upgrade."
      fi
    else
      notice "Skipping Homebrew upgrade because update failed."
    fi
  fi
  # Avoid an implicit Homebrew metadata update when running these checks.
  export HOMEBREW_NO_AUTO_UPDATE=1
  check "$BREW" outdated
  check "$BREW" doctor
  check "$BREW" uses --installed node
  check "$BREW" list --cask --versions claude-code@latest
else
  notice "Homebrew not found."
fi

section "Node.js and global npm packages"
if [ "$NVM_OK" -eq 1 ]; then
  check nvm ls
  check nvm current
  check nvm alias default
fi
for tool in node npm npx pnpm corepack; do tool_version "$tool"; done
if has npm; then
  prefix="$(npm prefix -g 2>/dev/null || true)"
  printf 'npm global prefix: %s\n' "$prefix"
  check npm list -g --depth=0
  if [ "$MODE" = maintain ]; then
    if [ "$NVM_OK" -eq 1 ] && [ "$prefix" = "$NVM_PREFIX" ] && [ "$(command -v node)" = "$NVM_PREFIX/bin/node" ] && [ "$(command -v npm)" = "$NVM_PREFIX/bin/npm" ] && [ -x "$prefix/bin/vercel" ]; then
      # Only update the CLI already installed in the selected NVM runtime.
      run npm install -g vercel@latest || :
    else
      notice "Skipping Vercel update: expected NVM-managed Vercel was not found."
    fi
    if [ "$NVM_OK" -eq 1 ] && [ "$prefix" = "$NVM_PREFIX" ] && [ "$(npm config get cache 2>/dev/null)" = "$HOME/.npm" ]; then
      run npm cache verify || :
    else
      notice "Skipping npm cache verification: NVM or expected cache path unavailable."
    fi
  fi
  # Exit 1 from npm outdated usually means available updates.
  check npm outdated -g --depth=0
else
  notice "npm not found."
fi

# Report separate Homebrew-prefix npm globals without updating them.
section "Homebrew Node.js global packages (check only)"
if [ -n "$BREW" ]; then
  brew_bin="${BREW%/*}"
  if [ -x "$brew_bin/node" ] && [ -x "$brew_bin/npm" ]; then
    check env PATH="$brew_bin:$PATH" "$brew_bin/node" --version
    check env PATH="$brew_bin:$PATH" "$brew_bin/npm" prefix -g
    check env PATH="$brew_bin:$PATH" "$brew_bin/npm" list -g --depth=0
    check env PATH="$brew_bin:$PATH" "$brew_bin/npm" outdated -g --depth=0
  else
    printf 'Separate Homebrew Node/npm not found alongside brew.\n'
  fi
fi

section "Claude and Vercel"
tool_version claude
tool_version vercel
if has vercel; then check vercel whoami; fi
if [ -d /Applications/Claude.app ]; then
  check defaults read /Applications/Claude.app/Contents/Info CFBundleShortVersionString
else
  notice "Claude.app not found at /Applications/Claude.app."
fi
if has codex; then tool_version codex; fi
if has supabase; then tool_version supabase; fi

section "Executable locations"
for tool in node npm npx pnpm claude vercel; do
  printf '\n%s:\n' "$tool"
  type -a "$tool" || :
done
if [ -e /usr/local/bin/node ] || [ -L /usr/local/bin/node ]; then
  notice "Legacy /usr/local/bin/node still exists; not removing it."
  check file -L /usr/local/bin/node
  if has pkgutil; then check pkgutil --pkg-info org.nodejs.node.pkg; fi
fi

section "Disk usage"
check df -h /System/Volumes/Data
for dir in "$HOME/.nvm" "$HOME/.npm" "$HOME/.npm/_npx"; do
  if [ -d "$dir" ]; then check du -sh "$dir"; fi
done

if [ "$MCP" -eq 1 ]; then
  section "Optional MCP status"
  # Print only to controlling terminal. MCP command arguments may contain private values.
  if ( : >/dev/tty ) 2>/dev/null; then
    for tool in claude codex; do
      if has "$tool"; then
        printf '\n%s MCP status (not included in log):\n' "$tool"
        "$tool" mcp list >/dev/tty 2>/dev/tty || notice "$tool MCP check returned a nonzero status."
      fi
    done
  else
    notice "No controlling terminal; MCP output skipped to avoid saving private configuration details."
  fi
fi

section "Summary"
printf 'Mode: %s | Failed maintenance operations: %s | Check notices: %s\n' "$MODE" "$FAIL" "$WARN"
if [ "$NVM_OK" -ne 1 ]; then
  printf 'NVM runtime verification FAILED: global npm maintenance skipped.\n'
fi
printf 'Log: %s\n' "$LOG"
printf 'Check notices may include normal outdated-package or Homebrew warnings.\n'
printf 'Project tests and Claude Desktop updates are not automated.\n'
if [ "$FAIL" -gt 0 ] || [ "$NVM_OK" -ne 1 ]; then exit 1; fi
exit 0
