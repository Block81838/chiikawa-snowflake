import Foundation
import SwiftUI

enum TreeStyle: String, CaseIterable, Identifiable {
    case off = "off"
    case minecraft = "minecraft"
    case chiikawa = "chiikawa"

    var id: String { rawValue }
}

enum PetOutfit: String, CaseIterable, Identifiable {
    case classic = "classic"
    case santa = "santa"

    var id: String { rawValue }
}

@MainActor
final class AppSettings: ObservableObject {
    @AppStorage("isSnowing") var isSnowing: Bool = true
    @AppStorage("density") var density: Double = 140
    @AppStorage("wind") var wind: Double = 0.2
    @AppStorage("accumulateAtBottom") var accumulateOnDock: Bool = false
    @AppStorage("mouseInteraction") var mouseInteraction: Bool = true
    @AppStorage("showPets") var showPets: Bool = true
    @AppStorage("mousePetInteraction") var mousePetInteraction: Bool = true
    @AppStorage("petOutfit") var petOutfitRaw: String = PetOutfit.santa.rawValue
    @AppStorage("enabledPets") var enabledPetsRaw: String = "chiikawa,hachiware,usagi"

    var enabledPets: Set<PetKind> {
        get {
            let parsed = enabledPetsRaw
                .split(separator: ",")
                .compactMap { PetKind(rawValue: String($0)) }
            return Set(parsed)
        }
        set {
            let ordered = PetKind.allCases
                .filter { newValue.contains($0) }
                .map(\.rawValue)
                .joined(separator: ",")
            enabledPetsRaw = ordered
        }
    }

    func isPetEnabled(_ kind: PetKind) -> Bool {
        enabledPets.contains(kind)
    }

    func togglePet(_ kind: PetKind) {
        var current = enabledPets
        if current.contains(kind) {
            current.remove(kind)
        } else {
            current.insert(kind)
        }
        enabledPets = current
    }

    func selectAllPets() {
        enabledPets = Set(PetKind.allCases)
    }

    func selectDefaultPets() {
        enabledPets = PetKind.defaultSelection
    }

    var petOutfit: PetOutfit {
        get { PetOutfit(rawValue: petOutfitRaw) ?? .santa }
        set { petOutfitRaw = newValue.rawValue }
    }
    @AppStorage("treeStyleV2") var treeStyleRaw: String = TreeStyle.minecraft.rawValue
    @AppStorage("appLanguage") var languageRaw: String = AppLanguage.systemDefault.rawValue

    var language: AppLanguage {
        get { AppLanguage(rawValue: languageRaw) ?? .systemDefault }
        set { languageRaw = newValue.rawValue }
    }

    var l10n: L10n {
        L10n(language: language)
    }

    var treeStyle: TreeStyle {
        get { TreeStyle(rawValue: treeStyleRaw) ?? .minecraft }
        set { treeStyleRaw = newValue.rawValue }
    }

    var clearSnowTrigger: Int = 0 {
        didSet { objectWillChange.send() }
    }

    func clearSnow() {
        clearSnowTrigger &+= 1
    }

    func resetDefaults() {
        isSnowing = true
        density = 140
        wind = 0.2
        accumulateOnDock = false
        mouseInteraction = true
        showPets = true
        mousePetInteraction = true
        petOutfit = .santa
        enabledPets = PetKind.defaultSelection
        treeStyle = .minecraft
        language = .systemDefault
    }
}
