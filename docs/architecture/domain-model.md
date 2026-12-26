# Identidad y estado

El par VID/PID identifica un modelo. Un identificador de conexión puede cambiar al reconectar. Dos mandos con el mismo nombre mantienen identidades independientes.

ControllerState contiene valores normalizados de botones, ejes, cruceta y gatillos. Las capacidades determinan qué salidas admite cada adaptador. Un perfil habilitado requiere coincidencia con el dispositivo y su protocolo.

En Inicio un Pad con protocolo Paired representa un vínculo inactivo. No recibe eventos ni autoriza escritura. Un anuncio cercano es un candidato. Solo un dispositivo activo entra en la selección de mandos conectados.
