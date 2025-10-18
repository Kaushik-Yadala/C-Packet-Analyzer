#include "kernel/types.h"
#include "kernel/stat.h"
#include "user.h"

#define PGSIZE 4096

int
main(int argc, char *argv[])
{
  int npages = 400;     // number of pages to touch (default)
  int passes = 3;        // how many verification passes
  int mode = 0;          // 0 = reverse, 1 = random

  if (argc > 1) npages = atoi(argv[1]);
  if (argc > 2) passes = atoi(argv[2]);
  if (argc > 3) mode = atoi(argv[3]);

  printf("swapstress: npages=%d passes=%d mode=%d\n", npages, passes, mode);

  // Allocate big heap area via sbrk (lazy mapping expected)
  char *base = sbrk(npages * PGSIZE);
  if (base == (char*)-1) {
    printf("swapstress: sbrk failed\n");
    exit(1);
  }

  // Phase 1: touch each page and write a distinguishing byte.
  for (int i = 0; i < npages; i++) {
    volatile char *p = (volatile char*)(base + (uint)i * PGSIZE);
    // write a couple of bytes to ensure page becomes dirty
    p[0] = (char)(i & 0xff);
    p[PGSIZE-1] = (char)((i >> 8) & 0xff);
    if ((i & 127) == 0)
      printf("swapstress: touched page %d\n", i);
  }

  // Optional pause so kernel logs flush and swapping can happen
  pause(1);

  // Phase 2: read pages to force swap-ins. Do multiple passes.
  for (int pass = 0; pass < passes; pass++) {
    printf("swapstress: pass %d/%d\n", pass+1, passes);
    if (mode == 0) {
      // reverse order
      for (int i = npages - 1; i >= 0; i--) {
        volatile char *p = (volatile char*)(base + (uint)i * PGSIZE);
        char a = p[0];
        char b = p[PGSIZE-1];
        if (a != (char)(i & 0xff) || b != (char)((i >> 8) & 0xff)) {
          printf("swapstress: data mismatch at page %d: got %d,%d expected %d,%d\n",
                 i, (int)a, (int)b, (int)(i & 0xff), (int)((i >> 8) & 0xff));
          exit(1);
        }
        if ((i & 127) == 0)
          printf("swapstress: verified page %d\n", i);
      }
    } else {
      // simple pseudo-random pattern (xorshift)
      unsigned int x = 123456789;
      for (int k = 0; k < npages; k++) {
        x ^= x << 13;
        x ^= x >> 17;
        x ^= x << 5;
        int i = x % npages;
        volatile char *p = (volatile char*)(base + (uint)i * PGSIZE);
        char a = p[0];
        char b = p[PGSIZE-1];
        if (a != (char)(i & 0xff) || b != (char)((i >> 8) & 0xff)) {
          printf("swapstress: data mismatch at page %d: got %d,%d expected %d,%d\n",
                 i, (int)a, (int)b, (int)(i & 0xff), (int)((i >> 8) & 0xff));
          exit(1);
        }
        if ((k & 127) == 0)
          printf("swapstress: verified rnd page %d (k=%d)\n", i, k);
      }
    }
    // small pause between passes
    pause(1);
  }

  printf("swapstress: completed ok\n");
  exit(0);
}
