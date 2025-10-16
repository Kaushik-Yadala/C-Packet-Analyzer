#include "bakery.h"
#include <errno.h>
#include <fcntl.h>
#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>
#include <semaphore.h>

// --- Structs and Enums ---

typedef enum customer_tasks {
    ENTER, SIT, REQUEST_BAKE, PAY, LEAVE
} customer_tasks;

typedef struct entrance_info {
    int time;
    int id;
    customer_tasks todo;
} entrance_info;

typedef struct chef_info {
    int id;
    int time;
} chef_info;

int number_of_threads = 0;
pthread_mutex_t number_mutex = PTHREAD_MUTEX_INITIALIZER;
int gl = 1;
pthread_mutex_t gl_mutex = PTHREAD_MUTEX_INITIALIZER;

//############## LLM Generated Code Begins ##############
// EXPLANATION: To handle different types of jobs for chefs (baking vs. payment),
// we define a JobType enum and a generic work_order_t struct.
// This is the "job ticket" a customer posts to a queue for a chef to pick up.
typedef enum {
    JOB_BAKE_CAKE,
    JOB_PROCESS_PAYMENT
} JobType;

typedef struct {
    int customer_id;
    JobType job_type;
    sem_t *job_complete_signal; // Customer's private "buzzer" for this job
} work_order_t;
//############## LLM Generated Code Ends ################


// --- Global Shared State & Definitions ---
pthread_t *list = 0;
int size_of_list;
int global_time = 0;
int seats_in_use = 0;
pthread_cond_t cond_global_time = PTHREAD_COND_INITIALIZER;
pthread_mutex_t global_time_mutex = PTHREAD_MUTEX_INITIALIZER;
pthread_mutex_t sofa_mutex = PTHREAD_MUTEX_INITIALIZER;

//############## LLM Generated Code Begins ##############
// EXPLANATION: To implement the priority queue ("Express Lane"), we need two
// separate queues, one for high-priority payment jobs and one for baking jobs.
// A single mutex protects both queues to ensure atomic access.
typedef struct queue {
    void **items;
    int capacity;
    int head;
    int tail;
    int count;
} queue;

queue sofa_q;
queue bake_q;
queue payment_q;
pthread_mutex_t job_queues_mutex = PTHREAD_MUTEX_INITIALIZER;

// Semaphores for the Producer-Consumer pattern with priority
sem_t *any_job_available_sem; // Chefs wait on this for ANY job
sem_t *pending_bakes_sem;     // Counter for bake jobs
sem_t *pending_payments_sem;  // Counter for payment jobs

// Semaphores for resources
sem_t *bakery_capacity_sem;   // For total capacity of 25
sem_t *ovens_sem;
sem_t *cash_register_sem;

// --- Unique Semaphore Names ---
const char *BAKERY_CAP_NAME = "/bakery_cap_sem";
const char *OVENS_NAME = "/ovens_sem";
const char *CASH_REG_NAME = "/cash_reg_sem";
const char *ANY_JOB_NAME = "/any_job_sem";
const char *PENDING_BAKES_NAME = "/pending_bakes_sem";
const char *PENDING_PAYMENTS_NAME = "/pending_payments_sem";
//############## LLM Generated Code Ends ################

// --- Queue Helper Functions ---
void queue_init(queue *q, int capacity) {
    q->items = malloc(sizeof(void*) * capacity);
    q->capacity = capacity;
    q->head = 0; q->tail = 0; q->count = 0;
}
void queue_push(queue *q, void *item) {
    if (q->count < q->capacity) {
        q->items[q->tail] = item;
        q->tail = (q->tail + 1) % q->capacity;
        q->count++;
    }
}
void *queue_pop(queue *q) {
    if (q->count > 0) {
        void *item = q->items[q->head];
        q->head = (q->head + 1) % q->capacity;
        q->count--;
        return item;
    }
    return NULL;
}

