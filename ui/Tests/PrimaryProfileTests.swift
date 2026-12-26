import Foundation

func primaryProfileTests() throws {
  let name = "Xbox Series X EnWired Controller Camo Metallic Blue"
  let original = ProfileDocument(settings: Settings(), book: ProfileBook())
  var linked = try original.linked(to: name, action: .registration)
  precondition(linked.book.activeName == name && linked.book.names == [name])
  linked = try linked.linked(to: name, action: .registration)
  precondition(linked.book.names.count == 1)
  var changed = linked.settings
  changed.assign(1, to: 3)
  linked.book.add("Carreras", settings: changed)
  let renamed = try linked.linked(to: "Azul", action: .rename)
  precondition(renamed.book.primaryName == "Azul" && renamed.book.activeName == "Carreras")
  precondition(renamed.settings == changed && renamed.book.entries["Azul"] == original.settings)
  precondition((try? renamed.linked(to: "carreras", action: .rename)) == nil)
  let addedAgain = try renamed.linked(to: "Azul", action: .registration)
  precondition(addedAgain.book.activeName == "Azul" && addedAgain.settings == original.settings)
  precondition(addedAgain.book.entries["Carreras"] == changed)
  var restored = try JSONDecoder().decode(ProfileDocument.self, from: JSONEncoder().encode(renamed))
  precondition(restored.book == renamed.book)
  restored.book.remove("Azul")
  precondition(restored.book == renamed.book)
  restored.book.remove("Carreras")
  precondition(restored.book.activeName == "Azul" && restored.book.names == ["Azul"])
  precondition(restored.book.entries["Azul"] == original.settings)
  restored.book.remove("Azul")
  precondition(restored.book.names == ["Azul"])
}
