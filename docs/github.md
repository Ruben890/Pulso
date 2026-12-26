# Ramas protegidas y entregas

## Integración

El [conjunto de reglas](../.github/rulesets/protected.json) de main y master exige PR, conversaciones
resueltas, rama actualizada y **Pulso CI** satisfactorio. No hay excepciones para administradores.
Se bloquean el borrado, la reescritura y la creación de ambas ramas. Master queda reservada.
Mientras trabaje una sola persona, la revisión humana puede hacerla la propia autora del PR.
Al añadir colaboradores, actualiza las reglas en GitHub y el JSON para exigir otra aprobación.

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
