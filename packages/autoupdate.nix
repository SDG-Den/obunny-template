{ pkgs, repoPath, remote, branch, host }:
pkgs.writeShellApplication {
  name = "obunny-autoupdate";
  runtimeInputs = [
    pkgs.coreutils
    pkgs.git
    pkgs.nixos-rebuild
  ];
  text = ''
    set -eu
    log() { printf 'obunny-autoupdate: %s\n' "$*" >&2; }
    repo=${pkgs.lib.escapeShellArg repoPath}
    if [ ! -d "$repo/.git" ]; then
      log "skip: no git checkout at $repo"
      exit 0
    fi
    cd "$repo"
    if ! git fetch ${pkgs.lib.escapeShellArg remote} ${pkgs.lib.escapeShellArg branch}; then
      log "skip: fetch failed"
      exit 0
    fi
    if ! git merge --ff-only FETCH_HEAD; then
      log "skip: local branch cannot fast-forward"
      exit 0
    fi
    if ! nixos-rebuild switch --flake "$repo#${host}"; then
      log "rebuild failed; continuing boot"
      exit 0
    fi
    log "applied latest remote version"
  '';
}
