#include "types.h"
#include "riscv.h"
#include "defs.h"
#include "param.h"
#include "memlayout.h"
#include "spinlock.h"
#include "proc.h"
#include "vm.h"
#include "memstat.h"

uint64
sys_exit(void)
{
  int n;
  argint(0, &n);
  kexit(n);
  return 0; // not reached
}

uint64
sys_getpid(void)
{
  return myproc()->pid;
}

uint64
sys_fork(void)
{
  return kfork();
}

uint64
sys_wait(void)
{
  uint64 p;
  argaddr(0, &p);
  return kwait(p);
}

uint64
sys_sbrk(void)
{
  uint64 addr;
  int t;
  int n;

  argint(0, &n);
  argint(1, &t);
  addr = myproc()->sz;

  if (n < 0)
  {
    if (growproc(n) < 0)
    {
      return -1;
    }
  }
  else
  {
    // Lazily allocate memory for this process: increase its memory
    // size but don't allocate memory. If the processes uses the
    // memory, vmfault() will allocate it.
    if (addr + n < addr)
      return -1;
    if (addr + n > TRAPFRAME)
      return -1;
    myproc()->sz += n;
  }
  return addr;
}

uint64
sys_pause(void)
{
  int n;
  uint ticks0;

  argint(0, &n);
  if (n < 0)
    n = 0;
  acquire(&tickslock);
  ticks0 = ticks;
  while (ticks - ticks0 < n)
  {
    if (killed(myproc()))
    {
      release(&tickslock);
      return -1;
    }
    sleep(&ticks, &tickslock);
  }
  release(&tickslock);
  return 0;
}

uint64
sys_kill(void)
{
  int pid;

  argint(0, &pid);
  return kkill(pid);
}

// return how many clock tick interrupts have occurred
// since start.
uint64
sys_uptime(void)
{
  uint xticks;

  acquire(&tickslock);
  xticks = ticks;
  release(&tickslock);
  return xticks;
}

// Kernel helper: populate proc_mem_stat for current process
int kmemstat(struct proc_mem_stat *kinfo)
{
  struct proc *p = myproc();
  if (!kinfo)
    return -1;

  // Initialize header fields
  int total_pages = PGROUNDUP(p->sz) / PGSIZE;
  kinfo->pid = p->pid;
  kinfo->num_pages_total = total_pages;
  kinfo->num_resident_pages = 0;
  kinfo->num_swapped_pages = 0;
  kinfo->next_fifo_seq = (int)(p->next_fifo_seq & 0x7fffffff);

  for (int i = 0; i < MAX_PAGES_INFO; i++)
  {
    kinfo->pages[i].va = 0u;
    kinfo->pages[i].state = UNMAPPED;
    kinfo->pages[i].is_dirty = 0;
    kinfo->pages[i].seq = -1;
    kinfo->pages[i].swap_slot = -1;
  }

  // Snapshot resident list to avoid holding lock during long traversal
  uint64 res_va[MAX_RESIDENT_PAGES];
  int res_seq[MAX_RESIDENT_PAGES];
  int res_n = 0;
  acquire(&p->res_lock);
  res_n = p->num_resident_pages;
  if (res_n > MAX_RESIDENT_PAGES)
    res_n = MAX_RESIDENT_PAGES;
  for (int i = 0; i < res_n; i++)
  {
    res_va[i] = p->resident_pages[i].va;
    res_seq[i] = (int)(p->resident_pages[i].fifo_seq & 0x7fffffff);
  }
  release(&p->res_lock);

  // Count swapped pages and will be used for lookup
  int swapped_count = 0;
  for (int s = 0; s < MAX_SWAP_SLOTS; s++)
  {
    if (p->swap_slots[s].used)
      swapped_count++;
  }
  kinfo->num_swapped_pages = swapped_count;

  // Compute resident pages across entire address space
  int resident_count = 0;
  for (uint64 va = 0; va < (uint64)total_pages * PGSIZE; va += PGSIZE)
  {
    pte_t *pte = walk(p->pagetable, va, 0);
    if (pte && (*pte & PTE_V))
      resident_count++;
  }
  kinfo->num_resident_pages = resident_count;

  // Fill pages[] array with lowest-address pages
  int limit = total_pages;
  if (limit > MAX_PAGES_INFO)
    limit = MAX_PAGES_INFO;
  for (int i = 0; i < limit; i++)
  {
    uint64 va = (uint64)i * PGSIZE;
    struct page_stat *ps = &kinfo->pages[i];
    ps->va = (unsigned int)va;
    ps->state = UNMAPPED;
    ps->is_dirty = 0;
    ps->seq = -1;
    ps->swap_slot = -1;

    // Is it resident?
    pte_t *pte = walk(p->pagetable, va, 0);
    if (pte && (*pte & PTE_V))
    {
      ps->state = RESIDENT;
      // Newly allocated/loaded pages start clean; we don't track writes here.
      ps->is_dirty = 0;
      // Lookup sequence if tracked
      for (int r = 0; r < res_n; r++)
      {
        if (res_va[r] == va)
        {
          ps->seq = res_seq[r];
          break;
        }
      }
      continue;
    }

    // Is it swapped?
    for (int s = 0; s < MAX_SWAP_SLOTS; s++)
    {
      if (p->swap_slots[s].used && p->swap_slots[s].va == va)
      {
        ps->state = SWAPPED;
        ps->is_dirty = 1;
        ps->swap_slot = s;
        break;
      }
    }
  }

  return 0;
}

// System call wrapper: copy the struct to user
uint64
sys_memstat(void)
{
  uint64 uptr;
  argaddr(0, &uptr);
  if (uptr == 0)
    return -1;

  struct proc_mem_stat kinfo;
  if (kmemstat(&kinfo) < 0)
    return -1;

  if (either_copyout(1, uptr, &kinfo, sizeof(kinfo)) < 0)
    return -1;
  return 0;
}