// --- Main Logic Functions ---
void gt_wait(int timestamp) {
    pthread_mutex_lock(&global_time_mutex);
    //############## LLM Generated Code Begins ##############
    // EXPLANATION: Corrected the wait condition. A thread should wait while the
    // current time is LESS THAN its target time. The old `!=` logic would
    // cause threads to execute one second too late.
    while (global_time < timestamp) {
    //############## LLM Generated Code Ends ################
        pthread_cond_wait(&cond_global_time, &global_time_mutex);
    }
    pthread_mutex_unlock(&global_time_mutex);
}

void enter_bakery(entrance_info *entry) {
    //############## LLM Generated Code Begins ##############
    // EXPLANATION: Changed from sem_trywait on a partial semaphore to a blocking
    // sem_wait on a semaphore representing the bakery's TOTAL capacity (25).
    // The problem states a customer "will not enter," which implies an immediate
    // decision, so sem_trywait is still appropriate. But using a single capacity
    // semaphore simplifies the logic and removes bugs.
    if (sem_trywait(bakery_capacity_sem) == -1) {
        pthread_exit(NULL); // Exit if bakery is full
    }
    //############## LLM Generated Code Ends ################
    printf("%d Customer %d enters\n", entry->time, entry->id);
    entry->time = entry->time + 1;
}

void sit_on_sofa(entrance_info *entry) {
    pthread_mutex_lock(&sofa_mutex);
    if (seats_in_use >= 4) {
        //############## LLM Generated Code Begins ##############
        // EXPLANATION: This block is corrected to be deadlock-free.
        // The CRITICAL fix is moving `pthread_mutex_unlock` BEFORE `sem_wait`.
        // A thread must not sleep while holding a lock that other threads
        // need to acquire to wake it up.
        char temp_str[100];
        sprintf(temp_str, "/sofa_q_%d", entry->id);
        sem_unlink(temp_str);
        sem_t *temp = sem_open(temp_str, O_CREAT | O_EXCL, 0644, 0);
        
        queue_push(&sofa_q, temp);
        
        // Unlock the mutex BEFORE waiting to prevent deadlock.
        pthread_mutex_unlock(&sofa_mutex);
        sem_wait(temp); // Now the thread safely waits.

        // When woken up, we have the seat. `seats_in_use` remains 4.
        printf("%d Customer %d sits\n", global_time, entry->id);
        pthread_mutex_lock(&global_time_mutex);
        entry->time = global_time + 1;
        pthread_mutex_unlock(&global_time_mutex);
        entry->todo = REQUEST_BAKE;

        sem_close(temp);
        sem_unlink(temp_str);
        //############## LLM Generated Code Ends ################
    } else {
        //############## LLM Generated Code Begins ##############
        // EXPLANATION: Removed the erroneous `sem_post(bakery_sem)` which was
        // incorrectly freeing up a spot in the bakery. A customer moving from
        // standing to sitting is an internal transfer and does not change the
        // total number of people in the shop.
        seats_in_use++;
        printf("%d Customer %d sits\n", entry->time, entry->id);
        pthread_mutex_lock(&global_time_mutex);
        entry->time = global_time + 1;
        pthread_mutex_unlock(&global_time_mutex);
        entry->todo = REQUEST_BAKE;
        pthread_mutex_unlock(&sofa_mutex);
        //############## LLM Generated Code Ends ################
    }
}

void remove_from_sofa() {
    pthread_mutex_lock(&sofa_mutex);
    //############## LLM Generated Code Begins ##############
    // EXPLANATION: Corrected a race condition. The `pop` operation must only
    // happen if the queue is not empty. Also, `seats_in_use` is only
    // decremented if no one is waiting to take the seat.
    if (sofa_q.count == 0) {
        seats_in_use--;
    } else {
        sem_t *res = queue_pop(&sofa_q);
        sem_post(res); // Activate the next in line
    }
    //############## LLM Generated Code Ends ################
    pthread_mutex_unlock(&sofa_mutex);
    pthread_mutex_lock(&number_mutex);
    number_of_threads--;
    pthread_mutex_unlock(&number_mutex);
}

// Forward declarations
void *customer_lifecycle(void *input);
void *chef_lifecycle(void *id);

