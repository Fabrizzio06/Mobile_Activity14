//
//  APIModels.swift
//  TareasApp
//
//  Created by Fabrizzio Mariano on 03/12/26.
//

import Foundation

// Cuerpos JSON que se envían y reciben del API.

struct LoginRequest: Encodable {
    let email: String
    let password: String
}

struct LoginResponse: Decodable {
    let token: String
}

struct TareaRequest: Encodable {
    let titulo: String
    let completada: Bool
}

/// Formato de los errores del API: { "error": "El título es obligatorio" }
struct ErrorResponse: Decodable {
    let error: String
}
