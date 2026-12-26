# Ramas protegidas y entregas

## Integración

El [conjunto de reglas](../.github/rulesets/protected.json) de main y master exige PR, conversaciones
resueltas, rama actualizada y **Pulso CI** satisfactorio. No hay excepciones para administradores.
Se bloquean el borrado, la reescritura y la creación de ambas ramas. Master queda reservada.
Mientras trabaje una sola persona, la revisión humana puede hacerla la propia autora del PR.
Al añadir colaboradores, actualiza las reglas en GitHub y el JSON para exigir otra aprobación.

## Verificaciones de Pulso CI

El [workflow de macOS](../.github/workflows/macos.yml) solicita una máquina ARM64 por ejecución.
El trabajo `build` comparte la instalación de dependencias y ejecuta en orden los controles de calidad,
las pruebas, ASan con UBSan, TSan, la cobertura, la simulación SDL, el fuzzing y las mediciones.
Las mediciones terminan antes de compilar y empaquetar la app para evitar competir por CPU.
En **Artifacts** encontrarás la cobertura, las métricas SDL y el paquete si se completó cada etapa.

**Pulso CI** solo pasa si `build` finaliza con éxito. Un commit nuevo en el mismo PR cancela la ejecución
anterior. Los envíos a `main` y las ejecuciones manuales conservan su propia ejecución.

- Si el trabajo se cancela sin ejecutar pasos, revisa **Annotations**. Si GitHub no consiguió asignar una
  máquina, espera a que termine el flujo y usa **Re-run jobs → Re-run failed jobs**.
- Si falla un paso, abre su registro y reproduce el comando con la [guía de pruebas](testing.md).
  El reintento de `build` repite todas las verificaciones de macOS.

## Entregas de desarrollo

Actualiza la versión comercial y la compilación en `ui/Info.plist` mediante PR para cada nueva entrega.
Los PR generan y comprueban el DMG y ZIP. Tras integrar en main y superar todas las pruebas, Actions crea
la etiqueta vX.Y.Z en el commit verificado y publica un prelanzamiento con ambos archivos y sus sumas SHA-256.
La versión 1.2.15 genera v1.2.15. Abrir el DMG y arrastrar Pulso a Aplicaciones.

Si la release ya existe, se conserva. Una etiqueta de otra revisión detiene el proceso. Si falla la publicación,
comprueba los borradores y los archivos adjuntos en Releases antes de reintentar la misma ejecución.
También puedes ejecutar el workflow manualmente sobre main. Las ramas de trabajo no publican.
No muevas etiquetas existentes. Los cambios de CI requieren revisión humana antes de integrar.

La firma ad hoc solo sirve para desarrollo. La distribución estable requiere el [proceso de firma](driverkit.md),
notarización y verificación con `driver/tools/package.zsh distribution`.
