# C4 · Contenedores de Pulso

```mermaid
flowchart LR
  Persona --> UI[Pulso SwiftUI]
  UI --> CLI[controllerctl C++20]
  CLI --> Cat[JSON local]
  CLI --> USB[libusb por sesión]
  CLI --> HID[IOHIDUserDevice]
  UI --> SDL[SDL3 adaptado] --> Juego
  CLI --> Socket[Socket Unix v3 y v3-wide]
  Socket --> Adapter[Adaptador libusb]
  Adapter --> Juego
  HID --> macOS --> Juego
```

Cada trabajador retiene su referencia USB incluso si desaparece el inventario. Al perder aprobación o detectar una ruta nativa se retira el trabajador, salvo la representación gestionada. La destrucción del publicador intenta neutralizar antes de cancelar. Queda pendiente verificar suspensión, terminación abrupta y recepción física del último reporte.

## Lectura USB

InterruptInput reutiliza una transferencia y el buffer de la sesión. La cancelación solicita libusb_cancel_transfer y espera el callback antes de liberar la interfaz. El contexto por defecto es compartido. La salida por interrupción también usa transferencias asíncronas con espera acotada. Si falta el callback se conserva su estado hasta que libusb lo devuelva. El límite de retenciones es 128. La entrada ampliada transporta 64 botones, la conexión clásica conserva 16 y el inventario sondea cada segundo. Falta medir el coste de despachar eventos concurrentes con hardware y validar hot-plug.
