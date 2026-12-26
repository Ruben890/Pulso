func faceButtonTests() {
  for (x, y) in [(299, 66), (273, 92), (324, 92), (299, 117)] {
    precondition(FaceButtons.contains(Double(x), Double(y)))
  }
  for (x, y) in [(299, 92), (286, 79), (312, 105), (310, 81)] {
    precondition(!FaceButtons.contains(Double(x), Double(y)))
  }
}
