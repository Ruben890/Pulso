# Incorporar mandos

Usar controllerctl devices --all --json y native status antes de reclamar USB. El catálogo en shared/compatibility conserva perfiles sin versión y añade schemaVersion 1, transporte USB, evidencia pending o fixture y salida Automatic. Validar con controllerctl profiles validate. Un perfil de hasta 64 KiB todavía necesita un protocolo admitido y coincidencia de interfaz. No se interpretan scripts. No se habilitaron modelos por similitud de fabricante.

Preferencias en Library/Application Support/UDC por VID-PID-serie hexadecimal. Sin serie se admite port-ID numérico, estable únicamente mientras se conserve la ubicación y dependiente de la sesión cuando falta ubicación. Para compensación individual se prioriza el mismo nombre con sufijo .compensation.json y validación de serie, con lectura heredada por VID-PID. Quedan pendientes series repetidas y edición gráfica del fallback sin serie.
