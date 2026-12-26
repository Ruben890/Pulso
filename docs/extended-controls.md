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

1. Elige el perfil en **Perfiles**. En el laboratorio abre **⌘ Atajos** junto a Botones.
2. Elige una activación y pulsa las casillas en el orden deseado. Los controles adicionales observados aparecen en la lista.
3. Elige la acción y ajusta la prioridad y la pausa. Pulsa **Guardar atajo**.
4. Suelta los botones antes de probar. El lápiz permite editar una regla y la papelera la elimina.

| Activación      | Condición                                                                           |
| --------------- | ----------------------------------------------------------------------------------- |
| Pulsar o soltar | Un botón y una transición. Soltar requiere haber registrado la pulsación.           |
| Mantener        | Un botón durante el intervalo. Se ejecuta una vez.                                  |
| Doble pulsación | Dos pulsaciones con liberación intermedia dentro del intervalo.                     |
| Simultáneos     | De dos a seis botones distintos dentro de la ventana y todos pulsados al completar. |
| En orden        | De dos a seis pulsaciones distintas dentro del intervalo total.                     |

Se pueden guardar 24 reglas por identidad y perfil local. Las acciones disponibles son alternar vibración, pasar al perfil siguiente o anterior y centrar la vista de movimiento. Para cambiar de perfil crea al menos dos. El cambio de perfil carga las reglas del nuevo perfil. El centrado de vista conserva la calibración.

La prioridad más alta se evalúa primero. La exclusividad descarta otras coincidencias que compartan botones en la misma muestra. Una acción ya ejecutada en una muestra anterior no se deshace. El laboratorio conserva las entradas originales. Las reglas se ejecutan durante la prueba visible y se reinician al ocultar la ventana, detener la prueba, cambiar de perfil o suspender el Mac. Los atajos del sistema y la ejecución en segundo plano quedan fuera de esta ruta.
