# Mosaic Materials Cost Estimator - Implementation Plan

## Overview
Create a single-page HTML5 web application for estimating mosaic materials costs from images. The app will use the Canvas API and k-means clustering to extract dominant colors and calculate material requirements.

## User Requirements
1. Drag/drop image upload
2. Width and height inputs with unit toggle (inches/feet)
3. Extract dominant colors and compute pixel fractions
4. Display color swatches, fractions, and masses in a table
5. Interactive color highlighting (dims other colors when selected)
6. User-configurable number of colors to extract
7. Configurable kg/square foot input per color (default: 1.36)
8. Optional safety margin multiplier (default: 1.10)
9. Display total mass at bottom of table

## Technical Architecture

**Technology Stack:** Vanilla HTML5/CSS/JavaScript (no dependencies)
- **Canvas API** for image processing and pixel manipulation
- **File API** for drag/drop upload
- **K-means clustering** for color quantization (custom implementation)

**File Structure:** Single HTML file (~600-700 lines)
- HTML: Three-panel layout (input, image display, results)
- CSS: Responsive grid layout with breakpoints
- JavaScript: State management, k-means algorithm, calculations, event handlers

## Core Algorithms

### 1. K-Means Color Quantization
- Initialize centroids using k-means++ algorithm
- Iterate until convergence (max 50 iterations or <1 RGB unit movement)
- Calculate Euclidean distance in RGB color space
- Filter colors with <1% pixel fraction
- Performance optimization: Sample every 4th pixel for images >1MP

### 2. Material Calculation Formula
```
area_sqft = (width × height) / 144  // if inches; else width × height
mass_kg = fraction × safetyMargin × area_sqft × kgPerSqFt
total_mass = sum(all color masses)
```

### 3. Interactive Highlighting
- Two-canvas overlay approach (base + highlight layer)
- When color selected: keep original color, desaturate/dim others (40% gray)
- Store pixel indices per color for efficient highlighting

## Data Structure
```javascript
appState = {
  originalImage: { data, width, height, file },
  dimensions: { width, height, units: 'inches'|'feet' },
  settings: { numColors, safetyMargin },
  colors: [{
    id, rgb, hex, fraction, pixelIndices,
    kgPerSqFt, mass
  }],
  ui: { selectedColorId, isProcessing }
}
```

## UI Layout

**Desktop (3-column responsive layout):**
```
┌─────────────────────────────────────────────────────────┐
│                    HEADER / TITLE                        │
├──────────────┬──────────────────┬──────────────────────┤
│ INPUT PANEL  │  IMAGE DISPLAY   │  RESULTS PANEL        │
│ (25%)        │  (40%)           │  (35%)                │
│              │                  │                        │
│ • Upload     │ • Quantized      │ • Color Table:        │
│ • Width      │   image canvas   │   - Swatch (40×40px)  │
│ • Height     │ • Click color to │   - Fraction %        │
│ • Units      │   highlight      │   - kg/sqft input     │
│ • # Colors   │                  │   - Mass (kg)         │
│ • Safety     │                  │ • Total Mass (bold)   │
│   Margin     │                  │                        │
│ • Process    │                  │                        │
└──────────────┴──────────────────┴──────────────────────┘
```

**Responsive:** Stack to 2-column (tablet) or single column (mobile)

## Implementation Steps

### Step 1: HTML Structure & Layout
- Create semantic HTML5 document with three main sections
- Drag-drop zone with proper event handlers
- Input fields: width, height, units toggle, numColors, safetyMargin
- Two canvas elements (base + overlay) for image display
- Results table container

### Step 2: CSS Styling
- CSS Grid for main three-panel layout
- Responsive breakpoints: desktop (>1024px), tablet (768-1024px), mobile (<768px)
- Drag-drop visual states (border highlight on hover)
- Color swatch styling (40×40px squares with border)
- Table styling with hover effects for color rows
- Loading spinner animation

