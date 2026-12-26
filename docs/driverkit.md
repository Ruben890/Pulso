# Apple y DriverKit

El target de ControllerAdapter.yml y el pbxproj usan local.udc.controlleradapter y driver/signing/controllerctl.entitlements. El Makefile compila directamente y no provisiona la capacidad. Ejecutar zsh driver/tools/check-signing.zsh con la ruta del bundle ControllerAdapter.app. Comprueba firma, presencia de perfil, identificador esperado y declaración HID. Rechaza perfiles vencidos (4) e identidades, equipos o permisos inconsistentes (3). La ausencia del perfil devuelve 2. No certifica notarización ni estado del portal.

En este Mac la app instalada devolvió firma ad hoc sin TeamIdentifier, sin perfil y sin permiso en controller-adapter --check. El portal requirió sesión. La aprobación en cuenta queda sin confirmar.

1. Verificar [Identifiers](https://developer.apple.com/account/resources/identifiers/list) para el equipo y App ID exactos. Revisar [HID virtual](https://developer.apple.com/documentation/bundleresources/entitlements/com.apple.developer.hid.virtual.device) y la disponibilidad de la capacidad en el perfil.
2. Con la autorización correspondiente, regenerar el perfil para ese identificador, seleccionar equipo en Xcode, firmar y verificar el bundle resultante. Ejecutar el binario interno con --check y probar creación y retirada en un Mac de pruebas.
3. Para distribución comprobar Developer ID, hardened runtime, notarización y ticket de la aplicación completa. No se ejecutó distribución.

La publicación HID y reclamar interfaces USB son decisiones distintas. Falta un caso físico documentado de interfaz necesaria que libusb no pueda reclamar y que no tenga ruta HID nativa. No hay dext instalada ni implementada. Si se confirma, limitar IOUSBHostInterface a modelo, clase, subclase y protocolo autorizados. Evaluar com.apple.developer.driverkit y com.apple.developer.driverkit.transport.usb en la extensión, com.apple.developer.system-extension.install en el host y acceso al user client apropiado. Provisionar por target y validar activación, aprobación y desactivación mediante OSSystemExtensionRequest. No se añadieron permisos a la firma local.
