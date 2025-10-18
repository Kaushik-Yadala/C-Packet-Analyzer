// Restore original, uncorrupted header and kernel mapping code
#include "param.h"
#include "types.h"
#include "memlayout.h"
#include "elf.h"
#include "riscv.h"
#include "defs.h"
#include "spinlock.h"
#include "proc.h"
#include "fs.h"

// static int
// loadseg(pagetable_t pagetable, uint64 va, struct inode *ip);

/*
 * the kernel's page table.
 */
pagetable_t kernel_pagetable;

extern char etext[]; // kernel.ld sets this to end of kernel code.

extern char trampoline[]; // trampoline.S

// Make a direct-map page table for the kernel.
pagetable_t
kvmmake(void)
{
  pagetable_t kpgtbl;

  kpgtbl = (pagetable_t)kalloc();
  memset(kpgtbl, 0, PGSIZE);

  // uart registers
  kvmmap(kpgtbl, UART0, UART0, PGSIZE, PTE_R | PTE_W);

  // virtio mmio disk interface
  kvmmap(kpgtbl, VIRTIO0, VIRTIO0, PGSIZE, PTE_R | PTE_W);

  // PLIC
  kvmmap(kpgtbl, PLIC, PLIC, 0x4000000, PTE_R | PTE_W);

  // map kernel text executable and read-only.
  kvmmap(kpgtbl, KERNBASE, KERNBASE, (uint64)etext - KERNBASE, PTE_R | PTE_X);

  // map kernel data and the physical RAM we'll make use of.
  kvmmap(kpgtbl, (uint64)etext, (uint64)etext, PHYSTOP - (uint64)etext, PTE_R | PTE_W);

  // map the trampoline for trap entry/exit to
  // the highest virtual address in the kernel.
  kvmmap(kpgtbl, TRAMPOLINE, (uint64)trampoline, PGSIZE, PTE_R | PTE_X);

  // allocate and map a kernel stack for each process.
  proc_mapstacks(kpgtbl);

  return kpgtbl;
}

// add a mapping to the kernel page table.
// only used when booting.
// does not flush TLB or enable paging.
void kvmmap(pagetable_t kpgtbl, uint64 va, uint64 pa, uint64 sz, int perm)
{
  if (mappages(kpgtbl, va, sz, pa, perm) != 0)
    panic("kvmmap");
}

// Initialize the kernel_pagetable, shared by all CPUs.
void kvminit(void)
{
  kernel_pagetable = kvmmake();
}

// Switch the current CPU's h/w page table register to
// the kernel's page table, and enable paging.
void kvminithart()
{
  // wait for any previous writes to the page table memory to finish.
  sfence_vma();

  w_satp(MAKE_SATP(kernel_pagetable));

  // flush stale entries from the TLB.
  sfence_vma();
}

// Return the address of the PTE in page table pagetable
// that corresponds to virtual address va.  If alloc!=0,
// create any required page-table pages.
pte_t *
walk(pagetable_t pagetable, uint64 va, int alloc)
{
  if (va >= MAXVA)
    panic("walk");

  for (int level = 2; level > 0; level--)
  {
    pte_t *pte = &pagetable[PX(level, va)];
    if (*pte & PTE_V)
    {
      pagetable = (pagetable_t)PTE2PA(*pte);
    }
    else
    {
      if (!alloc || (pagetable = (pde_t *)kalloc()) == 0)
        return 0;
      memset(pagetable, 0, PGSIZE);
      *pte = PA2PTE(pagetable) | PTE_V;
    }
  }
  return &pagetable[PX(0, va)];
}

// Look up a virtual address, return the physical address,
// or 0 if not mapped.
// Can only be used to look up user pages.
uint64
walkaddr(pagetable_t pagetable, uint64 va)
{
  pte_t *pte;
  uint64 pa;

  if (va >= MAXVA)
    return 0;

  pte = walk(pagetable, va, 0);
  if (pte == 0)
    return 0;
  if ((*pte & PTE_V) == 0)
    return 0;
  if ((*pte & PTE_U) == 0)
    return 0;
  pa = PTE2PA(*pte);
  return pa;
}

