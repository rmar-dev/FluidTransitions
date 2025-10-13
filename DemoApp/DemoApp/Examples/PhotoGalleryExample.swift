import SwiftUI
import FluidTransitions

/// Model for photos in the gallery
struct Photo: Identifiable {
    let id = UUID()
    let name: String
    let color: Color
    let icon: String
}

/// Example demonstrating a photo gallery with expand transitions.
///
/// This example shows:
/// - Grid layout with LazyVGrid
/// - Photo thumbnail to full-screen transitions
/// - Full screen cover presentations
/// - Complex layout transformations
struct PhotoGalleryExample: View {
    @TransitionNamespace var photos
    @State private var selectedPhoto: Photo?
    
    private let samplePhotos = [
        Photo(name: "Sunset", color: .orange, icon: "sun.max.fill"),
        Photo(name: "Ocean", color: .blue, icon: "water.waves"),
        Photo(name: "Forest", color: .green, icon: "tree.fill"),
        Photo(name: "Mountain", color: .gray, icon: "mountain.2.fill"),
        Photo(name: "Desert", color: .yellow, icon: "sun.haze.fill"),
        Photo(name: "City", color: .purple, icon: "building.2.fill"),
        Photo(name: "Beach", color: .cyan, icon: "beach.umbrella.fill"),
        Photo(name: "Snow", color: .white, icon: "snowflake"),
        Photo(name: "Aurora", color: .mint, icon: "moon.stars.fill"),
    ]
    
    let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]
    
    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(samplePhotos) { photo in
                    PhotoThumbnail(photo: photo)
                        .matchedTransition(id: .item(photo.id), in: photos)
                        .onTapGesture {
                            withAnimation(.spring(duration: 0.5, bounce: 0.2)) {
                                selectedPhoto = photo
                            }
                        }
                }
            }
            .padding()
        }
        .navigationTitle("Photo Gallery")
        .fullScreenCover(item: $selectedPhoto) { photo in
            PhotoDetailView(photo: photo, namespace: photos, isSource: false)
        }
    }
}

struct PhotoThumbnail: View {
    let photo: Photo
    
    var body: some View {
        RoundedRectangle(cornerRadius: 12)
            .fill(photo.color.gradient)
            .aspectRatio(1, contentMode: .fill)
            .overlay {
                VStack(spacing: 8) {
                    Image(systemName: photo.icon)
                        .font(.title2)
                        .foregroundStyle(.white)
                    
                    Text(photo.name)
                        .font(.caption.bold())
                        .foregroundStyle(.white)
                }
            }
            .shadow(color: photo.color.opacity(0.3), radius: 8, x: 0, y: 4)
    }
}

struct PhotoDetailView: View {
    let photo: Photo
    let namespace: Namespace.ID
    let isSource: Bool
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            VStack {
                // Close button
                HStack {
                    Spacer()
                    Button {
                        withAnimation(.spring(duration: 0.5, bounce: 0.2)) {
                            dismiss()
                        }
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title)
                            .foregroundStyle(.white)
                            .padding()
                            .background(.black.opacity(0.3))
                            .clipShape(Circle())
                    }
                }
                .padding()
                
                Spacer()
                
                // Main photo
                VStack(spacing: 24) {
                    RoundedRectangle(cornerRadius: 24)
                        .fill(photo.color.gradient)
                        .frame(maxWidth: .infinity)
                        .aspectRatio(1, contentMode: .fit)
                        .matchedTransition(id: .item(photo.id), in: namespace, isSource: isSource)
                        .overlay {
                            VStack(spacing: 16) {
                                Image(systemName: photo.icon)
                                    .font(.system(size: 80))
                                    .foregroundStyle(.white)
                                
                                Text(photo.name)
                                    .font(.largeTitle.bold())
                                    .foregroundStyle(.white)
                            }
                        }
                        .shadow(color: photo.color.opacity(0.5), radius: 30, x: 0, y: 15)
                    
                    // Photo info
                    VStack(spacing: 12) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(photo.name)
                                    .font(.title2.bold())
                                    .foregroundStyle(.white)
                                
                                Text("Tap anywhere to close")
                                    .font(.caption)
                                    .foregroundStyle(.white.opacity(0.7))
                            }
                            
                            Spacer()
                            
                            Image(systemName: "heart")
                                .font(.title2)
                                .foregroundStyle(.white.opacity(0.7))
                                .padding()
                                .background(.white.opacity(0.1))
                                .clipShape(Circle())
                        }
                        .padding()
                        .background(.white.opacity(0.1))
                        .cornerRadius(16)
                    }
                    .padding(.horizontal)
                }
                
                Spacer()
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            withAnimation(.spring(duration: 0.5, bounce: 0.2)) {
                dismiss()
            }
        }
    }
}

#Preview {
    NavigationStack {
        PhotoGalleryExample()
    }
}