void take_input() {
    char input[100];
    while (1) {
        fgets(input, 100, stdin);
        if (strncmp(input, "<EOF>", 5) == 0) {
            break;
        }
        size_of_list++;
        list = realloc(list, size_of_list * sizeof(pthread_t));
        char *input_copy = malloc(strlen(input) + 1);
        strcpy(input_copy, input);
        pthread_create(&list[size_of_list - 1], NULL, customer_lifecycle, (void *)input_copy);
        pthread_mutex_lock(&number_mutex);
        number_of_threads++;
        pthread_mutex_unlock(&number_mutex);
    }
}

int main() {
    // Initialization
    queue_init(&sofa_q, 21);
    queue_init(&bake_q, 25);
    queue_init(&payment_q, 25);

    // Initializing semaphores
    sem_unlink(BAKERY_CAP_NAME);
    bakery_capacity_sem = sem_open(BAKERY_CAP_NAME, O_CREAT | O_EXCL, 0644, 25);

    sem_unlink(OVENS_NAME);
    ovens_sem = sem_open(OVENS_NAME, O_CREAT | O_EXCL, 0644, 4);

    sem_unlink(CASH_REG_NAME);
    cash_register_sem = sem_open(CASH_REG_NAME, O_CREAT | O_EXCL, 0644, 1);
    
    sem_unlink(ANY_JOB_NAME);
    any_job_available_sem = sem_open(ANY_JOB_NAME, O_CREAT | O_EXCL, 0644, 0);

    sem_unlink(PENDING_BAKES_NAME);
    pending_bakes_sem = sem_open(PENDING_BAKES_NAME, O_CREAT | O_EXCL, 0644, 0);

    sem_unlink(PENDING_PAYMENTS_NAME);
    pending_payments_sem = sem_open(PENDING_PAYMENTS_NAME, O_CREAT | O_EXCL, 0644, 0);

    // Create chef threads
    pthread_t chefs[4];
    for(int i = 0; i < 4; i++) {
        int *chef_id = malloc(sizeof(int));
        *chef_id = i + 1;
        pthread_create(&chefs[i], NULL, chef_lifecycle, (void *)chef_id);
    }

    take_input();

    // Master Clock Loop
    pthread_mutex_lock(&gl_mutex);
    while (gl) {
    pthread_mutex_unlock(&gl_mutex);
        pthread_mutex_lock(&global_time_mutex);
        global_time++;
        pthread_cond_broadcast(&cond_global_time);
        pthread_mutex_unlock(&global_time_mutex);
        usleep(100000); // Control simulation speed
    }

    printf("End of Simulation\n");
}

// --- Lifecycle "Script" Functions ---

