#include "types.h"
#include "param.h"
#include "memlayout.h"
#include "riscv.h"
#include "spinlock.h"
#include "proc.h"
#include "syscall.h"
#include "defs.h"
#include <stdbool.h>

#define MAX_SEM 64

struct semaphore{
    int init;
    int value;
    struct spinlock lock;
};

struct semaphore semaphores[MAX_SEM];

void sem_init(void){ //inicializamos el semaforo 
    for(int i = 0; i < MAX_SEM; i++){
        initlock(&(semaphores[i].lock), "semaphore");
        semaphores[i].init = 0;
        semaphores[i].value = 0;    
    }
}

int sem_open(int sem, int value){
    if(sem < 0 || sem > MAX_SEM){
        printf("ERROR: semaforo invalido(open)"); // pongo open para saber donde fallo despues lo sacamos en el final
        return 0;
    }
    int sem_actual = sem;
    if(semaphores[sem].init != 0){          //si sem esta libre lo uso sino:
        sem_actual=0;                       //iteramos todos los semaforos del array a fuerza bruta para ver cual esta sin usarse.
        while(semaphores[sem_actual].init && sem_actual<MAX_SEM){ //cuando devuelve falso entonces encontramos el que no se esta usando
            sem_actual++;
        }
        if(sem_actual==MAX_SEM){
            printf("ERROR: no hay semaforos sin uso");
            return 0;
        }
    }
    acquire(&(semaphores[sem_actual].lock)); //adquiero el lock
    semaphores[sem_actual].init=1;
    semaphores[sem_actual].value=value;
    release(&(semaphores[sem_actual].lock)); //suelto el lock

    return sem_actual; // devuelve el indice del semaforo en uso
}

int sem_close(int sem){

    if(sem < 0 || sem > MAX_SEM){
        printf("ERROR: semaforo invalido(close)"); // pongo close para saber donde fallo despues lo sacamos en el final
        return 0;
    }

    acquire(&(semaphores[sem].lock));
    semaphores[sem].init=0;
    semaphores[sem].value=0;
    release(&(semaphores[sem].lock));

    return sem;
}

int sem_up(int sem){ //puede ser que se intente hacer up de un sem
    if (sem < 0 || sem >= MAX_SEM){
        printf("ERROR: semaforo invalido(up)"); // pongo up para saber donde fallo despues lo sacamos en el final
        return 0;
    }
    acquire(&(semaphores[sem].lock));
    if(semaphores[sem].init==1){
        if(semaphores[sem].value==0){ //si esta "dormido", lo "levantamos"
            wakeup(&semaphores[sem]);
        }
        semaphores[sem].value++;
    } else{
        printf("ERROR: Semáforo cerrado");
    }
    release(&(semaphores[sem].lock));

    return sem;
}

int sem_down(int sem){
    if (sem < 0 || sem >= MAX_SEM){
        printf("ERROR: semaforo invalido(down)"); // pongo down para saber donde fallo despues lo sacamos en el final
        return 0;
    }
    
    acquire(&(semaphores[sem].lock));
    if(semaphores[sem].init==1){
        while (semaphores[sem].value==0){ // mientras el semaforo este en 0 significa que esta dormido y tiene que esperar un up que le hace wakeup.
            sleep(&(semaphores[sem]), &(semaphores[sem].lock));
        }
        semaphores[sem].value--;
    } else{
         printf("ERROR: Semáforo cerrado");
    }
    release(&semaphores[sem].lock);

    return sem;
}