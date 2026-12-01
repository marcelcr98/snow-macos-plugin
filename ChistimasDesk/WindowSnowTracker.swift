
import AppKit
import SwiftUI

@MainActor
final class WindowSnowTracker: ObservableObject {

    @Published private(set) var snowSegments: [CGRect] = []

    private let displayID: CGDirectDisplayID
    private var timer: Timer?

    init(displayID: CGDirectDisplayID) {
        self.displayID = displayID
    }

    func start() {
        refresh()

        timer?.invalidate()
        timer = Timer.scheduledTimer(
            withTimeInterval: 0.08,
            repeats: true
        ) { [weak self] _ in
            Task { @MainActor in
                self?.refresh()
            }
        }
    }

    func stop() {
        timer?.invalidate()
        timer = nil
        snowSegments = []
    }

    private func refresh() {

        let display = CGDisplayBounds(displayID)

        guard display.width > 0,
              display.height > 0,
              let rows = CGWindowListCopyWindowInfo(
                [.optionOnScreenOnly, .excludeDesktopElements],
                kCGNullWindowID
              ) as? [[String: Any]] else {
            snowSegments = []
            return
        }

        let ownPID = ProcessInfo.processInfo.processIdentifier

        // CGWindowList provides windows in front-to-back order.
        var visibleWindows: [CGRect] = []

        for row in rows {

            if let pid = row[kCGWindowOwnerPID as String] as? NSNumber,
               pid.int32Value == ownPID {
                continue
            }

            let layer = (row[kCGWindowLayer as String] as? NSNumber)?.intValue ?? 0

            guard layer <= 10,
                  let dictionary = row[kCGWindowBounds as String] as? NSDictionary,
                  let bounds = CGRect(dictionaryRepresentation: dictionary),
                  bounds.width >= 150,
                  bounds.height >= 90 else {
                continue
            }

            let visible = bounds.intersection(display)

            guard !visible.isNull,
                  visible.width >= 100,
                  visible.height >= 30 else {
                continue
            }

            let localRect = CGRect(
                x: visible.minX - display.minX,
                y: visible.minY - display.minY,
                width: visible.width,
                height: visible.height
            )

            visibleWindows.append(localRect)
        }

        // Calculate which parts of each snow edge are actually visible.
        var newSegments: [CGRect] = []

        for index in visibleWindows.indices {

            let current = visibleWindows[index]

            let snowBand = CGRect(
                x: current.minX,
                y: current.minY,
                width: current.width,
                height: 14
            )

            var intervals: [(CGFloat, CGFloat)] = [
                (current.minX, current.maxX)
            ]

            // All previous windows are above this window.
            for higher in visibleWindows.prefix(index) {

                guard higher.intersects(snowBand) else {
                    continue
                }

                let cutStart = max(higher.minX, current.minX)
                let cutEnd = min(higher.maxX, current.maxX)

                var remaining: [(CGFloat, CGFloat)] = []

                for interval in intervals {

                    let start = interval.0
                    let end = interval.1

                    if cutEnd <= start || cutStart >= end {
                        remaining.append(interval)
                        continue
                    }

                    if cutStart > start {
                        remaining.append((start, cutStart))
                    }

                    if cutEnd < end {
                        remaining.append((cutEnd, end))
                    }
                }

                intervals = remaining
            }

            // Only draw snow on unobstructed sections.
            for interval in intervals {

                let width = interval.1 - interval.0

                guard width >= 12 else {
                    continue
                }

                newSegments.append(
                    CGRect(
                        x: interval.0,
                        y: current.minY,
                        width: width,
                        height: 14
                    )
                )
            }
        }

        if snowSegments != newSegments {
            snowSegments = newSegments
        }
    }
}

