//
//  ContentView.swift
//  TareasApp
//
//  Created by Fabrizzio Mariano on 03/12/26.
//

import SwiftUI

/// Muestra el login o la lista de tareas según haya sesión.
struct ContentView: View {
    @State private var viewModel = TareaViewModel()

    var body: some View {
        if viewModel.isLoggedIn {
            TareaListView(viewModel: viewModel)
        } else {
            LoginView(viewModel: viewModel)
        }
    }
}

#Preview {
    ContentView()
}
