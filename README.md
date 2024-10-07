#LABORATORIO 2

**Integrantes: Maccioni Luca, Melo Agustin, Rimada Valentino, Zoppetti Angelo.**

#Metodología de trabajo:

La forma en la que encaramos este proyecto fue realizar reuniones grupales entre todos los integrantes para tener un primer contacto general con el trabajo, poder entender qué pedía el enunciado y definir la forma de trabajar a partir de ello.
Una vez que tuvimos en claro qué debiamos hacer y entendimos el procedimiento para definir e implementar una syscall, divimos el trabajo en dos grandes partes. Por un lado la implementación del semaphore.c al cual se avocaron 2 personas y por otro lado el desarrollo del programa pingpong que fue realizado por los 2 integrantes restantes. Una vez realizadas ambas partes, nos volvimos a reunir para realizar correcciones, optimizaciones y una puesta en común de todo el proyecto.

La parte que resultó más dificil fue comprender el funcionamiento de las syscalls del SO, cómo definirlas y como implementarlas, una vez sorteado ese obstáculo se nos hizo mucho mas llano y simple el trabajo. Otra gran dificultad incial fue comprender la estructura del semaforo y su utilidad.

Este laboratorio nos sirvió para comprender a grandes rasgos cómo se maneja un sistema operativo a nivel kernel y cómo se implementan sus syscalls.
Breve explicacion del uso de los semaforos en pingpong.c : La implementación de dos semáforos en este código,  permite una sincronización entre los procesos "ping" y "pong" permitiendo que se alternen correctamente. Al controlar esto explícitamente se evitan situaciones en las que ambos procesos intenten acceder a recursos compartidos al mismo tiempo, en este caso el turno para imprimir "ping" o "pong"; basicamente para tener un control eficiente de los turnos de ambos procesos