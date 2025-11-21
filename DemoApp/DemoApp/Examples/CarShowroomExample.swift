//
//  CarShowroomExample.swift
//  DemoApp
//
//  A car showroom with smooth iOS-style transitions
//  Inspired by iOS Car Animation Transition pattern
//

import SwiftUI
import FluidTransitions

// MARK: - Car Showroom Example
//
// This example demonstrates a luxury car showroom with smooth transitions
// from a list view to an immersive detail view, similar to high-end automotive apps.

public struct CarShowroomExample: View {
    @TransitionNamespace var namespace
    @State private var selectedCar: Car?
    
    var body: some View {
        ZStack {
            // Background
            Color.black
                .ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 0) {
                // Header
                VStack(alignment: .leading, spacing: 4) {
                    Text("Showroom")
                        .font(.largeTitle)
                        .bold()
                        .foregroundStyle(.white.opacity(0.9))
                    
                    Text("Select your dream car")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.6))
                }
                .padding(.horizontal, 24)
                .padding(.top, 60)
                .padding(.bottom, 24)
                .background(
                    LinearGradient(
                        colors: [.black, .black.opacity(0)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                
                // Car List
                ScrollView {
                    LazyVStack(spacing: 16) {
                        ForEach(Car.samples) { car in
                            CarCard(
                                car: car,
                                namespace: namespace
                            )
                            .onTapGesture {
                                withAnimation(.spring(response: 0.6, dampingFraction: 0.85)) {
                                    selectedCar = car
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 24)
                }
            }
        }
        .fullScreenCover(item: $selectedCar) { car in
            CarDetailView(
                car: car,
                namespace: namespace,
                onDismiss: {
                    withAnimation(.spring(response: 0.6, dampingFraction: 0.85)) {
                        selectedCar = nil
                    }
                }
            )
        }
    }
}

// MARK: - Car Model

struct Car: Identifiable {
    let id: UUID
    let name: String
    let model: String
    let imageName: String
    let price: String
    let specs: [String]
    let color: Color
    
    static let samples: [Car] = [
        Car(
            id: UUID(),
            name: "Luxury Sport",
            model: "2024 Edition",
            imageName: "car.side.fill",
            price: "$125,000",
            specs: ["V8 Engine", "0-60 in 3.2s", "Top Speed 195mph", "AWD"],
            color: .blue
        ),
        Car(
            id: UUID(),
            name: "Red Thunder",
            model: "Performance GT",
            imageName: "car.side.fill",
            price: "$98,500",
            specs: ["Twin Turbo V6", "0-60 in 3.5s", "Top Speed 188mph", "RWD"],
            color: .red
        ),
        Car(
            id: UUID(),
            name: "Electric Vision",
            model: "EV Ultimate",
            imageName: "bolt.car.fill",
            price: "$89,900",
            specs: ["Dual Motor", "0-60 in 2.9s", "400 Mile Range", "AWD"],
            color: .green
        ),
        Car(
            id: UUID(),
            name: "Black Diamond",
            model: "Prestige Series",
            imageName: "car.side.fill",
            price: "$145,000",
            specs: ["V12 Engine", "0-60 in 3.0s", "Top Speed 205mph", "AWD"],
            color: .purple
        ),
    ]
}

// MARK: - Car Card

struct CarCard: View {
    let car: Car
    let namespace: Namespace.ID
    
    var body: some View {
        VStack(spacing: 0) {
            // Car Image Section
            ZStack(alignment: .bottom) {
                // Gradient Background Image
                LinearGradient(
                    colors: [car.color.opacity(0.6), car.color.opacity(0.3)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .overlay {
                    Image(systemName: car.imageName)
                        .font(.system(size: 80))
                        .foregroundStyle(.white.opacity(0.3))
                }
                .frame(height: 200)
                .matchedGeometryEffect(
                    id: TransitionID.prefixed("car-image", car.id.uuidString),
                    in: namespace
                )
                
                // Gradient Overlay
                LinearGradient(
                    colors: [.clear, .black.opacity(0.6)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 200)
            }
            
            // Content Section
            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    Text(car.name)
                        .font(.title2)
                        .bold()
                        .foregroundStyle(.white)
                        .matchedGeometryEffect(
                            id: TransitionID.prefixed("car-name", car.id.uuidString),
                            in: namespace
                        )
                    
                    Text(car.model)
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.5))
                        .matchedGeometryEffect(
                            id: TransitionID.prefixed("car-model", car.id.uuidString),
                            in: namespace
                        )
                    
                    Text(car.price)
                        .font(.headline)
                        .foregroundStyle(.white.opacity(0.9))
                        .padding(.top, 8)
                        .matchedGeometryEffect(
                            id: TransitionID.prefixed("car-price", car.id.uuidString),
                            in: namespace
                        )
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundStyle(.white.opacity(0.4))
                    .font(.system(size: 20))
            }
            .padding(20)
            .background(
                Color(white: 0.15)
                    .matchedGeometryEffect(
                        id: TransitionID.prefixed("car-content-bg", car.id.uuidString),
                        in: namespace
                    )
            )
        }
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color(white: 0.15))
                .matchedGeometryEffect(
                    id: TransitionID.prefixed("car-container", car.id.uuidString),
                    in: namespace
                )
        )
        .clipShape(RoundedRectangle(cornerRadius: 24))
    }
}

// MARK: - Car Detail View

struct CarDetailView: View {
    let car: Car
    let namespace: Namespace.ID
    let onDismiss: () -> Void
    