// Create PTEs for virtual addresses starting at va that refer to
// physical addresses starting at pa.
// va and size MUST be page-aligned.
// Returns 0 on success, -1 if walk() couldn't
// allocate a needed page-table page.
int mappages(pagetable_t pagetable, uint64 va, uint64 size, uint64 pa, int perm)
{
  if ((va % PGSIZE) != 0)
    panic("mappages: va not aligned");
  if ((size % PGSIZE) != 0)
    panic("mappages: size not aligned");
  if (size == 0)
    panic("mappages: size");

  uint64 a = va;
  uint64 last = va + size - PGSIZE;
  for (;;)
  {
    pte_t *pte = walk(pagetable, a, 1);
    if (pte == 0)
      return -1;
    if (*pte & PTE_V)
      panic("mappages: remap");
    *pte = PA2PTE(pa) | perm | PTE_V;
    if (a == last)
      break;
    a += PGSIZE;
    pa += PGSIZE;
  }
  return 0;
}

// create an empty user page table.
// returns 0 if out of memory.
pagetable_t
uvmcreate()
{
  pagetable_t pagetable;
  pagetable = (pagetable_t)kalloc();
  if (pagetable == 0)
    return 0;
  memset(pagetable, 0, PGSIZE);
  return pagetable;
}

// Remove npages of mappings starting from va. va must be
// page-aligned. It's OK if the mappings don't exist.
// Optionally free the physical memory.
void uvmunmap(pagetable_t pagetable, uint64 va, uint64 npages, int do_free)
{
  uint64 a;
  pte_t *pte;

  if ((va % PGSIZE) != 0)
    panic("uvmunmap: not aligned");

  for (a = va; a < va + npages * PGSIZE; a += PGSIZE)
  {
    if ((pte = walk(pagetable, a, 0)) == 0) // leaf page table entry allocated?
      continue;
    if ((*pte & PTE_V) == 0) // has physical page been allocated?
      continue;
    if (do_free)
    {
      uint64 pa = PTE2PA(*pte);
      kfree((void *)pa);
    }
    *pte = 0;
  }
}

// Allocate PTEs and physical memory to grow a process from oldsz to
// newsz, which need not be page aligned.  Returns new size or 0 on error.
uint64
uvmalloc(pagetable_t pagetable, uint64 oldsz, uint64 newsz, int xperm)
{
  char *mem;
  uint64 a;

  if (newsz < oldsz)
    return oldsz;

  oldsz = PGROUNDUP(oldsz);
  for (a = oldsz; a < newsz; a += PGSIZE)
  {
    mem = kalloc();
    if (mem == 0)
    {
      uvmdealloc(pagetable, a, oldsz);
      return 0;
    }
    memset(mem, 0, PGSIZE);
    if (mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R | PTE_U | xperm) != 0)
    {
      kfree(mem);
      uvmdealloc(pagetable, a, oldsz);
      return 0;
    }
  }
  return newsz;
}

// Deallocate user pages to bring the process size from oldsz to
// newsz.  oldsz and newsz need not be page-aligned, nor does newsz
// need to be less than oldsz.  oldsz can be larger than the actual
// process size.  Returns the new process size.
uint64
uvmdealloc(pagetable_t pagetable, uint64 oldsz, uint64 newsz)
{
  if (newsz >= oldsz)
    return oldsz;

  if (PGROUNDUP(newsz) < PGROUNDUP(oldsz))
  {
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
  }

  return newsz;
}

// Recursively free page-table pages.
// All leaf mappings must already have been removed.
void freewalk(pagetable_t pagetable)
{
  // there are 2^9 = 512 PTEs in a page table.
  for (int i = 0; i < 512; i++)
  {
    pte_t pte = pagetable[i];
    if ((pte & PTE_V) && (pte & (PTE_R | PTE_W | PTE_X)) == 0)
    {
      // this PTE points to a lower-level page table.
      uint64 child = PTE2PA(pte);
      freewalk((pagetable_t)child);
      pagetable[i] = 0;
    }
    else if (pte & PTE_V)
    {
      panic("freewalk: leaf");
    }
  }
  kfree((void *)pagetable);
}

