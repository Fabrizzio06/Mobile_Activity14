//
//  PinnedSessionDelegate.swift
//  TareasApp
//
//  Created by Fabrizzio Mariano on 03/12/26.
//

import Foundation

nonisolated final class PinnedSessionDelegate: NSObject, URLSessionDelegate {
    private let pinnedCA: SecCertificate?

    override init() {
        pinnedCA = Self.loadPinnedCA()
        super.init()
    }

    func urlSession(_ session: URLSession,
                    didReceive challenge: URLAuthenticationChallenge) async -> (URLSession.AuthChallengeDisposition, URLCredential?) {
        guard challenge.protectionSpace.authenticationMethod == NSURLAuthenticationMethodServerTrust,
              let serverTrust = challenge.protectionSpace.serverTrust else {
            return (.performDefaultHandling, nil)
        }
        guard isTrusted(serverTrust, host: challenge.protectionSpace.host) else {
            return (.cancelAuthenticationChallenge, nil)
        }
        return (.useCredential, URLCredential(trust: serverTrust))
    }

    private func isTrusted(_ serverTrust: SecTrust, host: String) -> Bool {
        guard let pinnedCA else { return false }
        let policy = SecPolicyCreateSSL(true, host as CFString)
        let isConfigured = SecTrustSetPolicies(serverTrust, policy) == errSecSuccess
            && SecTrustSetAnchorCertificates(serverTrust, [pinnedCA] as CFArray) == errSecSuccess
            && SecTrustSetAnchorCertificatesOnly(serverTrust, true) == errSecSuccess
        return isConfigured && SecTrustEvaluateWithError(serverTrust, nil)
    }

    private static func loadPinnedCA() -> SecCertificate? {
        guard let url = Bundle.main.url(forResource: "ca", withExtension: "cer") else { return nil }
        do {
            let data = try Data(contentsOf: url)
            return SecCertificateCreateWithData(nil, data as CFData)
        } catch {
            return nil
        }
    }
}
