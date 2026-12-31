import AppKit
import CoreText
import ImageIO

// Serbest yerleşimli tasarım çizicisi. Sabit bir afiş şablonu içermez.
typealias Object = [String: Any]
struct DrawingError: Error, CustomStringConvertible { let description: String }
let fm = FileManager.default
var root = URL(fileURLWithPath: ".")
var loadedFonts: [Int: CGFont] = [:]
var loadedLogos: [String: CGImage] = [:]
let sizes: [String: (Int, Int)] = ["gonderi": (1080, 1350), "hikaye": (1080, 1920),
                                    "kare": (1080, 1080), "yatay": (1200, 675)]

func n(_ object: Object, _ key: String, _ fallback: Double = 0) -> CGFloat {
    CGFloat((object[key] as? NSNumber)?.doubleValue ?? fallback)
}
func s(_ object: Object, _ key: String, _ fallback: String = "") -> String {
    object[key] as? String ?? fallback
}
func color(_ hex: String) -> CGColor {
    let value = UInt32(hex.dropFirst(), radix: 16) ?? 0
    return CGColor(srgbRed: CGFloat((value >> 16) & 255) / 255,
                   green: CGFloat((value >> 8) & 255) / 255,
                   blue: CGFloat(value & 255) / 255, alpha: 1)
}
func font(_ weight: Int, _ size: CGFloat) throws -> CTFont {
    if loadedFonts[weight] == nil {
        let names = [300: "Aptos-Light.ttf", 400: "Aptos.ttf", 600: "Aptos-SemiBold.ttf",
                     700: "Aptos-Bold.ttf", 800: "Aptos-ExtraBold.ttf"]
        guard let name = names[weight] else { throw DrawingError(description: "Aptos ağırlığı desteklenmiyor.") }
        let folders = [fm.homeDirectoryForCurrentUser.appendingPathComponent("Library/Fonts"),
                       URL(fileURLWithPath: "/Library/Fonts")]
        var cg: CGFont?
        for folder in folders {
            if let provider = CGDataProvider(url: folder.appendingPathComponent(name) as CFURL),
               let candidate = CGFont(provider) { cg = candidate; break }
        }
        guard let cg else {
            throw DrawingError(description: "Aptos kurulu değil, lütfen kurun (\(name)). Başka fontla çıktı üretilmedi.")
        }
        loadedFonts[weight] = cg
    }
    return CTFontCreateWithGraphicsFont(loadedFonts[weight]!, size, nil, nil)
}
func image(_ path: URL) throws -> CGImage {
    guard let src = CGImageSourceCreateWithURL(path as CFURL, nil),
          let img = CGImageSourceCreateImageAtIndex(src, 0, nil) else {
        throw DrawingError(description: "Görsel açılamadı: \(path.lastPathComponent)")
    }
    return img
}
func logo(_ surface: String) throws -> CGImage {
    let name = "ALMANYA.png"
    if let img = loadedLogos[name] { return img }
    let img = try image(root.appendingPathComponent("assets/logo/\(name)"))
    loadedLogos[name] = img
    return img
}
func canvas(_ width: Int, _ height: Int) throws -> CGContext {
    guard let ctx = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                              bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                              bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else {
        throw DrawingError(description: "Çizim tuvali oluşturulamadı.")
    }
    ctx.setShouldAntialias(true)
    ctx.interpolationQuality = .high
    return ctx
}
func save(_ ctx: CGContext, _ path: URL) throws {
    guard let img = ctx.makeImage(),
          let target = CGImageDestinationCreateWithURL(path as CFURL, "public.png" as CFString, 1, nil) else {
        throw DrawingError(description: "PNG kaydedilemedi.")
    }
    CGImageDestinationAddImage(target, img, nil)
    guard CGImageDestinationFinalize(target) else { throw DrawingError(description: "PNG yazımı tamamlanamadı.") }
}

struct TextLayout {
    let lines: [CTLine]
    let bounds: [CGRect]
    let size: CGFloat
    let advance: CGFloat
    let top: CGFloat
    let height: CGFloat
    let width: CGFloat
}

