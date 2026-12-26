# ADR 0002 · Publicación y propiedad de las interfaces

Aceptada para la rama de consolidación. Mantener IOHIDManager para observar mandos nativos. Usar libusb solo para interfaces aprobadas y sin controlador nativo. El servicio publica mediante IOHIDUserDevice únicamente si dispone de la capacidad correspondiente. Los perfiles para juegos por adaptador funcionan de forma independiente.

OpenJoystickDriver incluye perfiles de compatibilidad que combinan descriptores, identidad y salidas específicas. También contempla una sesión USBDriverKit. Pulso conserva la identidad de origen en su descriptor genérico y evita atribuirle reconocimiento por GameController. Una personalidad adicional necesita pruebas independientes por aplicación y revisión de la identidad antes de habilitarse.

La prueba con Xbox BLE mostró un dispositivo nativo en tres consumidores. La denegación al crear un dispositivo virtual con CoreHID no demuestra que haga falta reclamar una interfaz USB. No hay un fallo físico reproducido que justifique una extensión ahora. Una dext añade privilegios, aprobación y recuperación a la instalación. Reabrir la decisión con VID/PID, firmware, clase, subclase, protocolo, resultado de libusb, estado del controlador nativo y una prueba de que el dispositivo queda inutilizable sin la extensión. Seguir entonces el procedimiento de [DriverKit](../driverkit.md).

El plano de control prepara perfiles fuera del hilo USB y mantiene un solo reemplazo pendiente. Cada sesión conserva la propiedad del buffer y del publicador. El despachador compartido procesa eventos mientras haya entradas asíncronas. El laboratorio Bluetooth usa la configuración de apertura. Para aplicar una configuración nueva a un juego SDL se debe volver a abrir el juego.
