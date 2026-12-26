# Ramas protegidas y entregas

## Integración

El [conjunto de reglas](../.github/rulesets/protected.json) de main y master exige PR, conversaciones
resueltas, rama actualizada y **Pulso CI** satisfactorio. No hay excepciones para administradores.
Se bloquean el borrado, la reescritura y la creación de ambas ramas. Master queda reservada.
Mientras trabaje una sola persona, la revisión humana puede hacerla la propia autora del PR.
Al añadir colaboradores, actualiza las reglas en GitHub y el JSON para exigir otra aprobación.

## Verificaciones de Pulso CI

Temporalmente, [Pulso CI](../.github/workflows/tests.yml) ejecuta solo las pruebas portátiles de C++20
en Ubuntu para cada PR y cada envío a `main` o `master`. Puedes reproducirlas con
`make portable-test CXX=clang++`. Cubren GIP, Xbox 360, receptores, Sony, Nintendo y movimiento.
Un resultado verde no acredita la compilación de SwiftUI ni la respuesta de mandos físicos.

Para ejecutar la validación completa, abre **Actions → Pulso para macOS → Run workflow** y selecciona
una rama de trabajo. El [flujo manual](../.github/workflows/macos.yml) conserva las pruebas de macOS,
el análisis estático, los sanitizers, la cobertura, la simulación SDL, las mediciones y el empaquetado.
Seleccionar `main` también habilita la publicación tras una compilación satisfactoria.

## Entregas de desarrollo

El merge a `main` ya no publica automáticamente. Para una entrega autorizada, actualiza la versión y la
compilación en `ui/Info.plist` mediante PR. Tras integrar, ejecuta **Pulso para macOS** sobre `main`.
Si se superan los controles, Actions crea la etiqueta `vX.Y.Z` y publica el ZIP, el DMG y sus sumas SHA-256.

Si la release ya existe, se conserva. Una etiqueta de otra revisión detiene el proceso. Si falla la publicación,
comprueba los borradores y los archivos adjuntos en Releases antes de reintentar la misma ejecución.
Las ramas de trabajo no publican.
No muevas etiquetas existentes. Los cambios de CI requieren revisión humana antes de integrar.

La firma ad hoc solo sirve para desarrollo. La distribución estable requiere el [proceso de firma](driverkit.md),
notarización y verificación con `driver/tools/package.zsh distribution`.