// Free user memory pages,
// then free page-table pages.
void uvmfree(pagetable_t pagetable, uint64 sz)
{
  if (sz > 0)
    uvmunmap(pagetable, 0, PGROUNDUP(sz) / PGSIZE, 1);
  freewalk(pagetable);
}

// Given a parent process's page table, copy
// its memory into a child's page table.
// Copies both the page table and the
// physical memory.
// returns 0 on success, -1 on failure.
// frees any allocated pages on failure.
int uvmcopy(pagetable_t old, pagetable_t new, uint64 sz)
{
  pte_t *pte;
  uint64 pa, i;
  uint flags;
  char *mem;

  for (i = 0; i < sz; i += PGSIZE)
  {
    if ((pte = walk(old, i, 0)) == 0)
      continue; // page table entry hasn't been allocated
    if ((*pte & PTE_V) == 0)
      continue; // physical page hasn't been allocated
    pa = PTE2PA(*pte);
    flags = PTE_FLAGS(*pte);
    if ((mem = kalloc()) == 0)
      goto err;
    memmove(mem, (char *)pa, PGSIZE);
    if (mappages(new, i, PGSIZE, (uint64)mem, flags) != 0)
    {
      kfree(mem);
      goto err;
    }
  }
  return 0;

err:
  uvmunmap(new, 0, i / PGSIZE, 1);
  return -1;
}

// mark a PTE invalid for user access.
// used by exec for the user stack guard page.
void uvmclear(pagetable_t pagetable, uint64 va)
{
  pte_t *pte;

  pte = walk(pagetable, va, 0);
  if (pte == 0)
    panic("uvmclear");
  *pte &= ~PTE_U;
}

// Copy from kernel to user.
// Copy len bytes from src to virtual address dstva in a given page table.
// Return 0 on success, -1 on error.
int copyout(pagetable_t pagetable, uint64 dstva, char *src, uint64 len)
{
  uint64 n, va0, pa0;
  pte_t *pte;

  while (len > 0)
  {
    va0 = PGROUNDDOWN(dstva);
    if (va0 >= MAXVA)
      return -1;

    pa0 = walkaddr(pagetable, va0);
    if (pa0 == 0)
    {
      if ((pa0 = vmfault(pagetable, va0, 0)) == 0)
      {
        return -1;
      }
    }

    pte = walk(pagetable, va0, 0);
    // forbid copyout over read-only user text pages.
    if ((*pte & PTE_W) == 0)
      return -1;

    n = PGSIZE - (dstva - va0);
    if (n > len)
      n = len;
    memmove((void *)(pa0 + (dstva - va0)), src, n);

    len -= n;
    src += n;
    dstva = va0 + PGSIZE;
  }
  // printf("Exited Copyout\n");
  return 0;
}

// Copy from user to kernel.
// Copy len bytes to dst from virtual address srcva in a given page table.
// Return 0 on success, -1 on error.
int copyin(pagetable_t pagetable, char *dst, uint64 srcva, uint64 len)
{
  // printf("Entered Copyin\n");
  uint64 n, va0, pa0;

  while (len > 0)
  {
    va0 = PGROUNDDOWN(srcva);
    pa0 = walkaddr(pagetable, va0);
    if (pa0 == 0)
    {
      if ((pa0 = vmfault(pagetable, va0, 0)) == 0)
      {
        return -1;
      }
    }
    n = PGSIZE - (srcva - va0);
    if (n > len)
      n = len;
    memmove(dst, (void *)(pa0 + (srcva - va0)), n);

    len -= n;
    dst += n;
    srcva = va0 + PGSIZE;
  }
  // printf("Exiting Copyin\n");
  return 0;
}

