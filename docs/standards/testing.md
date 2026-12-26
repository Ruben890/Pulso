# Pruebas

- Ejecuta `make test` para contratos C++, perfiles y modelos Swift. Separa casos por comportamiento y deja al ejecutor la coordinación.
- Ejecuta `make virtual-test` para reentrada, aislamiento y desconexión con SDL3, y `make fuzz` para mutaciones deterministas de los parsers.
- Ejecuta `make sanitize` y después `make sanitize SANITIZER=thread`. Estas variantes cubren el binario de pruebas del núcleo. La prueba SDL3 es independiente.
- Ejecuta `make pulso` para verificar compilación y firma local. Comprueba con hardware los cambios de radio, batería y reconexión. Incluye un teclado, ratón y auriculares como controles negativos.

Registra fallos y límites en la [matriz](../compatibility-matrix.md). Ningún resultado automatizado sustituye la validación física por modelo y transporte.
