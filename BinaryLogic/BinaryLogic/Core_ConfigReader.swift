import Foundation
import CoreGraphics

struct Core_ConfigReader {
    private let values: [String: Any]

    init(bundle: Bundle = .main) {
        values = Core_ConfigReader.valuesLoaded(bundle: bundle)
    }

    static subscript(key: String) -> Any? {
        Core_ConfigReader().value(for: key)
    }

    func value(for key: String) -> Any? {
        key.split(separator: ".").reduce(Optional(values)) { partial, keyPart in
            partial?[String(keyPart)] as? [String: Any]
        } ?? valueLeaf(for: key)
    }

    func string(for key: String) -> String {
        valueLeaf(for: key) as? String ?? String()
    }

    func int(for key: String) -> Int {
        if let number = valueLeaf(for: key) as? NSNumber { return number.intValue }
        return Int(string(for: key)) ?? Int()
    }

    func double(for key: String) -> Double {
        if let number = valueLeaf(for: key) as? NSNumber { return number.doubleValue }
        return Double(string(for: key)) ?? Double()
    }

    func bool(for key: String) -> Bool {
        if let number = valueLeaf(for: key) as? NSNumber { return number.boolValue }
        return Bool(string(for: key)) ?? false
    }

    func cgFloat(for key: String) -> CGFloat {
        CGFloat(double(for: key))
    }

    func stringList(for key: String) -> [String] {
        valueLeaf(for: key) as? [String] ?? []
    }

    private func valueLeaf(for key: String) -> Any? {
        var current: Any? = values
        key.split(separator: ".").forEach { part in
            current = (current as? [String: Any])?[String(part)]
        }
        return current
    }

    private static func valuesLoaded(bundle: Bundle) -> [String: Any] {
        guard let url = bundle.url(forResource: "GameSettings", withExtension: "plist"),
              let data = try? Data(contentsOf: url),
              let plist = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil),
              let dict = plist as? [String: Any] else {
            return [:]
        }
        return dict
    }
}
