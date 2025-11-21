//
//  ContentView.swift
//  DemoApp
//
//  FluidTransitions Demo App - Sprint 2
//

import SwiftUI
import FluidTransitions

struct ContentView: View {
    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                            .font(.title2)
                        
                        VStack(alignment: .leading) {
                            Text("FluidTransitions")
                                .font(.headline)
                            Text("v\(FluidTransitions.version)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 8)
                }
                
                Section("Getting Started") {
                    NavigationLink {
                        BasicMatchedTransition()
                            .automaticBackNavigation()
                    } label: {
                        ExampleRow(
                            icon: "square.fill",
                            title: "Basic Matched Transition",
                            description: "Simple card expansion",
                            color: .blue
                        )
                    }
                    
                    NavigationLink {
                        MultipleMatchedViews()
                            .automaticBackNavigation()
                    } label: {
                        ExampleRow(
                            icon: "square.stack.fill",
                            title: "Multiple Matched Views",
                            description: "Animate multiple elements together",
                            color: .purple
                        )
                    }
                    
                    NavigationLink {
                        DebugTransitionExample()
                            .automaticBackNavigation()
                    } label: {
                        ExampleRow(
                            icon: "ladybug.fill",
                            title: "Debug Visualization",
                            description: "Visual debugging tools",
                            color: .orange
                        )
                    }
                }
                
                Section("Navigation Patterns") {
                    NavigationLink {
                        ListToDetailExample()
                            .automaticBackNavigation()
                    } label: {
                        ExampleRow(
                            icon: "list.bullet.rectangle",
                            title: "List to Detail",
                            description: "List item expansion",
                            color: .green
                        )
                    }
                    
                    NavigationLink {
                        NavigationTransitionExample()
                            .automaticBackNavigation()
                    } label: {
                        ExampleRow(
                            icon: "arrow.right.circle.fill",
                            title: "Navigation Transitions",
                            description: "NavigationStack integration",
                            color: .teal
                        )
                    }
                }
                
                Section("Media Examples") {
                    NavigationLink {
                        PhotoGalleryExample()
                            .automaticBackNavigation()
                    } label: {
                        ExampleRow(
                            icon: "photo.on.rectangle",
                            title: "Photo Gallery",
                            description: "Grid layout with expansions",
                            color: .pink
                        )
                    }
                    
                    NavigationLink {
                        CarShowroomExample()
                            .automaticBackNavigation()
                    } label: {
                        ExampleRow(
                            icon: "car.side.fill",
                            title: "Car Showroom",
                            description: "Luxury car showroom with dark theme",
                            color: .indigo
                        )
                    }
                }
                
                Section("Advanced Gestures") {
                    NavigationLink {
                        SmartGesturesDemo()
                    } label: {
                        ExampleRow(
                            icon: "hand.draw.fill",
                            title: "Smart Edge Gestures",
                            description: "Multi-directional swipes with ScrollView cooperation",
                            color: .cyan
                        )
                    }
                }
                
                Section("About") {
                    HStack {
                        Text("Framework Version")
                        Spacer()
                        Text(FluidTransitions.version)
                            .foregroundStyle(.secondary)
                    }
                    
                    HStack {
                        Text("Build")
                        Spacer()
                        Text("\(FluidTransitions.build)")
                            .foregroundStyle(.secondary)
                    }
                    
                    Link(destination: URL(string: "https://github.com")!) {
                        HStack {
                            Image(systemName: "link")
                            Text("GitHub Repository")
                            Spacer()
                            Image(systemName: "arrow.up.forward")
                                .font(.caption)
                        }
                    }
                }
            }
            .navigationTitle("FluidTransitions")
        }
    }
}

struct ExampleRow: View {
    let icon: String
    let title: String
    let description: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(.white)
                .frame(width: 40, height: 40)
                .background(color.gradient)
                .cornerRadius(8)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.body)
                
                Text(description)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    ContentView()
}
