{ pkgs, primaryUser, primaryHome, repoPath, remote, branch }:
pkgs.writeShellApplication {
  name = "obunny-autoupdate-fetch";
  runtimeInputs = [
    pkgs.coreutils
    pkgs.git
    pkgs.util-linux
  ];
  text = ''
    set -eu
    log() { printf 'obunny-autoupdate-fetch: %s\n' "$*" >&2; }
    repo=${pkgs.lib.escapeShellArg repoPath}
    remote=${pkgs.lib.escapeShellArg remote}
    configured_branch=${pkgs.lib.escapeShellArg branch}
    user=${pkgs.lib.escapeShellArg primaryUser}
    home=${pkgs.lib.escapeShellArg primaryHome}
    as_user() {
      runuser -u "$user" -- env HOME="$home" USER="$user" GIT_TERMINAL_PROMPT=0 "$@"
    }
    if [ ! -d "$repo/.git" ]; then
      log "repository not available at $repo"
      exit 1
    fi
    if [ -n "$configured_branch" ]; then
      branch="$configured_branch"
    else
      branch="$(as_user git -C "$repo" symbolic-ref --short HEAD 2>/dev/null || true)"
      if [ -z "$branch" ]; then
        log "detached HEAD and no branch configured"
        exit 1
      fi
    fi
    if ! git check-ref-format --branch "$branch" >/dev/null 2>&1; then
      log "invalid branch name"
      exit 1
    fi
    fetch_once() {
      timeout 20 runuser -u "$user" -- env HOME="$home" USER="$user" GIT_TERMINAL_PROMPT=0 git -C "$repo" fetch --quiet --prune "$remote" "$branch"
    }
    fetched=0
    attempt=1
    while [ "$attempt" -le 8 ]; do
      if fetch_once; then
        fetched=1
        break
      fi
      log "fetch attempt $attempt failed"
      attempt=$((attempt + 1))
      if [ "$attempt" -le 8 ]; then
        sleep 5
      fi
    done
    if [ "$fetched" -ne 1 ]; then
      log "fetch failed; skipping update"
      exit 1
    fi
    old="$(as_user git -C "$repo" rev-parse HEAD 2>/dev/null || true)"
    new="$(as_user git -C "$repo" rev-parse FETCH_HEAD 2>/dev/null || true)"
    if [ -z "$new" ] || [ "$old" = "$new" ]; then
      log "already at $old"
      exit 1
    fi
    if ! as_user git -C "$repo" checkout -B "$branch" FETCH_HEAD >/dev/null 2>&1; then
      log "checkout update failed; skipping update"
      exit 1
    fi
    as_user git -C "$repo" reset --hard FETCH_HEAD >/dev/null 2>&1 || true
    log "updated $old to $new"
    exit 0
  '';
}
