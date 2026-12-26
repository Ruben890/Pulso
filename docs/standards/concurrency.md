# Concurrencia

Documenta el propietario de cada cola y la condición de parada. El cliente USB admite hasta 256 solicitudes y conserva ocho reportes anticipados. Ante saturación devuelve ocupado o descarta el reporte más antiguo según la cola.

Extrae cada solicitud bajo exclusión mutua y libera el bloqueo antes de notificar. Al desconectar impide nuevas operaciones y completa las pendientes una vez. El propietario debe finalizar el cliente fuera del hilo lector y después de detener nuevos envíos. Prueba cancelación reentrante y cierre bajo carga.
