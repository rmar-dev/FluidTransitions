# Container Geometry Fix Summary

**Date:** October 12, 2025  
**Issue:** Container view always showing 10pt height instead of respecting frame size

## Problem Diagnosed

Through detailed logging, we discovered:

```
🟢 GeometryReader measuring: 52.0×10.0 (should be 300×300!)
🟠 Content actual size: 300.0×300.0 (correct)
```

**Root Cause:** When wrapping content in a `GeometryReader`, SwiftUI's layout system doesn't propagate the frame size correctly. The GeometryReader itself only received 10pt height (minimum size), even though the content was sized correctly at 300×300.

## Solution Implemented

Changed from **wrapping pattern** to **background pattern**:

### Before (Broken)
```swift
GeometryReader { geometry in
    content
        .environment(\.containerGeometry, geometry.size)
}
```

### After (Fixed)
```swift
content
    .background(
        GeometryReader { geometry in
            Color.clear
                .onAppear {
                    containerGeometry = geometry.size
                }
                .onChange(of: geometry.size) { newValue in
                    containerGeometry = newValue
                }
        }
    )
    .environment(\.containerGeometry, containerGeometry)
```

**Key Change:** Instead of wrapping content (which breaks layout), we measure in the background using a `GeometryReader`. This preserves the original layout flow while capturing the correct size.

## Files Modified

1. **Sources/FluidTransitions/MatchedTransitions/ContainerGeometry.swift**
   - Rewrote `ExpansionContainerViewModifier`
   - Added `@State` to store geometry
   - Changed from wrapping to background measurement
   - Added comprehensive debug logging

## Additional Improvements

### API Enhancement

Added missing `.if(_:transform:)` helper to public API:

1. **Created:** `Sources/FluidTransitions/Core/ViewExtensions.swift`
   - Public conditional view modifier
   - Widely used pattern in demos
   - Now available to all library users

2. **Removed duplicates:**
   - Removed private version from `ExpansionContainer.swift`
   - Removed demo-specific version from `DebugTransitionExample.swift`

### Documentation

Created `API_EVALUATION.md` analyzing:
- What's already in API ✅
- What should move from demo ⚠️
- What should stay in demo ❌

## Status

- ✅ **Build:** Passes (`./dev.sh build`)
- ❌ **Tests:** Crashing with SIGSEGV

The test crash needs investigation - might be unrelated to our changes or might be due to the `@State` in the modifier.

## Next Steps

1. **Investigate test crash**
   - Check if it's related to `@State` in ViewModifier
   - Might need to use `@StateObject` wrapper or different approach

2. **Alternative approach if needed:**
   - Use preference keys instead of `@State`
   - Or use `@Binding` passed from parent

3. **Manual testing:**
   - Run demo app to verify container geometry works
   - Check that expansions respect container bounds
   - Verify debug overlay shows correct size

## Technical Notes

**Why background measurement works:**
- Content maintains its natural layout flow
- Frame modifiers are respected
- GeometryReader only measures, doesn't wrap
- Size updates propagate via `onChange`

**Why wrapping failed:**
- GeometryReader became the parent
- Frame modifiers applied to GeometryReader output, not input
- Layout system gave GeometryReader minimum size (10pt)
- Content inside got proposed wrong size


