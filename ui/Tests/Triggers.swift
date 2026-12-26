func triggerTests() {
  precondition(!TriggerCurve.valid([0, 0, 0]))
  precondition(!TriggerCurve.valid([25, 15, 100, 0, 100, 100]))
  let tuned = TriggerCurve.standard + [31]
  precondition(TriggerCurve.output(302, index: 1, values: tuned, left: 1023) == 0)
  precondition(TriggerCurve.output(1023, index: 1, values: tuned, left: 1023) == 1023)
  precondition(TriggerCurve.output(302, index: 1, values: tuned, left: 0) == 302)
  for preset in TriggerPreset.allCases {
    let values = preset.values + TriggerPreset.linear.values
    precondition(TriggerCurve.valid(values))
    var previous = 0
    for raw in 0...1023 {
      let v = TriggerCurve.output(raw, index: 0, values: values)
      precondition(v >= previous && v <= 1023)
      precondition(TriggerCurve.output(raw, index: 1, values: values) == raw)
      previous = v
    }
    precondition(previous == 1023)
  }
}
