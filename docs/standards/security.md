# Seguridad

Trata reportes, anuncios, perfiles y mensajes IPC como entradas externas. Verifica tipos, dimensiones, longitudes y permisos antes de enviar salidas. El nombre anunciado nunca autoriza acceso al mando.

Limita las operaciones de vibración a clientes autorizados. Verifica la identidad del proceso conectado y separa permisos de lectura y escritura. No almacenes claves de enlace ni incluyas direcciones, series o tokens en diagnósticos compartidos. El identificador derivado de una dirección sigue siendo correlacionable.

Usa interfaces públicas de macOS y conserva las protecciones del sistema. Informa vulnerabilidades de forma privada con un caso mínimo sin información personal.
