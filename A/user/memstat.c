#include "kernel/types.h"
#include "user/user.h"

int main(int argc, char **argv)
{
    struct proc_mem_stat st;
    if (memstat(&st) < 0)
    {
        printf("memstat: syscall failed\n");
        exit(1);
    }
    printf("memstat: pid=%d total=%d resident=%d swapped=%d next_seq=%d\n",
           st.pid, st.num_pages_total, st.num_resident_pages,
           st.num_swapped_pages, st.next_fifo_seq);
    int n = st.num_pages_total;
    if (n > MAX_PAGES_INFO)
        n = MAX_PAGES_INFO;
    for (int i = 0; i < n; i++)
    {
        struct page_stat *pg = &st.pages[i];
        if (pg->state == UNMAPPED && pg->va == 0)
            continue;
        printf("  va=0x%x state=%d dirty=%d seq=%d slot=%d\n",
               pg->va, pg->state, pg->is_dirty, pg->seq, pg->swap_slot);
    }
    exit(0);
}
