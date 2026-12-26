# GIP USB

```mermaid
sequenceDiagram
participant P as Sesión
participant M as Mando
P->>M: Power START
opt Anuncio interno válido
M->>P: Announce
P->>M: ACK si se solicita
P->>M: START con nueva secuencia
end
M->>P: Input
P->>M: ACK si se solicita
```

Secuencia local por sesión sin cero. ACK refleja el número recibido. La captura permanece pasiva. La máquina admite mensajes cortos del cliente principal. El estado Ready indica entrada válida. No se interpreta como negociación completa. Quedan pendientes identificación segmentada, accesorios, LED, keep-alive y verificación PDP. No se aplica un pulso de vibración para inicializar otros modelos. El generador de vibración se prueba con fixtures.
