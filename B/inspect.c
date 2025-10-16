#include "inspect.h"
#include "global.h"

void print_summary(int id, struct pcap_pkthdr header){

	printf("Packet Summary\n");
	printf("===============\n");

	printf("Packet ID: %d\n", id+1);
	printf("Timestamp: %ld\n", header.ts.tv_sec); printf("Frame Length: %d bytes\n", header.len);
	printf("Captured: %d bytes\n", header.caplen);

}

void print_hex_dump(int cap_len, u_char * packet){

	printf("Complete Hex Dump\n");
	printf("==================\n");

	for (int i = 0; i<cap_len; i++){

		printf("%02x ", *(packet+i));

		if(i%16 == 15){
			printf("\n");
		}

	}

	printf("\n");
	printf("ASCII rep:\n");

	for (int i = 0; i<cap_len; i++){

		if(isprint(*(packet+i))){
			printf("%c ", *(packet+i));
		}else{
			printf(". ");
		}

		if(i%16 == 15){
			printf("\n");
		}


	}
	

}

u_short inspect_handle_L2(const u_char * packet){

	printf("L2 Layer\n");
	printf("---------\n");

	//cast
	struct ether_header * header = (struct ether_header *) packet;

	printf("Dst MAC: %02x:%02x:%02x:%02x:%02x:%02x\n", header->ether_dhost[0],header->ether_dhost[1],header->ether_dhost[2],header->ether_dhost[3],header->ether_dhost[4],header->ether_dhost[5]);

	printf("\t-> Hex: %02x %02x %02x %02x %02x %02x\n", header->ether_dhost[0],header->ether_dhost[1],header->ether_dhost[2],header->ether_dhost[3],header->ether_dhost[4],header->ether_dhost[5]);

	printf("Src MAC: %02x:%02x:%02x:%02x:%02x:%02x\n", header->ether_shost[0],header->ether_shost[1],header->ether_shost[2],header->ether_shost[3],header->ether_shost[4],header->ether_shost[5]);

	printf("\t-> Hex: %02x %02x %02x %02x %02x %02x\n", header->ether_shost[0],header->ether_shost[1],header->ether_shost[2],header->ether_shost[3],header->ether_shost[4],header->ether_shost[5]);

	printf("Ether Type: ");

	if(header->ether_type == htons(ETHERTYPE_IP)){
		printf("IPv4\n");
	}else if(header->ether_type == htons(ETHERTYPE_IPV6)){
		printf("IPv6\n");
	}else if(header->ether_type == htons(ETHERTYPE_ARP)){
		printf("ARP\n");
	}else{
		printf("UNKNOWN\n");
	}

	printf("\t -> Hex: %02x %02x\n", *(packet+12), *(packet+13));

	return header->ether_type;

}

int inspect_handle_IPv4(int * ip4_header_len, const u_char * packet){

	printf("Layer 3 (IPv4)\n");
	printf("---------------\n");

	struct ip * header = (struct ip*)(packet);

	int return_val = -1;

	printf("Version: %d\n", header->ip_v);
	printf("\t-> Hex: %02x\n", *packet);

	printf("Header Length: %d\n", header->ip_hl*4);
	printf("\t-> Hex: %02x\n", *packet);

	*ip4_header_len = header->ip_hl*4;

	printf("Type of Service: 0x%02x\n", header->ip_tos);

	printf("Total Length: %d\n", ntohs(header->ip_len));
	printf("\t-> Hex: %02x %02x\n", *(packet+2), *(packet+3));

	printf("Identification: %04x\n", ntohs(header->ip_id));
	printf("\t-> Hex: %02x %02x\n", *(packet+4), *(packet+5));

	printf("Flags: 0x%02x%02x\n", *(packet+6), *(packet+7));

	printf("Time to Live: %d", header->ip_ttl);
	printf("\t-> Hex: %02x\n", *(packet+8));

	if(header->ip_p == IPPROTO_TCP){
		printf("Protocol: TCP | ");
		return_val = 0;
	}else if(header->ip_p == IPPROTO_UDP){
		printf("Protocol: UDP | ");
		return_val = 1;
	}else{
		printf("Protocol: Unknown | ");
		return_val = -1;
	}
	printf("\t-> Hex: %02x\n", *(packet+9));

	printf("Checksum: %d\n", ntohs(header->ip_sum));
	printf("\t-> Hex: %02x %02x\n", *(packet+10), *(packet+11));



	char src_ip[INET_ADDRSTRLEN];
	char dest_ip[INET_ADDRSTRLEN];

	inet_ntop(AF_INET, &(header->ip_dst), src_ip, INET_ADDRSTRLEN);
	inet_ntop(AF_INET, &(header->ip_src), dest_ip, INET_ADDRSTRLEN);

	printf("Source IP: %s\n", src_ip);
	printf("\t-> Hex: %02x %02x %02x %02x\n", *(packet+12), *(packet+13), *(packet+14), *(packet+15));

	printf("Destination IP: %s\n", src_ip);
	printf("\t-> Hex: %02x %02x %02x %02x\n", *(packet+16), *(packet+17), *(packet+18), *(packet+19));

	return return_val;

}

