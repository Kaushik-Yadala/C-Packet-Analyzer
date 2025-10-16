#include "snort.h"
#include "global.h"

//############## LLM Generated Code Begins ##############
#include <net/if_arp.h>
#include <sys/select.h>
#include <unistd.h>
#include <errno.h>
//############## LLM Generated Code Ends ################
//TODO: Check accuracy of DF somehow and fix if necessary


u_short handle_L2(const u_char * packet){

	//cast
	struct ether_header * header = (struct ether_header *) packet;

	printf("L2 (Ethernet): Dst MAC: %02x:%02x:%02x:%02x:%02x:%02x | ", header->ether_dhost[0],header->ether_dhost[1],header->ether_dhost[2],header->ether_dhost[3],header->ether_dhost[4],header->ether_dhost[5]);

	printf("Src MAC: %02x:%02x:%02x:%02x:%02x:%02x | ", header->ether_shost[0],header->ether_shost[1],header->ether_shost[2],header->ether_shost[3],header->ether_shost[4],header->ether_shost[5]);

	if(header->ether_type == htons(ETHERTYPE_IP)){
		printf("IPv4\n");
	}else if(header->ether_type == htons(ETHERTYPE_IPV6)){
		printf("IPv6\n");
	}else if(header->ether_type == htons(ETHERTYPE_ARP)){
		printf("ARP\n");
	}else{
		printf("UNKNOWN\n");
	}

	return header->ether_type;

}

int handle_L3_IPv4(int * ip4_header_len, const u_char * packet){

	struct ip header;

	memcpy(&header, packet, sizeof(struct ip));

	int return_val = -1;

	char src_ip[INET_ADDRSTRLEN];
	char dest_ip[INET_ADDRSTRLEN];

	inet_ntop(AF_INET, &(header.ip_dst), src_ip, INET_ADDRSTRLEN);
	inet_ntop(AF_INET, &(header.ip_src), dest_ip, INET_ADDRSTRLEN);

	printf("L3 (IPv4): Src IP: %s | Dest IP: %s | ", dest_ip, src_ip);

	if(header.ip_p == IPPROTO_TCP){
		printf("Protocol: TCP | ");
		return_val = 0;
	}else if(header.ip_p == IPPROTO_UDP){
		printf("Protocol: UDP | ");
		return_val = 1;
	}else{
		printf("Protocol: Unknown | ");
		return_val = -1;
	}

	printf("TTL: %d | ID: 0x%04x | Total Length: %d | Header Length: %d bytes | ", header.ip_ttl, ntohs(header.ip_id), ntohs(header.ip_len), header.ip_hl*4);

	*ip4_header_len = header.ip_hl*4;

	uint16_t frag_info = ntohs(header.ip_off);

	// --- The Fix: Part 2 ---
	// Now, check the result of the bitwise AND to get a clean 1 or 0.
	uint16_t reserved_flag = (frag_info & 0x8000) != 0; // Will be 1 if set, 0 otherwise
	uint16_t df_flag = (frag_info & 0x4000) != 0;
	uint16_t mf_flag = (frag_info & 0x2000) != 0;

	// Now the printf will show clean 1s and 0s.
	printf("R: %d | DF: %d | MF: %d | \n", reserved_flag, df_flag, mf_flag);


	return return_val;

}

int handle_L3_IPv6(const u_char * packet){
	struct ip6_hdr header;

	memcpy(&header, packet, sizeof(struct ip6_hdr));

	int return_val = -1;

	char src_ip[INET6_ADDRSTRLEN];
	char dest_ip[INET6_ADDRSTRLEN];

	inet_ntop(AF_INET6, &(header.ip6_dst), src_ip, INET6_ADDRSTRLEN);
	inet_ntop(AF_INET6, &(header.ip6_src), dest_ip, INET6_ADDRSTRLEN);

	printf("L3 (IPv6): Src IP: %s | Dest IP: %s | ", dest_ip, src_ip);

	if(header.ip6_nxt == IPPROTO_TCP){
		printf("Protocol: TCP | ");
		return_val = 0;
	}else if(header.ip6_nxt == IPPROTO_UDP){
		printf("Protocol: UDP | ");
		return_val = 1;
	}else{
		printf("Protocol: Unknown | ");
		return_val = -1;
	}

	printf("Hop Limit: %d | Traffic Class: %d | Flow Lable: %d | Payload Length: %d \n", header.ip6_hlim, (ntohl(header.ip6_flow) >> 20) & 0xFF, ntohl(header.ip6_flow) & 0xFFFFF, ntohs(header.ip6_plen));

	return return_val;
	
}

