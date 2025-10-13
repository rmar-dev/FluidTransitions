# Using .fullView Correctly

**Date:** October 13, 2025  
**Issue:** Container expands during `.fullView` expansion in push mode

---

## The Problem

When using `.fullView` with `.pushContent` mode, you might see the **container itself expanding** during the animation, instead of the content expanding **within** the fixed container bounds.

### Example of the Problem

```swift
Group {
    Content()
        .expansionContainer(
            mode: .pushContent,  // ← Push mode
            target: .fullView,   // ← Full view target
            isExpanded: $isExpanded
        )
}
.frame(
    maxWidth: isExpanded ? .infinity : 300,  // ← Container grows!
    maxHeight: isExpanded ? .infinity : 300
)
.expansionContainerView()
```

**Result:** The container grows from 300×300 to infinity, defeating the purpose of `.fullView`.

---

## The Solution

### Option 1: Use Overlay Mode (Recommended)

`.fullView` works best with `.overlay` mode:

```swift
Group {
    Content()
        .expansionContainer(
            mode: .overlay,      // ✅ Overlay mode
            target: .fullView,
            isExpanded: $isExpanded
        )
}
.frame(width: 300, height: 300)  // ✅ Fixed size
.expansionContainerView()
```

**Benefits:**
- ✅ Content overlays on top (doesn't push layout)
- ✅ Container stays fixed size
- ✅ Expansion happens within container bounds
- ✅ Works perfectly with dimmed background

### Option 2: Use Fixed Container with Push Mode

If you really need push mode, use a **fixed container size**:

```swift
Group {
    Content()
        .expansionContainer(
            mode: .pushContent,
            target: .fullView,
            isExpanded: $isExpanded
        )
}
.frame(width: 300, height: 300)  // ✅ Fixed, not conditional
.expansionContainerView()
```

**Important:** Don't use conditional frames like:
```swift
// ❌ Bad - container will grow
.frame(
    maxWidth: isExpanded ? .infinity : 300,
    maxHeight: isExpanded ? .infinity : 300
)
```

Use fixed frames:
```swift
// ✅ Good - container stays fixed
.frame(width: 300, height: 300)
// or
.frame(maxWidth: 300, maxHeight: 300)
```

---

## When to Use Each Mode

### Use `.overlay` Mode When:
- ✅ You want content to expand over other UI
- ✅ You're expanding to `.fullView` or `.fullScreen`
- ✅ You want a modal-style expansion
- ✅ You want dimmed background

### Use `.pushContent` Mode When:
- ✅ You want natural layout flow
- ✅ Other content should be pushed down
- ✅ You're expanding to `.custom` size or `.flexible`
- ✅ Container has **truly fixed** dimensions

---

## Target Types Comparison

| Target | Best Mode | Container Requirement |
|--------|-----------|----------------------|
| `.fullScreen` | Overlay (forced) | None |
| `.fullView` | Overlay (recommended) | Fixed size via `.expansionContainerView()` |
| `.custom(size)` | Either | Optional |
| `.flexible` | Either | Optional |

---

## Complete Examples

### Example 1: Overlay with Full View (Best Practice)

```swift
struct CardView: View {
    @State private var isExpanded = false
    
    var body: some View {
        VStack {
            // Other content above
            
            Card()
                .expansionContainer(
                    mode: .overlay,
                    isExpanded: $isExpanded,
                    target: .fullView,
                    dimBackground: true,
                    showCloseButton: true
                )
                .frame(width: 300, height: 300)  // Fixed container
                .expansionContainerView()
                .onTapGesture {
                    withAnimation { isExpanded.toggle() }
                }
            
            // Other content below (not pushed, content overlays)
        }
    }
}
```

### Example 2: Push with Fixed Container

```swift
struct ExpandableCard: View {
    @State private var isExpanded = false
    
    var body: some View {
        VStack {
            // Content above (will be pushed up when expanded)
            
            Card()
                .expansionContainer(
                    mode: .pushContent,
                    isExpanded: $isExpanded,
                    target: .fullView
                )
                .frame(maxWidth: 300, maxHeight: 300)  // Fixed max size
                .expansionContainerView()
                .onTapGesture {
                    withAnimation { isExpanded.toggle() }
                }
            
            // Content below (will be pushed down when expanded)
        }
    }
}
```

### Example 3: Dynamic Container (DON'T DO THIS)

```swift
// ❌ WRONG - Container will expand beyond intended size
Card()
    .expansionContainer(
        mode: .pushContent,
        target: .fullView,
        isExpanded: $isExpanded
    )
    .frame(
        maxWidth: isExpanded ? .infinity : 300,  // ❌ Grows dynamically
        maxHeight: isExpanded ? .infinity : 300
    )
    .expansionContainerView()
```

---

## Framework Improvements Applied

The framework now:

1. ✅ **Warns in DEBUG** if `.fullView` is used without `.expansionContainerView()`
2. ✅ **Clamps content size** to container bounds during expansion
3. ✅ **Provides clear semantics** - `.fullView` means "fill the defined container"

But it **cannot prevent** the user from using dynamic container frames. That's a usage issue, not a framework limitation.

---

## Best Practice Summary

For `.fullView` target:

1. **Prefer `.overlay` mode** - works perfectly, no gotchas
2. **Use fixed container size** - width/height, not conditional frames
3. **Add `.expansionContainerView()`** - required for .fullView to work correctly
4. **Test the expansion** - verify container doesn't grow beyond intended size

---

## Debugging Tips

If your container is still expanding:

### Check 1: Container Frame
```swift
// Print the container frame
.expansionContainerView()
.background(GeometryReader { geo in
    Color.clear.onAppear {
        print("Container size: \(geo.size)")
    }
})
```

### Check 2: Use Debug Overlay
```swift
.expansionContainerView()
.border(Color.red, width: 2)  // Should stay fixed size
```

### Check 3: Switch to Overlay Mode
If push mode causes issues, switch to overlay:
```swift
.expansionContainer(mode: .overlay, target: .fullView, ...)
```

This should work perfectly with no container expansion issues.

---

## Conclusion

**`.fullView` with `.overlay` mode = Perfect combination** ✅

Use this pattern for modal-style expansions within a defined container. The framework will handle everything correctly, and you'll get smooth, beautiful animations with no layout issues.