int inspect_handle_IPv6(const u_char * packet){
	printf("Layer 3 (IPv6)\n");
	printf("---------------\n");

	struct ip6_hdr * header = (struct ip6_hdr *)(packet);

	int return_val = -1;

	printf("Version: %d\n", header->ip6_flow & 0xF);

	printf("Traffic Class: %d | Flow Lable: %d\n", (ntohl(header->ip6_ctlun.ip6_un1.ip6_un1_flow) >> 20) & 0xFF, ntohl(header->ip6_ctlun.ip6_un1.ip6_un1_flow) & 0xFF);
	printf("\t-> Hex: %02x %02x %02x %02x\n", *(packet), *(packet+1), *(packet+2), *(packet+3));

	printf("Payload Length: %d\n", ntohs(header->ip6_plen));
	printf("\t-> Hex: %02x %02x\n", *(packet+4), *(packet+5));

	if(header->ip6_ctlun.ip6_un1.ip6_un1_nxt == IPPROTO_TCP){
		printf("Protocol: TCP\n");
		return_val = 0;
	}else if(header->ip6_ctlun.ip6_un1.ip6_un1_nxt == IPPROTO_UDP){
		printf("Protocol: UDP\n");
		return_val = 1;
	}else{
		printf("Protocol: Unknown\n");
		return_val = -1;
	}
	printf("\t-> Hex: %02x\n", *(packet+6));

	char src_ip[INET6_ADDRSTRLEN];
	char dest_ip[INET6_ADDRSTRLEN];

	inet_ntop(AF_INET6, &(header->ip6_dst), src_ip, INET_ADDRSTRLEN);
	inet_ntop(AF_INET6, &(header->ip6_src), dest_ip, INET_ADDRSTRLEN);

	printf("Source IP: %s \n", src_ip);
	printf("\t-> Hex: ");
	for (int i = 0; i < 16; i++) {
		printf("%02x ", *(packet + 7 + i));
	}
	printf("\n");

	printf("Destination IP: %s \n", dest_ip);
	printf("\t-> Hex: ");
	for (int i = 0; i < 16; i++) {
		printf("%02x ", *(packet + 33 + i));
	}
	printf("\n");

	return return_val;
	
}


int inspect_handle_ARP(const u_char * packet){
	printf("Layer 3 (ARP)\n");
	printf("---------------\n");

	struct arphdr * header = (struct arphdr *)packet;

	printf("Operation: ");

	switch (ntohs(header->ar_op)){

		case ARPOP_REQUEST:
			printf("ARP request\n");
			break;
		case ARPOP_REPLY:
			printf("ARP reply\n");
			break;
		case ARPOP_REVREQUEST:
			printf("RARP request\n");
			break;
		case ARPOP_REVREPLY:
			printf("RARP reply\n");
			break;
		case ARPOP_INVREQUEST:
			printf("InARP request\n");
			break;
		case ARPOP_INVREPLY:
			printf("InARP reply\n");
			break;
		default:
			printf("UNKNOWN\n");
			break;
	}

	printf("\n");

	const u_char * offset_header = packet+sizeof(struct arphdr);

	printf("Sender MAC: %02x:%02x:%02x:%02x:%02x:%02x | Sender IP: %d.%d.%d.%d \nTarget MAC: %02x:%02x:%02x:%02x:%02x:%02x | Target IP: %d.%d.%d.%d\n", *(offset_header), *(offset_header+1), *(offset_header+2), *(offset_header+3), *(offset_header+4), *(offset_header+5), *(offset_header+6), *(offset_header+7), *(offset_header+8), *(offset_header+9), *(offset_header+10), *(offset_header+11), *(offset_header+12), *(offset_header+13), *(offset_header+14), *(offset_header+15), *(offset_header+16), *(offset_header+17), *(offset_header+18), *(offset_header+19));

	printf("HW Type: %d | Proto Type: 0x%04x | HW Len: %d | Proto Len: %d", header->ar_hrd, ntohs(header->ar_pro), header->ar_hln, header->ar_pln);

	printf("\n");

	return -1;

}


