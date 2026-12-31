extension GyroCalibration {
  enum Result {
    case collecting, rejected
    case measured(SIMD3<Double>)
  }
}
