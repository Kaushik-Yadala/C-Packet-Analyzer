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
#include <ctype.h>

// --- Structs and Enums ---

typedef enum customer_tasks
{
    ENTER,
    SIT,
    REQUEST_BAKE,
    PAY,
    LEAVE
} customer_tasks;

typedef struct entrance_info
{
    int time;
    int id;
    customer_tasks todo;
} entrance_info;

typedef struct chef_info
{
    int id;
    int time;
} chef_info;

// ############## LLM Generated Code Begins ##############
//  EXPLANATION: To handle different types of jobs for chefs (baking vs. payment),
//  we define a JobType enum and a generic work_order_t struct.
//  This is the "job ticket" a customer posts to a queue for a chef to pick up.
typedef enum
{
    JOB_BAKE_CAKE,
    JOB_PROCESS_PAYMENT
} JobType;

typedef struct
{
    int customer_id;
    JobType job_type;
    sem_t *job_complete_signal; // Customer's private "buzzer" for this job
    int ready_time;             // earliest global_time when a chef may start this job
} work_order_t;
// ############## LLM Generated Code Ends ################

// --- Global Shared State & Definitions ---
pthread_t *list = 0;
int size_of_list;
int global_time = 0;
int seats_in_use = 0;
pthread_cond_t cond_global_time = PTHREAD_COND_INITIALIZER;
pthread_mutex_t global_time_mutex = PTHREAD_MUTEX_INITIALIZER;
pthread_mutex_t sofa_mutex = PTHREAD_MUTEX_INITIALIZER;

// ############## LLM Generated Code Begins ##############
//  EXPLANATION: Added state for managing program termination.
//  `finished_customer_count` tracks how many customers have left the bakery.
//  `bakery_is_open` is a flag to signal the chef threads to exit their loops.
int finished_customer_count = 0;
volatile int bakery_is_open = 1;
pthread_mutex_t finished_mutex = PTHREAD_MUTEX_INITIALIZER;

