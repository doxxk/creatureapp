import SwiftUI
import SwiftData

struct CreatureCollectionView: View {
    @Query private var creatures: [Creature]

    private var creature: Creature? { creatures.first }

    var body: some View {
        NavigationStack {
            List {
                if let creature {
                    ForEach(CreatureSpecies.allCases) { species in
                        HStack {
                            CreatureView(species: species, bodyState: BodyState(fatAxis: 0, toneAxis: 1))
                                .frame(width: 60, height: 60)
                                .opacity(creature.isUnlocked(species) ? 1 : 0.25)

                            VStack(alignment: .leading) {
                                Text(species.displayName).font(.headline)
                                Text(species.unlockDescription)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()

                            if creature.isUnlocked(species) {
                                if creature.species == species {
                                    Text("Active").font(.caption).foregroundStyle(.green)
                                } else {
                                    Button("Select") { creature.species = species }
                                        .buttonStyle(.bordered)
                                }
                            } else {
                                Image(systemName: "lock.fill").foregroundStyle(.secondary)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .navigationTitle("Creatures")
        }
    }
}
