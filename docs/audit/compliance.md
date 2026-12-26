# Cumplimiento del núcleo

Base a4aaa1d y revisión del trabajo Bluetooth. Critical implica corrupción o acceso indebido confirmado de impacto grave. High afecta aislamiento, vida útil o bloqueo. Medium cubre robustez y medición. Low corresponde a mantenibilidad. No se confirmó ningún hallazgo Critical en las rutas examinadas. La revisión no equivale a una certificación.

| Prioridad | Ruta                                          | Hallazgo                                                                                 | Criterio de cierre                                             |
| --------- | --------------------------------------------- | ---------------------------------------------------------------------------------------- | -------------------------------------------------------------- |
| High      | driver/compatibility/usb/client.cpp           | Completados externos bajo mutex en entrega, cancelación y desconexión                    | Reentrada comprobada sin bloqueo                               |
| High      | driver/src/infrastructure/usb/discovery.hpp   | Inventario copiable con lista C propietaria y fuga si el constructor lanza               | Propiedad exclusiva incluso con excepción                      |
| High      | driver/src/infrastructure/hid/native.hpp      | Manager copiable y conjunto CF sin guarda de excepciones                                 | Guardas RAII para referencias creadas                          |
| High      | driver/src/domain/protocol/hid_descriptor.hpp | Field público permite ancho cero o desplazamiento desbordado si se crea fuera del parser | Pruebas de límites y UBSan                                     |
| High      | driver/src/domain/configuration.cpp           | Desplazamiento de bits dependiente de un mapa externo                                    | Rechazar índices o longitudes mayores de 16 antes de desplazar |
| Medium    | driver/src/infrastructure/usb/session.cpp     | Recarga de preferencias en el hilo de reportes y salidas USB síncronas                   | Evaluar instantáneas y medir contención                        |
| Medium    | driver/src/infrastructure/share/peer.hpp      | Firma local sin identidad de equipo                                                      | Contrastar perfil firmado cuando esté disponible               |
| Medium    | driver/src/infrastructure/share/server.cpp    | Límite de clientes y corte por presión verificados, falta medir p99                      | Medir percentiles y separar mediciones físicas                 |
| Medium    | driver/bluetooth/PulsoRadio.mm                | Descubrimiento y desconexión sin evidencia física                                        | Repetir con Bluetooth apagado, Classic y LE                    |
| Low       | driver/build.mk                               | Faltan objetivos explícitos de análisis y variantes de compilación                       | Ejecutar controles independientes en CI                        |

## Seguimiento

Los cuatro hallazgos High de propiedad y validación se corrigieron en 3f8f18a. El cambio 2cd9c01 libera el mutex antes de entregar respuestas y comprueba reentrada en cancelación y salida. La prueba de IPC ya registra p99 y p99.9. Quedan pendientes la medición de contención durante recarga, la identidad de distribución de Apple y la prueba física de radio. Los controles de análisis cubren el dominio, el lector de vínculos y el cliente USB. La cobertura del resto de adaptadores es parcial.
