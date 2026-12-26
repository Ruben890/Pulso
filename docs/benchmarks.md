# Medición local

make test mide dos lectores del socket. `make virtual-test` procesa 500 lotes por tamaño con dos clientes locales por sesión, adaptador y SDL3 virtual. Jitter se expresa como p95 menos mediana. CPU acumulada de los hilos del proceso sobre tiempo real. RSS máximo acumulado del proceso en macOS. No mide latencia de radio, USB físico ni GameController.

Base IPC 2.208 µs de mediana y 2.25 µs p95. Primera versión v3 3.917 y 4.333 µs. Se eliminó el poll previo a cada lectura cuando hay datos disponibles. El tamaño del mensaje para 18 bytes crudos y estado es de 45 bytes.

## Muestra arm64, macOS 27.3, Apple clang 21.0.0

Tras optimizar IPC, mediana 1.542 µs y p95 1.667 µs. Otra ejecución concurrente con compilación y sanitizers dio 1.583 y 5.125 µs. Una sola muestra por condición no demuestra mejora sostenida ni menor latencia física.

| Mandos | Mediana µs/lote | p95 µs | Jitter µs | Reportes/s | CPU %   | RSS máximo bytes |
| ------ | --------------- | ------ | --------- | ---------- | ------- | ---------------- |
| 1      | 9               | 24.042 | 15.042    | 94487.5    | 101.177 | 15974400         |
| 2      | 13.583          | 28.750 | 15.167    | 124674     | 116.495 | 17268736         |
| 4      | 27.750          | 43.041 | 15.291    | 137524     | 139.387 | 19152896         |
| 6      | 35.625          | 48.958 | 13.333    | 160748     | 157.206 | 21463040         |
| 8      | 42.292          | 57.542 | 15.250    | 185309     | 173.384 | 23756800         |

El bucle se ejecuta sin pausas. CPU superior al 100 % indica uso de varios núcleos. No se midió consumo en reposo.

## Resultado final con O_NONBLOCK

La muestra anterior precede a la corrección de saturación. Con ambos sockets no bloqueantes, cinco ejecuciones independientes de build/tests dieron medianas de 3.583, 3.583, 4.250, 3.125 y 4.208 µs, con p95 de 4.250, 8.667, 8.625, 3.417 y 5.333 µs. La mediana de medianas fue 3.583 µs frente a 2.208 µs en la muestra inicial. Se conserva el cambio porque evita que un cliente congelado detenga al resto. Queda pendiente reducir el coste sin perder esa garantía.

| Mandos | Mediana µs/lote | p95 µs | Jitter µs | Reportes/s | CPU %   | RSS máximo bytes |
| ------ | --------------- | ------ | --------- | ---------- | ------- | ---------------- |
| 1      | 10.875          | 15.834 | 4.959     | 87623.2    | 102.957 | 15974400         |
| 2      | 16.334          | 22.667 | 6.333     | 116026     | 130.889 | 17268736         |
| 4      | 29.666          | 37.750 | 8.084     | 132703     | 205.006 | 19185664         |
| 6      | 44.167          | 50.208 | 6.041     | 134853     | 305.954 | 21381120         |
| 8      | 57.417          | 68.625 | 11.208    | 138874     | 292.253 | 23658496         |
