//
//  ResultsView.swift
//  SumFlip
//
//  Created by Carlvensky St Fleur on 11/22/26.
//


import SwiftUI

struct ResultsView: View {
    @Environment(\.colorScheme) private var colorScheme
    let score: Int
    let matches: Int
    let attempts: Int
    let onPlayAgain: () -> Void
    let onHome: () -> Void

    private var accuracy: Int {
        guard attempts > 0 else {
            return 0
        }

        return Int(
            Double(matches) / Double(attempts) * 100
        )
    }

    var body: some View {
        VStack(spacing: 25) {
            Spacer()

            Image(systemName: "trophy.fill")
                .font(.system(size: 80))
                .foregroundStyle(Color(red: 209/255.0, green: 166/255.0, blue: 68/255.0))

            Text("Game Over!")
                .font(.largeTitle)
                .bold()

            Text("Final Score")
                .font(.title2)

            Text("\(score)")
                .font(.system(size: 65, weight: .bold))
                .foregroundStyle(colorScheme == .dark ? Color(red: 209/255.0, green: 166/255.0, blue: 68/255.0) : Color(red: 8/255.0, green: 30/255.0, blue: 63/255.0))

            VStack(spacing: 15) {
                HStack {
                    Text("Correct Matches")
                    Spacer()
                    Text("\(matches)")
                        .bold()
                }

                Divider()

                HStack {
                    Text("Total Attempts")
                    Spacer()
                    Text("\(attempts)")
                        .bold()
                }

                Divider()

                HStack {
                    Text("Accuracy")
                    Spacer()
                    Text("\(accuracy)%")
                        .bold()
                }
            }
            .padding(20)
            .background(
                Color.gray.opacity(0.1)
            )
            .clipShape(
                RoundedRectangle(cornerRadius: 15)
            )

            Button {
                onPlayAgain()
            } label: {
                Text("Play Again")
                    .font(.headline)
                    .foregroundStyle(Color(red: 8/255.0, green: 30/255.0, blue: 63/255.0))
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(red: 209/255.0, green: 166/255.0, blue: 68/255.0), in: RoundedRectangle(cornerRadius: 12))
            }
            .buttonStyle(.plain)

            Button {
                onHome()
            } label: {
                Text("Home")
                    .frame(maxWidth: .infinity)
                    .padding()
            }
            .buttonStyle(.bordered)
            .tint(colorScheme == .dark ? Color(red: 209/255.0, green: 166/255.0, blue: 68/255.0) : Color(red: 8/255.0, green: 30/255.0, blue: 63/255.0))

            Spacer()
        }
        .padding(25)
    }
}
