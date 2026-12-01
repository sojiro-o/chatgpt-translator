//
//  QuickTranslateModeTests.swift
//  EasydictTests
//
//  Created by QuickTranslate on 2026/12/01.
//  Copyright © 2026 izual. All rights reserved.
//

import Foundation
import Testing

@testable import Easydict

// MARK: - QuickTranslateModeTests

@Suite("QuickTranslate Mode", .tags(.utilities, .unit))
struct QuickTranslateModeTests {
    // MARK: Internal

    @Test("Derives all five preset modes from ChatGPT Web flag and enabled services", .tags(.utilities, .unit))
    func testDerivePresetModes() {
        #expect(
            QuickTranslateMode.derive(
                opensChatGPTWeb: false,
                enabledServiceRawTypes: [ServiceType.codexCLI.rawValue]
            ) == .codex
        )
        #expect(
            QuickTranslateMode.derive(
                opensChatGPTWeb: false,
                enabledServiceRawTypes: [ServiceType.apple.rawValue]
            ) == .appleTranslation
        )
        #expect(
            QuickTranslateMode.derive(
                opensChatGPTWeb: false,
                enabledServiceRawTypes: [ServiceType.appleIntelligence.rawValue]
            ) == .appleIntelligence
        )
        #expect(
            QuickTranslateMode.derive(
                opensChatGPTWeb: false,
                enabledServiceRawTypes: [
                    ServiceType.codexCLI.rawValue,
                    ServiceType.apple.rawValue,
                    ServiceType.appleIntelligence.rawValue,
                ]
            ) == .compareAll
        )
        #expect(
            QuickTranslateMode.derive(
                opensChatGPTWeb: true,
                enabledServiceRawTypes: []
            ) == .chatGPTWeb
        )
    }

    @Test("ChatGPT Web flag takes precedence over any enabled service combination", .tags(.utilities, .unit))
    func testDeriveChatGPTWebPrecedence() {
        let combinations: [Set<String>] = [
            [],
            [ServiceType.codexCLI.rawValue],
            [ServiceType.apple.rawValue],
            [ServiceType.appleIntelligence.rawValue],
            [ServiceType.codexCLI.rawValue, ServiceType.apple.rawValue],
            [
                ServiceType.codexCLI.rawValue,
                ServiceType.apple.rawValue,
                ServiceType.appleIntelligence.rawValue,
            ],
            [ServiceType.google.rawValue, ServiceType.deepL.rawValue],
        ]

        for enabledServices in combinations {
            #expect(
                QuickTranslateMode.derive(
                    opensChatGPTWeb: true,
                    enabledServiceRawTypes: enabledServices
                ) == .chatGPTWeb
            )
        }
    }

    @Test("Returns nil for custom combinations such as zero or two managed services", .tags(.utilities, .unit))
    func testDeriveCustomCombinationsReturnNil() {
        #expect(
            QuickTranslateMode.derive(
                opensChatGPTWeb: false,
                enabledServiceRawTypes: []
            ) == nil
        )
        #expect(
            QuickTranslateMode.derive(
                opensChatGPTWeb: false,
                enabledServiceRawTypes: [
                    ServiceType.codexCLI.rawValue,
                    ServiceType.apple.rawValue,
                ]
            ) == nil
        )
        #expect(
            QuickTranslateMode.derive(
                opensChatGPTWeb: false,
                enabledServiceRawTypes: [
                    ServiceType.codexCLI.rawValue,
                    ServiceType.appleIntelligence.rawValue,
                ]
            ) == nil
        )
        #expect(
            QuickTranslateMode.derive(
                opensChatGPTWeb: false,
                enabledServiceRawTypes: [
                    ServiceType.apple.rawValue,
                    ServiceType.appleIntelligence.rawValue,
                ]
            ) == nil
        )
        #expect(
            QuickTranslateMode.derive(
                opensChatGPTWeb: false,
                enabledServiceRawTypes: [
                    ServiceType.google.rawValue,
                    ServiceType.deepL.rawValue,
                ]
            ) == nil
        )
    }

    @Test("Ignores unrelated service types mixed into enabled services", .tags(.utilities, .unit))
    func testDeriveIgnoresUnrelatedServices() {
        #expect(
            QuickTranslateMode.derive(
                opensChatGPTWeb: false,
                enabledServiceRawTypes: [
                    ServiceType.codexCLI.rawValue,
                    ServiceType.google.rawValue,
                    ServiceType.deepL.rawValue,
                ]
            ) == .codex
        )
        #expect(
            QuickTranslateMode.derive(
                opensChatGPTWeb: false,
                enabledServiceRawTypes: [
                    ServiceType.apple.rawValue,
                    ServiceType.bing.rawValue,
                ]
            ) == .appleTranslation
        )
        #expect(
            QuickTranslateMode.derive(
                opensChatGPTWeb: false,
                enabledServiceRawTypes: [
                    ServiceType.appleIntelligence.rawValue,
                    ServiceType.openAI.rawValue,
                ]
            ) == .appleIntelligence
        )
        #expect(
            QuickTranslateMode.derive(
                opensChatGPTWeb: false,
                enabledServiceRawTypes: [
                    ServiceType.codexCLI.rawValue,
                    ServiceType.apple.rawValue,
                    ServiceType.appleIntelligence.rawValue,
                    ServiceType.google.rawValue,
                ]
            ) == .compareAll
        )
        #expect(
            QuickTranslateMode.derive(
                opensChatGPTWeb: false,
                enabledServiceRawTypes: [
                    ServiceType.codexCLI.rawValue,
                    ServiceType.apple.rawValue,
                    ServiceType.google.rawValue,
                ]
            ) == nil
        )
    }

    @Test("Strips optional #uuid suffix when normalizing service type identifiers", .tags(.utilities, .unit))
    func testRawServiceTypeStripsUUIDSuffix() {
        #expect(QuickTranslateMode.rawServiceType(from: ServiceType.codexCLI.rawValue) == ServiceType.codexCLI.rawValue)
        #expect(
            QuickTranslateMode.rawServiceType(from: "\(ServiceType.codexCLI.rawValue)#1234-ABCD")
                == ServiceType.codexCLI.rawValue
        )
        #expect(QuickTranslateMode.rawServiceType(from: "CustomOpenAI#first#second") == "CustomOpenAI")
    }
}
