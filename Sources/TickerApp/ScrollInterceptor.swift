import ApplicationServices
import Foundation

struct ScrollEventContext {
    let pixelDeltaY: Double
    let isMomentum: Bool
}

final class ScrollInterceptor {
    typealias EventHandler = (ScrollEventContext) -> Void

    private let eventHandler: EventHandler
    private let stateHandler: ((CGEventType) -> Void)?
    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?

    init(eventHandler: @escaping EventHandler, stateHandler: ((CGEventType) -> Void)? = nil) {
        self.eventHandler = eventHandler
        self.stateHandler = stateHandler
    }

    deinit {
        stop()
    }

    func start() {
        guard eventTap == nil else { return }

        let mask = (1 << CGEventType.scrollWheel.rawValue)

        let callback: CGEventTapCallBack = { _, type, event, userInfo in
            if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
                guard let userInfo else {
                    return Unmanaged.passUnretained(event)
                }

                let interceptor = Unmanaged<ScrollInterceptor>.fromOpaque(userInfo).takeUnretainedValue()
                interceptor.handleTapState(type: type)
                interceptor.reenableTapIfPossible()
                return Unmanaged.passUnretained(event)
            }

            guard type == .scrollWheel else {
                return Unmanaged.passUnretained(event)
            }

            guard let userInfo else {
                return Unmanaged.passUnretained(event)
            }

            let interceptor = Unmanaged<ScrollInterceptor>.fromOpaque(userInfo).takeUnretainedValue()
            interceptor.handle(event: event)

            return Unmanaged.passUnretained(event)
        }

        guard let tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .listenOnly,
            eventsOfInterest: CGEventMask(mask),
            callback: callback,
            userInfo: UnsafeMutableRawPointer(Unmanaged.passUnretained(self).toOpaque())
        ) else {
            return
        }

        eventTap = tap
        runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)

        if let runLoopSource {
            CFRunLoopAddSource(CFRunLoopGetMain(), runLoopSource, .commonModes)
            CGEvent.tapEnable(tap: tap, enable: true)
        }
    }

    func stop() {
        if let eventTap {
            CGEvent.tapEnable(tap: eventTap, enable: false)
        }

        if let runLoopSource {
            CFRunLoopRemoveSource(CFRunLoopGetMain(), runLoopSource, .commonModes)
        }

        eventTap = nil
        runLoopSource = nil
    }

    private func handle(event: CGEvent) {
        let pointDeltaY = event.getDoubleValueField(.scrollWheelEventPointDeltaAxis1)
        let pixelDeltaY = pointDeltaY != 0 ? pointDeltaY : event.getDoubleValueField(.scrollWheelEventDeltaAxis1)
        if pixelDeltaY == 0 {
            return
        }

        let momentumPhaseRaw = Int64(event.getIntegerValueField(.scrollWheelEventMomentumPhase))
        let isMomentum = momentumPhaseRaw != 0

        eventHandler(
            ScrollEventContext(
                pixelDeltaY: pixelDeltaY,
                isMomentum: isMomentum
            )
        )
    }

    private func handleTapState(type: CGEventType) {
        stateHandler?(type)
    }

    private func reenableTapIfPossible() {
        guard let eventTap else { return }
        CGEvent.tapEnable(tap: eventTap, enable: true)
    }
}