int handle_L3_ARP(const u_char * packet){

	struct arphdr header;

	memcpy(&header, packet, sizeof(struct arphdr));

	printf("L3 (ARP): Operation: ");

	switch (ntohs(header.ar_op)){

		case ARPOP_REQUEST:
			printf("ARP request | ");
			break;
		case ARPOP_REPLY:
			printf("ARP reply | ");
			break;
		case ARPOP_REVREQUEST:
			printf("RARP request | ");
			break;
		case ARPOP_REVREPLY:
			printf("RARP reply | ");
			break;
		case ARPOP_INVREQUEST:
			printf("InARP request | ");
			break;
		case ARPOP_INVREPLY:
			printf("InARP reply | ");
			break;
		default:
			printf("UNKNOWN");
			break;
	}

	printf("\n");

	const u_char * offset_header = packet+sizeof(struct arphdr);

	printf("Sender MAC: %02x:%02x:%02x:%02x:%02x:%02x | Sender IP: %d.%d.%d.%d \nTarget MAC: %02x:%02x:%02x:%02x:%02x:%02x | Target IP: %d.%d.%d.%d\n", *(offset_header), *(offset_header+1), *(offset_header+2), *(offset_header+3), *(offset_header+4), *(offset_header+5), *(offset_header+6), *(offset_header+7), *(offset_header+8), *(offset_header+9), *(offset_header+10), *(offset_header+11), *(offset_header+12), *(offset_header+13), *(offset_header+14), *(offset_header+15), *(offset_header+16), *(offset_header+17), *(offset_header+18), *(offset_header+19));

	printf("HW Type: %d | Proto Type: 0x%04x | HW Len: %d | Proto Len: %d", ntohs(header.ar_hrd), ntohs(header.ar_pro), header.ar_hln, header.ar_pln);

	printf("\n");

	return -1;

}

int handle_L4_TCP(int * tcp_len, const u_char * packet){

	int ap_prot = -1;

	struct tcphdr header;

	memcpy(&header, packet, sizeof(struct tcphdr));

	printf("L4: (TCP) Src port: %d ", ntohs(header.th_sport));

	if(ntohs(header.th_sport) == 80){
		printf("(HTTP)");
		ap_prot = 0;
	}else if(ntohs(header.th_sport) == 443){
		printf("(HTTPS)");
		ap_prot = 1;
	}else if(ntohs(header.th_sport) == 5353){
		printf("(MDNS)");
		ap_prot = 2;
	}else if(ntohs(header.th_sport) == 53){
		printf("(DNS)");
		ap_prot = 3;
	}

	printf(" | ");

	printf("Dst port: %d ", ntohs(header.th_dport));

	if(ntohs(header.th_dport) == 80){
		printf("(HTTP)");
		ap_prot = 0;
	}else if(ntohs(header.th_dport) == 443){
		printf("(HTTPS)");
		ap_prot = 1;
	}else if(ntohs(header.th_dport) == 5353){
		printf("(MDNS)");
		ap_prot = 2;
	}else if(ntohs(header.th_dport) == 53){
		printf("(DNS)");
		ap_prot = 3;
	}

	printf(" | ");

	printf("Sequence Number: %u | Acknowledgement Number: %u | ", ntohl(header.th_seq), ntohl(header.th_ack));

	u_int8_t fl = header.th_flags;

	printf("Flags: [ ");

	if (fl & TH_FIN) printf("FIN ");
    if (fl & TH_SYN) printf("SYN ");
    if (fl & TH_RST) printf("RST ");
    if (fl & TH_PUSH) printf("PSH ");
    if (fl & TH_ACK) printf("ACK ");
    if (fl & TH_URG) printf("URG ");

	printf("]\n");

	printf("Window Size: %d | Checksum: %d | Header Length: %d\n", ntohs(header.th_win), ntohs(header.th_sum), (header.th_off)*4);

	*tcp_len = header.th_off*4;

	return ap_prot;
}

