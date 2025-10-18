// Memory statistics structures and constants for memstat syscall
#ifndef MEMSTAT_H
#define MEMSTAT_H

#ifndef MAX_PAGES_INFO
#define MAX_PAGES_INFO 128 // Max pages to report per syscall
#endif

// Page states
#define UNMAPPED 0
#define RESIDENT 1
#define SWAPPED 2

struct page_stat
{
    unsigned int va; // virtual address (low 32 bits)
    int state;       // UNMAPPED/RESIDENT/SWAPPED
    int is_dirty;    // 0 or 1
    int seq;         // FIFO sequence if known, else -1
    int swap_slot;   // swap slot id if SWAPPED, else -1
};

struct proc_mem_stat
{
    int pid;
    int num_pages_total;    // total pages between 0 and sz
    int num_resident_pages; // mapped pages count
    int num_swapped_pages;  // swapped-out pages count
    int next_fifo_seq;      // next sequence number in process
    struct page_stat pages[MAX_PAGES_INFO];
};

#endif // MEMSTAT_H
