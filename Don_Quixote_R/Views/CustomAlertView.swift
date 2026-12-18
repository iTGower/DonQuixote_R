//
//  CustomAlertView.swift
//  DonQuixote-R
//
//  Custom alert view displayed as a sheet, providing full control over presentation
//  without showing the app icon that appears in standard SwiftUI alerts on Sonoma/Sequoia
//

import SwiftUI
import AppKit

struct CustomAlertView: View {
    @Environment(\.dismiss) private var dismiss
    let title: String
    let message: String

    private var isError: Bool {
        title.localizedCaseInsensitiveContains("error") ||
            title.localizedCaseInsensitiveContains("err") ||
            title.localizedCaseInsensitiveContains("fail")
    }

    private var iconName: String {
        isError ? "exclamationmark.triangle.fill" : "checkmark.circle.fill"
    }

    private var iconColor: Color {
        isError ? Color(red: 1.0, green: 0.45, blue: 0.35) : Color(red: 0.30, green: 0.80, blue: 0.55)
    }

    var body: some View {
        ZStack {
            VisualEffectBackground(material: .hudWindow, blendingMode: .behindWindow)
                .ignoresSafeArea()

            VStack(spacing: 12) {
                Image(systemName: iconName)
                    .font(.system(size: 40, weight: .light))
                    .foregroundColor(iconColor)
                    .padding(.top, 4)

                if !title.isEmpty {
                    Text(title)
                        .font(.title3.weight(.semibold))
                        .multilineTextAlignment(.center)
                        .foregroundColor(.primary)
                }

                Text(message)
                    .font(.subheadline)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.primary.opacity(0.85))
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 4)

                Button(action: { dismiss() }) {
                    Text(NSLocalizedString("ok_button", comment: "OK button"))
                        .fontWeight(.medium)
                        .frame(minWidth: 100)
                }
                .keyboardShortcut(.defaultAction)
                .buttonStyle(.borderedProminent)
                .tint(Color.white.opacity(0.2))
                .padding(.top, 6)
            }
            .padding(24)
            .frame(minWidth: 230, maxWidth: 230)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.black.opacity(0.22))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.12), lineWidth: 1)
            )
            .padding(16)
        }
        .frame(minWidth: 270, idealWidth: 270, maxWidth: 270)
        .background(TransparentSheetAccessor())
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isModal)
    }
}

// MARK: NSVisualEffectView
struct TransparentSheetAccessor: NSViewRepresentable {
    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        DispatchQueue.main.async {
            if let window = view.window {
                window.isOpaque = false
                window.backgroundColor = .clear
            }
        }
        return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {}
}

#Preview {
    CustomAlertView(
        title: NSLocalizedString("success_title", comment: "Success alert title"),
        message: NSLocalizedString("success_removed_single", comment: "Success message for single removed file")
    )
}
