# Movimiento por DSU en macOS

## Preparar el mando

1. Selecciona un mando en Inicio y abre **Probar → DSU**. Activa la detección de mandos en Pulso.
2. Selecciona un slot libre entre 0 y 3. Para dos mandos, repite el proceso en la segunda ficha con otro slot.
3. Deja el puerto en `26760` y empieza con 100 Hz. Pulsa **Iniciar**. Si el puerto está ocupado, elige otro entre 1024 y 65535 y cámbialo también en el cliente.
4. Selecciona **Stick** para Xbox o PowerA sin IMU. **Sensor físico** necesita muestras inerciales. **Híbrida** añade rotación y gestos sobre los sensores y usa la orientación virtual cuando faltan.
5. En reposo, comprueba una aceleración de aproximadamente 1 g de magnitud y velocidad angular cercana a cero. Prueba un giro y pulsa **Recentrar**. Para corregir el sesgo del sensor físico usa **Sensores → Calibrar giroscopio**.
6. Mantén Pulso abierto. Puedes cerrar el laboratorio. El inicio automático es opcional y el servidor se puede detener desde el panel.

## Perfiles y gestos

**Predeterminado** se aplica a las aplicaciones sin perfil propio. Para guardar ajustes por juego, añade su aplicación a Inicio y selecciónala en DSU. Pulso cambia al perfil de la aplicación en primer plano. El perfil lógico recuerda el tipo de mando que debes seleccionar en el emulador. DSU no publica un Joy-Con de sistema.

Elige un stick y dos rotaciones. Un valor negativo invierte el eje. El modificador cambia el eje horizontal por el tercero. Sin botones de activación el stick siempre controla el movimiento. Para activarlo con varios botones, mantenlos pulsados a la vez.

**Probar gesto** usa el perfil activo. Puedes disparar el gesto con botones, LT, RT o el borde del stick. Para pulsación prolongada, doble o secuencia, crea un atajo con **Ejecutar gesto DSU**. Para usarlo durante una partida habilita también los atajos en segundo plano. Si asignas la misma combinación en ambos paneles, ambos pueden activarse. La salida DSU conserva la entrada original del juego.

## Conectar un emulador

En las versiones de [Ryujinx que admiten CemuHook](https://docs.ryujinx.app/guides/setup-guide/), abre la configuración del jugador, elige el dispositivo y el tipo de mando, asigna los botones y activa el movimiento compatible con CemuHook. Usa `127.0.0.1`, el puerto de Pulso y el mismo slot. Evita enviar dos fuentes de movimiento al mismo jugador. Para [Cemu](https://github.com/cemu-project/Cemu/tree/main/src/input/api/DSU) y [Dolphin](https://github.com/dolphin-emu/dolphin/tree/master/Source/Core/InputCommon/ControllerInterface/DualShockUDPClient), comprueba que tu versión incluye un cliente DSU o DualShock UDP.

**Clientes activos** cuenta suscripciones recientes. Confirma la recepción en el propio emulador antes de probar el juego.

| Escenario pendiente          | Comprobación                                                                                   |
| ---------------------------- | ---------------------------------------------------------------------------------------------- |
| Super Mario Party y Jamboree | Seleccionar el Joy-Con requerido, mantener la inclinación, sacudir y volver al centro.         |
| Nintendo Switch Sports       | Comparar lanzamiento y giro en ambas direcciones. Repetir con dos jugadores y desconectar uno. |
| Apuntado                     | Revisar signos, sensibilidad, deriva en reposo y activación por combinación.                   |

La cámara infrarroja y otros accesorios específicos quedan fuera de DSU. La interoperabilidad con esos títulos y las versiones instaladas de los emuladores requiere pruebas reales.

## Diagnóstico

El servidor solo escucha en el Mac. Cualquier aplicación local puede suscribirse mientras esté activo. Los identificadores de slot son locales y no exponen direcciones Bluetooth reales. Tras 500 ms sin muestras, el slot deja de transmitir como conectado. Un mando que solo informa cambios puede necesitar nueva actividad. Si la identidad es ambigua, Pulso suspende el envío. Verifica el slot después de reconectar.

Para detalles técnicos consulta la [decisión de arquitectura](adr/0005-dsu.md).
