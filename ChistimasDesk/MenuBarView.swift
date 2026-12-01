import SwiftUI
import AppKit

struct MenuBarView: View {
    @ObservedObject var model: ChristmasDeskModel

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("ChristmasDesk", systemImage: "snowflake").font(.headline)
            Divider()
            Toggle("Falling snow", isOn: $model.snowEnabled)
            Toggle("Snow on window tops", isOn: $model.windowSnowEnabled)

            VStack(alignment: .leading) {
                HStack {
                    Text("Snow amount")
                    Spacer()
                    Text("\(Int(model.snowAmount))").monospacedDigit().foregroundStyle(.secondary)
                }
                Slider(value: $model.snowAmount, in: 20...260, step: 10).disabled(!model.snowEnabled)
            }

            VStack(alignment: .leading) {
                HStack {
                    Text("Snow speed")
                    Spacer()
                    Text(String(format: "%.1fx", model.snowSpeed)).monospacedDigit().foregroundStyle(.secondary)
                }
                Slider(value: $model.snowSpeed, in: 0.3...2.5, step: 0.1).disabled(!model.snowEnabled)
            }

            Divider()
            Button("Quit ChristmasDesk") { NSApplication.shared.terminate(nil) }
                .keyboardShortcut("q")
        }
        .padding(16)
        .frame(width: 285)
    }
}
