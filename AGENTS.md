# Ingeniería de Pulso

- Antes de editar, inspecciona la rama, el flujo real, los contratos, las dependencias y las pruebas afectadas. Trabaja en una rama de funcionalidad y conserva los cambios ajenos.
- Mantén C++20 en el núcleo, Objective-C++ para interoperabilidad pública de Apple y SwiftUI en la interfaz. Ningún parser depende de SDK, UI, sockets o libusb. Consulta [arquitectura](docs/architecture/architecture.md) y [dependencias](docs/architecture/dependency-rules.md).
- Valida entradas antes de indexar, reservar o escribir. Usa tipos cerrados, RAII y vistas prestadas con vida útil explícita. Ninguna excepción debe cruzar callbacks C o hilos. Nunca llames código externo bajo un mutex.
- Separa control y procesamiento de entradas. Acota colas y reintentos, cancela y drena antes de liberar recursos. No agregues E/S de disco, JSON ni registros por reporte a la ruta de entrada.
- Conserva USB, HID, Bluetooth, perfiles y permisos. No reclames dispositivos nativos ni publiques duplicados. No uses APIs privadas, credenciales Bluetooth ni cambios de SIP o AMFI.
- Sigue [el estándar C++](docs/standards/cpp-coding-standard.md) y [la guía de contribución](CONTRIBUTING.md). Registra decisiones relevantes en docs/adr.
- Compila, comprueba formato, análisis estático, pruebas y sanitizers pertinentes. Mide antes y después de optimizar. No elimines pruebas, desactives diagnósticos ni declares compatibilidad sin evidencia. Documenta bloqueos, hardware y resultados reales.
- Haz commits independientes por responsabilidad. Publica o abre PR únicamente con autorización.
- Se permite asistencia de IA bajo las [reglas de contribución](CONTRIBUTING.md). Mantén PR pequeños, declara la asistencia y deja la aprobación a una persona independiente. Nunca omitas hooks, revisiones o controles de CI.
- No hagas commits ni pushes directos a main o master. Crear etiquetas remotas, publicar releases o modificar las protecciones del servidor requiere autorización explícita.
