# Validación reproducible

Desde la raíz en macOS con Xcode, libusb, json-c, SDL2 y SDL3 disponibles mediante Homebrew. Usar BREW="$(brew --prefix)" si el prefijo difiere.

```sh
make -j4 test virtual-test pulso probes
make sanitize
make sanitize SANITIZER=thread
make fuzz
codesign --verify --deep --strict build/preview.noindex/Pulso.app
zsh driver/tools/check-signing.zsh build/preview.noindex/Pulso.app/Contents/Helpers/ControllerAdapter.app
```

La verificación de perfil termina con código 2 al faltar el perfil en una compilación ad hoc. Los otros objetivos comprueban Swift, catálogo, calibración, protocolos, fragmentación byte a byte, clientes con y sin permiso, ID repetido, saturación, reconexión y aislamiento de mandos. make fuzz ejecuta 20000 mutaciones deterministas con ASan y UBSan. make libfuzzer requiere un compilador con libclang_rt.fuzzer_osx.a, ausente en el Xcode probado. La CI añade trabajos independientes de pruebas con SDL3 y sanitizers. La ejecución remota queda pendiente.

Para hardware registrar modelo, transporte, versión de macOS, descriptor, ruta elegida y resultado por consumidor. Probar desconexión mientras se mantiene pulsado un botón y mientras gira un stick, repetir con dos mandos del mismo modelo y suspender el equipo. Comparar controllerctl native status y virtual status antes y después. No publicar seriales ni reportes privados.

## Varios mandos

Instala SDL3 con `brew install sdl3` y ejecuta `make virtual-test`. La prueba conecta 1, 2, 4, 6, 8 y 16 mandos mediante la API de joysticks virtuales de SDL3. Para cada grupo verifica botones, gatillos y ejes por canal, retira un mando y comprueba que los demás mantienen su estado. Los dispositivos solo existen en el proceso de prueba.

Con CMake y Ninja instalados, `make bluetooth-games` genera la biblioteca SDL3 de Pulso. Ejecuta `make bluetooth-game-test` para comprobar dos perfiles independientes, rutas desconocidas y reportes truncados con AddressSanitizer y UndefinedBehaviorSanitizer.

Ejecuta `make coverage` en macOS con Xcode para comprobar dependencias directas de los protocolos y medir las líneas de driver/src enlazadas por el ejecutable C++. Los procesos hijos generan perfiles independientes. Consulta build/coverage/report.txt y build/coverage/html/index.html. La medición excluye la UI y las aplicaciones externas.

## Xbox por Bluetooth

Para repetir la prueba de Xbox, ejecutar make probes y consultar build/controllerctl native status. Copiar únicamente el registryID temporal del mando al argumento de build/controllerctl bluetooth center ID. Dejar ambos sticks en reposo durante cinco segundos. Contar líneas de cuatro ejes. Repetir tras suspensión y reconexión. Contrastar por separado build/gamecontroller, build/sdl2 y build/sdl3. build/corehid intenta crear un dispositivo inactivo y requiere autorización. No publicar la salida sin depurar del inventario.

## Cobertura Swift

Ejecutar `make swift-coverage`. Se instrumentan las fuentes enlazadas por el runner de contratos de Swift, incluidos modelos, persistencia y calibración. Abrir build/swift-coverage/html/index.html para ver líneas por archivo. No incluye la renderización de SwiftUI. GitHub Actions conserva ambos informes de cobertura.

## Firma y diagnóstico

`make test` incluye `make signing-test`. Comprueba una combinación válida y rechaza
fechas imposibles, inválidas o vencidas, discrepancias de equipo e identificadores y ausencia del permiso
en el perfil o en la firma.
La prueba de datos no comprueba la cadena de certificados ni concede permisos de macOS.

`build/controllerctl signing status` informa sobre la firma de la herramienta.
`build/controllerctl transport` y `build/controllerctl protocol` permiten revisar las interfaces observadas.

Para medir el procesamiento local de reportes, ejecuta `build/controllerctl benchmark`. La medición excluye el transporte y el juego.

## Fuzzing con LLVM

Usa `make libfuzzer FUZZ_RUNS=100000`. Si Xcode carece de libclang_rt.fuzzer_osx.a,
indica `FUZZ_ENGINE=/ruta/libFuzzer.a` en la misma orden. Para LLVM 21.1.0, desde
`compiler-rt/lib/fuzzer` de las fuentes oficiales, compila el motor en un directorio limpio
con `clang++ -std=c++20 -fsanitize=address -O1 -g -c Fuzzer*.cpp` y
`ar rcs libFuzzer.a Fuzzer*.o`. Usa el mismo compilador y arquitectura para Pulso.
El objetivo instrumenta los parsers con cobertura, ASan y UBSan. Los casos que causen
un fallo se conservan en build para reproducirlos antes de añadir una prueba de regresión.

### Presupuesto de rendimiento SDL

Ejecuta `make benchmark > build/benchmark.log` y `awk -f driver/tests/benchmark.awk build/benchmark.log`.
CI guarda las 24 combinaciones de 125, 250, 500 y 1000 Hz con 500 lotes por combinación. El umbral inicial
detecta regresiones graves en máquinas compartidas. Exige al menos el 65 % del caudal objetivo, p95
hasta 5 ms, p99 hasta 20 ms y un pico de memoria de hasta 256 MiB. También comprueba que los descriptores
abiertos permanezcan estables durante 100 ciclos. Compara las medianas en el mismo equipo sin otras cargas.
Estos tiempos corresponden al procesamiento de un lote local, no a la latencia física en juegos.

## Vibración desde SDL

`make game-rumble-test` abre un joystick virtual con las API de SDL2 y SDL3. El callback de prueba
convierte las intensidades al formato GIP y usa el cliente y servidor IPC de Pulso. Se comprueban
la intensidad de ambos motores, la parada y el aislamiento del segundo servidor. En macOS con
sdl2-compat se prueba la capa de compatibilidad. Quedan fuera el backend físico, la traducción
interna del juego y la respuesta mecánica del mando.

## Variación de los intervalos

El laboratorio calcula la desviación estándar de los intervalos entre reportes individuales en ventanas de al menos 500 ms. Omite la medición con entregas agrupadas y reinicia la ventana tras una pausa superior a un segundo. La dispersión temporal por sí sola no permite contar reportes perdidos.

Para revisar la compatibilidad de cabeceras de dominio con C++20, ejecutar `make protocol-header-test`. Cada cabecera se compila por separado.
