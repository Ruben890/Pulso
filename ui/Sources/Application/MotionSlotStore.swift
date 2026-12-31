protocol MotionSlotStore {
  var disabledControllers: [String] { get }
  func saveDisabled(_ keys: [String])
  func owner(at index: Int) -> String?
  func assign(_ owner: String?, at index: Int)
}