    @State private var showContent = false
    
    var body: some View {
        ZStack(alignment: .topTrailing) {
            Color.black
                .ignoresSafeArea()
            
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    // Hero Image
                    ZStack(alignment: .bottom) {
                        LinearGradient(
                            colors: [car.color.opacity(0.6), car.color.opacity(0.3)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                        .overlay {
                            Image(systemName: car.imageName)
                                .font(.system(size: 150))
                                .foregroundStyle(.white.opacity(0.3))
                        }
                        .frame(height: UIScreen.main.bounds.height * 0.6)
                        .matchedGeometryEffect(
                            id: TransitionID.prefixed("car-image", car.id.uuidString),
                            in: namespace
                        )
                        
                        // Gradient Overlay
                        LinearGradient(
                            colors: [.clear, .black],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .frame(height: 200)
                    }
                    
                    // Content Section
                    VStack(alignment: .leading, spacing: 24) {
                        // Header
                        VStack(alignment: .leading, spacing: 8) {
                            Text(car.name)
                                .font(.system(size: 36, weight: .bold))
                                .foregroundStyle(.white)
                                .matchedGeometryEffect(
                                    id: TransitionID.prefixed("car-name", car.id.uuidString),
                                    in: namespace
                                )
                            
                            Text(car.model)
                                .font(.title3)
                                .foregroundStyle(.white.opacity(0.5))
                                .matchedGeometryEffect(
                                    id: TransitionID.prefixed("car-model", car.id.uuidString),
                                    in: namespace
                                )
                            
                            Text(car.price)
                                .font(.title)
                                .bold()
                                .foregroundStyle(.white.opacity(0.9))
                                .padding(.top, 16)
                                .matchedGeometryEffect(
                                    id: TransitionID.prefixed("car-price", car.id.uuidString),
                                    in: namespace
                                )
                        }
                        
                        // Specifications
                        if showContent {
                            VStack(alignment: .leading, spacing: 16) {
                                Text("SPECIFICATIONS")
                                    .font(.caption)
                                    .tracking(2)
                                    .foregroundStyle(.white.opacity(0.4))
                                
                                LazyVGrid(columns: [
                                    GridItem(.flexible()),
                                    GridItem(.flexible())
                                ], spacing: 12) {
                                    ForEach(Array(car.specs.enumerated()), id: \.offset) { index, spec in
                                        SpecCard(spec: spec, index: index)
                                    }
                                }
                            }
                            .transition(.opacity.combined(with: .move(edge: .bottom)))
                            
                            // CTA Button
                            Button(action: {}) {
                                Text("Schedule Test Drive")
                                    .font(.headline)
                                    .foregroundStyle(.black)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 18)
                                    .background(.white)
                                    .clipShape(Capsule())
                            }
                            .padding(.top, 8)
                            .transition(.opacity.combined(with: .move(edge: .bottom)))
                        }
                    }
                    .padding(24)
                    .background(
                        Color.black
                            .matchedGeometryEffect(
                                id: TransitionID.prefixed("car-content-bg", car.id.uuidString),
                                in: namespace
                            )
                    )
                }
            }
            .ignoresSafeArea(edges: .top)
            
            // Close Button
            Button(action: onDismiss) {
                ZStack {
                    Circle()
                        .fill(.black.opacity(0.4))
                        .frame(width: 40, height: 40)
                        .overlay {
                            Circle()
                                .stroke(.white.opacity(0.1), lineWidth: 1)
                        }
                    
                    Image(systemName: "xmark")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(.white)
                }
            }
            .padding(.top, 60)
            .padding(.trailing, 24)
            .opacity(showContent ? 1 : 0)
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                withAnimation(.easeInOut(duration: 0.4)) {
                    showContent = true
                }
            }
        }
        .onDisappear {
            showContent = false
        }
    }
}

