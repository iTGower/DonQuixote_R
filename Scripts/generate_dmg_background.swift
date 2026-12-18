import AppKit

let output = URL(fileURLWithPath: CommandLine.arguments[1])
let version = CommandLine.arguments[2]
let architecture = CommandLine.arguments.count > 3 ? CommandLine.arguments[3] : "arm64"
let appPath = CommandLine.arguments.count > 4 ? CommandLine.arguments[4] : ""
let platform = architecture == "arm64" ? "Apple Silicon" : architecture == "x86_64" ? "Intel" : architecture

let width: CGFloat = 720
let height: CGFloat = 460
let bitmap = NSBitmapImageRep(
    bitmapDataPlanes: nil, pixelsWide: 1440, pixelsHigh: 920,
    bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
    colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0
)!
bitmap.size = NSSize(width: width, height: height)

let context = NSGraphicsContext(bitmapImageRep: bitmap)!
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = context
context.imageInterpolation = .high

func rect(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) -> NSRect {
    NSRect(x: x, y: height - y - h, width: w, height: h)
}

func color(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ alpha: CGFloat = 1) -> NSColor {
    NSColor(srgbRed: r, green: g, blue: b, alpha: alpha)
}

func text(_ value: String, x: CGFloat, y: CGFloat, w: CGFloat, size: CGFloat,
          weight: NSFont.Weight = .regular, tint: NSColor,
          alignment: NSTextAlignment = .left, monospaced: Bool = false) {
    let paragraph = NSMutableParagraphStyle()
    paragraph.alignment = alignment
    let font = monospaced
        ? NSFont.monospacedSystemFont(ofSize: size, weight: weight)
        : NSFont.systemFont(ofSize: size, weight: weight)
    (value as NSString).draw(in: rect(x, y, w, size * 1.6), withAttributes: [
        .font: font,
        .foregroundColor: tint,
        .paragraphStyle: paragraph
    ])
}

func gradientText(_ value: String, x: CGFloat, y: CGFloat, size: CGFloat,
                  weight: NSFont.Weight = .semibold, colors: [NSColor]) {
    let font = NSFont.systemFont(ofSize: size, weight: weight)
    let attrs: [NSAttributedString.Key: Any] = [
        .font: font,
        .foregroundColor: NSColor.white
    ]
    let attrStr = NSAttributedString(string: value, attributes: attrs)
    let textSize = attrStr.size()
    let w = ceil(textSize.width)
    let h = ceil(textSize.height)
    
    let layerBitmap = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: Int(w) * 2,
        pixelsHigh: Int(h) * 2,
        bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
        colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0
    )!
    layerBitmap.size = NSSize(width: w, height: h)
    
    let layerContext = NSGraphicsContext(bitmapImageRep: layerBitmap)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = layerContext
    attrStr.draw(at: .zero)
    
    layerContext.cgContext.setBlendMode(.sourceIn)
    if let gradient = NSGradient(colors: colors) {
        gradient.draw(in: NSRect(x: 0, y: 0, width: w, height: h), angle: 0)
    }
    NSGraphicsContext.restoreGraphicsState()
    
    let renderedImage = NSImage(size: NSSize(width: w, height: h))
    renderedImage.addRepresentation(layerBitmap)
    renderedImage.draw(in: rect(x, y, w, h), from: .zero, operation: .sourceOver, fraction: 1.0)
}

func radialGlow(center: NSPoint, radius: CGFloat, innerColor: NSColor) {
    guard let ctx = NSGraphicsContext.current?.cgContext,
          let gradient = CGGradient(
              colorsSpace: CGColorSpaceCreateDeviceRGB(),
              colors: [
                  innerColor.cgColor,
                  innerColor.withAlphaComponent(innerColor.alphaComponent * 0.45).cgColor,
                  innerColor.withAlphaComponent(0).cgColor
              ] as CFArray,
              locations: [0.0, 0.48, 1.0]
          ) else { return }
    ctx.drawRadialGradient(gradient, startCenter: center, startRadius: 0, endCenter: center, endRadius: radius, options: [])
}

