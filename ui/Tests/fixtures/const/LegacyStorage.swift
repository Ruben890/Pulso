struct LegacyStorage {
  private init() {}

  static let shortcut = """
    {"id":"01234567-89AB-CDEF-0123-456789ABCDEF","buttons":[1,3],"trigger":"En orden",
    "action":"Siguiente perfil","window":420,"cooldown":850,"exclusive":false,"priority":3}
    """

  static let route = """
    {"representation":"Genérico","triggerStick":true,"cooldown":0.25,"triggerLeft":false,
    "triggerRight":true,"source":2,"plane":1,"right":false,"quadratic":true,"gain":[12,34,56],
    "deadzone":0.2,"smoothing":0.01,"gate":18446744073709551615,"modifier":2,"trigger":4,
    "gesture":1,"intensity":1.5,"duration":0.75,"cycles":2}
    """

  static let settings = """
    {"buttons":[1,0,2,3,4,5,6,7,8,9],"percent":[9,17],"measured":true,
    "vibrationPattern":{"low":20,"high":30,"duration":200,"repeats":2}}
    """
}
