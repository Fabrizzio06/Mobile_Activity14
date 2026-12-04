//
//  TareaListView.swift
//  TareasApp
//
//  Created by Fabrizzio Mariano on 03/12/26.
//

import SwiftUI

struct TareaListView: View {
    @Bindable var viewModel: TareaViewModel

    @State private var isShowingNewForm = false
    @State private var tareaToEdit: Tarea?

    var body: some View {
        NavigationStack {
            List {
                ForEach(viewModel.tareas) { tarea in
                    Button {
                        tareaToEdit = tarea
                    } label: {
                        TareaRowView(tarea: tarea)
                    }
                    .tint(.primary)
                }
                .onDelete { offsets in
                    Task { await viewModel.deleteTareas(at: offsets) }
                }
            }
            .overlay { emptyOverlay }
            .navigationTitle("Mis Tareas")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Salir") { viewModel.logout() }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button("Agregar", systemImage: "plus") { isShowingNewForm = true }
                }
            }
            .sheet(isPresented: $isShowingNewForm) {
                TareaFormView(viewModel: viewModel)
            }
            .sheet(item: $tareaToEdit) { tarea in
                TareaFormView(viewModel: viewModel, tareaToEdit: tarea)
            }
            .alert("Algo salió mal", isPresented: $viewModel.showError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
            .task { await viewModel.loadTareas() }
            .refreshable { await viewModel.loadTareas() }
        }
    }

    @ViewBuilder
    private var emptyOverlay: some View {
        if viewModel.tareas.isEmpty {
            if viewModel.isLoading {
                ProgressView("Cargando tareas")
            } else {
                ContentUnavailableView("Sin tareas", systemImage: "checklist",
                                       description: Text("Toca + para agregar una tarea."))
            }
        }
    }
}

struct TareaRowView: View {
    let tarea: Tarea

    var body: some View {
        Label(tarea.titulo, systemImage: tarea.completada ? "checkmark.circle.fill" : "circle")
            .strikethrough(tarea.completada)
    }
}

#Preview {
    TareaListView(viewModel: TareaViewModel())
}
