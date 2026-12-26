# 0003 · Salida por sesión y configuración de juegos

## Decisión

- Cada sesión GIP inicializa antes de admitir efectos. El escritor reutiliza una transferencia y atiende primero la parada, después hasta 16 órdenes de protocolo en orden de llegada y finalmente el último efecto. Los efectos caducan a los 100 ms. Hay un intervalo mínimo de 8 ms entre efectos activos. La parada no espera ese intervalo. Una escritura que ya está en curso puede retrasarla.
- El cierre descarta la cola y solicita la neutralización si hubo vibración. Una transferencia cuyo callback no llega conserva la memoria y la referencia USB. El límite es cuatro transferencias por dispositivo identificado y 128 globales por proceso. El despachador sigue drenando y la sesión queda aislada hasta la liberación. Una reconexión con otro identificador no hereda ese estado.
- El catálogo puede incluir `variant` con fabricante, firmware, clase, botones, listas de reportes y capacidades. Estos metadatos no autorizan escrituras. Una variante desconocida no adquiere un adaptador por declarar motores.
- Un juego abierto con el adaptador SDL3 recibe la configuración inicial y un identificador aleatorio de sesión. Pulso actualiza un archivo privado mediante reemplazo atómico. El lector comprueba propietario, tipo, enlaces, tamaño, estructura e identificadores antes de publicar una instantánea inmutable. Los callbacks usan la última instantánea sin abrir archivos. Si el adaptador no puede leer actualizaciones, conserva el estado previo.
- El mapeo de diez botones conserva las entradas adicionales. El campo opcional `extraButtons` permuta los índices del 10 al 63. Los clientes clásicos siguen recibiendo los primeros 16 bits. Las palancas que el firmware duplica en otro botón no se pueden separar por software.

## Consecuencias

Los consumidores que capturan el catálogo de sensores al abrir el mando requieren reinicio para añadir un sensor. Un fallo de otro proceso o una desconexión física puede impedir la entrega de la última parada. El sistema nunca libera una transferencia que libusb pueda seguir utilizando.
