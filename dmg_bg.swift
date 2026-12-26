import AppKit

let W: CGFloat = 600, H: CGFloat = 400

func makeRep(_ scale: CGFloat) -> NSBitmapImageRep {
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(W * scale), pixelsHigh: Int(H * scale),
                               bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                               colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    rep.size = NSSize(width: W, height: H)
    return rep
}

func render(_ scale: CGFloat) -> Data {
    let rep = makeRep(scale)
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    let bounds = NSRect(x: 0, y: 0, width: W, height: H)

    NSGradient(colors: [
        NSColor(calibratedRed: 0.130, green: 0.145, blue: 0.235, alpha: 1),
        NSColor(calibratedRed: 0.050, green: 0.058, blue: 0.110, alpha: 1)
    ])!.draw(in: bounds, angle: -90)

    func text(_ s: String, _ font: NSFont, _ color: NSColor, centerYFromTop: CGFloat) {
        let a = NSAttributedString(string: s, attributes: [.font: font, .foregroundColor: color])
        let size = a.size()
        a.draw(in: NSRect(x: (W - size.width) / 2, y: H - centerYFromTop - size.height / 2,
                          width: size.width, height: size.height))
    }
    text("安装 Capture Pro", NSFont.systemFont(ofSize: 22, weight: .semibold), NSColor(white: 1, alpha: 0.95), centerYFromTop: 46)
    text("拖动 App 到右侧「应用程序」文件夹", NSFont.systemFont(ofSize: 14, weight: .regular), NSColor(white: 1, alpha: 0.72), centerYFromTop: 80)
    text("macOS 13+ · Apple 芯片", NSFont.systemFont(ofSize: 11, weight: .regular), NSColor(white: 1, alpha: 0.45), centerYFromTop: 350)

    // 箭头：连接左侧 App 与右侧 Applications（图标位置见 make_dmg.sh，中心约 y=218 从上往下）
    let cy = H - 218
    let path = NSBezierPath()
    path.move(to: NSPoint(x: 252, y: cy))
    path.line(to: NSPoint(x: 356, y: cy))
    path.lineWidth = 5
    path.lineCapStyle = .round
    NSColor(white: 1, alpha: 0.55).setStroke()
    path.stroke()
    let head = NSBezierPath()
    head.move(to: NSPoint(x: 380, y: cy))
    head.line(to: NSPoint(x: 352, y: cy + 16))
    head.line(to: NSPoint(x: 352, y: cy - 16))
    head.close()
    NSColor(white: 1, alpha: 0.55).setFill()
    head.fill()

    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])!
}

try! render(1).write(to: URL(fileURLWithPath: "dmg_bg.png"))
try! render(2).write(to: URL(fileURLWithPath: "dmg_bg@2x.png"))
print("BG_OK")