// Copy a null-terminated string from user to kernel.
// Copy bytes to dst from virtual address srcva in a given page table,
// until a '\0', or max.
// Return 0 on success, -1 on error.
int copyinstr(pagetable_t pagetable, char *dst, uint64 srcva, uint64 max)
{
  uint64 n, va0, pa0;
  int got_null = 0;

  while (got_null == 0 && max > 0)
  {
    va0 = PGROUNDDOWN(srcva);
    pa0 = walkaddr(pagetable, va0);
    if (pa0 == 0)
      return -1;
    n = PGSIZE - (srcva - va0);
    if (n > max)
      n = max;

    char *p = (char *)(pa0 + (srcva - va0));
    while (n > 0)
    {
      if (*p == '\0')
      {
        *dst = '\0';
        got_null = 1;
        break;
      }
      else
      {
        *dst = *p;
      }
      --n;
      --max;
      p++;
      dst++;
    }

    srcva = va0 + PGSIZE;
  }
  if (got_null)
  {
    return 0;
  }
  else
  {
    return -1;
  }
}

// allocate and map user memory if process is referencing a page
// that was lazily allocated in sys_sbrk().
// returns 0 if va is invalid or already mapped, or if
// out of physical memory, and physical address if successful.
// ############## LLM Generated Code Begins ##############
// Resident set helpers (guarded by p->res_lock)
static inline int
seq_less(uint64 a, uint64 b)
{
  // Wraparound-safe comparison using signed 64-bit math
  return (long)(a - b) < 0;
}

static void
resident_add(struct proc *p, uint64 va)
{
  va = PGROUNDDOWN(va);
  acquire(&p->res_lock);
  // de-duplicate
  for (int i = 0; i < p->num_resident_pages; i++)
  {
    if (p->resident_pages[i].va == va)
    {
      // Already tracked; do not bump sequence
      release(&p->res_lock);
      return;
    }
  }
  uint64 seq = p->next_fifo_seq++;
  int slot;
  if (p->num_resident_pages < MAX_RESIDENT_PAGES)
  {
    slot = p->num_resident_pages++;
  }
  else
  {
    // replace the newest tracked entry so we keep representing older pages
    int newest_idx = 0;
    uint64 newest_seq = p->resident_pages[0].fifo_seq;
    for (int i = 1; i < p->num_resident_pages; i++)
    {
      if (!seq_less(p->resident_pages[i].fifo_seq, newest_seq))
      {
        newest_idx = i;
        newest_seq = p->resident_pages[i].fifo_seq;
      }
    }
    slot = newest_idx;
  }
  p->resident_pages[slot].va = va;
  p->resident_pages[slot].fifo_seq = seq;
  printf("[pid %d] RESIDENT va=0x%lx seq=%llu\n", p->pid, va, (unsigned long long)seq);
  release(&p->res_lock);
}

// static void
// resident_remove(struct proc *p, uint64 va)
// {
//   va = PGROUNDDOWN(va);
//   acquire(&p->res_lock);
//   for (int i = 0; i < p->num_resident_pages; i++)
//   {
//     if (p->resident_pages[i].va == va)
//     {
//       // swap with last and shrink
//       p->resident_pages[i] = p->resident_pages[p->num_resident_pages - 1];
//       p->num_resident_pages--;
//       break;
//     }
//   }
//   release(&p->res_lock);
// }

