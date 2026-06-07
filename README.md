[![Review Assignment Due Date](https://classroom.github.com/assets/deadline-readme-button-22041afd0340ce965d47ae6ef1cefeee28c7c493a6346c4f15d667ab976d596c.svg)](https://classroom.github.com/a/MXQf8Ibj)

# C Packet Analyzer

## Description
C Packet Analyzer (also referred to as "C-Shark") is a command-line network packet sniffer and analyzer built in C. Leveraging the `libpcap` library, it allows users to capture live network traffic on available interfaces, dissect packets across multiple layers (from Layer 2 Ethernet frames up to Layer 7 Application payload), and deeply inspect captured packets through hex dumps and layer-by-layer summaries.

## Analysis Functionalities
- **Live Packet Sniffing**: Capture packets in real-time from a selected network interface.
- **Precision Sniffing**: Filter captured packets by specific protocols such as ARP, TCP, UDP, or ICMP.
- **Layer 2 (Ethernet) Dissection**: Extracts and displays Source and Destination MAC addresses along with the EtherType.
- **Layer 3 Dissection**:
  - **IPv4 & IPv6**: Extracts Source and Destination IP addresses, TTL/Hop Limit, Identification, Flags, Protocol (TCP/UDP/ICMP), and Checksums.
  - **ARP**: Parses ARP operations (Request/Reply) and displays Sender/Target MAC and IP addresses.
- **Layer 4 Dissection**:
  - **TCP & UDP**: Extracts Source and Destination ports, identifies associated application protocols (e.g., HTTP, HTTPS, DNS, MDNS), Sequence and Acknowledgment numbers, TCP Flags (SYN, ACK, FIN, etc.), and Window sizes.
- **Layer 7 (Payload) Inspection**: Displays the payload length, identifies common application-layer protocols, and provides both Hexadecimal and ASCII dumps for payload inspection.
- **Detailed Session Inspection**: Review captured packets from the latest session, viewing complete hex dumps and granular layer-by-layer details for individual packets.

## Directory Structure
```text
.
├── Packet_Analyzer/
│   ├── Makefile    # Build instructions to compile the project
│   ├── global.h    # Global structures and constants used across the program
│   ├── main.c      # Entry point containing the interactive CLI menu
│   ├── main.h      # Headers for main functionalities
│   ├── snort.c     # Live packet capture and real-time parsing logic
│   ├── snort.h     # Headers for sniffing logic
│   ├── inspect.c   # Detailed packet inspection and hex dumping logic
│   └── inspect.h   # Headers for packet inspection functions
└── README.md       # Project documentation
```

## How to Run It
1. **Prerequisites**: Ensure you have `libpcap` installed on your system (e.g., `sudo apt-get install libpcap-dev` on Debian/Ubuntu or `brew install libpcap` on macOS).
2. **Build the Project**:
   Navigate to the `Packet_Analyzer` directory and compile the program using `make`:
   ```bash
   cd Packet_Analyzer
   make
   ```
3. **Execute**:
   Run the compiled executable with `sudo` privileges, as raw socket access is required for packet sniffing:
   ```bash
   sudo ./cshark
   ```
4. **Follow On-Screen Prompts**: Select your network interface and choose between starting a new capture or inspecting a previous session.
