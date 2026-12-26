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
una rama de trabajo. El [flujo de entrega](../.github/workflows/macos.yml) conserva las pruebas de macOS,
el análisis estático, los sanitizers, la cobertura, la simulación SDL, las mediciones y el empaquetado.
El flujo solo se inicia manualmente. El ZIP, el DMG y sus sumas SHA-256 se descargan desde **Artifacts → pulso-development**.
Ninguna ejecución crea etiquetas ni publica entregas.

## Entregas de desarrollo

Actualiza `CFBundleShortVersionString` y `CFBundleVersion` en `ui/Info.plist` mediante PR.
Para una etiqueta autorizada, usa el commit verificado de `main` y comprueba que la versión coincide con la app compilada.
Por ejemplo, para la versión 1.2.17 desde ese commit, ejecuta una sola vez lo siguiente.

```sh
git fetch origin main --tags
bash driver/tools/release-tag.sh v1.2.17 build/preview.noindex/Pulso.app &&
  git tag -a v1.2.17 -m 'Pulso 1.2.17 (31)' &&
  git push origin refs/tags/v1.2.17
```

Conserva las etiquetas existentes. Al subir una etiqueta, GitHub ofrece el código fuente.
Para distribuir la app con autorización, crea una versión preliminar en **Releases** con esa etiqueta y adjunta
el ZIP, el DMG y sus sumas SHA-256 de la misma revisión. Los cambios de CI requieren revisión humana.

La firma ad hoc solo sirve para desarrollo. La distribución estable requiere el [proceso de firma](driverkit.md),
notarización y verificación con `driver/tools/package.zsh distribution`.
