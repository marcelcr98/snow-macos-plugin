import SwiftUI

@MainActor
final class ChristmasDeskModel: ObservableObject {
    @Published var snowEnabled = true
    @Published var snowAmount: Double = 140
    @Published var snowSpeed: Double = 1.0
    @Published var windowSnowEnabled = true
}