int handle_L4_UDP (const u_char * packet){

	int ap_prot = -1;

	struct udphdr header;

	memcpy(&header, packet, sizeof(struct udphdr));

	printf("L4: (UDP) Src port: %d ", ntohs(header.uh_sport));

	if(ntohs(header.uh_sport) == 80){
		printf("(HTTP)");
		ap_prot = 0;
	}else if(ntohs(header.uh_sport) == 443){
		printf("(HTTPS)");
		ap_prot = 1;
	}else if(ntohs(header.uh_sport) == 5353){
		printf("(MDNS)");
		ap_prot = 2;
	}else if(ntohs(header.uh_sport) == 53){
		printf("(DNS)");
		ap_prot = 3;
	}

	printf(" | ");

	printf("Dst port: %d ", ntohs(header.uh_dport));

	if(ntohs(header.uh_dport) == 80){
		printf("(HTTP)");
		ap_prot = 0;
	}else if(ntohs(header.uh_dport) == 443){
		printf("(HTTPS)");
		ap_prot = 1;
	}else if(ntohs(header.uh_dport) == 5353){
		printf("(MDNS)");
		ap_prot = 2;
	}else if(ntohs(header.uh_dport) == 53){
		printf("(DNS)");
		ap_prot = 3;
	}

	printf(" | ");

	printf("Length: %d | Checksum: %d\n", ntohs(header.uh_ulen), ntohs(header.uh_sum));

	return ap_prot;

}

void payload_handler(int payload_length, int prot, const u_char * packet){

	printf("L7: (Payload): ");


	if(prot == -1){

		printf("%d bytes", payload_length);

	}else if(prot == 0){

		printf("Identified as HTTP on prot 80 - %d bytes", payload_length);

	}else if(prot == 1){

		printf("Identified as HTTPS on prot 443 - %d bytes", payload_length);

	}else if(prot == 2){

		printf("Identified as MDNS on prot 5353 - %d bytes", payload_length);
		
	}else if(prot == 3){

		printf("Identified as DNS on prot 53 - %d bytes", payload_length);
	}

	int minimum = (64<payload_length)?64:payload_length;

	printf("\n First %d Bytes:\n",minimum );

	for(int i = 0; i<minimum; i++){

		printf("%02x ", *(packet+i));

		if(i%16 == 15){
			printf("\n");
		}

	}

	printf("\n\nASCII Representation:\n");

	for(int i = 0; i<minimum; i++){

		if(isprint(*(packet+i))){
			printf("%c ", *(packet+i));
		}else{
			printf(". ");
		}

		if(i%16 == 15){
			printf("\n");
		}

	}

	printf("\n");

}

