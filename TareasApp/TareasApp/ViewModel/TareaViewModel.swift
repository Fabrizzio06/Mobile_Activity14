//
//  TareaViewModel.swift
//  TareasApp
//
//  Created by Fabrizzio Mariano on 03/12/26.
//

import Foundation
import Observation

@Observable
class TareaViewModel {
    var tareas: [Tarea] = []
    var isLoggedIn = false
    var isLoading = false
    /// Error de la pantalla de login o de la lista.
    var errorMessage: String?
    /// Error del formulario de crear/editar (se muestra dentro del sheet).
    var formErrorMessage: String?

    private let service = TareaService()

    /// Permite usar errorMessage con .alert(isPresented:).
    var showError: Bool {
        get { errorMessage != nil }
        set { if !newValue { errorMessage = nil } }
    }

    // MARK: - Sesión

    func login(email: String, password: String) async {
        errorMessage = nil
        let cleanEmail = clean(email)
        guard !cleanEmail.isEmpty, !password.isEmpty else {
            errorMessage = "Escribe tu email y tu contraseña."
            return
        }
        isLoading = true
        defer { isLoading = false }
        do {
            try await service.login(email: cleanEmail, password: password)
            isLoggedIn = true
        } catch {
            errorMessage = message(for: error)
        }
    }

    func logout() {
        service.logout()
        tareas = []
        errorMessage = nil
        isLoggedIn = false
    }

    // MARK: - CRUD

    func loadTareas() async {
        isLoading = true
        defer { isLoading = false }
        do {
            tareas = try await service.fetchTareas()
        } catch {
            errorMessage = message(for: error)
        }
    }

    /// Crea una tarea nueva, o actualiza `tarea` si se está editando. Regresa true si se guardó.
    func saveTarea(titulo: String, completada: Bool, editing tarea: Tarea?) async -> Bool {
        formErrorMessage = nil
        let cleanTitulo = clean(titulo)
        guard !cleanTitulo.isEmpty else {
            formErrorMessage = "El título es obligatorio."
            return false
        }
        isLoading = true
        defer { isLoading = false }
        do {
            if let tarea {
                let updated = try await service.updateTarea(id: tarea.id, titulo: cleanTitulo, completada: completada)
                replace(updated)
            } else {
                let created = try await service.createTarea(titulo: cleanTitulo, completada: completada)
                tareas.append(created)
            }
            return true
        } catch {
            formErrorMessage = message(for: error)
            return false
        }
    }

    func deleteTareas(at offsets: IndexSet) async {
        let tareasToDelete = offsets.map { tareas[$0] }
        do {
            for tarea in tareasToDelete {
                try await service.deleteTarea(id: tarea.id)
                tareas.removeAll { $0.id == tarea.id }
            }
        } catch {
            errorMessage = message(for: error)
        }
    }

    // MARK: - Helpers privados

    /// Regresa el mensaje para el usuario. Si la sesión expiró, cierra la sesión y lo manda al login.
    private func message(for error: Error) -> String {
        let apiError = error as? APIError ?? .unexpected
        let text = apiError.errorDescription ?? "Ocurrió un error inesperado."
        if case .sessionExpired = apiError {
            logout()
            errorMessage = text
        }
        return text
    }

    private func replace(_ tarea: Tarea) {
        guard let index = tareas.firstIndex(where: { $0.id == tarea.id }) else { return }
        tareas[index] = tarea
    }

    private func clean(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
