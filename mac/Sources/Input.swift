// 触发：五指旋钮（私有 MultitouchSupport 读触点）+ 物理按下触控板 + 右侧修饰键按住说话
import AppKit
import Foundation

final class Knob {
    static let shared = Knob()

    private let lock = NSLock()
    private var lastAngles: [Int32: Double] = [:]
    private var inSession = false
    private var lastFrame: CFAbsoluteTime = 0
    private var swallowing = false
    private var cumulative: Double = 0
    private var startSlot = 0
    private var currentSlot = 0
    private var frozen = false          // 按下录音后不再换档

    typealias CreateList = @convention(c) () -> Unmanaged<CFArray>?
    typealias Register = @convention(c) (MTDeviceRef?, MTContactCallback?) -> Void
    typealias Start = @convention(c) (MTDeviceRef?, Int32) -> Void

    @discardableResult
    func start() -> Int {
        guard let h = dlopen("/System/Library/PrivateFrameworks/MultitouchSupport.framework/MultitouchSupport", RTLD_NOW),
              let pList = dlsym(h, "MTDeviceCreateList"),
              let pReg = dlsym(h, "MTRegisterContactFrameCallback"),
              let pStart = dlsym(h, "MTDeviceStart") else { return 0 }
        let createList = unsafeBitCast(pList, to: CreateList.self)
        let register = unsafeBitCast(pReg, to: Register.self)
        let startDev = unsafeBitCast(pStart, to: Start.self)
        guard let arr = createList()?.takeUnretainedValue() else { return 0 }
        let n = CFArrayGetCount(arr)
        for i in 0..<n {
            let dev = CFArrayGetValueAtIndex(arr, i)
            register(UnsafeMutableRawPointer(mutating: dev), knobCallback)
            startDev(UnsafeMutableRawPointer(mutating: dev), 0)
        }
        return n
    }

    // 触点回调线程
    func handle(_ touches: UnsafePointer<MTTouch>?, _ count: Int) {
        var pts: [(id: Int32, x: Double, y: Double)] = []
        if let t = touches {
            for i in 0..<count where t[i].state >= 3 && t[i].state <= 5 {
                pts.append((t[i].identifier, Double(t[i].normalized.pos.x) * 1.6, Double(t[i].normalized.pos.y)))
            }
        }
        lock.lock()
        lastFrame = CFAbsoluteTimeGetCurrent()

        if pts.isEmpty {
            let was = inSession
            inSession = false; frozen = false
            lastAngles.removeAll()
            lock.unlock()
            if was { DispatchQueue.main.async { Engine.shared.gestureEnded() } }
            return
        }
        guard pts.count == 5 else { lastAngles.removeAll(); lock.unlock(); return }

        if !inSession {
            Log.w("五指放下")
            inSession = true
            cumulative = 0
            startSlot = Store.shared.slot
            currentSlot = startSlot
            lock.unlock()
            DispatchQueue.main.async { Engine.shared.gestureBegan() }
            lock.lock()
        }

        let cx = pts.map(\.x).reduce(0, +) / 5
        let cy = pts.map(\.y).reduce(0, +) / 5
        var angles: [Int32: Double] = [:]
        var sum = 0.0, matched = 0
        for p in pts {
            let a = atan2(p.y - cy, p.x - cx)
            angles[p.id] = a
            if let prev = lastAngles[p.id] {
                var d = a - prev
                if d > .pi { d -= 2 * .pi } else if d < -.pi { d += 2 * .pi }
                sum += d; matched += 1
            }
        }
        lastAngles = angles
        guard matched == 5, !frozen else { lock.unlock(); return }
        let deg = -(sum / 5) * 180 / .pi      // 顺时针为正
        if abs(deg) < 0.05 { lock.unlock(); return }
        cumulative += deg

        let per = Store.shared.degreesPerSlot
        var slot = startSlot + Int((cumulative / per).rounded())
        slot = min(max(slot, 0), Store.slotCount - 1)
        // 撞到两端时把累计角度夹住，反向转马上就能回来
        let lo = Double(0 - startSlot) * per - per * 0.49
        let hi = Double(Store.slotCount - 1 - startSlot) * per + per * 0.49
        cumulative = min(max(cumulative, lo), hi)
        let changed = slot != currentSlot
        currentSlot = slot
        lock.unlock()
        if changed { DispatchQueue.main.async { Engine.shared.setSlot(slot) } }
    }

    func freeze(_ f: Bool) { lock.lock(); frozen = f; lock.unlock() }

    var fingersDown: Bool {
        lock.lock(); defer { lock.unlock() }
        return inSession && CFAbsoluteTimeGetCurrent() - lastFrame < 0.3
    }

    /// 事件 tap 用：五指在板上时吞掉点按 / 拖动 / 移动
    func shouldSwallow(_ isDown: Bool, _ isUp: Bool) -> Bool {
        lock.lock(); defer { lock.unlock() }
        let live = inSession && CFAbsoluteTimeGetCurrent() - lastFrame < 0.3
        if isDown { swallowing = live; return live }
        if isUp { let s = swallowing; swallowing = false; return s || live }
        return live || swallowing
    }
}