// LLM Generation start
int inspect_handle_L4_TCP(int *tcp_len, const u_char *packet) {
    int ap_prot = -1;
    struct tcphdr header;

    // --- The Safety Fix ---
    // Use memcpy to copy the header from the potentially unaligned packet buffer
    // into a safe, aligned local variable. This prevents SIGBUS errors.
    memcpy(&header, packet, sizeof(struct tcphdr));
    // --- End Fix ---

	printf("Layer 4 (TCP)\n");
	printf("---------------\n");

    // --- Source Port ---
    uint16_t sport = ntohs(header.th_sport);
    printf("Src Port: %d", sport);
    if (sport == 80) { printf(" (HTTP)"); ap_prot = 0; }
    else if (sport == 443) { printf(" (HTTPS)"); ap_prot = 1; }
    else if (sport == 5353) { printf(" (MDNS)"); ap_prot = 2; }
    else if (sport == 53) { printf(" (DNS)"); ap_prot = 3; }
    printf("\n");
    printf("\t-> Hex: %02x %02x\n", *(packet), *(packet + 1));

    // --- Destination Port ---
    uint16_t dport = ntohs(header.th_dport);
    printf("Dst Port: %d", dport);
    if (dport == 80) { printf(" (HTTP)"); ap_prot = 0; }
    else if (dport == 443) { printf(" (HTTPS)"); ap_prot = 1; }
    else if (dport == 5353) { printf(" (MDNS)"); ap_prot = 2; }
    else if (dport == 53) { printf(" (DNS)"); ap_prot = 3; }
    printf("\n");
    printf("\t-> Hex: %02x %02x\n", *(packet + 2), *(packet + 3));

    // --- Sequence Number ---
    printf("Sequence Number: %u\n", ntohl(header.th_seq));
    printf("\t-> Hex: %02x %02x %02x %02x\n", *(packet + 4), *(packet + 5), *(packet + 6), *(packet + 7));

    // --- Acknowledgement Number ---
    printf("Acknowledgement Number: %u\n", ntohl(header.th_ack));
    printf("\t-> Hex: %02x %02x %02x %02x\n", *(packet + 8), *(packet + 9), *(packet + 10), *(packet + 11));

    // --- Data Offset (Header Length) ---
    // The th_off field gives the length in 4-byte words.
    *tcp_len = header.th_off * 4;
    printf("Header Length: %d bytes\n", *tcp_len);
    // The Data Offset and Reserved bits are in the byte at offset 12
    printf("\t-> Hex (Data Offset & Reserved): %02x\n", *(packet + 12));

    // --- Flags ---
    u_int8_t fl = header.th_flags;
    printf("Flags: [ ");
    // Use the safer, standard bitwise & check for each flag
    if (fl & TH_FIN) printf("FIN ");
    if (fl & TH_SYN) printf("SYN ");
    if (fl & TH_RST) printf("RST ");
    if (fl & TH_PUSH) printf("PSH ");
    if (fl & TH_ACK) printf("ACK ");
    if (fl & TH_URG) printf("URG ");
    printf("]\n");
    printf("\t-> Hex: %02x\n", *(packet + 13));

    // --- Window Size ---
    printf("Window Size: %d\n", ntohs(header.th_win));
    printf("\t-> Hex: %02x %02x\n", *(packet + 14), *(packet + 15));

    // --- Checksum ---
    printf("Checksum: 0x%04x\n", ntohs(header.th_sum));
    printf("\t-> Hex: %02x %02x\n", *(packet + 16), *(packet + 17));

    // --- Urgent Pointer ---
    printf("Urgent Pointer: %d\n", ntohs(header.th_urp));
    printf("\t-> Hex: %02x %02x\n", *(packet + 18), *(packet + 19));

    return ap_prot;
}
// LLM generation ends

