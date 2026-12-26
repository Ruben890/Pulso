# Referencias externas del núcleo

La [auditoría](docs/references.md) identifica las revisiones consultadas. Pulso conserva GPLv3. Para una futura incorporación, revisar el archivo individual y sus avisos. Las vías MIT, Zlib y GPL-2.0-or-later (eligiendo v3) permiten integración con GPLv3 conservando los avisos correspondientes. No asumir esa opción para archivos GPL-2.0-only.

Para Bluetooth se consultaron HIDAPI, JoyShockLibrary, Bluepad32 y xpadneo. Las revisiones, rutas y licencias están en [referencias](docs/references.md). La implementación es independiente. Se excluyen el código GPL-2.0-only de xpadneo y la pila externa de Bluepad32. Las alternativas GPLv3 de HIDAPI, MIT de JoyShockLibrary y Apache-2.0 de Bluepad32 permiten evaluar una futura integración bajo GPLv3, previa revisión por archivo y conservación de avisos.

## SDL3

Pulso distribuye una compilación modificada de [SDL3 c7d312e](https://github.com/libsdl-org/SDL/tree/c7d312e3b2b3fc5cd68019c9e511631fc4ed1f25) bajo licencia Zlib. El texto original se incluye en `Contents/Resources/SDL3-LICENSE.txt`. Los cambios de Pulso están en `driver/compatibility/sdl` y adaptan los reportes Bluetooth de Xbox, los nombres de clases Objective-C y la compilación en rutas con espacios. Esta biblioteca se identifica como PulsoSDL3.dylib.

El paquete incorpora libusb y json-c en controllerctl y ControllerAdapter. Sus textos se incluyen en Resources como libusb-COPYING.txt y json-c-COPYING.txt. Antes de redistribuir, adjuntar las versiones exactas de fuentes, parches y materiales de reenlace que exijan las licencias.
