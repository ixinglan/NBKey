// 离线回归。只构造事件和虚拟的桌面快照，不投递事件，不读写用户设置。
// 在仓库根目录执行 README「空间快捷键回归」中的命令。
import CoreGraphics
import Foundation

@main
enum SpaceShortcutTests {
    static func main() {
        checkRules()
        checkBindings()
        checkEvents()
        checkReversals()
        print("通过：默认规则、系统绑定、方向键事件、快速反向与边界保护")
    }

    static func checkRules() {
        let rules = RuleStore.defaultRules()
        precondition(rules.map { $0.trigger.numericSig() } == [256, 257])
        precondition(rules.map { $0.action.spaceDirection } == [.left, .right])
        for modifiers in [Modifiers(), Modifiers(control: true, option: true),
                          Modifiers(control: true, shift: true), Modifiers(control: true, command: true),
                          Modifiers(control: true, function: true)] {
            precondition(!HotkeyAction(modifiers: modifiers, keyCode: 123).isSpaceSwitch)
        }
        precondition(!HotkeyAction(modifiers: Modifiers(control: true), keyCode: 126).isSpaceSwitch)
    }

    static func checkBindings() {
        let left = SpaceDirection.left
        let right = SpaceDirection.right
        let defaults = ["79": ["enabled": true], "81": ["enabled": false]]
        precondition(left.usesDefaultBinding(in: defaults))
        precondition(!right.usesDefaultBinding(in: defaults))
        precondition(!left.usesDefaultBinding(in: nil))
        precondition(!left.usesDefaultBinding(in: [:]))
        func binding(_ params: [Int]) -> [String: Any] {
            ["81": ["enabled": 1, "value": ["parameters": params]] as [String: Any]]
        }
        precondition(right.usesDefaultBinding(in: binding([65535, 124, 0x40000])))
        precondition(right.usesDefaultBinding(in: binding([65535, 124, 0xA40000])))
        precondition(!right.usesDefaultBinding(in: binding([65535, 123, 0x40000])))
        precondition(!right.usesDefaultBinding(in: binding([65535, 124, 0x60000])))
        precondition(!right.usesDefaultBinding(in: binding([65535, 124])))
    }

    static func checkEvents() {
        let marker: Int64 = 0x4E42_4B59
        for direction in [SpaceDirection.left, .right] {
            guard let pair = direction.makeEvents(marker: marker) else { fatalError("创建方向键事件失败") }
            precondition(pair.down.type == .keyDown && pair.up.type == .keyUp)
            for event in [pair.down, pair.up] {
                precondition(event.getIntegerValueField(.keyboardEventKeycode) == Int64(direction.rawValue))
                precondition(event.flags == [.maskControl, .maskNumericPad, .maskSecondaryFn])
                precondition(event.getIntegerValueField(.eventSourceUserData) == marker)
            }
        }
    }

    static func checkReversals() {
        func screen(_ current: UInt64) -> SpaceSnapshot {
            SpaceSnapshot(display: "A", ids: [10, 20, 30], current: current)
        }
        let middle = screen(20)
        let other = SpaceSnapshot(display: "B", ids: middle.ids, current: 20)
        let reordered = SpaceSnapshot(display: "A", ids: [20, 10, 30], current: 20)
        for outbound in [SpaceDirection.left, .right] {
            let back: SpaceDirection = outbound == .left ? .right : .left
            let origin = screen(outbound == .left ? 30 : 10)
            let opposite = screen(outbound == .left ? 10 : 30)
            precondition(origin.neighbor(back) == nil && origin.neighbor(outbound) == 20)
            // 同向连按、中间桌面反向、单桌面均不进入等待。
            for snapshot in [origin, middle, opposite] {
                precondition(EdgeReversal(previous: outbound, sentAt: 0, requested: outbound, origin: snapshot) == nil)
            }
            let single = SpaceSnapshot(display: "A", ids: [10], current: 10)
            for snapshot in [middle, opposite, single] {
                precondition(EdgeReversal(previous: outbound, sentAt: 0, requested: back, origin: snapshot) == nil)
            }
            guard var pending = EdgeReversal(previous: outbound, sentAt: 0, requested: back,
                                             origin: origin) else { fatalError("应保留回程键") }
            precondition(pending.decision(at: 0.12, snapshot: origin) == .wait)
            precondition(pending.decision(at: 0.6, snapshot: middle) == .send(1))
            precondition(pending.decision(at: pending.deadline, snapshot: middle) == .cancel)
            precondition(pending.decision(at: 0.6, snapshot: other) == .cancel)
            precondition(pending.decision(at: 0.6, snapshot: reordered) == .cancel)
            precondition(pending.decision(at: 0.6, snapshot: nil) == .cancel)
            pending.add(back)
            precondition(pending.decision(at: 0.6, snapshot: middle) == .send(1))
            precondition(pending.decision(at: 0.6, snapshot: opposite) == .send(2))
            pending.add(outbound)
            pending.add(outbound)
            precondition(pending.decision(at: 0.6, snapshot: middle) == .cancel)
        }
    }
}