int inspect_handle_L4_UDP (const u_char * packet){
	printf("Layer 4 (UDP)\n");
	printf("---------------\n");

	int ap_prot = -1;

	struct udphdr * header = (struct udphdr *)packet;

	printf("Src port: %d\n", ntohs(header->uh_sport));

	if(ntohs(header->uh_sport) ==  80){
		printf("(HTTP)");
		ap_prot = 0;
	}else if(ntohs(header->uh_sport) == 443){
		printf("(HTTPS)");
		ap_prot = 1;
	}else if(ntohs(header->uh_sport) == 5353){
		printf("(MDNS)");
		ap_prot = 2;
	}else if(ntohs(header->uh_sport) == 53){
		printf("(DNS)");
		ap_prot = 3;
	}
	printf("\t-> Hex: %02x %02x\n", *(packet ), *(packet + 1));

	printf("Dst port: %d\n", ntohs(header->uh_dport));

	if(ntohs(header->uh_dport) ==  80){
		printf("(HTTP)");
		ap_prot = 0;
	}else if(ntohs(header->uh_dport) == 443){
		printf("(HTTPS)");
		ap_prot = 1;
	}else if(ntohs(header->uh_dport) == 5353){
		printf("(MDNS)");
		ap_prot = 2;
	}else if(ntohs(header->uh_dport) == 53){
		printf("(DNS)");
		ap_prot = 3;
	}
	printf("\t-> Hex: %02x %02x\n", *(packet +2 ), *(packet + 3));


	printf("Length: %d \n", ntohs(header->uh_ulen));
	printf("\t-> Hex: %02x %02x\n", *(packet +4 ), *(packet + 5));
	printf("Checksum: %d\n", ntohs(header->uh_sum));
	printf("\t-> Hex: %02x %02x\n", *(packet +6 ), *(packet + 7));

	return ap_prot;

}

void inspect_payload_handler(int payload_length, int prot, const u_char * packet){

	printf("Layer 7 (Payload)\n");
	printf("---------------\n");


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

	if(payload_length>0){

		int minimum = (64<payload_length)?64:payload_length;

		printf("\nFirst %d Bytes:\n", minimum);

		for(int i = 0; i<minimum; i++){

			printf("%02x ", *(packet+i));

			if(i == 15 || i == 31 || i == 47){
				printf("\n");
			}

		}

		printf("\n\n");

		for(int i = 0; i<minimum; i++){

			if(isprint(*(packet+i))){

				printf("%c ", *(packet+i));

			}else{
				printf(". ");
			}

			if(i == 15 || i == 31 || i == 47){
				printf("\n");
			}

		}


	}


}

//############## LLM Generated Code Begins ##############
/*
 * This is a helper function to print a one-line summary of a packet.
 * It safely "peeks" inside the packet data to identify L3 and L4 protocols.
 */
