// Jendela karaoke melayang buat plugin SwiftBar lyrics.1s.py.
// Baca ~/.cache/swiftbar-lyrics/now.json (ditulis plugin tiap detik) + cache lirik <key>.json.
// Gak ikut nutup pas fokus pindah layar, nongol di semua Space, posisi/ukuran diinget.
// Dicompile & dibuka/ditutup dari menu plugin ("Karaoke window").
// Klik tembus; tahan ⌥ Option buat geser/resize, ⌥ + klik kanan = tutup.
import AppKit

let cache = NSString(string: "~/.cache/swiftbar-lyrics").expandingTildeInPath
let orange = NSColor(srgbRed: 0xfa / 255, green: 0xb3 / 255, blue: 0x87 / 255, alpha: 1)
let dim = NSColor(srgbRed: 0x93 / 255, green: 0x99 / 255, blue: 0xb2 / 255, alpha: 1)

func readJSON(_ name: String) -> [String: Any]? {
    guard let d = FileManager.default.contents(atPath: cache + "/" + name) else { return nil }
    return (try? JSONSerialization.jsonObject(with: d)) as? [String: Any]
}

func label(_ size: CGFloat, _ weight: NSFont.Weight, _ color: NSColor) -> NSTextField {
    let l = NSTextField(wrappingLabelWithString: "")
    l.font = .systemFont(ofSize: size, weight: weight)
    l.textColor = color
    l.alignment = .center
    l.maximumNumberOfLines = 0  // wrap tanpa batas; tinggi jendela ngikut (fit())
    l.lineBreakMode = .byWordWrapping
    l.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
    return l
}

let app = NSApplication.shared
app.setActivationPolicy(.accessory)  // gak ada ikon di Dock

let panel = NSPanel(contentRect: NSRect(x: 0, y: 0, width: 720, height: 200),
                    styleMask: [.borderless, .nonactivatingPanel, .resizable],
                    backing: .buffered, defer: false)
panel.level = .floating
panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
panel.hidesOnDeactivate = false
panel.isMovableByWindowBackground = true
panel.isOpaque = false
panel.backgroundColor = .clear
panel.hasShadow = true
panel.minSize = NSSize(width: 320, height: 140)

let bg = NSVisualEffectView()
bg.material = .hudWindow
bg.blendingMode = .behindWindow
bg.state = .active
bg.wantsLayer = true
bg.layer?.cornerRadius = 16
bg.layer?.masksToBounds = true
bg.menu = NSMenu()
bg.menu?.addItem(withTitle: "Tutup", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "")
panel.contentView = bg

let head = label(12, .medium, dim), prev = label(18, .regular, dim)
let cur = label(30, .bold, orange), next = label(18, .regular, dim)
let stack = NSStackView(views: [head, prev, cur, next])
stack.orientation = .vertical
stack.alignment = .centerX
stack.spacing = 8
stack.translatesAutoresizingMaskIntoConstraints = false
bg.addSubview(stack)
NSLayoutConstraint.activate([
    stack.leadingAnchor.constraint(equalTo: bg.leadingAnchor, constant: 24),
    stack.trailingAnchor.constraint(equalTo: bg.trailingAnchor, constant: -24),
    stack.centerYAnchor.constraint(equalTo: bg.centerYAnchor),
])
for v in stack.views { v.widthAnchor.constraint(equalTo: stack.widthAnchor).isActive = true }

panel.center()
panel.setFrameAutosaveName("lyrics-karaoke")  // restore + simpen posisi (termasuk monitor mana)
panel.orderFrontRegardless()

func show(_ h: String, _ a: String, _ b: String, _ c: String) {
    for (l, s) in zip([head, prev, cur, next], [h, a, b.isEmpty ? "♪" : b, c]) where l.stringValue != s {
        l.stringValue = s
    }
}

// lebar diatur user (resize), tinggi ngikutin isi; tepi atas tetap, jendela tumbuh ke bawah
func fit() {
    let w = panel.frame.width - 48
    for l in [head, prev, cur, next] where l.preferredMaxLayoutWidth != w { l.preferredMaxLayoutWidth = w }
    let h = max(panel.minSize.height, stack.fittingSize.height + 48)
    var f = panel.frame
    guard abs(f.height - h) > 1 else { return }
    f.origin.y += f.height - h
    f.size.height = h
    panel.setFrame(f, display: true)
}

var loadedKey = ""
var loadedAt = Date.distantPast
var lines: [(Double, String)] = []
var msg = ""

func tick() {
    panel.ignoresMouseEvents = !NSEvent.modifierFlags.contains(.option)  // klik tembus kecuali ⌥ ditahan
    guard let now = readJSON("now.json"), let key = now["key"] as? String,
          let p = now["p"] as? Double, let ts = now["ts"] as? Double else { return show("", "", "", "") }
    let age = Date().timeIntervalSince1970 - ts
    if age > 5 { return show("", "", "", "") }  // Brave ditutup / gak ada lagu / plugin berhenti
    let paused = now["paused"] as? Bool ?? false

    if key != loadedKey { loadedKey = key; loadedAt = .distantPast; lines = []; msg = "Nyari lirik…" }
    // baca ulang tiap file cache berubah: selesai fetch / ganti source dari menu
    let mtime = (try? FileManager.default.attributesOfItem(atPath: cache + "/" + key + ".json"))?[.modificationDate] as? Date
    if let mtime, mtime != loadedAt, let l = readJSON(key + ".json") {
        loadedAt = mtime
        lines = []
        if l["err"] != nil {
            msg = "Gagal ambil lirik"
        } else if let arr = l["lines"] as? [[Any]], !arr.isEmpty {
            lines = arr.compactMap { r -> (Double, String)? in
                guard r.count == 2, let t = (r[0] as? NSNumber)?.doubleValue, let s = r[1] as? String else { return nil }
                return (t, s)
            }.sorted { $0.0 < $1.0 }
        } else {
            msg = "Lirik gak ada timestamp-nya"
        }
    }

    let h = "\(now["t"] as? String ?? "") — \(now["a"] as? String ?? "")" + (paused ? "  ⏸" : "")
    if lines.isEmpty { return show(h, "", msg, "") }
    // p udah termasuk OFFSET plugin; tambah umur file biar jalan mulus di antara update per detik
    let pos = paused ? p : p + age
    let i = lines.lastIndex { $0.0 <= pos } ?? -1
    show(h, i > 0 ? lines[i - 1].1 : "", i >= 0 ? lines[i].1 : "", i + 1 < lines.count ? lines[i + 1].1 : "")
}

tick(); fit()
Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in tick(); fit() }
app.run()
