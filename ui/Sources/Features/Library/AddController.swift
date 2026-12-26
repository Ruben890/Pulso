import SwiftUI
import UniformTypeIdentifiers

struct AddController:View {
 let existing: [SavedController]
 let save:(ControllerDesign)->Void
 @Environment(\.dismiss) private var dismiss
 @State private var name=""
 @State private var model=Glyph.series
 @State private var invalid=false

 private var design:ControllerDesign {
 let trimmed=name.trimmingCharacters(in:.whitespacesAndNewlines)
 return ControllerDesign(version:1,name:trimmed.isEmpty ? model.label : trimmed,model:model)
 }

 private func chooseFile(){
 let panel=NSOpenPanel()
 panel.allowedContentTypes=[.json]
 guard panel.runModal() == .OK, let url=panel.url else{return}
 do {
 let file=try FileHandle(forReadingFrom:url)
 defer {try? file.close()}
 let item=try ControllerDesign.read(file.read(upToCount:16385) ?? Data())
 model=item.model
 name=item.name
 invalid=false
 }catch{ invalid=true }
 }

 var body:some View{
 let duplicate=existing.contains{$0.design.name.localizedCaseInsensitiveCompare(design.name) == .orderedSame}
 VStack(alignment:.leading,spacing:16){
 Text(localized("Añadir mando")).font(.title.bold())
 Text(localized("Guarda un diseño para personalizarlo. Los mandos USB se detectan al conectarlos.")).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
 Picker(localized("Modelo"),selection:$model){
 ForEach(Glyph.allCases,id:\.self){Text($0.label).tag($0)}
 }
 TextField(model.label,text:$name).textFieldStyle(.roundedBorder).accessibilityLabel(localized("Nombre"))
 if invalid {Text(localized("Archivo de mando no válido.")).foregroundStyle(.red)}
 if duplicate || !design.valid {Text(localized("Usa un nombre único de hasta 36 caracteres.")).foregroundStyle(.secondary)}
 Divider()
 HStack{
 Button(localized("Importar…"),action:chooseFile)
 Spacer()
 Button(localized("Cancelar")){dismiss()}.keyboardShortcut(.cancelAction)
 Button(localized("Guardar")){ save(design);dismiss() }.keyboardShortcut(.defaultAction).disabled(duplicate || !design.valid)
 }
 }.padding(24).frame(width:450)
 }
}
