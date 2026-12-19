import SwiftUI

struct MenuBarPopoverView: View {
    @ObservedObject var settings: AppSettings
    let onQuit: () -> Void

    private var l10n: L10n { settings.l10n }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label(l10n.appTitle, systemImage: "snowflake")
                    .font(.headline)
                Spacer()
                Toggle("", isOn: $settings.isSnowing)
                    .toggleStyle(.switch)
                    .labelsHidden()
            }

            Divider()

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(l10n.snowDensity)
                        .font(.subheadline)
                    Spacer()
                    Text("\(Int(settings.density.rounded()))")
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.secondary)
                }
                Slider(value: $settings.density, in: 20...320, step: 10)
            }

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(l10n.windTitle)
                        .font(.subheadline)
                    Spacer()
                    Text(l10n.windLabel(value: settings.wind))
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.secondary)
                }
                Slider(value: $settings.wind, in: -1.0...1.0, step: 0.05)
            }

            Divider()

            VStack(alignment: .leading, spacing: 10) {
                Toggle(l10n.bottomSnowAccumulation, isOn: $settings.accumulateOnDock)
                Toggle(l10n.mouseInteraction, isOn: $settings.mouseInteraction)
                Toggle(l10n.desktopPets, isOn: $settings.showPets)
            }
            .font(.subheadline)

            if settings.showPets {
                Toggle(l10n.mousePetInteraction, isOn: $settings.mousePetInteraction)
                    .font(.subheadline)

                VStack(alignment: .leading, spacing: 6) {
                    Text(l10n.petOutfitLabel)
                        .font(.subheadline)
                    Picker(l10n.petOutfitLabel, selection: Binding(
                        get: { settings.petOutfit },
                        set: { settings.petOutfit = $0 }
                    )) {
                        ForEach(PetOutfit.allCases) { outfit in
                            Text(l10n.petOutfitName(outfit)).tag(outfit)
                        }
                    }
                    .pickerStyle(.segmented)
                    .labelsHidden()
                }

                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("\(l10n.petCastLabel) (\(settings.enabledPets.count)/\(PetKind.allCases.count))")
                            .font(.subheadline)
                        Spacer()
                        Button(l10n.selectDefaultThree) {
                            settings.selectDefaultPets()
                        }
                        .buttonStyle(.borderless)
                        .font(.caption)
                        .foregroundStyle(.secondary)

                        Button(l10n.selectAll) {
                            settings.selectAllPets()
                        }
                        .buttonStyle(.borderless)
                        .font(.caption)
                    }

                    LazyVGrid(columns: [
                        GridItem(.flexible(), spacing: 6),
                        GridItem(.flexible(), spacing: 6)
                    ], spacing: 6) {
                        ForEach(PetKind.allCases) { kind in
                            let selected = settings.isPetEnabled(kind)
                            Button {
                                settings.togglePet(kind)
                            } label: {
                                HStack(spacing: 4) {
                                    Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                                        .font(.caption)
                                    Text(l10n.petName(kind))
                                        .font(.caption)
                                        .lineLimit(1)
                                    Spacer(minLength: 0)
                                }
                                .padding(.horizontal, 8)
                                .padding(.vertical, 5)
                                .background(
                                    RoundedRectangle(cornerRadius: 7)
                                        .fill(selected ? Color.accentColor.opacity(0.18) : Color.secondary.opacity(0.10))
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 7)
                                        .stroke(selected ? Color.accentColor.opacity(0.55) : Color.clear, lineWidth: 1)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(l10n.cornerTree)
                    .font(.subheadline)
                Picker(l10n.cornerTree, selection: Binding(
                    get: { settings.treeStyle },
                    set: { settings.treeStyle = $0 }
                )) {
                    ForEach(TreeStyle.allCases) { style in
                        Text(l10n.treeStyleLabel(style)).tag(style)
                    }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(l10n.languageLabel)
                    .font(.subheadline)
                Picker(l10n.languageLabel, selection: Binding(
                    get: { settings.language },
                    set: { settings.language = $0 }
                )) {
                    ForEach(AppLanguage.allCases) { lang in
                        Text(lang.displayName).tag(lang)
                    }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
            }

            Divider()

            HStack(spacing: 8) {
                Button {
                    settings.clearSnow()
                } label: {
                    Label(l10n.clearSnow, systemImage: "wind")
                }
                .buttonStyle(.bordered)
                .disabled(!settings.accumulateOnDock)

                Spacer()

                Button {
                    settings.resetDefaults()
                } label: {
                    Text(l10n.reset)
                }
                .buttonStyle(.borderless)
                .foregroundStyle(.secondary)

                Button(role: .destructive) {
                    onQuit()
                } label: {
                    Text(l10n.quit)
                }
                .buttonStyle(.bordered)
            }
        }
        .padding(16)
        .frame(width: 304)
    }
}
