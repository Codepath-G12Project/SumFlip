//
//  GameSetupView.swift
//  SumFlip
//
//  Created by Carlvensky St Fleur on 11/22/26.
//

import SwiftUI

struct GameSetupView: View {
    @Environment(\.colorScheme) private var colorScheme
    @State private var operation = "Addition"
    @State private var difficulty = "Easy"

    private let operations = [
        "Addition",
        "Subtraction",
        "Multiplication",
        "Division"
    ]

    private let difficulties = [
        "Easy",
        "Medium",
        "Hard"
    ]

    var body: some View {
        VStack(spacing: 25) {
            Text("Game Setup")
                .font(.largeTitle)
                .bold()

            VStack(alignment: .leading, spacing: 12) {
                Text("Math Operation")
                    .font(.headline)

                Picker("Operation", selection: $operation) {
                    ForEach(operations, id: \.self) { item in
                        Text(item)
                    }
                }
                .pickerStyle(.menu)
                .tint(colorScheme == .dark ? Color(red: 209/255.0, green: 166/255.0, blue: 68/255.0) : Color(red: 8/255.0, green: 30/255.0, blue: 63/255.0))
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            VStack(alignment: .leading, spacing: 12) {
                Text("Difficulty")
                    .font(.headline)

                Picker("Difficulty", selection: $difficulty) {
                    ForEach(difficulties, id: \.self) { item in
                        Text(item)
                    }
                }
                .pickerStyle(.segmented)
            }

            Text("Start with 60 seconds. Every correct match earns 10 points and adds 5 seconds.")
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            NavigationLink(value: SumFlipRoute.game(
                operation: operation,
                difficulty: difficulty
            )) {
                Text("Start Game")
                    .font(.headline)
                    .foregroundStyle(Color(red: 8/255.0, green: 30/255.0, blue: 63/255.0))
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(red: 209/255.0, green: 166/255.0, blue: 68/255.0), in: RoundedRectangle(cornerRadius: 12))
            }
            .buttonStyle(.plain)

            Spacer()
        }
        .padding()
        .navigationTitle("Setup")
    }
}
