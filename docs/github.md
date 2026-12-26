# Ramas protegidas y entregas

## Activación en GitHub

Los hooks actúan en cada clon configurado. Para cubrir la interfaz web, API y otros clones se requiere
el [conjunto de reglas](../.github/rulesets/protected.json) en GitHub.

1. Integra primero el workflow y confirma que aparece el resultado **Pulso CI** en un PR. Comprueba que
   hay una segunda persona con permisos de revisión. Sin ella, la aprobación obligatoria impedirá integrar.
2. En Settings → Rules → Rulesets revisa las reglas existentes. Importa el JSON como reglas de rama si aún
   no existe, o actualiza el conjunto equivalente conservando controles más estrictos. Comprueba el estado
   Active, la fuente GitHub Actions del check y la ausencia de excepciones.
3. Verifica en Rule insights la cobertura de main y master. La regla de creación impide recrear master
   cuando no existe. Verifica en un PR de prueba que se exige una aprobación nueva tras otro commit,
   conversaciones resueltas, rama actualizada y CI satisfactoria. No pruebes forzando pushes a producción.

## Etiquetas

Incrementa la versión comercial y el número de compilación en `ui/Info.plist` mediante PR. Tras integrarlo,
desde el commit revisado de main y con autorización de entrega, crea y envía solo la etiqueta correspondiente.

```sh
git tag -a v1.2.15 -m 'Pulso 1.2.15 (29)'
git push origin refs/tags/v1.2.15
```

Una etiqueta vX.Y.Z debe coincidir con la app compilada y apuntar a un commit integrado en main.
Tras las pruebas, GitHub Actions descarga el ZIP verificado, comprueba SHA-256 y crea un borrador de
prelanzamiento. Si ya existe una entrega, revísala antes de reintentar. No muevas etiquetas publicadas.
Los PR no reciben permisos de escritura para publicar. Limita la creación de etiquetas v\* a responsables
de entrega desde los ajustes del repositorio.

La firma ad hoc solo sirve para desarrollo. La distribución pública requiere el [proceso de firma](driverkit.md),
notarización y verificación con `driver/tools/package.zsh distribution`. No publiques el ZIP de desarrollo
como versión estable.
