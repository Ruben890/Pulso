# Botones adicionales y atajos

Abre **Probar → Iniciar prueba** y deja los botones en reposo. Pulsa cada control por separado y mira qué casilla se ilumina. Un número identifica una entrada del informe, no necesariamente una posición física. Pulso conserva hasta 64 posiciones por muestra.

## Controles por modelo

| Modelo                                  | Señal o referencia                                             | Cómo comprobarlo                                                                                                    |
| --------------------------------------- | -------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------- |
| PowerA 20D6:200C                        | AG-L y AG-R en la vista trasera                                | Si se ilumina A al pulsar AG-L, el firmware puede estar repitiendo A. Un atajo de A responderá a ambas pulsaciones. |
| Xbox Elite 045E:02E3, 0B00, 0B05 y 0B22 | P1 a P4 como referencias traseras                              | Comprueba si aparece una entrada independiente. Las etiquetas no asignan bits a las palancas.                       |
| Xbox Series 045E:0B12                   | Share en informes GIP admitidos                                | Busca Share al pulsar el botón. La ruta nativa puede entregar otra distribución.                                    |
| DualSense Edge 054C:0DF2                | Fn-L, Fn-R, trasero izquierdo y derecho en informes extendidos | Comprueba las posiciones 14 a 17. El informe Bluetooth simple carece de esos campos.                                |
| DualSense 054C:0CE6                     | PS, panel táctil y micrófono en el informe extendido           | Los bits reservados superiores se ignoran.                                                                          |
| Otros mandos                            | Índices de entrada                                             | Pulsa dos botones juntos para comprobar si ambos se registran.                                                      |

Los marcadores son orientativos. La vista posterior del laboratorio utiliza el modelo de referencia. Personalizar y Configurar ocultan los marcadores si se ha elegido otra ilustración. La correspondencia física de los botones adicionales está pendiente de validación.

## Crear una combinación

1. Elige el perfil en **Perfiles**. Abre **Configurar → Mapeo → Atajos**. También puedes pulsar **⌘** junto a Botones en el laboratorio.
2. Elige una activación y pulsa **Detectar botones**. Con el mando en reposo, pulsa los botones y elige **Terminar captura**. También puedes pulsar las casillas. Para una secuencia, pulsa un botón cada vez.
3. Elige la acción y ajusta la prioridad y la pausa. Pulsa **Guardar atajo**.
4. Suelta los botones antes de probar. El lápiz permite editar una regla y la papelera la elimina.

| Activación      | Condición                                                                           |
| --------------- | ----------------------------------------------------------------------------------- |
| Pulsar o soltar | Un botón y una transición. Soltar requiere haber registrado la pulsación.           |
| Mantener        | Un botón durante el intervalo. Se ejecuta una vez.                                  |
| Doble pulsación | Dos pulsaciones con liberación intermedia dentro del intervalo.                     |
| Simultáneos     | De dos a seis botones distintos dentro de la ventana y todos pulsados al completar. |
| En orden        | De dos a seis pulsaciones distintas dentro del intervalo total.                     |

Se pueden guardar 24 reglas por identidad y perfil local. Las acciones disponibles son alternar vibración, pasar al perfil siguiente o anterior y centrar la vista de movimiento o pausar y reanudar el movimiento por stick en una sesión SDL3 compatible. Para cambiar de perfil crea al menos dos. El cambio de perfil carga las reglas del nuevo perfil. El centrado de vista conserva la calibración.

La prioridad más alta se evalúa primero. La exclusividad descarta otras coincidencias que compartan botones en la misma muestra. Una acción ya ejecutada en una muestra anterior no se deshace. El laboratorio conserva las entradas originales. Las reglas se reinician al cambiar de aplicación, cambiar de perfil o suspender el Mac. Durante la captura se interrumpe la ejecución de atajos del mando que estás configurando.

## Usar atajos mientras juegas

1. En Inicio, añade el juego a **Aplicaciones** si quieres limitar el atajo a ese juego.
2. En **Atajos**, activa **Atajos en segundo plano** para ese mando. Elige el juego o **Todas las aplicaciones**. Esta opción se comparte entre los perfiles de ese mando. Cada perfil conserva su propia lista de reglas.
3. Para probar, configura **Simultáneos**, pulsa LS y RS, selecciona **Alternar vibración** y pulsa **Guardar atajo**. Suelta los botones y vuelve a pulsarlos juntos. Evita combinaciones que el juego ya utilice.
4. Puedes cerrar el laboratorio. Mantén Pulso abierto en la barra de menús y el escaneo activo. Para cargar los ajustes en juegos compatibles usa **Abrir con Pulso**. Si eliges un juego concreto, debe estar en primer plano.

El cambio de perfil requiere al menos dos perfiles. Guarda la combinación en ambos si quieres volver con los mismos botones. Centrar la vista requiere el laboratorio. Para pausar el movimiento por stick, activa su salida antes de abrir el juego. La pausa se aplica a la sesión SDL3 en primer plano al actualizar el perfil. No modifica las preferencias de lanzamiento.

El mando debe estar disponible para lectura compartida. Un juego con acceso exclusivo puede impedir la lectura. Estas acciones no envían teclas ni suprimen los botones originales. Los juegos con mapas fijos al inicio pueden requerir que vuelvas a abrirlos.

## Programar AG-L y AG-R en PowerA Enhanced Wired

Pulsa **Program** en la parte trasera. Cuando parpadee el indicador, pulsa el botón que quieres repetir y después AG-L o AG-R. El indicador deja de parpadear. Repite la operación para el otro lado. La asignación se guarda en el mando. Consulta el [manual de PowerA Enhanced Wired para Xbox Series X|S](https://www.powera.com/contentassets/9d8d40779b1347c5ac91fd0312d7d936/powera-enhanced-wired-controller-for-xbox-series-x-s_user-manual_1625879335.pdf).

Por ejemplo, asigna LS a AG-L y RS a AG-R. En Pulso elige **Simultáneos → Detectar botones**, pulsa ambos y termina la captura. Si Pulso muestra LS y RS, la combinación también responderá a los clics de ambos sticks.

## Transferir reglas y comprobar coincidencias

El menú **Transferir atajos e historial** permite copiar las reglas de un perfil y pegarlas en otro. Revisa las acciones antes de confirmar el reemplazo. Las reglas usan índices de entrada. Al cambiar de modelo, comprueba que los números correspondan a los mismos controles. La transferencia omite las preferencias de segundo plano y la aplicación elegida.

Pulso conserva en memoria hasta 32 coincidencias del mando seleccionado. Puedes copiar o borrar el historial. Contiene fecha y acción, sin identificadores del dispositivo ni rutas. Una coincidencia confirma el reconocimiento del gesto. Comprueba el efecto en el juego por separado.

## Colocar un marcador

En **Probar**, pulsa el botón adicional para que Pulso registre su índice. Abre el icono de mando junto a **Botones** y elige **Colocar marcador**. Selecciona la entrada, la vista y un nombre de hasta ocho caracteres. Ajusta X e Y sobre la imagen y pulsa **Guardar**. **Restablecer** quita esa posición personalizada. El marcador sigue al mando al cambiar de tamaño la ventana. La etiqueta es visual y no cambia la entrada que recibe el juego.
