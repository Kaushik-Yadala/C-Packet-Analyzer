#include "bakery.h"
#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/_pthread/_pthread_mutex_t.h>
#include <sys/semaphore.h>
#include <time.h>

typedef enum customer_tasks{
	ENTER,
	SIT,
	REQUEST_BAKE,
	PAY
}customer_tasks;

typedef struct entrance_info{
	int time;
	int id;
	customer_tasks todo;
} entrance_info;

typedef struct chef_ifo{
	int id;
	int time;
} chef_info;

// definitions
pthread_t * list = 0; int size_of_list; int list_curr_index;
int global_time = 0;
int seats_in_use = 0;
pthread_cond_t cond_global_time = PTHREAD_COND_INITIALIZER; // the conditional lock for global time that all threads wait on
pthread_mutex_t global_time_mutex = PTHREAD_MUTEX_INITIALIZER;
pthread_mutex_t sofa_q_mutex = PTHREAD_MUTEX_INITIALIZER;
pthread_mutex_t sofa_mutex = PTHREAD_MUTEX_INITIALIZER;

// defining the necessary semaphores
// bakery semaphore
sem_t * bakery_sem;// semaphore of size 21
char * bakery_sem_name = "bakery";
// baking_sem
sem_t * baker_sem;// semaphore of size 4, start with 0
char * baker_sem_name = "baking";
// cake_sem
sem_t * customer_sem;// semaphore of size 4, start with 0
char * customer_sem_name = "cake";

// queue stuff start
typedef struct queue{
	sem_t ** ls;
	int max_size;
	int curr_size;
} queue;

queue * initialize_queue(int size){

	queue * q = malloc(sizeof(queue));
	q->ls = malloc(size * sizeof(sem_t *));
	q->max_size = size;
	q->curr_size = 0;
	
	return q;
}

sem_t * pop(queue * q){
	
	if(q->curr_size == 0){
		return NULL; //empty q
	}

	sem_t * popped = q->ls[0];
	for(int i = 1; i<q->curr_size; i++){
		q->ls[i-1] = q->ls[i];
	}
	(q->curr_size)--;
	return popped;
}

int push(queue * q, sem_t * p){
	
	if(q->curr_size == q->max_size){
		return -1; //full q
	}

	q->ls[q->curr_size] = p;

	(q->curr_size)++;

	return 0;
}
// queue stuff end

queue sofa_q;

void gt_wait(int timestamp){
	pthread_mutex_lock(&global_time_mutex);
	while(global_time != timestamp){
		pthread_cond_wait(&cond_global_time, &global_time_mutex);
	}
	pthread_mutex_unlock(&global_time_mutex);
}


// customer functions
void enter_bakery(entrance_info * entry){

	int ret = sem_trywait(bakery_sem);
	if(ret == EAGAIN){
		// no more space in the bakery kill thread
		pthread_exit(NULL);
	}
	printf("%d Customer %d enters\n", entry->time, entry->id);
	entry->time = entry->time+1;
	entry->todo = SIT;
}

void sit_on_sofa(entrance_info * entry){

	pthread_mutex_lock(&sofa_mutex);
	if(seats_in_use>=4){

		// create a semaphore for this particular thread that will be activated afterwards
		char temp_str[100];
		sprintf(temp_str, "sofa q %d", entry->id);
		sem_unlink(temp_str);
		sem_t * temp = sem_open(temp_str, O_CREAT | O_EXCL, 0644, 0);
		push(&sofa_q, temp);
		pthread_mutex_unlock(&sofa_mutex);
		sem_wait(temp);

		// continuation to get a new customer seated
		sem_post(bakery_sem);
		printf("%d Customer %d sits\n", entry->time, entry->id);
		pthread_mutex_lock(&global_time_mutex);
		entry->time = global_time+1;
		pthread_mutex_unlock(&global_time_mutex);
		entry->todo = REQUEST_BAKE;
		sem_close(temp);

	}else{
		sem_post(bakery_sem);
		seats_in_use++;
		printf("%d Customer %d sits\n", entry->time, entry->id);
		pthread_mutex_lock(&global_time_mutex);
		entry->time = global_time+1;
		pthread_mutex_unlock(&global_time_mutex);
		entry->todo = REQUEST_BAKE;
		pthread_mutex_unlock(&sofa_mutex);
	}

}

void remove_from_sofa(){
	pthread_mutex_lock(&sofa_mutex);

	if(sofa_q.curr_size == 0){
		seats_in_use--;
	}else{
		sem_t * res = pop(&sofa_q);
		sem_post(res);// ensures to activate the next in line
	}
	pthread_mutex_unlock(&sofa_mutex);
}