private let knobCallback: MTContactCallback = { _, touches, num, _, _ in
    Knob.shared.handle(touches, Int(num))
    return 0
}

// MARK: - 事件 tap：触控板按下 + 快捷键

final class InputTap {
    static let shared = InputTap()
    fileprivate var tap: CFMachPort?
    fileprivate var hotkeyDown = false
    fileprivate var gesturePress = false
    fileprivate var rightCmd = false

    var active: Bool { tap != nil }

    private(set) var keyboard = false
    private var loggedFail = false

    @discardableResult
    func install() -> Bool {
        if tap != nil { return true }
        guard AXIsProcessTrusted() else {
            if !loggedFail { Log.w("辅助功能未授权，暂不能接管按下"); loggedFail = true }
            return false
        }
        let mouse: [CGEventType] = [.leftMouseDown, .leftMouseUp, .leftMouseDragged,
                                    .rightMouseDown, .rightMouseUp, .rightMouseDragged,
                                    .otherMouseDown, .otherMouseUp, .mouseMoved]
        func mask(_ ts: [CGEventType]) -> CGEventMask { ts.reduce(0) { $0 | (CGEventMask(1) << $1.rawValue) } }
        var t = CGEvent.tapCreate(tap: .cgSessionEventTap, place: .headInsertEventTap, options: .defaultTap,
                                  eventsOfInterest: mask(mouse + [.flagsChanged, .keyDown]),
                                  callback: tapCallback, userInfo: nil)
        keyboard = t != nil
        if t == nil {
            // 键盘事件可能还要「输入监控」权限：先只接管鼠标，保证五指按下能用
            _ = CGRequestListenEventAccess()
            t = CGEvent.tapCreate(tap: .cgSessionEventTap, place: .headInsertEventTap, options: .defaultTap,
                                  eventsOfInterest: mask(mouse), callback: tapCallback, userInfo: nil)
        }
        guard let t else { Log.w("事件 tap 创建失败"); return false }
        Log.w("事件 tap 已启用，键盘快捷键：\(keyboard ? "可用" : "需要输入监控权限")")
        tap = t
        CFRunLoopAddSource(CFRunLoopGetMain(), CFMachPortCreateRunLoopSource(nil, t, 0), .commonModes)
        CGEvent.tapEnable(tap: t, enable: true)
        return true
    }
}

private let tapCallback: CGEventTapCallBack = { _, type, event, _ in
    let me = InputTap.shared
    if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
        if let t = me.tap { CGEvent.tapEnable(tap: t, enable: true) }
        return Unmanaged.passUnretained(event)
    }
    // 我们自己模拟的 ⌘C / ⌘V 不处理
    if event.getIntegerValueField(.eventSourceUserData) == 0x45564149 { return Unmanaged.passUnretained(event) }

    switch type {
    case .flagsChanged:
        if event.getIntegerValueField(.keyboardEventKeycode) == 54 { me.rightCmd = event.flags.contains(.maskCommand) }
        guard let code = Store.shared.hotkey.keyCode,
              event.getIntegerValueField(.keyboardEventKeycode) == code else { break }
        let flag: CGEventFlags = code == 54 ? .maskCommand : .maskAlternate
        let down = event.flags.contains(flag)
        if down && !me.hotkeyDown {
            me.hotkeyDown = true
            Engine.shared.pressBegan(.hotkey)
        } else if !down && me.hotkeyDown {
            me.hotkeyDown = false
            Engine.shared.pressEnded(.hotkey)
        }
    case .keyDown:
        let code = event.getIntegerValueField(.keyboardEventKeycode)
        // 按住快捷键时又按了别的键：那是组合键，不是要说话
        if me.hotkeyDown { me.hotkeyDown = false; Engine.shared.cancel(.hotkey) }
        // 右 ⌘ + ↑ / ↓：在 AI 给过的几版之间切换
        if me.rightCmd && (code == 126 || code == 125) && Versions.shared.frontmostMatches {
            let dir = code == 126 ? -1 : 1
            DispatchQueue.global(qos: .userInitiated).async { Versions.shared.step(dir) }
            return nil
        }
        // 回车 = 发出去了，这个输入框的版本历史清空
        if (code == 36 || code == 76) && event.flags.intersection([.maskShift, .maskCommand, .maskAlternate, .maskControl]).isEmpty {
            DispatchQueue.main.async { Versions.shared.resetIfFrontmost() }
        }
    default:
        let isDown = [.leftMouseDown, .rightMouseDown, .otherMouseDown].contains(type)
        let isUp = [.leftMouseUp, .rightMouseUp, .otherMouseUp].contains(type)
        if me.hotkeyDown && isDown { me.hotkeyDown = false; Engine.shared.cancel(.hotkey) }
        let swallow = Knob.shared.shouldSwallow(isDown, isUp)
        if isDown { Log.w("鼠标按下，五指在板上=\(swallow)") }
        if isDown && swallow && type == .leftMouseDown {
            me.gesturePress = true
            Engine.shared.pressBegan(.gesture)
        } else if isUp && me.gesturePress {
            me.gesturePress = false
            Engine.shared.pressEnded(.gesture)
        }
        return swallow ? nil : Unmanaged.passUnretained(event)
    }
    return Unmanaged.passUnretained(event)
}
