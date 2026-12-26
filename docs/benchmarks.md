# Medición local

make test mide dos lectores del socket. make virtual-test simula 500 lotes por tamaño con dos clientes locales por sesión, adaptador y SDL3 virtual. Jitter se expresa como p95 menos mediana. CPU acumulada de los hilos del proceso sobre tiempo real. RSS máximo acumulado del proceso en macOS. No mide latencia de radio, USB físico ni GameController.

Base IPC 2.208 µs de mediana y 2.25 µs p95. Primera versión v3 3.917 y 4.333 µs. Se eliminó el poll previo a cada lectura cuando hay datos disponibles. El tamaño del mensaje para 18 bytes crudos y estado es de 45 bytes.