void get_cake(entrance_info * entry){

	sem_post(baker_sem);// getting a chef to bake
	sem_wait(customer_sem); // waiting for the cake to be done
	pthread_mutex_lock(&global_time_mutex);
	entry->time = global_time;
	pthread_mutex_unlock(&global_time_mutex);
	printf("cake done at: %d\n", global_time);
}

// baker functions

void * bake_cake(void * id){

	//intializing the baker
	chef_info * chef = malloc(sizeof(chef_info));
	chef->id = *((int *) id);
	pthread_mutex_lock(&global_time_mutex);
	chef->time = global_time;
	pthread_mutex_unlock(&global_time_mutex);

	// the main loop to see whether there is a cake to bake
	while(1){
		sem_wait(baker_sem);
		pthread_mutex_lock(&global_time_mutex);
		printf("%d chef %d starts baking\n", global_time, chef->id);
		pthread_mutex_unlock(&global_time_mutex);
		chef->time = chef->time+2;
		gt_wait(chef->time);
		sem_post(customer_sem); // informing the customer a cake has been done [TODO: implement queue]
	}
	
}

void pay(){

}

void accept_payment(){

}

void * create_thread(void * input){

	//parse the input
	int id;
	int timestamp;

	sscanf((char *)input, "%d customer %d", &timestamp, &id);

	// initialize a struct
	entrance_info * entry = malloc(sizeof(entrance_info));
	entry->id = id;
	entry->time = timestamp;
	entry->todo = ENTER;

	//initial wait for the clock
	gt_wait(entry->time);

	//start the functions as the thread has reached its correct timestamp
	enter_bakery(entry);
	gt_wait(entry->time);

	sit_on_sofa(entry);
	gt_wait(entry->time);

	// for ordering cake
	printf("%d customer %d requests cake\n", entry->time, entry->id);
	entry->time ++; // ensuring that the baker gets intimated the next second
	gt_wait(entry->time);
	get_cake(entry);

	//end stuff
	free(input);

}

void take_input(){

	char input[100];

	while(1){

		fgets(input, 100, stdin);

		if(!strcmp(input, "<EOF>\n")){
			break;
		}

		size_of_list++;
		list = realloc(list, size_of_list*sizeof(pthread_t));
		
		char *input_copy = malloc(strlen(input) + 1);
		strcpy(input_copy, input);
		pthread_create(&list[size_of_list-1], NULL, create_thread, (void *)input_copy);
	}
}

int main(){

	size_of_list = 0;
	list_curr_index = 0;
	global_time = 0;

	sofa_q.curr_size = 0;
	sofa_q.max_size = 21;
	sofa_q.ls = malloc(sofa_q.max_size * sizeof(sem_t *));

	pthread_t chef1;
	pthread_t chef2;
	pthread_t chef3;
	pthread_t chef4;

	//initializing semaphores
	sem_unlink(bakery_sem_name);//making sure to remove any previously created semaphores
	bakery_sem = sem_open(bakery_sem_name, O_CREAT | O_EXCL, 0644, 21);
	if(bakery_sem == SEM_FAILED){
		perror("Unable to create bakery semaphore");
		return 1;
	}

	sem_unlink(baker_sem_name);//making sure to remove any previously created semaphores
	baker_sem = sem_open(baker_sem_name, O_CREAT | O_EXCL, 0644, 0);
	if(baker_sem == SEM_FAILED){
		perror("Unable to create baking semaphore");
		return 1;
	}

	sem_unlink(customer_sem_name);//making sure to remove any previously created semaphores
	customer_sem = sem_open(customer_sem_name, O_CREAT | O_EXCL, 0644, 0);
	if(customer_sem == SEM_FAILED){
		perror("Unable to create baking semaphore");
		return 1;
	}

	int * num = malloc(sizeof(int));
	*num =1;
	pthread_create(&chef1, NULL, bake_cake, (void *)(num));
	int * num2 = malloc(sizeof(int));
	* num2 = 2;
	pthread_create(&chef2, NULL, bake_cake, (void *)(num2));
	int * num3 = malloc(sizeof(int));
	*num3 = 3;
	pthread_create(&chef3, NULL, bake_cake, (void *)(num3));
	int * num4 = malloc(sizeof(int));
	*num4 = 4;
	pthread_create(&chef4, NULL, bake_cake, (void *)(num4));

	take_input();

	while(1){
		pthread_mutex_lock(&global_time_mutex);
		global_time++;
		pthread_cond_broadcast(&cond_global_time);// this will wake every process waiting to check whether it is time to run
		pthread_mutex_unlock(&global_time_mutex);
		usleep(1000000); // simulate the passing of 1 second
	}

}
