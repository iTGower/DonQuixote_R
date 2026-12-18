//
//  LanguageSelectorView.swift
//
//  DonQuixote-R
//  Language selector view with flag emojis
//

import SwiftUI

struct LanguageItem: Identifiable {
    let id: String
    let code: String
    let name: String
    let flag: String

    init(code: String, name: String, flag: String) {
        id = code
        self.code = code
        self.name = name
        self.flag = flag
    }
}

struct LanguageSelectorView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selectedLanguage: String
    @State private var showRestartAlert = false
    @FocusState private var isListFocused: Bool
    private let initialLanguage: String

    /// Available languages sorted by code
    private let languages: [LanguageItem] = [
        LanguageItem(code: "en", name: "English", flag: "🇬🇧"),
        LanguageItem(code: "fr", name: "Français", flag: "🇫🇷"),
        LanguageItem(code: "de", name: "Deutsch", flag: "🇩🇪"),
        LanguageItem(code: "it", name: "Italiano", flag: "🇮🇹"),
        LanguageItem(code: "ru", name: "Русский", flag: "🇷🇺"),
        LanguageItem(code: "es", name: "Español", flag: "🇪🇸"),
    ]

    private var hasLanguageChanged: Bool {
        selectedLanguage != initialLanguage
    }

    init() {
        let currentLang = UserDefaults.standard.stringArray(forKey: "AppleLanguages")?
            .first?.components(separatedBy: "-").first
            ?? Locale.current.language.languageCode?.identifier
            ?? "en"
        _selectedLanguage = State(initialValue: currentLang)
        initialLanguage = currentLang
    }

    var body: some View {
        ZStack {
            VisualEffectBackground(material: .hudWindow, blendingMode: .behindWindow)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Image(systemName: "globe")
                    .padding(.top, 18)
                    .font(.system(size: 26, weight: .medium))
                    .foregroundStyle(.blue)

                Text(NSLocalizedString("language_selector_title", comment: "Language selector title"))
                    .font(.title3.weight(.semibold))
                    .foregroundColor(.primary)
                    .padding(.top, 10)
                    .padding(.bottom, 14)

                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.black.opacity(0.22))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.12), lineWidth: 1)
                    )
                    .overlay(
                        ScrollViewReader { proxy in
                            ScrollView {
                                VStack(spacing: 2) {
                                    ForEach(languages) { language in
                                        let isSelected = selectedLanguage == language.code
                                        Button {
                                            withAnimation(.easeInOut(duration: 0.15)) {
                                                selectedLanguage = language.code
                                            }
                                            isListFocused = true
                                        } label: {
                                            HStack(spacing: 10) {
                                                Text(language.flag)
                                                    .font(.title2)
                                                Text(language.name)
                                                    .font(.body)
                                                    .fontWeight(isSelected ? .medium : .regular)
                                                    .foregroundColor(.primary.opacity(isSelected ? 0.95 : 0.8))
                                                Spacer()
                                                if isSelected {
                                                    Image(systemName: "checkmark")
                                                        .font(.subheadline.weight(.semibold))
                                                        .foregroundStyle(.blue)
                                                }
                                            }
                                            .padding(.horizontal, 10)
                                            .padding(.vertical, 5)
                                            .background(
                                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                                    .fill(isSelected ? Color.accentColor.opacity(0.22) : Color.clear)
                                            )
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                                    .strokeBorder(
                                                        isSelected ? Color.accentColor.opacity(0.45) : Color.clear,
                                                        lineWidth: 1
                                                    )
                                            )
                                            .contentShape(Rectangle())
                                        }
                                        .buttonStyle(.plain)
                                        .id(language.code)
                                    }
                                }
                                .padding(6)
                            }
                            .focusable()
                            .focused($isListFocused)
                            .focusEffectDisabled()
                            .onKeyPress(.upArrow) {
                                selectPreviousLanguage(proxy: proxy)
                                return .handled
                            }
                            .onKeyPress(.downArrow) {
                                selectNextLanguage(proxy: proxy)
                                return .handled
                            }
                            .onAppear {
                                isListFocused = true
                                proxy.scrollTo(selectedLanguage, anchor: .center)
                            }
                        }
                        .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
                    )
                    .frame(width: 230, height: 225)
                    .padding(.horizontal, 20)

                // Buttons
                HStack(spacing: 12) {
                    Button(NSLocalizedString("cancel", comment: "Cancel button")) {
                        dismiss()
                    }
                    .keyboardShortcut(.cancelAction)

                    Button(NSLocalizedString("accept", comment: "Accept button")) {
                        if hasLanguageChanged {
                            saveLanguagePreference()
                            showRestartAlert = true
                        } else {
                            dismiss()
                        }
                    }
                    .keyboardShortcut(.defaultAction)
                    .buttonStyle(.borderedProminent)
                }
                .padding(.top, 16)
                .padding(.bottom, 22)
            }
        }
        .frame(width: 270)
        .background(TransparentSheetAccessor())
        .alert(
            NSLocalizedString("language_changed_title", comment: "Language changed alert title"),
            isPresented: $showRestartAlert
        ) {
            Button(NSLocalizedString("ok", comment: "OK button")) {
                dismiss()
            }
        } message: {
            Text(NSLocalizedString("language_changed_message", comment: "Language changed message"))
        }
    }

    private func selectPreviousLanguage(proxy: ScrollViewProxy) {
        guard let currentIndex = languages.firstIndex(where: { $0.code == selectedLanguage }),
              currentIndex > 0 else { return }
        let newCode = languages[currentIndex - 1].code
        withAnimation(.easeInOut(duration: 0.15)) {
            selectedLanguage = newCode
            proxy.scrollTo(newCode, anchor: .center)
        }
    }

    private func selectNextLanguage(proxy: ScrollViewProxy) {
        guard let currentIndex = languages.firstIndex(where: { $0.code == selectedLanguage }),
              currentIndex < languages.count - 1 else { return }
        let newCode = languages[currentIndex + 1].code
        withAnimation(.easeInOut(duration: 0.15)) {
            selectedLanguage = newCode
            proxy.scrollTo(newCode, anchor: .center)
        }
    }

    private func saveLanguagePreference() {
        UserDefaults.standard.set([selectedLanguage], forKey: "AppleLanguages")
    }
}

#Preview {
    LanguageSelectorView()
}
