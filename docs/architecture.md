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

## Controles adicionales y atajos del laboratorio

El lector entrega una máscara física de 64 bits. LabSession la entrega a LabShortcuts antes de agrupar las actualizaciones visuales. ShortcutEngine resuelve transiciones con tiempo monotónico y reglas validadas en memoria. Un temporizador acotado permite detectar pulsaciones mantenidas en mandos que solo emiten cambios. Cada reinicio invalida las acciones pendientes de la sesión anterior.

ShortcutStore guarda las reglas por identidad compartida y perfil en las preferencias locales. Hub aplica las acciones de Pulso fuera de la evaluación de botones. BackgroundShortcuts coordina hasta 16 lectores secundarios por identidad, cede la lectura al laboratorio y cancela las acciones pendientes al cambiar el contexto. Los lectores secundarios omiten la actualización visual y el registro de resultados de pruebas. El proceso del juego recibe los cambios admitidos mediante GameProfileFeed. Esta ruta no modifica el contrato v3-wide ni intercepta entradas dirigidas al juego. Consulta la [matriz de controles y activaciones](extended-controls.md).
