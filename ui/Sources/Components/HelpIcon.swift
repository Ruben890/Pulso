import SwiftUI

enum HelpTopic: String {
  case dsu = "DSU · Cemuhook"
  case dsuSlot = "Slot del mando"
  case deadzone = "Zona muerta"
  case input = "Entrada y salida"
  case rate = "Frecuencia USB"
  case triggers = "Ajustar los gatillos"
  case profile = "Perfil del mando"
  case calibration = "Calibración"
  case hid = "Control virtual (HID)"
  case launcher = "Control por aplicación"
  case debug = "Puerto TCP"
  case coverage = "Controles probados"
  case mapping = "Mapeo"

  var explanation: String {
    switch self {
    case .dsu:
      localized(
        "DSU envía el movimiento de tu mando a un emulador compatible en este Mac. Elige un slot libre y pulsa Iniciar. En el emulador activa Cemuhook y usa 127.0.0.1, el puerto de esta ventana y el mismo slot. Los Hz indican cuántas veces por segundo se envían datos."
      )
    case .dsuSlot:
      localized(
        "Un slot identifica un mando en DSU. Abre Sin asignar y elige Slot 0 si está disponible. Usa un número distinto para cada mando, del 0 al 3. Pulso guarda la selección. Para liberar el slot de este mando, vuelve a elegir Sin asignar."
      )
    case .deadzone:
      localized(
        "Es el área alrededor del centro que Pulso ignora para evitar movimiento involuntario. Con un 7 %, un desplazamiento del 5 % se queda en cero. Si la aumentas demasiado, perderás movimientos pequeños."
      )
    case .input:
      localized(
        "USB muestra lo que envía el mando en naranja. Salida muestra en verde lo que calcula tu perfil después de corregir y reasignar. Cada par indica horizontal y vertical. Cero en ambos ejes significa reposo. El juego puede aplicar sus propios ajustes."
      )
    case .rate:
      localized(
        "Hz indica cuántos reportes recibe Pulso por segundo. El intervalo es el tiempo medio entre reportes. Algunos mandos envían menos datos al quedarse quietos. El juego y la pantalla añaden su propia demora."
      )
    case .triggers:
      localized(
        "Zona muerta descarta presión inicial. Recorrido hasta el máximo indica cuánto debes apretar para llegar al 100 %. Sensibilidad modifica la curva. Precisión da más control al principio y Corto alcanza el máximo antes."
      )
    case .profile:
      localized(
        "Es el conjunto de ajustes del mando, como la función de cada botón y la sensibilidad de los gatillos. Selecciona otro mando en la barra lateral para ver sus ajustes."
      )
    case .calibration:
      localized(
        "Pulso mide dónde descansan los sticks y hasta dónde llegan. Si se mueven solos o no llegan al borde, abre Configurar y elige Calibración."
      )
    case .hid:
      localized(
        "Es un mando virtual que macOS puede ofrecer a otras apps. Necesita una firma autorizada por Apple. Un mando conectado por USB puede aparecer en Pulso aunque el servicio esté apagado."
      )
    case .launcher:
      localized(
        "Cuando el control virtual está apagado, esta opción se activa por defecto. Abre una app compatible desde Pulso para que use los ajustes del mando. Si ya está abierta, guarda tu partida, cierra la app y vuelve a abrirla desde aquí. Puedes apagar esta opción en Ajustes."
      )
    case .debug:
      localized(
        "TCP permite que una herramienta de este Mac reciba las lecturas del laboratorio. Usa 127.0.0.1 y el puerto indicado. Cualquier proceso local podría conectarse mientras lo tengas activo. No admite órdenes."
      )
    case .coverage:
      localized(
        "Los ocho extremos son cuatro direcciones por stick. Gira ambos hasta el borde y aprieta los gatillos a fondo. La marca junto a un botón confirma que lo pulsaste. Un control pendiente puede estar sin probar."
      )
    case .mapping:
      localized(
        "Elige qué acción enviará cada botón físico. Al intercambiar dos acciones evitas duplicados. Comprueba el resultado en el laboratorio con Comparar con USB."
      )
    }
  }
}

struct HelpIcon: View {
  let topic: HelpTopic
  @State private var open = false

  init(_ topic: HelpTopic) { self.topic = topic }

  var body: some View {
    Button {
      open.toggle()
    } label: {
      Image(systemName: "info.circle").foregroundStyle(.secondary).frame(width: 20, height: 20)
    }.buttonStyle(.plain).accessibilityLabel(
      localized("Información sobre ") + localized(topic.rawValue)
    ).help(
      topic.explanation
    )
    .popover(isPresented: $open) {
      VStack(alignment: .leading, spacing: 8) {
        Text(localized(topic.rawValue)).font(.headline)
        Text(topic.explanation).font(.body).fixedSize(horizontal: false, vertical: true)
      }.padding(16).frame(width: 310)
    }
  }
}
