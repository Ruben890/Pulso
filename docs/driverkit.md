# Apple y DriverKit

El target de ControllerAdapter.yml y el pbxproj usan local.udc.controlleradapter y driver/signing/controllerctl.entitlements. El Makefile compila directamente y no provisiona la capacidad. Ejecutar zsh driver/tools/check-signing.zsh con la ruta del bundle ControllerAdapter.app. Comprueba firma, presencia de perfil, identificador esperado y declaración HID. Rechaza perfiles vencidos (4) e identidades, equipos o permisos inconsistentes (3). La ausencia del perfil devuelve 2. No certifica notarización ni estado del portal.

En este Mac la app instalada devolvió firma ad hoc sin TeamIdentifier, sin perfil y sin permiso en controller-adapter --check. El portal requirió sesión. La aprobación en cuenta queda sin confirmar.

1. Verificar [Identifiers](https://developer.apple.com/account/resources/identifiers/list) para el equipo y App ID exactos. Revisar [HID virtual](https://developer.apple.com/documentation/bundleresources/entitlements/com.apple.developer.hid.virtual.device) y la disponibilidad de la capacidad en el perfil.
2. Con la autorización correspondiente, regenerar el perfil para ese identificador, seleccionar equipo en Xcode, firmar y verificar el bundle resultante. Ejecutar el binario interno con --check y probar creación y retirada en un Mac de pruebas.
3. Para distribución comprobar Developer ID, hardened runtime, notarización y ticket de la aplicación completa. No se ejecutó distribución.

La publicación HID y reclamar interfaces USB son decisiones distintas. Falta un caso físico documentado de interfaz necesaria que libusb no pueda reclamar y que no tenga ruta HID nativa. No hay dext instalada ni implementada. Si se confirma, limitar IOUSBHostInterface a modelo, clase, subclase y protocolo autorizados. Evaluar com.apple.developer.driverkit y com.apple.developer.driverkit.transport.usb en la extensión, com.apple.developer.system-extension.install en el host y acceso al user client apropiado. Provisionar por target y validar activación, aprobación y desactivación mediante OSSystemExtensionRequest. No se añadieron permisos a la firma local.

## Desarrollo y distribución

Usar una revisión limpia, las versiones fijadas de SDL y libusb, el mismo Xcode y la misma arquitectura. Registrar las versiones Homebrew del SBOM. No se ha demostrado reproducibilidad bit a bit. El versionado comercial es mayor.menor.parche, con número de compilación creciente por entrega. La rama conserva 1.2.17 (31) como versión de desarrollo.

1. Ejecutar `make -j4 pulso test virtual-test bluetooth-game-test`. El paquete contiene un SBOM CycloneDX de cuatro componentes directos con SHA-256 de entradas de compilación y bibliotecas antes de la firma de distribución. No incluye los frameworks de macOS. Adjuntar fuentes y materiales de reenlace según los avisos.
2. Para pruebas locales ejecutar `zsh driver/tools/package.zsh development build/preview.noindex/Pulso.app`. El ZIP se genera en build/packages con checksum, se extrae en una carpeta temporal, se comprueba su firma y se leen los perfiles. No usar ese ZIP como lanzamiento público.
3. Para producción, generar el helper provisionado en Xcode y pasar su ruta con SIGNED_ADAPTER a make pulso. En una copia de staging firmar desde dentro hacia fuera los binarios y bibliotecas con Developer ID Application, timestamp y hardened runtime. Conservar el helper provisionado y verificar su permiso. Regenerar el SBOM con driver/tools/sbom.zsh después de firmar las bibliotecas internas y antes de firmar la app exterior. El empaquetado comprueba los hashes de SDL y libusb y la arquitectura de los binarios. No aplicar una nueva firma ad hoc.
4. Con autorización del propietario generar un ZIP de envío con ditto y ejecutar `xcrun notarytool submit Pulso.zip --keychain-profile Pulso --wait`. Solo tras la aceptación ejecutar `xcrun stapler staple Pulso.app`. Finalmente `zsh driver/tools/package.zsh distribution Pulso.app` exige firma, perfil, ticket y Gatekeeper antes de crear el ZIP final. No sube ni publica archivos. Para crear la imagen de disco de desarrollo, ejecutar `zsh driver/tools/dmg.zsh ruta-al-zip-de-desarrollo` y verificar los archivos SHA-256 generados.
5. Verificar SHA-256, cerrar el juego y Pulso, respaldar la aplicación anterior y los perfiles de ~/Library/Application Support/UDC. Reemplazar la única copia en Aplicaciones. Comprobar apertura, permisos y perfiles antes de descartar el respaldo. No cambia el formato de perfiles en esta rama. Si falla, restaurar la versión anterior y su respaldo. Para desinstalar, desactivar inicio automático y servicio, cerrar Pulso y retirar la app. Mantener preferencias salvo solicitud expresa de borrado.

## Criterio para una extensión de transporte

La lectura de atajos, la reconstrucción de Guía y Share y el cambio de perfil usan los lectores compartidos USB, HID o GameController. Esas funciones no justifican añadir una extensión DriverKit. Una extensión tampoco permite distinguir dos botones que el propio firmware expone como una única señal.

Antes de proponer un controlador de transporte, registra el modelo, la interfaz, el descriptor, la versión del sistema y el fallo reproducible de acceso desde espacio de usuario. Distingue un dispositivo ya gestionado por macOS de una interfaz sin soporte. La publicación de un mando virtual y la firma de distribución son comprobaciones independientes de ese diagnóstico.
