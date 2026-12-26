# Contribuir a Pulso

Lee [AGENTS.md](AGENTS.md) y la [arquitectura](docs/architecture/architecture.md). Parte de una rama de funcionalidad y reproduce el comportamiento antes de cambiarlo. Describe en cada revisión el contrato afectado, los riesgos, la evidencia de pruebas y la forma de revertir el cambio.

En macOS instala las herramientas de Xcode, libusb, json-c y SDL3. Si Homebrew está fuera de /opt/homebrew, exporta `BREW="$(brew --prefix)"`. Usa clang-format 19.1.7 y clang-tidy 19.1.0 como en CI.

Ejecuta por separado `make format-check`, `make analyze`, `make tidy`, `make test` y `make pulso`. Para cambios en protocolos, memoria o concurrencia aplica también la [matriz de pruebas](docs/standards/testing.md). No publiques informes de dispositivos sin retirar datos personales.

Separa los commits de implementación, herramientas y documentación cuando se puedan revisar de forma independiente. Una decisión que altera límites entre componentes necesita un registro en docs/adr con contexto, problema, alternativas, decisión, consecuencias y estado.

## Ramas y revisiones

Activa las protecciones locales con `git config --local core.hooksPath .githooks` después de revisar los
hooks. Si ya usas hooks propios, integra ambas comprobaciones sin perder los anteriores. Trabaja en
`feature/…`, `fix/…` o `docs/…` desde `main` actualizado. Abre un PR a `main`. La rama `master` queda
reservada. Se prohíben commits y pushes directos, borrado y reescritura de ambas ramas.

Cada PR debe resolver un solo problema y poder revisarse y revertirse por separado. Apunta a un máximo
de 400 líneas sumando altas y bajas. Divide primero por comportamiento y separa los cambios mecánicos.
Si una división rompe la compilación o el contrato, explica la excepción e indica un orden de lectura.
CI avisa al superar la referencia. El revisor puede pedir una división antes de aprobar.

Usa la [plantilla](.github/pull_request_template.md). Mantén la rama al día, resuelve los comentarios y
espera el resultado satisfactorio de `Pulso CI`. Mientras haya una sola persona con escritura, puede integrar
su propio PR tras revisarlo. Al ampliar el equipo, activa una aprobación independiente obligatoria.

## Uso permitido de IA

Puedes usar IA para proponer, escribir, revisar y probar cambios. Declara el alcance de la asistencia y
las comprobaciones que hiciste. La persona autora responde por cada línea y debe poder explicarla.
La revisión automática complementa la revisión humana. Un agente no puede aprobar su propia salida.

Aplica íntegramente [AGENTS.md](AGENTS.md), los [estándares C++](docs/standards/cpp-coding-standard.md),
las reglas de arquitectura, dependencias, pruebas, seguridad y licencias. Comprueba las API y la procedencia
del código. No envíes secretos, certificados, direcciones Bluetooth ni datos privados a modelos externos.
No ocultes fallos, inventes pruebas físicas ni desactives controles para integrar un cambio.

Consulta la [administración de ramas y entregas](docs/github.md).

### IntelliSense en macOS

Abre la raíz del repositorio en VS Code. La configuración Mac usa Clang de Xcode, C++20 y
`driver/src` como raíz de cabeceras. La extensión C/C++ usa el archivo `.clang-format`.
Prettier aplica el formato de JSON, YAML y Markdown. Si el índice conserva errores de otro
estándar, ejecuta **C/C++: Reset IntelliSense Database** desde la paleta de comandos.
`make protocol-header-test` comprueba cada cabecera de dominio de manera independiente.