// Evict the FIFO-oldest page from this process's resident set.
// Returns 0 on success, -1 if no resident pages to evict.
static int
resident_evict_one(struct proc *p)
{
  for (;;)
  {
    acquire(&p->res_lock);
    if (p->num_resident_pages <= 0)
    {
      release(&p->res_lock);
      return -1;
    }

    int victim_idx = 0;
    uint64 victim_seq = p->resident_pages[0].fifo_seq;
    for (int i = 1; i < p->num_resident_pages; i++)
    {
      if (seq_less(p->resident_pages[i].fifo_seq, victim_seq))
      {
        victim_idx = i;
        victim_seq = p->resident_pages[i].fifo_seq;
      }
    }

    uint64 va = p->resident_pages[victim_idx].va;
    uint64 seq = p->resident_pages[victim_idx].fifo_seq;
    // remove from resident set
    p->resident_pages[victim_idx] = p->resident_pages[p->num_resident_pages - 1];
    p->num_resident_pages--;
    release(&p->res_lock);

    pte_t *pte = walk(p->pagetable, va, 0);
    if (pte == 0 || (*pte & PTE_V) == 0)
    {
      // mapping already gone; try next candidate
      continue;
    }

    printf("[pid %d] VICTIM va=0x%lx seq=%llu algo=FIFO\n", p->pid, va, (unsigned long long)seq);

    int dirty = ((*pte & PTE_W) != 0);

    if (!dirty)
    {
      printf("[pid %d] EVICT  va=0x%lx state=clean\n", p->pid, va);
      printf("[pid %d] DISCARD va=0x%lx\n", p->pid, va);
      uvmunmap(p->pagetable, va, 1, 1);
      return 0;
    }

    if (p->swap_inode == 0)
    {
      printf("[pid %d] EVICT  va=0x%lx state=dirty\n", p->pid, va);
      printf("[pid %d] SWAPFULL\n", p->pid);
      printf("[pid %d] KILL swap-exhausted\n", p->pid);
      setkilled(p);
      return -1;
    }

    int slot = -1;
    for (int i = 0; i < MAX_SWAP_SLOTS; i++)
    {
      if (!p->swap_slots[i].used)
      {
        slot = i;
        break;
      }
    }
    printf("[pid %d] EVICT  va=0x%lx state=dirty\n", p->pid, va);
    if (slot < 0)
    {
      printf("[pid %d] SWAPFULL\n", p->pid);
      printf("[pid %d] KILL swap-exhausted\n", p->pid);
      setkilled(p);
      return -1;
    }

    uint64 pa = PTE2PA(*pte);

    begin_op();
    ilock(p->swap_inode);
    if (writei(p->swap_inode, 0, pa, slot * PGSIZE, PGSIZE) != PGSIZE)
    {
      iunlock(p->swap_inode);
      end_op();
      printf("[pid %d] SWAPFULL\n", p->pid);
      printf("[pid %d] KILL swap-exhausted\n", p->pid);
      setkilled(p);
      return -1;
    }
    iunlock(p->swap_inode);
    end_op();

    p->swap_slots[slot].va = va;
    p->swap_slots[slot].used = 1;
    p->swap_slots[slot].flags = PTE_FLAGS(*pte);

    printf("[pid %d] SWAPOUT va=0x%lx slot=%d\n", p->pid, va, slot);
    uvmunmap(p->pagetable, va, 1, 1);
    return 0;
  }
}

