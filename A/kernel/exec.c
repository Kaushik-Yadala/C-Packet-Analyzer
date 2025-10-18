#include "types.h"
#include "param.h"
#include "memlayout.h"
#include "riscv.h"
#include "spinlock.h"
#include "proc.h"
#include "defs.h"
#include "elf.h"
#include "stat.h"
#include "fs.h"
#include "sleeplock.h"
#include "file.h"

// static int loadseg(pde_t *, uint64, struct inode *, uint, uint);

// map ELF permissions to PTE permission bits.
int flags2perm(int flags)
{
  int perm = 0;
  if (flags & 0x1)
    perm = PTE_X;
  if (flags & 0x2)
    perm |= PTE_W;
  return perm;
}

//
// the implementation of the exec() system call
//
int kexec(char *path, char **argv)
{
  char *s, *last;
  int i, off;
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
  struct elfhdr elf;
  struct inode *ip;
  struct proghdr ph;
  pagetable_t pagetable = 0, oldpagetable;
  struct proc *p = myproc(); // this is the access to the process information

  // ############## LLM Generated Code Begins ##############
  //  DEMAND PAGING: Variables for detailed logging
  uint64 text_start = 0, text_end = 0;
  uint64 data_start = 0, data_end = 0;
  uint64 heap_start = 0, stack_top = 0;
  // ############## LLM Generated Code Ends ################

  begin_op();

  // Open the executable file.
  if ((ip = namei(path)) == 0)
  {
    end_op();
    return -1;
  }
  ilock(ip);

  // Read the ELF header.
  if (readi(ip, 0, (uint64)&elf, 0, sizeof(elf)) != sizeof(elf))
    goto bad;

  // Is this really an ELF file?
  if (elf.magic != ELF_MAGIC)
    goto bad;

  if ((pagetable = proc_pagetable(p)) == 0)
    goto bad;

  p->num_proghdrs = 0;

  // Load program into memory. MODIFIED THIS FOR DEMAND PAGING
  for (i = 0, off = elf.phoff; i < elf.phnum; i++, off += sizeof(ph))
  {
    if (readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
      goto bad;

    if (ph.type != ELF_PROG_LOAD)
      continue;
    if (ph.memsz < ph.filesz)
      goto bad;
    if (ph.vaddr + ph.memsz < ph.vaddr)
      goto bad;
    if (ph.vaddr % PGSIZE != 0)
      goto bad;
    // if((sz1 = uvmalloc(pagetable, sz, ph.vaddr + ph.memsz, flags2perm(ph.flags))) == 0) // This allocates the page in physical memory and maps it to the respective virtual addr space

    //   goto bad;

    // sz = sz1;

    // if(loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0) // this will copy the necessary information

    //   goto bad;

    // --- THIS IS THE NEW LOGIC YOU NEED TO ADD ---
    // If this is a loadable segment, save its header for the page fault handler.
    if (ph.type == ELF_PROG_LOAD)
    {
      if (p->num_proghdrs >= 128)
      { // Safety check against too many segments
        goto bad;
      }
      p->proghdrs[p->num_proghdrs].align = ph.align;
      p->proghdrs[p->num_proghdrs].vaddr = ph.vaddr;
      p->proghdrs[p->num_proghdrs].memsz = ph.memsz;
      p->proghdrs[p->num_proghdrs].filesz = ph.filesz;
      p->proghdrs[p->num_proghdrs].off = ph.off;
      p->proghdrs[p->num_proghdrs].flags = ph.flags;
      p->proghdrs[p->num_proghdrs].type = ph.type;
      p->proghdrs[p->num_proghdrs].paddr = ph.paddr;
      p->perms[p->num_proghdrs] = flags2perm(ph.flags);
      p->next_fifo_seq = 0; // initialize FIFO sequence number
      p->num_proghdrs++;
    }
    // --- END OF NEW LOGIC ---

    //
    // ############## LLM Generated Code Begins ##############
    //  DEMAND PAGING: Track segment boundaries for logging
    if (ph.flags & ELF_PROG_FLAG_EXEC)
    { // Text segment
      if (text_start == 0)
        text_start = ph.vaddr;
      text_end = ph.vaddr + ph.memsz;
    }
    else
    { // Data segment (assume anything not executable is data/bss)
      if (data_start == 0)
        data_start = ph.vaddr;
      data_end = ph.vaddr + ph.memsz;
    }
    // ############## LLM Generated Code Ends ################

    // INSTEAD, just update the size DEMAND PAGING
    if (ph.vaddr + ph.memsz > sz) // this allocates the total size of the program to allow it to increase to the necessary size and let a handler take care of the rest
      sz = ph.vaddr + ph.memsz;
  }

  // DEMAND PAGING
  p->exe_inode = idup(ip); // store the metadata for future usage

  iunlockput(ip);
  end_op();
  ip = 0;

  p = myproc();
  uint64 oldsz = p->sz;

  // Allocate some pages at the next page boundary.
  // Make the first inaccessible as a stack guard.
  // Use the rest as the user stack.
  sz = PGROUNDUP(sz);
  uint64 sz1;
  if ((sz1 = uvmalloc(pagetable, sz, sz + (USERSTACK + 1) * PGSIZE, PTE_W)) == 0)
    goto bad;
  sz = sz1;
  uvmclear(pagetable, sz - (USERSTACK + 1) * PGSIZE);
  sp = sz;
  stackbase = sp - USERSTACK * PGSIZE;

  // Copy argument strings into new stack, remember their
  // addresses in ustack[].
  for (argc = 0; argv[argc]; argc++)
  {
    if (argc >= MAXARG)
      goto bad;
    sp -= strlen(argv[argc]) + 1;
    sp -= sp % 16; // riscv sp must be 16-byte aligned
    if (sp < stackbase)
      goto bad;
    if (copyout(pagetable, sp, argv[argc], strlen(argv[argc]) + 1) < 0)
      goto bad;
    ustack[argc] = sp;
  }
  ustack[argc] = 0;

  // push a copy of ustack[], the array of argv[] pointers.
  sp -= (argc + 1) * sizeof(uint64);
  sp -= sp % 16;
  if (sp < stackbase)
    goto bad;
  if (copyout(pagetable, sp, (char *)ustack, (argc + 1) * sizeof(uint64)) < 0)
    goto bad;

  // a0 and a1 contain arguments to user main(argc, argv)
  // argc is returned via the system call return
  // value, which goes in a0.
  p->trapframe->a1 = sp;

  // Save program name for debugging.
  for (last = s = path; *s; s++)
    if (*s == '/')
      last = s + 1;
  safestrcpy(p->name, last, sizeof(p->name));

  // ############## LLM Generated Code Begins ##############
  //  printing out the log statement DEMAND PAGING
  heap_start = PGROUNDUP(data_end > text_end ? data_end : text_end);
  stack_top = sz;
  printf("[pid %d] INIT-LAZYMAP text=[0x%lx,0x%lx) data=[0x%lx,0x%lx) heap_start=0x%lx stack_top=0x%lx\n",
         p->pid, text_start, text_end, data_start, data_end, heap_start, stack_top);
  // ############## LLM Generated Code Ends ################

  // Commit to the user image.
  oldpagetable = p->pagetable;
  p->pagetable = pagetable;
  p->sz = sz;
  p->trapframe->epc = elf.entry; // initial program counter = ulib.c:start()
  p->trapframe->sp = sp;         // initial stack pointer
  proc_freepagetable(oldpagetable, oldsz);

  // Reset resident set tracking on new image
  acquire(&p->res_lock);
  p->num_resident_pages = 0;
  p->next_fifo_seq = 0;
  release(&p->res_lock);

  // Initialize per-process swap state and create swap file
  // Name: /pgswpNNNNN where NNNNN is pid zero-padded
  safestrcpy(p->swapname, "/pgswp00000", sizeof(p->swapname));
  int pid = p->pid;
  // overwrite the last five zeros (indices 6..10), keep the trailing NUL at index 11
  for (int i = 0; i < 5; i++)
  {
    int digit = pid % 10;
    p->swapname[10 - i] = '0' + digit;
    pid /= 10;
  }

  begin_op();
  // Try to open existing swap inode
  struct inode *sip = namei(p->swapname);
  if (sip)
  {
    p->swap_inode = idup(sip);
    iunlockput(sip);
  }
  else
  {
    // Manually create file /pgswpXXXXX
    char name[DIRSIZ];
    struct inode *dp = nameiparent(p->swapname, name);
    if (dp)
    {
      ilock(dp);
      uint off = 0;
      struct inode *exist = dirlookup(dp, name, &off);
      if (exist)
      {
        // Someone created concurrently; use it
        iunlockput(dp);
        ilock(exist);
        p->swap_inode = idup(exist);
        iunlockput(exist);
      }
      else
      {
        struct inode *newip = ialloc(dp->dev, T_FILE);
        if (newip)
        {
          ilock(newip);
          newip->major = 0;
          newip->minor = 0;
          newip->nlink = 1;
          iupdate(newip);
          if (dirlink(dp, name, newip->inum) < 0)
          {
            // fail: drop inode
            newip->nlink = 0;
            iupdate(newip);
            iunlockput(newip);
            p->swap_inode = 0;
          }
          else
          {
            p->swap_inode = idup(newip);
            iunlockput(newip);
          }
        }
        else
        {
          p->swap_inode = 0;
        }
        iunlockput(dp);
      }
    }
    else
    {
      p->swap_inode = 0;
    }
  }
  end_op();

  // Initialize slot table
  for (int i = 0; i < MAX_SWAP_SLOTS; i++)
  {
    p->swap_slots[i].va = 0;
    p->swap_slots[i].used = 0;
  }

  return argc; // this ends up in a0, the first argument to main(argc, argv)

bad:
  if (pagetable)
    proc_freepagetable(pagetable, sz);
  if (ip)
  {
    iunlockput(ip);
    end_op();
  }
  return -1;
}

// Load an ELF program segment into pagetable at virtual address va.
// va must be page-aligned
// and the pages from va to va+sz must already be mapped.
// Returns 0 on success, -1 on failure.
// static int
// loadseg(pagetable_t pagetable, uint64 va, struct inode *ip, uint offset, uint sz)
// {
//   uint i, n;
//   uint64 pa;
//
//   for(i = 0; i < sz; i += PGSIZE){
//     pa = walkaddr(pagetable, va + i);
//     if(pa == 0)
//       panic("loadseg: address should exist");
//     if(sz - i < PGSIZE)
//       n = sz - i;
//     else
//       n = PGSIZE;
//     if(readi(ip, 0, (uint64)pa, offset+i, n) != n)
//       return -1;
//   }
//
//   return 0;
// }
