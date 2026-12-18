//
//  ContentView.swift
//  DonQuixote-R
//
//  Main view for the app that accepts file drops
//

import SwiftUI
import UniformTypeIdentifiers
import AppKit

struct ContentView: View {
    @Environment(\.colorScheme) private var colorScheme
    @State private var isTargeted = false
    @State private var shouldResignAfterProcessing = false
    @State private var architectureInfoText: String?
    @State private var latestDropID = UUID()
    @EnvironmentObject var fileProcessor: FileProcessor

    var body: some View {
        ZStack {
            VisualEffectBackground(material: .hudWindow, blendingMode: .behindWindow)
                .ignoresSafeArea()
            if isTargeted {
                Color.accentColor.opacity(0.15)
                    .ignoresSafeArea()
                    .transition(.opacity)
            }
            VStack(spacing: 0) {
                Spacer().frame(height: 36)
                VStack(spacing: 14) {
                    ZStack {
                        Circle()
                            .fill(
                                isTargeted
                                    ? Color.accentColor.opacity(0.25)
                                    : Color.primary.opacity(0.1)
                            )
                            .frame(width: 76, height: 76)
                        Image(systemName: "checkmark.shield.fill")
                            .font(.system(size: 36, weight: .light))
                            .foregroundStyle(
                                isTargeted
                                ? Color.accentColor
                                : Color.primary.opacity(0.85)
                            )
                    }
                    .animation(.easeInOut(duration: 0.2), value: isTargeted)
                    VStack(spacing: 4) {
                        Text(NSLocalizedString("drop_file_here", comment: "Main UI text"))
                            .font(.title2.weight(.semibold))
                            .foregroundColor(.primary)

                        Text(NSLocalizedString("remove_quarantine_subtitle", comment: "Subtitle text"))
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }

                    Divider()
                        .background(Color.white.opacity(0))
                        .padding(.vertical, 4)
                    Toggle(
                        NSLocalizedString("resign_after_processing_option", comment: "Option to re-sign dropped app bundles"),
                        isOn: $shouldResignAfterProcessing
                    )
                    .toggleStyle(.checkbox)
                    .font(.subheadline)
                    .foregroundColor(.primary.opacity(0.9))
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(22)
                .background( RoundedRectangle(cornerRadius: 16, style: .continuous) .fill(colorScheme == .dark ? Color.black.opacity(0.22) : Color.white.opacity(0.35))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(
                            isTargeted ? Color.accentColor.opacity(0.7) : Color.white.opacity(0.12),
                            lineWidth: isTargeted ? 1.5 : 1
                        )
                )
                .padding(.horizontal, 20)
                if let architectureInfoText {
                    Text(architectureInfoText)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.top, 12)
                        .accessibilityLabel(
                            String.localizedStringWithFormat(
                                NSLocalizedString("architecture_accessibility_label_format", comment: "Accessibility label for architecture info text"),
                                architectureInfoText
                            )
                        )
                }

                Spacer(minLength: 18)
            }
        }
        .frame(
            minWidth: 380, idealWidth: 380, maxWidth: 380,
            minHeight: 350, idealHeight: 350, maxHeight: 350
        )

        .background(WindowAccessor())
        .onDrop(of: [.fileURL], isTargeted: $isTargeted) { providers in
            handleDrop(providers: providers)
            return true
        }
        .sheet(isPresented: $fileProcessor.alertState.isPresented) {
            CustomAlertView(
                title: fileProcessor.alertState.title,
                message: fileProcessor.alertState.message
            )
        }
    }

    private func handleDrop(providers: [NSItemProvider]) {
        let dropID = UUID()
        latestDropID = dropID

        let group = DispatchGroup()
        let queue = DispatchQueue(label: "com.xattr-rm.url-collection")
        var urls: [URL] = []

        for provider in providers {
            group.enter()
            provider.loadItem(forTypeIdentifier: UTType.fileURL.identifier, options: nil) { item, error in
                guard let data = item as? Data,
                      let url = URL(dataRepresentation: data, relativeTo: nil)
                else {
                    if let error = error {
                        print("Error loading dropped item: \(error.localizedDescription)")
                    }
                    group.leave()
                    return
                }

                queue.async {
                    urls.append(url)
                    group.leave()
                }
            }
        }

        group.notify(queue: queue) {
            if urls.count == 1 {
                let droppedURL = urls[0]
                DispatchQueue.global(qos: .userInitiated).async {
                    let architectureLabel = XattrManager.architectureDescription(for: droppedURL)
                    DispatchQueue.main.async {
                        guard self.latestDropID == dropID else { return }
                        self.architectureInfoText = architectureLabel
                        self.processDroppedFiles(urls, architectureInfo: architectureLabel)
                    }
                }
            } else {
                DispatchQueue.main.async {
                    guard self.latestDropID == dropID else { return }
                    self.architectureInfoText = nil
                    self.processDroppedFiles(urls, architectureInfo: nil)
                }
            }
        }
    }

    private func processDroppedFiles(_ urls: [URL], architectureInfo: String?) {
        fileProcessor.processFiles(
            urls,
            shouldResign: shouldResignAfterProcessing,
            architectureInfo: architectureInfo
        )
    }
}

// MARK: NSVisualEffectView
struct VisualEffectBackground: NSViewRepresentable {
    var material: NSVisualEffectView.Material
    var blendingMode: NSVisualEffectView.BlendingMode

    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = material
        view.blendingMode = blendingMode
        view.state = .active
        return view
    }

    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {
        nsView.material = material
        nsView.blendingMode = blendingMode
    }
}

// MARK: Configuring a transparent window header without a dividing line
struct WindowAccessor: NSViewRepresentable {
    func makeNSView(context: Context) -> NSView {
        return WindowTrackingView()
    }

    func updateNSView(_ nsView: NSView, context: Context) {}

    private class WindowTrackingView: NSView {
        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            guard let window = self.window else { return }
            window.titlebarAppearsTransparent = true
            window.titleVisibility = .hidden
            window.titlebarSeparatorStyle = .none
            window.styleMask.insert(.fullSizeContentView)
            window.isOpaque = false
            window.backgroundColor = .clear
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(FileProcessor())
}
