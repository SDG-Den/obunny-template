{ pkgs, configFile }:
pkgs.writeTextFile {
  name = "obunny-timelock";
  destination = "/bin/obunny-timelock";
  executable = true;
  text = ''
    #!${pkgs.python3}/bin/python3
    import datetime
    import json
    import pathlib
    import shutil
    import subprocess
    import time

    CONFIG_PATH = "${configFile}"
    STATE_DIR = pathlib.Path.home() / ".local" / "state" / "obunny"
    STATE_FILE = STATE_DIR / "timelock.json"
    NOTIFY = "${pkgs.libnotify}/bin/notify-send"

    def notify(title, body, urgency="normal"):
        subprocess.run([NOTIFY, "-u", urgency, title, body], check=False)

    def active_app():
        mmsg = shutil.which("mmsg")
        if not mmsg:
            return "session"
        out = subprocess.run([mmsg, "getactivewindow"], capture_output=True, text=True, check=False)
        for line in out.stdout.splitlines():
            if line.startswith("app_id=") or line.startswith("class="):
                return line.split("=", 1)[1].strip() or "session"
        return "session"

    def load_state(today):
        STATE_DIR.mkdir(parents=True, exist_ok=True)
        if STATE_FILE.exists():
            try:
                state = json.loads(STATE_FILE.read_text())
            except Exception:
                state = {}
        else:
            state = {}
        if state.get("day") != today:
            state = {"day": today, "session_seconds": 0, "apps": {}, "warned": {}}
        return state

    def main():
        config = json.loads(pathlib.Path(CONFIG_PATH).read_text())
        if not config.get("enable", True):
            return
        interval = 30
        last = time.monotonic()
        while True:
            now = time.monotonic()
            elapsed = max(0, now - last)
            last = now
            today = datetime.date.today().isoformat()
            state = load_state(today)
            app = active_app()
            state["session_seconds"] = state.get("session_seconds", 0) + elapsed
            apps = state.setdefault("apps", {})
            apps[app] = apps.get(app, 0) + elapsed
            warned = state.setdefault("warned", {})

            session_minutes = state["session_seconds"] / 60
            daily = config.get("dailyMinutes", 120)
            warn_before = config.get("warnBeforeMinutes", 10)
            strict = config.get("strictness", "balanced")
            grace = config.get("graceMinutes", 5)

            if session_minutes >= max(0, daily - warn_before) and not warned.get("daily-warning"):
                notify("Screen time", f"{daily - session_minutes:.0f} minutes left today.")
                warned["daily-warning"] = True
            if session_minutes >= daily and not warned.get("daily-limit"):
                message = "Daily screen-time limit reached. Please finish up."
                if strict == "strict":
                    message = "Daily screen-time limit reached. Ask a parent to continue."
                notify("Screen time limit", message, "critical")
                warned["daily-limit"] = True

            for entry in config.get("perApp", []):
                limit = entry.get("minutes", 30)
                used = apps.get(entry.get("appId", ""), 0) / 60
                key = "app-" + entry.get("appId", "")
                if used >= max(0, limit - warn_before) and not warned.get(key + "-warning"):
                    notify("App time", f"{entry.get('appId')} has {limit - used:.0f} minutes left.")
                    warned[key + "-warning"] = True
                if used >= limit and not warned.get(key):
                    notify("App time limit", f"{entry.get('appId')} time is up. Please switch activity.", "critical")
                    warned[key] = True

            if strict != "gentle" and session_minutes >= daily + grace:
                notify("Screen time", "Screen time remains over the daily limit.", "critical")
                warned["daily-limit"] = False

            STATE_FILE.write_text(json.dumps(state))
            time.sleep(interval)

    if __name__ == "__main__":
        main()
  '';
}
