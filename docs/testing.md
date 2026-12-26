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

## Resultado local

En arm64 macOS 27.3 se completaron test, virtual-test, pulso, probes, fuzz, sanitize con address,undefined y sanitize con thread. Se verificó la firma ad hoc del paquete de preview. La prueba de cliente lento reprodujo un bloqueo antes de activar O_NONBLOCK. Con el cambio pasaron las tres configuraciones. No se ejecutaron pruebas físicas, notarización ni distribución.

## Varios mandos

Instala SDL3 con `brew install sdl3` y ejecuta `make virtual-test`. La prueba conecta 1, 2, 4, 6 y 8 mandos mediante la API de joysticks virtuales de SDL3. Para cada grupo verifica botones, gatillos y ejes por canal, retira un mando y comprueba que los demás mantienen su estado. Los dispositivos solo existen en el proceso de prueba.

Con CMake y Ninja instalados, `make bluetooth-games` genera la biblioteca SDL3 de Pulso. Ejecuta `make bluetooth-game-test` para comprobar dos perfiles independientes, rutas desconocidas y reportes truncados con AddressSanitizer y UndefinedBehaviorSanitizer.
