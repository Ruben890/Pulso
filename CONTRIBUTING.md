# Contribuir a Pulso

Lee [AGENTS.md](AGENTS.md) y la [arquitectura](docs/architecture/architecture.md). Parte de una rama de funcionalidad y reproduce el comportamiento antes de cambiarlo. Describe en cada revisión el contrato afectado, los riesgos, la evidencia de pruebas y la forma de revertir el cambio.

En macOS instala las herramientas de Xcode, libusb, json-c y SDL3. Si Homebrew está fuera de /opt/homebrew, exporta `BREW="$(brew --prefix)"`. Usa clang-format 19.1.7 y clang-tidy 19.1.0 como en CI.

Ejecuta por separado `make format-check`, `make analyze`, `make tidy`, `make test` y `make pulso`. Para cambios en protocolos, memoria o concurrencia aplica también la [matriz de pruebas](docs/standards/testing.md). No publiques informes de dispositivos sin retirar datos personales.

Separa los commits de implementación, herramientas y documentación cuando se puedan revisar de forma independiente. Una decisión que altera límites entre componentes necesita un registro en docs/adr con contexto, problema, alternativas, decisión, consecuencias y estado.
