import SwiftUI

/// Product model for List-to-Detail example
struct Product: Identifiable {
    let id: UUID
    let name: String
    let category: String
    let price: Double
    let description: String
    let color: Color
    let rating: Double
    
    static let samples: [Product] = [
        Product(
            id: UUID(),
            name: "Swift Essentials",
            category: "Books",
            price: 29.99,
            description: "Master the fundamentals of Swift programming with this comprehensive guide.",
            color: .blue,
            rating: 4.8
        ),
        Product(
            id: UUID(),
            name: "SwiftUI Pro",
            category: "Books",
            price: 39.99,
            description: "Advanced SwiftUI techniques and patterns for building production-ready apps.",
            color: .purple,
            rating: 4.9
        ),
        Product(
            id: UUID(),
            name: "iOS Design Kit",
            category: "Design",
            price: 49.99,
            description: "Professional design resources and templates for iOS apps.",
            color: .pink,
            rating: 4.7
        ),
        Product(
            id: UUID(),
            name: "Animation Toolkit",
            category: "Tools",
            price: 24.99,
            description: "Essential tools for creating stunning animations in SwiftUI.",
            color: .orange,
            rating: 4.6
        ),
        Product(
            id: UUID(),
            name: "Code Editor Theme",
            category: "Themes",
            price: 9.99,
            description: "Beautiful color scheme for Xcode. Easy on the eyes.",
            color: .green,
            rating: 4.5
        ),
    ]
}

