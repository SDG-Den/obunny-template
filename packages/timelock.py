#!/usr/bin/env python3
import datetime
import hashlib
import json
import os
import pathlib
import pwd
import shutil
import subprocess
import sys
import time

POLL_SECONDS = 5
MAX_DELTA = 60
STRICT_DAILY_REPEAT = 600
STRICT_APP_REPEAT = 300
RELOCK_DELAY = 30


def run(command, **kwargs):
    return subprocess.run(command, capture_output=True, text=True, check=False, **kwargs)


def loginctl():
    return shutil.which("loginctl") or "/run/current-system/sw/bin/loginctl"


def notify_send():
    return shutil.which("notify-send") or "/run/current-system/sw/bin/notify-send"


def runuser():
    return shutil.which("runuser") or "/run/current-system/sw/bin/runuser"


def mmsg_path():
    return os.environ.get("OBUNNY_TIMELOCK_MMSG", shutil.which("mmsg") or "")


def show_property(session, name):
    out = run([loginctl(), "show-session", session, f"--property={name}", "--value"])
    if out.returncode != 0:
        return ""
    return out.stdout.strip()


def target_sessions(user):
    uid = pwd.getpwnam(user).pw_uid
    out = run([loginctl(), "list-sessions", "--no-legend"])
    if out.returncode != 0:
        return uid, []
    sessions = []
    for line in out.stdout.splitlines():
        parts = line.split()
        if len(parts) < 3 or parts[1] != user:
            continue
        session = parts[0]
        if show_property(session, "Class") != "user":
            continue
        if show_property(session, "Type") not in ("wayland", "x11"):
            continue
        if show_property(session, "Active") != "yes":
            continue
        if show_property(session, "LockedHint") == "yes":
            continue
        sessions.append(session)
    return uid, sessions


def mango_socket(uid):
    root = pathlib.Path(f"/run/user/{uid}")
    sockets = sorted(
        root.glob("mango-*.sock"),
        key=lambda path: path.stat().st_mtime if path.exists() else 0,
        reverse=True,
    )
    return str(sockets[0]) if sockets else ""


def open_apps(socket):
    mmsg = mmsg_path()
    if not mmsg or not socket:
        return None
    out = run(
        [mmsg, "get", "all-clients"],
        env={**os.environ, "MANGO_INSTANCE_SIGNATURE": socket},
    )
    if out.returncode != 0:
        return None
    try:
        data = json.loads(out.stdout)
    except Exception:
        return None
    clients = data.get("clients", []) if isinstance(data, dict) else []
    apps = set()
    for client in clients:
        if not isinstance(client, dict):
            continue
        appid = client.get("appid", "")
        if appid and appid != "broken":
            apps.add(appid)
    return apps


def state_directory():
    return pathlib.Path(os.environ.get("STATE_DIRECTORY", "/var/lib/obunny-timelock"))


def load_state(path, today, config_hash):
    state = {}
    if path.exists():
        try:
            state = json.loads(path.read_text())
        except Exception:
            quarantine = path.with_name(path.name + f".bad.{int(time.time())}")
            try:
                path.replace(quarantine)
            except OSError:
                pass
            state = {}
    if state.get("version") != 1 or state.get("date") != today:
        state = {
            "version": 1,
            "date": today,
            "configHash": config_hash,
            "sessionSeconds": 0,
            "apps": {},
            "notices": {},
        }
    elif state.get("configHash") != config_hash:
        state["configHash"] = config_hash
        state["notices"] = {}
    state.setdefault("sessionSeconds", 0)
    state.setdefault("apps", {})
    state.setdefault("notices", {})
    return state


def write_state(path, state):
    temp = path.with_name(path.name + ".tmp")
    with open(temp, "w", encoding="utf-8") as handle:
        handle.write(json.dumps(state))
        handle.flush()
        os.fsync(handle.fileno())
    os.chmod(temp, 0o600)
    os.replace(temp, path)


def send_notice(user, uid, key, title, body, urgency, state, replace=True):
    notice = state["notices"].get(key, {})
    args = [
        runuser(),
        "-u",
        user,
        "--",
        "env",
        f"XDG_RUNTIME_DIR=/run/user/{uid}",
        f"DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/{uid}/bus",
        notify_send(),
        "--app-name=Obunny",
        "--icon=preferences-system-time-symbolic",
        f"--urgency={urgency}",
        "--print-id",
    ]
    if replace and notice.get("id") is not None:
        args.append(f"--replace-id={notice['id']}")
    args.extend([title, body])
    out = run(args)
    if out.returncode != 0:
        return False
    notice = {"sent": True, "lastEpoch": int(time.time())}
    parsed = out.stdout.strip()
    if parsed.isdigit():
        notice["id"] = int(parsed)
    state["notices"][key] = notice
    return True


def lock_session(session, loginctl_path):
    return run([loginctl_path, "lock-session", session]).returncode == 0