### Step 3: File Upload & Image Loading
- Implement drag-drop handlers (dragover, dragleave, drop)
- File input fallback
- Validate file type (image/*) and size (<10MB recommended)
- Use FileReader to load image data
- Draw image to canvas using Canvas API
- Store ImageData in appState

### Step 4: K-Means Color Quantization
- Sample pixels (every 4th for large images)
- Implement k-means++ centroid initialization
- Implement k-means clustering:
  - Assign pixels to nearest centroid (Euclidean distance)
  - Update centroids (mean of assigned pixels)
  - Check convergence
- Calculate color fractions
- Filter colors <1% threshold
- Sort by frequency (descending)

### Step 5: Color Analysis & Pixel Mapping
- For each color, store pixel indices (Uint32Array for efficiency)
- Generate color IDs and hex codes
- Store in appState.colors array

### Step 6: Results Table Rendering
- Dynamically generate color rows from appState.colors
- Create color swatch elements (use inline background-color)
- Display fraction as percentage (1 decimal place)
- Create kg/sqft input fields (default 1.36, from reference)
- Display calculated mass per color (2 decimal places)
- Display total mass at bottom (bold, 2 decimal places)

### Step 7: Calculation Engine
- Implement area calculation with unit conversion:
  - If inches: area = (width × height) / 144
  - If feet: area = width × height
- Implement mass calculation per color:
  - mass = fraction × safetyMargin × area × kgPerSqFt
- Implement total mass calculation (sum all masses)
- Wire up reactive updates:
  - Listen to width/height/units changes
  - Listen to kg/sqft input changes
  - Listen to safetyMargin changes
  - Recalculate and update display immediately

### Step 8: Interactive Color Highlighting
- Add click handlers to color table rows
- Implement highlightColor function:
  - Create overlay canvas with ImageData
  - For selected color pixels: keep original RGB
  - For other pixels: convert to grayscale and dim (40% intensity)
  - Use desaturation formula: gray = R×0.3 + G×0.59 + B×0.11
- Add visual selection indicator on clicked row
- Click again to deselect and clear highlight

### Step 9: UI Polish & Validation
- Show loading spinner during image processing
- Validate inputs (positive numbers, reasonable ranges)
- Disable "Process" button until image loaded
- Display helpful error messages
- Add placeholder text and tooltips
- Keyboard navigation support (tab order)
- ARIA labels for accessibility

### Step 10: Testing
- Test with various image types (photos, logos, simple shapes)
- Test with different image sizes (small, medium, large)
- Verify calculations match expected results
- Test responsive design at different screen sizes
- Test keyboard navigation and accessibility
- Verify unit conversions (inches ↔ feet)
- Test edge cases (monochrome images, very large images)

## Critical File

**mosaic_cost_estimator.html** - Complete single-page application
- Location: `/Users/jschrier/Documents/GitHub/claude_fiddle/mosaic_cost_estimator.html`
- Estimated size: 600-700 lines
- Contains: All HTML structure, CSS styling, JavaScript logic
- No external dependencies or build step required
- Can be opened directly in any modern browser

## Default Values (from Reference Implementation)
- Default kg/square foot: 1.36 (from reference)
- Default safety margin: 1.10 (10% buffer, user configurable)
- Default number of colors: 10 (user configurable)
- Minimum color threshold: 1% of pixels

## Verification & Testing

After implementation, verify:

1. **Upload functionality:** Drag/drop image successfully loads and displays
2. **Color extraction:** Processed image shows quantized colors, results table populates with correct number of colors
3. **Calculations:**
   - Test case: 24" × 24" image, 1 color at 100% fraction, 1.36 kg/sqft, 1.10 safety margin
   - Expected mass: 1.0 × 1.10 × (24×24/144) × 1.36 = 4.49 kg
4. **Unit conversion:** Switch between inches/feet, verify area calculation updates correctly
5. **Interactive highlighting:** Click color row, verify image highlights only that color
6. **Responsive design:** Resize browser, verify layout adapts appropriately
7. **Input validation:** Try invalid inputs (negative numbers, zero dimensions), verify error handling
8. **Performance:** Test with large image (e.g., 4000×3000px), verify processing completes within reasonable time (<5 seconds)

## Browser Compatibility
- Requires modern browser with Canvas API support (Chrome 4+, Firefox 4+, Safari 3.1+, Edge 12+)
- Uses ES6+ JavaScript features (const, let, arrow functions, array methods)
- No polyfills needed for target browsers (2020+)