void print_packet_list_summary(storage *pkt) {
    if (pkt == NULL || pkt->packet == NULL || pkt->id == 0) {
        return; // Don't process uninitialized or empty packet storage
    }

    // Print basic info: ID, Timestamp, Captured Length
    printf("%-5d | %-12ld | %-10d | ", pkt->id, pkt->header.ts.tv_sec, pkt->header.caplen);

    const u_char *packet_data = pkt->packet;
    struct ether_header eth_header;
	// Use a safe memcpy to avoid alignment issues
    memcpy(&eth_header, packet_data, sizeof(struct ether_header));
    
    u_short l3_protocol = ntohs(eth_header.ether_type);
    
    // Print Layer 3 Protocol
    if (l3_protocol == ETHERTYPE_IP) {
        printf("%-8s | ", "IPv4");
        
        struct ip ip_header;
        // Safely copy the IP header, which starts after the Ethernet header
        memcpy(&ip_header, packet_data + sizeof(struct ether_header), sizeof(struct ip));
        
        // Peek at Layer 4 protocol and print it
        switch(ip_header.ip_p) {
            case IPPROTO_TCP: printf("TCP\n"); break;
            case IPPROTO_UDP: printf("UDP\n"); break;
            case IPPROTO_ICMP: printf("ICMP\n"); break;
            default: printf("Other\n"); break;
        }

    } else if (l3_protocol == ETHERTYPE_IPV6) {
        printf("%-8s | ", "IPv6");
        
        struct ip6_hdr ip6_header;
        memcpy(&ip6_header, packet_data + sizeof(struct ether_header), sizeof(struct ip6_hdr));

        switch(ip6_header.ip6_nxt) {
            case IPPROTO_TCP: printf("TCP\n"); break;
            case IPPROTO_UDP: printf("UDP\n"); break;
            case IPPROTO_ICMPV6: printf("ICMPv6\n"); break; // Note: Different proto number for IPv6
            default: printf("Other\n"); break;
        }

    } else if (l3_protocol == ETHERTYPE_ARP) {
        printf("%-8s | ", "ARP");
        printf("N/A\n"); // ARP does not have a Layer 4
    } else {
        printf("%-8s | ", "UNKNOWN");
        printf("N/A\n");
    }
}
//############## LLM Generated Code Ends ################


void inspect_handler(){

//############## LLM Generated Code Begins ##############
    // Print a summary table of all captured packets before asking for input
    printf("\n--- Captured Packet Session Summary ---\n");
    printf("%-5s | %-12s | %-10s | %-8s | %-8s\n", "ID", "Timestamp", "Length", "L3 Proto", "L4 Proto");
    printf("==============================================================\n");

    if (captured_packets_length == 0) {
        printf("No packets were captured in the last session.\n");
    } else {
        // Loop through the captured packets array and print the summary for each
        for (int i = 0; i < captured_packets_length; i++) {
            print_packet_list_summary(packets_captured[i]);
        }
    }
    printf("==============================================================\n");
//############## LLM Generated Code Ends ################


	while(1){

		printf("\nplease enter packet number to inspect (or 0 to return to main menu): \n");
		int id;
		scanf("%d", &id);

		if(id == 0){
			return;
		}

		id = id%MAX_PACKETS;

		const u_char * packet = packets_captured[id-1]->packet;
		

		id--;


		print_summary(id, packets_captured[id]->header);

		printf("\n");

		print_hex_dump(packets_captured[id]->header.caplen, packets_captured[id]->packet);

		printf("\n\n");

		printf("Layer By Layer Analysis:\n");
		printf("=========================\n");


		int offset = 0;

		printf("\n");

		u_short protocol = inspect_handle_L2(packet);

		offset+= sizeof(struct ether_header);

		printf("\n");

		int L4_protocol = -1;

		if(protocol == htons(ETHERTYPE_IP)){
			int ip4_len = 0;
			L4_protocol = inspect_handle_IPv4(&ip4_len, packet+offset);
			offset+=ip4_len;
		}else if(protocol == htons(ETHERTYPE_IPV6)){
			L4_protocol = inspect_handle_IPv6(packet+offset);
			offset+=sizeof(struct ip6_hdr);
		}else if(protocol == htons(ETHERTYPE_ARP)){
			L4_protocol = inspect_handle_ARP(packet+offset);
			offset+=(sizeof(struct arphdr)+20);
		}

		printf("\n");

		if(L4_protocol != -1){

			int ap_prot_res = -1;

			if(L4_protocol == 0){ // TCP

				int tcp_len = 0;
				ap_prot_res = inspect_handle_L4_TCP(&tcp_len,packet+offset);
				offset+=tcp_len;


			}else{ // UDP

				ap_prot_res = inspect_handle_L4_UDP(packet+offset);
				offset+=sizeof(struct udphdr);

			}

			printf("\n");

			inspect_payload_handler(packets_captured[id]->header.caplen-offset, ap_prot_res, packet+offset);


		}

		printf("\n");


		printf("===============================================================\n");

	}

}
