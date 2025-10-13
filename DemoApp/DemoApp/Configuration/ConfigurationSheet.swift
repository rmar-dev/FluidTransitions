import SwiftUI
import FluidTransitions

/// Configuration sheet for transition settings
struct ConfigurationSheet: View {
    // Display
    @Binding var showText: Bool
    @Binding var showInfoPanel: Bool
    @Binding var showDebug: Bool
    
    // Expansion
    @Binding var expansionMode: ExpansionMode
    @Binding var expansionTarget: ExpansionTarget?
    @Binding var customWidth: CGFloat
    @Binding var customHeight: CGFloat
    
    // Sizes
    @Binding var containerWidth: CGFloat
    @Binding var containerHeight: CGFloat
    @Binding var cardWidth: CGFloat
    @Binding var cardHeight: CGFloat
    
    // Info Panel
    @Binding var infoPanelVisibility: ContentVisibility
    @Binding var infoPanelSpacing: CGFloat
    @Binding var infoPanelAlignment: TransitionAlignment
    
    // Hero Content
    @Binding var heroIconScale: CGFloat
    @Binding var heroTextScale: CGFloat
    @Binding var contentAlignment: TransitionAlignment
    
    // Animation
    @Binding var animationDuration: Double
    
    // Debug
    @Binding var logLevel: FTLogger.Level
    
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background gradient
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
                    // MARK: - Display Section
                    Section {
                        Toggle("Show Hero Text", isOn: $showText)
                        Toggle("Show Info Panel", isOn: $showInfoPanel)
                        Toggle("Debug Visualization", isOn: $showDebug)
                    } header: {
                        Label("Display", systemImage: "eye")
                    }
                    
                    // MARK: - Expansion Section
                    Section {
                        Picker("Mode", selection: $expansionMode) {
                            Text("Push Content").tag(ExpansionMode.pushContent)
                            Text("Overlay").tag(ExpansionMode.overlay)
                        }
                        .disabled(expansionTarget == .fullScreen)
                        
                        if expansionTarget == .fullScreen {
                            Text("Full Screen forces Overlay mode")
                                .font(.caption)
                                .foregroundStyle(.orange)
                        }
                        
                        NavigationLink {
                            ExpansionTargetPicker(
                                expansionTarget: $expansionTarget,
                                customWidth: $customWidth,
                                customHeight: $customHeight
                            )
                        } label: {
                            HStack {
                                Text("Target")
                                Spacer()
                                Text(expansionTarget?.displayName ?? "Natural Size")
                                    .foregroundStyle(.secondary)
                            }
                        }
                    } header: {
                        Label("Expansion", systemImage: "arrow.up.left.and.arrow.down.right")
                    }
                    
