# Ingeniería de Pulso

- Antes de editar, inspecciona la rama, el flujo real, los contratos, las dependencias y las pruebas afectadas. Trabaja en una rama de funcionalidad y conserva los cambios ajenos.
- Mantén C++20 en el núcleo, Objective-C++ para interoperabilidad pública de Apple y SwiftUI en la interfaz. Ningún parser depende de SDK, UI, sockets o libusb. Consulta [arquitectura](docs/architecture/architecture.md) y [dependencias](docs/architecture/dependency-rules.md).
- Valida entradas antes de indexar, reservar o escribir. Usa tipos cerrados, RAII y vistas prestadas con vida útil explícita. Ninguna excepción debe cruzar callbacks C o hilos. Nunca llames código externo bajo un mutex.
- Separa control y procesamiento de entradas. Acota colas y reintentos, cancela y drena antes de liberar recursos. No agregues E/S de disco, JSON ni registros por reporte a la ruta de entrada.
- Conserva USB, HID, Bluetooth, perfiles y permisos. No reclames dispositivos nativos ni publiques duplicados. No uses APIs privadas, credenciales Bluetooth ni cambios de SIP o AMFI.
- Sigue [el estándar C++](docs/standards/cpp-coding-standard.md) y [la guía de contribución](CONTRIBUTING.md). Registra decisiones relevantes en docs/adr.
- Compila, comprueba formato, análisis estático, pruebas y sanitizers pertinentes. Mide antes y después de optimizar. No elimines pruebas, desactives diagnósticos ni declares compatibilidad sin evidencia. Documenta bloqueos, hardware y resultados reales.
- Haz commits independientes por responsabilidad. Publica o abre PR únicamente con autorización.
- Se permite asistencia de IA bajo las [reglas de contribución](CONTRIBUTING.md). Mantén PR pequeños, declara la asistencia y reserva la decisión de integrar a una persona. Nunca omitas hooks, revisiones o controles de CI.
- No hagas commits ni pushes directos a main o master. Crear etiquetas remotas, publicar releases o modificar las protecciones del servidor requiere autorización explícita.

## Contratos tipados y pruebas por comportamiento

- Aplica estas reglas en todo Pulso, incluidos C++20, Objective-C++, Swift, herramientas y pruebas.
- Separa por responsabilidad dentro del módulo. Usa `const/` para constantes, nombres externos, claves, rutas,
  límites y catálogos, `enum/` para conjuntos cerrados y `dto/` para registros de intercambio. Separa los
  conversores y la lógica de los datos. No crees carpetas vacías ni un archivo global de constantes.
- Convierte texto externo a tipos internos en el adaptador. Para nombres de dispositivos, estados, acciones y
  comandos usa catálogos de registros tipados que asocien el valor externo y su enum. Una lista de strings
  sin tipo de dominio es insuficiente. Conserva exactamente los valores serializados, los casos desconocidos,
  los permisos, las traducciones y la compatibilidad con datos anteriores.
- Mantén los mensajes visibles en los recursos de localización y sus funciones de presentación. No uses textos
  traducidos para decidir comportamiento. Usa constantes con nombre para textos técnicos y formatos de protocolo.
- Separa escenarios de prueba por comportamiento en archivos propios, también los grupos de `static_assert`.
  El runner solo coordina. Separa las fixtures de los escenarios. Usa valores esperados independientes de las
  constantes de producción para detectar cambios de contrato. Prueba entradas válidas, desconocidas y límites.
- Al mover o añadir archivos, actualiza las dependencias de compilación y verifica que los incluyan las pruebas,
  la cobertura y la aplicación. Comprueba el formato también de los archivos nuevos sin seguimiento de Git.
- Los contratos usados por varias capas o funcionalidades viven en `driver/shared/` o `ui/shared/`, según el
  consumidor. Usa sus subcarpetas `const/`, `enum/` y `model/`. Reutiliza los constructores de rutas, prefijos,
  extensiones, claves y límites. Mantén las rutas privadas de cada módulo junto a su adaptador.
- Escribe nombres, mensajes técnicos, diagnósticos y excepciones en inglés. Para la interfaz usa claves en
  inglés y recursos de internacionalización de Pulso según el idioma seleccionado. Verifica los catálogos
  español e inglés, los parámetros de formato y los valores históricos guardados antes de cambiar una clave.
- Todo archivo de prueba, incluidos `*_test.*`, runners, fixtures y escenarios, pertenece al árbol de pruebas
  correspondiente (`driver/tests/` o `ui/Tests/`, con fixtures comunes en `shared/tests/`). Refleja la funcionalidad en subcarpetas, por ejemplo
  `driver/tests/compatibility/sdl/`. No mezcles pruebas con los archivos de producción.
- Si una función combina varias operaciones independientes, separa su coordinación de los manejadores por
  comportamiento. Usa tablas tipadas, Strategy o Factory según el problema. Evita asignaciones por reporte.

## Clean Architecture por funcionalidad

- El dominio contiene entidades, objetos de valor, reglas, parámetros y resultados puros. No declares ni
  consumas DTO, incluso desde shared. No introduzcas JSON, serialización, almacenamiento, servicios externos
  ni presentación. Cambiar el nombre de un DTO no elimina su dependencia.
- Los comandos y consultas pertenecen a aplicación. Los DTO externos y los mappers de almacenamiento,
  red y proveedores viven en infraestructura. Presentación adapta los modelos a la interfaz. Conserva las
  reglas en dominio y la dirección de las dependencias hacia dentro en cada funcionalidad.
- Ejecuta `make architecture-test` y añade pruebas de regresión de lectura y escritura con datos históricos
  independientes de los modelos cuando cambien adaptadores o mappers.
- En todas las capas y funcionalidades, declara los enums en archivos dentro de `enum/`, también en
  herramientas y pruebas. Conserva el ámbito de los tipos anidados con extensiones o alias. Los catálogos
  de constantes sin casos van en `const/` y no deben ser enums de negocio.

## Cohesión y contratos

- Agrupa enums pequeños y constantes de una misma responsabilidad en sus carpetas correspondientes. Evita
  crear un archivo por símbolo. Separa componentes cuando tengan consumidores o motivos de cambio distintos.
- Asocia explícitamente cada enum con su representación externa. No uses la posición de declaración como
  índice de un contrato. Prueba ambos sentidos de la conversión y conserva el orden de salida público.