// 1. Плавный диагональный песочно-бронзовый фон в стиле иконки
let canvas = NSRect(x: 0, y: 0, width: width, height: height)
if let bgGradient = NSGradient(colorsAndLocations:
    (color(0.24, 0.19, 0.14), 0.00), // Глубокая тёплая умбра / тёмная бронза
    (color(0.45, 0.36, 0.25), 0.28), // Насыщенная охра
    (color(0.73, 0.63, 0.48), 0.56), // Тёплый песок
    (color(0.89, 0.84, 0.74), 0.82), // Светлый пергамент
    (color(0.95, 0.92, 0.86), 1.00)  // Мягкий кремово-песочный
) {
    bgGradient.draw(in: canvas, angle: -28)
}

// 2. Мягкое золотисто-песочное свечение под карточками
radialGlow(center: NSPoint(x: 180, y: height - 220), radius: 220, innerColor: color(0.88, 0.68, 0.32, 0.20))
radialGlow(center: NSPoint(x: 540, y: height - 220), radius: 240, innerColor: color(0.96, 0.86, 0.66, 0.24))

// 3. Сверхплавная светло-песочная вуаль внизу для контраста текста
if let bottomFade = NSGradient(colorsAndLocations:
    (color(0.95, 0.92, 0.86, 0.00), 0.00),
    (color(0.95, 0.92, 0.86, 0.50), 0.45),
    (color(0.96, 0.93, 0.88, 0.88), 0.82),
    (color(0.97, 0.95, 0.90, 0.96), 1.00)
) {
    bottomFade.draw(in: rect(0, 255, width, 205), angle: -90)
}

// 4. Деликатная полупрозрачная шапка в тон тёплой бронзы
let headerRect = rect(0, 0, width, 118)
if let headerGradient = NSGradient(colorsAndLocations:
    (color(0.16, 0.12, 0.09, 0.45), 0.00),
    (color(0.28, 0.22, 0.16, 0.26), 0.50),
    (color(1.00, 0.98, 0.94, 0.12), 1.00)
) {
    headerGradient.draw(in: headerRect, angle: 0)
}

if let dividerGradient = NSGradient(colorsAndLocations:
    (color(1.0, 0.96, 0.88, 0.18), 0.0),
    (color(1.0, 0.96, 0.88, 0.26), 0.5),
    (color(0.25, 0.18, 0.10, 0.08), 1.0)
) {
    dividerGradient.draw(in: rect(0, 118, width, 1), angle: 0)
}
let icnsFile = (appPath as NSString).appendingPathComponent("Contents/Resources/AppIcon.icns")
if let appIcon = NSImage(contentsOfFile: icnsFile) ?? Bundle(path: appPath)?.image(forResource: "AppIcon") {
    appIcon.draw(in: rect(38, 26, 66, 66), from: .zero, operation: .sourceOver, fraction: 1.0)
}

gradientText("DonQuixote-R", x: 120, y: 28, size: 30, weight: .semibold, colors: [
    color(0.76, 0.34, 0.08), // Насыщенный тёмно-оранжевый
    color(0.94, 0.68, 0.42), // Тёплый янтарно-персиковый переход
    color(1.00, 1.00, 1.00)  // Чистый белый
])
gradientText("Remove Quarantine · Re-sign App & Sparkle", x: 121, y: 71, size: 12.5, weight: .regular, colors: [
    color(0.82, 0.44, 0.16), // Тёмно-оранжевый (чуть светлее для читаемости мелкого шрифта)
    color(0.95, 0.76, 0.56), // Мягкий переход
    color(1.00, 1.00, 1.00)  // Чистый белый
])

let indicatorColors: [NSColor] = [
    color(0.82, 0.58, 0.20), // Насыщенное золото
    color(0.58, 0.42, 0.24), // Тёплая бронза
    color(0.22, 0.68, 0.42)  // Изумрудный статус готовности
]
for (index, dotColor) in indicatorColors.enumerated() {
    let dotX = 540 + CGFloat(index) * 14
    let dotY: CGFloat = 55
    dotColor.withAlphaComponent(0.24).setFill()
    NSBezierPath(ovalIn: rect(dotX - 3, dotY - 3, 12, 12)).fill()
    dotColor.setFill()
    NSBezierPath(ovalIn: rect(dotX, dotY, 6, 6)).fill()
}

