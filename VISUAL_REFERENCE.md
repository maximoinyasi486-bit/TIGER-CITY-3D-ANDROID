# TIGER CITY 3D — Visual Reference and Catalogue Standard

The approved visual direction is the TIGER CITY 3D Building Catalogue reference shown in the design conversation (29 November 2026). Treat it as the visual target for every build catalogue, not as an image to paste over the live game.

## Shared catalogue language

- Use a deep navy / blue glass panel over the visible 3D city.
- Use cyan/blue borders and restrained glow to identify the active tab or selected item.
- Use consistent rounded cards, clear white titles, short descriptions, and visible level requirements.
- Unavailable items remain visibly greyed and disabled; never make locked content appear selectable.
- Every catalogue category (All Buildings, Industries, residential, commercial, civic/services, transport, utilities, parks/landscape and future tabs) must use the same card hierarchy and touch-friendly controls.
- Keep the city visible behind the catalogue; avoid opaque full-screen replacement unless a specific mobile layout requires it.
- Use 3D model thumbnails from the actual repository assets where available. Do not substitute generic coloured cubes when a matching GLB exists.
- Use the same item metadata for catalogue labels, unlock rules, placement selection, and simulation behavior so the preview never promises a building the game cannot place.

## Simulation material / texture direction

The reference image communicates a premium realistic 3D city-builder presentation. Apply that direction to the actual simulation assets:
- Preserve imported GLB albedo/base-colour, normal, roughness and metallic textures; do not flatten models into a single flat colour.
- Use physically based materials with plausible roughness and metallic response, daylight/night lighting, soft shadows, and atmospheric depth.
- Buildings should read as real structures: visible facade materials, windows, roof details, industrial equipment and grounded contact shadows.
- Roads, sidewalks, terrain, vegetation, water, rail and service assets should use their appropriate material families rather than sharing one generic material.
- Optimise texture sizes, mipmaps, shadow distance and preview render targets for Android memory/GPU limits. Prefer cached or on-demand thumbnails over spawning dozens of continuously updating SubViewports.

## Implementation note

The current game already imports real-city GLB assets and its model-material enhancement routine duplicates imported StandardMaterial3D materials while preserving texture maps and tuning PBR roughness/metallic values. Keep this behavior. Catalogue cards should display the same assets/material appearance used by placed simulation objects.

This file is a persistent art-direction specification. It is not a claim that every category already has finished bespoke thumbnails or that Android-device visual QA has passed.