func typeset(_ el: Object, _ size: CGFloat) throws -> TextLayout {
    let face = try font(Int(n(el, "weight", 400)), size)
    let text = s(el, "text")
    var chars = Array(text.replacingOccurrences(of: "\n", with: " ").utf16)
    var glyphs = [CGGlyph](repeating: 0, count: chars.count)
    if !CTFontGetGlyphsForCharacters(face, &chars, &glyphs, chars.count) {
        throw DrawingError(description: "\(s(el, "id")): metinde Aptos'un desteklemediği bir karakter var.")
    }
    let attributes: [NSAttributedString.Key: Any] = [
        NSAttributedString.Key(kCTFontAttributeName as String): face,
        NSAttributedString.Key(kCTForegroundColorAttributeName as String): color(s(el, "color", "#393536")),
        NSAttributedString.Key(kCTKernAttributeName as String): n(el, "tracking")
    ]
    var lines: [CTLine] = []
    for paragraph in text.components(separatedBy: "\n") {
        let source = NSAttributedString(string: paragraph, attributes: attributes)
        let typesetter = CTTypesetterCreateWithAttributedString(source as CFAttributedString)
        var offset = 0
        if source.length == 0 { lines.append(CTLineCreateWithAttributedString(source as CFAttributedString)) }
        while offset < source.length {
            let count = max(1, CTTypesetterSuggestLineBreak(typesetter, offset, Double(n(el, "w"))))
            lines.append(CTTypesetterCreateLine(typesetter, CFRange(location: offset, length: count)))
            offset += count
        }
    }
    let bounds = lines.map { CTLineGetBoundsWithOptions($0, [.useGlyphPathBounds]) }
    let top = bounds.map { $0.maxY }.max() ?? 0
    let advance = size * n(el, "leading", 1.12)
    let height = bounds.enumerated().map { top + CGFloat($0.offset) * advance - $0.element.minY }.max() ?? 0
    let width = bounds.map { $0.width }.max() ?? 0
    return TextLayout(lines: lines, bounds: bounds, size: size, advance: advance, top: top, height: height, width: width)
}
func layout(_ el: Object) throws -> TextLayout {
    let original = n(el, "size")
    for step in 0...((el["shrink"] as? Bool == true) ? 15 : 0) {
        let block = try typeset(el, original * (1 - CGFloat(step) / 100))
        if block.height <= n(el, "h") + 0.1 && block.width <= n(el, "w") + 0.1 { return block }
    }
    throw DrawingError(description: "\(s(el, "id")): metin ayrılan alana sığmıyor. Metni veya yerleşimi düzelt; yazı kesilmedi.")
}
func drawText(_ ctx: CGContext, _ el: Object, _ block: TextLayout, _ height: CGFloat) -> CGRect {
    var ink = CGRect.null
    for (index, line) in block.lines.enumerated() {
        let b = block.bounds[index]
        var x = n(el, "x")
        if s(el, "align") == "center" { x += (n(el, "w") - b.width) / 2 }
        if s(el, "align") == "right" { x += n(el, "w") - b.width }
        let baseline = n(el, "y") + block.top + CGFloat(index) * block.advance
        ctx.textPosition = CGPoint(x: x - b.minX, y: height - baseline)
        CTLineDraw(line, ctx)
        ink = ink.union(CGRect(x: x, y: baseline - b.maxY, width: b.width, height: b.height))
    }
    return ink
}
func dictRect(_ r: CGRect) -> Object {
    ["x": Double(r.minX), "y": Double(r.minY), "w": Double(r.width), "h": Double(r.height)]
}

