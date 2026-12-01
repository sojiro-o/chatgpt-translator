//
//  ChatGPTWebSignInURLTests.swift
//  EasydictTests
//
//  Created by QuickTranslate on 2026/12/01.
//  Copyright © 2026 izual. All rights reserved.
//

import Foundation
import Testing

@testable import Easydict

// MARK: - ChatGPTWebSignInURLTests

@Suite("ChatGPT Web Sign-In URL", .tags(.utilities, .unit))
struct ChatGPTWebSignInURLTests {
    // MARK: Internal

    @Test("Recognizes HTTPS OpenAI and ChatGPT sign-in URLs case-insensitively", .tags(.utilities, .unit))
    func testRecognizesSignInURLs() {
        let signInURLs = [
            "https://auth.openai.com/log-in",
            "https://auth.openai.com/email-verification",
            "https://sub.auth.openai.com/challenge",
            "https://auth0.openai.com/authorize",
            "https://sub.auth0.openai.com/u/login",
            "https://chatgpt.com/auth/login",
            "https://www.chatgpt.com/auth/login",
            "https://chatgpt.com/api/auth/callback/openai",
            "https://www.chatgpt.com/api/auth/signin",
            "https://AUTH.OPENAI.COM/log-in",
            "HTTPS://AUTH0.OPENAI.COM/authorize",
            "https://CHATGPT.COM/AUTH/login",
            "https://WWW.CHATGPT.COM/API/AUTH/callback/openai",
        ]

        for urlString in signInURLs {
            let url = URL(string: urlString)
            #expect(url != nil)
            #expect(ChatGPTWebPanelController.isSignInURL(url))
        }
    }

    @Test("Rejects non-sign-in, lookalike, non-HTTPS, and nil URLs", .tags(.utilities, .unit))
    func testRejectsNonSignInURLs() {
        let nonSignInURLs = [
            "https://chatgpt.com/",
            "https://chatgpt.com/c/abc",
            "https://chatgpt.com/?q=auth",
            "https://chatgpt.com/author/1",
            "https://sub.chatgpt.com/auth/login",
            "https://openai.com/",
            "https://openai.com/auth/login",
            "https://evil-auth.openai.com.example.com/",
            "https://evilauth.openai.com/log-in",
            "http://auth.openai.com/",
            "http://chatgpt.com/auth/login",
            "about:blank",
        ]

        for urlString in nonSignInURLs {
            let url = URL(string: urlString)
            #expect(url != nil)
            #expect(!ChatGPTWebPanelController.isSignInURL(url))
        }

        #expect(!ChatGPTWebPanelController.isSignInURL(nil))
    }
}
