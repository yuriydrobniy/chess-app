// Compares two window pictures: compare-images <expected.png> <actual.png>
//
// Both pictures are divided into cells of 8 x 8 pixels (4 x 4 points) and the
// average colours of the cells are compared. Tiny differences in text drawing
// are ignored. A missing mark, piece or button is found.
//
// Exit code: 0 = same, 1 = different, 2 = cannot compare.

import CoreGraphics
import Foundation
import ImageIO

let width = 2000
let height = 1440
let cell = 8
let colourTolerance = 24  // per channel, 0...255
let maxBadCells = 12      // of 45 000 cells

func stop(_ message: String) -> Never {
    print(message)
    exit(2)
}

/// Average red, green and blue of every cell, row by row from the top.
func averages(of path: String) -> [Int] {
    let url = URL(fileURLWithPath: path)
    guard let source = CGImageSourceCreateWithURL(url as CFURL, nil),
          let image = CGImageSourceCreateImageAtIndex(source, 0, nil)
    else { stop("cannot read \(path)") }

    guard image.width == width, image.height == height
    else { stop("\(path) is \(image.width) x \(image.height), not \(width) x \(height)") }

    guard let space = CGColorSpace(name: CGColorSpace.sRGB),
          let context = CGContext(
              data: nil, width: width, height: height,
              bitsPerComponent: 8, bytesPerRow: width * 4, space: space,
              bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
    else { stop("cannot create a drawing context") }

    context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
    guard let data = context.data else { stop("cannot read the pixels of \(path)") }
    let pixels = data.bindMemory(to: UInt8.self, capacity: width * height * 4)

    let columns = width / cell
    var sums = [Int](repeating: 0, count: columns * (height / cell) * 3)
    for y in 0..<height {
        for x in 0..<width {
            let pixel = (y * width + x) * 4
            let target = ((y / cell) * columns + x / cell) * 3
            for channel in 0..<3 {
                sums[target + channel] += Int(pixels[pixel + channel])
            }
        }
    }
    return sums.map { $0 / (cell * cell) }
}

guard CommandLine.arguments.count == 3 else {
    stop("usage: compare-images <expected.png> <actual.png>")
}

let expected = averages(of: CommandLine.arguments[1])
let actual = averages(of: CommandLine.arguments[2])

var badCells = 0
var firstBad: (x: Int, y: Int)?
for index in 0..<(expected.count / 3) {
    let different = (0..<3).contains { channel in
        abs(expected[index * 3 + channel] - actual[index * 3 + channel]) > colourTolerance
    }
    if different {
        badCells += 1
        if firstBad == nil {
            let columns = width / cell
            firstBad = (index % columns * cell / 2, index / columns * cell / 2)
        }
    }
}

if badCells <= maxBadCells {
    print("\(badCells) different cells, allowed \(maxBadCells)")
    exit(0)
}
print("\(badCells) different cells, allowed \(maxBadCells); first at x \(firstBad!.x), y \(firstBad!.y) points")
exit(1)