func render(_ job: Object, _ concept: Object, _ board: Object, _ output: URL) throws -> Object {
    let format = s(board, "format")
    let (width, height) = sizes[format]!
    let H = CGFloat(height)
    let ctx = try canvas(width, height)
    ctx.textMatrix = .identity
    ctx.setFillColor(color(s(board, "background")))
    ctx.fill(CGRect(x: 0, y: 0, width: width, height: height))
    let side: CGFloat = format == "yatay" ? 48 : 64
    let vertical: CGFloat = format == "hikaye" ? 250 : side
    let safe = CGRect(x: side, y: vertical, width: CGFloat(width) - 2 * side, height: H - 2 * vertical)
    var elements = board["elements"] as! [Object]
    if s(job, "status") != "hazir" {
        let label = s(job, "status") == "ornek" ? "ÖRNEK TASARIM · GERÇEK ETKİNLİK DUYURUSU DEĞİLDİR" : "TASLAK"
        let surface = s(board, "footerSurface", s(board, "background"))
        elements.append(["id": "system-watermark", "type": "text", "text": label,
                         "x": Double(side), "y": Double(H - vertical - 20), "w": Double(safe.width), "h": 20,
                         "size": 17, "weight": 600, "color": surface == "#FFFFFF" ? "#393536" : "#FFFFFF"])
    }
    var occupied: [(String, CGRect)] = []
    var records: [Object] = []
    for el in elements {
        let id = s(el, "id")
        let kind = s(el, "type")
        let rect = CGRect(x: n(el, "x"), y: n(el, "y"), width: n(el, "w"), height: n(el, "h"))
        let cgRect = CGRect(x: rect.minX, y: H - rect.maxY, width: rect.width, height: rect.height)
        if kind == "text" {
            let block = try layout(el)
            let ink = drawText(ctx, el, block, H)
            occupied.append((id, ink))
            records.append(["id": id, "type": kind, "bounds": dictRect(ink), "fontSize": Double(block.size),
                            "originalFontSize": Double(n(el, "size")), "lines": block.lines.count,
                            "text": s(el, "text")])
        } else if kind == "logo" {
            let img = try logo(s(el, "surface"))
            let actualHeight = rect.width * CGFloat(img.height) / CGFloat(img.width)
            if actualHeight > rect.height + 0.1 { throw DrawingError(description: "\(id): logo için ayrılan yükseklik yetersiz.") }
            let actual = CGRect(x: rect.minX, y: rect.minY, width: rect.width, height: actualHeight)
            ctx.draw(img, in: CGRect(x: actual.minX, y: H - actual.maxY, width: actual.width, height: actual.height))
            occupied.append((id, actual))
            records.append(["id": id, "type": kind, "bounds": dictRect(actual),
                            "source": "ALMANYA.png"])
        } else {
            ctx.beginPath()
            if kind == "ellipse" { ctx.addEllipse(in: cgRect) }
            else if kind == "polygon" {
                let points = el["points"] as! [[Double]]
                for (i, p) in points.enumerated() {
                    let point = CGPoint(x: rect.minX + CGFloat(p[0]) * rect.width,
                                        y: H - rect.minY - CGFloat(p[1]) * rect.height)
                    if i == 0 { ctx.move(to: point) } else { ctx.addLine(to: point) }
                }
                ctx.closePath()
            } else { ctx.addRect(cgRect) }
            if let fill = el["fill"] as? String { ctx.setFillColor(color(fill)) }
            if let stroke = el["stroke"] as? String { ctx.setStrokeColor(color(stroke)); ctx.setLineWidth(n(el, "strokeWidth", 2)) }
            if el["fill"] != nil && el["stroke"] != nil { ctx.drawPath(using: .fillStroke) }
            else if el["stroke"] != nil { ctx.strokePath() }
            else if el["fill"] != nil { ctx.fillPath() }
        }
    }
    for (index, (id, rect)) in occupied.enumerated() {
        if !safe.insetBy(dx: -0.5, dy: -0.5).contains(rect) {
            throw DrawingError(description: "\(s(concept, "id"))/\(format)/\(id): içerik güvenli alanın dışına taşıyor.")
        }
        for (otherID, other) in occupied.prefix(index) {
            let overlap = rect.intersection(other)
            if !overlap.isNull && overlap.width > 1 && overlap.height > 1 {
                throw DrawingError(description: "\(s(concept, "id"))/\(format): \(id) ve \(otherID) üst üste biniyor.")
            }
        }
    }
    let filename = "\(s(job, "id"))_\(s(concept, "id"))_\(format).png"
    try save(ctx, output.appendingPathComponent(filename))
    return ["concept": s(concept, "id"), "format": format, "filename": filename,
            "width": width, "height": height, "safeArea": dictRect(safe), "elements": records]
}

