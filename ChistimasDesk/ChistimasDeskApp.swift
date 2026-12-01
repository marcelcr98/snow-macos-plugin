//
//  ChistimasDeskApp.swift
//  ChistimasDesk
//
//  Created by Macbook Pro on 30/11/26.
//

import SwiftUI
import AppKit

@main
struct ChristmasDeskApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var model: ChristmasDeskModel

    init() {
        let sharedModel = ChristmasDeskModel()
        _model = StateObject(wrappedValue: sharedModel)
        AppDelegate.model = sharedModel
    }

    var body: some Scene {
        MenuBarExtra("ChristmasDesk", systemImage: "snowflake") {
            MenuBarView(model: model)
        }
        .menuBarExtraStyle(.window)
    }
}
