import SwiftUI

struct EnergyCheckinView: View {
    @Binding var selectedEnergy: Int
    @Environment(\.dismiss) private var dismiss
    
    let energyLevels = [
        (1, "Low", "🔋", "Focus on the floor (Seeds only)."),
        (2, "Medium", "🔋🔋", "Standard goals are reachable."),
        (3, "High", "🔋🔋🔋", "Ready to Bloom!")
    ]
    
    var body: some View {
        ZStack {
            Color(hex: "#0F172A").ignoresSafeArea()
            
            VStack(spacing: 32) {
                VStack(spacing: 8) {
                    Text("How's your brain today?")
                        .font(.title2.bold())
                        .foregroundStyle(.white)
                    Text("Be honest. We'll adjust the floor.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                
                VStack(spacing: 16) {
                    ForEach(energyLevels, id: \.0) { level, label, icon, desc in
                        Button {
                            selectedEnergy = level
                            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                            dismiss()
                        } label: {
                            HStack(spacing: 20) {
                                Text(icon).font(.system(size: 40))
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(label).font(.headline).foregroundStyle(.white)
                                    Text(desc).font(.caption).foregroundStyle(.secondary)
                                }
                                
                                Spacer()
                                
                                if selectedEnergy == level {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.title2)
                                        .foregroundStyle(.blue)
                                }
                            }
                            .padding(20)
                            .frame(maxWidth: .infinity)
                            .background(selectedEnergy == level ? Color.blue.opacity(0.1) : Color.white.opacity(0.05))
                            .clipShape(RoundedRectangle(cornerRadius: 24))
                            .overlay(
                                RoundedRectangle(cornerRadius: 24)
                                    .stroke(selectedEnergy == level ? Color.blue.opacity(0.5) : Color.clear, lineWidth: 2)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(24)
        }
    }
}

#Preview {
    EnergyCheckinView(selectedEnergy: .constant(2))
}
