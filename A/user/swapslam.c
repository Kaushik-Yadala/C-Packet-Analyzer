#include "kernel/types.h"
#include "kernel/stat.h"
#include "kernel/riscv.h"
#include "user/user.h"

#define MAX_CHILDREN 4
#define DEFAULT_PAGES 600
#define DEFAULT_ROUNDS 3
#define MAX_SWAP_SLOTS 1024
#define SWAP_HEADROOM 32
#define MAX_PAGES_PER_PROCESS (MAX_SWAP_SLOTS - SWAP_HEADROOM)
#define WINDOW_DEFAULT 64

static void
touch_range(char *base, int start_page, int end_page, int pass_id)
{
    for (int i = start_page; i < end_page; i++)
    {
        char *p = base + i * PGSIZE;
        p[0] = (char)(i + pass_id);
        p[PGSIZE / 2] = (char)(i ^ pass_id);
    }
}

static void
verify_range(char *base, int start_page, int end_page, int pass_id)
{
    for (int i = start_page; i < end_page; i++)
    {
        char *p = base + i * PGSIZE;
        if (p[0] != (char)(i + pass_id) || p[PGSIZE / 2] != (char)(i ^ pass_id))
        {
            printf("swapslam: corruption at page %d in pass %d got %d/%d expected %d/%d\n",
                   i, pass_id, p[0], p[PGSIZE / 2], (char)(i + pass_id), (char)(i ^ pass_id));
            exit(1);
        }
    }
}

static void
run_worker(int pages_per_child, int rounds)
{
    int total_bytes = pages_per_child * PGSIZE;
    char *region = sbrk(total_bytes);
    if (region == (char *)-1)
    {
        printf("swapslam: sbrk failed\n");
        exit(1);
    }

    int window = WINDOW_DEFAULT;
    if (window > pages_per_child)
        window = pages_per_child;

    for (int pass = 0; pass < rounds; pass++)
    {
        for (int base = 0; base < pages_per_child; base += window)
        {
            int end = base + window;
            if (end > pages_per_child)
                end = pages_per_child;
            touch_range(region, base, end, pass);
            verify_range(region, base, end, pass);
        }

        // read-only sweep to trigger swap-ins without adding more dirty pages
        for (int base = window / 2; base < pages_per_child; base += window)
        {
            int end = base + window;
            if (end > pages_per_child)
                end = pages_per_child;
            verify_range(region, base, end, pass);
        }
    }

    exit(0);
}

static void
usage(void)
{
    printf("usage: swapslam [npages] [rounds] [children]\n");
    exit(0);
}

int main(int argc, char *argv[])
{
    int npages = DEFAULT_PAGES;
    int rounds = DEFAULT_ROUNDS;
    int children = MAX_CHILDREN;

    if (argc > 1)
        npages = atoi(argv[1]);
    if (argc > 2)
        rounds = atoi(argv[2]);
    if (argc > 3)
        children = atoi(argv[3]);
    if (argc > 4)
        usage();

    if (npages <= 0 || rounds <= 0 || children <= 0)
        usage();

    if (children > MAX_CHILDREN)
        children = MAX_CHILDREN;

    int pages_per_child = npages / children;
    if (pages_per_child <= 0)
        pages_per_child = 1;

    if (pages_per_child > MAX_PAGES_PER_PROCESS)
    {
        printf("swapslam: limiting pages/child from %d to %d to avoid swap exhaustion\n",
               pages_per_child, MAX_PAGES_PER_PROCESS);
        pages_per_child = MAX_PAGES_PER_PROCESS;
    }

    printf("swapslam: npages=%d rounds=%d children=%d pages/child=%d\n",
           npages, rounds, children, pages_per_child);

    for (int c = 0; c < children; c++)
    {
        int pid = fork();
        if (pid < 0)
        {
            printf("swapslam: fork failed\n");
            exit(1);
        }
        if (pid == 0)
        {
            run_worker(pages_per_child, rounds);
        }
    }

    int status = 0;
    for (int c = 0; c < children; c++)
    {
        wait(&status);
        if (status != 0)
        {
            printf("swapslam: child exited with status %d\n", status);
            exit(1);
        }
    }

    printf("swapslam: completed ok\n");
    exit(0);
}