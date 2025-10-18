// Saved registers for kernel context switches.
#include "elf.h"
struct context
{
  uint64 ra;
  uint64 sp;

  // callee-saved
  uint64 s0;
  uint64 s1;
  uint64 s2;
  uint64 s3;
  uint64 s4;
  uint64 s5;
  uint64 s6;
  uint64 s7;
  uint64 s8;
  uint64 s9;
  uint64 s10;
  uint64 s11;
};

// Per-CPU state.
struct cpu
{
  struct proc *proc;      // The process running on this cpu, or null.
  struct context context; // swtch() here to enter scheduler().
  int noff;               // Depth of push_off() nesting.
  int intena;             // Were interrupts enabled before push_off()?
};

extern struct cpu cpus[NCPU];

// per-process data for the trap handling code in trampoline.S.
// sits in a page by itself just under the trampoline page in the
// user page table. not specially mapped in the kernel page table.
// uservec in trampoline.S saves user registers in the trapframe,
// then initializes registers from the trapframe's
// kernel_sp, kernel_hartid, kernel_satp, and jumps to kernel_trap.
// usertrapret() and userret in trampoline.S set up
// the trapframe's kernel_*, restore user registers from the
// trapframe, switch to the user page table, and enter user space.
// the trapframe includes callee-saved user registers like s0-s11 because the
// return-to-user path via usertrapret() doesn't return through
// the entire kernel call stack.
struct trapframe
{
  /*   0 */ uint64 kernel_satp;   // kernel page table
  /*   8 */ uint64 kernel_sp;     // top of process's kernel stack
  /*  16 */ uint64 kernel_trap;   // usertrap()
  /*  24 */ uint64 epc;           // saved user program counter
  /*  32 */ uint64 kernel_hartid; // saved kernel tp
  /*  40 */ uint64 ra;
  /*  48 */ uint64 sp;
  /*  56 */ uint64 gp;
  /*  64 */ uint64 tp;
  /*  72 */ uint64 t0;
  /*  80 */ uint64 t1;
  /*  88 */ uint64 t2;
  /*  96 */ uint64 s0;
  /* 104 */ uint64 s1;
  /* 112 */ uint64 a0;
  /* 120 */ uint64 a1;
  /* 128 */ uint64 a2;
  /* 136 */ uint64 a3;
  /* 144 */ uint64 a4;
  /* 152 */ uint64 a5;
  /* 160 */ uint64 a6;
  /* 168 */ uint64 a7;
  /* 176 */ uint64 s2;
  /* 184 */ uint64 s3;
  /* 192 */ uint64 s4;
  /* 200 */ uint64 s5;
  /* 208 */ uint64 s6;
  /* 216 */ uint64 s7;
  /* 224 */ uint64 s8;
  /* 232 */ uint64 s9;
  /* 240 */ uint64 s10;
  /* 248 */ uint64 s11;
  /* 256 */ uint64 t3;
  /* 264 */ uint64 t4;
  /* 272 */ uint64 t5;
  /* 280 */ uint64 t6;
};

enum procstate
{
  UNUSED,
  USED,
  SLEEPING,
  RUNNABLE,
  RUNNING,
  ZOMBIE
};

struct resident_page
{
  uint64 va;       // virtual address
  uint64 fifo_seq; // sequence number for FIFO
};

// Per-process swap slot metadata
#ifndef MAX_SWAP_SLOTS
#define MAX_SWAP_SLOTS 1024
#endif
struct swap_slot
{
  uint64 va; // virtual address associated with this slot, 0 if free
  int used;  // 0 free, 1 used
  int flags; // saved PTE flags to restore on SWAPIN
};

// Per-process state
struct proc
{
  struct spinlock lock;

  // p->lock must be held when using these:
  enum procstate state; // Process state
  void *chan;           // If non-zero, sleeping on chan
  int killed;           // If non-zero, have been killed
  int xstate;           // Exit status to be returned to parent's wait
  int pid;              // Process ID

  // wait_lock must be held when using this:
  struct proc *parent; // Parent process

  // these are private to the process, so p->lock need not be held.
  uint64 kstack;               // Virtual address of kernel stack
  uint64 sz;                   // Size of process memory (bytes)
  pagetable_t pagetable;       // User page table
  struct trapframe *trapframe; // data page for trampoline.S
  struct context context;      // swtch() here to run process
  struct file *ofile[NOFILE];  // Open files
  struct inode *cwd;           // Current directory
  char name[16];               // Process name (debugging)

  // additions for DEMAND PAGING
  struct inode *exe_inode; // store the process executable metadata to copy into the pages when necessary
  // ############## LLM Generated Code Begins ##############
  //  Use 64-bit sequence number to handle wraparound naturally.
  uint64 next_fifo_seq; // Per-process FIFO sequence counter (monotonic, wraps on overflow)
  // ############## LLM Generated Code Ends ################
  //
  struct proghdr proghdrs[128]; // Store up to 128 program segments
  int num_proghdrs;             // The number of valid segments stored in the array.

  int perms[128];

// additions for PAGE REPLACEMENT FIFO
// ############## LLM Generated Code Begins ##############
#ifndef MAX_RESIDENT_PAGES
#define MAX_RESIDENT_PAGES 128
#endif
  struct resident_page resident_pages[MAX_RESIDENT_PAGES]; // resident set
  int num_resident_pages;
  struct spinlock res_lock; // protects resident_pages, num_resident_pages, next_fifo_seq
  // ############## LLM Generated Code Ends ################

  // ############## LLM Generated Code Begins ##############
  // Swapping state (per-process file-backed swap area)
  struct inode *swap_inode;                    // inode for this process's swap file
  char swapname[32];                           // name like "/pgswp00023"
  struct swap_slot swap_slots[MAX_SWAP_SLOTS]; // slot table
  // ############## LLM Generated Code Ends ################
};