                    // MARK: - Sizes Section
                    Section {
                        // Card Size
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Card (Collapsed)")
                                .font(.subheadline.bold())
                            
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("Width")
                                    Spacer()
                                    Text("\(Int(cardWidth))pt")
                                        .foregroundStyle(.secondary)
                                        .monospacedDigit()
                                }
                                Slider(value: $cardWidth, in: 100...400, step: 10)
                            }
                            
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("Height")
                                    Spacer()
                                    Text("\(Int(cardHeight))pt")
                                        .foregroundStyle(.secondary)
                                        .monospacedDigit()
                                }
                                Slider(value: $cardHeight, in: 80...300, step: 10)
                            }
                            
                            Button("Reset to 200×120") {
                                cardWidth = 200
                                cardHeight = 120
                            }
                            .font(.caption)
                            .foregroundStyle(.blue)
                        }
                        
                        Divider()
                        
                        // Container Size
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Container (Test Frame)")
                                .font(.subheadline.bold())
                            
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("Width")
                                    Spacer()
                                    Text("\(Int(containerWidth))pt")
                                        .foregroundStyle(.secondary)
                                        .monospacedDigit()
                                }
                                Slider(value: $containerWidth, in: 200...500, step: 10)
                            }
                            
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("Height")
                                    Spacer()
                                    Text("\(Int(containerHeight))pt")
                                        .foregroundStyle(.secondary)
                                        .monospacedDigit()
                                }
                                Slider(value: $containerHeight, in: 120...500, step: 10)
                            }
                            
                            Button("Reset to 300×300") {
                                containerWidth = 300
                                containerHeight = 300
                            }
                            .font(.caption)
                            .foregroundStyle(.blue)
                        }
                    } header: {
                        Label("Sizes", systemImage: "ruler")
                    }
                    
                    // MARK: - Hero Content Section
                    Section {
                        VStack(alignment: .leading, spacing: 12) {
                            // Icon Scale
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("Icon Scale")
                                    Spacer()
                                    Text(String(format: "%.2f×", heroIconScale))
                                        .foregroundStyle(.secondary)
                                        .monospacedDigit()
                                }
                                Slider(value: $heroIconScale, in: 0.1...3.0, step: 0.1)
                                HStack {
                                    Text("0.1×").font(.caption).foregroundStyle(.secondary)
                                    Spacer()
                                    Button("Reset") { heroIconScale = 1.0 }
                                        .font(.caption)
                                        .buttonStyle(.bordered)
                                    Spacer()
                                    Text("3.0×").font(.caption).foregroundStyle(.secondary)
                                }
                            }
                            
                            Divider()
                            
                            // Text Scale
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("Text Scale")
                                    Spacer()
                                    Text(String(format: "%.2f×", heroTextScale))
                                        .foregroundStyle(.secondary)
                                        .monospacedDigit()
                                }
                                Slider(value: $heroTextScale, in: 0.1...3.0, step: 0.1)
                                HStack {
                                    Text("0.1×").font(.caption).foregroundStyle(.secondary)
                                    Spacer()
                                    Button("Reset") { heroTextScale = 1.0 }
                                        .font(.caption)
                                        .buttonStyle(.bordered)
                                    Spacer()
                                    Text("3.0×").font(.caption).foregroundStyle(.secondary)
                                }
                            }
                            
                            Divider()
                            
                            // Reset Both
                            Button {
                                heroIconScale = 1.0
                                heroTextScale = 1.0
                            } label: {
                                HStack {
                                    Image(systemName: "arrow.counterclockwise")
                                    Text("Reset Both to 1.0×")
                                }
                                .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.bordered)
                        }
                        
                        NavigationLink {
                            AlignmentControlsView(
                                contentAlignment: $contentAlignment,
                                infoPanelAlignment: $infoPanelAlignment
                            )
                        } label: {
                            Text("Hero Alignment")
                        }
                    } header: {
                        Label("Hero Content", systemImage: "star.fill")
                    }
                    
                    // MARK: - Info Panel Section
                    Section {
                        Picker("Visibility", selection: $infoPanelVisibility) {
                            Text("Source Only").tag(ContentVisibility.sourceOnly)
                            Text("Destination Only").tag(ContentVisibility.destinationOnly)
                            Text("Always").tag(ContentVisibility.always)
                            Text("Never").tag(ContentVisibility.never)
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("Spacing")
                                Spacer()
                                Text("\(Int(infoPanelSpacing))pt")
                                    .foregroundStyle(.secondary)
                                    .monospacedDigit()
                            }
                            Slider(value: $infoPanelSpacing, in: 0...50, step: 2)
                        }
                        
                        NavigationLink {
                            AlignmentControlsView(
                                contentAlignment: $contentAlignment,
                                infoPanelAlignment: $infoPanelAlignment
                            )
                        } label: {
                            Text("Info Panel Alignment")
                        }
                    } header: {
                        Label("Info Panel", systemImage: "info.circle")
                    }
                    
                    // MARK: - Animation Section
                    Section {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("Duration")
                                Spacer()
                                Text(String(format: "%.2f", animationDuration))
                                    .foregroundStyle(.secondary)
                                    .monospacedDigit()
                                Text("sec")
                                    .foregroundStyle(.secondary)
                            }
                            Slider(value: $animationDuration, in: 0.2...2.0, step: 0.1)
                            HStack {
                                Text("0.2s").font(.caption).foregroundStyle(.secondary)
                                Spacer()
                                Button("Reset") { animationDuration = 0.6 }
                                    .font(.caption)
                                    .buttonStyle(.bordered)
                                Spacer()
                                Text("2.0s").font(.caption).foregroundStyle(.secondary)
                            }
                        }
                    } header: {
                        Label("Animation", systemImage: "waveform")
                    }
                    
                    // MARK: - Debug Section
                    Section {
                        Picker("Log Level", selection: $logLevel) {
                            Text("Verbose").tag(FTLogger.Level.verbose)
                            Text("Debug").tag(FTLogger.Level.debug)
                            Text("Info").tag(FTLogger.Level.info)
                            Text("Warning").tag(FTLogger.Level.warning)
                            Text("Error").tag(FTLogger.Level.error)
                            Text("None").tag(FTLogger.Level.none)
                        }
                    } header: {
                        Label("Debug", systemImage: "ant")
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Configuration")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundStyle(.white)
                }
            }
            .toolbarBackground(.ultraThinMaterial, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
        }
    }
}
