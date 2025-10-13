import SwiftUI
import FluidTransitions

/// View for configuring content and info panel alignments
struct AlignmentControlsView: View {
    @Binding var contentAlignment: TransitionAlignment
    @Binding var infoPanelAlignment: TransitionAlignment
    
    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                colors: [
                    Color(red: 0.1, green: 0.1, blue: 0.2),
                    Color(red: 0.2, green: 0.1, blue: 0.3),
                    Color(red: 0.1, green: 0.15, blue: 0.25)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            Form {
                Section("Content Position") {
                    VStack(spacing: 16) {
                        HStack(spacing: 16) {
                            VStack(spacing: 8) {
                                Text("Compact")
                                    .font(.caption.bold())
                                    .foregroundStyle(.blue)
                                alignmentGrid(selection: Binding(
                                    get: { contentAlignment.source },
                                    set: { contentAlignment = TransitionAlignment(source: $0, destination: contentAlignment.destination) }
                                ))
                            }
                            
                            VStack(spacing: 8) {
                                Text("Expanded")
                                    .font(.caption.bold())
                                    .foregroundStyle(.purple)
                                alignmentGrid(selection: Binding(
                                    get: { contentAlignment.destination },
                                    set: { contentAlignment = TransitionAlignment(source: contentAlignment.source, destination: $0) }
                                ))
                            }
                        }
                    }
                    .padding(.vertical, 8)
                }
                
                Section("Info Panel Position") {
                    VStack(spacing: 16) {
                        HStack(spacing: 16) {
                            VStack(spacing: 8) {
                                Text("Compact")
                                    .font(.caption.bold())
                                    .foregroundStyle(.blue)
                                alignmentGrid(selection: Binding(
                                    get: { infoPanelAlignment.source },
                                    set: { infoPanelAlignment = TransitionAlignment(source: $0, destination: infoPanelAlignment.destination) }
                                ))
                            }
                            
                            VStack(spacing: 8) {
                                Text("Expanded")
                                    .font(.caption.bold())
                                    .foregroundStyle(.purple)
                                alignmentGrid(selection: Binding(
                                    get: { infoPanelAlignment.destination },
                                    set: { infoPanelAlignment = TransitionAlignment(source: infoPanelAlignment.source, destination: $0) }
                                ))
                            }
                        }
                    }
                    .padding(.vertical, 8)
                }
            }
            .scrollContentBackground(.hidden)
        }
        .navigationTitle("Alignments")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.ultraThinMaterial, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
    }
    
    private func alignmentGrid(selection: Binding<Alignment>) -> some View {
        VStack(spacing: 6) {
            HStack(spacing: 6) {
                alignmentButton(selection, .topLeading, "↖︎")
                alignmentButton(selection, .top, "↑")
                alignmentButton(selection, .topTrailing, "↗︎")
            }
            HStack(spacing: 6) {
                alignmentButton(selection, .leading, "←")
                alignmentButton(selection, .center, "●")
                alignmentButton(selection, .trailing, "→")
            }
            HStack(spacing: 6) {
                alignmentButton(selection, .bottomLeading, "↙︎")
                alignmentButton(selection, .bottom, "↓")
                alignmentButton(selection, .bottomTrailing, "↘︎")
            }
        }
    }
    
    private func alignmentButton(_ selection: Binding<Alignment>, _ alignment: Alignment, _ label: String) -> some View {
        Button {
            selection.wrappedValue = alignment
        } label: {
            Text(label)
                .font(.title2)
                .frame(width: 44, height: 44)
                .background(selection.wrappedValue == alignment ? Color.blue : Color.secondary.opacity(0.2))
                .foregroundColor(selection.wrappedValue == alignment ? .white : .primary)
                .cornerRadius(6)
        }
        .buttonStyle(.plain)
    }
}

