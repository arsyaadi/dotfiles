// Romaji buat lirik Jepang, pakai kamus bawaan macOS (CFStringTokenizer), tanpa dependency.
// stdin: satu baris lirik per baris -> stdout: romaji, jumlah baris sama.
// Dicompile & dipanggil plugin lyrics.1s.py pas fetch lirik (hasilnya di-cache).
import Foundation

let jp = try! NSRegularExpression(pattern: "[\\p{Hiragana}\\p{Katakana}\\p{Han}ー]")
let particles = ["は": "wa", "を": "o", "へ": "e"]
let punct: [(String, String)] = [("、", ", "), ("､", ", "), ("。", ". "), ("！", "!"), ("？", "?"),
                                 ("「", "\""), ("」", "\""), ("『", "\""), ("』", "\""), ("（", " ("),
                                 ("）", ") "), ("～", "~"), ("〜", "~"), ("…", "..."), ("・", " "), ("　", " ")]

func romaji(_ s: String) -> String {
    let ns = s as NSString, cf = s as CFString
    let tok = CFStringTokenizerCreate(nil, cf, CFRangeMake(0, ns.length),
                                      kCFStringTokenizerUnitWordBoundary, Locale(identifier: "ja") as CFLocale)
    var out = "", last = 0
    while CFStringTokenizerAdvanceToNextToken(tok) != [] {
        let r = CFStringTokenizerGetCurrentTokenRange(tok)
        out += ns.substring(with: NSRange(location: last, length: r.location - last))  // tanda baca/spasi di antara token
        let w = ns.substring(with: NSRange(location: r.location, length: r.length))
        last = r.location + r.length
        guard jp.firstMatch(in: w, range: NSRange(location: 0, length: r.length)) != nil else { out += w; continue }
        let lat = particles[w] ?? (CFStringTokenizerCopyCurrentTokenAttribute(tok, kCFStringTokenizerAttributeLatinTranscription) as? String ?? w)
        out += " \(lat) "
    }
    out += ns.substring(from: last)
    // っ di ujung token ditulis "~tsu" -> konsonan dobel ("atsuma~tsu te" -> "atsumatte")
    out = out.replacingOccurrences(of: "~tsu\\s*([b-df-hj-np-tv-z])", with: "$1$1", options: .regularExpression)
    out = out.replacingOccurrences(of: "~tsu", with: "")
    for (a, b) in punct { out = out.replacingOccurrences(of: a, with: b) }
    out = out.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
    out = out.replacingOccurrences(of: " ([,.!?)~]|$)", with: "$1", options: .regularExpression)  // gak ada spasi sebelum tanda baca
    out = out.replacingOccurrences(of: "\\( ", with: "(", options: .regularExpression)
    out = out.replacingOccurrences(of: "\"\\s*([^\"]*?)\\s*\"", with: "\"$1\"", options: .regularExpression)
    return out.trimmingCharacters(in: .whitespaces)
}

while let l = readLine() { print(romaji(l)) }
