#ifndef MAIN_H
#define MAIN_H

#include "global.h"
#include "snort.h"
#include "inspect.h"

//function declarations
pcap_if_t ** find_interfaces();
void print_interfaces(pcap_if_t ** interfaces);
int choose_interface(int choice, pcap_if_t ** interfaces, char ** response);

#endif
