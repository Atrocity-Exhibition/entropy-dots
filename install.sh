#!/usr/bin/env bash
# entropy-dots Arch Linux installer (adapted from iNiR setup / install-deps.sh)
set -euo pipefail

REPO_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PKGLIST="$REPO_ROOT/pkglist.txt"

DEPS_ONLY=false
DOTFILES_ONLY=false
NO_CONFIRM=false
DRY_RUN=false

usage() {
  cat <<'EOF'
Usage: ./install.sh [OPTIONS]
  --deps-only       Install Arch packages from pkglist.txt only
  --dotfiles-only   Symlink configs, quickshell, and scripts only
  --no-confirm      Pass --noconfirm to pacman
  --dry-run         Print actions without changing the system
  -h, --help        Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --deps-only) DEPS_ONLY=true ;;
    --dotfiles-only) DOTFILES_ONLY=true ;;
    --no-confirm) NO_CONFIRM=true ;;
    --dry-run) DRY_RUN=true ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage; exit 1 ;;
  esac
  shift
done

run() {
  if $DRY_RUN; then
    printf '[dry-run]'
    printf ' %q' "$@"
    printf '\n'
  else
    "$@"
  fi
}

install_deps() {
  if ! command -v pacman >/dev/null 2>&1; then
    echo "Error: pacman not found. install.sh targets Arch-based systems." >&2
    exit 1
  fi
  mapfile -t pkgs < <(grep -vE '^\s*(#|$)' "$PKGLIST")
  local flags=(-S --needed)
  $NO_CONFIRM && flags+=(--noconfirm)
  echo "Installing ${#pkgs[@]} packages from pkglist.txt..."
  run sudo pacman "${flags[@]}" "${pkgs[@]}"
}

install_inir_helpers() {
  local data_home="${XDG_DATA_HOME:-$HOME/.local/share}"
  local cli_bin="$data_home/inir/cli/inir"
  local accel_dir="$data_home/inir/accel/current"
  local accel_bin="$accel_dir/inir-accel"
  local arch
  arch="$(uname -m)"
  if [[ "$arch" != "x86_64" ]]; then
    echo "Skipping prebuilt iNiR helpers on unsupported arch: $arch"
    return 0
  fi

  local cli_ver="0.2.26"
  local cli_sha="a462d26f27c04ac026e4bd6cfd17d78c4aa638d23af19400d0ddd4819b333d2b"
  local cli_url="https://github.com/snowarch/inir/releases/download/v${cli_ver}/inir-linux-amd64"

  local accel_ver="0.1.12"
  local accel_sha="5a831f5cb599f52f9c10109797825f27063892826a892c5697673f6eff16c631"
  local accel_url="https://github.com/snowarch/inir-accel/releases/download/v${accel_ver}/inir-accel-${accel_ver}-x86_64.tar.gz"

  local tmpdir=""
  cleanup_helpers_tmp() { [[ -n "$tmpdir" ]] && rm -rf "$tmpdir"; }

  if [[ ! -x "$cli_bin" ]] || ! printf '%s  %s\n' "$cli_sha" "$cli_bin" | sha256sum -c - >/dev/null 2>&1; then
    echo "Installing prebuilt inir CLI v${cli_ver}..."
    if $DRY_RUN; then
      echo "[dry-run] download $cli_url -> $cli_bin (sha256 verified)"
    else
      tmpdir="$(mktemp -d)"
      curl -fsSL "$cli_url" -o "$tmpdir/inir"
      printf '%s  %s\n' "$cli_sha" "$tmpdir/inir" | sha256sum -c -
      mkdir -p "$(dirname "$cli_bin")"
      install -m 0755 "$tmpdir/inir" "$cli_bin"
      rm -rf "$tmpdir"; tmpdir=""
    fi
  fi

  if [[ ! -x "$accel_bin" ]] || [[ "$(cat "$accel_dir/.version" 2>/dev/null || true)" != "$accel_ver" ]]; then
    echo "Installing prebuilt inir-accel v${accel_ver}..."
    if $DRY_RUN; then
      echo "[dry-run] download $accel_url -> $accel_dir (sha256 verified)"
    else
      tmpdir="$(mktemp -d)"
      curl -fsSL "$accel_url" -o "$tmpdir/inir-accel.tar.gz"
      printf '%s  %s\n' "$accel_sha" "$tmpdir/inir-accel.tar.gz" | sha256sum -c -
      mkdir -p "$accel_dir"
      tar -xzf "$tmpdir/inir-accel.tar.gz" -C "$accel_dir"
      printf '%s\n' "$accel_ver" > "$accel_dir/.version"
      rm -rf "$tmpdir"; tmpdir=""
    fi
  fi
}

link_configs() {
  local cfg_home="${XDG_CONFIG_HOME:-$HOME/.config}"
  local local_bin="$HOME/.local/bin"
  local backup_dir="$cfg_home/.entropy-dots-backup-$(date +%Y%m%d-%H%M%S)"
  local backed_up=false

  backup_and_link() {
    local src="$1"
    local dst="$2"
    run mkdir -p "$(dirname "$dst")"
    if [[ -L "$dst" && "$(readlink -f "$dst" || true)" == "$(readlink -f "$src")" ]]; then
      return
    fi
    if [[ -e "$dst" || -L "$dst" ]]; then
      if ! $backed_up; then
        run mkdir -p "$backup_dir"
        backed_up=true
      fi
      echo "Backing up $dst -> $backup_dir/"
      run mv "$dst" "$backup_dir/"
    fi
    echo "Linking $dst -> $src"
    run ln -s "$src" "$dst"
  }

  for dir in fish foot fastfetch niri; do
    backup_and_link "$REPO_ROOT/.config/$dir" "$cfg_home/$dir"
  done

  backup_and_link "$REPO_ROOT/quickshell" "$cfg_home/quickshell/entropy-dots"
  backup_and_link "$REPO_ROOT/scripts/entropy" "$local_bin/entropy"
  backup_and_link "$REPO_ROOT/scripts/niri-float-toggle" "$local_bin/niri-float-toggle"

  run mkdir -p "$cfg_home/entropy-dots" "$cfg_home/inir" "$cfg_home/gtk-3.0" "$cfg_home/gtk-4.0" "$cfg_home/nvim/lua" "$cfg_home/niri/config.d"
  # Record repo path so `qs -c entropy-dots` finds scripts/defaults outside `entropy run`.
  if ! $DRY_RUN; then
    printf '%s\n' "$REPO_ROOT" > "$cfg_home/entropy-dots/repo_path"
  else
    echo "[dry-run] write $REPO_ROOT > $cfg_home/entropy-dots/repo_path"
  fi
  if [[ ! -e "$cfg_home/niri/config.d/95-entropy-colors.kdl" ]]; then
    run touch "$cfg_home/niri/config.d/95-entropy-colors.kdl"
  fi
  echo "Generating initial theme drop-ins (gruvbox-dark)..."
  if ! $DRY_RUN; then
    "$REPO_ROOT/scripts/entropy-theme" --preset gruvbox-dark --apply
  else
    echo "[dry-run] $REPO_ROOT/scripts/entropy-theme --preset gruvbox-dark --apply"
  fi
}

if ! $DOTFILES_ONLY; then
  install_deps
fi
if ! $DEPS_ONLY; then
  install_inir_helpers
  link_configs
fi

echo "Done! Log into Niri or preview Settings with: entropy settings"
