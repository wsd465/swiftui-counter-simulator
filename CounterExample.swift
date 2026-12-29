import SwiftUI

struct Counter {
    private(set) var value = 0
    mutating func add() { value += 1 }
    mutating func clear() { value = 0 }
}

struct CounterView: View {
    @State private var counter = Counter()
    @State private var phase = 0
    private let smokeTest = ProcessInfo.processInfo.arguments.contains("--check-counter")

    var body: some View {
        VStack(spacing: 20) {
            Text("Counter").font(.headline)
            Text(String(counter.value)).font(.largeTitle.monospacedDigit())
            HStack {
                Button("Add") { counter.add() }
                Button("Reset") { counter.clear() }
            }.buttonStyle(.bordered)
        }
        .padding()
        .onAppear {
            guard smokeTest, phase == 0, counter.value == 0 else { return }
            phase = 1
            counter.add()
        }
        .onChange(of: counter.value) { previous, current in
            guard smokeTest else { return }
            if phase == 1 && previous == 0 && current == 1 {
                phase = 2
                counter.clear()
            } else if phase == 2 && previous == 1 && current == 0 {
                phase = 3
                let marker = URL.documentsDirectory.appending(path: "counter-check.txt")
                do {
                    try "0 -> 1 -> 0".write(to: marker, atomically: true, encoding: .utf8)
                } catch {
                    print("Could not save counter state: \(error)")
                }
            }
        }
    }
}

@main
struct CounterExample: App {
    var body: some Scene {
        WindowGroup { CounterView() }
    }
}
