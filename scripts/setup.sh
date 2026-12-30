#!/usr/bin/env bash
set -euo pipefail

REPO_URL="https://github.com/ojuny-project/obunny-template"
default_clone_dir="${OJUNY_CLONE_DIR:-$HOME/repos/nix-flake}"
branch="${OJUNY_BRANCH:-}"

while [ "$#" -gt 0 ]; do
  case "$1" in
    --branch|-b)
      [ "$#" -ge 2 ] && [ -n "$2" ] || { echo "setup: --branch needs a value" >&2; exit 2; }
      branch="$2"; shift 2 ;;
    *) echo "setup: unknown argument: $1" >&2; exit 2 ;;
  esac
done

list_branches() {
  git ls-remote --heads -- "$1" 2>/dev/null | sed 's#.*refs/heads/##' | sort -u || true
}

printf '\033[2J\033[H'
cat <<EOF
============================================================
  Obunny installer
============================================================

This installs Obunny from your own fork of the template.

If you have not made a fork yet:

  1. open  $REPO_URL
  2. click "Fork" and create your own copy
  3. copy the URL of YOUR fork

EOF

read -rp "Git URL of your fork: " fork_url || true
[ -n "${fork_url:-}" ] || { echo "setup: no URL given, aborting" >&2; exit 1; }

if [ -z "$branch" ]; then
  branches="$(list_branches "$fork_url")"
  if [ -n "$branches" ]; then
    echo "Branches in your fork:"
    while IFS= read -r listed_branch; do printf '  %s\n' "$listed_branch"; done <<<"$branches"
  fi
  read -rp "Branch of your fork [repository default]: " branch_answer || true
  branch="${branch_answer:-}"
fi

if [ -n "$branch" ] && ! git check-ref-format --branch "$branch" >/dev/null 2>&1; then
  echo "setup: invalid branch: $branch" >&2
  exit 2
fi

read -rp "Location to clone into [$default_clone_dir]: " clone_answer || true
CLONE_DIR="${clone_answer:-$default_clone_dir}"
[ ! -e "$CLONE_DIR" ] || { echo "setup: $CLONE_DIR already exists, aborting" >&2; exit 1; }

mkdir -p "$(dirname "$CLONE_DIR")"
if [ -n "$branch" ]; then
  git clone --branch "$branch" "$fork_url" "$CLONE_DIR"
else
  git clone "$fork_url" "$CLONE_DIR"
fi
CLONE_DIR="$(cd "$CLONE_DIR" && pwd)"
export OJUNY_ROOT="$CLONE_DIR"
cd "$CLONE_DIR"

echo "==> generate-hw: hardware module"
generate-hw --force
echo "==> generate-user: account module"
generate-user --force --state-version "26.11"
echo "==> create-new-system: host wiring"
create-new-system --force --state-version "26.11"

helper="$CLONE_DIR/scripts/flake_structure.py"
host="$(python3 "$helper" --root "$CLONE_DIR" current-host)"
users_file="$(python3 "$helper" --root "$CLONE_DIR" --non-interactive path --module users --fallback modules/01-users/01-user.nix 2>/dev/null || true)"
username=""
login_shell=""
if [ -n "$users_file" ] && [ -f "$users_file" ]; then
  username="$(sed -n 's/.*ojuny\.primaryUser = "\([^"]*\)".*/\1/p' "$users_file" | head -n1 || true)"
  login_shell="$(sed -n 's/.*shell = pkgs\.\([A-Za-z0-9_-]*\);.*/\1/p' "$users_file" | head -n1 || true)"
fi
username="${username:-parent}"
login_shell="${login_shell:-zsh}"

echo "==> seed-home"
nix run "$CLONE_DIR#seed-home" -- \
  --home "$HOME" --flake-path "$CLONE_DIR" \
  --username "$username" --hostname "${host:-ojuny}" --shell "$login_shell"

git add -A
echo "Your Obunny configuration is ready in $CLONE_DIR"
[ -n "$host" ] || { echo "setup: no nixosConfigurations host found, skipping rebuild prompt" >&2; exit 0; }

PS3="What do you want to do now? "
select action in "rebuild and reboot" "rebuild (do not reboot)" "do not rebuild or reboot"; do
  case "$action" in
    "rebuild and reboot"|"rebuild (do not reboot)") break ;;
    "do not rebuild or reboot") echo "setup: done, nothing built"; exit 0 ;;
  esac
done

nixos-rebuild boot --flake "$CLONE_DIR#$host" --sudo
if [ "$action" = "rebuild and reboot" ]; then
  sudo systemctl reboot
fi