func contactSheet(_ job: Object, _ output: URL) throws {
    let concepts = job["concepts"] as! [Object]
    let columns = min(3, concepts.count)
    let rows = Int(ceil(Double(concepts.count) / Double(columns)))
    let width = 1200
    let gap: CGFloat = 24
    let tileWidth = (CGFloat(width) - 64 - CGFloat(columns - 1) * gap) / CGFloat(columns)
    var previews: [(Object, CGImage)] = []
    var tallest: CGFloat = 0
    for c in concepts {
        let boards = c["boards"] as! [Object]
        let b = boards.first(where: { s($0, "format") == "gonderi" }) ?? boards[0]
        let name = "\(s(job, "id"))_\(s(c, "id"))_\(s(b, "format")).png"
        let img = try image(output.appendingPathComponent(name))
        tallest = max(tallest, tileWidth * CGFloat(img.height) / CGFloat(img.width))
        previews.append((c, img))
    }
    let rowHeight = tallest + 60
    let height = Int(86 + CGFloat(rows) * rowHeight)
    let ctx = try canvas(width, height)
    ctx.setFillColor(color("#EBEAEB")); ctx.fill(CGRect(x: 0, y: 0, width: width, height: height))
    let heading: Object = ["text": "YENİ Parti Almanya · Tasarım yönleri", "x": 32, "y": 25,
                           "w": 1100, "h": 36, "size": 24, "weight": 700, "color": "#393536"]
    _ = try drawText(ctx, heading, typeset(heading, 24), CGFloat(height))
    for (i, (c, img)) in previews.enumerated() {
        let x = 32 + CGFloat(i % columns) * (tileWidth + gap)
        let y = 84 + CGFloat(i / columns) * rowHeight
        let h = tileWidth * CGFloat(img.height) / CGFloat(img.width)
        ctx.draw(img, in: CGRect(x: x, y: CGFloat(height) - y - h, width: tileWidth, height: h))
        let label: Object = ["text": s(c, "name"), "x": Double(x), "y": Double(y + h + 15),
                             "w": Double(tileWidth), "h": 28, "size": 20, "weight": 600, "color": "#393536"]
        _ = try drawText(ctx, label, typeset(label, 20), CGFloat(height))
    }
    try save(ctx, output.appendingPathComponent("tasarim-onizleme.png"))
}

do {
    guard CommandLine.arguments.count == 4 else { throw DrawingError(description: "Çizim, çıktı ve proje yolu gerekli.") }
    let source = URL(fileURLWithPath: CommandLine.arguments[1])
    let output = URL(fileURLWithPath: CommandLine.arguments[2])
    root = URL(fileURLWithPath: CommandLine.arguments[3])
    let job = try JSONSerialization.jsonObject(with: Data(contentsOf: source)) as! Object
    var reports: [Object] = []
    for concept in job["concepts"] as! [Object] {
        for board in concept["boards"] as! [Object] { reports.append(try render(job, concept, board, output)) }
    }
    try contactSheet(job, output)
    let report: Object = ["summary": ["boards": reports.count, "overflow": 0, "overlap": 0,
                                      "font": "Installed Aptos", "colorSpace": "sRGB"], "artboards": reports]
    try JSONSerialization.data(withJSONObject: report, options: [.prettyPrinted, .sortedKeys])
        .write(to: output.appendingPathComponent("kontrol.json"))
} catch {
    FileHandle.standardError.write(Data("\(error)\n".utf8))
    exit(1)
}
