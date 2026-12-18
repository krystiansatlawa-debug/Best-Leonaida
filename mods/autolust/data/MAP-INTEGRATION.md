# AutoLust map marker integration

AutoLust uses the existing in-game dealership locations and does not create new buildings.

The runtime adapter will:

1. Resolve each existing dealership location.
2. Register a VISE GameUI map POI for the dealership category.
3. Use the category's AutoLust logo and color.
4. Fall back to the stock dealership marker if custom texture support is unavailable.
5. Remove only AutoLust-owned markers when the mod unloads.

The marker configuration is in map-markers.json. The SVG files in assets/ are source logos; the runtime may convert them to the texture format required by the installed VISE build.
