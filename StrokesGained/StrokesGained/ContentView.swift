import SwiftData
import SwiftUI

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<Round> { !$0.isComplete },
           sort: \Round.date, order: .reverse) private var activeRounds: [Round]

    var body: some View {
        TabView {
            RoundListView()
                .tabItem {
                    Label("Rounds", systemImage: "list.bullet")
                }

            if let activeRound = activeRounds.first {
                ActiveRoundView(round: activeRound)
                    .tabItem {
                        Label("Play", systemImage: "figure.golf")
                    }
            }
        }
    }
}
