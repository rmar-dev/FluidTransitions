# FluidTransitions API Evaluation

**Date:** October 12, 2025  
**Purpose:** Evaluate what's currently in the demo layer that should be promoted to the public API

## Summary

After reviewing the current implementation, here's what should and shouldn't be moved from the demo layer to the API:

---

## ✅ Already in API (Good!)

These are correctly placed in the public API:

1. **TransitionAlignment** (`Sources/FluidTransitions/Core/TransitionAlignment.swift`)
   - ✅ Core struct with source/destination alignments
   - ✅ Common presets (`.centered`, `.centerToTop`, etc.)
   - ✅ `.alignment(for:)` helper method
   - ✅ `Alignment` extensions (`.opposite`, `.isEdge`, `.isCorner`, etc.)
   - ✅ **`.padding(spacing:)` helper** - Used in BasicMatchedTransition.swift:302-303

2. **ContentVisibility** (`Sources/FluidTransitions/MatchedTransitions/ConditionalContent.swift`)
   - ✅ Enum with sourceOnly/destinationOnly/always/never
   - ✅ `.shouldShow(isExpanded:)` method
   - ✅ Used extensively in demo examples

3. **ExpansionMode & ExpansionTarget** (`Sources/FluidTransitions/Core/Protocols.swift`)
   - ✅ pushContent/overlay modes
   - ✅ fullView/fullScreen/custom/flexible targets
   - ✅ `.displayName` property for ExpansionTarget

4. **Debug Helpers** (`Sources/FluidTransitions/MatchedTransitions/DebugOverlay.swift`)
   - ✅ `.debugTransitions()` modifier
   - ✅ `.debugTransition(id:)` variant
   - ✅ `.debugContainerBounds()` modifier

5. **Logger** (`Sources/FluidTransitions/Core/Logger.swift`)
   - ✅ Public FTLogger with configurable levels
   - ✅ Used in ConfigurationSheet for level selection

---

## ⚠️ Should Move to API

These components in the demo would be valuable in the public API:

### 1. **Conditional View Modifier Helper** (High Priority)

**Current Location:** `DemoApp/DemoApp/Examples/DebugTransitionExample.swift:97-106`

```swift
extension View {
    @ViewBuilder
    func `if`<Content: View>(_ condition: Bool, transform: (Self) -> Content) -> some View {
        if condition {
            transform(self)
        } else {
            self
        }
    }
}
```

**Why move it:**
- Used in multiple examples (BasicMatchedTransition.swift:93, 290, 327)
- Common SwiftUI pattern that users will need
- Makes conditional modifiers cleaner

**Recommended API Location:** `Sources/FluidTransitions/Core/ViewExtensions.swift`

**Recommended Name:** Keep as `.if(_:transform:)` - it's a well-known pattern

---

### 2. **Rounded Corner Shape** (Medium Priority)

**Current Location:** `DemoApp/DemoApp/Common/RoundedCornerShape.swift`

```swift
extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape { ... }
```

**Why move it:**
- Useful for card-style transitions
- Platform limitation workaround (UIKit-based)
- Common need in transition animations

**Concern:**
- Uses `UIRectCorner` which is UIKit-only (not available on macOS)
- Would break cross-platform support

**Recommendation:** 
- ⚠️ **Don't move** unless we create a platform-agnostic version
- Or mark it as iOS-only with `#if os(iOS)` guards
- Consider using `UnevenRoundedRectangle` (iOS 16+) instead

---

## ❌ Keep in Demo Layer

These should stay in the demo because they're UI-specific, not library functionality:

### 1. **Configuration UI Components**

- `ConfigurationSheet.swift` - Demo-specific settings UI
- `AlignmentControlsView.swift` - Visual alignment picker UI
- `ExpansionTargetPicker.swift` - Target selection UI

**Why keep in demo:**
- These are presentation layer concerns
- Users will have their own UI/UX preferences
- The underlying API (`TransitionAlignment`, `ExpansionTarget`) is already public
- Adding these would bloat the library

### 2. **Domain Models**

- `Product.swift` - Demo-specific data model
- `ProductCard.swift` / `ProductDetailView.swift` - Example views

**Why keep in demo:**
- Application-specific, not library concerns

### 3. **Demo-Specific Examples**

- All files in `Examples/` folder
- All files in `Demos/GestureDemo/` folder

**Why keep in demo:**
- Educational/documentation purpose
- Show how to use the API
- Not reusable library code

---

## 📋 Recommendations

### Immediate Actions (High Priority)

1. **Add `.if(_:transform:)` helper to public API**
   - Create `Sources/FluidTransitions/Core/ViewExtensions.swift`
   - Move the conditional modifier there
   - Make it public
   - Update examples to use it from the API

### Consider for Future

2. **RoundedCorner shape**
   - Evaluate if it's needed given iOS 16+ `UnevenRoundedRectangle`
   - If keeping, make it iOS-only or platform-agnostic

### Documentation Needs

3. **Update examples in Documentation/**
   - Show that `.padding(spacing:)` exists on Alignment
   - Show that `ContentVisibility.shouldShow(isExpanded:)` exists
   - Examples already use these well in BasicMatchedTransition.swift

---

## API Completeness Check

### Core Functionality ✅

- [x] Matched geometry transitions
- [x] Expansion modes and targets
- [x] Interactive gestures
- [x] Debug visualization
- [x] Alignment helpers
- [x] Content visibility control
- [x] Logger configuration

### Missing Utilities

- [ ] Conditional view modifier (`.if`)
- [ ] Platform-aware rounded corners (if needed)

### Nice-to-Have (Low Priority)

- [ ] Animation presets (`.spring(bounce:)` shortcuts)
- [ ] Transition timing curves
- [ ] Pre-built card styles (though this might bloat the library)

---

## Conclusion

The API is **already very complete**. The main missing piece is the `.if(_:transform:)` conditional modifier, which is widely used and would benefit users.

The configuration UI components (pickers, sheets) should definitely stay in the demo - they're UI layer concerns, not library functionality. The underlying APIs they expose (`TransitionAlignment`, `ExpansionTarget`, `ContentVisibility`) are already public and well-designed.

**Action Items:**
1. ✅ Move `.if(_:transform:)` to public API
2. ⚠️ Evaluate `RoundedCorner` based on platform requirements
3. ✅ Document existing API helpers better (`.padding(spacing:)`, `.shouldShow(isExpanded:)`)


