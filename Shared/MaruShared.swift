import ActivityKit
import Foundation

struct MaruAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var imageName: String
        var message: String
        var endsAt: Date
    }
    var startedAt: Date
}

enum MaruMood {
    static func current(at date: Date = Date()) -> (imageName: String, message: String) {
        let hour = Calendar.current.component(.hour, from: date)
        switch hour {
        case 5..<11:
            return ("maru-book", "おはよう。今日もいこか")
        case 11..<17:
            return ("maru-study", "昼やね。ぼちぼちいこ")
        case 17..<22:
            return ("maru-kotatsu", "おつかれ。ぬくぬくしよ")
        default:
            return ("maru-sleep", "夜やで。無理せんときや")
        }
    }
}