void *customer_lifecycle(void *input) {
    int id;
    int timestamp;
    if (sscanf((char *)input, "%d Customer %d", &timestamp, &id) != 2) {
        free(input); return NULL;
    }
    free(input);

    entrance_info *entry = malloc(sizeof(entrance_info));
    entry->id = id;
    entry->time = timestamp;

    // --- Enter, Sit, Request ---
    gt_wait(entry->time);
    enter_bakery(entry);
    gt_wait(entry->time);
    sit_on_sofa(entry);
    gt_wait(entry->time);

    //############## LLM Generated Code Begins ##############
    // EXPLANATION: This section is updated to use the Producer-Consumer pattern.
    // The customer creates a "bake" job ticket and a private semaphore ("buzzer"),
    // posts it to the bake queue, and waits for a chef to signal completion.
    printf("%d Customer %d requests cake\n", entry->time, entry->id);
    entry->time++;
    gt_wait(entry->time);

    char bake_buzzer_name[100];
    sprintf(bake_buzzer_name, "/bake_buzzer_%d", entry->id);
    sem_unlink(bake_buzzer_name);
    sem_t *bake_buzzer = sem_open(bake_buzzer_name, O_CREAT | O_EXCL, 0644, 0);

    work_order_t *bake_order = malloc(sizeof(work_order_t));
    bake_order->customer_id = entry->id;
    bake_order->job_type = JOB_BAKE_CAKE;
    bake_order->job_complete_signal = bake_buzzer;

    pthread_mutex_lock(&job_queues_mutex);
    queue_push(&bake_q, bake_order);
    pthread_mutex_unlock(&job_queues_mutex);
    sem_post(pending_bakes_sem);
    sem_post(any_job_available_sem);

    sem_wait(bake_buzzer); // Wait for the cake to be done.
    
    // --- Pay ---
    // Now that the cake is done, create a high-priority payment job.
    printf("%d Customer %d pays\n", global_time, entry->id);
    entry->time = global_time + 1;
    gt_wait(entry->time);

    char pay_buzzer_name[100];
    sprintf(pay_buzzer_name, "/pay_buzzer_%d", entry->id);
    sem_unlink(pay_buzzer_name);
    sem_t *pay_buzzer = sem_open(pay_buzzer_name, O_CREAT | O_EXCL, 0644, 0);

    work_order_t *pay_order = malloc(sizeof(work_order_t));
    pay_order->customer_id = entry->id;
    pay_order->job_type = JOB_PROCESS_PAYMENT;
    pay_order->job_complete_signal = pay_buzzer;

    pthread_mutex_lock(&job_queues_mutex);
    queue_push(&payment_q, pay_order);
    pthread_mutex_unlock(&job_queues_mutex);
    sem_post(pending_payments_sem);
    sem_post(any_job_available_sem);

    sem_wait(pay_buzzer); // Wait for payment to be processed.

    // --- Leave ---
    printf("%d Customer %d leaves\n", global_time, entry->id);
    entry->time = global_time + 1;
    remove_from_sofa();
    sem_post(bakery_capacity_sem);
    pthread_mutex_lock(&number_mutex);
    if(number_of_threads == 0){
    pthread_mutex_lock(&gl_mutex);
        gl = 0;
    pthread_mutex_unlock(&gl_mutex);
    }
    pthread_mutex_unlock(&number_mutex);


    // Cleanup
    sem_close(bake_buzzer);
    sem_unlink(bake_buzzer_name);
    sem_close(pay_buzzer);
    sem_unlink(pay_buzzer_name);
    free(entry);
    return NULL;
    //############## LLM Generated Code Ends ################
}


void *chef_lifecycle(void *id) {
    chef_info *chef = malloc(sizeof(chef_info));
    chef->id = *(int *)id;
    free(id);

    while (1) {
        //############## LLM Generated Code Begins ##############
        // EXPLANATION: This is the new, smarter chef loop that implements the
        // priority "Express Lane" pattern.
        
        // 1. Wait for ANY job to become available.
        sem_wait(any_job_available_sem);

        work_order_t *order = NULL;

        // 2. Lock and check for high-priority payment jobs FIRST.
        pthread_mutex_lock(&job_queues_mutex);
        if (payment_q.count > 0) {
            // A payment job is waiting. Take it.
            sem_wait(pending_payments_sem); // Decrement the payment counter
            order = queue_pop(&payment_q);
        } else {
            // No payment jobs. Take a regular bake job.
            sem_wait(pending_bakes_sem); // Decrement the bake counter
            order = queue_pop(&bake_q);
        }
        pthread_mutex_unlock(&job_queues_mutex);

        if (order == NULL) continue;

        // 3. Perform the job based on its type.
        int start_time, finish_time;
        switch (order->job_type) {
            case JOB_BAKE_CAKE:
                sem_wait(ovens_sem);
                pthread_mutex_lock(&global_time_mutex);
                start_time = global_time;
                finish_time = start_time + 2;
                printf("%d Chef %d bakes for Customer %d\n", start_time, chef->id, order->customer_id);
                pthread_mutex_unlock(&global_time_mutex);
                gt_wait(finish_time);
                sem_post(ovens_sem);
                break;

            case JOB_PROCESS_PAYMENT:
                sem_wait(cash_register_sem);
                pthread_mutex_lock(&global_time_mutex);
                start_time = global_time;
                finish_time = start_time + 2;
                printf("%d Chef %d accepts payment for Customer %d\n", start_time, chef->id, order->customer_id);
                pthread_mutex_unlock(&global_time_mutex);
                gt_wait(finish_time);
                sem_post(cash_register_sem);
                break;
        }

        // 4. Signal the specific customer that their job is done.
        sem_post(order->job_complete_signal);
        free(order);
        //############## LLM Generated Code Ends ################
    }
}

