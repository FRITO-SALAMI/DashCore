# Top-view vehicle artwork

These original raster assets were generated for DashCore using the user's visual references. They are stylized illustrations, not manufacturer CAD or certified dimensional models.

Flutter decodes only the active image at its actual physical display width, rounded to 128-pixel buckets and capped at the 887-pixel source width. A small dashboard therefore retains a small texture; a tablet garage can use the full source without enlarging a blurry 320-pixel thumbnail. Global image-cache limits still apply (16 MiB on ARM32 at startup). The vehicle paint shader changes red body panels while retaining glass, chrome, and rear lenses. Front and rear lighting use independently configurable colors in the same local shader plus small lens strokes. The forward light is one soft widening fan rather than two isolated beams; they do not require a WebView, GLB, continuous timer, or network request. Lights repaint during their short scheduled transition, and the schedule waits for the next boundary while the app is visible.

The generic car is the fallback for unidentified models. The old `nissan_h1` catalog asset depicts a Hyundai H1; the local display name now reflects the H1 model.
