//
//  APIModels.swift
//  TareasApp
//
//  Created by Fabrizzio Mariano on 03/12/26.
//

import Foundation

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

struct ErrorResponse: Decodable {
    let error: String
}