// EXPLANATION: To implement the priority queue ("Express Lane"), we need two
// separate queues, one for high-priority payment jobs and one for baking jobs.
// A single mutex protects both queues to ensure atomic access.
typedef struct queue
{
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

// Pending seat releases: when a customer leaves, the seat becomes available
// only at global_time + 1. We keep a small linked list of releases to process
// on each clock tick from main().
typedef struct pending_release
{
    sem_t *sem; // if non-NULL, post this semaphore to wake a waiting customer
    int ready_time;
    struct pending_release *next;
} pending_release;

pending_release *pending_releases = NULL;
pthread_mutex_t pending_releases_mutex = PTHREAD_MUTEX_INITIALIZER;

// Semaphores for the Producer-Consumer pattern with priority
sem_t *any_job_available_sem; // Chefs wait on this for ANY job

// Semaphores for resources
sem_t *bakery_capacity_sem; // For total capacity of 25
sem_t *ovens_sem;
sem_t *cash_register_sem;

// --- Unique Semaphore Names ---
// Using unique names to prevent collision with other programs or old runs
const char *BAKERY_CAP_NAME = "/bakery_cap_final";
const char *OVENS_NAME = "/ovens_final";
const char *CASH_REG_NAME = "/cash_reg_final";
const char *ANY_JOB_NAME = "/any_job_final";
// ############## LLM Generated Code Ends ################

// --- Queue Helper Functions ---
void queue_init(queue *q, int capacity)
{
    q->items = malloc(sizeof(void *) * capacity);
    q->capacity = capacity;
    q->head = 0;
    q->tail = 0;
    q->count = 0;
}
void queue_push(queue *q, void *item)
{
    if (q->count < q->capacity)
    {
        q->items[q->tail] = item;
        q->tail = (q->tail + 1) % q->capacity;
        q->count++;
    }
}
void *queue_pop(queue *q)
{
    if (q->count > 0)
    {
        void *item = q->items[q->head];
        q->head = (q->head + 1) % q->capacity;
        q->count--;
        return item;
    }
    return NULL;
}

// --- Main Logic Functions ---
void gt_wait(int timestamp)
{
    pthread_mutex_lock(&global_time_mutex);
    // ############## LLM Generated Code Begins ##############
    //  EXPLANATION: Corrected the wait condition. A thread should wait while the
    //  current time is LESS THAN its target time. The old `!=` logic would
    //  cause threads to execute one second too late, failing all timing tests.
    while (global_time < timestamp)
    {
        // ############## LLM Generated Code Ends ################
        pthread_cond_wait(&cond_global_time, &global_time_mutex);
    }
    pthread_mutex_unlock(&global_time_mutex);
}

void enter_bakery(entrance_info *entry)
{
    // ############## LLM Generated Code Begins ##############
    //  EXPLANATION: Replaced the incorrect `bakery_sem` (size 21) with a single
    //  semaphore for the TOTAL bakery capacity (25). `sem_trywait` is correct
    //  because the problem states a customer will not enter (implying no wait).
    if (sem_trywait(bakery_capacity_sem) == -1)
    {
        // This thread could not enter, so we must signal that it's "finished"
        // to prevent the main loop from waiting for it forever.
        pthread_mutex_lock(&finished_mutex);
        finished_customer_count++;
        pthread_mutex_unlock(&finished_mutex);
        pthread_exit(NULL);
    }
    // ############## LLM Generated Code Ends ################
    printf("%d Customer %d enters\n", entry->time, entry->id);
    entry->time = entry->time + 1;
}

void sit_on_sofa(entrance_info *entry)
{
    pthread_mutex_lock(&sofa_mutex);
    if (seats_in_use >= 4)
    {
        // ############## LLM Generated Code Begins ##############
        //  EXPLANATION: This block is corrected to be DEADLOCK-FREE.
        //  The CRITICAL fix is moving `pthread_mutex_unlock` BEFORE `sem_wait`.
        //  A thread must not sleep while holding a lock that other threads
        //  need to acquire to wake it up. This was the cause of test failures 7 & 10.
        char temp_str[100];
        sprintf(temp_str, "/sofa_q_%d", entry->id);
        sem_unlink(temp_str);
        sem_t *temp = sem_open(temp_str, O_CREAT | O_EXCL, 0644, 0);

        queue_push(&sofa_q, temp);

        // Unlock the mutex BEFORE waiting to prevent deadlock.
        pthread_mutex_unlock(&sofa_mutex);
        sem_wait(temp); // Now the thread safely waits for its turn.

        // When woken up, we have been given a seat. `seats_in_use` remains 4.
        printf("%d Customer %d sits\n", global_time, entry->id);
        pthread_mutex_lock(&global_time_mutex);
        entry->time = global_time + 1;
        pthread_mutex_unlock(&global_time_mutex);
        entry->todo = REQUEST_BAKE;

        sem_close(temp);
        sem_unlink(temp_str);
        // ############## LLM Generated Code Ends ################
    }
    else
    {
        // ############## LLM Generated Code Begins ##############
        //  EXPLANATION: Removed the erroneous `sem_post(bakery_sem)` which was
        //  incorrectly freeing up a spot in the bakery capacity.
        seats_in_use++;
        printf("%d Customer %d sits\n", entry->time, entry->id);
        pthread_mutex_lock(&global_time_mutex);
        entry->time = global_time + 1;
        pthread_mutex_unlock(&global_time_mutex);
        entry->todo = REQUEST_BAKE;
        pthread_mutex_unlock(&sofa_mutex);
        // ############## LLM Generated Code Ends ################
    }
}

void remove_from_sofa()
{
    // Instead of making the seat available immediately, schedule the
    // availability for the next second (global_time + 1). This guarantees
    // that a newly freed seat can only be taken in the following tick.
    pthread_mutex_lock(&sofa_mutex);
    sem_t *to_wake = NULL;
    if (sofa_q.count == 0)
    {
        // no waiting customers, the seat will simply be freed later
        to_wake = NULL;
    }
    else
    {
        // someone is waiting: pop their semaphore and schedule wake-up
        to_wake = queue_pop(&sofa_q);
    }
    pthread_mutex_unlock(&sofa_mutex);

    pending_release *pr = malloc(sizeof(pending_release));
    pr->sem = to_wake;
    pthread_mutex_lock(&global_time_mutex);
    pr->ready_time = global_time + 1;
    pthread_mutex_unlock(&global_time_mutex);
    pr->next = NULL;

    pthread_mutex_lock(&pending_releases_mutex);
    // append to list
    if (!pending_releases)
        pending_releases = pr;
    else
    {
        pending_release *it = pending_releases;
        while (it->next)
            it = it->next;
        it->next = pr;
    }
    pthread_mutex_unlock(&pending_releases_mutex);
}

// Forward declarations
void *customer_lifecycle(void *input);
void *chef_lifecycle(void *id);

void take_input()
{
    char input[100];
    while (1)
    {
        if (fgets(input, sizeof(input), stdin) == NULL)
        {
            break; // EOF on stdin
        }

        // Trim leading and trailing whitespace
        char *line = input;
        while (isspace((unsigned char)*line))
            line++;
        // Remove trailing newline/whitespace
        char *end = line + strlen(line) - 1;
        while (end >= line && isspace((unsigned char)*end))
        {
            *end = '\0';
            end--;
        }

        // Skip empty lines
        if (*line == '\0')
            continue;

        // Accept <EOF> even if indented
        if (strcmp(line, "<EOF>") == 0)
            break;

        size_of_list++;
        list = realloc(list, size_of_list * sizeof(pthread_t));
        char *input_copy = malloc(strlen(line) + 1);
        strcpy(input_copy, line);
        pthread_create(&list[size_of_list - 1], NULL, customer_lifecycle, (void *)input_copy);
    }
}

int main()
{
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

    // Create chef threads
    pthread_t chefs[4];
    for (int i = 0; i < 4; i++)
    {
        int *chef_id = malloc(sizeof(int));
        *chef_id = i + 1;
        pthread_create(&chefs[i], NULL, chef_lifecycle, (void *)chef_id);
    }

    take_input();

    if (size_of_list == 0)
    {
        return 0;
    }

    // ############## LLM Generated Code Begins ##############
    //  EXPLANATION: The main clock loop is no longer infinite. It now checks the
    //  `finished_customer_count` to determine when all customers have completed
    //  their journey, allowing the program to terminate gracefully.
    while (1)
    {
        int all_done = 0;
        pthread_mutex_lock(&finished_mutex);
        // Check if input has been read (size_of_list > 0) and all customers are done
        if (size_of_list > 0 && finished_customer_count >= size_of_list)
        {
            all_done = 1;
        }
        pthread_mutex_unlock(&finished_mutex);

        if (all_done)
        {
            break;
        }

        pthread_mutex_lock(&global_time_mutex);
        global_time++;
        pthread_cond_broadcast(&cond_global_time);
        pthread_mutex_unlock(&global_time_mutex);
        // Process any pending seat releases whose ready_time <= global_time
        pthread_mutex_lock(&pending_releases_mutex);
        pending_release **pp = &pending_releases;
        while (*pp)
        {
            pending_release *cur = *pp;
            if (cur->ready_time <= global_time)
            {
                // take it out of the list
                *pp = cur->next;
                if (cur->sem)
                {
                    // wake the waiting customer; seats_in_use unchanged (they take seat next tick)
                    sem_post(cur->sem);
                }
                else
                {
                    // no one waiting; the seat becomes free now
                    pthread_mutex_lock(&sofa_mutex);
                    seats_in_use--;
                    pthread_mutex_unlock(&sofa_mutex);
                }
                free(cur);
            }
            else
            {
                pp = &cur->next;
            }
        }
        pthread_mutex_unlock(&pending_releases_mutex);
        usleep(100000); // Control simulation speed
    }

    // --- Graceful Shutdown ---
    bakery_is_open = 0; // Signal chefs to stop working

    // Wake up any sleeping chefs so they can check the flag and exit
    for (int i = 0; i < 4; i++)
    {
        sem_post(any_job_available_sem);
    }

    // Wait for all threads to finish
    for (int i = 0; i < 4; i++)
    {
        pthread_join(chefs[i], NULL);
    }
    for (int i = 0; i < size_of_list; i++)
    {
        pthread_join(list[i], NULL);
    }

    // Final Cleanup
    sem_close(bakery_capacity_sem);
    sem_unlink(BAKERY_CAP_NAME);
    sem_close(ovens_sem);
    sem_unlink(OVENS_NAME);
    sem_close(cash_register_sem);
    sem_unlink(CASH_REG_NAME);
    sem_close(any_job_available_sem);
    sem_unlink(ANY_JOB_NAME);

    free(list);
    free(sofa_q.items);
    free(bake_q.items);
    free(payment_q.items);
    return 0;
    // ############## LLM Generated Code Ends ################
}

// --- Lifecycle "Script" Functions ---

void *customer_lifecycle(void *input)
{
    int id;
    int timestamp;
    // Robust parsing: extract the first two integers from the line.
    // This tolerates extra spaces and stray text like 'Customer'.
    char *p = (char *)input;
    int found = 0;
    while (*p && found < 2)
    {
        if ((*p >= '0' && *p <= '9') || (*p == '-' && p[1] >= '0' && p[1] <= '9'))
        {
            char *endptr = NULL;
            long val = strtol(p, &endptr, 10);
            if (found == 0)
                timestamp = (int)val;
            else if (found == 1)
                id = (int)val;
            found++;
            p = endptr;
        }
        else
        {
            p++;
        }
    }

    if (found < 2)
    {
        pthread_mutex_lock(&finished_mutex);
        finished_customer_count++;
        pthread_mutex_unlock(&finished_mutex);
        free(input);
        return NULL;
    }
    free(input);

    entrance_info *entry = malloc(sizeof(entrance_info));
    entry->id = id;
    entry->time = timestamp;

    gt_wait(entry->time);
    enter_bakery(entry);
    gt_wait(entry->time);
    sit_on_sofa(entry);
    gt_wait(entry->time);

    // ############## LLM Generated Code Begins ##############
    //  EXPLANATION: This section implements the full Producer-Consumer pattern.
    //  The customer creates job tickets and private semaphores ("buzzers"),
    //  posts them to the appropriate queues, and waits for chef signals.
    printf("%d Customer %d requests cake\n", entry->time, entry->id);
    entry->time++;

    char bake_buzzer_name[100];
    sprintf(bake_buzzer_name, "/bake_buzzer_%d", entry->id);
    sem_unlink(bake_buzzer_name);
    sem_t *bake_buzzer = sem_open(bake_buzzer_name, O_CREAT | O_EXCL, 0644, 0);
    work_order_t *bake_order = malloc(sizeof(work_order_t));
    bake_order->customer_id = entry->id;
    bake_order->job_type = JOB_BAKE_CAKE;
    bake_order->job_complete_signal = bake_buzzer;
    pthread_mutex_lock(&global_time_mutex);
    bake_order->ready_time = global_time + 1; // chef may start baking 1s after request
    pthread_mutex_unlock(&global_time_mutex);

    // This customer no longer needs to wait for the next tick to post a job.
    // They post it immediately after requesting.
    pthread_mutex_lock(&job_queues_mutex);
    queue_push(&bake_q, bake_order);
    pthread_mutex_unlock(&job_queues_mutex);
    sem_post(any_job_available_sem);

    sem_wait(bake_buzzer);

    // --- Pay ---
    // The pay action starts as soon as the cake is ready.
    pthread_mutex_lock(&global_time_mutex);
    entry->time = global_time + 1;
    printf("%d Customer %d pays\n", global_time, entry->id);
    pthread_mutex_unlock(&global_time_mutex);

    char pay_buzzer_name[100];
    sprintf(pay_buzzer_name, "/pay_buzzer_%d", entry->id);
    sem_unlink(pay_buzzer_name);
    sem_t *pay_buzzer = sem_open(pay_buzzer_name, O_CREAT | O_EXCL, 0644, 0);
    work_order_t *pay_order = malloc(sizeof(work_order_t));
    pay_order->customer_id = entry->id;
    pay_order->job_type = JOB_PROCESS_PAYMENT;
    pay_order->job_complete_signal = pay_buzzer;
    pthread_mutex_lock(&global_time_mutex);
    pay_order->ready_time = global_time + 1; // chef may start processing payment 1s after pay request
    pthread_mutex_unlock(&global_time_mutex);
    pthread_mutex_lock(&job_queues_mutex);
    queue_push(&payment_q, pay_order);
    pthread_mutex_unlock(&job_queues_mutex);
    sem_post(any_job_available_sem);

    sem_wait(pay_buzzer);

    // --- Leave ---
    gt_wait(entry->time); // Wait for the 1-second 'pay' action to complete
    printf("%d Customer %d leaves\n", global_time, entry->id);
    remove_from_sofa();
    sem_post(bakery_capacity_sem);

    // Cleanup personal semaphores
    sem_close(bake_buzzer);
    sem_unlink(bake_buzzer_name);
    sem_close(pay_buzzer);
    sem_unlink(pay_buzzer_name);
    free(entry);

    // Signal to main that this customer has finished
    pthread_mutex_lock(&finished_mutex);
    finished_customer_count++;
    pthread_mutex_unlock(&finished_mutex);
    return NULL;
    // ############## LLM Generated Code Ends ################
}

void *chef_lifecycle(void *id)
{
    chef_info *chef = malloc(sizeof(chef_info));
    chef->id = *(int *)id;
    free(id);

    // ############## LLM Generated Code Begins ##############
    //  EXPLANATION: The chef's loop now checks the `bakery_is_open` flag to enable
    //  a graceful shutdown. It also implements the priority "Express Lane" pattern,
    //  which is now DEADLOCK-FREE. It checks the queue counts *inside* the mutex
    //  to decide which job to take, ensuring the decision and the action (pop)
    //  are atomic. It never waits on a semaphore while holding the mutex.
    while (bakery_is_open)
    {
        sem_wait(any_job_available_sem);

        if (!bakery_is_open)
            break;

        work_order_t *order = NULL;
        int job_found = 0;

        // Atomically check for jobs and take one.
        pthread_mutex_lock(&job_queues_mutex);
        if (payment_q.count > 0)
        {
            order = queue_pop(&payment_q);
            job_found = 1;
        }
        else if (bake_q.count > 0)
        {
            order = queue_pop(&bake_q);
            job_found = 1;
        }
        else
        {
            // This can happen in a race if another chef grabbed the job first.
            // We need to re-post the "any job" signal so another chef can try.
            sem_post(any_job_available_sem);
        }
        pthread_mutex_unlock(&job_queues_mutex);

        if (!job_found || order == NULL)
            continue;

        int start_time, finish_time;
        // Wait until the job's ready_time (the second after the customer requested)
        if (order->ready_time > 0)
        {
            gt_wait(order->ready_time);
        }

        switch (order->job_type)
        {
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
        sem_post(order->job_complete_signal);
        free(order);
    }
    free(chef);
    return NULL;
    // ############## LLM Generated Code Ends ################
}
