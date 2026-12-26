# C4 · Contenedores de Pulso

```mermaid
flowchart LR
  Persona --> UI[Pulso SwiftUI]
  UI --> CLI[controllerctl C++20]
  CLI --> Cat[JSON local]
  CLI --> USB[libusb por sesión]
  CLI --> HID[IOHIDUserDevice]
  CLI --> Socket[Socket Unix v3]
  Socket --> Adapter[Adaptador libusb]
  Adapter --> Juego
  HID --> macOS --> Juego
```

Cada trabajador retiene su referencia USB incluso si desaparece el inventario. Al perder aprobación o detectar una ruta nativa se retira el trabajador, salvo la representación gestionada. La destrucción del publicador intenta neutralizar antes de cancelar. Queda pendiente verificar suspensión, terminación abrupta y recepción física del último reporte.
