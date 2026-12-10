#!/opt/homebrew/bin/python3
# <swiftbar.hideAbout>true</swiftbar.hideAbout>
# <swiftbar.hideRunInTerminal>true</swiftbar.hideRunInTerminal>
# <swiftbar.hideLastUpdated>true</swiftbar.hideLastUpdated>
# <swiftbar.hideDisablePlugin>true</swiftbar.hideDisablePlugin>
# <swiftbar.hideSwiftBar>true</swiftbar.hideSwiftBar>
# Lirik sinkron lagu YT Music (Brave) dari LiriQo (Apple Music, Musixmatch, LRCLIB, YT Music, dll).
# Butuh: Brave > View > Developer > Allow JavaScript from Apple Events.
import hashlib, json, os, socket, subprocess, sys, time, urllib.parse, urllib.request, uuid

OFFSET = 0.5  # detik; naikin kalau lirik telat, turunin kalau kecepetan
CACHE = os.path.expanduser("~/.cache/swiftbar-lyrics")
# jendela karaoke melayang: source di sebelah repo (gak di folder plugin, biar gak ke-stow jadi plugin)
KARAOKE_SRC = os.path.join(os.path.dirname(os.path.realpath(__file__)), "..", "swiftbar-karaoke", "karaoke.swift")
KARAOKE_BIN = os.path.join(CACHE, "lyrics-karaoke")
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
    # pas ganti lagu durasi video sempet null ~3 detik -> kirim tanpa durasi (API tetap match)
    q = ({"v": song["id"]} if song.get("id") else
         {"title": song["t"], "artist": song["a"].split(",")[0].split(" & ")[0],
          **({"duration": round(song["d"])} if song.get("d") else {})})
    with urllib.request.urlopen(urllib.request.Request(API + urllib.parse.urlencode(q), headers=HEADERS), timeout=20) as r:
        p = json.load(r).get("primary") or {}
    return {"lines": [[l["start"] / 1000, l.get("text", "")] for l in p.get("timed") or []],
            "plain": p.get("plain") or "",
            "src": p.get("upstreamProvider") or p.get("provider") or ""}


def song_key(song):
    return song.get("id") or hashlib.md5(f"{song['t']}|{song['a']}".encode()).hexdigest()


def write_now(song):
    # dibaca jendela karaoke; dia interpolasi posisi sendiri dari ts biar gak loncat per detik
    os.makedirs(CACHE, exist_ok=True)
    tmp = os.path.join(CACHE, "now.json.tmp")
    json.dump({"key": song_key(song), "t": song["t"], "a": song["a"], "p": song["p"] + OFFSET,
               "paused": song["paused"], "ts": time.time()}, open(tmp, "w"))
    os.replace(tmp, os.path.join(CACHE, "now.json"))


def toggle_karaoke():
    if subprocess.run(["pkill", "-x", "lyrics-karaoke"]).returncode == 0:
        return  # lagi jalan -> ditutup
    if not os.path.exists(KARAOKE_BIN) or os.path.getmtime(KARAOKE_SRC) > os.path.getmtime(KARAOKE_BIN):
        os.makedirs(CACHE, exist_ok=True)
        subprocess.run(["swiftc", "-O", KARAOKE_SRC, "-o", KARAOKE_BIN], check=True)
    subprocess.Popen([KARAOKE_BIN], start_new_session=True,
                     stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def refetch():
    # hapus cache lagu ini (termasuk backoff error) -> run berikutnya fetch ulang
    song = now_playing()
    if song and song.get("t"):
        try:
            os.remove(os.path.join(CACHE, song_key(song) + ".json"))
        except FileNotFoundError:
            pass


def lyrics(song):
    key = song_key(song)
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
    except Exception as e:
        json.dump({"err": time.time(), "why": repr(e)}, open(path, "w"))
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
    write_now(song)
    header = f"{song['t']} — {song['a']}"
    opts = "emojize=false symbolize=false"
    actions = (f"🔄 Cari lirik lagi | bash={__file__} param1=refetch terminal=false refresh=true\n"
               f"🎤 Karaoke window (buka/tutup) | bash={__file__} param1=karaoke terminal=false refresh=false")
    try:
        lyr = lyrics(song)
    except Exception:
        print(f"♪ {esc(header)} | length=60 {opts}\n---\nGagal ambil lirik, coba lagi {RETRY_AFTER}s | color=#f38ba8\n{actions}")
        return
    src = f"{esc(header)} · {lyr['src']}" if lyr["src"] else esc(header)

    lines = sorted(lyr["lines"])
    if not lines:
        print(f"♪ {esc(header)} | length=60 {opts}\n---\n{src} | size=12 color=#9399b2 {opts}\n{actions}\n---")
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
    print(actions)
    print("---")
    for n in range(max(0, i - 3), min(len(lines), i + 8)):
        style = "color=#fab387" if n == i else "color=#9399b2"
        print(f"{esc(lines[n][1])} | {style} {opts}")


if __name__ == "__main__":
    {"karaoke": toggle_karaoke, "refetch": refetch}.get(sys.argv[1] if len(sys.argv) > 1 else "", main)()
