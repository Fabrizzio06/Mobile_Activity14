//
//  TareaService.swift
//  TareasApp
//
//  Created by Fabrizzio Mariano on 03/12/26.
//

import Foundation

/// Habla con el API de la VM por HTTPS (Nginx). Las vistas nunca usan este archivo directamente.
class TareaService {
    private let baseURL = "https://10.14.255.75"

    /// Sesión con certificate pinning: solo acepta certificados firmados por nuestra CA (ca.cer).
    private let session = URLSession(configuration: .default,
                                     delegate: PinnedSessionDelegate(),
                                     delegateQueue: nil)

    /// El token solo vive en memoria (no en UserDefaults): al cerrar la app se pierde.
    private var token: String?

    // MARK: - Sesión

    func login(email: String, password: String) async throws {
        let body = LoginRequest(email: email, password: password)
        let response: LoginResponse = try await send("POST", path: "/login", body: body)
        token = response.token
    }

    func logout() {
        token = nil
    }

    // MARK: - CRUD

    func fetchTareas() async throws -> [Tarea] {
        try await send("GET", path: "/tareas")
    }

    func createTarea(titulo: String, completada: Bool) async throws -> Tarea {
        let body = TareaRequest(titulo: titulo, completada: completada)
        return try await send("POST", path: "/tareas", body: body)
    }

    func updateTarea(id: Int, titulo: String, completada: Bool) async throws -> Tarea {
        let body = TareaRequest(titulo: titulo, completada: completada)
        return try await send("PUT", path: "/tareas/\(id)", body: body)
    }

    func deleteTarea(id: Int) async throws {
        // DELETE responde 204 sin cuerpo, por eso no se decodifica nada.
        _ = try await perform("DELETE", path: "/tareas/\(id)", body: nil)
    }

    // MARK: - Helpers privados

    /// Hace la petición y decodifica el JSON de respuesta al tipo que se pida.
    private func send<T: Decodable>(_ method: String, path: String, body: (any Encodable)? = nil) async throws -> T {
        let data = try await perform(method, path: path, body: body)
        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw APIError.unexpected
        }
    }

    /// Hace la petición y revisa el código de estado HTTP.
    private func perform(_ method: String, path: String, body: (any Encodable)?) async throws -> Data {
        let request = try makeRequest(method, path: path, body: body)
        let (data, response) = try await load(request)
        let statusCode = (response as? HTTPURLResponse)?.statusCode ?? 0
        guard (200...299).contains(statusCode) else {
            throw error(forStatus: statusCode, data: data)
        }
        return data
    }

    /// Arma la petición con el token (Authorization: Bearer) y el cuerpo JSON.
    private func makeRequest(_ method: String, path: String, body: (any Encodable)?) throws -> URLRequest {
        guard let url = URL(string: baseURL + path) else {
            throw APIError.unexpected
        }
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.timeoutInterval = 10
        if let token {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        if let body {
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = try JSONEncoder().encode(body)
        }
        return request
    }

    /// Ejecuta la petición y convierte los errores de red en mensajes claros.
    private func load(_ request: URLRequest) async throws -> (Data, URLResponse) {
        do {
            return try await session.data(for: request)
        } catch let urlError as URLError {
            throw APIError.from(urlError)
        }
    }

    /// Convierte una respuesta con error (4xx, 5xx) en un APIError.
    private func error(forStatus statusCode: Int, data: Data) -> APIError {
        if statusCode == 401 {
            // Sin token es el login fallando; con token es que el token ya expiró.
            return token == nil ? .invalidCredentials : .sessionExpired
        }
        do {
            let serverError = try JSONDecoder().decode(ErrorResponse.self, from: data)
            return .server(message: serverError.error)
        } catch {
            return .server(message: "El servidor respondió con un error (código \(statusCode)).")
        }
    }
}