def main():
    config_path = os.environ.get("OBUNNY_TIMELOCK_CONFIG")
    if not config_path:
        print("obunny-timelock: OBUNNY_TIMELOCK_CONFIG is not set", file=sys.stderr)
        return 1
    config = json.loads(pathlib.Path(config_path).read_text())
    if not config.get("enable", True):
        return 0

    user = config.get("targetUser")
    if not user:
        print("obunny-timelock: targetUser is missing", file=sys.stderr)
        return 1
    state_path = state_directory() / f"{user}.json"
    boundary = 0.0
    last = time.monotonic()

    while True:
        now_mono = time.monotonic()
        gap = max(0.0, now_mono - last)
        last = now_mono
        delta = gap if gap <= POLL_SECONDS * 3 else 0.0
        today = datetime.date.today().isoformat()
        hash_input = json.dumps(
            [
                user,
                config.get("dailyMinutes"),
                config.get("perApp", []),
                config.get("strictness"),
                config.get("warnBeforeMinutes"),
                config.get("graceMinutes"),
            ],
            sort_keys=True,
        )
        config_hash = "sha256:" + hashlib.sha256(hash_input.encode()).hexdigest()
        state = load_state(state_path, today, config_hash)

        try:
            uid, sessions = target_sessions(user)
        except Exception:
            sessions = []
            uid = pwd.getpwnam(user).pw_uid
        if not sessions:
            write_state(state_path, state)
            time.sleep(POLL_SECONDS)
            continue

        session = sessions[0]
        socket = mango_socket(uid)
        apps_open = open_apps(socket)
        if apps_open is None:
            write_state(state_path, state)
            time.sleep(POLL_SECONDS)
            continue

        state["sessionSeconds"] += delta
        per_app = {entry.get("appId"): entry.get("minutes", 30) for entry in config.get("perApp", [])}
        for app_id in per_app:
            if app_id in apps_open:
                state["apps"][app_id] = state["apps"].get(app_id, 0) + delta

        session_minutes = state["sessionSeconds"] / 60
        daily = config.get("dailyMinutes", 120)
        warn_before = config.get("warnBeforeMinutes", 10)
        strictness = config.get("strictness", "balanced")
        grace = config.get("graceMinutes", 5)
        notices = state["notices"]
        now_epoch = int(time.time())

        if session_minutes >= max(0, daily - warn_before) and "daily-warning" not in notices:
            send_notice(
                user,
                uid,
                "daily-warning",
                "Screen time",
                f"{max(0, daily - session_minutes):.0f} minutes left today.",
                "normal",
                state,
                replace=False,
            )

        daily_over = session_minutes >= daily
        if daily_over:
            urgency = "normal" if strictness == "gentle" else "critical"
            notice = notices.get("daily-limit")
            should_notify = notice is None or (
                strictness == "strict"
                and now_epoch - notice.get("lastEpoch", 0) >= STRICT_DAILY_REPEAT
            )
            if should_notify:
                body = (
                    "Daily screen-time limit reached. Ask a parent to continue."
                    if strictness == "strict"
                    else "Today's screen time is used up. Save your work and ask a parent if you need more time."
                )
                send_notice(user, uid, "daily-limit", "Screen time limit", body, urgency, state)
            if strictness in ("balanced", "strict"):
                over_grace = strictness == "strict" or session_minutes >= daily + grace
                last_locked = float(state.get("lastLocked", 0))
                if over_grace and now_epoch - last_locked >= RELOCK_DELAY:
                    if lock_session(session, loginctl()):
                        state["lastLocked"] = now_epoch

        for app_id, limit in per_app.items():
            used = state["apps"].get(app_id, 0) / 60
            warning_key = f"app-{app_id}-warning"
            limit_key = f"app-{app_id}"
            if used >= max(0, limit - warn_before) and warning_key not in notices:
                send_notice(
                    user,
                    uid,
                    warning_key,
                    "App time",
                    f"{app_id} has {max(0, limit - used):.0f} minutes left today.",
                    "normal",
                    state,
                    replace=False,
                )
            if used >= limit:
                urgency = "normal" if strictness == "gentle" else "critical"
                notice = notices.get(limit_key)
                should_notify = notice is None or (
                    strictness == "strict"
                    and app_id in apps_open
                    and now_epoch - notice.get("lastEpoch", 0) >= STRICT_APP_REPEAT
                )
                if should_notify:
                    send_notice(
                        user,
                        uid,
                        limit_key,
                        "App time limit",
                        f"{app_id} time is up. Switch to another activity or ask a parent.",
                        urgency,
                        state,
                    )
                if strictness in ("balanced", "strict") and app_id in apps_open:
                    over_grace = strictness == "strict" or used >= limit + grace
                    last_locked = float(state.get("lastLocked", 0))
                    if over_grace and now_epoch - last_locked >= RELOCK_DELAY:
                        if lock_session(session, loginctl()):
                            state["lastLocked"] = now_epoch

        write_state(state_path, state)
        time.sleep(POLL_SECONDS)


if __name__ == "__main__":
    sys.exit(main())