void packet_handler(u_char * user , const struct pcap_pkthdr *header, const u_char * packet){

	printf("===============================================================\n");

	int offset = 0;

	long long * packet_number = (long long *)user;

	printf("Packet #%lld | ", *packet_number);
	printf("Timestamp: %ld | ", header->ts.tv_sec);
	printf("Capture Length: %d\n", header->caplen);

	printf("\n");

	u_short protocol = handle_L2(packet);

	offset+= sizeof(struct ether_header);

	printf("\n");

	int L4_protocol = -1;

	int ip4_len = 0;
	int tcp_len = 0;

	if(protocol == htons(ETHERTYPE_IP)){
		L4_protocol = handle_L3_IPv4(&ip4_len, packet+offset);
		offset+=ip4_len;
	}else if(protocol == htons(ETHERTYPE_IPV6)){
		L4_protocol = handle_L3_IPv6(packet+offset);
		offset+=sizeof(struct ip6_hdr);
	}else if(protocol == htons(ETHERTYPE_ARP)){
		L4_protocol = handle_L3_ARP(packet+offset);
		offset+=(sizeof(struct arphdr)+20);
	}

	printf("\n");

	if(L4_protocol != -1){

		int ap_prot_res = -1;

		if(L4_protocol == 0){ // TCP

			ap_prot_res = handle_L4_TCP(&tcp_len, packet+offset);
			offset+=tcp_len;

		}else{ // UDP

			ap_prot_res = handle_L4_UDP(packet+offset);
			offset+=sizeof(struct udphdr);

		}

		if(header->caplen > offset){
			payload_handler(header->caplen-offset, ap_prot_res, packet+offset);
		}


	}

	printf("\n");


	printf("===============================================================\n");

	if(captured_packets_length < MAX_PACKETS){
		
		packets_captured[captured_packets_length]->id = *packet_number;
		packets_captured[captured_packets_length]->header = *header;
		packets_captured[captured_packets_length]->packet = malloc(header->caplen);
		memcpy(packets_captured[captured_packets_length]->packet, packet, header->caplen);

		captured_packets_length++;
		
	}else{
		
		free(packets_captured[start_packet]->packet);

		packets_captured[start_packet]->id = *packet_number;
		packets_captured[start_packet]->header = *header;
		packets_captured[start_packet]->packet = malloc(header->caplen);
		memcpy(packets_captured[start_packet]->packet, packet, header->caplen);

		start_packet = ((*packet_number))%MAX_PACKETS;

	}

	*packet_number = *packet_number+1;


}

void precision_packet_handler(u_char * user , const struct pcap_pkthdr *header, const u_char * packet){

	precision_struct * ps = (precision_struct*)user;

	struct ether_header * eth_header = (struct ether_header * )packet;

	if(!strcmp(ps->filter, "ARP")){

		if(eth_header->ether_type == htons(ETHERTYPE_ARP)){
			packet_handler((u_char *) &(ps->packet_number), header, packet);
		}

	}else if(!strcmp(ps->filter, "TCP")){
		if(eth_header->ether_type == htons(ETHERTYPE_IP)){
			struct ip * ip_header =(struct ip *)(packet+sizeof(struct ether_header));

			if(ip_header->ip_p == IPPROTO_TCP){
				packet_handler((u_char *) &(ps->packet_number), header, packet);
			}
		}
	}else if(!strcmp(ps->filter, "UDP")){
		if(eth_header->ether_type == htons(ETHERTYPE_IP)){
			struct ip * ip_header =(struct ip *)(packet+sizeof(struct ether_header));

			if(ip_header->ip_p == IPPROTO_UDP){
				packet_handler((u_char *) &(ps->packet_number), header, packet);
			}
		}
	}else if(!strcmp(ps->filter, "ICMP")){
		if(eth_header->ether_type == htons(ETHERTYPE_IP)){
			struct ip * ip_header =(struct ip *)(packet+sizeof(struct ether_header));

			if(ip_header->ip_p == IPPROTO_ICMP){
				packet_handler((u_char *) &(ps->packet_number), header, packet);
			}
		}
	}

}


