import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

let dimension = 1024
let colorSpace = CGColorSpace(name: CGColorSpace.sRGB)!
let bitmapInfo = CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue)
guard let context = CGContext(
    data: nil,
    width: dimension,
    height: dimension,
    bitsPerComponent: 8,
    bytesPerRow: dimension * 4,
    space: colorSpace,
    bitmapInfo: bitmapInfo.rawValue
) else {
    fputs("Could not create bitmap\n", stderr)
    exit(1)
}

func color(_ red: CGFloat, _ green: CGFloat, _ blue: CGFloat, _ alpha: CGFloat = 1) -> CGColor {
    CGColor(colorSpace: colorSpace, components: [red, green, blue, alpha])!
}

// CoreGraphics origin is bottom-left. The icon is vertically symmetric enough
// that the arc is specified in that space: 0° is east, positive is counter-clockwise.
let canvas = CGRect(x: 0, y: 0, width: dimension, height: dimension)
context.setFillColor(color(0.055, 0.090, 0.149))
context.fill(canvas)

let background = CGGradient(
    colorsSpace: colorSpace,
    colors: [
        color(0.067, 0.102, 0.165),
        color(0.043, 0.196, 0.165),
        color(0.020, 0.122, 0.098)
    ] as CFArray,
    locations: [0, 0.58, 1]
)!
context.drawLinearGradient(
    background,
    start: CGPoint(x: 0, y: CGFloat(dimension)),
    end: CGPoint(x: CGFloat(dimension), y: 0),
    options: []
)

let glow = CGGradient(
    colorsSpace: colorSpace,
    colors: [color(0.12, 0.55, 0.42, 0.55), color(0.12, 0.55, 0.42, 0)] as CFArray,
    locations: [0, 1]
)!
context.drawRadialGradient(
    glow,
    startCenter: CGPoint(x: 512, y: 512),
    startRadius: 20,
    endCenter: CGPoint(x: 512, y: 512),
    endRadius: 560,
    options: []
)

context.setFillColor(color(0.071, 0.145, 0.125))
context.fillEllipse(in: CGRect(x: 512 - 292, y: 512 - 292, width: 584, height: 584))

let center = CGPoint(x: 512, y: 512)
let radius: CGFloat = 348
context.setLineWidth(64)
context.setStrokeColor(color(1, 1, 1, 0.16))
context.strokeEllipse(in: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2))

let emerald = color(0.239, 0.910, 0.627)
context.saveGState()
context.setShadow(offset: .zero, blur: 28, color: color(0.18, 0.85, 0.55, 0.55))
context.setLineWidth(70)
context.setLineCap(.round)
context.setStrokeColor(emerald)
context.beginPath()
context.addArc(
    center: center,
    radius: radius,
    startAngle: .pi / 2,
    endAngle: .pi / 2 - (2 * .pi * 0.78),
    clockwise: true
)
context.strokePath()
context.restoreGState()

func capsule(x: CGFloat, baseline: CGFloat, width: CGFloat, height: CGFloat) {
    let rect = CGRect(x: x, y: baseline, width: width, height: height)
    let path = CGPath(roundedRect: rect, cornerWidth: width / 2, cornerHeight: width / 2, transform: nil)
    context.addPath(path)
    context.setFillColor(color(1, 1, 1))
    context.fillPath()
}

let barWidth: CGFloat = 92
let gap: CGFloat = 22
let group = barWidth * 2 + gap
let originX = 512 - group / 2
let baseline: CGFloat = 368
capsule(x: originX, baseline: baseline, width: barWidth, height: 320)
capsule(x: originX + barWidth + gap, baseline: baseline, width: barWidth, height: 176)

guard let image = context.makeImage() else {
    fputs("Could not render icon\n", stderr)
    exit(1)
}

let output = URL(fileURLWithPath: CommandLine.arguments.count > 1
    ? CommandLine.arguments[1]
    : "LeanRatio/Assets.xcassets/AppIcon.appiconset/AppIcon.png")
guard let destination = CGImageDestinationCreateWithURL(output as CFURL, UTType.png.identifier as CFString, 1, nil) else {
    fputs("Could not create PNG destination\n", stderr)
    exit(1)
}
CGImageDestinationAddImage(destination, image, nil)
guard CGImageDestinationFinalize(destination) else {
    fputs("Could not write PNG\n", stderr)
    exit(1)
}
print(output.path)
