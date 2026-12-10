import Foundation

struct PhoneFilter {
    static let suiteName = "group.com.jixi.callblocker"
    static let keyRules = "blocked_rules"
    static let keyEnabled = "blocking_enabled"

    static var sharedDefaults: UserDefaults {
        UserDefaults(suiteName: suiteName) ?? .standard
    }

    static func isBlockingEnabled() -> Bool {
        if sharedDefaults.object(forKey: keyEnabled) == nil {
            return true
        }
        return sharedDefaults.bool(forKey: keyEnabled)
    }

    static func setBlockingEnabled(_ enabled: Bool) {
        sharedDefaults.set(enabled, forKey: keyEnabled)
    }

    static func normalizeToInt64(_ raw: String) -> Int64? {
        let digits = raw.filter { $0.isNumber }
        guard digits.count >= 3 else { return nil }

        let formatted: String
        if digits.hasPrefix("0") {
            formatted = "84" + digits.dropFirst()
        } else if digits.hasPrefix("84") {
            formatted = digits
        } else {
            formatted = "84" + digits
        }
        return Int64(formatted)
    }

    static func getRules() -> [Int64] {
        if !isBlockingEnabled() {
            return []
        }
        return getRawRules()
    }

    static func getRawRules() -> [Int64] {
        let saved = sharedDefaults.array(forKey: keyRules) as? [Int64] ?? []
        return saved.sorted()
    }

    static func addRule(_ raw: String) -> Bool {
        guard let number = normalizeToInt64(raw) else { return false }
        var current = Set(getRawRules())
        current.insert(number)
        sharedDefaults.set(Array(current).sorted(), forKey: keyRules)
        return true
    }

    static func removeRule(_ number: Int64) {
        var current = Set(getRawRules())
        current.remove(number)
        sharedDefaults.set(Array(current).sorted(), forKey: keyRules)
    }
}