int sniff_all(char * interface_name){

	//clear the prev run
	for(int i = 0; i<MAX_PACKETS; i++){
		storage * temp = packets_captured[i];
		packets_captured[i] = calloc(1,sizeof(storage));
		captured_packets_length = 0;
		free(temp);
	}
	
	long long packet_number = 1;

	char errbuf[PCAP_ERRBUF_SIZE];

	interface_pointer = pcap_open_live(interface_name, SNAPLEN, PROMISC, TO_MS, errbuf);

	if(!interface_pointer){
		printf("Creation of Interface pointer error: %s", errbuf);
		return -1;
	}

//############## LLM Generated Code Begins ##############

	// Put the pcap handle in non-blocking mode
	if (pcap_setnonblock(interface_pointer, 1, errbuf) == -1) {
		fprintf(stderr, "pcap_setnonblock error: %s\n", errbuf);
		return -1;
	}

	// Get the file descriptor for use with select()
	int pcap_fd = pcap_get_selectable_fd(interface_pointer);
	if (pcap_fd == -1) {
		fprintf(stderr, "pcap_get_selectable_fd error\n");
		return -1;
	}

	printf("[C-Shark] Sniffing started... Press Ctrl+C to stop or Ctrl+D to exit immediately.\n");

	while (keep_running) {
		fd_set read_set;
		struct timeval timeout;

		// Reset the file descriptor set
		FD_ZERO(&read_set);
		FD_SET(pcap_fd, &read_set);
		FD_SET(STDIN_FILENO, &read_set); // STDIN_FILENO is 0, for keyboard input

		// Set a timeout for select()
		timeout.tv_sec = 1;
		timeout.tv_usec = 0;

		// Wait for activity on either the pcap descriptor or stdin
		int ret = select(pcap_fd + 1, &read_set, NULL, NULL, &timeout);
		if (ret == -1) {
			if (errno == EINTR) {
				// Interrupted by a signal (like Ctrl+C), loop will terminate
				continue;
			}
			perror("select error");
			keep_running = 0;
		} else if (ret > 0) {
			// Check if stdin is ready
			if (FD_ISSET(STDIN_FILENO, &read_set)) {
				char buf[1];
				ssize_t bytes_read = read(STDIN_FILENO, buf, 1);
				if (bytes_read == 0) { // EOF detected (Ctrl+D)
					printf("\n[C-Shark] Ctrl+D detected. Exiting immediately.\n");
					exit(0); // Exit the entire program
				}
			}

			// Check if the pcap descriptor is ready
			if (FD_ISSET(pcap_fd, &read_set)) {
				pcap_dispatch(interface_pointer, -1, packet_handler, (u_char*)&packet_number);
			}
		}
	}
//############## LLM Generated Code Ends ################
	pcap_close(interface_pointer);
	interface_pointer = NULL;
	return 0;

}

int sniff_precision(char * interface_name, char * filter){

	//clear the prev run
	for(int i = 0; i<MAX_PACKETS; i++){
		storage * temp = packets_captured[i];
		packets_captured[i] = calloc(1,sizeof(storage));
		captured_packets_length = 0;
		free(temp);
	}

	precision_struct * ps = malloc(sizeof(precision_struct));

	ps->packet_number = 1;
	strcpy(ps->filter, filter);

	char errbuf[PCAP_ERRBUF_SIZE];

	interface_pointer = pcap_open_live(interface_name, SNAPLEN, PROMISC, TO_MS, errbuf);

	if(!interface_pointer){
		printf("Creation of Interface pointer error: %s", errbuf);
		return -1;
	}
//############## LLM Generated Code Begins ##############
	// Put the pcap handle in non-blocking mode
	if (pcap_setnonblock(interface_pointer, 1, errbuf) == -1) {
		fprintf(stderr, "pcap_setnonblock error: %s\n", errbuf);
		return -1;
	}

	// Get the file descriptor for use with select()
	int pcap_fd = pcap_get_selectable_fd(interface_pointer);
	if (pcap_fd == -1) {
		fprintf(stderr, "pcap_get_selectable_fd error\n");
		return -1;
	}
	
	printf("[C-Shark] Sniffing started... Press Ctrl+C to stop or Ctrl+D to exit immediately.\n");

	while (keep_running) {
		fd_set read_set;
		struct timeval timeout;

		// Reset the file descriptor set
		FD_ZERO(&read_set);
		FD_SET(pcap_fd, &read_set);
		FD_SET(STDIN_FILENO, &read_set);

		timeout.tv_sec = 1;
		timeout.tv_usec = 0;

		int ret = select(pcap_fd + 1, &read_set, NULL, NULL, &timeout);
		if (ret == -1) {
			if (errno == EINTR) {
				continue;
			}
			perror("select error");
			keep_running = 0;
		} else if (ret > 0) {
			if (FD_ISSET(STDIN_FILENO, &read_set)) {
				char buf[1];
				if (read(STDIN_FILENO, buf, 1) == 0) {
					printf("\n[C-Shark] Ctrl+D detected. Exiting immediately.\n");
					exit(0);
				}
			}

			if (FD_ISSET(pcap_fd, &read_set)) {
				pcap_dispatch(interface_pointer, -1, precision_packet_handler, (u_char*)ps);
			}
		}
	}
//############## LLM Generated Code Ends ################
	pcap_close(interface_pointer);
	interface_pointer = NULL;
	return 0;
	

}
