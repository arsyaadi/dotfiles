#!/opt/homebrew/bin/python3
# <swiftbar.hideAbout>true</swiftbar.hideAbout>
# <swiftbar.hideRunInTerminal>true</swiftbar.hideRunInTerminal>
# <swiftbar.hideLastUpdated>true</swiftbar.hideLastUpdated>
# <swiftbar.hideDisablePlugin>true</swiftbar.hideDisablePlugin>
# <swiftbar.hideSwiftBar>true</swiftbar.hideSwiftBar>
# Lirik sinkron lagu YT Music (Brave) dari LiriQo (Apple Music, Musixmatch, LRCLIB, YT Music, dll).
# Butuh: Brave > View > Developer > Allow JavaScript from Apple Events.
import hashlib, json, os, re, socket, subprocess, sys, time, urllib.parse, urllib.request, uuid

OFFSET = 0.5  # detik; naikin kalau lirik telat, turunin kalau kecepetan
CACHE = os.path.expanduser("~/.cache/swiftbar-lyrics")
# jendela karaoke melayang: source di sebelah repo (gak di folder plugin, biar gak ke-stow jadi plugin)
KARAOKE_SRC = os.path.join(os.path.dirname(os.path.realpath(__file__)), "..", "swiftbar-karaoke", "karaoke.swift")
KARAOKE_BIN = os.path.join(CACHE, "lyrics-karaoke")
ROMAJI_SRC = os.path.join(os.path.dirname(KARAOKE_SRC), "romaji.swift")
ROMAJI_BIN = os.path.join(CACHE, "lyrics-romaji")
KANA = re.compile(r"[\u3040-\u30ff]")  # hiragana/katakana; lirik Mandarin gak ada kana -> gak di-romaji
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
    # full=1: semua provider yang nemu (default "quality" cuma balikin 1 terbaik)
    with urllib.request.urlopen(urllib.request.Request(API + urllib.parse.urlencode({**q, "full": 1}), headers=HEADERS), timeout=30) as r:
        res = json.load(r)
    # semua source yang ketemu (primary = tracks[0]), buat switcher di menu
    tracks = [{"lines": [[l["start"] / 1000, l.get("text", "")] for l in t.get("timed") or []],
               "plain": t.get("plain") or "",
               "src": t.get("upstreamProvider") or t.get("provider") or "",
               "sync": t.get("syncLevel") or ""}
              for t in res.get("tracks") or [res.get("primary") or {}]]
    tracks = [t for t in tracks if t["lines"] or t["plain"].strip()]
    for t in tracks:
        romanize(t)
    return select({"tracks": tracks, "full": True}, 0)


def build(src, out):
    if not os.path.exists(out) or os.path.getmtime(src) > os.path.getmtime(out):
        os.makedirs(CACHE, exist_ok=True)
        subprocess.run(["swiftc", "-O", src, "-o", out], check=True)


def romanize(t):
    # lirik Jepang -> romaji (in place); gagal romaji = tetap tampil teks asli
    texts = [l[1] for l in t["lines"]] + t["plain"].splitlines()
    if not any(KANA.search(x) for x in texts):
        return
    try:
        build(ROMAJI_SRC, ROMAJI_BIN)
        out = subprocess.run([ROMAJI_BIN], input="\n".join(x.replace("\n", " ") for x in texts) + "\n",
                             capture_output=True, text=True, timeout=10, check=True).stdout.split("\n")[:len(texts)]
    except Exception:
        return
    if len(out) != len(texts):
        return
    for l, r in zip(t["lines"], out):
        l[1] = r
    t["plain"] = "\n".join(out[len(t["lines"]):])
    t["romaji"] = True


def select(data, n):
    # source aktif ditaruh di top-level (lines/plain/src) -> yang dibaca menu & jendela karaoke
    t = data["tracks"][n] if 0 <= n < len(data["tracks"]) else {"lines": [], "plain": "", "src": ""}
    data.update(sel=n, lines=t["lines"], plain=t["plain"], src=t["src"])
    return data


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
    build(KARAOKE_SRC, KARAOKE_BIN)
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


def switch_source(n):
    song = now_playing()
    path = os.path.join(CACHE, song_key(song) + ".json") if song and song.get("t") else ""
    if path and os.path.exists(path):
        data = json.load(open(path))
        if "tracks" in data:
            save(path, select(data, int(n)))


def save(path, data):
    # atomic: jendela karaoke baca file ini 10x/detik
    json.dump(data, open(path + ".tmp", "w"))
    os.replace(path + ".tmp", path)


def lyrics(song):
    key = song_key(song)
    path = os.path.join(CACHE, key + ".json")
    if os.path.exists(path):
        data = json.load(open(path))
        if data.get("full"):  # cache format lama (tanpa semua source/romaji) -> fetch ulang
            return data
        if time.time() - data.get("err", 0) < RETRY_AFTER:
            raise RuntimeError("backoff")
    os.makedirs(CACHE, exist_ok=True)
    try:
        data = fetch(song)
    except Exception as e:
        save(path, {"err": time.time(), "why": repr(e)})
        raise
    save(path, data)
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
    tracks = lyr["tracks"]
    if len(tracks) > 1:  # submenu ganti source; pilihan disimpen per lagu
        actions += f"\n🎚 Source: {esc(lyr['src'])} | {opts}" + "".join(
            f"\n--{'✓ ' if n == lyr['sel'] else '    '}{esc(t['src'])} ({t['sync'] or '?'}{', romaji' if t.get('romaji') else ''})"
            f" | bash={__file__} param1=source param2={n} terminal=false refresh=true {opts}"
            for n, t in enumerate(tracks))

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
    cmd, *args = sys.argv[1:] or [""]
    {"karaoke": toggle_karaoke, "refetch": refetch, "source": switch_source}.get(cmd, main)(*args)