let versionBadge = NSBezierPath(roundedRect: rect(596, 44, 84, 28), xRadius: 8, yRadius: 8)
color(1.0, 0.98, 0.94, 0.42).setFill()
versionBadge.fill()
color(0.32, 0.24, 0.14, 0.20).setStroke()
versionBadge.lineWidth = 1
versionBadge.stroke()
text("v" + version, x: 596, y: 50, w: 84, size: 12, weight: .semibold,
     tint: color(0.26, 0.20, 0.13), alignment: .center, monospaced: true)

// Карточки из светлого матового пергамента
for x: CGFloat in [104, 464] {
    let card = NSBezierPath(roundedRect: rect(x, 152, 152, 156), xRadius: 22, yRadius: 22)
    NSGraphicsContext.saveGraphicsState()
    let shadow = NSShadow()
    shadow.shadowColor = color(0.22, 0.16, 0.08, 0.18)
    shadow.shadowBlurRadius = 20
    shadow.shadowOffset = NSSize(width: 0, height: -6)
    shadow.set()
    color(0.96, 0.93, 0.87, 0.72).setFill()
    card.fill()
    NSGraphicsContext.restoreGraphicsState()
    color(1.0, 0.99, 0.96, 0.68).setStroke()
    card.lineWidth = 1
    card.stroke()
}