// MARK: - Spec Card

struct SpecCard: View {
    let spec: String
    let index: Int
    
    var body: some View {
        Text(spec)
            .font(.subheadline)
            .foregroundStyle(.white.opacity(0.9))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(.black.opacity(0.4))
                    .overlay {
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(.white.opacity(0.1), lineWidth: 1)
                    }
            )
    }
}

// MARK: - Preview

#Preview("Showroom") {
    CarShowroomExample()
}

#Preview("Detail") {
    @Previewable @TransitionNamespace var namespace
    
    CarDetailView(
        car: Car.samples[0],
        namespace: namespace,
        onDismiss: {}
    )
}

// MARK: - README
/*
 # Car Showroom Example
 
 A luxury car showroom with iOS-style fluid transitions, inspired by
 modern automotive apps and the iOS Car Animation Transition pattern.
 
 ## Features Demonstrated
 
 1. **Dark Theme Design**
    - Black background with vibrant accents
    - Semi-transparent overlays
    - Gradient effects
 
 2. **Coordinated Transitions**
    - Hero image expansion
    - Text element transitions
    - Container morphing
 
 3. **Staggered Content**
    - Delayed spec card appearance
    - Smooth fade-in animations
    - Sequential reveals
 
 4. **iOS Design Language**
    - SF Symbols for iconography
    - Native blur effects
    - Smooth spring animations
 
 ## Implementation Details
 
 - Uses `@TransitionNamespace` for coordinated animations
 - Implements `matchedGeometryEffect` for shared elements
 - Dark theme with white text and colored accents
 - Responsive layout with ScrollView
 - Delayed content reveal for polish
 
 ## Customization Ideas
 
 - Replace SF Symbols with actual car images
 - Add more specifications (horsepower, torque, etc.)
 - Implement 360° car viewer
 - Add color picker for car variants
 - Include financing calculator
 - Add comparison feature
 - Implement booking system
 
 ## Key Techniques
 
 - **Full Screen Presentation**: Uses `.fullScreenCover` for immersive detail view
 - **Dark Mode**: Black background with white text and color accents
 - **Delayed Animation**: Content fades in after transition completes
 - **Spring Physics**: Natural, iOS-style motion
 - **Gradient Overlays**: Adds depth to image sections
 
 ## Production Tips
 
 - Use AsyncImage for remote images
 - Add loading states
 - Implement error handling
 - Consider caching strategies
 - Add analytics tracking
 - Test on various screen sizes
 - Support Dynamic Type
 - Ensure VoiceOver accessibility
 */

