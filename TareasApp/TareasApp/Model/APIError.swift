//
//  APIError.swift
//  TareasApp
//
//  Created by Fabrizzio Mariano on 03/12/26.
//

import Foundation

/// Errores que el usuario puede ver, cada uno con un mensaje que explica qué pasó.
enum APIError: LocalizedError {
    case invalidCredentials
    case sessionExpired
    case noConnection
    case untrustedServer
    case server(message: String)
    case unexpected

    var errorDescription: String? {
        switch self {
        case .invalidCredentials: "Email o contraseña incorrectos."
        case .sessionExpired: "Tu sesión expiró, inicia sesión de nuevo."
        case .noConnection: "No se pudo conectar con el servidor. Revisa tu conexión (red del campus o VPN)."
        case .untrustedServer: "No se pudo verificar el certificado del servidor. Instala tu CA (ca.crt) en el simulador."
        case .server(let message): message
        case .unexpected: "Ocurrió un error inesperado. Intenta de nuevo."
        }
    }

    /// Traduce un error de red de URLSession a un mensaje entendible.
    static func from(_ urlError: URLError) -> APIError {
        switch urlError.code {
        case .serverCertificateUntrusted, .serverCertificateHasUnknownRoot,
             .serverCertificateHasBadDate, .serverCertificateNotYetValid, .secureConnectionFailed:
            .untrustedServer
        default:
            .noConnection
        }
    }
}
