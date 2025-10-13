import SwiftUI

/// Section demonstrating navigation behavior with smart gestures
struct NavigationDemoSection: View {
    @Binding var navigationPath: NavigationPath
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Navigation Demo")
                    .font(.headline)
                Spacer()
                Text("Depth: \(navigationPath.count)")
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.blue.opacity(0.2))
                    .cornerRadius(8)
            }
            
            Text("Navigate deeper to see how left edge gesture is automatically disabled")
                .font(.caption)
                .foregroundStyle(.secondary)
            
            Button {
                navigationPath.append("Level \(navigationPath.count + 1)")
            } label: {
                HStack {
                    Image(systemName: "arrow.right.circle.fill")
                    Text("Push Next Level")
                    Spacer()
                    Image(systemName: "chevron.right")
                }
                .padding()
                .background(Color.blue)
                .foregroundStyle(.white)
                .cornerRadius(12)
            }
            .navigationDestination(for: String.self) { level in
                DeepNavigationView(navigationPath: $navigationPath, level: level)
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
        .padding(.horizontal)
    }
}

/// View showing deep navigation level details
struct DeepNavigationView: View {
    @Binding var navigationPath: NavigationPath
    let level: String
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Level indicator
                VStack(spacing: 8) {
                    Text(level)
                        .font(.largeTitle.bold())
                    
                    Text("Navigation Depth: \(navigationPath.count)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.blue.opacity(0.1))
                .cornerRadius(16)
                
                // Status card
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: "info.circle.fill")
                            .foregroundStyle(.blue)
                        Text("Gesture Status")
                            .font(.headline)
                        Spacer()
                    }
                    
                    GestureStatusRow(
                        edge: "Left edge",
                        status: navigationPath.isEmpty ? "Active" : "Disabled",
                        isActive: navigationPath.isEmpty
                    )
                    GestureStatusRow(edge: "Right edge", status: "Active", isActive: true)
                    GestureStatusRow(edge: "Top edge", status: "Active", isActive: true)
                    GestureStatusRow(edge: "Bottom edge", status: "Active", isActive: true)
                }
                .padding()
                .background(Color(.secondarySystemBackground))
                .cornerRadius(16)
                
                // Action buttons
                VStack(spacing: 12) {
                    Button {
                        navigationPath.append("Level \(navigationPath.count + 1)")
                    } label: {
                        HStack {
                            Image(systemName: "arrow.right.circle.fill")
                            Text("Push Deeper")
                            Spacer()
                            Image(systemName: "chevron.right")
                        }
                        .padding()
                        .background(Color.blue)
                        .foregroundStyle(.white)
                        .cornerRadius(12)
                    }
                    
                    Button {
                        navigationPath.removeLast()
                    } label: {
                        HStack {
                            Image(systemName: "arrow.left.circle.fill")
                            Text("Pop Back")
                            Spacer()
                            Image(systemName: "chevron.left")
                        }
                        .padding()
                        .background(Color(.secondarySystemBackground))
                        .foregroundStyle(.blue)
                        .cornerRadius(12)
                    }
                    
                    if navigationPath.count > 1 {
                        Button {
                            navigationPath.removeLast(navigationPath.count)
                        } label: {
                            HStack {
                                Image(systemName: "arrow.uturn.left.circle.fill")
                                Text("Pop to Root")
                                Spacer()
                            }
                            .padding()
                            .background(Color(.secondarySystemBackground))
                            .foregroundStyle(.orange)
                            .cornerRadius(12)
                        }
                    }
                }
            }
            .padding()
        }
        .navigationTitle(level)
        .navigationBarTitleDisplayMode(.inline)
    }
}

