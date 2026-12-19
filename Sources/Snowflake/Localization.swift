import Foundation

enum AppLanguage: String, CaseIterable, Identifiable {
    case zhHant = "zh-Hant"
    case ja = "ja"
    case en = "en"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .zhHant: return "繁中"
        case .ja: return "日本語"
        case .en: return "EN"
        }
    }

    static var systemDefault: AppLanguage {
        for preferred in Locale.preferredLanguages {
            let lower = preferred.lowercased()
            if lower.hasPrefix("ja") {
                return .ja
            }
            if lower.hasPrefix("zh") {
                return .zhHant
            }
            if lower.hasPrefix("en") {
                return .en
            }
        }
        return .en
    }
}

struct L10n {
    let language: AppLanguage

    var appTitle: String {
        switch language {
        case .zhHant: return "桌面雪景"
        case .ja: return "デスクトップの雪"
        case .en: return "Desktop Snow"
        }
    }

    var snowDensity: String {
        switch language {
        case .zhHant: return "雪量"
        case .ja: return "雪の量"
        case .en: return "Snow Density"
        }
    }

    var windTitle: String {
        switch language {
        case .zhHant: return "風向與風力"
        case .ja: return "風向きと風力"
        case .en: return "Wind"
        }
    }

    func windLabel(value: Double) -> String {
        if abs(value) < 0.08 {
            switch language {
            case .zhHant: return "無風"
            case .ja: return "無風"
            case .en: return "Calm"
            }
        } else if value > 0 {
            switch language {
            case .zhHant: return String(format: "向右 %.1f", value)
            case .ja: return String(format: "右向き %.1f", value)
            case .en: return String(format: "Right %.1f", value)
            }
        } else {
            switch language {
            case .zhHant: return String(format: "向左 %.1f", abs(value))
            case .ja: return String(format: "左向き %.1f", abs(value))
            case .en: return String(format: "Left %.1f", abs(value))
            }
        }
    }

    var bottomSnowAccumulation: String {
        switch language {
        case .zhHant: return "螢幕底部積雪"
        case .ja: return "画面下部の積雪"
        case .en: return "Bottom Snow Drift"
        }
    }

    var mouseInteraction: String {
        switch language {
        case .zhHant: return "滑鼠吹雪互動"
        case .ja: return "マウスで雪を吹く"
        case .en: return "Mouse Wind Gust"
        }
    }

    var desktopPets: String {
        switch language {
        case .zhHant: return "Chiikawa 桌寵"
        case .ja: return "ちいかわデスクトップ"
        case .en: return "Chiikawa Desktop Pets"
        }
    }

    var mousePetInteraction: String {
        switch language {
        case .zhHant: return "滑鼠摸摸頭互動"
        case .ja: return "なでなで・視線追尾"
        case .en: return "Head-Pat & Look"
        }
    }

    var petOutfitLabel: String {
        switch language {
        case .zhHant: return "桌寵造型"
        case .ja: return "衣装"
        case .en: return "Pet Outfit"
        }
    }

    var petCastLabel: String {
        switch language {
        case .zhHant: return "出場角色"
        case .ja: return "登場キャラ"
        case .en: return "Characters"
        }
    }

    var selectAll: String {
        switch language {
        case .zhHant: return "全選"
        case .ja: return "全員"
        case .en: return "All"
        }
    }

    var selectDefaultThree: String {
        switch language {
        case .zhHant: return "預設三人"
        case .ja: return "初期3人"
        case .en: return "Default 3"
        }
    }

    func petName(_ kind: PetKind) -> String {
        switch kind {
        case .chiikawa:
            switch language {
            case .zhHant: return "吉伊卡哇"
            case .ja: return "ちいかわ"
            case .en: return "Chiikawa"
            }
        case .hachiware:
            switch language {
            case .zhHant: return "小八"
            case .ja: return "ハチワレ"
            case .en: return "Hachiware"
            }
        case .usagi:
            switch language {
            case .zhHant: return "烏薩奇"
            case .ja: return "うさぎ"
            case .en: return "Usagi"
            }
        case .momonga:
            switch language {
            case .zhHant: return "小桃"
            case .ja: return "モモンガ"
            case .en: return "Momonga"
            }
        case .shisa:
            switch language {
            case .zhHant: return "獅薩"
            case .ja: return "シーサー"
            case .en: return "Shisa"
            }
        case .rakko:
            switch language {
            case .zhHant: return "海獺"
            case .ja: return "ラッコ"
            case .en: return "Rakko"
            }
        case .kurimanju:
            switch language {
            case .zhHant: return "栗子饅頭"
            case .ja: return "くりまんじゅう"
            case .en: return "Kurimanju"
            }
        case .furuhonya:
            switch language {
            case .zhHant: return "古本屋"
            case .ja: return "古本屋"
            case .en: return "Furuhonya"
            }
        case .anoko:
            switch language {
            case .zhHant: return "那個孩子"
            case .ja: return "あの子"
            case .en: return "Anoko"
            }
        case .dekatsuyo:
            switch language {
            case .zhHant: return "大強"
            case .ja: return "でかつよ"
            case .en: return "Dekatsuyo"
            }
        case .siren:
            switch language {
            case .zhHant: return "海妖"
            case .ja: return "セイレーン"
            case .en: return "Siren"
            }
        }
    }

    func petOutfitName(_ outfit: PetOutfit) -> String {
        switch outfit {
        case .classic:
            switch language {
            case .zhHant: return "經典版"
            case .ja: return "通常"
            case .en: return "Classic"
            }
        case .santa:
            switch language {
            case .zhHant: return "聖誕帽版"
            case .ja: return "サンタ帽"
            case .en: return "Santa Hat"
            }
        }
    }

    var cornerTree: String {
        switch language {
        case .zhHant: return "角落聖誕樹"
        case .ja: return "クリスマスツリー"
        case .en: return "Christmas Tree"
        }
    }

    func treeStyleLabel(_ style: TreeStyle) -> String {
        switch style {
        case .off:
            switch language {
            case .zhHant: return "關閉"
            case .ja: return "オフ"
            case .en: return "Off"
            }
        case .minecraft:
            switch language {
            case .zhHant: return "3D MC樹"
            case .ja: return "3D MC"
            case .en: return "3D MC"
            }
        case .chiikawa:
            switch language {
            case .zhHant: return "Chiikawa"
            case .ja: return "ちいかわ"
            case .en: return "Chiikawa"
            }
        }
    }

    var languageLabel: String {
        switch language {
        case .zhHant: return "語言"
        case .ja: return "言語"
        case .en: return "Language"
        }
    }

    var clearSnow: String {
        switch language {
        case .zhHant: return "清除積雪"
        case .ja: return "雪をクリア"
        case .en: return "Clear Snow"
        }
    }

    var reset: String {
        switch language {
        case .zhHant: return "重設"
        case .ja: return "リセット"
        case .en: return "Reset"
        }
    }

    var quit: String {
        switch language {
        case .zhHant: return "退出"
        case .ja: return "終了"
        case .en: return "Quit"
        }
    }
}
