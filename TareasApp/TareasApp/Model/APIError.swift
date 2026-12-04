//
//  APIError.swift
//  TareasApp
//
//  Created by Fabrizzio Mariano on 03/12/26.
//

import Foundation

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
        case .untrustedServer: "Conexión rechazada: el certificado del servidor no fue firmado por nuestra CA."
        case .server(let message): message
        case .unexpected: "Ocurrió un error inesperado. Intenta de nuevo."
        }
    }

    static func from(_ urlError: URLError) -> APIError {
        switch urlError.code {
        case .cancelled, .serverCertificateUntrusted, .serverCertificateHasUnknownRoot,
             .serverCertificateHasBadDate, .serverCertificateNotYetValid, .secureConnectionFailed:
            .untrustedServer
        default:
            .noConnection
        }
    }
}
