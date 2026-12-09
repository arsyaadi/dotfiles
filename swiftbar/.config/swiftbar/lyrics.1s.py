#!/opt/homebrew/bin/python3
# <swiftbar.hideAbout>true</swiftbar.hideAbout>
# <swiftbar.hideRunInTerminal>true</swiftbar.hideRunInTerminal>
# <swiftbar.hideLastUpdated>true</swiftbar.hideLastUpdated>
# <swiftbar.hideDisablePlugin>true</swiftbar.hideDisablePlugin>
# <swiftbar.hideSwiftBar>true</swiftbar.hideSwiftBar>
# Lirik sinkron lagu YT Music (Brave) dari LiriQo (Apple Music, Musixmatch, LRCLIB, YT Music, dll).
# Butuh: Brave > View > Developer > Allow JavaScript from Apple Events.
import hashlib, json, os, socket, subprocess, time, urllib.parse, urllib.request, uuid

OFFSET = 0.5  # detik; naikin kalau lirik telat, turunin kalau kecepetan
CACHE = os.path.expanduser("~/.cache/swiftbar-lyrics")
RETRY_AFTER = 60  # detik; jangan spam LiriQo tiap detik pas lagi error
API = "https://api.liriqo-alfarrizi.my.id/v1/lyrics?"
# LiriQo wajibin User-Agent + X-Client-ID yang stabil per instalasi (mulai 7 Jan 2027)
HEADERS = {"User-Agent": "swiftbar-lyrics/1.0",
           "X-Client-ID": str(uuid.uuid5(uuid.NAMESPACE_DNS, "swiftbar-lyrics." + socket.gethostname()))}

JS = ("(()=>{const m=navigator.mediaSession.metadata,v=document.querySelector('video');"
      "return JSON.stringify(m&&v?{t:m.title,a:m.artist,al:m.album,p:v.currentTime,d:v.duration,paused:v.paused,"
      "id:new URLSearchParams(location.search).get('v')}:null)})()")
OSA = f'''
if application "Brave Browser" is not running then return ""
tell application "Brave Browser"
  repeat with w in windows
    repeat with t in tabs of w
      if URL of t starts with "https://music.youtube.com" then return execute t javascript "{JS}"
    end repeat
  end repeat
end tell
return ""
'''


def now_playing():
    out = subprocess.run(["osascript", "-e", OSA], capture_output=True, text=True).stdout.strip()
    return json.loads(out) if out and out != "null" else None


def fetch(song):
    # tanpa video ID: YT Music gabungin semua kredit ("mpq, A, & B"), ambil artis utama aja
    q = ({"v": song["id"]} if song.get("id") else
         {"title": song["t"], "artist": song["a"].split(",")[0].split(" & ")[0], "duration": round(song["d"])})
    with urllib.request.urlopen(urllib.request.Request(API + urllib.parse.urlencode(q), headers=HEADERS), timeout=20) as r:
        p = json.load(r).get("primary") or {}
    return {"lines": [[l["start"] / 1000, l.get("text", "")] for l in p.get("timed") or []],
            "plain": p.get("plain") or "",
            "src": p.get("upstreamProvider") or p.get("provider") or ""}


def lyrics(song):
    key = song.get("id") or hashlib.md5(f"{song['t']}|{song['a']}".encode()).hexdigest()
    path = os.path.join(CACHE, key + ".json")
    if os.path.exists(path):
        data = json.load(open(path))
        if "err" not in data:
            return data
        if time.time() - data["err"] < RETRY_AFTER:
            raise RuntimeError("backoff")
    os.makedirs(CACHE, exist_ok=True)
    try:
        data = fetch(song)
    except Exception:
        json.dump({"err": time.time()}, open(path, "w"))
        raise
    json.dump(data, open(path, "w"))
    return data


def esc(s):
    # '|' = separator param SwiftBar, '-' di awal = submenu/separator
    return s.replace("|", "¦").lstrip("-").strip() or "♪"


def main():
    try:
        song = now_playing()
    except Exception:
        song = None
    if not song or not song.get("t"):
        return  # output kosong = item disembunyiin
    header = f"{song['t']} — {song['a']}"
    opts = "emojize=false symbolize=false"
    try:
        lyr = lyrics(song)
    except Exception:
        print(f"♪ {esc(header)} | length=60 {opts}\n---\nGagal ambil lirik, coba lagi {RETRY_AFTER}s | color=#f38ba8")
        return
    src = f"{esc(header)} · {lyr['src']}" if lyr["src"] else esc(header)

    lines = sorted(lyr["lines"])
    if not lines:
        print(f"♪ {esc(header)} | length=60 {opts}\n---\n{src} | size=12 color=#9399b2 {opts}\n---")
        for l in lyr["plain"].splitlines() or ["Lirik gak ketemu"]:
            print(f"{esc(l)} | {opts}" if l.strip() else "♪ | color=#6c7086 size=8")
        return

    pos = song["p"] + OFFSET
    i = max((n for n, (t, _) in enumerate(lines) if t <= pos), default=-1)
    cur = lines[i][1] if i >= 0 else ""
    icon = "⏸" if song["paused"] else "♪"
    print(f"{icon} {esc(cur) if cur else esc(header)} | length=60 {opts}")
    print("---")
    print(f"{src} | size=12 color=#9399b2 {opts}")
    print("---")
    for n in range(max(0, i - 3), min(len(lines), i + 8)):
        style = "color=#fab387" if n == i else "color=#9399b2"
        print(f"{esc(lines[n][1])} | {style} {opts}")


if __name__ == "__main__":
    main()
