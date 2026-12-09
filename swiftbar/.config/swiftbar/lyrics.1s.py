#!/opt/homebrew/bin/python3
# <swiftbar.hideAbout>true</swiftbar.hideAbout>
# <swiftbar.hideRunInTerminal>true</swiftbar.hideRunInTerminal>
# <swiftbar.hideLastUpdated>true</swiftbar.hideLastUpdated>
# <swiftbar.hideDisablePlugin>true</swiftbar.hideDisablePlugin>
# <swiftbar.hideSwiftBar>true</swiftbar.hideSwiftBar>
# Lirik sinkron lagu YT Music (Brave) dari LRCLIB.
# Butuh: Brave > View > Developer > Allow JavaScript from Apple Events.
import hashlib, json, os, re, subprocess, sys, urllib.parse, urllib.request

OFFSET = 0.5  # detik; naikin kalau lirik telat, turunin kalau kecepetan
CACHE = os.path.expanduser("~/.cache/swiftbar-lyrics")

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


def clean_title(t):
    return re.sub(r"\s*[\(\[][^)\]]*(official|video|lyric|audio|mv|visuali[sz]er)[^)\]]*[\)\]]", "", t, flags=re.I).strip()


def search(params):
    url = "https://lrclib.net/api/search?" + urllib.parse.urlencode(params)
    req = urllib.request.Request(url, headers={"User-Agent": "swiftbar-lyrics"})
    with urllib.request.urlopen(req, timeout=5) as r:
        return json.load(r)


def fetch(song):
    title = clean_title(song["t"])
    # YT Music gabungin semua kredit ("mpq, A, B, & C"), LRCLIB cuma artis utama
    artist = re.split(r",|\s&\s|\sx\s|\sfeat\.?\s", song["a"], flags=re.I)[0].strip()
    hits = (search({"track_name": title, "artist_name": artist})
            or search({"q": f"{title} {artist}"})
            or [h for h in search({"q": title}) if abs((h.get("duration") or 0) - song["d"]) <= 3])
    # prioritas: ada synced, durasi paling deket
    hits.sort(key=lambda h: (not h.get("syncedLyrics"), abs((h.get("duration") or 0) - song["d"])))
    h = hits[0] if hits else {}
    synced = h.get("syncedLyrics") or ""
    # gak ada synced di LRCLIB -> lirik YT Music sendiri (LyricFind, tanpa timing), pas per video
    plain = "" if synced else (yt_lyrics(song.get("id")) or "")
    return {"synced": synced, "plain": plain or h.get("plainLyrics") or ""}


def yt(endpoint, body):
    # ponytail: clientVersion di-hardcode; kalau YT mulai nolak, update ke versi web terbaru
    body["context"] = {"client": {"clientName": "WEB_REMIX", "clientVersion": "1.20241211.01.00", "hl": "en"}}
    req = urllib.request.Request(f"https://music.youtube.com/youtubei/v1/{endpoint}?prettyPrint=false",
                                 json.dumps(body).encode(), {"Content-Type": "application/json"})
    with urllib.request.urlopen(req, timeout=5) as r:
        return r.read().decode()


def yt_lyrics(vid):
    if not vid:
        return None
    m = re.search(r'"browseId":"(MPLY[^"]+)"', yt("next", {"videoId": vid}))
    if not m:
        return None
    runs = json.loads(yt("browse", {"browseId": m[1]}))
    found = []
    def walk(o):
        if isinstance(o, dict):
            if "musicDescriptionShelfRenderer" in o:
                found.extend(r["text"] for r in o["musicDescriptionShelfRenderer"].get("description", {}).get("runs", []))
            for v in o.values():
                walk(v)
        elif isinstance(o, list):
            for v in o:
                walk(v)
    walk(runs)
    return "".join(found) or None


def lyrics(song):
    key = hashlib.md5(f"{song['t']}|{song['a']}".encode()).hexdigest()
    path = os.path.join(CACHE, key + ".json")
    if os.path.exists(path):
        return json.load(open(path))
    data = fetch(song)  # error network -> exception -> gak di-cache, coba lagi detik berikutnya
    os.makedirs(CACHE, exist_ok=True)
    json.dump(data, open(path, "w"))
    return data


def parse_lrc(lrc):
    lines = []
    for raw in lrc.splitlines():
        stamps = re.findall(r"\[(\d+):(\d+(?:\.\d+)?)\]", raw)
        text = re.sub(r"\[[^\]]*\]", "", raw).strip()
        lines += [(int(m) * 60 + float(s), text) for m, s in stamps]
    return sorted(lines)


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
        print(f"♪ {esc(header)} | length=60 {opts}\n---\nGagal ambil lirik (network?) | color=#f38ba8")
        return

    lines = parse_lrc(lyr["synced"])
    if not lines:
        print(f"♪ {esc(header)} | length=60 {opts}\n---")
        body = lyr["plain"].splitlines() or ["Lirik gak ketemu di LRCLIB"]
        for l in body:
            print(f"{esc(l)} | {opts}" if l.strip() else "♪ | color=#6c7086 size=8")
        return

    pos = song["p"] + OFFSET
    i = max((n for n, (t, _) in enumerate(lines) if t <= pos), default=-1)
    cur = lines[i][1] if i >= 0 else ""
    icon = "⏸" if song["paused"] else "♪"
    print(f"{icon} {esc(cur) if cur else esc(header)} | length=60 {opts}")
    print("---")
    print(f"{esc(header)} | size=12 color=#9399b2 {opts}")
    print("---")
    for n in range(max(0, i - 3), min(len(lines), i + 8)):
        style = "color=#fab387" if n == i else "color=#9399b2"
        print(f"{esc(lines[n][1])} | {style} {opts}")


if __name__ == "__main__":
    main()
