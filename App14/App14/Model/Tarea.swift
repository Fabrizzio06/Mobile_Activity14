//
//  Tarea.swift
//  App14
//
//  Created by Fabrizzio Mariano on 03/12/26.
//

import Foundation

struct Tarea: Identifiable, Decodable {
    let id: Int
    var titulo: String
    var completada: Bool
}
