# Inclinación absoluta en el perfil DSU

El modo de giro continuo integra velocidad y permite girar indefinidamente. Para mantener una postura
se necesita un objetivo acotado. La inclinación absoluta transforma el desplazamiento radial filtrado
en una rotación respecto a la postura inicial. La base vertical añade 90° alrededor de X. El eje de
inclinación lateral cambia de Z a Y para mantener el control lateral respecto a la gravedad.

El error entre la orientación actual y la deseada se calcula en los ejes locales del mando. Se recorre
el arco corto con el suavizado configurado y un máximo de 720°/s. El giroscopio y la aceleración se
obtienen de la misma rotación. Un stick inmóvil conserva la inclinación sin acumular velocidad.
Al soltar el stick o la combinación de activación se vuelve a la postura inicial.

La vista previa y el servidor usan el mismo motor. Las preferencias nuevas son opcionales, de modo que
un perfil anterior conserva el giro continuo y la base horizontal. Los sensores físicos en modo automático
mantienen la prioridad. Se conserva el formato DSU de 100 bytes.
