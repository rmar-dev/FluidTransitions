# Bug Fixes - Sprint 2

## Issue 1: Gradient ignoresSafeArea Error

**Error:** `Value of type 'AnyGradient' has no member 'ignoresSafeArea'`

**File:** `ListToDetailExample.swift`

**Fix:** 
```swift
// Before
item.color.gradient
    .ignoresSafeArea()

// After
Rectangle()
    .fill(item.color.gradient)
    .ignoresSafeArea()
```

**Reason:** Modifiers like `.ignoresSafeArea()` must be applied to views, not to gradients directly.

---

## Issue 2: Multiple isSource True Warning

**Warning:** `Multiple inserted views in matched geometry group have 'isSource: true', results are undefined`

**Files:** 
- `ListToDetailExample.swift`
- `NavigationTransitionExample.swift`
- `PhotoGalleryExample.swift`

**Fix:** Set `isSource: false` on destination views (detail views)

### ListToDetailExample.swift
```swift
// DetailView presented from list
.fullScreenCover(item: $selectedItem) { item in
    DetailView(item: item)
        .matchedTransition(id: .item(item.id), in: items, isSource: false)
}
```

### NavigationTransitionExample.swift
```swift
// DetailNavView navigated to from list
.navigationDestination(for: Int.self) { index in
    DetailNavView(index: index, namespace: transition, isSource: false)
}

// Updated DetailNavView to accept isSource parameter
struct DetailNavView: View {
    let index: Int
    let namespace: Namespace.ID
    let isSource: Bool  // Added
    
    var body: some View {
        // ...
        .matchedTransition(
            id: .item(index),
            in: namespace,
            isSource: isSource  // Pass through
        )
    }
}
```

### PhotoGalleryExample.swift
```swift
// PhotoDetailView presented from gallery
.fullScreenCover(item: $selectedPhoto) { photo in
    PhotoDetailView(photo: photo, namespace: photos, isSource: false)
}

// Updated PhotoDetailView to accept isSource parameter
struct PhotoDetailView: View {
    let photo: Photo
    let namespace: Namespace.ID
    let isSource: Bool  // Added
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        // ...
        .matchedTransition(
            id: .item(photo.id), 
            in: namespace, 
            isSource: isSource  // Pass through
        )
    }
}
```

**Reason:** When using matched geometry effects:
- **Source view** (isSource: true) - The view you're transitioning FROM (e.g., list item)
- **Destination view** (isSource: false) - The view you're transitioning TO (e.g., detail view)

SwiftUI needs to know which view is the source and which is the destination to properly animate the transition. Having multiple views with `isSource: true` for the same ID creates ambiguity.

---

## Issue 3: NavigationStack Nesting Warning (Non-Critical)

**Warning:** `A navigationDestination for "Swift.Int" was declared earlier on the stack`

**Status:** Expected behavior

**Reason:** NavigationTransitionExample creates its own NavigationStack for standalone use, but when accessed from ContentView (which also has a NavigationStack), this creates nesting.

**Decision:** Keep as-is. This is acceptable for a demo app where examples should be self-contained and runnable independently.

---

## Summary

✅ Fixed gradient modifier error  
✅ Fixed isSource ambiguity warnings  
⚠️ NavigationStack warning is expected and acceptable

All examples now work correctly with proper matched geometry effect transitions.

---

**Date:** October 10, 2025  
**Sprint:** 2  
**Version:** 0.2.0




