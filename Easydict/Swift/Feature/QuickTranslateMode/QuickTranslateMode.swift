//
//  QuickTranslateMode.swift
//  Easydict
//
//  Created by QuickTranslate on 2026/12/01.
//  Copyright © 2026 izual. All rights reserved.
//

import Combine
import Defaults
import Foundation
import SwiftUI

// MARK: - QuickTranslateMode

/// Preset modes for what double ⌘C triggers.
/// Derived from existing service enablement and `doubleCopyOpensChatGPTWeb` rather than stored separately.
enum QuickTranslateMode: String, CaseIterable, Identifiable {
    case codex
    case appleTranslation
    case appleIntelligence
    case compareAll
    case chatGPTWeb

    // MARK: Internal

    static let managedServiceRawTypes: [String] = [
        ServiceType.codexCLI.rawValue,
        ServiceType.apple.rawValue,
        ServiceType.appleIntelligence.rawValue,
    ]

    var id: String { rawValue }

    var localizationKey: String {
        switch self {
        case .codex:
            "quick_translate.mode.codex"
        case .appleTranslation:
            "quick_translate.mode.apple_translation"
        case .appleIntelligence:
            "quick_translate.mode.apple_intelligence"
        case .compareAll:
            "quick_translate.mode.compare_all"
        case .chatGPTWeb:
            "quick_translate.mode.chatgpt_web"
        }
    }

    var titleKey: LocalizedStringKey {
        LocalizedStringKey(localizationKey)
    }

    /// Extracts the base service type string from an identifier that may contain a `#uuid` suffix,
    /// matching `LocalStorage`'s `serviceIdentifierComponents(from:)`.
    static func rawServiceType(from serviceTypeId: String) -> String {
        let components = serviceTypeId.split(
            separator: "#",
            maxSplits: 1,
            omittingEmptySubsequences: false
        )
        return String(components.first ?? Substring(serviceTypeId))
    }

    /// Pure derivation of the active preset mode from `doubleCopyOpensChatGPTWeb`
    /// and the set of enabled service raw type identifiers for the mini window.
    /// Returns `nil` when the combination is custom (e.g. 0 or 2 managed services enabled).
    static func derive(
        opensChatGPTWeb: Bool,
        enabledServiceRawTypes: Set<String>
    ) -> QuickTranslateMode? {
        if opensChatGPTWeb {
            return .chatGPTWeb
        }

        let codex = ServiceType.codexCLI.rawValue
        let apple = ServiceType.apple.rawValue
        let appleIntelligence = ServiceType.appleIntelligence.rawValue
        let managed: Set<String> = [codex, apple, appleIntelligence]

        let active = enabledServiceRawTypes.intersection(managed)
        if active == Set([codex]) {
            return .codex
        }
        if active == Set([apple]) {
            return .appleTranslation
        }
        if active == Set([appleIntelligence]) {
            return .appleIntelligence
        }
        if active == managed {
            return .compareAll
        }
        return nil
    }

    /// Derives the current mode from live storage (`EZWindowTypeMini`) and Defaults.
    static func current() -> QuickTranslateMode? {
        let enabledRawTypes = Set(
            LocalStorage.shared()
                .enabledServiceTypeIDs(.mini)
                .map(rawServiceType(from:))
        )
        return derive(
            opensChatGPTWeb: Defaults[.doubleCopyOpensChatGPTWeb],
            enabledServiceRawTypes: enabledRawTypes
        )
    }

    /// Applies the selected preset mode to Defaults and all three window types in `LocalStorage`.
    @MainActor
    static func apply(_ mode: QuickTranslateMode) {
        if mode == .chatGPTWeb {
            Defaults[.doubleCopyOpensChatGPTWeb] = true
            return
        }

        Defaults[.doubleCopyOpensChatGPTWeb] = false

        let enabledRawTypes: Set<String>
        switch mode {
        case .codex:
            enabledRawTypes = [ServiceType.codexCLI.rawValue]
        case .appleTranslation:
            enabledRawTypes = [ServiceType.apple.rawValue]
        case .appleIntelligence:
            enabledRawTypes = [ServiceType.appleIntelligence.rawValue]
        case .compareAll:
            enabledRawTypes = Set(managedServiceRawTypes)
        case .chatGPTWeb:
            return
        }

        let storage = LocalStorage.shared()
        let windowTypes: [EZWindowType] = [.mini, .fixed, .main]

        for windowType in windowTypes {
            let allIds = storage.allServiceTypes(windowType)
            for rawType in managedServiceRawTypes {
                let shouldEnable = enabledRawTypes.contains(rawType)
                storage.setServiceEnabled(
                    shouldEnable,
                    serviceTypeId: rawType,
                    windowType: windowType
                )
                for existingId in allIds
                    where existingId != rawType && rawServiceType(from: existingId) == rawType {
                    storage.setServiceEnabled(
                        shouldEnable,
                        serviceTypeId: existingId,
                        windowType: windowType
                    )
                }
            }
        }

        GlobalContext.shared.reloadLLMServicesSubscribers()
        NotificationCenter.default.postServiceUpdateNotification(windowType: .none)
    }
}

// MARK: - QuickTranslateModeStore

/// Observes service updates and `doubleCopyOpensChatGPTWeb` so SwiftUI views
/// stay synchronized with the derived `QuickTranslateMode`.
@MainActor
final class QuickTranslateModeStore: ObservableObject {
    // MARK: Lifecycle

    private init() {
        self.currentMode = QuickTranslateMode.current()
        observeChanges()
    }

    // MARK: Internal

    static let shared = QuickTranslateModeStore()

    @Published private(set) var currentMode: QuickTranslateMode?

    func select(_ mode: QuickTranslateMode) {
        QuickTranslateMode.apply(mode)
        refresh()
    }

    func refresh() {
        let updated = QuickTranslateMode.current()
        if currentMode != updated {
            currentMode = updated
        }
    }

    // MARK: Private

    private var cancellables: Set<AnyCancellable> = []

    private func observeChanges() {
        NotificationCenter.default.publisher(for: .serviceHasUpdated)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                guard let self else { return }
                Task { @MainActor in
                    self.refresh()
                }
            }
            .store(in: &cancellables)

        Defaults.publisher(.doubleCopyOpensChatGPTWeb, options: [])
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                guard let self else { return }
                Task { @MainActor in
                    self.refresh()
                }
            }
            .store(in: &cancellables)
    }
}
