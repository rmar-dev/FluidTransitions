import SwiftUI
import FluidTransitions

/// Picker for selecting expansion target
struct ExpansionTargetPicker: View {
    @Binding var expansionTarget: ExpansionTarget?
    @Binding var customWidth: CGFloat
    @Binding var customHeight: CGFloat
    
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
                Section {
                    Button {
                        expansionTarget = nil
                    } label: {
                        HStack {
                            Text("Natural Size")
                            Spacer()
                            if expansionTarget == nil {
                                Image(systemName: "checkmark")
                                    .foregroundStyle(.blue)
                            }
                        }
                    }
                    
                    Button {
                        expansionTarget = .fullView
                    } label: {
                        HStack {
                            Text("Full View")
                            Spacer()
                            if expansionTarget == .fullView {
                                Image(systemName: "checkmark")
                                    .foregroundStyle(.blue)
                            }
                        }
                    }
                    
                    Button {
                        expansionTarget = .fullScreen
                    } label: {
                        HStack {
                            Text("Full Screen")
                            Spacer()
                            if expansionTarget == .fullScreen {
                                Image(systemName: "checkmark")
                                    .foregroundStyle(.blue)
                            }
                        }
                    }
                    
                    Button {
                        expansionTarget = .custom(CGSize(width: customWidth, height: customHeight))
                    } label: {
                        HStack {
                            Text("Custom \(Int(customWidth))×\(Int(customHeight))")
                            Spacer()
                            if case .custom = expansionTarget {
                                Image(systemName: "checkmark")
                                    .foregroundStyle(.blue)
                            }
                        }
                    }
                }
                
                if case .custom = expansionTarget {
                    Section("Custom Size") {
                        Picker("Width", selection: $customWidth) {
                            ForEach(Array(stride(from: 200, through: 600, by: 50)), id: \.self) { width in
                                Text("\(Int(width))pt").tag(CGFloat(width))
                            }
                        }
                        .onChange(of: customWidth) {
                            expansionTarget = .custom(CGSize(width: customWidth, height: customHeight))
                        }
                        
                        Picker("Height", selection: $customHeight) {
                            ForEach(Array(stride(from: 300, through: 800, by: 50)), id: \.self) { height in
                                Text("\(Int(height))pt").tag(CGFloat(height))
                            }
                        }
                        .onChange(of: customHeight) {
                            expansionTarget = .custom(CGSize(width: customWidth, height: customHeight))
                        }
                    }
                }
            }
            .scrollContentBackground(.hidden)
        }
        .navigationTitle("Expansion Target")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.ultraThinMaterial, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
    }
}

