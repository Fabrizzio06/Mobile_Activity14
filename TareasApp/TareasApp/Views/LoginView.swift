//
//  LoginView.swift
//  TareasApp
//
//  Created by Fabrizzio Mariano on 03/12/26.
//

import SwiftUI

struct LoginView: View {
    let viewModel: TareaViewModel

    @State private var email = ""
    @State private var password = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Cuenta") {
                    TextField("Email", text: $email)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    SecureField("Contraseña", text: $password)
                }

                if let message = viewModel.errorMessage {
                    Section {
                        Label(message, systemImage: "exclamationmark.triangle")
                            .foregroundStyle(.red)
                    }
                }

                Section {
                    Button {
                        Task { await viewModel.login(email: email, password: password) }
                    } label: {
                        HStack {
                            Text("Iniciar sesión")
                            Spacer()
                            if viewModel.isLoading { ProgressView() }
                        }
                    }
                    .disabled(viewModel.isLoading)
                }
            }
            .navigationTitle("Mis Tareas")
        }
    }
}

#Preview {
    LoginView(viewModel: TareaViewModel())
}
