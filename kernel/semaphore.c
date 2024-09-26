#include "types.h"
#include "param.h"
#include "memlayout.h"
#include "riscv.h"
#include "spinlock.h"
#include "proc.h"
#include "defs.h"
#include <stdbool.h>


#define MAX_SEM 64

struct semaphore{
    bool init;
    int value;
    struct spinlock lock;
};

struct semaphore semaphores[MAX_SEM];

void sem_init(void){
    for(int i = 0; i < MAX_SEM; i++){
        initlock(&semaphores[i].lock, "semaphore");
        semaphores[i].init = false;
        semaphores[i].value = 0;    
    }
}

int sem_open(int sem, int value){
    if(sem < 0 || sem > MAX_SEM){
        printf("ERROR");
        return 0;
    }
    struct semaphore sem_array[sem];
    if(!sem_array[sem].init){
        acquire(&sem_array[sem].lock);
        sem_array[sem].init = true;
        sem_array[sem].value = value;
        release(&sem_array[sem].lock);
    }
    return sem;
}

int sem_close(int){}

int sem_up(int){}

int sem_down(int){}