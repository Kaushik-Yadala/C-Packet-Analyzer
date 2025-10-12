#ifndef SNORT_H
#define SNORT_H

#include "global.h"

#define PROMISC 1
#define SNAPLEN 65535
#define TO_MS 1000

typedef struct precision_struct{

	int packet_number;
	char filter[5];
} precision_struct;

int sniff_all(char * interface_name);
int sniff_precision(char * interface_name, char * filter);
u_short handle_L2(const u_char * packet);
int handle_L3_IPv4(int * ip4_header_len, const u_char * packet);
int handle_L3_IPv6(const u_char * packet);
int handle_L3_ARP(const u_char * packet);
int handle_L4_TCP(int * tcp_len, const u_char * packet);
int handle_L4_UDP (const u_char * packet);
void payload_handler(int payload_length, int prot, const u_char * packet);
void packet_handler(u_char * user , const struct pcap_pkthdr *header, const u_char * packet);
void precision_packet_handler(u_char * user , const struct pcap_pkthdr *header, const u_char * packet);

#endif