// Try kalloc; if it fails, trigger FIFO eviction within this process
// until allocation succeeds or no more pages can be evicted.
// Logs MEMFULL once when replacement starts.
static char *
kalloc_with_replacement(struct proc *p)
{
  char *mem = kalloc();
  if (mem)
    return mem;
  printf("[pid %d] MEMFULL\n", p->pid);
  while (mem == 0)
  {
    if (resident_evict_one(p) < 0)
      break;
    mem = kalloc();
  }
  return mem;
}
// ############## LLM Generated Code Ends ################
// ############## LLM Generated Code Begins ##############
// Demand-paging friendly vmfault(): only allocate for heap/stack assists
// used by copyin/copyout. Never allocate for exec/text/data here.
uint64
vmfault(pagetable_t pagetable, uint64 va, int read)
{
  struct proc *p = myproc();
  if (va >= p->sz)
    return 0;
  va = PGROUNDDOWN(va);

  if (va >= MAXVA)
  {
    printf("[pid %d] KILL invalid-access va=0x%lx\n", p->pid, va);
    return -1;
  }

  if (ismapped(pagetable, va))
    return 0;

  // If this VA is swapped out, load it back first
  for (int s = 0; s < MAX_SWAP_SLOTS; s++)
  {
    if (p->swap_slots[s].used && p->swap_slots[s].va == va)
    {
      char *mem2 = kalloc_with_replacement(p);
      if (mem2 == 0)
        return 0;
      memset((void *)mem2, 0, PGSIZE);
      ilock(p->swap_inode);
      if (readi(p->swap_inode, 0, (uint64)mem2, s * PGSIZE, PGSIZE) != PGSIZE)
      {
        iunlock(p->swap_inode);
        kfree(mem2);
        return 0;
      }
      iunlock(p->swap_inode);
      int perm2 = (p->swap_slots[s].flags & (PTE_R | PTE_W | PTE_X)) | PTE_U;
      // Double-check mapping didn't appear in the meantime
      pte_t *pte_existing2 = walk(p->pagetable, va, 0);
      if (pte_existing2 && (*pte_existing2 & PTE_V))
      {
        kfree(mem2);
        return PTE2PA(*pte_existing2);
      }
      if (mappages(p->pagetable, va, PGSIZE, (uint64)mem2, perm2) != 0)
      {
        kfree(mem2);
        return 0;
      }
      printf("[pid %d] SWAPIN va=0x%lx slot=%d\n", p->pid, va, s);
      p->swap_slots[s].used = 0;
      p->swap_slots[s].va = 0;
      resident_add(p, va);
      return (uint64)mem2;
    }
  }

  // If within any exec/data segment, load it on demand here as well.
  // This is needed for kernel-side copyin/copyout that reference user
  // text/rodata/data without causing a user-mode page fault.
  for (int i = 0; i < p->num_proghdrs; i++)
  {
    uint64 start = p->proghdrs[i].vaddr;
    uint64 end = p->proghdrs[i].vaddr + p->proghdrs[i].memsz;
    if (va >= start && va < end)
    {
      // Load from executable similar to handle_page_fault, without PAGEFAULT log.
      struct proghdr *ph = &p->proghdrs[i];
      char *mem = kalloc_with_replacement(p);
      if (mem == 0)
        return 0;
      memset(mem, 0, PGSIZE);

      uint file_offset = ph->off + (va - ph->vaddr);
      uint bytes_to_read = 0;
      if (ph->filesz > (va - ph->vaddr))
      {
        bytes_to_read = ph->filesz - (va - ph->vaddr);
        if (bytes_to_read > PGSIZE)
          bytes_to_read = PGSIZE;
      }
      if (bytes_to_read > 0)
      {
        ilock(p->exe_inode);
        if (readi(p->exe_inode, 0, (uint64)mem, file_offset, bytes_to_read) != bytes_to_read)
        {
          iunlock(p->exe_inode);
          kfree(mem);
          return 0;
        }
        iunlock(p->exe_inode);
      }

      int perm = PTE_U | PTE_R;
      if (ph->flags & ELF_PROG_FLAG_WRITE)
        perm |= PTE_W;
      if (ph->flags & ELF_PROG_FLAG_EXEC)
        perm |= PTE_X;

      // Double-check mapping didn't appear in the meantime.
      pte_t *pte_existing = walk(p->pagetable, va, 0);
      if (pte_existing && (*pte_existing & PTE_V))
      {
        kfree(mem);
        // Return current PA to satisfy caller.
        return PTE2PA(*pte_existing);
      }
      if (mappages(p->pagetable, va, PGSIZE, (uint64)mem, perm) != 0)
      {
        kfree(mem);
        return 0;
      }
      printf("[pid %d] LOADEXEC va=0x%lx\n", p->pid, va);
      resident_add(p, va);
      return (uint64)mem;
    }
  }

  // Heap page path
  if (va < p->sz)
  {
    // Before allocating, check if this VA is swapped out
    for (int s = 0; s < MAX_SWAP_SLOTS; s++)
    {
      if (p->swap_slots[s].used && p->swap_slots[s].va == va)
      {
        char *mem2 = kalloc_with_replacement(p);
        if (mem2 == 0)
          return 0;
        memset((void *)mem2, 0, PGSIZE);
        ilock(p->swap_inode);
        if (readi(p->swap_inode, 0, (uint64)mem2, s * PGSIZE, PGSIZE) != PGSIZE)
        {
          iunlock(p->swap_inode);
          kfree(mem2);
          return 0;
        }
        iunlock(p->swap_inode);
        int perm = (p->swap_slots[s].flags & (PTE_R | PTE_W | PTE_X)) | PTE_U;
        if (mappages(p->pagetable, va, PGSIZE, (uint64)mem2, perm) != 0)
        {
          kfree(mem2);
          return 0;
        }
        printf("[pid %d] SWAPIN va=0x%lx slot=%d\n", p->pid, va, s);
        p->swap_slots[s].used = 0;
        p->swap_slots[s].va = 0;
        resident_add(p, va);
        return (uint64)mem2;
      }
    }
    uint64 mem = (uint64)kalloc_with_replacement(p);
    if (mem == 0)
      return 0;
    memset((void *)mem, 0, PGSIZE);
    if (mappages(p->pagetable, va, PGSIZE, mem, PTE_U | PTE_R | PTE_W) != 0)
    {
      kfree((void *)mem);
      return 0;
    }
    resident_add(p, va);
    return mem;
  }

  // Stack: allow within one page below SP
  uint64 sp = p->trapframe ? p->trapframe->sp : 0;
  if (sp && va >= PGROUNDDOWN(sp - PGSIZE) && va < PGROUNDDOWN(sp))
  {
    // Check swap first
    for (int s = 0; s < MAX_SWAP_SLOTS; s++)
    {
      if (p->swap_slots[s].used && p->swap_slots[s].va == va)
      {
        char *mem2 = kalloc_with_replacement(p);
        if (mem2 == 0)
          return 0;
        memset((void *)mem2, 0, PGSIZE);
        ilock(p->swap_inode);
        if (readi(p->swap_inode, 0, (uint64)mem2, s * PGSIZE, PGSIZE) != PGSIZE)
        {
          iunlock(p->swap_inode);
          kfree(mem2);
          return 0;
        }
        iunlock(p->swap_inode);
        int perm = (p->swap_slots[s].flags & (PTE_R | PTE_W | PTE_X)) | PTE_U;
        if (mappages(p->pagetable, va, PGSIZE, (uint64)mem2, perm) != 0)
        {
          kfree(mem2);
          return 0;
        }
        printf("[pid %d] SWAPIN va=0x%lx slot=%d\n", p->pid, va, s);
        p->swap_slots[s].used = 0;
        p->swap_slots[s].va = 0;
        resident_add(p, va);
        return (uint64)mem2;
      }
    }
    uint64 mem = (uint64)kalloc_with_replacement(p);
    if (mem == 0)
      return 0;
    memset((void *)mem, 0, PGSIZE);
    if (mappages(p->pagetable, va, PGSIZE, mem, PTE_U | PTE_R | PTE_W) != 0)
    {
      kfree((void *)mem);
      return 0;
    }
    resident_add(p, va);
    return mem;
  }

  return 0;
}
// ############## LLM Generated Code Ends ################

