func displayFormatTests() {
  precondition(DisplayFormat.mapping(0, 9) == "#1 → #10")
  precondition(DisplayFormat.percent(18) == "18%")
  precondition(DisplayFormat.spacedPercent(18) == "18 %")
  precondition(DisplayFormat.secondsAgo(6) == "−6 s")
  precondition(DisplayFormat.secondTouch(SIMD2(10, 20)) == "2 · 10, 20")
  precondition(MotionLabel.address(26760, 2) == "localhost:26760  ·  Slot 2")
  precondition(MotionLabel.endpoint(26760) == "127.0.0.1:26760")
  precondition(MotionLabel.axisTitles == ["X · Pitch", "Y · Yaw", "Z · Roll"])
  precondition(PreferenceKey.shortcutAppSuffix == ".app")
  precondition(ArtworkField.positions == "positions")
  precondition(!ArtworkField.allCases.map(\.rawValue).contains("positions"))
  precondition(ArtworkAsset.cacheKey("Viewsone", .front, 10, 12, nil) == "Viewsone--10-12---100")
}
