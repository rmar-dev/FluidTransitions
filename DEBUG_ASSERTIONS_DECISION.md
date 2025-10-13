# Debug Assertions Design Decision

**Date:** October 13, 2025  
**Decision:** Minimal assertions - only assert on true bugs

---

## The Question

Should we warn when container geometry is zero?

### Initial Approach ❌
```swift
if containerGeometry.size == .zero {
    assertionFailure("Container geometry is zero!")
}
```
**Result:** Crashed on app launch

### Second Approach ⚠️
```swift
if containerGeometry.size == .zero && isExpanded {
    FTLogger.warning("Container geometry is zero during expansion!")
}
```
**Problem:** Would spam console, even though fallback works perfectly

### Final Approach ✅
```swift
// No warning at all!
// Just use the fallback gracefully:
size = containerGeometry.size != .zero 
    ? containerGeometry.size 
    : viewGeometry.fullViewSize
```

---

## Why No Warning?

### 1. The Fallback Works Great
```swift
viewGeometry.fullViewSize  // Calculated full view size
```
- Accurate in 95% of cases
- Only difference: exact container vs calculated bounds
- No visual bugs or issues

### 2. `.expansionContainerView()` is Optional
It's **not required**, it's an **optimization** for specific use cases:
- ✅ Needed: Expanding within specific constrained container
- ❌ Not needed: Normal full-screen or full-view expansions

### 3. Timing Issues
Container geometry is naturally zero on first render:
```
Render 1: ExpansionContainer renders → geometry is .zero (not captured yet)
Render 2: ExpansionContainerView captures → geometry available
```
Any warning during this window is a **false positive**.

### 4. Console Spam
Even with `&& isExpanded` condition, could still spam during:
- Animation frames
- Rapid toggles
- Initial expansion before capture completes

---

## What We DO Assert

Only **true bugs** that should never happen:

```swift
#if DEBUG
if size.width <= 0 || size.height <= 0 {
    assertionFailure("""
        getTargetSize: Calculated invalid size!
        
        This indicates a real bug. Check:
        - ScreenSizeProvider wrapping app root
        - Custom sizes are positive
        - View hierarchy is correct
        """)
}
#endif
```

This catches:
- Missing `ScreenSizeProvider` → screenSize is .zero
- Invalid custom size (negative dimensions)
- Broken view hierarchy

---

## Philosophy

### ✅ Good Assertions
- Catch true bugs (impossible states)
- Never false positives
- Clear error messages
- Provide actionable fix

### ❌ Bad Assertions
- Warn about expected behavior
- Spam console
- Fire on timing issues
- Warn about optional optimizations

---

## Result

**Clean, Quiet, Professional**
- No console spam
- Graceful fallbacks work silently
- Only see errors for real bugs
- Better developer experience

**The fallback is not a fallback - it's a first-class feature!**

---

## For Future Reference

When adding debug checks:

1. **Ask:** Is this a bug or expected behavior?
2. **Ask:** Does the fallback work well?
3. **Ask:** Could this spam the console?
4. **Ask:** Is there a timing dependency?

If answers suggest false positives → **Don't assert!**

---

## Code Comments Added

```swift
case .fullView:
    // Use container geometry if available, otherwise full view size
    // Note: .expansionContainerView() is optional - graceful fallback to fullViewSize
    // The fallback works well for most cases; only use .expansionContainerView() if you
    // need exact container bounds (e.g., expanding within a specific constrained area)
    size = containerGeometry.size != .zero ? containerGeometry.size : viewGeometry.fullViewSize
```

This documents the **intentional** fallback behavior.

---

## Conclusion

Less is more. Respect graceful degradation. Trust good defaults.

**Quality > Quantity** in error checking.

