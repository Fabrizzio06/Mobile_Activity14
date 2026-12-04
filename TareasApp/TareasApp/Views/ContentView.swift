//
//  ContentView.swift
//  TareasApp
//
//  Created by Fabrizzio Mariano on 03/12/26.
//

import SwiftUI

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
