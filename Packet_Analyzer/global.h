#ifndef GLOBAL_H
#define GLOBAL_H

// including the suggested libraries
#include <pcap/pcap.h>
#include <stdio.h>
#include <stdlib.h>
#include <pcap.h>
#include <net/ethernet.h>
#include <netinet/ip.h>
#include <netinet/ip6.h>
#include <netinet/tcp.h>
#include <netinet/udp.h>
#include <netinet/ip_icmp.h>
#include <net/if_arp.h>
#include <arpa/inet.h>
#include <string.h>
#include <ctype.h>
//############## LLM Generated Code Begins ##############
#include <signal.h>
//############## LLM Generated Code Ends ################

typedef struct storage{

	int id;
	struct pcap_pkthdr header;
	u_char *packet;

}storage;

#define MAX_PACKETS 10000

extern storage * packets_captured[MAX_PACKETS];
extern int captured_packets_length;
extern int start_packet;
extern pcap_t * interface_pointer;
//############## LLM Generated Code Begins ##############
extern volatile int keep_running;
//############## LLM Generated Code Ends ################

#endif