int ismapped(pagetable_t pagetable, uint64 va)
{
  pte_t *pte = walk(pagetable, va, 0);
  if (pte == 0)
  {
    return 0;
  }
  if (*pte & PTE_V)
  {
    return 1;
  }
  return 0;
}

// ############## LLM Generated Code Begins ##############
//  Page fault handler: load exec page or allocate heap/stack; log events.
int handle_page_fault(uint64 va, uint64 scause)
{
  struct proc *p = myproc();
  char *mem;
  char *access_type = (scause == 12) ? "exec" : (scause == 13) ? "read"
                                                               : "write";
  char *cause_str = "unknown";
  int swap_slot = -1;
  struct proghdr *ph = 0;

  va = PGROUNDDOWN(va);

  if (va >= MAXVA)
  {
    printf("[pid %d] KILL invalid-access va=0x%lx access=%s\n", p->pid, va, access_type);
    return -1;
  }

  // Already mapped?
  pte_t *pte_existing = walk(p->pagetable, va, 0);
  if (pte_existing && (*pte_existing & PTE_V))
    return 0;

  // First check if this VA is swapped out; if so, cause is swap
  for (int s = 0; s < MAX_SWAP_SLOTS; s++)
  {
    if (p->swap_slots[s].used && p->swap_slots[s].va == va)
    {
      swap_slot = s;
      cause_str = "swap";
      break;
    }
  }

  // If not in swap, classify by segment/heap/stack
  for (int i = 0; i < p->num_proghdrs; i++)
  {
    if (va >= p->proghdrs[i].vaddr && va < p->proghdrs[i].vaddr + p->proghdrs[i].memsz)
    {
      ph = &p->proghdrs[i];
      break;
    }
  }
  if (swap_slot < 0)
  {
    if (ph)
      cause_str = "exec";
    else if (va < p->sz)
      cause_str = "heap";
    else
    {
      uint64 sp = p->trapframe ? p->trapframe->sp : 0;
      if (sp && va >= PGROUNDDOWN(sp - PGSIZE) && va < PGROUNDDOWN(sp))
        cause_str = "stack";
      else
      {
        // Invalid access: do not emit PAGEFAULT; just kill per spec
        printf("[pid %d] KILL invalid-access va=0x%lx access=%s\n", p->pid, va, access_type);
        return -1;
      }
    }
  }

  printf("[pid %d] PAGEFAULT va=0x%lx access=%s cause=%s\n", p->pid, va, access_type, cause_str);
  // If cause is swap, perform SWAPIN now
  if (swap_slot >= 0)
  {
    char *mem2 = kalloc_with_replacement(p);
    if (mem2 == 0)
    {
      setkilled(p);
      return -1;
    }
    memset(mem2, 0, PGSIZE);
    ilock(p->swap_inode);
    if (readi(p->swap_inode, 0, (uint64)mem2, swap_slot * PGSIZE, PGSIZE) != PGSIZE)
    {
      iunlock(p->swap_inode);
      kfree(mem2);
      setkilled(p);
      return -1;
    }
    iunlock(p->swap_inode);
    int perm2 = (p->swap_slots[swap_slot].flags & (PTE_R | PTE_W | PTE_X)) | PTE_U;
    pte_t *pte_existing2 = walk(p->pagetable, va, 0);
    if (pte_existing2 && (*pte_existing2 & PTE_V))
    {
      kfree(mem2);
      return 0;
    }
    if (mappages(p->pagetable, va, PGSIZE, (uint64)mem2, perm2) != 0)
    {
      kfree(mem2);
      setkilled(p);
      return -1;
    }
    printf("[pid %d] SWAPIN va=0x%lx slot=%d\n", p->pid, va, swap_slot);
    p->swap_slots[swap_slot].used = 0;
    p->swap_slots[swap_slot].va = 0;
    resident_add(p, va);
    return 0;
  }

  mem = kalloc_with_replacement(p);
  if (mem == 0)
  {
    // Couldn't free any memory via replacement; give up on this fault.
    setkilled(p);
    return -1;
  }
  memset(mem, 0, PGSIZE);

  if (ph)
  {
    uint file_offset = ph->off + (va - ph->vaddr);
    uint bytes_to_read = 0;
    if (ph->filesz > (va - ph->vaddr))
    {
      bytes_to_read = ph->filesz - (va - ph->vaddr);
      if (bytes_to_read > PGSIZE)
        bytes_to_read = PGSIZE;
    }
    if (bytes_to_read > 0)
    {
      ilock(p->exe_inode);
      if (readi(p->exe_inode, 0, (uint64)mem, file_offset, bytes_to_read) != bytes_to_read)
      {
        iunlock(p->exe_inode);
        kfree(mem);
        setkilled(p);
        return -1;
      }
      iunlock(p->exe_inode);
    }
    printf("[pid %d] LOADEXEC va=0x%lx\n", p->pid, va);
  }
  else
  {
    printf("[pid %d] ALLOC va=0x%lx\n", p->pid, va);
  }

  int perm = PTE_U | PTE_R;
  if (ph)
  {
    if (ph->flags & ELF_PROG_FLAG_WRITE)
      perm |= PTE_W;
    if (ph->flags & ELF_PROG_FLAG_EXEC)
      perm |= PTE_X;
  }
  else
  {
    perm |= PTE_W;
  }

  pte_existing = walk(p->pagetable, va, 0);
  if (pte_existing && (*pte_existing & PTE_V))
  {
    kfree(mem);
    return 0;
  }
  if (mappages(p->pagetable, va, PGSIZE, (uint64)mem, perm) != 0)
  {
    kfree(mem);
    setkilled(p);
    return -1;
  }

  resident_add(p, va);
  return 0;
}
// ############## LLM Generated Code Ends ################
