## iPad Compatibility Mode Fix
- Used GeometryReader in UI_GameView to get availableHeight.
- Implemented adaptiveSceneHeight function to scale SceneKit view based on screen height.
- Added isCompact flag to UI_HudView and UI_TilePadView for reduced spacing and scaling.
- Implemented ScrollView fallback for vertical overflow on extremely small heights.
