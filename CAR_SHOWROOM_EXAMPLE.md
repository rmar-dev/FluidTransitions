# Car Showroom Example

## Overview

A luxury car showroom example added to the FluidTransitions demo app, inspired by the iOS Car Animation Transition pattern. This example demonstrates smooth, iOS-style transitions with a dark theme and modern design language.

## Files Added

### CarShowroomExample.swift
Location: `FluidTransitions/DemoApp/DemoApp/Examples/CarShowroomExample.swift`

A complete implementation featuring:
- **Car Model**: Data structure for car information
- **CarCard Component**: Compact list view with image, name, model, and price
- **CarDetailView**: Full-screen detail view with specifications
- **SpecCard**: Reusable component for displaying specifications
- **Smooth Transitions**: Using `matchedGeometryEffect` for fluid animations

## Key Features

### 1. Dark Theme Design
- Black background with white text
- Vibrant color accents per car
- Semi-transparent overlays and gradients
- Border styling with white opacity

### 2. Coordinated Element Transitions
The following elements smoothly transition between list and detail views:
- **Car Image**: Expands from card to hero image
- **Car Name**: Scales and repositions
- **Model**: Transitions with name
- **Price**: Moves to detail view header
- **Container**: Morphs from rounded card to full screen

### 3. Staggered Content Reveal
- Specifications fade in after transition (0.4s delay)
- Individual spec cards appear sequentially
- Call-to-action button appears last
- Close button fades in with content

### 4. iOS Design Language
- SF Symbols for icons (car.side.fill, bolt.car.fill)
- Native spring animations (response: 0.6, dampingFraction: 0.85)
- Capsule-shaped CTA button
- Proper spacing and padding
- Responsive layouts

## UI Structure

### List View (CarCard)
```
┌──────────────────────────────────┐
│  ┌────────────────────────────┐  │
│  │                            │  │
│  │    Gradient + Car Icon     │  │
│  │                            │  │
│  └────────────────────────────┘  │
│  ┌────────────────────────────┐  │
│  │ Car Name              >    │  │
│  │ Model                      │  │
│  │ $125,000                   │  │
│  └────────────────────────────┘  │
└──────────────────────────────────┘
```

### Detail View
```
┌────────────────────────────────────┐
│                               [X]  │
│                                    │
│        Expanded Car Image          │
│          (60% height)              │
│                                    │
├────────────────────────────────────┤
│  Car Name                          │
│  Model                             │
│  $125,000                          │
│                                    │
│  SPECIFICATIONS                    │
│  ┌──────────┐  ┌──────────┐      │
│  │ V8 Engine│  │ 0-60 3.2s│      │
│  └──────────┘  └──────────┘      │
│  ┌──────────┐  ┌──────────┐      │
│  │ 195mph   │  │   AWD    │      │
│  └──────────┘  └──────────┘      │
│                                    │
│  [Schedule Test Drive Button]     │
└────────────────────────────────────┘
```

## Sample Cars Included

1. **Luxury Sport** - 2024 Edition
   - Blue accent
   - V8 Engine, 0-60 in 3.2s, 195mph, AWD
   - $125,000

2. **Red Thunder** - Performance GT
   - Red accent
   - Twin Turbo V6, 0-60 in 3.5s, 188mph, RWD
   - $98,500

3. **Electric Vision** - EV Ultimate
   - Green accent
   - Dual Motor, 0-60 in 2.9s, 400 Mile Range, AWD
   - $89,900

4. **Black Diamond** - Prestige Series
   - Purple accent
   - V12 Engine, 0-60 in 3.0s, 205mph, AWD
   - $145,000

## Animation Details

### Transition Elements
All matched geometry effects use `TransitionID.prefixed()` for unique identifiers:

- `car-container`: Overall card/view container
- `car-image`: Hero image that expands
- `car-name`: Title text
- `car-model`: Subtitle text
- `car-price`: Price information
- `car-content-bg`: Background of content section

### Timing
- **Main Transition**: 0.6s spring (dampingFraction: 0.85)
- **Content Fade**: 0.4s delay + 0.4s duration
- **Spec Cards**: Staggered appearance (0.1s between each)

## Customization Ideas

### Easy Customizations
- Change car colors
- Add more car models
- Modify price formatting
- Adjust gradient colors
- Update specifications

### Advanced Customizations
- Replace SF Symbols with actual car images
- Add AsyncImage support for remote images
- Implement 360° car viewer
- Add color variant picker
- Create financing calculator
- Build comparison feature
- Add favorites/bookmark functionality
- Implement actual test drive booking

## Running the Example

1. Open the FluidTransitions demo app
2. Navigate to "Media Examples" section
3. Tap on "Car Showroom"
4. Tap any car card to see the transition
5. Tap the X button to dismiss

## Technical Notes

### Matched Geometry Effect
Uses `matchedGeometryEffect` to create seamless transitions between views. Each element that transitions has a unique ID generated with:
```swift
TransitionID.prefixed("element-name", car.id.uuidString)
```

### State Management
- `@TransitionNamespace` for coordinating animations
- `@State` for tracking selected car
- `@State` for controlling content visibility

### Layout
- `LazyVStack` for efficient list rendering
- `LazyVGrid` for specification cards (2 columns)
- `ScrollView` for scrollable content
- `ZStack` for layered elements

## Integration with FluidTransitions

This example demonstrates the core capabilities of the FluidTransitions framework:
- Shared element transitions
- Namespace coordination
- Spring animations
- Full-screen presentations
- Dark theme compatibility

## Comparison to Original React Version

### Similar Features
✓ Dark theme with black background
✓ List of cars with images and details
✓ Smooth expansion to detail view
✓ Staggered content reveal
✓ Close button with blur effect
✓ Specifications in grid layout
✓ Call-to-action button

### SwiftUI Enhancements
- Native iOS animations (spring physics)
- SF Symbols for icons
- Better integration with iOS design language
- Proper accessibility support
- Responsive to Dynamic Type
- Native gesture handling

### Differences
- Uses SF Symbols instead of car photos (can be updated)
- 60% viewport height for hero image (vs fixed height)
- 2-column spec grid (vs React's grid)
- Native iOS spring animations (vs Framer Motion)
- Capsule-shaped button (vs rounded rectangle)

## Future Enhancements

1. **Image Support**: Add actual car images via AsyncImage
2. **Interactive Elements**: Make specifications interactive
3. **Comparison Mode**: Allow comparing multiple cars
4. **Filtering**: Add filters by price, engine type, etc.
5. **Search**: Implement search functionality
6. **Favorites**: Add bookmark/favorite feature
7. **AR Preview**: Integrate ARKit for car viewing
8. **Booking Flow**: Complete test drive scheduling

## Accessibility

The example includes:
- Proper semantic structure
- VoiceOver-friendly labels
- Dynamic Type support
- High contrast text
- Proper button targets (minimum 44x44 pt)

## Performance

- Uses `LazyVStack` for efficient rendering
- Minimal state management
- Optimized animations
- Proper view lifecycle management

---

Created: November 21, 2024
Framework: FluidTransitions
Pattern: iOS Car Animation Transition

