//
//  TareaFormView.swift
//  TareasApp
//
//  Created by Fabrizzio Mariano on 03/12/26.
//

import SwiftUI

/// Formulario para crear una tarea nueva o editar una existente.
struct TareaFormView: View {
    @Environment(\.dismiss) private var dismiss
    let viewModel: TareaViewModel
    var tareaToEdit: Tarea? = nil

    @State private var titulo = ""
    @State private var completada = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Tarea") {
                    TextField("Título", text: $titulo)
                    Toggle("Completada", isOn: $completada)
                }

                if let message = viewModel.formErrorMessage {
                    Section {
                        Label(message, systemImage: "exclamationmark.triangle")
                            .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle(tareaToEdit == nil ? "Nueva tarea" : "Editar tarea")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Guardar") {
                        Task { await save() }
                    }
                    .disabled(viewModel.isLoading)
                }
            }
            .onAppear(perform: fillForm)
        }
    }

    private func fillForm() {
        viewModel.formErrorMessage = nil
        guard let tareaToEdit else { return }
        titulo = tareaToEdit.titulo
        completada = tareaToEdit.completada
    }

    private func save() async {
        let saved = await viewModel.saveTarea(titulo: titulo, completada: completada, editing: tareaToEdit)
        if saved {
            dismiss()
        }
    }
}

#Preview {
    TareaFormView(viewModel: TareaViewModel())
}
