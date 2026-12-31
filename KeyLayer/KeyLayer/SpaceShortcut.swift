import CoreGraphics
import Foundation

/// 系统「向左 / 右移动一个空间」的默认方向键。修饰键和键码分开判断，
/// 避免把 Ctrl+Shift+方向键等普通编辑操作当作切换桌面。
enum SpaceDirection: CGKeyCode {
    case left = 123
    case right = 124

    private var hotkeyID: String { self == .left ? "79" : "81" }

    /// 只在命中切桌面规则时读取系统偏好。左右两项可以独立改绑或停用。
    var usesSystemShortcut: Bool {
        let entries = CFPreferencesCopyAppValue("AppleSymbolicHotKeys" as CFString,
                                                "com.apple.symbolichotkeys" as CFString)
        return usesDefaultBinding(in: entries as? [String: Any])
    }

    func usesDefaultBinding(in entries: [String: Any]?) -> Bool {
        // 缺少可识别的设置时保留手势路径，避免把方向键发给前台应用。
        guard let entry = entries?[hotkeyID] as? [String: Any],
              (entry["enabled"] as? NSNumber)?.boolValue == true else { return false }
        // macOS 用 enabled = 1 且没有 value 表示使用系统内建绑定。
        guard let value = entry["value"] else { return true }
        guard let binding = value as? [String: Any],
              let params = binding["parameters"] as? [NSNumber], params.count == 3,
              params[1].intValue == Int(rawValue) else { return false }

        // parameters = [字符, 虚拟键码, 标志]。方向键的两个附加标志可能未写入偏好。
        let flags = CGEventFlags(rawValue: params[2].uint64Value)
        return flags.subtracting([.maskNumericPad, .maskSecondaryFn]) == .maskControl
    }

    /// 先生成完整的一对事件，再投递。只发方向键，不能替用户松开正在按住的 Ctrl。
    func makeEvents(marker: Int64) -> (down: CGEvent, up: CGEvent)? {
        guard let source = CGEventSource(stateID: .hidSystemState) else { return nil }
        source.localEventsSuppressionInterval = 0
        guard let down = CGEvent(keyboardEventSource: source, virtualKey: rawValue, keyDown: true),
              let up = CGEvent(keyboardEventSource: source, virtualKey: rawValue, keyDown: false)
        else { return nil }
        for event in [down, up] {
            // 实体方向键自带 numericPad 和 secondaryFn。这两个标志属于事件，
            // 无需用户额外按 Fn，也不能改动规则中的修饰键或鼠标触发签名。
            event.flags = [.maskControl, .maskNumericPad, .maskSecondaryFn]
            event.setIntegerValueField(.eventSourceUserData, value: marker)
        }
        return (down, up)
    }

    /// 返回值表示已投递。桌面边界、连按和动画全部由系统处理，不能按超时补发手势。
    func post(marker: Int64) -> Bool {
        guard let pair = makeEvents(marker: marker) else { return false }
        pair.down.post(tap: .cghidEventTap)
        pair.up.post(tap: .cghidEventTap)
        return true
    }
}

/// 一次读取中取得显示器、桌面顺序和当前桌面，避免多次查询跨过动画结束点。
struct SpaceSnapshot: Equatable {
    let display: String
    let ids: [UInt64]
    let current: UInt64

    func neighbor(_ direction: SpaceDirection) -> UInt64? {
        guard let index = ids.firstIndex(of: current) else { return nil }
        let next = index + (direction == .left ? -1 : 1)
        return ids.indices.contains(next) ? ids[next] : nil
    }

    func sameLayout(as other: SpaceSnapshot) -> Bool {
        display == other.display && ids == other.ids
    }
}

/// 从边缘桌面刚往内切时，系统可能仍按旧位置拒绝回程键。
/// 只有反向且确实还在原边界才暂存。原键不会再次投递。
struct EdgeReversal {
    let id = UUID()
    let direction: SpaceDirection
    let origin: SpaceSnapshot
    let deadline: TimeInterval
    private(set) var count = 1

    init?(previous: SpaceDirection, sentAt: TimeInterval, requested: SpaceDirection,
          origin: SpaceSnapshot) {
        guard previous != requested, origin.neighbor(previous) != nil,
              origin.neighbor(requested) == nil else { return nil }
        direction = requested
        self.origin = origin
        // 超时只取消，不盲发。实际放行时间由桌面变化决定。
        deadline = sentAt + Self.window
    }

    static let window: TimeInterval = 1

    mutating func add(_ request: SpaceDirection) {
        // 等待期间再反向则抵消一步。待发数量不超过这块屏实际能移动的距离。
        count = min(origin.ids.count - 1, max(0, count + (request == direction ? 1 : -1)))
    }

    enum Decision: Equatable { case wait, cancel, send(Int) }

    func decision(at time: TimeInterval, snapshot: SpaceSnapshot?) -> Decision {
        guard count > 0, time < deadline, let snapshot, origin.sameLayout(as: snapshot),
              let i = snapshot.ids.firstIndex(of: snapshot.current) else { return .cancel }
        guard snapshot.current != origin.current else { return .wait }
        let room = direction == .left ? i : snapshot.ids.count - 1 - i
        return .send(min(count, room))
    }
}