if let ctx = NSGraphicsContext.current?.cgContext {
    ctx.saveGState()
    
    let iconsY: CGFloat = height - 210
    let leftX: CGFloat = 326
    let rightX: CGFloat = 394
    
    let linkLine = NSBezierPath()
    linkLine.move(to: NSPoint(x: leftX + 26, y: iconsY))
    linkLine.line(to: NSPoint(x: rightX - 26, y: iconsY))
    color(0.28, 0.21, 0.13, 0.32).setStroke()
    linkLine.lineWidth = 1.4
    linkLine.setLineDash([2.5, 2.5], count: 2, phase: 0)
    linkLine.stroke()
    
    let leftCircle = NSRect(x: leftX - 23, y: iconsY - 23, width: 46, height: 46)
    color(0.26, 0.19, 0.11, 0.24).setFill()
    NSBezierPath(ovalIn: leftCircle).fill()
    color(1.0, 0.98, 0.92, 0.55).setStroke()
    let leftBorder = NSBezierPath(ovalIn: leftCircle)
    leftBorder.lineWidth = 1.0
    leftBorder.stroke()
    
    let shield = NSBezierPath()
    shield.move(to: NSPoint(x: leftX, y: iconsY + 12.5))
    shield.line(to: NSPoint(x: leftX + 10, y: iconsY + 8.5))
    shield.line(to: NSPoint(x: leftX + 10, y: iconsY - 0.5))
    shield.curve(
        to: NSPoint(x: leftX, y: iconsY - 12.5),
        controlPoint1: NSPoint(x: leftX + 10, y: iconsY - 6.5),
        controlPoint2: NSPoint(x: leftX + 5, y: iconsY - 11.0)
    )
    shield.curve(
        to: NSPoint(x: leftX - 10, y: iconsY - 0.5),
        controlPoint1: NSPoint(x: leftX - 5, y: iconsY - 11.0),
        controlPoint2: NSPoint(x: leftX - 10, y: iconsY - 6.5)
    )
    shield.line(to: NSPoint(x: leftX - 10, y: iconsY + 8.5))
    shield.close()
    color(0.99, 0.97, 0.93, 0.94).setFill()
    shield.fill()
    
    let check = NSBezierPath()
    check.move(to: NSPoint(x: leftX - 4.5, y: iconsY - 0.5))
    check.line(to: NSPoint(x: leftX - 1.2, y: iconsY - 3.8))
    check.line(to: NSPoint(x: leftX + 5.0, y: iconsY + 3.8))
    color(0.28, 0.20, 0.12, 0.95).setStroke()
    check.lineWidth = 2.0
    check.lineCapStyle = .round
    check.lineJoinStyle = .round
    check.stroke()
    
    let rightCircle = NSRect(x: rightX - 23, y: iconsY - 23, width: 46, height: 46)
    color(0.26, 0.19, 0.11, 0.24).setFill()
    NSBezierPath(ovalIn: rightCircle).fill()
    color(1.0, 0.98, 0.92, 0.55).setStroke()
    let rightBorder = NSBezierPath(ovalIn: rightCircle)
    rightBorder.lineWidth = 1.0
    rightBorder.stroke()
    
    let nib = NSBezierPath()
    nib.move(to: NSPoint(x: rightX - 7.5, y: iconsY - 6.5))
    nib.line(to: NSPoint(x: rightX - 4.0, y: iconsY + 4.5))
    nib.line(to: NSPoint(x: rightX + 5.5, y: iconsY + 11.5))
    nib.line(to: NSPoint(x: rightX + 10.5, y: iconsY + 6.5))
    nib.line(to: NSPoint(x: rightX + 3.5, y: iconsY - 3.0))
    nib.close()
    color(0.99, 0.97, 0.93, 0.94).setFill()
    nib.fill()
    
    let nibSlit = NSBezierPath()
    nibSlit.move(to: NSPoint(x: rightX - 7.2, y: iconsY - 6.2))
    nibSlit.line(to: NSPoint(x: rightX + 1.2, y: iconsY + 2.2))
    color(0.28, 0.20, 0.12, 0.85).setStroke()
    nibSlit.lineWidth = 1.3
    nibSlit.lineCapStyle = .round
    nibSlit.stroke()
    
    color(0.28, 0.20, 0.12, 0.90).setFill()
    NSBezierPath(ovalIn: NSRect(x: rightX + 0.3, y: iconsY + 1.3, width: 2.8, height: 2.8)).fill()
    
    let signatureLine = NSBezierPath()
    signatureLine.move(to: NSPoint(x: rightX - 11.0, y: iconsY - 10.5))
    signatureLine.curve(
        to: NSPoint(x: rightX + 1.5, y: iconsY - 9.8),
        controlPoint1: NSPoint(x: rightX - 6.5, y: iconsY - 12.2),
        controlPoint2: NSPoint(x: rightX - 2.5, y: iconsY - 8.2)
    )
    signatureLine.curve(
        to: NSPoint(x: rightX + 11.5, y: iconsY - 10.2),
        controlPoint1: NSPoint(x: rightX + 5.0, y: iconsY - 11.2),
        controlPoint2: NSPoint(x: rightX + 8.5, y: iconsY - 9.5)
    )
    color(0.84, 0.56, 0.16, 0.98).setStroke()
    signatureLine.lineWidth = 1.8
    signatureLine.lineCapStyle = .round
    signatureLine.stroke()
    
    let arrowY = height - 268
    let arrow = NSBezierPath()
    arrow.move(to: NSPoint(x: 312, y: arrowY))
    arrow.line(to: NSPoint(x: 408, y: arrowY))
    arrow.move(to: NSPoint(x: 398, y: arrowY + 7.5))
    arrow.line(to: NSPoint(x: 408, y: arrowY))
    arrow.line(to: NSPoint(x: 398, y: arrowY - 7.5))
    color(0.28, 0.21, 0.13, 0.58).setStroke()
    arrow.lineWidth = 2.0
    arrow.lineCapStyle = .round
    arrow.lineJoinStyle = .round
    arrow.stroke()
    
    ctx.restoreGState()
}

text("Drag DonQuixote-R into Applications", x: 40, y: 332, w: 640, size: 17,
     weight: .semibold, tint: color(0.22, 0.17, 0.11), alignment: .center)
text("Перетащите DonQuixote-R в папку «Программы»", x: 40, y: 359, w: 640, size: 12,
     tint: color(0.42, 0.34, 0.25), alignment: .center)

color(0.26, 0.20, 0.12, 0.14).setFill()
rect(40, 396, 640, 1).fill()

text("Made by opusiT", x: 40, y: 408, w: 280, size: 10.5,
     tint: color(0.40, 0.33, 0.24), alignment: .left)
text("macOS 15+  ·  " + platform, x: 400, y: 408, w: 280, size: 10.5,
     tint: color(0.40, 0.33, 0.24), alignment: .right, monospaced: true)

NSGraphicsContext.restoreGraphicsState()
try bitmap.representation(using: .tiff, properties: [:])!.write(to: output)

