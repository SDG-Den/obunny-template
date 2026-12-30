#!/usr/bin/env bash
set -euo pipefail

root="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
helper="$root/scripts/flake_structure.py"
force=0
state_version="26.11"

while [ "$#" -gt 0 ]; do
  case "$1" in
    --force) force=1; shift ;;
    --state-version) state_version="${2:-26.11}"; shift 2 ;;
    --state-version=*) state_version="${1#*=}"; shift ;;
    *) echo "generate-user: unknown argument: $1" >&2; exit 2 ;;
  esac
done

users_file="$(python3 "$helper" --root "$root" --non-interactive path --module users --fallback modules/01-users/01-user.nix)"
if [ -f "$users_file" ] && [ "$force" -eq 0 ]; then
  echo "generate-user: $users_file exists; pass --force to overwrite" >&2
  exit 1
fi

read -rp "Parent username [parent]: " username || true
username="${username:-parent}"
read -rp "Parent full name [Parent]: " fullname || true
fullname="${fullname:-Parent}"
while true; do
  read -rsp "Parent password: " password || true
  echo
  read -rsp "Repeat password: " repeat || true
  echo
  [ "$password" = "$repeat" ] || { echo "passwords do not match" >&2; continue; }
  break
done
hashed="$(printf '%s' "$password" | mkpasswd -m yescrypt --stdin)"

mkdir -p "$(dirname "$users_file")"
cat >"$users_file" <<EOF
/*
  @menu
  displayname = "Users";
  icon = "avatar-default-symbolic";
  order = 10;
  description = "Parent and child accounts";
  category = "01-Users";
*/

{ self, inputs, ... }:
{
  flake.modules.nixos.users =
    { config, pkgs, ... }:
    {
      imports = [ inputs.home-manager.nixosModules.home-manager ];

      config = {
        # @option widget = "users"; label = "Accounts"; homeManager = true; description = "Parent and child accounts. The child account is not in wheel and logs in without a password.";
        users.users = {
          ${username} = {
            isNormalUser = true;
            uid = 1000;
            description = "$(printf '%s' "$fullname" | sed 's/["\\]/\\&/g')";
            extraGroups = [ "networkmanager" "wheel" "video" "input" "audio" ];
            hashedPassword = "$(printf '%s' "$hashed" | sed 's/["\\]/\\&/g')";
            openssh.authorizedKeys.keys = [ ];
            shell = pkgs.zsh;
          };

          child = {
            isNormalUser = true;
            uid = 1001;
            description = "Child account";
            extraGroups = [ "networkmanager" "video" "input" "audio" ];
            hashedPassword = "";
            openssh.authorizedKeys.keys = [ ];
            shell = pkgs.zsh;
          };
        };

        ojuny.primaryUser = "${username}";
        ojuny.childUser = "child";

        home-manager.users = {
          ${username} = {
            home.stateVersion = "${state_version}";
          };
          child = {
            home.stateVersion = "${state_version}";
          };
        };
      };
    };
}
EOF
echo "generate-user: wrote $users_file"
