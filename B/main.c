#include "main.h"
#include "global.h"
#include "snort.h"
#include <pcap/pcap.h>
#include <stdio.h>
#include <sys/socket.h>

storage * packets_captured[MAX_PACKETS];
int captured_packets_length;
int start_packet;
pcap_t * interface_pointer;
char * chosen_interface;
//############## LLM Generated Code Begins ##############
volatile int keep_running = 1;
//############## LLM Generated Code Ends ################

void ctrlC_handler(){

//############## LLM Generated Code Begins ##############
	printf("\n[C-Shark] Ctrl+C detected. Stopping capture...\n");
	keep_running = 0;
//############## LLM Generated Code Ends ################
	if(interface_pointer){
		
		pcap_breakloop(interface_pointer);

	}

}

pcap_if_t ** find_interfaces(){ // finds all the available interfaces

	printf("[C-Shark] Searching for available interfaces...");

	pcap_if_t **alldevsp = malloc(sizeof(pcap_if_t *));

	char errbuf[PCAP_ERRBUF_SIZE];

	int res = pcap_findalldevs(alldevsp, errbuf);

	if(!res){
		printf("Found\n\n");
	}else{
		printf("Unable to Find\n\n");
	}

	return alldevsp;
}

void print_interfaces(pcap_if_t ** interfaces){ // prints all the interfaces given to it
	
	pcap_if_t * curr = *interfaces;

	int i = 1;
	while(curr){
		printf("%d) %s\n", i, curr->name);
		curr = curr->next;
		i++;
	}

	printf("\nSelect an interface to sniff: \n");
	
	return;
}

int choose_interface(int choice, pcap_if_t ** interfaces, char ** response){

	pcap_if_t * curr = *interfaces;

	for(int i = 1; i<choice; i++){
		if(curr->next){
			curr = curr->next;
		}else{
			printf("Invalid choice\n");
			return -1;
		}
	}

	printf("[C-Shark] Interface '%s' selected, What's next?\n ", curr->name);

	strcpy(*response, curr->name);

	return 0;

}

int main(){

	signal(SIGINT, ctrlC_handler);

	interface_pointer = NULL;


	for(int i = 0; i<MAX_PACKETS; i++){
		packets_captured[i] = malloc(sizeof(storage));
	}

	captured_packets_length = 0;
	start_packet = 0;


	printf("[C-Shark] The Command-Line Packet Predator\n");
	printf("============================================\n");

	pcap_if_t ** available_interfaces = find_interfaces();

	print_interfaces(available_interfaces);

	int choice;
	scanf("%d", &choice);

	chosen_interface = malloc(sizeof(char)*10);

	while(choose_interface(choice, available_interfaces, &chosen_interface)){
		scanf("%d", &choice);
	}

	while(1){

//############## LLM Generated Code Begins ##############
		keep_running = 1; // Reset the flag for the next sniffing session
//############## LLM Generated Code Ends ################
		//1. Start Sniffing (All Packets)
		// 2. Start Sniffing (With Filters) <-- To be implemented later
		// 3. Inspect Last Session <-- To be implemented later
		// 4. Exit C-Shark
		
		printf("\n1) Start Sniffing (All Packets)\n2) Start Sniffing (With Filters)\n3) Inspect Last Session\n4) Exit C-Shark\n");

		scanf("%d", &choice);

		if(choice  ==  1){

			sniff_all(chosen_interface);
			
		}else if(choice  ==  2){

			char * filter = malloc(5);

			printf("Please enter filter in all caps: \n");

			scanf("%s", filter);

			sniff_precision(chosen_interface, filter);
			
		}else if(choice  ==  3){

			inspect_handler();

		}else if(choice == 4){
			break;
		}

	}

	

}

