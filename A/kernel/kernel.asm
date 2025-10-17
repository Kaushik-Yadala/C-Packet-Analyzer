
kernel/kernel:     file format elf64-littleriscv


Disassembly of section .text:

0000000080000000 <_entry>:
_entry:
        # set up a stack for C.
        # stack0 is declared in start.c,
        # with a 4096-byte stack per CPU.
        # sp = stack0 + ((hartid + 1) * 4096)
        la sp, stack0
    80000000:	00008117          	auipc	sp,0x8
    80000004:	a0010113          	addi	sp,sp,-1536 # 80007a00 <stack0>
        li a0, 1024*4
    80000008:	6505                	lui	a0,0x1
        csrr a1, mhartid
    8000000a:	f14025f3          	csrr	a1,mhartid
        addi a1, a1, 1
    8000000e:	0585                	addi	a1,a1,1
        mul a0, a0, a1
    80000010:	02b50533          	mul	a0,a0,a1
        add sp, sp, a0
    80000014:	912a                	add	sp,sp,a0
        # jump to start() in start.c
        call start
    80000016:	04e000ef          	jal	80000064 <start>

000000008000001a <spin>:
spin:
        j spin
    8000001a:	a001                	j	8000001a <spin>

000000008000001c <timerinit>:
}

// ask each hart to generate timer interrupts.
void
timerinit()
{
    8000001c:	1141                	addi	sp,sp,-16
    8000001e:	e406                	sd	ra,8(sp)
    80000020:	e022                	sd	s0,0(sp)
    80000022:	0800                	addi	s0,sp,16
#define MIE_STIE (1L << 5)  // supervisor timer
static inline uint64
r_mie()
{
  uint64 x;
  asm volatile("csrr %0, mie" : "=r" (x) );
    80000024:	304027f3          	csrr	a5,mie
  // enable supervisor-mode timer interrupts.
  w_mie(r_mie() | MIE_STIE);
    80000028:	0207e793          	ori	a5,a5,32
}

static inline void 
w_mie(uint64 x)
{
  asm volatile("csrw mie, %0" : : "r" (x));
    8000002c:	30479073          	csrw	mie,a5
static inline uint64
r_menvcfg()
{
  uint64 x;
  // asm volatile("csrr %0, menvcfg" : "=r" (x) );
  asm volatile("csrr %0, 0x30a" : "=r" (x) );
    80000030:	30a027f3          	csrr	a5,0x30a
  
  // enable the sstc extension (i.e. stimecmp).
  w_menvcfg(r_menvcfg() | (1L << 63)); 
    80000034:	577d                	li	a4,-1
    80000036:	177e                	slli	a4,a4,0x3f
    80000038:	8fd9                	or	a5,a5,a4

static inline void 
w_menvcfg(uint64 x)
{
  // asm volatile("csrw menvcfg, %0" : : "r" (x));
  asm volatile("csrw 0x30a, %0" : : "r" (x));
    8000003a:	30a79073          	csrw	0x30a,a5

static inline uint64
r_mcounteren()
{
  uint64 x;
  asm volatile("csrr %0, mcounteren" : "=r" (x) );
    8000003e:	306027f3          	csrr	a5,mcounteren
  
  // allow supervisor to use stimecmp and time.
  w_mcounteren(r_mcounteren() | 2);
    80000042:	0027e793          	ori	a5,a5,2
  asm volatile("csrw mcounteren, %0" : : "r" (x));
    80000046:	30679073          	csrw	mcounteren,a5
// machine-mode cycle counter
static inline uint64
r_time()
{
  uint64 x;
  asm volatile("csrr %0, time" : "=r" (x) );
    8000004a:	c01027f3          	rdtime	a5
  
  // ask for the very first timer interrupt.
  w_stimecmp(r_time() + 1000000);
    8000004e:	000f4737          	lui	a4,0xf4
    80000052:	24070713          	addi	a4,a4,576 # f4240 <_entry-0x7ff0bdc0>
    80000056:	97ba                	add	a5,a5,a4
  asm volatile("csrw 0x14d, %0" : : "r" (x));
    80000058:	14d79073          	csrw	stimecmp,a5
}
    8000005c:	60a2                	ld	ra,8(sp)
    8000005e:	6402                	ld	s0,0(sp)
    80000060:	0141                	addi	sp,sp,16
    80000062:	8082                	ret

0000000080000064 <start>:
{
    80000064:	1141                	addi	sp,sp,-16
    80000066:	e406                	sd	ra,8(sp)
    80000068:	e022                	sd	s0,0(sp)
    8000006a:	0800                	addi	s0,sp,16
  asm volatile("csrr %0, mstatus" : "=r" (x) );
    8000006c:	300027f3          	csrr	a5,mstatus
  x &= ~MSTATUS_MPP_MASK;
    80000070:	7779                	lui	a4,0xffffe
    80000072:	7ff70713          	addi	a4,a4,2047 # ffffffffffffe7ff <end+0xffffffff7ffcf4f7>
    80000076:	8ff9                	and	a5,a5,a4
  x |= MSTATUS_MPP_S;
    80000078:	6705                	lui	a4,0x1
    8000007a:	80070713          	addi	a4,a4,-2048 # 800 <_entry-0x7ffff800>
    8000007e:	8fd9                	or	a5,a5,a4
  asm volatile("csrw mstatus, %0" : : "r" (x));
    80000080:	30079073          	csrw	mstatus,a5
  asm volatile("csrw mepc, %0" : : "r" (x));
    80000084:	00001797          	auipc	a5,0x1
    80000088:	e2a78793          	addi	a5,a5,-470 # 80000eae <main>
    8000008c:	34179073          	csrw	mepc,a5
  asm volatile("csrw satp, %0" : : "r" (x));
    80000090:	4781                	li	a5,0
    80000092:	18079073          	csrw	satp,a5
  asm volatile("csrw medeleg, %0" : : "r" (x));
    80000096:	67c1                	lui	a5,0x10
    80000098:	17fd                	addi	a5,a5,-1 # ffff <_entry-0x7fff0001>
    8000009a:	30279073          	csrw	medeleg,a5
  asm volatile("csrw mideleg, %0" : : "r" (x));
    8000009e:	30379073          	csrw	mideleg,a5
  asm volatile("csrr %0, sie" : "=r" (x) );
    800000a2:	104027f3          	csrr	a5,sie
  w_sie(r_sie() | SIE_SEIE | SIE_STIE);
    800000a6:	2207e793          	ori	a5,a5,544
  asm volatile("csrw sie, %0" : : "r" (x));
    800000aa:	10479073          	csrw	sie,a5
  asm volatile("csrw pmpaddr0, %0" : : "r" (x));
    800000ae:	57fd                	li	a5,-1
    800000b0:	83a9                	srli	a5,a5,0xa
    800000b2:	3b079073          	csrw	pmpaddr0,a5
  asm volatile("csrw pmpcfg0, %0" : : "r" (x));
    800000b6:	47bd                	li	a5,15
    800000b8:	3a079073          	csrw	pmpcfg0,a5
  timerinit();
    800000bc:	f61ff0ef          	jal	8000001c <timerinit>
  asm volatile("csrr %0, mhartid" : "=r" (x) );
    800000c0:	f14027f3          	csrr	a5,mhartid
  w_tp(id);
    800000c4:	2781                	sext.w	a5,a5
}

static inline void 
w_tp(uint64 x)
{
  asm volatile("mv tp, %0" : : "r" (x));
    800000c6:	823e                	mv	tp,a5
  asm volatile("mret");
    800000c8:	30200073          	mret
}
    800000cc:	60a2                	ld	ra,8(sp)
    800000ce:	6402                	ld	s0,0(sp)
    800000d0:	0141                	addi	sp,sp,16
    800000d2:	8082                	ret

00000000800000d4 <consolewrite>:
//
// user write()s to the console go here.
//
int
consolewrite(int user_src, uint64 src, int n)
{
    800000d4:	7119                	addi	sp,sp,-128
    800000d6:	fc86                	sd	ra,120(sp)
    800000d8:	f8a2                	sd	s0,112(sp)
    800000da:	f4a6                	sd	s1,104(sp)
    800000dc:	0100                	addi	s0,sp,128
  char buf[32];
  int i = 0;

  while(i < n){
    800000de:	06c05b63          	blez	a2,80000154 <consolewrite+0x80>
    800000e2:	f0ca                	sd	s2,96(sp)
    800000e4:	ecce                	sd	s3,88(sp)
    800000e6:	e8d2                	sd	s4,80(sp)
    800000e8:	e4d6                	sd	s5,72(sp)
    800000ea:	e0da                	sd	s6,64(sp)
    800000ec:	fc5e                	sd	s7,56(sp)
    800000ee:	f862                	sd	s8,48(sp)
    800000f0:	f466                	sd	s9,40(sp)
    800000f2:	f06a                	sd	s10,32(sp)
    800000f4:	8b2a                	mv	s6,a0
    800000f6:	8bae                	mv	s7,a1
    800000f8:	8a32                	mv	s4,a2
  int i = 0;
    800000fa:	4481                	li	s1,0
    int nn = sizeof(buf);
    if(nn > n - i)
    800000fc:	02000c93          	li	s9,32
    80000100:	02000d13          	li	s10,32
      nn = n - i;
    if(either_copyin(buf, user_src, src+i, nn) == -1)
    80000104:	f8040a93          	addi	s5,s0,-128
    80000108:	5c7d                	li	s8,-1
    8000010a:	a025                	j	80000132 <consolewrite+0x5e>
    if(nn > n - i)
    8000010c:	0009099b          	sext.w	s3,s2
    if(either_copyin(buf, user_src, src+i, nn) == -1)
    80000110:	86ce                	mv	a3,s3
    80000112:	01748633          	add	a2,s1,s7
    80000116:	85da                	mv	a1,s6
    80000118:	8556                	mv	a0,s5
    8000011a:	3bc020ef          	jal	800024d6 <either_copyin>
    8000011e:	03850d63          	beq	a0,s8,80000158 <consolewrite+0x84>
      break;
    uartwrite(buf, nn);
    80000122:	85ce                	mv	a1,s3
    80000124:	8556                	mv	a0,s5
    80000126:	7b4000ef          	jal	800008da <uartwrite>
    i += nn;
    8000012a:	009904bb          	addw	s1,s2,s1
  while(i < n){
    8000012e:	0144d963          	bge	s1,s4,80000140 <consolewrite+0x6c>
    if(nn > n - i)
    80000132:	409a07bb          	subw	a5,s4,s1
    80000136:	893e                	mv	s2,a5
    80000138:	fcfcdae3          	bge	s9,a5,8000010c <consolewrite+0x38>
    8000013c:	896a                	mv	s2,s10
    8000013e:	b7f9                	j	8000010c <consolewrite+0x38>
    80000140:	7906                	ld	s2,96(sp)
    80000142:	69e6                	ld	s3,88(sp)
    80000144:	6a46                	ld	s4,80(sp)
    80000146:	6aa6                	ld	s5,72(sp)
    80000148:	6b06                	ld	s6,64(sp)
    8000014a:	7be2                	ld	s7,56(sp)
    8000014c:	7c42                	ld	s8,48(sp)
    8000014e:	7ca2                	ld	s9,40(sp)
    80000150:	7d02                	ld	s10,32(sp)
    80000152:	a821                	j	8000016a <consolewrite+0x96>
  int i = 0;
    80000154:	4481                	li	s1,0
    80000156:	a811                	j	8000016a <consolewrite+0x96>
    80000158:	7906                	ld	s2,96(sp)
    8000015a:	69e6                	ld	s3,88(sp)
    8000015c:	6a46                	ld	s4,80(sp)
    8000015e:	6aa6                	ld	s5,72(sp)
    80000160:	6b06                	ld	s6,64(sp)
    80000162:	7be2                	ld	s7,56(sp)
    80000164:	7c42                	ld	s8,48(sp)
    80000166:	7ca2                	ld	s9,40(sp)
    80000168:	7d02                	ld	s10,32(sp)
  }

  return i;
}
    8000016a:	8526                	mv	a0,s1
    8000016c:	70e6                	ld	ra,120(sp)
    8000016e:	7446                	ld	s0,112(sp)
    80000170:	74a6                	ld	s1,104(sp)
    80000172:	6109                	addi	sp,sp,128
    80000174:	8082                	ret

0000000080000176 <consoleread>:
// user_dist indicates whether dst is a user
// or kernel address.
//
int
consoleread(int user_dst, uint64 dst, int n)
{
    80000176:	711d                	addi	sp,sp,-96
    80000178:	ec86                	sd	ra,88(sp)
    8000017a:	e8a2                	sd	s0,80(sp)
    8000017c:	e4a6                	sd	s1,72(sp)
    8000017e:	e0ca                	sd	s2,64(sp)
    80000180:	fc4e                	sd	s3,56(sp)
    80000182:	f852                	sd	s4,48(sp)
    80000184:	f05a                	sd	s6,32(sp)
    80000186:	ec5e                	sd	s7,24(sp)
    80000188:	1080                	addi	s0,sp,96
    8000018a:	8b2a                	mv	s6,a0
    8000018c:	8a2e                	mv	s4,a1
    8000018e:	89b2                	mv	s3,a2
  uint target;
  int c;
  char cbuf;

  target = n;
    80000190:	8bb2                	mv	s7,a2
  acquire(&cons.lock);
    80000192:	00010517          	auipc	a0,0x10
    80000196:	86e50513          	addi	a0,a0,-1938 # 8000fa00 <cons>
    8000019a:	28f000ef          	jal	80000c28 <acquire>
  while(n > 0){
    // wait until interrupt handler has put some
    // input into cons.buffer.
    while(cons.r == cons.w){
    8000019e:	00010497          	auipc	s1,0x10
    800001a2:	86248493          	addi	s1,s1,-1950 # 8000fa00 <cons>
      if(killed(myproc())){
        release(&cons.lock);
        return -1;
      }
      sleep(&cons.r, &cons.lock);
    800001a6:	00010917          	auipc	s2,0x10
    800001aa:	8f290913          	addi	s2,s2,-1806 # 8000fa98 <cons+0x98>
  while(n > 0){
    800001ae:	0b305b63          	blez	s3,80000264 <consoleread+0xee>
    while(cons.r == cons.w){
    800001b2:	0984a783          	lw	a5,152(s1)
    800001b6:	09c4a703          	lw	a4,156(s1)
    800001ba:	0af71063          	bne	a4,a5,8000025a <consoleread+0xe4>
      if(killed(myproc())){
    800001be:	177010ef          	jal	80001b34 <myproc>
    800001c2:	1ac020ef          	jal	8000236e <killed>
    800001c6:	e12d                	bnez	a0,80000228 <consoleread+0xb2>
      sleep(&cons.r, &cons.lock);
    800001c8:	85a6                	mv	a1,s1
    800001ca:	854a                	mv	a0,s2
    800001cc:	767010ef          	jal	80002132 <sleep>
    while(cons.r == cons.w){
    800001d0:	0984a783          	lw	a5,152(s1)
    800001d4:	09c4a703          	lw	a4,156(s1)
    800001d8:	fef703e3          	beq	a4,a5,800001be <consoleread+0x48>
    800001dc:	f456                	sd	s5,40(sp)
    }

    c = cons.buf[cons.r++ % INPUT_BUF_SIZE];
    800001de:	00010717          	auipc	a4,0x10
    800001e2:	82270713          	addi	a4,a4,-2014 # 8000fa00 <cons>
    800001e6:	0017869b          	addiw	a3,a5,1
    800001ea:	08d72c23          	sw	a3,152(a4)
    800001ee:	07f7f693          	andi	a3,a5,127
    800001f2:	9736                	add	a4,a4,a3
    800001f4:	01874703          	lbu	a4,24(a4)
    800001f8:	00070a9b          	sext.w	s5,a4

    if(c == C('D')){  // end-of-file
    800001fc:	4691                	li	a3,4
    800001fe:	04da8663          	beq	s5,a3,8000024a <consoleread+0xd4>
      }
      break;
    }

    // copy the input byte to the user-space buffer.
    cbuf = c;
    80000202:	fae407a3          	sb	a4,-81(s0)
    if(either_copyout(user_dst, dst, &cbuf, 1) == -1)
    80000206:	4685                	li	a3,1
    80000208:	faf40613          	addi	a2,s0,-81
    8000020c:	85d2                	mv	a1,s4
    8000020e:	855a                	mv	a0,s6
    80000210:	27c020ef          	jal	8000248c <either_copyout>
    80000214:	57fd                	li	a5,-1
    80000216:	04f50663          	beq	a0,a5,80000262 <consoleread+0xec>
      break;

    dst++;
    8000021a:	0a05                	addi	s4,s4,1
    --n;
    8000021c:	39fd                	addiw	s3,s3,-1

    if(c == '\n'){
    8000021e:	47a9                	li	a5,10
    80000220:	04fa8b63          	beq	s5,a5,80000276 <consoleread+0x100>
    80000224:	7aa2                	ld	s5,40(sp)
    80000226:	b761                	j	800001ae <consoleread+0x38>
        release(&cons.lock);
    80000228:	0000f517          	auipc	a0,0xf
    8000022c:	7d850513          	addi	a0,a0,2008 # 8000fa00 <cons>
    80000230:	28d000ef          	jal	80000cbc <release>
        return -1;
    80000234:	557d                	li	a0,-1
    }
  }
  release(&cons.lock);

  return target - n;
}
    80000236:	60e6                	ld	ra,88(sp)
    80000238:	6446                	ld	s0,80(sp)
    8000023a:	64a6                	ld	s1,72(sp)
    8000023c:	6906                	ld	s2,64(sp)
    8000023e:	79e2                	ld	s3,56(sp)
    80000240:	7a42                	ld	s4,48(sp)
    80000242:	7b02                	ld	s6,32(sp)
    80000244:	6be2                	ld	s7,24(sp)
    80000246:	6125                	addi	sp,sp,96
    80000248:	8082                	ret
      if(n < target){
    8000024a:	0179fa63          	bgeu	s3,s7,8000025e <consoleread+0xe8>
        cons.r--;
    8000024e:	00010717          	auipc	a4,0x10
    80000252:	84f72523          	sw	a5,-1974(a4) # 8000fa98 <cons+0x98>
    80000256:	7aa2                	ld	s5,40(sp)
    80000258:	a031                	j	80000264 <consoleread+0xee>
    8000025a:	f456                	sd	s5,40(sp)
    8000025c:	b749                	j	800001de <consoleread+0x68>
    8000025e:	7aa2                	ld	s5,40(sp)
    80000260:	a011                	j	80000264 <consoleread+0xee>
    80000262:	7aa2                	ld	s5,40(sp)
  release(&cons.lock);
    80000264:	0000f517          	auipc	a0,0xf
    80000268:	79c50513          	addi	a0,a0,1948 # 8000fa00 <cons>
    8000026c:	251000ef          	jal	80000cbc <release>
  return target - n;
    80000270:	413b853b          	subw	a0,s7,s3
    80000274:	b7c9                	j	80000236 <consoleread+0xc0>
    80000276:	7aa2                	ld	s5,40(sp)
    80000278:	b7f5                	j	80000264 <consoleread+0xee>

000000008000027a <consputc>:
{
    8000027a:	1141                	addi	sp,sp,-16
    8000027c:	e406                	sd	ra,8(sp)
    8000027e:	e022                	sd	s0,0(sp)
    80000280:	0800                	addi	s0,sp,16
  if(c == BACKSPACE){
    80000282:	10000793          	li	a5,256
    80000286:	00f50863          	beq	a0,a5,80000296 <consputc+0x1c>
    uartputc_sync(c);
    8000028a:	6e4000ef          	jal	8000096e <uartputc_sync>
}
    8000028e:	60a2                	ld	ra,8(sp)
    80000290:	6402                	ld	s0,0(sp)
    80000292:	0141                	addi	sp,sp,16
    80000294:	8082                	ret
    uartputc_sync('\b'); uartputc_sync(' '); uartputc_sync('\b');
    80000296:	4521                	li	a0,8
    80000298:	6d6000ef          	jal	8000096e <uartputc_sync>
    8000029c:	02000513          	li	a0,32
    800002a0:	6ce000ef          	jal	8000096e <uartputc_sync>
    800002a4:	4521                	li	a0,8
    800002a6:	6c8000ef          	jal	8000096e <uartputc_sync>
    800002aa:	b7d5                	j	8000028e <consputc+0x14>

00000000800002ac <consoleintr>:
// do erase/kill processing, append to cons.buf,
// wake up consoleread() if a whole line has arrived.
//
void
consoleintr(int c)
{
    800002ac:	1101                	addi	sp,sp,-32
    800002ae:	ec06                	sd	ra,24(sp)
    800002b0:	e822                	sd	s0,16(sp)
    800002b2:	e426                	sd	s1,8(sp)
    800002b4:	1000                	addi	s0,sp,32
    800002b6:	84aa                	mv	s1,a0
  acquire(&cons.lock);
    800002b8:	0000f517          	auipc	a0,0xf
    800002bc:	74850513          	addi	a0,a0,1864 # 8000fa00 <cons>
    800002c0:	169000ef          	jal	80000c28 <acquire>

  switch(c){
    800002c4:	47d5                	li	a5,21
    800002c6:	08f48d63          	beq	s1,a5,80000360 <consoleintr+0xb4>
    800002ca:	0297c563          	blt	a5,s1,800002f4 <consoleintr+0x48>
    800002ce:	47a1                	li	a5,8
    800002d0:	0ef48263          	beq	s1,a5,800003b4 <consoleintr+0x108>
    800002d4:	47c1                	li	a5,16
    800002d6:	10f49363          	bne	s1,a5,800003dc <consoleintr+0x130>
  case C('P'):  // Print process list.
    procdump();
    800002da:	246020ef          	jal	80002520 <procdump>
      }
    }
    break;
  }
  
  release(&cons.lock);
    800002de:	0000f517          	auipc	a0,0xf
    800002e2:	72250513          	addi	a0,a0,1826 # 8000fa00 <cons>
    800002e6:	1d7000ef          	jal	80000cbc <release>
}
    800002ea:	60e2                	ld	ra,24(sp)
    800002ec:	6442                	ld	s0,16(sp)
    800002ee:	64a2                	ld	s1,8(sp)
    800002f0:	6105                	addi	sp,sp,32
    800002f2:	8082                	ret
  switch(c){
    800002f4:	07f00793          	li	a5,127
    800002f8:	0af48e63          	beq	s1,a5,800003b4 <consoleintr+0x108>
    if(c != 0 && cons.e-cons.r < INPUT_BUF_SIZE){
    800002fc:	0000f717          	auipc	a4,0xf
    80000300:	70470713          	addi	a4,a4,1796 # 8000fa00 <cons>
    80000304:	0a072783          	lw	a5,160(a4)
    80000308:	09872703          	lw	a4,152(a4)
    8000030c:	9f99                	subw	a5,a5,a4
    8000030e:	07f00713          	li	a4,127
    80000312:	fcf766e3          	bltu	a4,a5,800002de <consoleintr+0x32>
      c = (c == '\r') ? '\n' : c;
    80000316:	47b5                	li	a5,13
    80000318:	0cf48563          	beq	s1,a5,800003e2 <consoleintr+0x136>
      consputc(c);
    8000031c:	8526                	mv	a0,s1
    8000031e:	f5dff0ef          	jal	8000027a <consputc>
      cons.buf[cons.e++ % INPUT_BUF_SIZE] = c;
    80000322:	0000f717          	auipc	a4,0xf
    80000326:	6de70713          	addi	a4,a4,1758 # 8000fa00 <cons>
    8000032a:	0a072683          	lw	a3,160(a4)
    8000032e:	0016879b          	addiw	a5,a3,1
    80000332:	863e                	mv	a2,a5
    80000334:	0af72023          	sw	a5,160(a4)
    80000338:	07f6f693          	andi	a3,a3,127
    8000033c:	9736                	add	a4,a4,a3
    8000033e:	00970c23          	sb	s1,24(a4)
      if(c == '\n' || c == C('D') || cons.e-cons.r == INPUT_BUF_SIZE){
    80000342:	ff648713          	addi	a4,s1,-10
    80000346:	c371                	beqz	a4,8000040a <consoleintr+0x15e>
    80000348:	14f1                	addi	s1,s1,-4
    8000034a:	c0e1                	beqz	s1,8000040a <consoleintr+0x15e>
    8000034c:	0000f717          	auipc	a4,0xf
    80000350:	74c72703          	lw	a4,1868(a4) # 8000fa98 <cons+0x98>
    80000354:	9f99                	subw	a5,a5,a4
    80000356:	08000713          	li	a4,128
    8000035a:	f8e792e3          	bne	a5,a4,800002de <consoleintr+0x32>
    8000035e:	a075                	j	8000040a <consoleintr+0x15e>
    80000360:	e04a                	sd	s2,0(sp)
    while(cons.e != cons.w &&
    80000362:	0000f717          	auipc	a4,0xf
    80000366:	69e70713          	addi	a4,a4,1694 # 8000fa00 <cons>
    8000036a:	0a072783          	lw	a5,160(a4)
    8000036e:	09c72703          	lw	a4,156(a4)
          cons.buf[(cons.e-1) % INPUT_BUF_SIZE] != '\n'){
    80000372:	0000f497          	auipc	s1,0xf
    80000376:	68e48493          	addi	s1,s1,1678 # 8000fa00 <cons>
    while(cons.e != cons.w &&
    8000037a:	4929                	li	s2,10
    8000037c:	02f70863          	beq	a4,a5,800003ac <consoleintr+0x100>
          cons.buf[(cons.e-1) % INPUT_BUF_SIZE] != '\n'){
    80000380:	37fd                	addiw	a5,a5,-1
    80000382:	07f7f713          	andi	a4,a5,127
    80000386:	9726                	add	a4,a4,s1
    while(cons.e != cons.w &&
    80000388:	01874703          	lbu	a4,24(a4)
    8000038c:	03270263          	beq	a4,s2,800003b0 <consoleintr+0x104>
      cons.e--;
    80000390:	0af4a023          	sw	a5,160(s1)
      consputc(BACKSPACE);
    80000394:	10000513          	li	a0,256
    80000398:	ee3ff0ef          	jal	8000027a <consputc>
    while(cons.e != cons.w &&
    8000039c:	0a04a783          	lw	a5,160(s1)
    800003a0:	09c4a703          	lw	a4,156(s1)
    800003a4:	fcf71ee3          	bne	a4,a5,80000380 <consoleintr+0xd4>
    800003a8:	6902                	ld	s2,0(sp)
    800003aa:	bf15                	j	800002de <consoleintr+0x32>
    800003ac:	6902                	ld	s2,0(sp)
    800003ae:	bf05                	j	800002de <consoleintr+0x32>
    800003b0:	6902                	ld	s2,0(sp)
    800003b2:	b735                	j	800002de <consoleintr+0x32>
    if(cons.e != cons.w){
    800003b4:	0000f717          	auipc	a4,0xf
    800003b8:	64c70713          	addi	a4,a4,1612 # 8000fa00 <cons>
    800003bc:	0a072783          	lw	a5,160(a4)
    800003c0:	09c72703          	lw	a4,156(a4)
    800003c4:	f0f70de3          	beq	a4,a5,800002de <consoleintr+0x32>
      cons.e--;
    800003c8:	37fd                	addiw	a5,a5,-1
    800003ca:	0000f717          	auipc	a4,0xf
    800003ce:	6cf72b23          	sw	a5,1750(a4) # 8000faa0 <cons+0xa0>
      consputc(BACKSPACE);
    800003d2:	10000513          	li	a0,256
    800003d6:	ea5ff0ef          	jal	8000027a <consputc>
    800003da:	b711                	j	800002de <consoleintr+0x32>
    if(c != 0 && cons.e-cons.r < INPUT_BUF_SIZE){
    800003dc:	f00481e3          	beqz	s1,800002de <consoleintr+0x32>
    800003e0:	bf31                	j	800002fc <consoleintr+0x50>
      consputc(c);
    800003e2:	4529                	li	a0,10
    800003e4:	e97ff0ef          	jal	8000027a <consputc>
      cons.buf[cons.e++ % INPUT_BUF_SIZE] = c;
    800003e8:	0000f797          	auipc	a5,0xf
    800003ec:	61878793          	addi	a5,a5,1560 # 8000fa00 <cons>
    800003f0:	0a07a703          	lw	a4,160(a5)
    800003f4:	0017069b          	addiw	a3,a4,1
    800003f8:	8636                	mv	a2,a3
    800003fa:	0ad7a023          	sw	a3,160(a5)
    800003fe:	07f77713          	andi	a4,a4,127
    80000402:	97ba                	add	a5,a5,a4
    80000404:	4729                	li	a4,10
    80000406:	00e78c23          	sb	a4,24(a5)
        cons.w = cons.e;
    8000040a:	0000f797          	auipc	a5,0xf
    8000040e:	68c7a923          	sw	a2,1682(a5) # 8000fa9c <cons+0x9c>
        wakeup(&cons.r);
    80000412:	0000f517          	auipc	a0,0xf
    80000416:	68650513          	addi	a0,a0,1670 # 8000fa98 <cons+0x98>
    8000041a:	565010ef          	jal	8000217e <wakeup>
    8000041e:	b5c1                	j	800002de <consoleintr+0x32>

0000000080000420 <consoleinit>:

void
consoleinit(void)
{
    80000420:	1141                	addi	sp,sp,-16
    80000422:	e406                	sd	ra,8(sp)
    80000424:	e022                	sd	s0,0(sp)
    80000426:	0800                	addi	s0,sp,16
  initlock(&cons.lock, "cons");
    80000428:	00007597          	auipc	a1,0x7
    8000042c:	bd858593          	addi	a1,a1,-1064 # 80007000 <etext>
    80000430:	0000f517          	auipc	a0,0xf
    80000434:	5d050513          	addi	a0,a0,1488 # 8000fa00 <cons>
    80000438:	766000ef          	jal	80000b9e <initlock>

  uartinit();
    8000043c:	448000ef          	jal	80000884 <uartinit>

  // connect read and write system calls
  // to consoleread and consolewrite.
  devsw[CONSOLE].read = consoleread;
    80000440:	0002e797          	auipc	a5,0x2e
    80000444:	d3078793          	addi	a5,a5,-720 # 8002e170 <devsw>
    80000448:	00000717          	auipc	a4,0x0
    8000044c:	d2e70713          	addi	a4,a4,-722 # 80000176 <consoleread>
    80000450:	eb98                	sd	a4,16(a5)
  devsw[CONSOLE].write = consolewrite;
    80000452:	00000717          	auipc	a4,0x0
    80000456:	c8270713          	addi	a4,a4,-894 # 800000d4 <consolewrite>
    8000045a:	ef98                	sd	a4,24(a5)
}
    8000045c:	60a2                	ld	ra,8(sp)
    8000045e:	6402                	ld	s0,0(sp)
    80000460:	0141                	addi	sp,sp,16
    80000462:	8082                	ret

0000000080000464 <printint>:

static char digits[] = "0123456789abcdef";

static void
printint(long long xx, int base, int sign)
{
    80000464:	7139                	addi	sp,sp,-64
    80000466:	fc06                	sd	ra,56(sp)
    80000468:	f822                	sd	s0,48(sp)
    8000046a:	f04a                	sd	s2,32(sp)
    8000046c:	0080                	addi	s0,sp,64
  char buf[20];
  int i;
  unsigned long long x;

  if(sign && (sign = (xx < 0)))
    8000046e:	c219                	beqz	a2,80000474 <printint+0x10>
    80000470:	08054163          	bltz	a0,800004f2 <printint+0x8e>
    x = -xx;
  else
    x = xx;
    80000474:	4301                	li	t1,0

  i = 0;
    80000476:	fc840913          	addi	s2,s0,-56
    x = xx;
    8000047a:	86ca                	mv	a3,s2
  i = 0;
    8000047c:	4701                	li	a4,0
  do {
    buf[i++] = digits[x % base];
    8000047e:	00007817          	auipc	a6,0x7
    80000482:	42a80813          	addi	a6,a6,1066 # 800078a8 <digits>
    80000486:	88ba                	mv	a7,a4
    80000488:	0017061b          	addiw	a2,a4,1
    8000048c:	8732                	mv	a4,a2
    8000048e:	02b577b3          	remu	a5,a0,a1
    80000492:	97c2                	add	a5,a5,a6
    80000494:	0007c783          	lbu	a5,0(a5)
    80000498:	00f68023          	sb	a5,0(a3)
  } while((x /= base) != 0);
    8000049c:	87aa                	mv	a5,a0
    8000049e:	02b55533          	divu	a0,a0,a1
    800004a2:	0685                	addi	a3,a3,1
    800004a4:	feb7f1e3          	bgeu	a5,a1,80000486 <printint+0x22>

  if(sign)
    800004a8:	00030c63          	beqz	t1,800004c0 <printint+0x5c>
    buf[i++] = '-';
    800004ac:	fe060793          	addi	a5,a2,-32
    800004b0:	00878633          	add	a2,a5,s0
    800004b4:	02d00793          	li	a5,45
    800004b8:	fef60423          	sb	a5,-24(a2)
    800004bc:	0028871b          	addiw	a4,a7,2

  while(--i >= 0)
    800004c0:	02e05463          	blez	a4,800004e8 <printint+0x84>
    800004c4:	f426                	sd	s1,40(sp)
    800004c6:	377d                	addiw	a4,a4,-1
    800004c8:	00e904b3          	add	s1,s2,a4
    800004cc:	197d                	addi	s2,s2,-1
    800004ce:	993a                	add	s2,s2,a4
    800004d0:	1702                	slli	a4,a4,0x20
    800004d2:	9301                	srli	a4,a4,0x20
    800004d4:	40e90933          	sub	s2,s2,a4
    consputc(buf[i]);
    800004d8:	0004c503          	lbu	a0,0(s1)
    800004dc:	d9fff0ef          	jal	8000027a <consputc>
  while(--i >= 0)
    800004e0:	14fd                	addi	s1,s1,-1
    800004e2:	ff249be3          	bne	s1,s2,800004d8 <printint+0x74>
    800004e6:	74a2                	ld	s1,40(sp)
}
    800004e8:	70e2                	ld	ra,56(sp)
    800004ea:	7442                	ld	s0,48(sp)
    800004ec:	7902                	ld	s2,32(sp)
    800004ee:	6121                	addi	sp,sp,64
    800004f0:	8082                	ret
    x = -xx;
    800004f2:	40a00533          	neg	a0,a0
  if(sign && (sign = (xx < 0)))
    800004f6:	4305                	li	t1,1
    x = -xx;
    800004f8:	bfbd                	j	80000476 <printint+0x12>

00000000800004fa <printf>:
}

// Print to the console.
int
printf(char *fmt, ...)
{
    800004fa:	7131                	addi	sp,sp,-192
    800004fc:	fc86                	sd	ra,120(sp)
    800004fe:	f8a2                	sd	s0,112(sp)
    80000500:	f0ca                	sd	s2,96(sp)
    80000502:	0100                	addi	s0,sp,128
    80000504:	892a                	mv	s2,a0
    80000506:	e40c                	sd	a1,8(s0)
    80000508:	e810                	sd	a2,16(s0)
    8000050a:	ec14                	sd	a3,24(s0)
    8000050c:	f018                	sd	a4,32(s0)
    8000050e:	f41c                	sd	a5,40(s0)
    80000510:	03043823          	sd	a6,48(s0)
    80000514:	03143c23          	sd	a7,56(s0)
  va_list ap;
  int i, cx, c0, c1, c2;
  char *s;

  if(panicking == 0)
    80000518:	00007797          	auipc	a5,0x7
    8000051c:	4bc7a783          	lw	a5,1212(a5) # 800079d4 <panicking>
    80000520:	cf9d                	beqz	a5,8000055e <printf+0x64>
    acquire(&pr.lock);

  va_start(ap, fmt);
    80000522:	00840793          	addi	a5,s0,8
    80000526:	f8f43423          	sd	a5,-120(s0)
  for(i = 0; (cx = fmt[i] & 0xff) != 0; i++){
    8000052a:	00094503          	lbu	a0,0(s2)
    8000052e:	22050663          	beqz	a0,8000075a <printf+0x260>
    80000532:	f4a6                	sd	s1,104(sp)
    80000534:	ecce                	sd	s3,88(sp)
    80000536:	e8d2                	sd	s4,80(sp)
    80000538:	e4d6                	sd	s5,72(sp)
    8000053a:	e0da                	sd	s6,64(sp)
    8000053c:	fc5e                	sd	s7,56(sp)
    8000053e:	f862                	sd	s8,48(sp)
    80000540:	f06a                	sd	s10,32(sp)
    80000542:	ec6e                	sd	s11,24(sp)
    80000544:	4a01                	li	s4,0
    if(cx != '%'){
    80000546:	02500993          	li	s3,37
      printint(va_arg(ap, uint64), 10, 1);
      i += 1;
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
      printint(va_arg(ap, uint64), 10, 1);
      i += 2;
    } else if(c0 == 'u'){
    8000054a:	07500c13          	li	s8,117
      printint(va_arg(ap, uint64), 10, 0);
      i += 1;
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
      printint(va_arg(ap, uint64), 10, 0);
      i += 2;
    } else if(c0 == 'x'){
    8000054e:	07800d13          	li	s10,120
      printint(va_arg(ap, uint64), 16, 0);
      i += 1;
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
      printint(va_arg(ap, uint64), 16, 0);
      i += 2;
    } else if(c0 == 'p'){
    80000552:	07000d93          	li	s11,112
      printint(va_arg(ap, uint64), 10, 0);
    80000556:	4b29                	li	s6,10
    if(c0 == 'd'){
    80000558:	06400b93          	li	s7,100
    8000055c:	a015                	j	80000580 <printf+0x86>
    acquire(&pr.lock);
    8000055e:	0000f517          	auipc	a0,0xf
    80000562:	54a50513          	addi	a0,a0,1354 # 8000faa8 <pr>
    80000566:	6c2000ef          	jal	80000c28 <acquire>
    8000056a:	bf65                	j	80000522 <printf+0x28>
      consputc(cx);
    8000056c:	d0fff0ef          	jal	8000027a <consputc>
      continue;
    80000570:	84d2                	mv	s1,s4
  for(i = 0; (cx = fmt[i] & 0xff) != 0; i++){
    80000572:	2485                	addiw	s1,s1,1
    80000574:	8a26                	mv	s4,s1
    80000576:	94ca                	add	s1,s1,s2
    80000578:	0004c503          	lbu	a0,0(s1)
    8000057c:	1c050663          	beqz	a0,80000748 <printf+0x24e>
    if(cx != '%'){
    80000580:	ff3516e3          	bne	a0,s3,8000056c <printf+0x72>
    i++;
    80000584:	001a079b          	addiw	a5,s4,1
    80000588:	84be                	mv	s1,a5
    c0 = fmt[i+0] & 0xff;
    8000058a:	00f90733          	add	a4,s2,a5
    8000058e:	00074a83          	lbu	s5,0(a4)
    if(c0) c1 = fmt[i+1] & 0xff;
    80000592:	200a8963          	beqz	s5,800007a4 <printf+0x2aa>
    80000596:	00174683          	lbu	a3,1(a4)
    if(c1) c2 = fmt[i+2] & 0xff;
    8000059a:	1e068c63          	beqz	a3,80000792 <printf+0x298>
    if(c0 == 'd'){
    8000059e:	037a8863          	beq	s5,s7,800005ce <printf+0xd4>
    } else if(c0 == 'l' && c1 == 'd'){
    800005a2:	f94a8713          	addi	a4,s5,-108
    800005a6:	00173713          	seqz	a4,a4
    800005aa:	f9c68613          	addi	a2,a3,-100
    800005ae:	ee05                	bnez	a2,800005e6 <printf+0xec>
    800005b0:	cb1d                	beqz	a4,800005e6 <printf+0xec>
      printint(va_arg(ap, uint64), 10, 1);
    800005b2:	f8843783          	ld	a5,-120(s0)
    800005b6:	00878713          	addi	a4,a5,8
    800005ba:	f8e43423          	sd	a4,-120(s0)
    800005be:	4605                	li	a2,1
    800005c0:	85da                	mv	a1,s6
    800005c2:	6388                	ld	a0,0(a5)
    800005c4:	ea1ff0ef          	jal	80000464 <printint>
      i += 1;
    800005c8:	002a049b          	addiw	s1,s4,2
    800005cc:	b75d                	j	80000572 <printf+0x78>
      printint(va_arg(ap, int), 10, 1);
    800005ce:	f8843783          	ld	a5,-120(s0)
    800005d2:	00878713          	addi	a4,a5,8
    800005d6:	f8e43423          	sd	a4,-120(s0)
    800005da:	4605                	li	a2,1
    800005dc:	85da                	mv	a1,s6
    800005de:	4388                	lw	a0,0(a5)
    800005e0:	e85ff0ef          	jal	80000464 <printint>
    800005e4:	b779                	j	80000572 <printf+0x78>
    if(c1) c2 = fmt[i+2] & 0xff;
    800005e6:	97ca                	add	a5,a5,s2
    800005e8:	8636                	mv	a2,a3
    800005ea:	0027c683          	lbu	a3,2(a5)
    800005ee:	a2c9                	j	800007b0 <printf+0x2b6>
      printint(va_arg(ap, uint64), 10, 1);
    800005f0:	f8843783          	ld	a5,-120(s0)
    800005f4:	00878713          	addi	a4,a5,8
    800005f8:	f8e43423          	sd	a4,-120(s0)
    800005fc:	4605                	li	a2,1
    800005fe:	45a9                	li	a1,10
    80000600:	6388                	ld	a0,0(a5)
    80000602:	e63ff0ef          	jal	80000464 <printint>
      i += 2;
    80000606:	003a049b          	addiw	s1,s4,3
    8000060a:	b7a5                	j	80000572 <printf+0x78>
      printint(va_arg(ap, uint32), 10, 0);
    8000060c:	f8843783          	ld	a5,-120(s0)
    80000610:	00878713          	addi	a4,a5,8
    80000614:	f8e43423          	sd	a4,-120(s0)
    80000618:	4601                	li	a2,0
    8000061a:	85da                	mv	a1,s6
    8000061c:	0007e503          	lwu	a0,0(a5)
    80000620:	e45ff0ef          	jal	80000464 <printint>
    80000624:	b7b9                	j	80000572 <printf+0x78>
      printint(va_arg(ap, uint64), 10, 0);
    80000626:	f8843783          	ld	a5,-120(s0)
    8000062a:	00878713          	addi	a4,a5,8
    8000062e:	f8e43423          	sd	a4,-120(s0)
    80000632:	4601                	li	a2,0
    80000634:	85da                	mv	a1,s6
    80000636:	6388                	ld	a0,0(a5)
    80000638:	e2dff0ef          	jal	80000464 <printint>
      i += 1;
    8000063c:	002a049b          	addiw	s1,s4,2
    80000640:	bf0d                	j	80000572 <printf+0x78>
      printint(va_arg(ap, uint64), 10, 0);
    80000642:	f8843783          	ld	a5,-120(s0)
    80000646:	00878713          	addi	a4,a5,8
    8000064a:	f8e43423          	sd	a4,-120(s0)
    8000064e:	4601                	li	a2,0
    80000650:	45a9                	li	a1,10
    80000652:	6388                	ld	a0,0(a5)
    80000654:	e11ff0ef          	jal	80000464 <printint>
      i += 2;
    80000658:	003a049b          	addiw	s1,s4,3
    8000065c:	bf19                	j	80000572 <printf+0x78>
      printint(va_arg(ap, uint32), 16, 0);
    8000065e:	f8843783          	ld	a5,-120(s0)
    80000662:	00878713          	addi	a4,a5,8
    80000666:	f8e43423          	sd	a4,-120(s0)
    8000066a:	4601                	li	a2,0
    8000066c:	45c1                	li	a1,16
    8000066e:	0007e503          	lwu	a0,0(a5)
    80000672:	df3ff0ef          	jal	80000464 <printint>
    80000676:	bdf5                	j	80000572 <printf+0x78>
      printint(va_arg(ap, uint64), 16, 0);
    80000678:	f8843783          	ld	a5,-120(s0)
    8000067c:	00878713          	addi	a4,a5,8
    80000680:	f8e43423          	sd	a4,-120(s0)
    80000684:	45c1                	li	a1,16
    80000686:	6388                	ld	a0,0(a5)
    80000688:	dddff0ef          	jal	80000464 <printint>
      i += 1;
    8000068c:	002a049b          	addiw	s1,s4,2
    80000690:	b5cd                	j	80000572 <printf+0x78>
      printint(va_arg(ap, uint64), 16, 0);
    80000692:	f8843783          	ld	a5,-120(s0)
    80000696:	00878713          	addi	a4,a5,8
    8000069a:	f8e43423          	sd	a4,-120(s0)
    8000069e:	4601                	li	a2,0
    800006a0:	45c1                	li	a1,16
    800006a2:	6388                	ld	a0,0(a5)
    800006a4:	dc1ff0ef          	jal	80000464 <printint>
      i += 2;
    800006a8:	003a049b          	addiw	s1,s4,3
    800006ac:	b5d9                	j	80000572 <printf+0x78>
    800006ae:	f466                	sd	s9,40(sp)
      printptr(va_arg(ap, uint64));
    800006b0:	f8843783          	ld	a5,-120(s0)
    800006b4:	00878713          	addi	a4,a5,8
    800006b8:	f8e43423          	sd	a4,-120(s0)
    800006bc:	0007ba83          	ld	s5,0(a5)
  consputc('0');
    800006c0:	03000513          	li	a0,48
    800006c4:	bb7ff0ef          	jal	8000027a <consputc>
  consputc('x');
    800006c8:	07800513          	li	a0,120
    800006cc:	bafff0ef          	jal	8000027a <consputc>
    800006d0:	4a41                	li	s4,16
    consputc(digits[x >> (sizeof(uint64) * 8 - 4)]);
    800006d2:	00007c97          	auipc	s9,0x7
    800006d6:	1d6c8c93          	addi	s9,s9,470 # 800078a8 <digits>
    800006da:	03cad793          	srli	a5,s5,0x3c
    800006de:	97e6                	add	a5,a5,s9
    800006e0:	0007c503          	lbu	a0,0(a5)
    800006e4:	b97ff0ef          	jal	8000027a <consputc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
    800006e8:	0a92                	slli	s5,s5,0x4
    800006ea:	3a7d                	addiw	s4,s4,-1
    800006ec:	fe0a17e3          	bnez	s4,800006da <printf+0x1e0>
    800006f0:	7ca2                	ld	s9,40(sp)
    800006f2:	b541                	j	80000572 <printf+0x78>
    } else if(c0 == 'c'){
      consputc(va_arg(ap, uint));
    800006f4:	f8843783          	ld	a5,-120(s0)
    800006f8:	00878713          	addi	a4,a5,8
    800006fc:	f8e43423          	sd	a4,-120(s0)
    80000700:	4388                	lw	a0,0(a5)
    80000702:	b79ff0ef          	jal	8000027a <consputc>
    80000706:	b5b5                	j	80000572 <printf+0x78>
    } else if(c0 == 's'){
      if((s = va_arg(ap, char*)) == 0)
    80000708:	f8843783          	ld	a5,-120(s0)
    8000070c:	00878713          	addi	a4,a5,8
    80000710:	f8e43423          	sd	a4,-120(s0)
    80000714:	0007ba03          	ld	s4,0(a5)
    80000718:	000a0d63          	beqz	s4,80000732 <printf+0x238>
        s = "(null)";
      for(; *s; s++)
    8000071c:	000a4503          	lbu	a0,0(s4)
    80000720:	e40509e3          	beqz	a0,80000572 <printf+0x78>
        consputc(*s);
    80000724:	b57ff0ef          	jal	8000027a <consputc>
      for(; *s; s++)
    80000728:	0a05                	addi	s4,s4,1
    8000072a:	000a4503          	lbu	a0,0(s4)
    8000072e:	f97d                	bnez	a0,80000724 <printf+0x22a>
    80000730:	b589                	j	80000572 <printf+0x78>
        s = "(null)";
    80000732:	00007a17          	auipc	s4,0x7
    80000736:	8d6a0a13          	addi	s4,s4,-1834 # 80007008 <etext+0x8>
      for(; *s; s++)
    8000073a:	02800513          	li	a0,40
    8000073e:	b7dd                	j	80000724 <printf+0x22a>
    } else if(c0 == '%'){
      consputc('%');
    80000740:	8556                	mv	a0,s5
    80000742:	b39ff0ef          	jal	8000027a <consputc>
    80000746:	b535                	j	80000572 <printf+0x78>
    80000748:	74a6                	ld	s1,104(sp)
    8000074a:	69e6                	ld	s3,88(sp)
    8000074c:	6a46                	ld	s4,80(sp)
    8000074e:	6aa6                	ld	s5,72(sp)
    80000750:	6b06                	ld	s6,64(sp)
    80000752:	7be2                	ld	s7,56(sp)
    80000754:	7c42                	ld	s8,48(sp)
    80000756:	7d02                	ld	s10,32(sp)
    80000758:	6de2                	ld	s11,24(sp)
    }

  }
  va_end(ap);

  if(panicking == 0)
    8000075a:	00007797          	auipc	a5,0x7
    8000075e:	27a7a783          	lw	a5,634(a5) # 800079d4 <panicking>
    80000762:	c38d                	beqz	a5,80000784 <printf+0x28a>
    release(&pr.lock);

  return 0;
}
    80000764:	4501                	li	a0,0
    80000766:	70e6                	ld	ra,120(sp)
    80000768:	7446                	ld	s0,112(sp)
    8000076a:	7906                	ld	s2,96(sp)
    8000076c:	6129                	addi	sp,sp,192
    8000076e:	8082                	ret
    80000770:	74a6                	ld	s1,104(sp)
    80000772:	69e6                	ld	s3,88(sp)
    80000774:	6a46                	ld	s4,80(sp)
    80000776:	6aa6                	ld	s5,72(sp)
    80000778:	6b06                	ld	s6,64(sp)
    8000077a:	7be2                	ld	s7,56(sp)
    8000077c:	7c42                	ld	s8,48(sp)
    8000077e:	7d02                	ld	s10,32(sp)
    80000780:	6de2                	ld	s11,24(sp)
    80000782:	bfe1                	j	8000075a <printf+0x260>
    release(&pr.lock);
    80000784:	0000f517          	auipc	a0,0xf
    80000788:	32450513          	addi	a0,a0,804 # 8000faa8 <pr>
    8000078c:	530000ef          	jal	80000cbc <release>
  return 0;
    80000790:	bfd1                	j	80000764 <printf+0x26a>
    if(c0 == 'd'){
    80000792:	e37a8ee3          	beq	s5,s7,800005ce <printf+0xd4>
    } else if(c0 == 'l' && c1 == 'd'){
    80000796:	f94a8713          	addi	a4,s5,-108
    8000079a:	00173713          	seqz	a4,a4
    8000079e:	8636                	mv	a2,a3
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
    800007a0:	4781                	li	a5,0
    800007a2:	a00d                	j	800007c4 <printf+0x2ca>
    } else if(c0 == 'l' && c1 == 'd'){
    800007a4:	f94a8713          	addi	a4,s5,-108
    800007a8:	00173713          	seqz	a4,a4
    c1 = c2 = 0;
    800007ac:	8656                	mv	a2,s5
    800007ae:	86d6                	mv	a3,s5
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
    800007b0:	f9460793          	addi	a5,a2,-108
    800007b4:	0017b793          	seqz	a5,a5
    800007b8:	8ff9                	and	a5,a5,a4
    800007ba:	f9c68593          	addi	a1,a3,-100
    800007be:	e199                	bnez	a1,800007c4 <printf+0x2ca>
    800007c0:	e20798e3          	bnez	a5,800005f0 <printf+0xf6>
    } else if(c0 == 'u'){
    800007c4:	e58a84e3          	beq	s5,s8,8000060c <printf+0x112>
    } else if(c0 == 'l' && c1 == 'u'){
    800007c8:	f8b60593          	addi	a1,a2,-117
    800007cc:	e199                	bnez	a1,800007d2 <printf+0x2d8>
    800007ce:	e4071ce3          	bnez	a4,80000626 <printf+0x12c>
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
    800007d2:	f8b68593          	addi	a1,a3,-117
    800007d6:	e199                	bnez	a1,800007dc <printf+0x2e2>
    800007d8:	e60795e3          	bnez	a5,80000642 <printf+0x148>
    } else if(c0 == 'x'){
    800007dc:	e9aa81e3          	beq	s5,s10,8000065e <printf+0x164>
    } else if(c0 == 'l' && c1 == 'x'){
    800007e0:	f8860613          	addi	a2,a2,-120
    800007e4:	e219                	bnez	a2,800007ea <printf+0x2f0>
    800007e6:	e80719e3          	bnez	a4,80000678 <printf+0x17e>
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
    800007ea:	f8868693          	addi	a3,a3,-120
    800007ee:	e299                	bnez	a3,800007f4 <printf+0x2fa>
    800007f0:	ea0791e3          	bnez	a5,80000692 <printf+0x198>
    } else if(c0 == 'p'){
    800007f4:	ebba8de3          	beq	s5,s11,800006ae <printf+0x1b4>
    } else if(c0 == 'c'){
    800007f8:	06300793          	li	a5,99
    800007fc:	eefa8ce3          	beq	s5,a5,800006f4 <printf+0x1fa>
    } else if(c0 == 's'){
    80000800:	07300793          	li	a5,115
    80000804:	f0fa82e3          	beq	s5,a5,80000708 <printf+0x20e>
    } else if(c0 == '%'){
    80000808:	02500793          	li	a5,37
    8000080c:	f2fa8ae3          	beq	s5,a5,80000740 <printf+0x246>
    } else if(c0 == 0){
    80000810:	f60a80e3          	beqz	s5,80000770 <printf+0x276>
      consputc('%');
    80000814:	02500513          	li	a0,37
    80000818:	a63ff0ef          	jal	8000027a <consputc>
      consputc(c0);
    8000081c:	8556                	mv	a0,s5
    8000081e:	a5dff0ef          	jal	8000027a <consputc>
    80000822:	bb81                	j	80000572 <printf+0x78>

0000000080000824 <panic>:

void
panic(char *s)
{
    80000824:	1101                	addi	sp,sp,-32
    80000826:	ec06                	sd	ra,24(sp)
    80000828:	e822                	sd	s0,16(sp)
    8000082a:	e426                	sd	s1,8(sp)
    8000082c:	e04a                	sd	s2,0(sp)
    8000082e:	1000                	addi	s0,sp,32
    80000830:	892a                	mv	s2,a0
  panicking = 1;
    80000832:	4485                	li	s1,1
    80000834:	00007797          	auipc	a5,0x7
    80000838:	1a97a023          	sw	s1,416(a5) # 800079d4 <panicking>
  printf("panic: ");
    8000083c:	00006517          	auipc	a0,0x6
    80000840:	7dc50513          	addi	a0,a0,2012 # 80007018 <etext+0x18>
    80000844:	cb7ff0ef          	jal	800004fa <printf>
  printf("%s\n", s);
    80000848:	85ca                	mv	a1,s2
    8000084a:	00006517          	auipc	a0,0x6
    8000084e:	7d650513          	addi	a0,a0,2006 # 80007020 <etext+0x20>
    80000852:	ca9ff0ef          	jal	800004fa <printf>
  panicked = 1; // freeze uart output from other CPUs
    80000856:	00007797          	auipc	a5,0x7
    8000085a:	1697ad23          	sw	s1,378(a5) # 800079d0 <panicked>
  for(;;)
    8000085e:	a001                	j	8000085e <panic+0x3a>

0000000080000860 <printfinit>:
    ;
}

void
printfinit(void)
{
    80000860:	1141                	addi	sp,sp,-16
    80000862:	e406                	sd	ra,8(sp)
    80000864:	e022                	sd	s0,0(sp)
    80000866:	0800                	addi	s0,sp,16
  initlock(&pr.lock, "pr");
    80000868:	00006597          	auipc	a1,0x6
    8000086c:	7c058593          	addi	a1,a1,1984 # 80007028 <etext+0x28>
    80000870:	0000f517          	auipc	a0,0xf
    80000874:	23850513          	addi	a0,a0,568 # 8000faa8 <pr>
    80000878:	326000ef          	jal	80000b9e <initlock>
}
    8000087c:	60a2                	ld	ra,8(sp)
    8000087e:	6402                	ld	s0,0(sp)
    80000880:	0141                	addi	sp,sp,16
    80000882:	8082                	ret

0000000080000884 <uartinit>:
extern volatile int panicking; // from printf.c
extern volatile int panicked; // from printf.c

void
uartinit(void)
{
    80000884:	1141                	addi	sp,sp,-16
    80000886:	e406                	sd	ra,8(sp)
    80000888:	e022                	sd	s0,0(sp)
    8000088a:	0800                	addi	s0,sp,16
  // disable interrupts.
  WriteReg(IER, 0x00);
    8000088c:	100007b7          	lui	a5,0x10000
    80000890:	000780a3          	sb	zero,1(a5) # 10000001 <_entry-0x6fffffff>

  // special mode to set baud rate.
  WriteReg(LCR, LCR_BAUD_LATCH);
    80000894:	10000737          	lui	a4,0x10000
    80000898:	f8000693          	li	a3,-128
    8000089c:	00d701a3          	sb	a3,3(a4) # 10000003 <_entry-0x6ffffffd>

  // LSB for baud rate of 38.4K.
  WriteReg(0, 0x03);
    800008a0:	468d                	li	a3,3
    800008a2:	10000637          	lui	a2,0x10000
    800008a6:	00d60023          	sb	a3,0(a2) # 10000000 <_entry-0x70000000>

  // MSB for baud rate of 38.4K.
  WriteReg(1, 0x00);
    800008aa:	000780a3          	sb	zero,1(a5)

  // leave set-baud mode,
  // and set word length to 8 bits, no parity.
  WriteReg(LCR, LCR_EIGHT_BITS);
    800008ae:	00d701a3          	sb	a3,3(a4)

  // reset and enable FIFOs.
  WriteReg(FCR, FCR_FIFO_ENABLE | FCR_FIFO_CLEAR);
    800008b2:	8732                	mv	a4,a2
    800008b4:	461d                	li	a2,7
    800008b6:	00c70123          	sb	a2,2(a4)

  // enable transmit and receive interrupts.
  WriteReg(IER, IER_TX_ENABLE | IER_RX_ENABLE);
    800008ba:	00d780a3          	sb	a3,1(a5)

  initlock(&tx_lock, "uart");
    800008be:	00006597          	auipc	a1,0x6
    800008c2:	77258593          	addi	a1,a1,1906 # 80007030 <etext+0x30>
    800008c6:	0000f517          	auipc	a0,0xf
    800008ca:	1fa50513          	addi	a0,a0,506 # 8000fac0 <tx_lock>
    800008ce:	2d0000ef          	jal	80000b9e <initlock>
}
    800008d2:	60a2                	ld	ra,8(sp)
    800008d4:	6402                	ld	s0,0(sp)
    800008d6:	0141                	addi	sp,sp,16
    800008d8:	8082                	ret

00000000800008da <uartwrite>:
// transmit buf[] to the uart. it blocks if the
// uart is busy, so it cannot be called from
// interrupts, only from write() system calls.
void
uartwrite(char buf[], int n)
{
    800008da:	715d                	addi	sp,sp,-80
    800008dc:	e486                	sd	ra,72(sp)
    800008de:	e0a2                	sd	s0,64(sp)
    800008e0:	fc26                	sd	s1,56(sp)
    800008e2:	ec56                	sd	s5,24(sp)
    800008e4:	0880                	addi	s0,sp,80
    800008e6:	8aaa                	mv	s5,a0
    800008e8:	84ae                	mv	s1,a1
  acquire(&tx_lock);
    800008ea:	0000f517          	auipc	a0,0xf
    800008ee:	1d650513          	addi	a0,a0,470 # 8000fac0 <tx_lock>
    800008f2:	336000ef          	jal	80000c28 <acquire>

  int i = 0;
  while(i < n){ 
    800008f6:	06905063          	blez	s1,80000956 <uartwrite+0x7c>
    800008fa:	f84a                	sd	s2,48(sp)
    800008fc:	f44e                	sd	s3,40(sp)
    800008fe:	f052                	sd	s4,32(sp)
    80000900:	e85a                	sd	s6,16(sp)
    80000902:	e45e                	sd	s7,8(sp)
    80000904:	8a56                	mv	s4,s5
    80000906:	9aa6                	add	s5,s5,s1
    while(tx_busy != 0){
    80000908:	00007497          	auipc	s1,0x7
    8000090c:	0d448493          	addi	s1,s1,212 # 800079dc <tx_busy>
      // wait for a UART transmit-complete interrupt
      // to set tx_busy to 0.
      sleep(&tx_chan, &tx_lock);
    80000910:	0000f997          	auipc	s3,0xf
    80000914:	1b098993          	addi	s3,s3,432 # 8000fac0 <tx_lock>
    80000918:	00007917          	auipc	s2,0x7
    8000091c:	0c090913          	addi	s2,s2,192 # 800079d8 <tx_chan>
    }   
      
    WriteReg(THR, buf[i]);
    80000920:	10000bb7          	lui	s7,0x10000
    i += 1;
    tx_busy = 1;
    80000924:	4b05                	li	s6,1
    80000926:	a005                	j	80000946 <uartwrite+0x6c>
      sleep(&tx_chan, &tx_lock);
    80000928:	85ce                	mv	a1,s3
    8000092a:	854a                	mv	a0,s2
    8000092c:	007010ef          	jal	80002132 <sleep>
    while(tx_busy != 0){
    80000930:	409c                	lw	a5,0(s1)
    80000932:	fbfd                	bnez	a5,80000928 <uartwrite+0x4e>
    WriteReg(THR, buf[i]);
    80000934:	000a4783          	lbu	a5,0(s4)
    80000938:	00fb8023          	sb	a5,0(s7) # 10000000 <_entry-0x70000000>
    tx_busy = 1;
    8000093c:	0164a023          	sw	s6,0(s1)
  while(i < n){ 
    80000940:	0a05                	addi	s4,s4,1
    80000942:	015a0563          	beq	s4,s5,8000094c <uartwrite+0x72>
    while(tx_busy != 0){
    80000946:	409c                	lw	a5,0(s1)
    80000948:	f3e5                	bnez	a5,80000928 <uartwrite+0x4e>
    8000094a:	b7ed                	j	80000934 <uartwrite+0x5a>
    8000094c:	7942                	ld	s2,48(sp)
    8000094e:	79a2                	ld	s3,40(sp)
    80000950:	7a02                	ld	s4,32(sp)
    80000952:	6b42                	ld	s6,16(sp)
    80000954:	6ba2                	ld	s7,8(sp)
  }

  release(&tx_lock);
    80000956:	0000f517          	auipc	a0,0xf
    8000095a:	16a50513          	addi	a0,a0,362 # 8000fac0 <tx_lock>
    8000095e:	35e000ef          	jal	80000cbc <release>
}
    80000962:	60a6                	ld	ra,72(sp)
    80000964:	6406                	ld	s0,64(sp)
    80000966:	74e2                	ld	s1,56(sp)
    80000968:	6ae2                	ld	s5,24(sp)
    8000096a:	6161                	addi	sp,sp,80
    8000096c:	8082                	ret

000000008000096e <uartputc_sync>:
// interrupts, for use by kernel printf() and
// to echo characters. it spins waiting for the uart's
// output register to be empty.
void
uartputc_sync(int c)
{
    8000096e:	1101                	addi	sp,sp,-32
    80000970:	ec06                	sd	ra,24(sp)
    80000972:	e822                	sd	s0,16(sp)
    80000974:	e426                	sd	s1,8(sp)
    80000976:	1000                	addi	s0,sp,32
    80000978:	84aa                	mv	s1,a0
  if(panicking == 0)
    8000097a:	00007797          	auipc	a5,0x7
    8000097e:	05a7a783          	lw	a5,90(a5) # 800079d4 <panicking>
    80000982:	cf95                	beqz	a5,800009be <uartputc_sync+0x50>
    push_off();

  if(panicked){
    80000984:	00007797          	auipc	a5,0x7
    80000988:	04c7a783          	lw	a5,76(a5) # 800079d0 <panicked>
    8000098c:	ef85                	bnez	a5,800009c4 <uartputc_sync+0x56>
    for(;;)
      ;
  }

  // wait for Transmit Holding Empty to be set in LSR.
  while((ReadReg(LSR) & LSR_TX_IDLE) == 0)
    8000098e:	10000737          	lui	a4,0x10000
    80000992:	0715                	addi	a4,a4,5 # 10000005 <_entry-0x6ffffffb>
    80000994:	00074783          	lbu	a5,0(a4)
    80000998:	0207f793          	andi	a5,a5,32
    8000099c:	dfe5                	beqz	a5,80000994 <uartputc_sync+0x26>
    ;
  WriteReg(THR, c);
    8000099e:	0ff4f513          	zext.b	a0,s1
    800009a2:	100007b7          	lui	a5,0x10000
    800009a6:	00a78023          	sb	a0,0(a5) # 10000000 <_entry-0x70000000>

  if(panicking == 0)
    800009aa:	00007797          	auipc	a5,0x7
    800009ae:	02a7a783          	lw	a5,42(a5) # 800079d4 <panicking>
    800009b2:	cb91                	beqz	a5,800009c6 <uartputc_sync+0x58>
    pop_off();
}
    800009b4:	60e2                	ld	ra,24(sp)
    800009b6:	6442                	ld	s0,16(sp)
    800009b8:	64a2                	ld	s1,8(sp)
    800009ba:	6105                	addi	sp,sp,32
    800009bc:	8082                	ret
    push_off();
    800009be:	226000ef          	jal	80000be4 <push_off>
    800009c2:	b7c9                	j	80000984 <uartputc_sync+0x16>
    for(;;)
    800009c4:	a001                	j	800009c4 <uartputc_sync+0x56>
    pop_off();
    800009c6:	2a6000ef          	jal	80000c6c <pop_off>
}
    800009ca:	b7ed                	j	800009b4 <uartputc_sync+0x46>

00000000800009cc <uartgetc>:

// read one input character from the UART.
// return -1 if none is waiting.
int
uartgetc(void)
{
    800009cc:	1141                	addi	sp,sp,-16
    800009ce:	e406                	sd	ra,8(sp)
    800009d0:	e022                	sd	s0,0(sp)
    800009d2:	0800                	addi	s0,sp,16
  if(ReadReg(LSR) & LSR_RX_READY){
    800009d4:	100007b7          	lui	a5,0x10000
    800009d8:	0057c783          	lbu	a5,5(a5) # 10000005 <_entry-0x6ffffffb>
    800009dc:	8b85                	andi	a5,a5,1
    800009de:	cb89                	beqz	a5,800009f0 <uartgetc+0x24>
    // input data is ready.
    return ReadReg(RHR);
    800009e0:	100007b7          	lui	a5,0x10000
    800009e4:	0007c503          	lbu	a0,0(a5) # 10000000 <_entry-0x70000000>
  } else {
    return -1;
  }
}
    800009e8:	60a2                	ld	ra,8(sp)
    800009ea:	6402                	ld	s0,0(sp)
    800009ec:	0141                	addi	sp,sp,16
    800009ee:	8082                	ret
    return -1;
    800009f0:	557d                	li	a0,-1
    800009f2:	bfdd                	j	800009e8 <uartgetc+0x1c>

00000000800009f4 <uartintr>:
// handle a uart interrupt, raised because input has
// arrived, or the uart is ready for more output, or
// both. called from devintr().
void
uartintr(void)
{
    800009f4:	1101                	addi	sp,sp,-32
    800009f6:	ec06                	sd	ra,24(sp)
    800009f8:	e822                	sd	s0,16(sp)
    800009fa:	e426                	sd	s1,8(sp)
    800009fc:	1000                	addi	s0,sp,32
  ReadReg(ISR); // acknowledge the interrupt
    800009fe:	100007b7          	lui	a5,0x10000
    80000a02:	0027c783          	lbu	a5,2(a5) # 10000002 <_entry-0x6ffffffe>

  acquire(&tx_lock);
    80000a06:	0000f517          	auipc	a0,0xf
    80000a0a:	0ba50513          	addi	a0,a0,186 # 8000fac0 <tx_lock>
    80000a0e:	21a000ef          	jal	80000c28 <acquire>
  if(ReadReg(LSR) & LSR_TX_IDLE){
    80000a12:	100007b7          	lui	a5,0x10000
    80000a16:	0057c783          	lbu	a5,5(a5) # 10000005 <_entry-0x6ffffffb>
    80000a1a:	0207f793          	andi	a5,a5,32
    80000a1e:	ef99                	bnez	a5,80000a3c <uartintr+0x48>
    // UART finished transmitting; wake up sending thread.
    tx_busy = 0;
    wakeup(&tx_chan);
  }
  release(&tx_lock);
    80000a20:	0000f517          	auipc	a0,0xf
    80000a24:	0a050513          	addi	a0,a0,160 # 8000fac0 <tx_lock>
    80000a28:	294000ef          	jal	80000cbc <release>

  // read and process incoming characters.
  while(1){
    int c = uartgetc();
    if(c == -1)
    80000a2c:	54fd                	li	s1,-1
    int c = uartgetc();
    80000a2e:	f9fff0ef          	jal	800009cc <uartgetc>
    if(c == -1)
    80000a32:	02950063          	beq	a0,s1,80000a52 <uartintr+0x5e>
      break;
    consoleintr(c);
    80000a36:	877ff0ef          	jal	800002ac <consoleintr>
  while(1){
    80000a3a:	bfd5                	j	80000a2e <uartintr+0x3a>
    tx_busy = 0;
    80000a3c:	00007797          	auipc	a5,0x7
    80000a40:	fa07a023          	sw	zero,-96(a5) # 800079dc <tx_busy>
    wakeup(&tx_chan);
    80000a44:	00007517          	auipc	a0,0x7
    80000a48:	f9450513          	addi	a0,a0,-108 # 800079d8 <tx_chan>
    80000a4c:	732010ef          	jal	8000217e <wakeup>
    80000a50:	bfc1                	j	80000a20 <uartintr+0x2c>
  }
}
    80000a52:	60e2                	ld	ra,24(sp)
    80000a54:	6442                	ld	s0,16(sp)
    80000a56:	64a2                	ld	s1,8(sp)
    80000a58:	6105                	addi	sp,sp,32
    80000a5a:	8082                	ret

0000000080000a5c <kfree>:
// which normally should have been returned by a
// call to kalloc().  (The exception is when
// initializing the allocator; see kinit above.)
void
kfree(void *pa)
{
    80000a5c:	1101                	addi	sp,sp,-32
    80000a5e:	ec06                	sd	ra,24(sp)
    80000a60:	e822                	sd	s0,16(sp)
    80000a62:	e426                	sd	s1,8(sp)
    80000a64:	e04a                	sd	s2,0(sp)
    80000a66:	1000                	addi	s0,sp,32
  struct run *r;

  if(((uint64)pa % PGSIZE) != 0 || (char*)pa < end || (uint64)pa >= PHYSTOP)
    80000a68:	0002f797          	auipc	a5,0x2f
    80000a6c:	8a078793          	addi	a5,a5,-1888 # 8002f308 <end>
    80000a70:	00f53733          	sltu	a4,a0,a5
    80000a74:	47c5                	li	a5,17
    80000a76:	07ee                	slli	a5,a5,0x1b
    80000a78:	17fd                	addi	a5,a5,-1
    80000a7a:	00a7b7b3          	sltu	a5,a5,a0
    80000a7e:	8fd9                	or	a5,a5,a4
    80000a80:	ef95                	bnez	a5,80000abc <kfree+0x60>
    80000a82:	84aa                	mv	s1,a0
    80000a84:	03451793          	slli	a5,a0,0x34
    80000a88:	eb95                	bnez	a5,80000abc <kfree+0x60>
    panic("kfree");

  // Fill with junk to catch dangling refs.
  memset(pa, 1, PGSIZE);
    80000a8a:	6605                	lui	a2,0x1
    80000a8c:	4585                	li	a1,1
    80000a8e:	26a000ef          	jal	80000cf8 <memset>

  r = (struct run*)pa;

  acquire(&kmem.lock);
    80000a92:	0000f917          	auipc	s2,0xf
    80000a96:	04690913          	addi	s2,s2,70 # 8000fad8 <kmem>
    80000a9a:	854a                	mv	a0,s2
    80000a9c:	18c000ef          	jal	80000c28 <acquire>
  r->next = kmem.freelist;
    80000aa0:	01893783          	ld	a5,24(s2)
    80000aa4:	e09c                	sd	a5,0(s1)
  kmem.freelist = r;
    80000aa6:	00993c23          	sd	s1,24(s2)
  release(&kmem.lock);
    80000aaa:	854a                	mv	a0,s2
    80000aac:	210000ef          	jal	80000cbc <release>
}
    80000ab0:	60e2                	ld	ra,24(sp)
    80000ab2:	6442                	ld	s0,16(sp)
    80000ab4:	64a2                	ld	s1,8(sp)
    80000ab6:	6902                	ld	s2,0(sp)
    80000ab8:	6105                	addi	sp,sp,32
    80000aba:	8082                	ret
    panic("kfree");
    80000abc:	00006517          	auipc	a0,0x6
    80000ac0:	57c50513          	addi	a0,a0,1404 # 80007038 <etext+0x38>
    80000ac4:	d61ff0ef          	jal	80000824 <panic>

0000000080000ac8 <freerange>:
{
    80000ac8:	7179                	addi	sp,sp,-48
    80000aca:	f406                	sd	ra,40(sp)
    80000acc:	f022                	sd	s0,32(sp)
    80000ace:	ec26                	sd	s1,24(sp)
    80000ad0:	1800                	addi	s0,sp,48
  p = (char*)PGROUNDUP((uint64)pa_start);
    80000ad2:	6785                	lui	a5,0x1
    80000ad4:	fff78713          	addi	a4,a5,-1 # fff <_entry-0x7ffff001>
    80000ad8:	00e504b3          	add	s1,a0,a4
    80000adc:	777d                	lui	a4,0xfffff
    80000ade:	8cf9                	and	s1,s1,a4
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000ae0:	94be                	add	s1,s1,a5
    80000ae2:	0295e263          	bltu	a1,s1,80000b06 <freerange+0x3e>
    80000ae6:	e84a                	sd	s2,16(sp)
    80000ae8:	e44e                	sd	s3,8(sp)
    80000aea:	e052                	sd	s4,0(sp)
    80000aec:	892e                	mv	s2,a1
    kfree(p);
    80000aee:	8a3a                	mv	s4,a4
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000af0:	89be                	mv	s3,a5
    kfree(p);
    80000af2:	01448533          	add	a0,s1,s4
    80000af6:	f67ff0ef          	jal	80000a5c <kfree>
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000afa:	94ce                	add	s1,s1,s3
    80000afc:	fe997be3          	bgeu	s2,s1,80000af2 <freerange+0x2a>
    80000b00:	6942                	ld	s2,16(sp)
    80000b02:	69a2                	ld	s3,8(sp)
    80000b04:	6a02                	ld	s4,0(sp)
}
    80000b06:	70a2                	ld	ra,40(sp)
    80000b08:	7402                	ld	s0,32(sp)
    80000b0a:	64e2                	ld	s1,24(sp)
    80000b0c:	6145                	addi	sp,sp,48
    80000b0e:	8082                	ret

0000000080000b10 <kinit>:
{
    80000b10:	1141                	addi	sp,sp,-16
    80000b12:	e406                	sd	ra,8(sp)
    80000b14:	e022                	sd	s0,0(sp)
    80000b16:	0800                	addi	s0,sp,16
  initlock(&kmem.lock, "kmem");
    80000b18:	00006597          	auipc	a1,0x6
    80000b1c:	52858593          	addi	a1,a1,1320 # 80007040 <etext+0x40>
    80000b20:	0000f517          	auipc	a0,0xf
    80000b24:	fb850513          	addi	a0,a0,-72 # 8000fad8 <kmem>
    80000b28:	076000ef          	jal	80000b9e <initlock>
  freerange(end, (void*)PHYSTOP);
    80000b2c:	45c5                	li	a1,17
    80000b2e:	05ee                	slli	a1,a1,0x1b
    80000b30:	0002e517          	auipc	a0,0x2e
    80000b34:	7d850513          	addi	a0,a0,2008 # 8002f308 <end>
    80000b38:	f91ff0ef          	jal	80000ac8 <freerange>
}
    80000b3c:	60a2                	ld	ra,8(sp)
    80000b3e:	6402                	ld	s0,0(sp)
    80000b40:	0141                	addi	sp,sp,16
    80000b42:	8082                	ret

0000000080000b44 <kalloc>:
// Allocate one 4096-byte page of physical memory.
// Returns a pointer that the kernel can use.
// Returns 0 if the memory cannot be allocated.
void *
kalloc(void)
{
    80000b44:	1101                	addi	sp,sp,-32
    80000b46:	ec06                	sd	ra,24(sp)
    80000b48:	e822                	sd	s0,16(sp)
    80000b4a:	e426                	sd	s1,8(sp)
    80000b4c:	1000                	addi	s0,sp,32
  struct run *r;

  acquire(&kmem.lock);
    80000b4e:	0000f517          	auipc	a0,0xf
    80000b52:	f8a50513          	addi	a0,a0,-118 # 8000fad8 <kmem>
    80000b56:	0d2000ef          	jal	80000c28 <acquire>
  r = kmem.freelist;
    80000b5a:	0000f497          	auipc	s1,0xf
    80000b5e:	f964b483          	ld	s1,-106(s1) # 8000faf0 <kmem+0x18>
  if(r)
    80000b62:	c49d                	beqz	s1,80000b90 <kalloc+0x4c>
    kmem.freelist = r->next;
    80000b64:	609c                	ld	a5,0(s1)
    80000b66:	0000f717          	auipc	a4,0xf
    80000b6a:	f8f73523          	sd	a5,-118(a4) # 8000faf0 <kmem+0x18>
  release(&kmem.lock);
    80000b6e:	0000f517          	auipc	a0,0xf
    80000b72:	f6a50513          	addi	a0,a0,-150 # 8000fad8 <kmem>
    80000b76:	146000ef          	jal	80000cbc <release>

  if(r)
    memset((char*)r, 5, PGSIZE); // fill with junk
    80000b7a:	6605                	lui	a2,0x1
    80000b7c:	4595                	li	a1,5
    80000b7e:	8526                	mv	a0,s1
    80000b80:	178000ef          	jal	80000cf8 <memset>
  return (void*)r;
}
    80000b84:	8526                	mv	a0,s1
    80000b86:	60e2                	ld	ra,24(sp)
    80000b88:	6442                	ld	s0,16(sp)
    80000b8a:	64a2                	ld	s1,8(sp)
    80000b8c:	6105                	addi	sp,sp,32
    80000b8e:	8082                	ret
  release(&kmem.lock);
    80000b90:	0000f517          	auipc	a0,0xf
    80000b94:	f4850513          	addi	a0,a0,-184 # 8000fad8 <kmem>
    80000b98:	124000ef          	jal	80000cbc <release>
  if(r)
    80000b9c:	b7e5                	j	80000b84 <kalloc+0x40>

0000000080000b9e <initlock>:
#include "proc.h"
#include "defs.h"

void
initlock(struct spinlock *lk, char *name)
{
    80000b9e:	1141                	addi	sp,sp,-16
    80000ba0:	e406                	sd	ra,8(sp)
    80000ba2:	e022                	sd	s0,0(sp)
    80000ba4:	0800                	addi	s0,sp,16
  lk->name = name;
    80000ba6:	e50c                	sd	a1,8(a0)
  lk->locked = 0;
    80000ba8:	00052023          	sw	zero,0(a0)
  lk->cpu = 0;
    80000bac:	00053823          	sd	zero,16(a0)
}
    80000bb0:	60a2                	ld	ra,8(sp)
    80000bb2:	6402                	ld	s0,0(sp)
    80000bb4:	0141                	addi	sp,sp,16
    80000bb6:	8082                	ret

0000000080000bb8 <holding>:
// Interrupts must be off.
int
holding(struct spinlock *lk)
{
  int r;
  r = (lk->locked && lk->cpu == mycpu());
    80000bb8:	411c                	lw	a5,0(a0)
    80000bba:	e399                	bnez	a5,80000bc0 <holding+0x8>
    80000bbc:	4501                	li	a0,0
  return r;
}
    80000bbe:	8082                	ret
{
    80000bc0:	1101                	addi	sp,sp,-32
    80000bc2:	ec06                	sd	ra,24(sp)
    80000bc4:	e822                	sd	s0,16(sp)
    80000bc6:	e426                	sd	s1,8(sp)
    80000bc8:	1000                	addi	s0,sp,32
  r = (lk->locked && lk->cpu == mycpu());
    80000bca:	691c                	ld	a5,16(a0)
    80000bcc:	84be                	mv	s1,a5
    80000bce:	747000ef          	jal	80001b14 <mycpu>
    80000bd2:	40a48533          	sub	a0,s1,a0
    80000bd6:	00153513          	seqz	a0,a0
}
    80000bda:	60e2                	ld	ra,24(sp)
    80000bdc:	6442                	ld	s0,16(sp)
    80000bde:	64a2                	ld	s1,8(sp)
    80000be0:	6105                	addi	sp,sp,32
    80000be2:	8082                	ret

0000000080000be4 <push_off>:
// it takes two pop_off()s to undo two push_off()s.  Also, if interrupts
// are initially off, then push_off, pop_off leaves them off.

void
push_off(void)
{
    80000be4:	1101                	addi	sp,sp,-32
    80000be6:	ec06                	sd	ra,24(sp)
    80000be8:	e822                	sd	s0,16(sp)
    80000bea:	e426                	sd	s1,8(sp)
    80000bec:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80000bee:	100027f3          	csrr	a5,sstatus
    80000bf2:	84be                	mv	s1,a5
    80000bf4:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    80000bf8:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80000bfa:	10079073          	csrw	sstatus,a5

  // disable interrupts to prevent an involuntary context
  // switch while using mycpu().
  intr_off();

  if(mycpu()->noff == 0)
    80000bfe:	717000ef          	jal	80001b14 <mycpu>
    80000c02:	5d3c                	lw	a5,120(a0)
    80000c04:	cb99                	beqz	a5,80000c1a <push_off+0x36>
    mycpu()->intena = old;
  mycpu()->noff += 1;
    80000c06:	70f000ef          	jal	80001b14 <mycpu>
    80000c0a:	5d3c                	lw	a5,120(a0)
    80000c0c:	2785                	addiw	a5,a5,1
    80000c0e:	dd3c                	sw	a5,120(a0)
}
    80000c10:	60e2                	ld	ra,24(sp)
    80000c12:	6442                	ld	s0,16(sp)
    80000c14:	64a2                	ld	s1,8(sp)
    80000c16:	6105                	addi	sp,sp,32
    80000c18:	8082                	ret
    mycpu()->intena = old;
    80000c1a:	6fb000ef          	jal	80001b14 <mycpu>
  return (x & SSTATUS_SIE) != 0;
    80000c1e:	0014d793          	srli	a5,s1,0x1
    80000c22:	8b85                	andi	a5,a5,1
    80000c24:	dd7c                	sw	a5,124(a0)
    80000c26:	b7c5                	j	80000c06 <push_off+0x22>

0000000080000c28 <acquire>:
{
    80000c28:	1101                	addi	sp,sp,-32
    80000c2a:	ec06                	sd	ra,24(sp)
    80000c2c:	e822                	sd	s0,16(sp)
    80000c2e:	e426                	sd	s1,8(sp)
    80000c30:	1000                	addi	s0,sp,32
    80000c32:	84aa                	mv	s1,a0
  push_off(); // disable interrupts to avoid deadlock.
    80000c34:	fb1ff0ef          	jal	80000be4 <push_off>
  if(holding(lk))
    80000c38:	8526                	mv	a0,s1
    80000c3a:	f7fff0ef          	jal	80000bb8 <holding>
  while(__sync_lock_test_and_set(&lk->locked, 1) != 0)
    80000c3e:	4705                	li	a4,1
  if(holding(lk))
    80000c40:	e105                	bnez	a0,80000c60 <acquire+0x38>
  while(__sync_lock_test_and_set(&lk->locked, 1) != 0)
    80000c42:	87ba                	mv	a5,a4
    80000c44:	0cf4a7af          	amoswap.w.aq	a5,a5,(s1)
    80000c48:	2781                	sext.w	a5,a5
    80000c4a:	ffe5                	bnez	a5,80000c42 <acquire+0x1a>
  __sync_synchronize();
    80000c4c:	0330000f          	fence	rw,rw
  lk->cpu = mycpu();
    80000c50:	6c5000ef          	jal	80001b14 <mycpu>
    80000c54:	e888                	sd	a0,16(s1)
}
    80000c56:	60e2                	ld	ra,24(sp)
    80000c58:	6442                	ld	s0,16(sp)
    80000c5a:	64a2                	ld	s1,8(sp)
    80000c5c:	6105                	addi	sp,sp,32
    80000c5e:	8082                	ret
    panic("acquire");
    80000c60:	00006517          	auipc	a0,0x6
    80000c64:	3e850513          	addi	a0,a0,1000 # 80007048 <etext+0x48>
    80000c68:	bbdff0ef          	jal	80000824 <panic>

0000000080000c6c <pop_off>:

void
pop_off(void)
{
    80000c6c:	1141                	addi	sp,sp,-16
    80000c6e:	e406                	sd	ra,8(sp)
    80000c70:	e022                	sd	s0,0(sp)
    80000c72:	0800                	addi	s0,sp,16
  struct cpu *c = mycpu();
    80000c74:	6a1000ef          	jal	80001b14 <mycpu>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80000c78:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80000c7c:	8b89                	andi	a5,a5,2
  if(intr_get())
    80000c7e:	e39d                	bnez	a5,80000ca4 <pop_off+0x38>
    panic("pop_off - interruptible");
  if(c->noff < 1)
    80000c80:	5d3c                	lw	a5,120(a0)
    80000c82:	02f05763          	blez	a5,80000cb0 <pop_off+0x44>
    panic("pop_off");
  c->noff -= 1;
    80000c86:	37fd                	addiw	a5,a5,-1
    80000c88:	dd3c                	sw	a5,120(a0)
  if(c->noff == 0 && c->intena)
    80000c8a:	eb89                	bnez	a5,80000c9c <pop_off+0x30>
    80000c8c:	5d7c                	lw	a5,124(a0)
    80000c8e:	c799                	beqz	a5,80000c9c <pop_off+0x30>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80000c90:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80000c94:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80000c98:	10079073          	csrw	sstatus,a5
    intr_on();
}
    80000c9c:	60a2                	ld	ra,8(sp)
    80000c9e:	6402                	ld	s0,0(sp)
    80000ca0:	0141                	addi	sp,sp,16
    80000ca2:	8082                	ret
    panic("pop_off - interruptible");
    80000ca4:	00006517          	auipc	a0,0x6
    80000ca8:	3ac50513          	addi	a0,a0,940 # 80007050 <etext+0x50>
    80000cac:	b79ff0ef          	jal	80000824 <panic>
    panic("pop_off");
    80000cb0:	00006517          	auipc	a0,0x6
    80000cb4:	3b850513          	addi	a0,a0,952 # 80007068 <etext+0x68>
    80000cb8:	b6dff0ef          	jal	80000824 <panic>

0000000080000cbc <release>:
{
    80000cbc:	1101                	addi	sp,sp,-32
    80000cbe:	ec06                	sd	ra,24(sp)
    80000cc0:	e822                	sd	s0,16(sp)
    80000cc2:	e426                	sd	s1,8(sp)
    80000cc4:	1000                	addi	s0,sp,32
    80000cc6:	84aa                	mv	s1,a0
  if(!holding(lk))
    80000cc8:	ef1ff0ef          	jal	80000bb8 <holding>
    80000ccc:	c105                	beqz	a0,80000cec <release+0x30>
  lk->cpu = 0;
    80000cce:	0004b823          	sd	zero,16(s1)
  __sync_synchronize();
    80000cd2:	0330000f          	fence	rw,rw
  __sync_lock_release(&lk->locked);
    80000cd6:	0310000f          	fence	rw,w
    80000cda:	0004a023          	sw	zero,0(s1)
  pop_off();
    80000cde:	f8fff0ef          	jal	80000c6c <pop_off>
}
    80000ce2:	60e2                	ld	ra,24(sp)
    80000ce4:	6442                	ld	s0,16(sp)
    80000ce6:	64a2                	ld	s1,8(sp)
    80000ce8:	6105                	addi	sp,sp,32
    80000cea:	8082                	ret
    panic("release");
    80000cec:	00006517          	auipc	a0,0x6
    80000cf0:	38450513          	addi	a0,a0,900 # 80007070 <etext+0x70>
    80000cf4:	b31ff0ef          	jal	80000824 <panic>

0000000080000cf8 <memset>:
#include "types.h"

void*
memset(void *dst, int c, uint n)
{
    80000cf8:	1141                	addi	sp,sp,-16
    80000cfa:	e406                	sd	ra,8(sp)
    80000cfc:	e022                	sd	s0,0(sp)
    80000cfe:	0800                	addi	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
    80000d00:	ca19                	beqz	a2,80000d16 <memset+0x1e>
    80000d02:	87aa                	mv	a5,a0
    80000d04:	1602                	slli	a2,a2,0x20
    80000d06:	9201                	srli	a2,a2,0x20
    80000d08:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
    80000d0c:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
    80000d10:	0785                	addi	a5,a5,1
    80000d12:	fee79de3          	bne	a5,a4,80000d0c <memset+0x14>
  }
  return dst;
}
    80000d16:	60a2                	ld	ra,8(sp)
    80000d18:	6402                	ld	s0,0(sp)
    80000d1a:	0141                	addi	sp,sp,16
    80000d1c:	8082                	ret

0000000080000d1e <memcmp>:

int
memcmp(const void *v1, const void *v2, uint n)
{
    80000d1e:	1141                	addi	sp,sp,-16
    80000d20:	e406                	sd	ra,8(sp)
    80000d22:	e022                	sd	s0,0(sp)
    80000d24:	0800                	addi	s0,sp,16
  const uchar *s1, *s2;

  s1 = v1;
  s2 = v2;
  while(n-- > 0){
    80000d26:	c61d                	beqz	a2,80000d54 <memcmp+0x36>
    80000d28:	1602                	slli	a2,a2,0x20
    80000d2a:	9201                	srli	a2,a2,0x20
    80000d2c:	00c506b3          	add	a3,a0,a2
    if(*s1 != *s2)
    80000d30:	00054783          	lbu	a5,0(a0)
    80000d34:	0005c703          	lbu	a4,0(a1)
    80000d38:	00e79863          	bne	a5,a4,80000d48 <memcmp+0x2a>
      return *s1 - *s2;
    s1++, s2++;
    80000d3c:	0505                	addi	a0,a0,1
    80000d3e:	0585                	addi	a1,a1,1
  while(n-- > 0){
    80000d40:	fed518e3          	bne	a0,a3,80000d30 <memcmp+0x12>
  }

  return 0;
    80000d44:	4501                	li	a0,0
    80000d46:	a019                	j	80000d4c <memcmp+0x2e>
      return *s1 - *s2;
    80000d48:	40e7853b          	subw	a0,a5,a4
}
    80000d4c:	60a2                	ld	ra,8(sp)
    80000d4e:	6402                	ld	s0,0(sp)
    80000d50:	0141                	addi	sp,sp,16
    80000d52:	8082                	ret
  return 0;
    80000d54:	4501                	li	a0,0
    80000d56:	bfdd                	j	80000d4c <memcmp+0x2e>

0000000080000d58 <memmove>:

void*
memmove(void *dst, const void *src, uint n)
{
    80000d58:	1141                	addi	sp,sp,-16
    80000d5a:	e406                	sd	ra,8(sp)
    80000d5c:	e022                	sd	s0,0(sp)
    80000d5e:	0800                	addi	s0,sp,16
  const char *s;
  char *d;

  if(n == 0)
    80000d60:	c205                	beqz	a2,80000d80 <memmove+0x28>
    return dst;
  
  s = src;
  d = dst;
  if(s < d && s + n > d){
    80000d62:	02a5e363          	bltu	a1,a0,80000d88 <memmove+0x30>
    s += n;
    d += n;
    while(n-- > 0)
      *--d = *--s;
  } else
    while(n-- > 0)
    80000d66:	1602                	slli	a2,a2,0x20
    80000d68:	9201                	srli	a2,a2,0x20
    80000d6a:	00c587b3          	add	a5,a1,a2
{
    80000d6e:	872a                	mv	a4,a0
      *d++ = *s++;
    80000d70:	0585                	addi	a1,a1,1
    80000d72:	0705                	addi	a4,a4,1
    80000d74:	fff5c683          	lbu	a3,-1(a1)
    80000d78:	fed70fa3          	sb	a3,-1(a4)
    while(n-- > 0)
    80000d7c:	feb79ae3          	bne	a5,a1,80000d70 <memmove+0x18>

  return dst;
}
    80000d80:	60a2                	ld	ra,8(sp)
    80000d82:	6402                	ld	s0,0(sp)
    80000d84:	0141                	addi	sp,sp,16
    80000d86:	8082                	ret
  if(s < d && s + n > d){
    80000d88:	02061693          	slli	a3,a2,0x20
    80000d8c:	9281                	srli	a3,a3,0x20
    80000d8e:	00d58733          	add	a4,a1,a3
    80000d92:	fce57ae3          	bgeu	a0,a4,80000d66 <memmove+0xe>
    d += n;
    80000d96:	96aa                	add	a3,a3,a0
    while(n-- > 0)
    80000d98:	fff6079b          	addiw	a5,a2,-1 # fff <_entry-0x7ffff001>
    80000d9c:	1782                	slli	a5,a5,0x20
    80000d9e:	9381                	srli	a5,a5,0x20
    80000da0:	fff7c793          	not	a5,a5
    80000da4:	97ba                	add	a5,a5,a4
      *--d = *--s;
    80000da6:	177d                	addi	a4,a4,-1
    80000da8:	16fd                	addi	a3,a3,-1
    80000daa:	00074603          	lbu	a2,0(a4)
    80000dae:	00c68023          	sb	a2,0(a3)
    while(n-- > 0)
    80000db2:	fee79ae3          	bne	a5,a4,80000da6 <memmove+0x4e>
    80000db6:	b7e9                	j	80000d80 <memmove+0x28>

0000000080000db8 <memcpy>:

// memcpy exists to placate GCC.  Use memmove.
void*
memcpy(void *dst, const void *src, uint n)
{
    80000db8:	1141                	addi	sp,sp,-16
    80000dba:	e406                	sd	ra,8(sp)
    80000dbc:	e022                	sd	s0,0(sp)
    80000dbe:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
    80000dc0:	f99ff0ef          	jal	80000d58 <memmove>
}
    80000dc4:	60a2                	ld	ra,8(sp)
    80000dc6:	6402                	ld	s0,0(sp)
    80000dc8:	0141                	addi	sp,sp,16
    80000dca:	8082                	ret

0000000080000dcc <strncmp>:

int
strncmp(const char *p, const char *q, uint n)
{
    80000dcc:	1141                	addi	sp,sp,-16
    80000dce:	e406                	sd	ra,8(sp)
    80000dd0:	e022                	sd	s0,0(sp)
    80000dd2:	0800                	addi	s0,sp,16
  while(n > 0 && *p && *p == *q)
    80000dd4:	ce11                	beqz	a2,80000df0 <strncmp+0x24>
    80000dd6:	00054783          	lbu	a5,0(a0)
    80000dda:	cf89                	beqz	a5,80000df4 <strncmp+0x28>
    80000ddc:	0005c703          	lbu	a4,0(a1)
    80000de0:	00f71a63          	bne	a4,a5,80000df4 <strncmp+0x28>
    n--, p++, q++;
    80000de4:	367d                	addiw	a2,a2,-1
    80000de6:	0505                	addi	a0,a0,1
    80000de8:	0585                	addi	a1,a1,1
  while(n > 0 && *p && *p == *q)
    80000dea:	f675                	bnez	a2,80000dd6 <strncmp+0xa>
  if(n == 0)
    return 0;
    80000dec:	4501                	li	a0,0
    80000dee:	a801                	j	80000dfe <strncmp+0x32>
    80000df0:	4501                	li	a0,0
    80000df2:	a031                	j	80000dfe <strncmp+0x32>
  return (uchar)*p - (uchar)*q;
    80000df4:	00054503          	lbu	a0,0(a0)
    80000df8:	0005c783          	lbu	a5,0(a1)
    80000dfc:	9d1d                	subw	a0,a0,a5
}
    80000dfe:	60a2                	ld	ra,8(sp)
    80000e00:	6402                	ld	s0,0(sp)
    80000e02:	0141                	addi	sp,sp,16
    80000e04:	8082                	ret

0000000080000e06 <strncpy>:

char*
strncpy(char *s, const char *t, int n)
{
    80000e06:	1141                	addi	sp,sp,-16
    80000e08:	e406                	sd	ra,8(sp)
    80000e0a:	e022                	sd	s0,0(sp)
    80000e0c:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while(n-- > 0 && (*s++ = *t++) != 0)
    80000e0e:	87aa                	mv	a5,a0
    80000e10:	a011                	j	80000e14 <strncpy+0xe>
    80000e12:	8636                	mv	a2,a3
    80000e14:	02c05863          	blez	a2,80000e44 <strncpy+0x3e>
    80000e18:	fff6069b          	addiw	a3,a2,-1
    80000e1c:	8836                	mv	a6,a3
    80000e1e:	0785                	addi	a5,a5,1
    80000e20:	0005c703          	lbu	a4,0(a1)
    80000e24:	fee78fa3          	sb	a4,-1(a5)
    80000e28:	0585                	addi	a1,a1,1
    80000e2a:	f765                	bnez	a4,80000e12 <strncpy+0xc>
    ;
  while(n-- > 0)
    80000e2c:	873e                	mv	a4,a5
    80000e2e:	01005b63          	blez	a6,80000e44 <strncpy+0x3e>
    80000e32:	9fb1                	addw	a5,a5,a2
    80000e34:	37fd                	addiw	a5,a5,-1
    *s++ = 0;
    80000e36:	0705                	addi	a4,a4,1
    80000e38:	fe070fa3          	sb	zero,-1(a4)
  while(n-- > 0)
    80000e3c:	40e786bb          	subw	a3,a5,a4
    80000e40:	fed04be3          	bgtz	a3,80000e36 <strncpy+0x30>
  return os;
}
    80000e44:	60a2                	ld	ra,8(sp)
    80000e46:	6402                	ld	s0,0(sp)
    80000e48:	0141                	addi	sp,sp,16
    80000e4a:	8082                	ret

0000000080000e4c <safestrcpy>:

// Like strncpy but guaranteed to NUL-terminate.
char*
safestrcpy(char *s, const char *t, int n)
{
    80000e4c:	1141                	addi	sp,sp,-16
    80000e4e:	e406                	sd	ra,8(sp)
    80000e50:	e022                	sd	s0,0(sp)
    80000e52:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  if(n <= 0)
    80000e54:	02c05363          	blez	a2,80000e7a <safestrcpy+0x2e>
    80000e58:	fff6069b          	addiw	a3,a2,-1
    80000e5c:	1682                	slli	a3,a3,0x20
    80000e5e:	9281                	srli	a3,a3,0x20
    80000e60:	96ae                	add	a3,a3,a1
    80000e62:	87aa                	mv	a5,a0
    return os;
  while(--n > 0 && (*s++ = *t++) != 0)
    80000e64:	00d58963          	beq	a1,a3,80000e76 <safestrcpy+0x2a>
    80000e68:	0585                	addi	a1,a1,1
    80000e6a:	0785                	addi	a5,a5,1
    80000e6c:	fff5c703          	lbu	a4,-1(a1)
    80000e70:	fee78fa3          	sb	a4,-1(a5)
    80000e74:	fb65                	bnez	a4,80000e64 <safestrcpy+0x18>
    ;
  *s = 0;
    80000e76:	00078023          	sb	zero,0(a5)
  return os;
}
    80000e7a:	60a2                	ld	ra,8(sp)
    80000e7c:	6402                	ld	s0,0(sp)
    80000e7e:	0141                	addi	sp,sp,16
    80000e80:	8082                	ret

0000000080000e82 <strlen>:

int
strlen(const char *s)
{
    80000e82:	1141                	addi	sp,sp,-16
    80000e84:	e406                	sd	ra,8(sp)
    80000e86:	e022                	sd	s0,0(sp)
    80000e88:	0800                	addi	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
    80000e8a:	00054783          	lbu	a5,0(a0)
    80000e8e:	cf91                	beqz	a5,80000eaa <strlen+0x28>
    80000e90:	00150793          	addi	a5,a0,1
    80000e94:	86be                	mv	a3,a5
    80000e96:	0785                	addi	a5,a5,1
    80000e98:	fff7c703          	lbu	a4,-1(a5)
    80000e9c:	ff65                	bnez	a4,80000e94 <strlen+0x12>
    80000e9e:	40a6853b          	subw	a0,a3,a0
    ;
  return n;
}
    80000ea2:	60a2                	ld	ra,8(sp)
    80000ea4:	6402                	ld	s0,0(sp)
    80000ea6:	0141                	addi	sp,sp,16
    80000ea8:	8082                	ret
  for(n = 0; s[n]; n++)
    80000eaa:	4501                	li	a0,0
    80000eac:	bfdd                	j	80000ea2 <strlen+0x20>

0000000080000eae <main>:
volatile static int started = 0;

// start() jumps here in supervisor mode on all CPUs.
void
main()
{
    80000eae:	1141                	addi	sp,sp,-16
    80000eb0:	e406                	sd	ra,8(sp)
    80000eb2:	e022                	sd	s0,0(sp)
    80000eb4:	0800                	addi	s0,sp,16
  if(cpuid() == 0){
    80000eb6:	44b000ef          	jal	80001b00 <cpuid>
    virtio_disk_init(); // emulated hard disk
    userinit();      // first user process
    __sync_synchronize();
    started = 1;
  } else {
    while(started == 0)
    80000eba:	00007717          	auipc	a4,0x7
    80000ebe:	b2670713          	addi	a4,a4,-1242 # 800079e0 <started>
  if(cpuid() == 0){
    80000ec2:	c51d                	beqz	a0,80000ef0 <main+0x42>
    while(started == 0)
    80000ec4:	431c                	lw	a5,0(a4)
    80000ec6:	2781                	sext.w	a5,a5
    80000ec8:	dff5                	beqz	a5,80000ec4 <main+0x16>
      ;
    __sync_synchronize();
    80000eca:	0330000f          	fence	rw,rw
    printf("hart %d starting\n", cpuid());
    80000ece:	433000ef          	jal	80001b00 <cpuid>
    80000ed2:	85aa                	mv	a1,a0
    80000ed4:	00006517          	auipc	a0,0x6
    80000ed8:	1bc50513          	addi	a0,a0,444 # 80007090 <etext+0x90>
    80000edc:	e1eff0ef          	jal	800004fa <printf>
    kvminithart();    // turn on paging
    80000ee0:	080000ef          	jal	80000f60 <kvminithart>
    trapinithart();   // install kernel trap vector
    80000ee4:	76e010ef          	jal	80002652 <trapinithart>
    plicinithart();   // ask PLIC for device interrupts
    80000ee8:	7c0040ef          	jal	800056a8 <plicinithart>
  }

  scheduler();        
    80000eec:	0ac010ef          	jal	80001f98 <scheduler>
    consoleinit();
    80000ef0:	d30ff0ef          	jal	80000420 <consoleinit>
    printfinit();
    80000ef4:	96dff0ef          	jal	80000860 <printfinit>
    printf("\n");
    80000ef8:	00006517          	auipc	a0,0x6
    80000efc:	30850513          	addi	a0,a0,776 # 80007200 <etext+0x200>
    80000f00:	dfaff0ef          	jal	800004fa <printf>
    printf("xv6 kernel is booting\n");
    80000f04:	00006517          	auipc	a0,0x6
    80000f08:	17450513          	addi	a0,a0,372 # 80007078 <etext+0x78>
    80000f0c:	deeff0ef          	jal	800004fa <printf>
    printf("\n");
    80000f10:	00006517          	auipc	a0,0x6
    80000f14:	2f050513          	addi	a0,a0,752 # 80007200 <etext+0x200>
    80000f18:	de2ff0ef          	jal	800004fa <printf>
    kinit();         // physical page allocator
    80000f1c:	bf5ff0ef          	jal	80000b10 <kinit>
    kvminit();       // create kernel page table
    80000f20:	2cc000ef          	jal	800011ec <kvminit>
    kvminithart();   // turn on paging
    80000f24:	03c000ef          	jal	80000f60 <kvminithart>
    procinit();      // process table
    80000f28:	32f000ef          	jal	80001a56 <procinit>
    trapinit();      // trap vectors
    80000f2c:	702010ef          	jal	8000262e <trapinit>
    trapinithart();  // install kernel trap vector
    80000f30:	722010ef          	jal	80002652 <trapinithart>
    plicinit();      // set up interrupt controller
    80000f34:	75a040ef          	jal	8000568e <plicinit>
    plicinithart();  // ask PLIC for device interrupts
    80000f38:	770040ef          	jal	800056a8 <plicinithart>
    binit();         // buffer cache
    80000f3c:	5a9010ef          	jal	80002ce4 <binit>
    iinit();         // inode table
    80000f40:	2fa020ef          	jal	8000323a <iinit>
    fileinit();      // file table
    80000f44:	226030ef          	jal	8000416a <fileinit>
    virtio_disk_init(); // emulated hard disk
    80000f48:	051040ef          	jal	80005798 <virtio_disk_init>
    userinit();      // first user process
    80000f4c:	6b3000ef          	jal	80001dfe <userinit>
    __sync_synchronize();
    80000f50:	0330000f          	fence	rw,rw
    started = 1;
    80000f54:	4785                	li	a5,1
    80000f56:	00007717          	auipc	a4,0x7
    80000f5a:	a8f72523          	sw	a5,-1398(a4) # 800079e0 <started>
    80000f5e:	b779                	j	80000eec <main+0x3e>

0000000080000f60 <kvminithart>:

// Switch the current CPU's h/w page table register to
// the kernel's page table, and enable paging.
void
kvminithart()
{
    80000f60:	1141                	addi	sp,sp,-16
    80000f62:	e406                	sd	ra,8(sp)
    80000f64:	e022                	sd	s0,0(sp)
    80000f66:	0800                	addi	s0,sp,16
// flush the TLB.
static inline void
sfence_vma()
{
  // the zero, zero means flush all TLB entries.
  asm volatile("sfence.vma zero, zero");
    80000f68:	12000073          	sfence.vma
  // wait for any previous writes to the page table memory to finish.
  sfence_vma();

  w_satp(MAKE_SATP(kernel_pagetable));
    80000f6c:	00007797          	auipc	a5,0x7
    80000f70:	a7c7b783          	ld	a5,-1412(a5) # 800079e8 <kernel_pagetable>
    80000f74:	83b1                	srli	a5,a5,0xc
    80000f76:	577d                	li	a4,-1
    80000f78:	177e                	slli	a4,a4,0x3f
    80000f7a:	8fd9                	or	a5,a5,a4
  asm volatile("csrw satp, %0" : : "r" (x));
    80000f7c:	18079073          	csrw	satp,a5
  asm volatile("sfence.vma zero, zero");
    80000f80:	12000073          	sfence.vma

  // flush stale entries from the TLB.
  sfence_vma();
}
    80000f84:	60a2                	ld	ra,8(sp)
    80000f86:	6402                	ld	s0,0(sp)
    80000f88:	0141                	addi	sp,sp,16
    80000f8a:	8082                	ret

0000000080000f8c <walk>:
//   21..29 -- 9 bits of level-1 index.
//   12..20 -- 9 bits of level-0 index.
//    0..11 -- 12 bits of byte offset within the page.
pte_t *
walk(pagetable_t pagetable, uint64 va, int alloc)
{
    80000f8c:	7139                	addi	sp,sp,-64
    80000f8e:	fc06                	sd	ra,56(sp)
    80000f90:	f822                	sd	s0,48(sp)
    80000f92:	f426                	sd	s1,40(sp)
    80000f94:	f04a                	sd	s2,32(sp)
    80000f96:	ec4e                	sd	s3,24(sp)
    80000f98:	e852                	sd	s4,16(sp)
    80000f9a:	e456                	sd	s5,8(sp)
    80000f9c:	e05a                	sd	s6,0(sp)
    80000f9e:	0080                	addi	s0,sp,64
    80000fa0:	84aa                	mv	s1,a0
    80000fa2:	89ae                	mv	s3,a1
    80000fa4:	8b32                	mv	s6,a2
  if(va >= MAXVA)
    80000fa6:	57fd                	li	a5,-1
    80000fa8:	83e9                	srli	a5,a5,0x1a
    80000faa:	4a79                	li	s4,30
    panic("walk");

  for(int level = 2; level > 0; level--) {
    80000fac:	4ab1                	li	s5,12
  if(va >= MAXVA)
    80000fae:	04b7e263          	bltu	a5,a1,80000ff2 <walk+0x66>
    pte_t *pte = &pagetable[PX(level, va)];
    80000fb2:	0149d933          	srl	s2,s3,s4
    80000fb6:	1ff97913          	andi	s2,s2,511
    80000fba:	090e                	slli	s2,s2,0x3
    80000fbc:	9926                	add	s2,s2,s1
    if(*pte & PTE_V) {
    80000fbe:	00093483          	ld	s1,0(s2)
    80000fc2:	0014f793          	andi	a5,s1,1
    80000fc6:	cf85                	beqz	a5,80000ffe <walk+0x72>
      pagetable = (pagetable_t)PTE2PA(*pte);
    80000fc8:	80a9                	srli	s1,s1,0xa
    80000fca:	04b2                	slli	s1,s1,0xc
  for(int level = 2; level > 0; level--) {
    80000fcc:	3a5d                	addiw	s4,s4,-9
    80000fce:	ff5a12e3          	bne	s4,s5,80000fb2 <walk+0x26>
        return 0;
      memset(pagetable, 0, PGSIZE);
      *pte = PA2PTE(pagetable) | PTE_V;
    }
  }
  return &pagetable[PX(0, va)];
    80000fd2:	00c9d513          	srli	a0,s3,0xc
    80000fd6:	1ff57513          	andi	a0,a0,511
    80000fda:	050e                	slli	a0,a0,0x3
    80000fdc:	9526                	add	a0,a0,s1
}
    80000fde:	70e2                	ld	ra,56(sp)
    80000fe0:	7442                	ld	s0,48(sp)
    80000fe2:	74a2                	ld	s1,40(sp)
    80000fe4:	7902                	ld	s2,32(sp)
    80000fe6:	69e2                	ld	s3,24(sp)
    80000fe8:	6a42                	ld	s4,16(sp)
    80000fea:	6aa2                	ld	s5,8(sp)
    80000fec:	6b02                	ld	s6,0(sp)
    80000fee:	6121                	addi	sp,sp,64
    80000ff0:	8082                	ret
    panic("walk");
    80000ff2:	00006517          	auipc	a0,0x6
    80000ff6:	0b650513          	addi	a0,a0,182 # 800070a8 <etext+0xa8>
    80000ffa:	82bff0ef          	jal	80000824 <panic>
      if(!alloc || (pagetable = (pde_t*)kalloc()) == 0)
    80000ffe:	020b0263          	beqz	s6,80001022 <walk+0x96>
    80001002:	b43ff0ef          	jal	80000b44 <kalloc>
    80001006:	84aa                	mv	s1,a0
    80001008:	d979                	beqz	a0,80000fde <walk+0x52>
      memset(pagetable, 0, PGSIZE);
    8000100a:	6605                	lui	a2,0x1
    8000100c:	4581                	li	a1,0
    8000100e:	cebff0ef          	jal	80000cf8 <memset>
      *pte = PA2PTE(pagetable) | PTE_V;
    80001012:	00c4d793          	srli	a5,s1,0xc
    80001016:	07aa                	slli	a5,a5,0xa
    80001018:	0017e793          	ori	a5,a5,1
    8000101c:	00f93023          	sd	a5,0(s2)
    80001020:	b775                	j	80000fcc <walk+0x40>
        return 0;
    80001022:	4501                	li	a0,0
    80001024:	bf6d                	j	80000fde <walk+0x52>

0000000080001026 <walkaddr>:
walkaddr(pagetable_t pagetable, uint64 va)
{
  pte_t *pte;
  uint64 pa;

  if(va >= MAXVA)
    80001026:	57fd                	li	a5,-1
    80001028:	83e9                	srli	a5,a5,0x1a
    8000102a:	00b7f463          	bgeu	a5,a1,80001032 <walkaddr+0xc>
    return 0;
    8000102e:	4501                	li	a0,0
    return 0;
  if((*pte & PTE_U) == 0)
    return 0;
  pa = PTE2PA(*pte);
  return pa;
}
    80001030:	8082                	ret
{
    80001032:	1141                	addi	sp,sp,-16
    80001034:	e406                	sd	ra,8(sp)
    80001036:	e022                	sd	s0,0(sp)
    80001038:	0800                	addi	s0,sp,16
  pte = walk(pagetable, va, 0);
    8000103a:	4601                	li	a2,0
    8000103c:	f51ff0ef          	jal	80000f8c <walk>
  if(pte == 0)
    80001040:	c901                	beqz	a0,80001050 <walkaddr+0x2a>
  if((*pte & PTE_V) == 0)
    80001042:	611c                	ld	a5,0(a0)
  if((*pte & PTE_U) == 0)
    80001044:	0117f693          	andi	a3,a5,17
    80001048:	4745                	li	a4,17
    return 0;
    8000104a:	4501                	li	a0,0
  if((*pte & PTE_U) == 0)
    8000104c:	00e68663          	beq	a3,a4,80001058 <walkaddr+0x32>
}
    80001050:	60a2                	ld	ra,8(sp)
    80001052:	6402                	ld	s0,0(sp)
    80001054:	0141                	addi	sp,sp,16
    80001056:	8082                	ret
  pa = PTE2PA(*pte);
    80001058:	83a9                	srli	a5,a5,0xa
    8000105a:	00c79513          	slli	a0,a5,0xc
  return pa;
    8000105e:	bfcd                	j	80001050 <walkaddr+0x2a>

0000000080001060 <mappages>:
// va and size MUST be page-aligned.
// Returns 0 on success, -1 if walk() couldn't
// allocate a needed page-table page.
int
mappages(pagetable_t pagetable, uint64 va, uint64 size, uint64 pa, int perm)
{
    80001060:	715d                	addi	sp,sp,-80
    80001062:	e486                	sd	ra,72(sp)
    80001064:	e0a2                	sd	s0,64(sp)
    80001066:	fc26                	sd	s1,56(sp)
    80001068:	f84a                	sd	s2,48(sp)
    8000106a:	f44e                	sd	s3,40(sp)
    8000106c:	f052                	sd	s4,32(sp)
    8000106e:	ec56                	sd	s5,24(sp)
    80001070:	e85a                	sd	s6,16(sp)
    80001072:	e45e                	sd	s7,8(sp)
    80001074:	0880                	addi	s0,sp,80
  uint64 a, last;
  pte_t *pte;

  if((va % PGSIZE) != 0)
    80001076:	03459793          	slli	a5,a1,0x34
    8000107a:	eba1                	bnez	a5,800010ca <mappages+0x6a>
    8000107c:	8a2a                	mv	s4,a0
    8000107e:	8aba                	mv	s5,a4
    panic("mappages: va not aligned");

  if((size % PGSIZE) != 0)
    80001080:	03461793          	slli	a5,a2,0x34
    80001084:	eba9                	bnez	a5,800010d6 <mappages+0x76>
    panic("mappages: size not aligned");

  if(size == 0)
    80001086:	ce31                	beqz	a2,800010e2 <mappages+0x82>
    panic("mappages: size");
  
  a = va;
  last = va + size - PGSIZE;
    80001088:	80060613          	addi	a2,a2,-2048 # 800 <_entry-0x7ffff800>
    8000108c:	80060613          	addi	a2,a2,-2048
    80001090:	00b60933          	add	s2,a2,a1
  a = va;
    80001094:	84ae                	mv	s1,a1
  for(;;){
    if((pte = walk(pagetable, a, 1)) == 0)
    80001096:	4b05                	li	s6,1
    80001098:	40b689b3          	sub	s3,a3,a1
    if(*pte & PTE_V)
      panic("mappages: remap");
    *pte = PA2PTE(pa) | perm | PTE_V;
    if(a == last)
      break;
    a += PGSIZE;
    8000109c:	6b85                	lui	s7,0x1
    if((pte = walk(pagetable, a, 1)) == 0)
    8000109e:	865a                	mv	a2,s6
    800010a0:	85a6                	mv	a1,s1
    800010a2:	8552                	mv	a0,s4
    800010a4:	ee9ff0ef          	jal	80000f8c <walk>
    800010a8:	c929                	beqz	a0,800010fa <mappages+0x9a>
    if(*pte & PTE_V)
    800010aa:	611c                	ld	a5,0(a0)
    800010ac:	8b85                	andi	a5,a5,1
    800010ae:	e3a1                	bnez	a5,800010ee <mappages+0x8e>
    *pte = PA2PTE(pa) | perm | PTE_V;
    800010b0:	013487b3          	add	a5,s1,s3
    800010b4:	83b1                	srli	a5,a5,0xc
    800010b6:	07aa                	slli	a5,a5,0xa
    800010b8:	0157e7b3          	or	a5,a5,s5
    800010bc:	0017e793          	ori	a5,a5,1
    800010c0:	e11c                	sd	a5,0(a0)
    if(a == last)
    800010c2:	05248863          	beq	s1,s2,80001112 <mappages+0xb2>
    a += PGSIZE;
    800010c6:	94de                	add	s1,s1,s7
    if((pte = walk(pagetable, a, 1)) == 0)
    800010c8:	bfd9                	j	8000109e <mappages+0x3e>
    panic("mappages: va not aligned");
    800010ca:	00006517          	auipc	a0,0x6
    800010ce:	fe650513          	addi	a0,a0,-26 # 800070b0 <etext+0xb0>
    800010d2:	f52ff0ef          	jal	80000824 <panic>
    panic("mappages: size not aligned");
    800010d6:	00006517          	auipc	a0,0x6
    800010da:	ffa50513          	addi	a0,a0,-6 # 800070d0 <etext+0xd0>
    800010de:	f46ff0ef          	jal	80000824 <panic>
    panic("mappages: size");
    800010e2:	00006517          	auipc	a0,0x6
    800010e6:	00e50513          	addi	a0,a0,14 # 800070f0 <etext+0xf0>
    800010ea:	f3aff0ef          	jal	80000824 <panic>
      panic("mappages: remap");
    800010ee:	00006517          	auipc	a0,0x6
    800010f2:	01250513          	addi	a0,a0,18 # 80007100 <etext+0x100>
    800010f6:	f2eff0ef          	jal	80000824 <panic>
      return -1;
    800010fa:	557d                	li	a0,-1
    pa += PGSIZE;
  }
  return 0;
}
    800010fc:	60a6                	ld	ra,72(sp)
    800010fe:	6406                	ld	s0,64(sp)
    80001100:	74e2                	ld	s1,56(sp)
    80001102:	7942                	ld	s2,48(sp)
    80001104:	79a2                	ld	s3,40(sp)
    80001106:	7a02                	ld	s4,32(sp)
    80001108:	6ae2                	ld	s5,24(sp)
    8000110a:	6b42                	ld	s6,16(sp)
    8000110c:	6ba2                	ld	s7,8(sp)
    8000110e:	6161                	addi	sp,sp,80
    80001110:	8082                	ret
  return 0;
    80001112:	4501                	li	a0,0
    80001114:	b7e5                	j	800010fc <mappages+0x9c>

0000000080001116 <kvmmap>:
{
    80001116:	1141                	addi	sp,sp,-16
    80001118:	e406                	sd	ra,8(sp)
    8000111a:	e022                	sd	s0,0(sp)
    8000111c:	0800                	addi	s0,sp,16
    8000111e:	87b6                	mv	a5,a3
  if(mappages(kpgtbl, va, sz, pa, perm) != 0)
    80001120:	86b2                	mv	a3,a2
    80001122:	863e                	mv	a2,a5
    80001124:	f3dff0ef          	jal	80001060 <mappages>
    80001128:	e509                	bnez	a0,80001132 <kvmmap+0x1c>
}
    8000112a:	60a2                	ld	ra,8(sp)
    8000112c:	6402                	ld	s0,0(sp)
    8000112e:	0141                	addi	sp,sp,16
    80001130:	8082                	ret
    panic("kvmmap");
    80001132:	00006517          	auipc	a0,0x6
    80001136:	fde50513          	addi	a0,a0,-34 # 80007110 <etext+0x110>
    8000113a:	eeaff0ef          	jal	80000824 <panic>

000000008000113e <kvmmake>:
{
    8000113e:	1101                	addi	sp,sp,-32
    80001140:	ec06                	sd	ra,24(sp)
    80001142:	e822                	sd	s0,16(sp)
    80001144:	e426                	sd	s1,8(sp)
    80001146:	1000                	addi	s0,sp,32
  kpgtbl = (pagetable_t) kalloc();
    80001148:	9fdff0ef          	jal	80000b44 <kalloc>
    8000114c:	84aa                	mv	s1,a0
  memset(kpgtbl, 0, PGSIZE);
    8000114e:	6605                	lui	a2,0x1
    80001150:	4581                	li	a1,0
    80001152:	ba7ff0ef          	jal	80000cf8 <memset>
  kvmmap(kpgtbl, UART0, UART0, PGSIZE, PTE_R | PTE_W);
    80001156:	4719                	li	a4,6
    80001158:	6685                	lui	a3,0x1
    8000115a:	10000637          	lui	a2,0x10000
    8000115e:	85b2                	mv	a1,a2
    80001160:	8526                	mv	a0,s1
    80001162:	fb5ff0ef          	jal	80001116 <kvmmap>
  kvmmap(kpgtbl, VIRTIO0, VIRTIO0, PGSIZE, PTE_R | PTE_W);
    80001166:	4719                	li	a4,6
    80001168:	6685                	lui	a3,0x1
    8000116a:	10001637          	lui	a2,0x10001
    8000116e:	85b2                	mv	a1,a2
    80001170:	8526                	mv	a0,s1
    80001172:	fa5ff0ef          	jal	80001116 <kvmmap>
  kvmmap(kpgtbl, PLIC, PLIC, 0x4000000, PTE_R | PTE_W);
    80001176:	4719                	li	a4,6
    80001178:	040006b7          	lui	a3,0x4000
    8000117c:	0c000637          	lui	a2,0xc000
    80001180:	85b2                	mv	a1,a2
    80001182:	8526                	mv	a0,s1
    80001184:	f93ff0ef          	jal	80001116 <kvmmap>
  kvmmap(kpgtbl, KERNBASE, KERNBASE, (uint64)etext-KERNBASE, PTE_R | PTE_X);
    80001188:	4729                	li	a4,10
    8000118a:	80006697          	auipc	a3,0x80006
    8000118e:	e7668693          	addi	a3,a3,-394 # 7000 <_entry-0x7fff9000>
    80001192:	4605                	li	a2,1
    80001194:	067e                	slli	a2,a2,0x1f
    80001196:	85b2                	mv	a1,a2
    80001198:	8526                	mv	a0,s1
    8000119a:	f7dff0ef          	jal	80001116 <kvmmap>
  kvmmap(kpgtbl, (uint64)etext, (uint64)etext, PHYSTOP-(uint64)etext, PTE_R | PTE_W);
    8000119e:	4719                	li	a4,6
    800011a0:	00006697          	auipc	a3,0x6
    800011a4:	e6068693          	addi	a3,a3,-416 # 80007000 <etext>
    800011a8:	47c5                	li	a5,17
    800011aa:	07ee                	slli	a5,a5,0x1b
    800011ac:	40d786b3          	sub	a3,a5,a3
    800011b0:	00006617          	auipc	a2,0x6
    800011b4:	e5060613          	addi	a2,a2,-432 # 80007000 <etext>
    800011b8:	85b2                	mv	a1,a2
    800011ba:	8526                	mv	a0,s1
    800011bc:	f5bff0ef          	jal	80001116 <kvmmap>
  kvmmap(kpgtbl, TRAMPOLINE, (uint64)trampoline, PGSIZE, PTE_R | PTE_X);
    800011c0:	4729                	li	a4,10
    800011c2:	6685                	lui	a3,0x1
    800011c4:	00005617          	auipc	a2,0x5
    800011c8:	e3c60613          	addi	a2,a2,-452 # 80006000 <_trampoline>
    800011cc:	040005b7          	lui	a1,0x4000
    800011d0:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    800011d2:	05b2                	slli	a1,a1,0xc
    800011d4:	8526                	mv	a0,s1
    800011d6:	f41ff0ef          	jal	80001116 <kvmmap>
  proc_mapstacks(kpgtbl);
    800011da:	8526                	mv	a0,s1
    800011dc:	7e2000ef          	jal	800019be <proc_mapstacks>
}
    800011e0:	8526                	mv	a0,s1
    800011e2:	60e2                	ld	ra,24(sp)
    800011e4:	6442                	ld	s0,16(sp)
    800011e6:	64a2                	ld	s1,8(sp)
    800011e8:	6105                	addi	sp,sp,32
    800011ea:	8082                	ret

00000000800011ec <kvminit>:
{
    800011ec:	1141                	addi	sp,sp,-16
    800011ee:	e406                	sd	ra,8(sp)
    800011f0:	e022                	sd	s0,0(sp)
    800011f2:	0800                	addi	s0,sp,16
  kernel_pagetable = kvmmake();
    800011f4:	f4bff0ef          	jal	8000113e <kvmmake>
    800011f8:	00006797          	auipc	a5,0x6
    800011fc:	7ea7b823          	sd	a0,2032(a5) # 800079e8 <kernel_pagetable>
}
    80001200:	60a2                	ld	ra,8(sp)
    80001202:	6402                	ld	s0,0(sp)
    80001204:	0141                	addi	sp,sp,16
    80001206:	8082                	ret

0000000080001208 <uvmcreate>:

// create an empty user page table.
// returns 0 if out of memory.
pagetable_t
uvmcreate()
{
    80001208:	1101                	addi	sp,sp,-32
    8000120a:	ec06                	sd	ra,24(sp)
    8000120c:	e822                	sd	s0,16(sp)
    8000120e:	e426                	sd	s1,8(sp)
    80001210:	1000                	addi	s0,sp,32
  pagetable_t pagetable;
  pagetable = (pagetable_t) kalloc();
    80001212:	933ff0ef          	jal	80000b44 <kalloc>
    80001216:	84aa                	mv	s1,a0
  if(pagetable == 0)
    80001218:	c509                	beqz	a0,80001222 <uvmcreate+0x1a>
    return 0;
  memset(pagetable, 0, PGSIZE);
    8000121a:	6605                	lui	a2,0x1
    8000121c:	4581                	li	a1,0
    8000121e:	adbff0ef          	jal	80000cf8 <memset>
  return pagetable;
}
    80001222:	8526                	mv	a0,s1
    80001224:	60e2                	ld	ra,24(sp)
    80001226:	6442                	ld	s0,16(sp)
    80001228:	64a2                	ld	s1,8(sp)
    8000122a:	6105                	addi	sp,sp,32
    8000122c:	8082                	ret

000000008000122e <uvmunmap>:
// Remove npages of mappings starting from va. va must be
// page-aligned. It's OK if the mappings don't exist.
// Optionally free the physical memory.
void
uvmunmap(pagetable_t pagetable, uint64 va, uint64 npages, int do_free)
{
    8000122e:	7139                	addi	sp,sp,-64
    80001230:	fc06                	sd	ra,56(sp)
    80001232:	f822                	sd	s0,48(sp)
    80001234:	0080                	addi	s0,sp,64
  uint64 a;
  pte_t *pte;

  if((va % PGSIZE) != 0)
    80001236:	03459793          	slli	a5,a1,0x34
    8000123a:	e38d                	bnez	a5,8000125c <uvmunmap+0x2e>
    8000123c:	f04a                	sd	s2,32(sp)
    8000123e:	ec4e                	sd	s3,24(sp)
    80001240:	e852                	sd	s4,16(sp)
    80001242:	e456                	sd	s5,8(sp)
    80001244:	e05a                	sd	s6,0(sp)
    80001246:	8a2a                	mv	s4,a0
    80001248:	892e                	mv	s2,a1
    8000124a:	8ab6                	mv	s5,a3
    panic("uvmunmap: not aligned");

  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    8000124c:	0632                	slli	a2,a2,0xc
    8000124e:	00b609b3          	add	s3,a2,a1
    80001252:	6b05                	lui	s6,0x1
    80001254:	0535f963          	bgeu	a1,s3,800012a6 <uvmunmap+0x78>
    80001258:	f426                	sd	s1,40(sp)
    8000125a:	a015                	j	8000127e <uvmunmap+0x50>
    8000125c:	f426                	sd	s1,40(sp)
    8000125e:	f04a                	sd	s2,32(sp)
    80001260:	ec4e                	sd	s3,24(sp)
    80001262:	e852                	sd	s4,16(sp)
    80001264:	e456                	sd	s5,8(sp)
    80001266:	e05a                	sd	s6,0(sp)
    panic("uvmunmap: not aligned");
    80001268:	00006517          	auipc	a0,0x6
    8000126c:	eb050513          	addi	a0,a0,-336 # 80007118 <etext+0x118>
    80001270:	db4ff0ef          	jal	80000824 <panic>
      continue;
    if(do_free){
      uint64 pa = PTE2PA(*pte);
      kfree((void*)pa);
    }
    *pte = 0;
    80001274:	0004b023          	sd	zero,0(s1)
  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    80001278:	995a                	add	s2,s2,s6
    8000127a:	03397563          	bgeu	s2,s3,800012a4 <uvmunmap+0x76>
    if((pte = walk(pagetable, a, 0)) == 0) // leaf page table entry allocated?
    8000127e:	4601                	li	a2,0
    80001280:	85ca                	mv	a1,s2
    80001282:	8552                	mv	a0,s4
    80001284:	d09ff0ef          	jal	80000f8c <walk>
    80001288:	84aa                	mv	s1,a0
    8000128a:	d57d                	beqz	a0,80001278 <uvmunmap+0x4a>
    if((*pte & PTE_V) == 0)  // has physical page been allocated?
    8000128c:	611c                	ld	a5,0(a0)
    8000128e:	0017f713          	andi	a4,a5,1
    80001292:	d37d                	beqz	a4,80001278 <uvmunmap+0x4a>
    if(do_free){
    80001294:	fe0a80e3          	beqz	s5,80001274 <uvmunmap+0x46>
      uint64 pa = PTE2PA(*pte);
    80001298:	83a9                	srli	a5,a5,0xa
      kfree((void*)pa);
    8000129a:	00c79513          	slli	a0,a5,0xc
    8000129e:	fbeff0ef          	jal	80000a5c <kfree>
    800012a2:	bfc9                	j	80001274 <uvmunmap+0x46>
    800012a4:	74a2                	ld	s1,40(sp)
    800012a6:	7902                	ld	s2,32(sp)
    800012a8:	69e2                	ld	s3,24(sp)
    800012aa:	6a42                	ld	s4,16(sp)
    800012ac:	6aa2                	ld	s5,8(sp)
    800012ae:	6b02                	ld	s6,0(sp)
  }
}
    800012b0:	70e2                	ld	ra,56(sp)
    800012b2:	7442                	ld	s0,48(sp)
    800012b4:	6121                	addi	sp,sp,64
    800012b6:	8082                	ret

00000000800012b8 <uvmdealloc>:
// newsz.  oldsz and newsz need not be page-aligned, nor does newsz
// need to be less than oldsz.  oldsz can be larger than the actual
// process size.  Returns the new process size.
uint64
uvmdealloc(pagetable_t pagetable, uint64 oldsz, uint64 newsz)
{
    800012b8:	1101                	addi	sp,sp,-32
    800012ba:	ec06                	sd	ra,24(sp)
    800012bc:	e822                	sd	s0,16(sp)
    800012be:	e426                	sd	s1,8(sp)
    800012c0:	1000                	addi	s0,sp,32
  if(newsz >= oldsz)
    return oldsz;
    800012c2:	84ae                	mv	s1,a1
  if(newsz >= oldsz)
    800012c4:	00b67d63          	bgeu	a2,a1,800012de <uvmdealloc+0x26>
    800012c8:	84b2                	mv	s1,a2

  if(PGROUNDUP(newsz) < PGROUNDUP(oldsz)){
    800012ca:	6785                	lui	a5,0x1
    800012cc:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    800012ce:	00f60733          	add	a4,a2,a5
    800012d2:	76fd                	lui	a3,0xfffff
    800012d4:	8f75                	and	a4,a4,a3
    800012d6:	97ae                	add	a5,a5,a1
    800012d8:	8ff5                	and	a5,a5,a3
    800012da:	00f76863          	bltu	a4,a5,800012ea <uvmdealloc+0x32>
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
  }

  return newsz;
}
    800012de:	8526                	mv	a0,s1
    800012e0:	60e2                	ld	ra,24(sp)
    800012e2:	6442                	ld	s0,16(sp)
    800012e4:	64a2                	ld	s1,8(sp)
    800012e6:	6105                	addi	sp,sp,32
    800012e8:	8082                	ret
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    800012ea:	8f99                	sub	a5,a5,a4
    800012ec:	83b1                	srli	a5,a5,0xc
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
    800012ee:	4685                	li	a3,1
    800012f0:	0007861b          	sext.w	a2,a5
    800012f4:	85ba                	mv	a1,a4
    800012f6:	f39ff0ef          	jal	8000122e <uvmunmap>
    800012fa:	b7d5                	j	800012de <uvmdealloc+0x26>

00000000800012fc <uvmalloc>:
  if(newsz < oldsz)
    800012fc:	0ab66163          	bltu	a2,a1,8000139e <uvmalloc+0xa2>
{
    80001300:	715d                	addi	sp,sp,-80
    80001302:	e486                	sd	ra,72(sp)
    80001304:	e0a2                	sd	s0,64(sp)
    80001306:	f84a                	sd	s2,48(sp)
    80001308:	f052                	sd	s4,32(sp)
    8000130a:	ec56                	sd	s5,24(sp)
    8000130c:	e45e                	sd	s7,8(sp)
    8000130e:	0880                	addi	s0,sp,80
    80001310:	8aaa                	mv	s5,a0
    80001312:	8a32                	mv	s4,a2
  oldsz = PGROUNDUP(oldsz);
    80001314:	6785                	lui	a5,0x1
    80001316:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    80001318:	95be                	add	a1,a1,a5
    8000131a:	77fd                	lui	a5,0xfffff
    8000131c:	00f5f933          	and	s2,a1,a5
    80001320:	8bca                	mv	s7,s2
  for(a = oldsz; a < newsz; a += PGSIZE){
    80001322:	08c97063          	bgeu	s2,a2,800013a2 <uvmalloc+0xa6>
    80001326:	fc26                	sd	s1,56(sp)
    80001328:	f44e                	sd	s3,40(sp)
    8000132a:	e85a                	sd	s6,16(sp)
    memset(mem, 0, PGSIZE);
    8000132c:	6985                	lui	s3,0x1
    if(mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R|PTE_U|xperm) != 0){
    8000132e:	0126eb13          	ori	s6,a3,18
    mem = kalloc();
    80001332:	813ff0ef          	jal	80000b44 <kalloc>
    80001336:	84aa                	mv	s1,a0
    if(mem == 0){
    80001338:	c50d                	beqz	a0,80001362 <uvmalloc+0x66>
    memset(mem, 0, PGSIZE);
    8000133a:	864e                	mv	a2,s3
    8000133c:	4581                	li	a1,0
    8000133e:	9bbff0ef          	jal	80000cf8 <memset>
    if(mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R|PTE_U|xperm) != 0){
    80001342:	875a                	mv	a4,s6
    80001344:	86a6                	mv	a3,s1
    80001346:	864e                	mv	a2,s3
    80001348:	85ca                	mv	a1,s2
    8000134a:	8556                	mv	a0,s5
    8000134c:	d15ff0ef          	jal	80001060 <mappages>
    80001350:	e915                	bnez	a0,80001384 <uvmalloc+0x88>
  for(a = oldsz; a < newsz; a += PGSIZE){
    80001352:	994e                	add	s2,s2,s3
    80001354:	fd496fe3          	bltu	s2,s4,80001332 <uvmalloc+0x36>
  return newsz;
    80001358:	8552                	mv	a0,s4
    8000135a:	74e2                	ld	s1,56(sp)
    8000135c:	79a2                	ld	s3,40(sp)
    8000135e:	6b42                	ld	s6,16(sp)
    80001360:	a811                	j	80001374 <uvmalloc+0x78>
      uvmdealloc(pagetable, a, oldsz);
    80001362:	865e                	mv	a2,s7
    80001364:	85ca                	mv	a1,s2
    80001366:	8556                	mv	a0,s5
    80001368:	f51ff0ef          	jal	800012b8 <uvmdealloc>
      return 0;
    8000136c:	4501                	li	a0,0
    8000136e:	74e2                	ld	s1,56(sp)
    80001370:	79a2                	ld	s3,40(sp)
    80001372:	6b42                	ld	s6,16(sp)
}
    80001374:	60a6                	ld	ra,72(sp)
    80001376:	6406                	ld	s0,64(sp)
    80001378:	7942                	ld	s2,48(sp)
    8000137a:	7a02                	ld	s4,32(sp)
    8000137c:	6ae2                	ld	s5,24(sp)
    8000137e:	6ba2                	ld	s7,8(sp)
    80001380:	6161                	addi	sp,sp,80
    80001382:	8082                	ret
      kfree(mem);
    80001384:	8526                	mv	a0,s1
    80001386:	ed6ff0ef          	jal	80000a5c <kfree>
      uvmdealloc(pagetable, a, oldsz);
    8000138a:	865e                	mv	a2,s7
    8000138c:	85ca                	mv	a1,s2
    8000138e:	8556                	mv	a0,s5
    80001390:	f29ff0ef          	jal	800012b8 <uvmdealloc>
      return 0;
    80001394:	4501                	li	a0,0
    80001396:	74e2                	ld	s1,56(sp)
    80001398:	79a2                	ld	s3,40(sp)
    8000139a:	6b42                	ld	s6,16(sp)
    8000139c:	bfe1                	j	80001374 <uvmalloc+0x78>
    return oldsz;
    8000139e:	852e                	mv	a0,a1
}
    800013a0:	8082                	ret
  return newsz;
    800013a2:	8532                	mv	a0,a2
    800013a4:	bfc1                	j	80001374 <uvmalloc+0x78>

00000000800013a6 <freewalk>:

// Recursively free page-table pages.
// All leaf mappings must already have been removed.
void
freewalk(pagetable_t pagetable)
{
    800013a6:	7179                	addi	sp,sp,-48
    800013a8:	f406                	sd	ra,40(sp)
    800013aa:	f022                	sd	s0,32(sp)
    800013ac:	ec26                	sd	s1,24(sp)
    800013ae:	e84a                	sd	s2,16(sp)
    800013b0:	e44e                	sd	s3,8(sp)
    800013b2:	1800                	addi	s0,sp,48
    800013b4:	89aa                	mv	s3,a0
  // there are 2^9 = 512 PTEs in a page table.
  for(int i = 0; i < 512; i++){
    800013b6:	84aa                	mv	s1,a0
    800013b8:	6905                	lui	s2,0x1
    800013ba:	992a                	add	s2,s2,a0
    800013bc:	a811                	j	800013d0 <freewalk+0x2a>
      // this PTE points to a lower-level page table.
      uint64 child = PTE2PA(pte);
      freewalk((pagetable_t)child);
      pagetable[i] = 0;
    } else if(pte & PTE_V){
      panic("freewalk: leaf");
    800013be:	00006517          	auipc	a0,0x6
    800013c2:	d7250513          	addi	a0,a0,-654 # 80007130 <etext+0x130>
    800013c6:	c5eff0ef          	jal	80000824 <panic>
  for(int i = 0; i < 512; i++){
    800013ca:	04a1                	addi	s1,s1,8
    800013cc:	03248163          	beq	s1,s2,800013ee <freewalk+0x48>
    pte_t pte = pagetable[i];
    800013d0:	609c                	ld	a5,0(s1)
    if((pte & PTE_V) && (pte & (PTE_R|PTE_W|PTE_X)) == 0){
    800013d2:	0017f713          	andi	a4,a5,1
    800013d6:	db75                	beqz	a4,800013ca <freewalk+0x24>
    800013d8:	00e7f713          	andi	a4,a5,14
    800013dc:	f36d                	bnez	a4,800013be <freewalk+0x18>
      uint64 child = PTE2PA(pte);
    800013de:	83a9                	srli	a5,a5,0xa
      freewalk((pagetable_t)child);
    800013e0:	00c79513          	slli	a0,a5,0xc
    800013e4:	fc3ff0ef          	jal	800013a6 <freewalk>
      pagetable[i] = 0;
    800013e8:	0004b023          	sd	zero,0(s1)
    if((pte & PTE_V) && (pte & (PTE_R|PTE_W|PTE_X)) == 0){
    800013ec:	bff9                	j	800013ca <freewalk+0x24>
    }
  }
  kfree((void*)pagetable);
    800013ee:	854e                	mv	a0,s3
    800013f0:	e6cff0ef          	jal	80000a5c <kfree>
}
    800013f4:	70a2                	ld	ra,40(sp)
    800013f6:	7402                	ld	s0,32(sp)
    800013f8:	64e2                	ld	s1,24(sp)
    800013fa:	6942                	ld	s2,16(sp)
    800013fc:	69a2                	ld	s3,8(sp)
    800013fe:	6145                	addi	sp,sp,48
    80001400:	8082                	ret

0000000080001402 <uvmfree>:

// Free user memory pages,
// then free page-table pages.
void
uvmfree(pagetable_t pagetable, uint64 sz)
{
    80001402:	1101                	addi	sp,sp,-32
    80001404:	ec06                	sd	ra,24(sp)
    80001406:	e822                	sd	s0,16(sp)
    80001408:	e426                	sd	s1,8(sp)
    8000140a:	1000                	addi	s0,sp,32
    8000140c:	84aa                	mv	s1,a0
  if(sz > 0)
    8000140e:	e989                	bnez	a1,80001420 <uvmfree+0x1e>
    uvmunmap(pagetable, 0, PGROUNDUP(sz)/PGSIZE, 1);
  freewalk(pagetable);
    80001410:	8526                	mv	a0,s1
    80001412:	f95ff0ef          	jal	800013a6 <freewalk>
}
    80001416:	60e2                	ld	ra,24(sp)
    80001418:	6442                	ld	s0,16(sp)
    8000141a:	64a2                	ld	s1,8(sp)
    8000141c:	6105                	addi	sp,sp,32
    8000141e:	8082                	ret
    uvmunmap(pagetable, 0, PGROUNDUP(sz)/PGSIZE, 1);
    80001420:	6785                	lui	a5,0x1
    80001422:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    80001424:	95be                	add	a1,a1,a5
    80001426:	4685                	li	a3,1
    80001428:	00c5d613          	srli	a2,a1,0xc
    8000142c:	4581                	li	a1,0
    8000142e:	e01ff0ef          	jal	8000122e <uvmunmap>
    80001432:	bff9                	j	80001410 <uvmfree+0xe>

0000000080001434 <uvmcopy>:
  pte_t *pte;
  uint64 pa, i;
  uint flags;
  char *mem;

  for(i = 0; i < sz; i += PGSIZE){
    80001434:	ca59                	beqz	a2,800014ca <uvmcopy+0x96>
{
    80001436:	715d                	addi	sp,sp,-80
    80001438:	e486                	sd	ra,72(sp)
    8000143a:	e0a2                	sd	s0,64(sp)
    8000143c:	fc26                	sd	s1,56(sp)
    8000143e:	f84a                	sd	s2,48(sp)
    80001440:	f44e                	sd	s3,40(sp)
    80001442:	f052                	sd	s4,32(sp)
    80001444:	ec56                	sd	s5,24(sp)
    80001446:	e85a                	sd	s6,16(sp)
    80001448:	e45e                	sd	s7,8(sp)
    8000144a:	0880                	addi	s0,sp,80
    8000144c:	8b2a                	mv	s6,a0
    8000144e:	8bae                	mv	s7,a1
    80001450:	8ab2                	mv	s5,a2
  for(i = 0; i < sz; i += PGSIZE){
    80001452:	4481                	li	s1,0
      continue;   // physical page hasn't been allocated
    pa = PTE2PA(*pte);
    flags = PTE_FLAGS(*pte);
    if((mem = kalloc()) == 0)
      goto err;
    memmove(mem, (char*)pa, PGSIZE);
    80001454:	6a05                	lui	s4,0x1
    80001456:	a021                	j	8000145e <uvmcopy+0x2a>
  for(i = 0; i < sz; i += PGSIZE){
    80001458:	94d2                	add	s1,s1,s4
    8000145a:	0554fc63          	bgeu	s1,s5,800014b2 <uvmcopy+0x7e>
    if((pte = walk(old, i, 0)) == 0)
    8000145e:	4601                	li	a2,0
    80001460:	85a6                	mv	a1,s1
    80001462:	855a                	mv	a0,s6
    80001464:	b29ff0ef          	jal	80000f8c <walk>
    80001468:	d965                	beqz	a0,80001458 <uvmcopy+0x24>
    if((*pte & PTE_V) == 0)
    8000146a:	00053983          	ld	s3,0(a0)
    8000146e:	0019f793          	andi	a5,s3,1
    80001472:	d3fd                	beqz	a5,80001458 <uvmcopy+0x24>
    if((mem = kalloc()) == 0)
    80001474:	ed0ff0ef          	jal	80000b44 <kalloc>
    80001478:	892a                	mv	s2,a0
    8000147a:	c11d                	beqz	a0,800014a0 <uvmcopy+0x6c>
    pa = PTE2PA(*pte);
    8000147c:	00a9d593          	srli	a1,s3,0xa
    memmove(mem, (char*)pa, PGSIZE);
    80001480:	8652                	mv	a2,s4
    80001482:	05b2                	slli	a1,a1,0xc
    80001484:	8d5ff0ef          	jal	80000d58 <memmove>
    if(mappages(new, i, PGSIZE, (uint64)mem, flags) != 0){
    80001488:	3ff9f713          	andi	a4,s3,1023
    8000148c:	86ca                	mv	a3,s2
    8000148e:	8652                	mv	a2,s4
    80001490:	85a6                	mv	a1,s1
    80001492:	855e                	mv	a0,s7
    80001494:	bcdff0ef          	jal	80001060 <mappages>
    80001498:	d161                	beqz	a0,80001458 <uvmcopy+0x24>
      kfree(mem);
    8000149a:	854a                	mv	a0,s2
    8000149c:	dc0ff0ef          	jal	80000a5c <kfree>
    }
  }
  return 0;

 err:
  uvmunmap(new, 0, i / PGSIZE, 1);
    800014a0:	4685                	li	a3,1
    800014a2:	00c4d613          	srli	a2,s1,0xc
    800014a6:	4581                	li	a1,0
    800014a8:	855e                	mv	a0,s7
    800014aa:	d85ff0ef          	jal	8000122e <uvmunmap>
  return -1;
    800014ae:	557d                	li	a0,-1
    800014b0:	a011                	j	800014b4 <uvmcopy+0x80>
  return 0;
    800014b2:	4501                	li	a0,0
}
    800014b4:	60a6                	ld	ra,72(sp)
    800014b6:	6406                	ld	s0,64(sp)
    800014b8:	74e2                	ld	s1,56(sp)
    800014ba:	7942                	ld	s2,48(sp)
    800014bc:	79a2                	ld	s3,40(sp)
    800014be:	7a02                	ld	s4,32(sp)
    800014c0:	6ae2                	ld	s5,24(sp)
    800014c2:	6b42                	ld	s6,16(sp)
    800014c4:	6ba2                	ld	s7,8(sp)
    800014c6:	6161                	addi	sp,sp,80
    800014c8:	8082                	ret
  return 0;
    800014ca:	4501                	li	a0,0
}
    800014cc:	8082                	ret

00000000800014ce <uvmclear>:

// mark a PTE invalid for user access.
// used by exec for the user stack guard page.
void
uvmclear(pagetable_t pagetable, uint64 va)
{
    800014ce:	1141                	addi	sp,sp,-16
    800014d0:	e406                	sd	ra,8(sp)
    800014d2:	e022                	sd	s0,0(sp)
    800014d4:	0800                	addi	s0,sp,16
  pte_t *pte;
  
  pte = walk(pagetable, va, 0);
    800014d6:	4601                	li	a2,0
    800014d8:	ab5ff0ef          	jal	80000f8c <walk>
  if(pte == 0)
    800014dc:	c901                	beqz	a0,800014ec <uvmclear+0x1e>
    panic("uvmclear");
  *pte &= ~PTE_U;
    800014de:	611c                	ld	a5,0(a0)
    800014e0:	9bbd                	andi	a5,a5,-17
    800014e2:	e11c                	sd	a5,0(a0)
}
    800014e4:	60a2                	ld	ra,8(sp)
    800014e6:	6402                	ld	s0,0(sp)
    800014e8:	0141                	addi	sp,sp,16
    800014ea:	8082                	ret
    panic("uvmclear");
    800014ec:	00006517          	auipc	a0,0x6
    800014f0:	c5450513          	addi	a0,a0,-940 # 80007140 <etext+0x140>
    800014f4:	b30ff0ef          	jal	80000824 <panic>

00000000800014f8 <copyinstr>:
copyinstr(pagetable_t pagetable, char *dst, uint64 srcva, uint64 max)
{
  uint64 n, va0, pa0;
  int got_null = 0;

  while(got_null == 0 && max > 0){
    800014f8:	cac5                	beqz	a3,800015a8 <copyinstr+0xb0>
{
    800014fa:	715d                	addi	sp,sp,-80
    800014fc:	e486                	sd	ra,72(sp)
    800014fe:	e0a2                	sd	s0,64(sp)
    80001500:	fc26                	sd	s1,56(sp)
    80001502:	f84a                	sd	s2,48(sp)
    80001504:	f44e                	sd	s3,40(sp)
    80001506:	f052                	sd	s4,32(sp)
    80001508:	ec56                	sd	s5,24(sp)
    8000150a:	e85a                	sd	s6,16(sp)
    8000150c:	e45e                	sd	s7,8(sp)
    8000150e:	0880                	addi	s0,sp,80
    80001510:	8aaa                	mv	s5,a0
    80001512:	84ae                	mv	s1,a1
    80001514:	8bb2                	mv	s7,a2
    80001516:	89b6                	mv	s3,a3
    va0 = PGROUNDDOWN(srcva);
    80001518:	7b7d                	lui	s6,0xfffff
    pa0 = walkaddr(pagetable, va0);
    if(pa0 == 0)
      return -1;
    n = PGSIZE - (srcva - va0);
    8000151a:	6a05                	lui	s4,0x1
    8000151c:	a82d                	j	80001556 <copyinstr+0x5e>
      n = max;

    char *p = (char *) (pa0 + (srcva - va0));
    while(n > 0){
      if(*p == '\0'){
        *dst = '\0';
    8000151e:	00078023          	sb	zero,0(a5)
        got_null = 1;
    80001522:	4785                	li	a5,1
      dst++;
    }

    srcva = va0 + PGSIZE;
  }
  if(got_null){
    80001524:	0017c793          	xori	a5,a5,1
    80001528:	40f0053b          	negw	a0,a5
    return 0;
  } else {
    return -1;
  }
}
    8000152c:	60a6                	ld	ra,72(sp)
    8000152e:	6406                	ld	s0,64(sp)
    80001530:	74e2                	ld	s1,56(sp)
    80001532:	7942                	ld	s2,48(sp)
    80001534:	79a2                	ld	s3,40(sp)
    80001536:	7a02                	ld	s4,32(sp)
    80001538:	6ae2                	ld	s5,24(sp)
    8000153a:	6b42                	ld	s6,16(sp)
    8000153c:	6ba2                	ld	s7,8(sp)
    8000153e:	6161                	addi	sp,sp,80
    80001540:	8082                	ret
    80001542:	fff98713          	addi	a4,s3,-1 # fff <_entry-0x7ffff001>
    80001546:	9726                	add	a4,a4,s1
      --max;
    80001548:	40b709b3          	sub	s3,a4,a1
    srcva = va0 + PGSIZE;
    8000154c:	01490bb3          	add	s7,s2,s4
  while(got_null == 0 && max > 0){
    80001550:	04e58463          	beq	a1,a4,80001598 <copyinstr+0xa0>
{
    80001554:	84be                	mv	s1,a5
    va0 = PGROUNDDOWN(srcva);
    80001556:	016bf933          	and	s2,s7,s6
    pa0 = walkaddr(pagetable, va0);
    8000155a:	85ca                	mv	a1,s2
    8000155c:	8556                	mv	a0,s5
    8000155e:	ac9ff0ef          	jal	80001026 <walkaddr>
    if(pa0 == 0)
    80001562:	cd0d                	beqz	a0,8000159c <copyinstr+0xa4>
    n = PGSIZE - (srcva - va0);
    80001564:	417906b3          	sub	a3,s2,s7
    80001568:	96d2                	add	a3,a3,s4
    if(n > max)
    8000156a:	00d9f363          	bgeu	s3,a3,80001570 <copyinstr+0x78>
    8000156e:	86ce                	mv	a3,s3
    while(n > 0){
    80001570:	ca85                	beqz	a3,800015a0 <copyinstr+0xa8>
    char *p = (char *) (pa0 + (srcva - va0));
    80001572:	01750633          	add	a2,a0,s7
    80001576:	41260633          	sub	a2,a2,s2
    8000157a:	87a6                	mv	a5,s1
      if(*p == '\0'){
    8000157c:	8e05                	sub	a2,a2,s1
    while(n > 0){
    8000157e:	96a6                	add	a3,a3,s1
    80001580:	85be                	mv	a1,a5
      if(*p == '\0'){
    80001582:	00f60733          	add	a4,a2,a5
    80001586:	00074703          	lbu	a4,0(a4)
    8000158a:	db51                	beqz	a4,8000151e <copyinstr+0x26>
        *dst = *p;
    8000158c:	00e78023          	sb	a4,0(a5)
      dst++;
    80001590:	0785                	addi	a5,a5,1
    while(n > 0){
    80001592:	fed797e3          	bne	a5,a3,80001580 <copyinstr+0x88>
    80001596:	b775                	j	80001542 <copyinstr+0x4a>
    80001598:	4781                	li	a5,0
    8000159a:	b769                	j	80001524 <copyinstr+0x2c>
      return -1;
    8000159c:	557d                	li	a0,-1
    8000159e:	b779                	j	8000152c <copyinstr+0x34>
    srcva = va0 + PGSIZE;
    800015a0:	6b85                	lui	s7,0x1
    800015a2:	9bca                	add	s7,s7,s2
    800015a4:	87a6                	mv	a5,s1
    800015a6:	b77d                	j	80001554 <copyinstr+0x5c>
  int got_null = 0;
    800015a8:	4781                	li	a5,0
  if(got_null){
    800015aa:	0017c793          	xori	a5,a5,1
    800015ae:	40f0053b          	negw	a0,a5
}
    800015b2:	8082                	ret

00000000800015b4 <ismapped>:
  return mem;
}

int
ismapped(pagetable_t pagetable, uint64 va)
{
    800015b4:	1141                	addi	sp,sp,-16
    800015b6:	e406                	sd	ra,8(sp)
    800015b8:	e022                	sd	s0,0(sp)
    800015ba:	0800                	addi	s0,sp,16
  pte_t *pte = walk(pagetable, va, 0);
    800015bc:	4601                	li	a2,0
    800015be:	9cfff0ef          	jal	80000f8c <walk>
  if (pte == 0) {
    800015c2:	c119                	beqz	a0,800015c8 <ismapped+0x14>
    return 0;
  }
  if (*pte & PTE_V){
    800015c4:	6108                	ld	a0,0(a0)
    800015c6:	8905                	andi	a0,a0,1
    return 1;
  }
  return 0;
}
    800015c8:	60a2                	ld	ra,8(sp)
    800015ca:	6402                	ld	s0,0(sp)
    800015cc:	0141                	addi	sp,sp,16
    800015ce:	8082                	ret

00000000800015d0 <vmfault>:
{
    800015d0:	7179                	addi	sp,sp,-48
    800015d2:	f406                	sd	ra,40(sp)
    800015d4:	f022                	sd	s0,32(sp)
    800015d6:	e84a                	sd	s2,16(sp)
    800015d8:	e44e                	sd	s3,8(sp)
    800015da:	1800                	addi	s0,sp,48
    800015dc:	89aa                	mv	s3,a0
    800015de:	892e                	mv	s2,a1
  struct proc *p = myproc();
    800015e0:	554000ef          	jal	80001b34 <myproc>
  if (va >= p->sz)
    800015e4:	653c                	ld	a5,72(a0)
    800015e6:	00f96a63          	bltu	s2,a5,800015fa <vmfault+0x2a>
    return 0;
    800015ea:	4981                	li	s3,0
}
    800015ec:	854e                	mv	a0,s3
    800015ee:	70a2                	ld	ra,40(sp)
    800015f0:	7402                	ld	s0,32(sp)
    800015f2:	6942                	ld	s2,16(sp)
    800015f4:	69a2                	ld	s3,8(sp)
    800015f6:	6145                	addi	sp,sp,48
    800015f8:	8082                	ret
    800015fa:	ec26                	sd	s1,24(sp)
    800015fc:	e052                	sd	s4,0(sp)
    800015fe:	84aa                	mv	s1,a0
  va = PGROUNDDOWN(va);
    80001600:	77fd                	lui	a5,0xfffff
    80001602:	00f97a33          	and	s4,s2,a5
  if(ismapped(pagetable, va)) {
    80001606:	85d2                	mv	a1,s4
    80001608:	854e                	mv	a0,s3
    8000160a:	fabff0ef          	jal	800015b4 <ismapped>
    return 0;
    8000160e:	4981                	li	s3,0
  if(ismapped(pagetable, va)) {
    80001610:	c501                	beqz	a0,80001618 <vmfault+0x48>
    80001612:	64e2                	ld	s1,24(sp)
    80001614:	6a02                	ld	s4,0(sp)
    80001616:	bfd9                	j	800015ec <vmfault+0x1c>
  mem = (uint64) kalloc();
    80001618:	d2cff0ef          	jal	80000b44 <kalloc>
    8000161c:	892a                	mv	s2,a0
  if(mem == 0)
    8000161e:	c905                	beqz	a0,8000164e <vmfault+0x7e>
  mem = (uint64) kalloc();
    80001620:	89aa                	mv	s3,a0
  memset((void *) mem, 0, PGSIZE);
    80001622:	6605                	lui	a2,0x1
    80001624:	4581                	li	a1,0
    80001626:	ed2ff0ef          	jal	80000cf8 <memset>
  if (mappages(p->pagetable, va, PGSIZE, mem, PTE_W|PTE_U|PTE_R) != 0) {
    8000162a:	4759                	li	a4,22
    8000162c:	86ca                	mv	a3,s2
    8000162e:	6605                	lui	a2,0x1
    80001630:	85d2                	mv	a1,s4
    80001632:	68a8                	ld	a0,80(s1)
    80001634:	a2dff0ef          	jal	80001060 <mappages>
    80001638:	e501                	bnez	a0,80001640 <vmfault+0x70>
    8000163a:	64e2                	ld	s1,24(sp)
    8000163c:	6a02                	ld	s4,0(sp)
    8000163e:	b77d                	j	800015ec <vmfault+0x1c>
    kfree((void *)mem);
    80001640:	854a                	mv	a0,s2
    80001642:	c1aff0ef          	jal	80000a5c <kfree>
    return 0;
    80001646:	4981                	li	s3,0
    80001648:	64e2                	ld	s1,24(sp)
    8000164a:	6a02                	ld	s4,0(sp)
    8000164c:	b745                	j	800015ec <vmfault+0x1c>
    8000164e:	64e2                	ld	s1,24(sp)
    80001650:	6a02                	ld	s4,0(sp)
    80001652:	bf69                	j	800015ec <vmfault+0x1c>

0000000080001654 <copyout>:
  while(len > 0){
    80001654:	cad1                	beqz	a3,800016e8 <copyout+0x94>
{
    80001656:	711d                	addi	sp,sp,-96
    80001658:	ec86                	sd	ra,88(sp)
    8000165a:	e8a2                	sd	s0,80(sp)
    8000165c:	e4a6                	sd	s1,72(sp)
    8000165e:	e0ca                	sd	s2,64(sp)
    80001660:	fc4e                	sd	s3,56(sp)
    80001662:	f852                	sd	s4,48(sp)
    80001664:	f456                	sd	s5,40(sp)
    80001666:	f05a                	sd	s6,32(sp)
    80001668:	ec5e                	sd	s7,24(sp)
    8000166a:	e862                	sd	s8,16(sp)
    8000166c:	e466                	sd	s9,8(sp)
    8000166e:	e06a                	sd	s10,0(sp)
    80001670:	1080                	addi	s0,sp,96
    80001672:	8baa                	mv	s7,a0
    80001674:	8a2e                	mv	s4,a1
    80001676:	8b32                	mv	s6,a2
    80001678:	8ab6                	mv	s5,a3
    va0 = PGROUNDDOWN(dstva);
    8000167a:	7d7d                	lui	s10,0xfffff
    if(va0 >= MAXVA)
    8000167c:	5cfd                	li	s9,-1
    8000167e:	01acdc93          	srli	s9,s9,0x1a
    n = PGSIZE - (dstva - va0);
    80001682:	6c05                	lui	s8,0x1
    80001684:	a005                	j	800016a4 <copyout+0x50>
    memmove((void *)(pa0 + (dstva - va0)), src, n);
    80001686:	409a0533          	sub	a0,s4,s1
    8000168a:	0009061b          	sext.w	a2,s2
    8000168e:	85da                	mv	a1,s6
    80001690:	954e                	add	a0,a0,s3
    80001692:	ec6ff0ef          	jal	80000d58 <memmove>
    len -= n;
    80001696:	412a8ab3          	sub	s5,s5,s2
    src += n;
    8000169a:	9b4a                	add	s6,s6,s2
    dstva = va0 + PGSIZE;
    8000169c:	01848a33          	add	s4,s1,s8
  while(len > 0){
    800016a0:	040a8263          	beqz	s5,800016e4 <copyout+0x90>
    va0 = PGROUNDDOWN(dstva);
    800016a4:	01aa74b3          	and	s1,s4,s10
    if(va0 >= MAXVA)
    800016a8:	049ce263          	bltu	s9,s1,800016ec <copyout+0x98>
    pa0 = walkaddr(pagetable, va0);
    800016ac:	85a6                	mv	a1,s1
    800016ae:	855e                	mv	a0,s7
    800016b0:	977ff0ef          	jal	80001026 <walkaddr>
    800016b4:	89aa                	mv	s3,a0
    if(pa0 == 0) {
    800016b6:	e901                	bnez	a0,800016c6 <copyout+0x72>
      if((pa0 = vmfault(pagetable, va0, 0)) == 0) {
    800016b8:	4601                	li	a2,0
    800016ba:	85a6                	mv	a1,s1
    800016bc:	855e                	mv	a0,s7
    800016be:	f13ff0ef          	jal	800015d0 <vmfault>
    800016c2:	89aa                	mv	s3,a0
    800016c4:	c139                	beqz	a0,8000170a <copyout+0xb6>
    pte = walk(pagetable, va0, 0);
    800016c6:	4601                	li	a2,0
    800016c8:	85a6                	mv	a1,s1
    800016ca:	855e                	mv	a0,s7
    800016cc:	8c1ff0ef          	jal	80000f8c <walk>
    if((*pte & PTE_W) == 0)
    800016d0:	611c                	ld	a5,0(a0)
    800016d2:	8b91                	andi	a5,a5,4
    800016d4:	cf8d                	beqz	a5,8000170e <copyout+0xba>
    n = PGSIZE - (dstva - va0);
    800016d6:	41448933          	sub	s2,s1,s4
    800016da:	9962                	add	s2,s2,s8
    if(n > len)
    800016dc:	fb2af5e3          	bgeu	s5,s2,80001686 <copyout+0x32>
    800016e0:	8956                	mv	s2,s5
    800016e2:	b755                	j	80001686 <copyout+0x32>
  return 0;
    800016e4:	4501                	li	a0,0
    800016e6:	a021                	j	800016ee <copyout+0x9a>
    800016e8:	4501                	li	a0,0
}
    800016ea:	8082                	ret
      return -1;
    800016ec:	557d                	li	a0,-1
}
    800016ee:	60e6                	ld	ra,88(sp)
    800016f0:	6446                	ld	s0,80(sp)
    800016f2:	64a6                	ld	s1,72(sp)
    800016f4:	6906                	ld	s2,64(sp)
    800016f6:	79e2                	ld	s3,56(sp)
    800016f8:	7a42                	ld	s4,48(sp)
    800016fa:	7aa2                	ld	s5,40(sp)
    800016fc:	7b02                	ld	s6,32(sp)
    800016fe:	6be2                	ld	s7,24(sp)
    80001700:	6c42                	ld	s8,16(sp)
    80001702:	6ca2                	ld	s9,8(sp)
    80001704:	6d02                	ld	s10,0(sp)
    80001706:	6125                	addi	sp,sp,96
    80001708:	8082                	ret
        return -1;
    8000170a:	557d                	li	a0,-1
    8000170c:	b7cd                	j	800016ee <copyout+0x9a>
      return -1;
    8000170e:	557d                	li	a0,-1
    80001710:	bff9                	j	800016ee <copyout+0x9a>

0000000080001712 <copyin>:
  while(len > 0){
    80001712:	c6c9                	beqz	a3,8000179c <copyin+0x8a>
{
    80001714:	715d                	addi	sp,sp,-80
    80001716:	e486                	sd	ra,72(sp)
    80001718:	e0a2                	sd	s0,64(sp)
    8000171a:	fc26                	sd	s1,56(sp)
    8000171c:	f84a                	sd	s2,48(sp)
    8000171e:	f44e                	sd	s3,40(sp)
    80001720:	f052                	sd	s4,32(sp)
    80001722:	ec56                	sd	s5,24(sp)
    80001724:	e85a                	sd	s6,16(sp)
    80001726:	e45e                	sd	s7,8(sp)
    80001728:	e062                	sd	s8,0(sp)
    8000172a:	0880                	addi	s0,sp,80
    8000172c:	8baa                	mv	s7,a0
    8000172e:	8aae                	mv	s5,a1
    80001730:	8932                	mv	s2,a2
    80001732:	8a36                	mv	s4,a3
    va0 = PGROUNDDOWN(srcva);
    80001734:	7c7d                	lui	s8,0xfffff
    n = PGSIZE - (srcva - va0);
    80001736:	6b05                	lui	s6,0x1
    80001738:	a035                	j	80001764 <copyin+0x52>
    8000173a:	412984b3          	sub	s1,s3,s2
    8000173e:	94da                	add	s1,s1,s6
    if(n > len)
    80001740:	009a7363          	bgeu	s4,s1,80001746 <copyin+0x34>
    80001744:	84d2                	mv	s1,s4
    memmove(dst, (void *)(pa0 + (srcva - va0)), n);
    80001746:	413905b3          	sub	a1,s2,s3
    8000174a:	0004861b          	sext.w	a2,s1
    8000174e:	95aa                	add	a1,a1,a0
    80001750:	8556                	mv	a0,s5
    80001752:	e06ff0ef          	jal	80000d58 <memmove>
    len -= n;
    80001756:	409a0a33          	sub	s4,s4,s1
    dst += n;
    8000175a:	9aa6                	add	s5,s5,s1
    srcva = va0 + PGSIZE;
    8000175c:	01698933          	add	s2,s3,s6
  while(len > 0){
    80001760:	020a0163          	beqz	s4,80001782 <copyin+0x70>
    va0 = PGROUNDDOWN(srcva);
    80001764:	018979b3          	and	s3,s2,s8
    pa0 = walkaddr(pagetable, va0);
    80001768:	85ce                	mv	a1,s3
    8000176a:	855e                	mv	a0,s7
    8000176c:	8bbff0ef          	jal	80001026 <walkaddr>
    if(pa0 == 0) {
    80001770:	f569                	bnez	a0,8000173a <copyin+0x28>
      if((pa0 = vmfault(pagetable, va0, 0)) == 0) {
    80001772:	4601                	li	a2,0
    80001774:	85ce                	mv	a1,s3
    80001776:	855e                	mv	a0,s7
    80001778:	e59ff0ef          	jal	800015d0 <vmfault>
    8000177c:	fd5d                	bnez	a0,8000173a <copyin+0x28>
        return -1;
    8000177e:	557d                	li	a0,-1
    80001780:	a011                	j	80001784 <copyin+0x72>
  return 0;
    80001782:	4501                	li	a0,0
}
    80001784:	60a6                	ld	ra,72(sp)
    80001786:	6406                	ld	s0,64(sp)
    80001788:	74e2                	ld	s1,56(sp)
    8000178a:	7942                	ld	s2,48(sp)
    8000178c:	79a2                	ld	s3,40(sp)
    8000178e:	7a02                	ld	s4,32(sp)
    80001790:	6ae2                	ld	s5,24(sp)
    80001792:	6b42                	ld	s6,16(sp)
    80001794:	6ba2                	ld	s7,8(sp)
    80001796:	6c02                	ld	s8,0(sp)
    80001798:	6161                	addi	sp,sp,80
    8000179a:	8082                	ret
  return 0;
    8000179c:	4501                	li	a0,0
}
    8000179e:	8082                	ret

00000000800017a0 <handle_page_fault>:
// Returns 0 on success, -1 on failure.
// This is the corrected handle_page_fault function for kernel/vm.c

int
handle_page_fault(uint64 va, uint64 scause)
{
    800017a0:	7139                	addi	sp,sp,-64
    800017a2:	fc06                	sd	ra,56(sp)
    800017a4:	f822                	sd	s0,48(sp)
    800017a6:	f426                	sd	s1,40(sp)
    800017a8:	f04a                	sd	s2,32(sp)
    800017aa:	ec4e                	sd	s3,24(sp)
    800017ac:	e852                	sd	s4,16(sp)
    800017ae:	e456                	sd	s5,8(sp)
    800017b0:	0080                	addi	s0,sp,64
    800017b2:	84aa                	mv	s1,a0
    800017b4:	89ae                	mv	s3,a1
  struct proc *p = myproc();
    800017b6:	37e000ef          	jal	80001b34 <myproc>
    800017ba:	892a                	mv	s2,a0
  uint file_offset = 0;
  uint bytes_to_read = 0;

  // Determine the access type for logging
  char *access_type;
  if (scause == 12) access_type = "exec";
    800017bc:	47b1                	li	a5,12
    800017be:	00006a97          	auipc	s5,0x6
    800017c2:	992a8a93          	addi	s5,s5,-1646 # 80007150 <etext+0x150>
    800017c6:	00f98963          	beq	s3,a5,800017d8 <handle_page_fault+0x38>
  else if (scause == 13) access_type = "read";
    800017ca:	47b5                	li	a5,13
  else access_type = "write"; // scause == 15
    800017cc:	00006a97          	auipc	s5,0x6
    800017d0:	98ca8a93          	addi	s5,s5,-1652 # 80007158 <etext+0x158>
  else if (scause == 13) access_type = "read";
    800017d4:	00f98c63          	beq	s3,a5,800017ec <handle_page_fault+0x4c>

  // Align the faulting address to a page boundary
  va = PGROUNDDOWN(va);
    800017d8:	77fd                	lui	a5,0xfffff
    800017da:	8cfd                	and	s1,s1,a5

  // --- Step 1: Check if the memory access is valid using the stored blueprint ---

  // Loop through the saved program headers to see if 'va' falls within a valid segment.
  for(i = 0; i < p->num_proghdrs; i++) {
    800017dc:	4f892603          	lw	a2,1272(s2) # 14f8 <_entry-0x7fffeb08>
    800017e0:	12c05363          	blez	a2,80001906 <handle_page_fault+0x166>
    800017e4:	18890793          	addi	a5,s2,392
    800017e8:	4681                	li	a3,0
    800017ea:	a819                	j	80001800 <handle_page_fault+0x60>
  else if (scause == 13) access_type = "read";
    800017ec:	00006a97          	auipc	s5,0x6
    800017f0:	e3ca8a93          	addi	s5,s5,-452 # 80007628 <etext+0x628>
    800017f4:	b7d5                	j	800017d8 <handle_page_fault+0x38>
  for(i = 0; i < p->num_proghdrs; i++) {
    800017f6:	2685                	addiw	a3,a3,1 # fffffffffffff001 <end+0xffffffff7ffcfcf9>
    800017f8:	03878793          	addi	a5,a5,56 # fffffffffffff038 <end+0xffffffff7ffcfd30>
    800017fc:	10c68563          	beq	a3,a2,80001906 <handle_page_fault+0x166>
    if(va >= p->proghdrs[i].vaddr && va < p->proghdrs[i].vaddr + p->proghdrs[i].memsz) {
    80001800:	6398                	ld	a4,0(a5)
    80001802:	fee4eae3          	bltu	s1,a4,800017f6 <handle_page_fault+0x56>
    80001806:	6f8c                	ld	a1,24(a5)
    80001808:	972e                	add	a4,a4,a1
    8000180a:	fee4f6e3          	bgeu	s1,a4,800017f6 <handle_page_fault+0x56>
      ph = &p->proghdrs[i]; // Found the segment this address belongs to.
    8000180e:	00369a13          	slli	s4,a3,0x3
    80001812:	40da0a33          	sub	s4,s4,a3
    80001816:	0a0e                	slli	s4,s4,0x3
    80001818:	178a0a13          	addi	s4,s4,376 # 1178 <_entry-0x7fffee88>
    8000181c:	9a4a                	add	s4,s4,s2
      break;
    }
  }

  // Determine the cause for logging.
  if (ph != 0) {
    8000181e:	0e0a0463          	beqz	s4,80001906 <handle_page_fault+0x166>
    printf("[pid %d] KILL invalid-access va=0x%lx access=%s\n", p->pid, va, access_type);
    return -1; // Failure
  }

  // If we get here, the access is valid. Log the initial fault.
  printf("[pid %d] PAGEFAULT va=0x%lx access=%s cause=%s\n", p->pid, va, access_type, cause_str);
    80001822:	00006717          	auipc	a4,0x6
    80001826:	a2e70713          	addi	a4,a4,-1490 # 80007250 <etext+0x250>
    8000182a:	86d6                	mv	a3,s5
    8000182c:	8626                	mv	a2,s1
    8000182e:	03092583          	lw	a1,48(s2)
    80001832:	00006517          	auipc	a0,0x6
    80001836:	a2e50513          	addi	a0,a0,-1490 # 80007260 <etext+0x260>
    8000183a:	cc1fe0ef          	jal	800004fa <printf>

  // --- Step 2: Allocate a physical page ---
  mem = kalloc();
    8000183e:	b06ff0ef          	jal	80000b44 <kalloc>
    80001842:	89aa                	mv	s3,a0
  if (mem == 0) {
    80001844:	0e050763          	beqz	a0,80001932 <handle_page_fault+0x192>
    return -1;
  }

  // --- Step 3: Fill the page with the correct data ---
  // Start by zeroing the page. This correctly handles heap and BSS sections.
  memset(mem, 0, PGSIZE);
    80001848:	6605                	lui	a2,0x1
    8000184a:	4581                	li	a1,0
    8000184c:	854e                	mv	a0,s3
    8000184e:	caaff0ef          	jal	80000cf8 <memset>

  // If the fault was for a program segment, load from the executable.
  if (ph != 0) {
    // Calculate the correct offset in the file using the saved program header.
    // This is the CRITICAL fix for the "Illegal Instruction" bug.
    file_offset = ph->off + (va - ph->vaddr);
    80001852:	010a3783          	ld	a5,16(s4)
    
    // Determine how many bytes to read from the file into the page.
    if (ph->filesz > (va - ph->vaddr)) {
    80001856:	020a3a83          	ld	s5,32(s4)
    8000185a:	40f48733          	sub	a4,s1,a5
    8000185e:	05577763          	bgeu	a4,s5,800018ac <handle_page_fault+0x10c>
    file_offset = ph->off + (va - ph->vaddr);
    80001862:	0004869b          	sext.w	a3,s1
    80001866:	0007871b          	sext.w	a4,a5
        bytes_to_read = ph->filesz - (va - ph->vaddr);
    8000186a:	00fa8abb          	addw	s5,s5,a5
    8000186e:	409a8abb          	subw	s5,s5,s1
        if(bytes_to_read > PGSIZE) {
    80001872:	6785                	lui	a5,0x1
    80001874:	1157e063          	bltu	a5,s5,80001974 <handle_page_fault+0x1d4>
        }
    } else {
        bytes_to_read = 0; // Happens for BSS, which is zero-filled.
    }

    if (bytes_to_read > 0) {
    80001878:	020a8a63          	beqz	s5,800018ac <handle_page_fault+0x10c>
    file_offset = ph->off + (va - ph->vaddr);
    8000187c:	008a3a03          	ld	s4,8(s4)
    80001880:	00da0a3b          	addw	s4,s4,a3
    80001884:	40ea0a3b          	subw	s4,s4,a4
      ilock(p->exe_inode);
    80001888:	16893503          	ld	a0,360(s2)
    8000188c:	377010ef          	jal	80003402 <ilock>
      // Read from the file (at the correct offset) into our new 'mem' buffer.
      if(readi(p->exe_inode, 0, (uint64)mem, file_offset, bytes_to_read) != bytes_to_read) {
    80001890:	8756                	mv	a4,s5
    80001892:	86d2                	mv	a3,s4
    80001894:	864e                	mv	a2,s3
    80001896:	4581                	li	a1,0
    80001898:	16893503          	ld	a0,360(s2)
    8000189c:	6f9010ef          	jal	80003794 <readi>
    800018a0:	0d551c63          	bne	a0,s5,80001978 <handle_page_fault+0x1d8>
        iunlock(p->exe_inode);
        kfree(mem);
        setkilled(p);
        return -1;
      }
      iunlock(p->exe_inode);
    800018a4:	16893503          	ld	a0,360(s2)
    800018a8:	409010ef          	jal	800034b0 <iunlock>
    }
    printf("[pid %d] LOADEXEC va=0x%lx\n", p->pid, va);
    800018ac:	8626                	mv	a2,s1
    800018ae:	03092583          	lw	a1,48(s2)
    800018b2:	00006517          	auipc	a0,0x6
    800018b6:	95650513          	addi	a0,a0,-1706 # 80007208 <etext+0x208>
    800018ba:	c41fe0ef          	jal	800004fa <printf>
    // This must be a new heap page, which is already correctly zero-filled.
    printf("[pid %d] ALLOC va=0x%lx\n", p->pid, va);
  }

  // --- Step 4: Map the page in the page table ---
  if (mappages(p->pagetable, va, PGSIZE, (uint64)mem, PTE_U | PTE_R | PTE_W | PTE_X) != 0) {
    800018be:	4779                	li	a4,30
    800018c0:	86ce                	mv	a3,s3
    800018c2:	6605                	lui	a2,0x1
    800018c4:	85a6                	mv	a1,s1
    800018c6:	05093503          	ld	a0,80(s2)
    800018ca:	f96ff0ef          	jal	80001060 <mappages>
    800018ce:	8a2a                	mv	s4,a0
    800018d0:	e161                	bnez	a0,80001990 <handle_page_fault+0x1f0>
    setkilled(p);
    return -1;
  }

  // --- Step 5: Log the successful allocation ---
  printf("[pid %d] RESIDENT va=0x%lx seq=%d\n", p->pid, va, p->next_fifo_seq);
    800018d2:	17092683          	lw	a3,368(s2)
    800018d6:	8626                	mv	a2,s1
    800018d8:	03092583          	lw	a1,48(s2)
    800018dc:	00006517          	auipc	a0,0x6
    800018e0:	94c50513          	addi	a0,a0,-1716 # 80007228 <etext+0x228>
    800018e4:	c17fe0ef          	jal	800004fa <printf>
  p->next_fifo_seq++;
    800018e8:	17092783          	lw	a5,368(s2)
    800018ec:	2785                	addiw	a5,a5,1 # 1001 <_entry-0x7fffefff>
    800018ee:	16f92823          	sw	a5,368(s2)

  return 0; // Success!
}
    800018f2:	8552                	mv	a0,s4
    800018f4:	70e2                	ld	ra,56(sp)
    800018f6:	7442                	ld	s0,48(sp)
    800018f8:	74a2                	ld	s1,40(sp)
    800018fa:	7902                	ld	s2,32(sp)
    800018fc:	69e2                	ld	s3,24(sp)
    800018fe:	6a42                	ld	s4,16(sp)
    80001900:	6aa2                	ld	s5,8(sp)
    80001902:	6121                	addi	sp,sp,64
    80001904:	8082                	ret
  } else if (va < p->sz) {
    80001906:	04893783          	ld	a5,72(s2)
    8000190a:	02f4ff63          	bgeu	s1,a5,80001948 <handle_page_fault+0x1a8>
  printf("[pid %d] PAGEFAULT va=0x%lx access=%s cause=%s\n", p->pid, va, access_type, cause_str);
    8000190e:	00006717          	auipc	a4,0x6
    80001912:	9a270713          	addi	a4,a4,-1630 # 800072b0 <etext+0x2b0>
    80001916:	86d6                	mv	a3,s5
    80001918:	8626                	mv	a2,s1
    8000191a:	03092583          	lw	a1,48(s2)
    8000191e:	00006517          	auipc	a0,0x6
    80001922:	94250513          	addi	a0,a0,-1726 # 80007260 <etext+0x260>
    80001926:	bd5fe0ef          	jal	800004fa <printf>
  mem = kalloc();
    8000192a:	a1aff0ef          	jal	80000b44 <kalloc>
    8000192e:	89aa                	mv	s3,a0
  if (mem == 0) {
    80001930:	e925                	bnez	a0,800019a0 <handle_page_fault+0x200>
    printf("handle_page_fault: kalloc failed (out of memory)\n");
    80001932:	00006517          	auipc	a0,0x6
    80001936:	89e50513          	addi	a0,a0,-1890 # 800071d0 <etext+0x1d0>
    8000193a:	bc1fe0ef          	jal	800004fa <printf>
    setkilled(p);
    8000193e:	854a                	mv	a0,s2
    80001940:	20b000ef          	jal	8000234a <setkilled>
    return -1;
    80001944:	5a7d                	li	s4,-1
    80001946:	b775                	j	800018f2 <handle_page_fault+0x152>
    printf("[pid %d] PAGEFAULT va=0x%lx access=%s cause=invalid\n", p->pid, va, access_type);
    80001948:	86d6                	mv	a3,s5
    8000194a:	8626                	mv	a2,s1
    8000194c:	03092583          	lw	a1,48(s2)
    80001950:	00006517          	auipc	a0,0x6
    80001954:	81050513          	addi	a0,a0,-2032 # 80007160 <etext+0x160>
    80001958:	ba3fe0ef          	jal	800004fa <printf>
    printf("[pid %d] KILL invalid-access va=0x%lx access=%s\n", p->pid, va, access_type);
    8000195c:	86d6                	mv	a3,s5
    8000195e:	8626                	mv	a2,s1
    80001960:	03092583          	lw	a1,48(s2)
    80001964:	00006517          	auipc	a0,0x6
    80001968:	83450513          	addi	a0,a0,-1996 # 80007198 <etext+0x198>
    8000196c:	b8ffe0ef          	jal	800004fa <printf>
    return -1; // Failure
    80001970:	5a7d                	li	s4,-1
    80001972:	b741                	j	800018f2 <handle_page_fault+0x152>
            bytes_to_read = PGSIZE;
    80001974:	6a85                	lui	s5,0x1
    80001976:	b719                	j	8000187c <handle_page_fault+0xdc>
        iunlock(p->exe_inode);
    80001978:	16893503          	ld	a0,360(s2)
    8000197c:	335010ef          	jal	800034b0 <iunlock>
        kfree(mem);
    80001980:	854e                	mv	a0,s3
    80001982:	8daff0ef          	jal	80000a5c <kfree>
        setkilled(p);
    80001986:	854a                	mv	a0,s2
    80001988:	1c3000ef          	jal	8000234a <setkilled>
        return -1;
    8000198c:	5a7d                	li	s4,-1
    8000198e:	b795                	j	800018f2 <handle_page_fault+0x152>
    kfree(mem);
    80001990:	854e                	mv	a0,s3
    80001992:	8caff0ef          	jal	80000a5c <kfree>
    setkilled(p);
    80001996:	854a                	mv	a0,s2
    80001998:	1b3000ef          	jal	8000234a <setkilled>
    return -1;
    8000199c:	5a7d                	li	s4,-1
    8000199e:	bf91                	j	800018f2 <handle_page_fault+0x152>
  memset(mem, 0, PGSIZE);
    800019a0:	6605                	lui	a2,0x1
    800019a2:	4581                	li	a1,0
    800019a4:	854e                	mv	a0,s3
    800019a6:	b52ff0ef          	jal	80000cf8 <memset>
    printf("[pid %d] ALLOC va=0x%lx\n", p->pid, va);
    800019aa:	8626                	mv	a2,s1
    800019ac:	03092583          	lw	a1,48(s2)
    800019b0:	00006517          	auipc	a0,0x6
    800019b4:	8e050513          	addi	a0,a0,-1824 # 80007290 <etext+0x290>
    800019b8:	b43fe0ef          	jal	800004fa <printf>
    800019bc:	b709                	j	800018be <handle_page_fault+0x11e>

00000000800019be <proc_mapstacks>:
// Allocate a page for each process's kernel stack.
// Map it high in memory, followed by an invalid
// guard page.
void
proc_mapstacks(pagetable_t kpgtbl)
{
    800019be:	715d                	addi	sp,sp,-80
    800019c0:	e486                	sd	ra,72(sp)
    800019c2:	e0a2                	sd	s0,64(sp)
    800019c4:	fc26                	sd	s1,56(sp)
    800019c6:	f84a                	sd	s2,48(sp)
    800019c8:	f44e                	sd	s3,40(sp)
    800019ca:	f052                	sd	s4,32(sp)
    800019cc:	ec56                	sd	s5,24(sp)
    800019ce:	e85a                	sd	s6,16(sp)
    800019d0:	e45e                	sd	s7,8(sp)
    800019d2:	e062                	sd	s8,0(sp)
    800019d4:	0880                	addi	s0,sp,80
    800019d6:	8a2a                	mv	s4,a0
  struct proc *p;
  
  for(p = proc; p < &proc[NPROC]; p++) {
    800019d8:	0000e497          	auipc	s1,0xe
    800019dc:	55048493          	addi	s1,s1,1360 # 8000ff28 <proc>
    char *pa = kalloc();
    if(pa == 0)
      panic("kalloc");
    uint64 va = KSTACK((int) (p - proc));
    800019e0:	8c26                	mv	s8,s1
    800019e2:	ccccd7b7          	lui	a5,0xccccd
    800019e6:	ccd78793          	addi	a5,a5,-819 # ffffffffcccccccd <end+0xffffffff4cc9d9c5>
    800019ea:	02079993          	slli	s3,a5,0x20
    800019ee:	99be                	add	s3,s3,a5
    800019f0:	04000937          	lui	s2,0x4000
    800019f4:	197d                	addi	s2,s2,-1 # 3ffffff <_entry-0x7c000001>
    800019f6:	0932                	slli	s2,s2,0xc
    kvmmap(kpgtbl, va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    800019f8:	4b99                	li	s7,6
    800019fa:	6b05                	lui	s6,0x1
  for(p = proc; p < &proc[NPROC]; p++) {
    800019fc:	00022a97          	auipc	s5,0x22
    80001a00:	52ca8a93          	addi	s5,s5,1324 # 80023f28 <tickslock>
    char *pa = kalloc();
    80001a04:	940ff0ef          	jal	80000b44 <kalloc>
    80001a08:	862a                	mv	a2,a0
    if(pa == 0)
    80001a0a:	c121                	beqz	a0,80001a4a <proc_mapstacks+0x8c>
    uint64 va = KSTACK((int) (p - proc));
    80001a0c:	418485b3          	sub	a1,s1,s8
    80001a10:	85a1                	srai	a1,a1,0x8
    80001a12:	033585b3          	mul	a1,a1,s3
    80001a16:	05b6                	slli	a1,a1,0xd
    80001a18:	6789                	lui	a5,0x2
    80001a1a:	9dbd                	addw	a1,a1,a5
    kvmmap(kpgtbl, va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    80001a1c:	875e                	mv	a4,s7
    80001a1e:	86da                	mv	a3,s6
    80001a20:	40b905b3          	sub	a1,s2,a1
    80001a24:	8552                	mv	a0,s4
    80001a26:	ef0ff0ef          	jal	80001116 <kvmmap>
  for(p = proc; p < &proc[NPROC]; p++) {
    80001a2a:	50048493          	addi	s1,s1,1280
    80001a2e:	fd549be3          	bne	s1,s5,80001a04 <proc_mapstacks+0x46>
  }
}
    80001a32:	60a6                	ld	ra,72(sp)
    80001a34:	6406                	ld	s0,64(sp)
    80001a36:	74e2                	ld	s1,56(sp)
    80001a38:	7942                	ld	s2,48(sp)
    80001a3a:	79a2                	ld	s3,40(sp)
    80001a3c:	7a02                	ld	s4,32(sp)
    80001a3e:	6ae2                	ld	s5,24(sp)
    80001a40:	6b42                	ld	s6,16(sp)
    80001a42:	6ba2                	ld	s7,8(sp)
    80001a44:	6c02                	ld	s8,0(sp)
    80001a46:	6161                	addi	sp,sp,80
    80001a48:	8082                	ret
      panic("kalloc");
    80001a4a:	00006517          	auipc	a0,0x6
    80001a4e:	86e50513          	addi	a0,a0,-1938 # 800072b8 <etext+0x2b8>
    80001a52:	dd3fe0ef          	jal	80000824 <panic>

0000000080001a56 <procinit>:

// initialize the proc table.
void
procinit(void)
{
    80001a56:	7139                	addi	sp,sp,-64
    80001a58:	fc06                	sd	ra,56(sp)
    80001a5a:	f822                	sd	s0,48(sp)
    80001a5c:	f426                	sd	s1,40(sp)
    80001a5e:	f04a                	sd	s2,32(sp)
    80001a60:	ec4e                	sd	s3,24(sp)
    80001a62:	e852                	sd	s4,16(sp)
    80001a64:	e456                	sd	s5,8(sp)
    80001a66:	e05a                	sd	s6,0(sp)
    80001a68:	0080                	addi	s0,sp,64
  struct proc *p;
  
  initlock(&pid_lock, "nextpid");
    80001a6a:	00006597          	auipc	a1,0x6
    80001a6e:	85658593          	addi	a1,a1,-1962 # 800072c0 <etext+0x2c0>
    80001a72:	0000e517          	auipc	a0,0xe
    80001a76:	08650513          	addi	a0,a0,134 # 8000faf8 <pid_lock>
    80001a7a:	924ff0ef          	jal	80000b9e <initlock>
  initlock(&wait_lock, "wait_lock");
    80001a7e:	00006597          	auipc	a1,0x6
    80001a82:	84a58593          	addi	a1,a1,-1974 # 800072c8 <etext+0x2c8>
    80001a86:	0000e517          	auipc	a0,0xe
    80001a8a:	08a50513          	addi	a0,a0,138 # 8000fb10 <wait_lock>
    80001a8e:	910ff0ef          	jal	80000b9e <initlock>
  for(p = proc; p < &proc[NPROC]; p++) {
    80001a92:	0000e497          	auipc	s1,0xe
    80001a96:	49648493          	addi	s1,s1,1174 # 8000ff28 <proc>
      initlock(&p->lock, "proc");
    80001a9a:	00006b17          	auipc	s6,0x6
    80001a9e:	83eb0b13          	addi	s6,s6,-1986 # 800072d8 <etext+0x2d8>
      p->state = UNUSED;
      p->kstack = KSTACK((int) (p - proc));
    80001aa2:	8aa6                	mv	s5,s1
    80001aa4:	ccccd7b7          	lui	a5,0xccccd
    80001aa8:	ccd78793          	addi	a5,a5,-819 # ffffffffcccccccd <end+0xffffffff4cc9d9c5>
    80001aac:	02079993          	slli	s3,a5,0x20
    80001ab0:	99be                	add	s3,s3,a5
    80001ab2:	04000937          	lui	s2,0x4000
    80001ab6:	197d                	addi	s2,s2,-1 # 3ffffff <_entry-0x7c000001>
    80001ab8:	0932                	slli	s2,s2,0xc
  for(p = proc; p < &proc[NPROC]; p++) {
    80001aba:	00022a17          	auipc	s4,0x22
    80001abe:	46ea0a13          	addi	s4,s4,1134 # 80023f28 <tickslock>
      initlock(&p->lock, "proc");
    80001ac2:	85da                	mv	a1,s6
    80001ac4:	8526                	mv	a0,s1
    80001ac6:	8d8ff0ef          	jal	80000b9e <initlock>
      p->state = UNUSED;
    80001aca:	0004ac23          	sw	zero,24(s1)
      p->kstack = KSTACK((int) (p - proc));
    80001ace:	415487b3          	sub	a5,s1,s5
    80001ad2:	87a1                	srai	a5,a5,0x8
    80001ad4:	033787b3          	mul	a5,a5,s3
    80001ad8:	07b6                	slli	a5,a5,0xd
    80001ada:	6709                	lui	a4,0x2
    80001adc:	9fb9                	addw	a5,a5,a4
    80001ade:	40f907b3          	sub	a5,s2,a5
    80001ae2:	e0bc                	sd	a5,64(s1)
  for(p = proc; p < &proc[NPROC]; p++) {
    80001ae4:	50048493          	addi	s1,s1,1280
    80001ae8:	fd449de3          	bne	s1,s4,80001ac2 <procinit+0x6c>
  }
}
    80001aec:	70e2                	ld	ra,56(sp)
    80001aee:	7442                	ld	s0,48(sp)
    80001af0:	74a2                	ld	s1,40(sp)
    80001af2:	7902                	ld	s2,32(sp)
    80001af4:	69e2                	ld	s3,24(sp)
    80001af6:	6a42                	ld	s4,16(sp)
    80001af8:	6aa2                	ld	s5,8(sp)
    80001afa:	6b02                	ld	s6,0(sp)
    80001afc:	6121                	addi	sp,sp,64
    80001afe:	8082                	ret

0000000080001b00 <cpuid>:
// Must be called with interrupts disabled,
// to prevent race with process being moved
// to a different CPU.
int
cpuid()
{
    80001b00:	1141                	addi	sp,sp,-16
    80001b02:	e406                	sd	ra,8(sp)
    80001b04:	e022                	sd	s0,0(sp)
    80001b06:	0800                	addi	s0,sp,16
  asm volatile("mv %0, tp" : "=r" (x) );
    80001b08:	8512                	mv	a0,tp
  int id = r_tp();
  return id;
}
    80001b0a:	2501                	sext.w	a0,a0
    80001b0c:	60a2                	ld	ra,8(sp)
    80001b0e:	6402                	ld	s0,0(sp)
    80001b10:	0141                	addi	sp,sp,16
    80001b12:	8082                	ret

0000000080001b14 <mycpu>:

// Return this CPU's cpu struct.
// Interrupts must be disabled.
struct cpu*
mycpu(void)
{
    80001b14:	1141                	addi	sp,sp,-16
    80001b16:	e406                	sd	ra,8(sp)
    80001b18:	e022                	sd	s0,0(sp)
    80001b1a:	0800                	addi	s0,sp,16
    80001b1c:	8792                	mv	a5,tp
  int id = cpuid();
  struct cpu *c = &cpus[id];
    80001b1e:	2781                	sext.w	a5,a5
    80001b20:	079e                	slli	a5,a5,0x7
  return c;
}
    80001b22:	0000e517          	auipc	a0,0xe
    80001b26:	00650513          	addi	a0,a0,6 # 8000fb28 <cpus>
    80001b2a:	953e                	add	a0,a0,a5
    80001b2c:	60a2                	ld	ra,8(sp)
    80001b2e:	6402                	ld	s0,0(sp)
    80001b30:	0141                	addi	sp,sp,16
    80001b32:	8082                	ret

0000000080001b34 <myproc>:

// Return the current struct proc *, or zero if none.
struct proc*
myproc(void)
{
    80001b34:	1101                	addi	sp,sp,-32
    80001b36:	ec06                	sd	ra,24(sp)
    80001b38:	e822                	sd	s0,16(sp)
    80001b3a:	e426                	sd	s1,8(sp)
    80001b3c:	1000                	addi	s0,sp,32
  push_off();
    80001b3e:	8a6ff0ef          	jal	80000be4 <push_off>
    80001b42:	8792                	mv	a5,tp
  struct cpu *c = mycpu();
  struct proc *p = c->proc;
    80001b44:	2781                	sext.w	a5,a5
    80001b46:	079e                	slli	a5,a5,0x7
    80001b48:	0000e717          	auipc	a4,0xe
    80001b4c:	fb070713          	addi	a4,a4,-80 # 8000faf8 <pid_lock>
    80001b50:	97ba                	add	a5,a5,a4
    80001b52:	7b9c                	ld	a5,48(a5)
    80001b54:	84be                	mv	s1,a5
  pop_off();
    80001b56:	916ff0ef          	jal	80000c6c <pop_off>
  return p;
}
    80001b5a:	8526                	mv	a0,s1
    80001b5c:	60e2                	ld	ra,24(sp)
    80001b5e:	6442                	ld	s0,16(sp)
    80001b60:	64a2                	ld	s1,8(sp)
    80001b62:	6105                	addi	sp,sp,32
    80001b64:	8082                	ret

0000000080001b66 <forkret>:

// A fork child's very first scheduling by scheduler()
// will swtch to forkret.
void
forkret(void)
{
    80001b66:	7179                	addi	sp,sp,-48
    80001b68:	f406                	sd	ra,40(sp)
    80001b6a:	f022                	sd	s0,32(sp)
    80001b6c:	ec26                	sd	s1,24(sp)
    80001b6e:	1800                	addi	s0,sp,48
  extern char userret[];
  static int first = 1;
  struct proc *p = myproc();
    80001b70:	fc5ff0ef          	jal	80001b34 <myproc>
    80001b74:	84aa                	mv	s1,a0

  // Still holding p->lock from scheduler.
  release(&p->lock);
    80001b76:	946ff0ef          	jal	80000cbc <release>

  if (first) {
    80001b7a:	00006797          	auipc	a5,0x6
    80001b7e:	e467a783          	lw	a5,-442(a5) # 800079c0 <first.1>
    80001b82:	cf95                	beqz	a5,80001bbe <forkret+0x58>
    // File system initialization must be run in the context of a
    // regular process (e.g., because it calls sleep), and thus cannot
    // be run from main().
    fsinit(ROOTDEV);
    80001b84:	4505                	li	a0,1
    80001b86:	371010ef          	jal	800036f6 <fsinit>

    first = 0;
    80001b8a:	00006797          	auipc	a5,0x6
    80001b8e:	e207ab23          	sw	zero,-458(a5) # 800079c0 <first.1>
    // ensure other cores see first=0.
    __sync_synchronize();
    80001b92:	0330000f          	fence	rw,rw

    // We can invoke kexec() now that file system is initialized.
    // Put the return value (argc) of kexec into a0.
    p->trapframe->a0 = kexec("/init", (char *[]){ "/init", 0 });
    80001b96:	00005797          	auipc	a5,0x5
    80001b9a:	74a78793          	addi	a5,a5,1866 # 800072e0 <etext+0x2e0>
    80001b9e:	fcf43823          	sd	a5,-48(s0)
    80001ba2:	fc043c23          	sd	zero,-40(s0)
    80001ba6:	fd040593          	addi	a1,s0,-48
    80001baa:	853e                	mv	a0,a5
    80001bac:	4d3020ef          	jal	8000487e <kexec>
    80001bb0:	6cbc                	ld	a5,88(s1)
    80001bb2:	fba8                	sd	a0,112(a5)
    if (p->trapframe->a0 == -1) {
    80001bb4:	6cbc                	ld	a5,88(s1)
    80001bb6:	7bb8                	ld	a4,112(a5)
    80001bb8:	57fd                	li	a5,-1
    80001bba:	02f70d63          	beq	a4,a5,80001bf4 <forkret+0x8e>
      panic("exec");
    }
  }

  // return to user space, mimicing usertrap()'s return.
  prepare_return();
    80001bbe:	2b1000ef          	jal	8000266e <prepare_return>
  uint64 satp = MAKE_SATP(p->pagetable);
    80001bc2:	68a8                	ld	a0,80(s1)
    80001bc4:	8131                	srli	a0,a0,0xc
  uint64 trampoline_userret = TRAMPOLINE + (userret - trampoline);
    80001bc6:	04000737          	lui	a4,0x4000
    80001bca:	177d                	addi	a4,a4,-1 # 3ffffff <_entry-0x7c000001>
    80001bcc:	0732                	slli	a4,a4,0xc
    80001bce:	00004797          	auipc	a5,0x4
    80001bd2:	4ce78793          	addi	a5,a5,1230 # 8000609c <userret>
    80001bd6:	00004697          	auipc	a3,0x4
    80001bda:	42a68693          	addi	a3,a3,1066 # 80006000 <_trampoline>
    80001bde:	8f95                	sub	a5,a5,a3
    80001be0:	97ba                	add	a5,a5,a4
  ((void (*)(uint64))trampoline_userret)(satp);
    80001be2:	577d                	li	a4,-1
    80001be4:	177e                	slli	a4,a4,0x3f
    80001be6:	8d59                	or	a0,a0,a4
    80001be8:	9782                	jalr	a5
}
    80001bea:	70a2                	ld	ra,40(sp)
    80001bec:	7402                	ld	s0,32(sp)
    80001bee:	64e2                	ld	s1,24(sp)
    80001bf0:	6145                	addi	sp,sp,48
    80001bf2:	8082                	ret
      panic("exec");
    80001bf4:	00005517          	auipc	a0,0x5
    80001bf8:	55c50513          	addi	a0,a0,1372 # 80007150 <etext+0x150>
    80001bfc:	c29fe0ef          	jal	80000824 <panic>

0000000080001c00 <allocpid>:
{
    80001c00:	1101                	addi	sp,sp,-32
    80001c02:	ec06                	sd	ra,24(sp)
    80001c04:	e822                	sd	s0,16(sp)
    80001c06:	e426                	sd	s1,8(sp)
    80001c08:	1000                	addi	s0,sp,32
  acquire(&pid_lock);
    80001c0a:	0000e517          	auipc	a0,0xe
    80001c0e:	eee50513          	addi	a0,a0,-274 # 8000faf8 <pid_lock>
    80001c12:	816ff0ef          	jal	80000c28 <acquire>
  pid = nextpid;
    80001c16:	00006797          	auipc	a5,0x6
    80001c1a:	dae78793          	addi	a5,a5,-594 # 800079c4 <nextpid>
    80001c1e:	4384                	lw	s1,0(a5)
  nextpid = nextpid + 1;
    80001c20:	0014871b          	addiw	a4,s1,1
    80001c24:	c398                	sw	a4,0(a5)
  release(&pid_lock);
    80001c26:	0000e517          	auipc	a0,0xe
    80001c2a:	ed250513          	addi	a0,a0,-302 # 8000faf8 <pid_lock>
    80001c2e:	88eff0ef          	jal	80000cbc <release>
}
    80001c32:	8526                	mv	a0,s1
    80001c34:	60e2                	ld	ra,24(sp)
    80001c36:	6442                	ld	s0,16(sp)
    80001c38:	64a2                	ld	s1,8(sp)
    80001c3a:	6105                	addi	sp,sp,32
    80001c3c:	8082                	ret

0000000080001c3e <proc_pagetable>:
{
    80001c3e:	1101                	addi	sp,sp,-32
    80001c40:	ec06                	sd	ra,24(sp)
    80001c42:	e822                	sd	s0,16(sp)
    80001c44:	e426                	sd	s1,8(sp)
    80001c46:	e04a                	sd	s2,0(sp)
    80001c48:	1000                	addi	s0,sp,32
    80001c4a:	892a                	mv	s2,a0
  pagetable = uvmcreate();
    80001c4c:	dbcff0ef          	jal	80001208 <uvmcreate>
    80001c50:	84aa                	mv	s1,a0
  if(pagetable == 0)
    80001c52:	cd05                	beqz	a0,80001c8a <proc_pagetable+0x4c>
  if(mappages(pagetable, TRAMPOLINE, PGSIZE,
    80001c54:	4729                	li	a4,10
    80001c56:	00004697          	auipc	a3,0x4
    80001c5a:	3aa68693          	addi	a3,a3,938 # 80006000 <_trampoline>
    80001c5e:	6605                	lui	a2,0x1
    80001c60:	040005b7          	lui	a1,0x4000
    80001c64:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001c66:	05b2                	slli	a1,a1,0xc
    80001c68:	bf8ff0ef          	jal	80001060 <mappages>
    80001c6c:	02054663          	bltz	a0,80001c98 <proc_pagetable+0x5a>
  if(mappages(pagetable, TRAPFRAME, PGSIZE,
    80001c70:	4719                	li	a4,6
    80001c72:	05893683          	ld	a3,88(s2)
    80001c76:	6605                	lui	a2,0x1
    80001c78:	020005b7          	lui	a1,0x2000
    80001c7c:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001c7e:	05b6                	slli	a1,a1,0xd
    80001c80:	8526                	mv	a0,s1
    80001c82:	bdeff0ef          	jal	80001060 <mappages>
    80001c86:	00054f63          	bltz	a0,80001ca4 <proc_pagetable+0x66>
}
    80001c8a:	8526                	mv	a0,s1
    80001c8c:	60e2                	ld	ra,24(sp)
    80001c8e:	6442                	ld	s0,16(sp)
    80001c90:	64a2                	ld	s1,8(sp)
    80001c92:	6902                	ld	s2,0(sp)
    80001c94:	6105                	addi	sp,sp,32
    80001c96:	8082                	ret
    uvmfree(pagetable, 0);
    80001c98:	4581                	li	a1,0
    80001c9a:	8526                	mv	a0,s1
    80001c9c:	f66ff0ef          	jal	80001402 <uvmfree>
    return 0;
    80001ca0:	4481                	li	s1,0
    80001ca2:	b7e5                	j	80001c8a <proc_pagetable+0x4c>
    uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001ca4:	4681                	li	a3,0
    80001ca6:	4605                	li	a2,1
    80001ca8:	040005b7          	lui	a1,0x4000
    80001cac:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001cae:	05b2                	slli	a1,a1,0xc
    80001cb0:	8526                	mv	a0,s1
    80001cb2:	d7cff0ef          	jal	8000122e <uvmunmap>
    uvmfree(pagetable, 0);
    80001cb6:	4581                	li	a1,0
    80001cb8:	8526                	mv	a0,s1
    80001cba:	f48ff0ef          	jal	80001402 <uvmfree>
    return 0;
    80001cbe:	4481                	li	s1,0
    80001cc0:	b7e9                	j	80001c8a <proc_pagetable+0x4c>

0000000080001cc2 <proc_freepagetable>:
{
    80001cc2:	1101                	addi	sp,sp,-32
    80001cc4:	ec06                	sd	ra,24(sp)
    80001cc6:	e822                	sd	s0,16(sp)
    80001cc8:	e426                	sd	s1,8(sp)
    80001cca:	e04a                	sd	s2,0(sp)
    80001ccc:	1000                	addi	s0,sp,32
    80001cce:	84aa                	mv	s1,a0
    80001cd0:	892e                	mv	s2,a1
  uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001cd2:	4681                	li	a3,0
    80001cd4:	4605                	li	a2,1
    80001cd6:	040005b7          	lui	a1,0x4000
    80001cda:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001cdc:	05b2                	slli	a1,a1,0xc
    80001cde:	d50ff0ef          	jal	8000122e <uvmunmap>
  uvmunmap(pagetable, TRAPFRAME, 1, 0);
    80001ce2:	4681                	li	a3,0
    80001ce4:	4605                	li	a2,1
    80001ce6:	020005b7          	lui	a1,0x2000
    80001cea:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001cec:	05b6                	slli	a1,a1,0xd
    80001cee:	8526                	mv	a0,s1
    80001cf0:	d3eff0ef          	jal	8000122e <uvmunmap>
  uvmfree(pagetable, sz);
    80001cf4:	85ca                	mv	a1,s2
    80001cf6:	8526                	mv	a0,s1
    80001cf8:	f0aff0ef          	jal	80001402 <uvmfree>
}
    80001cfc:	60e2                	ld	ra,24(sp)
    80001cfe:	6442                	ld	s0,16(sp)
    80001d00:	64a2                	ld	s1,8(sp)
    80001d02:	6902                	ld	s2,0(sp)
    80001d04:	6105                	addi	sp,sp,32
    80001d06:	8082                	ret

0000000080001d08 <freeproc>:
{
    80001d08:	1101                	addi	sp,sp,-32
    80001d0a:	ec06                	sd	ra,24(sp)
    80001d0c:	e822                	sd	s0,16(sp)
    80001d0e:	e426                	sd	s1,8(sp)
    80001d10:	1000                	addi	s0,sp,32
    80001d12:	84aa                	mv	s1,a0
  if(p->trapframe)
    80001d14:	6d28                	ld	a0,88(a0)
    80001d16:	c119                	beqz	a0,80001d1c <freeproc+0x14>
    kfree((void*)p->trapframe);
    80001d18:	d45fe0ef          	jal	80000a5c <kfree>
  p->trapframe = 0;
    80001d1c:	0404bc23          	sd	zero,88(s1)
  if(p->pagetable)
    80001d20:	68a8                	ld	a0,80(s1)
    80001d22:	c501                	beqz	a0,80001d2a <freeproc+0x22>
    proc_freepagetable(p->pagetable, p->sz);
    80001d24:	64ac                	ld	a1,72(s1)
    80001d26:	f9dff0ef          	jal	80001cc2 <proc_freepagetable>
  p->pagetable = 0;
    80001d2a:	0404b823          	sd	zero,80(s1)
  p->sz = 0;
    80001d2e:	0404b423          	sd	zero,72(s1)
  p->pid = 0;
    80001d32:	0204a823          	sw	zero,48(s1)
  p->parent = 0;
    80001d36:	0204bc23          	sd	zero,56(s1)
  p->name[0] = 0;
    80001d3a:	14048c23          	sb	zero,344(s1)
  p->chan = 0;
    80001d3e:	0204b023          	sd	zero,32(s1)
  p->killed = 0;
    80001d42:	0204a423          	sw	zero,40(s1)
  p->xstate = 0;
    80001d46:	0204a623          	sw	zero,44(s1)
  p->state = UNUSED;
    80001d4a:	0004ac23          	sw	zero,24(s1)
}
    80001d4e:	60e2                	ld	ra,24(sp)
    80001d50:	6442                	ld	s0,16(sp)
    80001d52:	64a2                	ld	s1,8(sp)
    80001d54:	6105                	addi	sp,sp,32
    80001d56:	8082                	ret

0000000080001d58 <allocproc>:
{
    80001d58:	1101                	addi	sp,sp,-32
    80001d5a:	ec06                	sd	ra,24(sp)
    80001d5c:	e822                	sd	s0,16(sp)
    80001d5e:	e426                	sd	s1,8(sp)
    80001d60:	e04a                	sd	s2,0(sp)
    80001d62:	1000                	addi	s0,sp,32
  for(p = proc; p < &proc[NPROC]; p++) {
    80001d64:	0000e497          	auipc	s1,0xe
    80001d68:	1c448493          	addi	s1,s1,452 # 8000ff28 <proc>
    80001d6c:	00022917          	auipc	s2,0x22
    80001d70:	1bc90913          	addi	s2,s2,444 # 80023f28 <tickslock>
    acquire(&p->lock);
    80001d74:	8526                	mv	a0,s1
    80001d76:	eb3fe0ef          	jal	80000c28 <acquire>
    if(p->state == UNUSED) {
    80001d7a:	4c9c                	lw	a5,24(s1)
    80001d7c:	cb91                	beqz	a5,80001d90 <allocproc+0x38>
      release(&p->lock);
    80001d7e:	8526                	mv	a0,s1
    80001d80:	f3dfe0ef          	jal	80000cbc <release>
  for(p = proc; p < &proc[NPROC]; p++) {
    80001d84:	50048493          	addi	s1,s1,1280
    80001d88:	ff2496e3          	bne	s1,s2,80001d74 <allocproc+0x1c>
  return 0;
    80001d8c:	4481                	li	s1,0
    80001d8e:	a089                	j	80001dd0 <allocproc+0x78>
  p->pid = allocpid();
    80001d90:	e71ff0ef          	jal	80001c00 <allocpid>
    80001d94:	d888                	sw	a0,48(s1)
  p->state = USED;
    80001d96:	4785                	li	a5,1
    80001d98:	cc9c                	sw	a5,24(s1)
  if((p->trapframe = (struct trapframe *)kalloc()) == 0){
    80001d9a:	dabfe0ef          	jal	80000b44 <kalloc>
    80001d9e:	892a                	mv	s2,a0
    80001da0:	eca8                	sd	a0,88(s1)
    80001da2:	cd15                	beqz	a0,80001dde <allocproc+0x86>
  p->pagetable = proc_pagetable(p);
    80001da4:	8526                	mv	a0,s1
    80001da6:	e99ff0ef          	jal	80001c3e <proc_pagetable>
    80001daa:	892a                	mv	s2,a0
    80001dac:	e8a8                	sd	a0,80(s1)
  if(p->pagetable == 0){
    80001dae:	c121                	beqz	a0,80001dee <allocproc+0x96>
  memset(&p->context, 0, sizeof(p->context));
    80001db0:	07000613          	li	a2,112
    80001db4:	4581                	li	a1,0
    80001db6:	06048513          	addi	a0,s1,96
    80001dba:	f3ffe0ef          	jal	80000cf8 <memset>
  p->context.ra = (uint64)forkret;
    80001dbe:	00000797          	auipc	a5,0x0
    80001dc2:	da878793          	addi	a5,a5,-600 # 80001b66 <forkret>
    80001dc6:	f0bc                	sd	a5,96(s1)
  p->context.sp = p->kstack + PGSIZE;
    80001dc8:	60bc                	ld	a5,64(s1)
    80001dca:	6705                	lui	a4,0x1
    80001dcc:	97ba                	add	a5,a5,a4
    80001dce:	f4bc                	sd	a5,104(s1)
}
    80001dd0:	8526                	mv	a0,s1
    80001dd2:	60e2                	ld	ra,24(sp)
    80001dd4:	6442                	ld	s0,16(sp)
    80001dd6:	64a2                	ld	s1,8(sp)
    80001dd8:	6902                	ld	s2,0(sp)
    80001dda:	6105                	addi	sp,sp,32
    80001ddc:	8082                	ret
    freeproc(p);
    80001dde:	8526                	mv	a0,s1
    80001de0:	f29ff0ef          	jal	80001d08 <freeproc>
    release(&p->lock);
    80001de4:	8526                	mv	a0,s1
    80001de6:	ed7fe0ef          	jal	80000cbc <release>
    return 0;
    80001dea:	84ca                	mv	s1,s2
    80001dec:	b7d5                	j	80001dd0 <allocproc+0x78>
    freeproc(p);
    80001dee:	8526                	mv	a0,s1
    80001df0:	f19ff0ef          	jal	80001d08 <freeproc>
    release(&p->lock);
    80001df4:	8526                	mv	a0,s1
    80001df6:	ec7fe0ef          	jal	80000cbc <release>
    return 0;
    80001dfa:	84ca                	mv	s1,s2
    80001dfc:	bfd1                	j	80001dd0 <allocproc+0x78>

0000000080001dfe <userinit>:
{
    80001dfe:	1101                	addi	sp,sp,-32
    80001e00:	ec06                	sd	ra,24(sp)
    80001e02:	e822                	sd	s0,16(sp)
    80001e04:	e426                	sd	s1,8(sp)
    80001e06:	1000                	addi	s0,sp,32
  p = allocproc();
    80001e08:	f51ff0ef          	jal	80001d58 <allocproc>
    80001e0c:	84aa                	mv	s1,a0
  initproc = p;
    80001e0e:	00006797          	auipc	a5,0x6
    80001e12:	bea7b123          	sd	a0,-1054(a5) # 800079f0 <initproc>
  p->cwd = namei("/");
    80001e16:	00005517          	auipc	a0,0x5
    80001e1a:	4d250513          	addi	a0,a0,1234 # 800072e8 <etext+0x2e8>
    80001e1e:	613010ef          	jal	80003c30 <namei>
    80001e22:	14a4b823          	sd	a0,336(s1)
  p->state = RUNNABLE;
    80001e26:	478d                	li	a5,3
    80001e28:	cc9c                	sw	a5,24(s1)
  release(&p->lock);
    80001e2a:	8526                	mv	a0,s1
    80001e2c:	e91fe0ef          	jal	80000cbc <release>
}
    80001e30:	60e2                	ld	ra,24(sp)
    80001e32:	6442                	ld	s0,16(sp)
    80001e34:	64a2                	ld	s1,8(sp)
    80001e36:	6105                	addi	sp,sp,32
    80001e38:	8082                	ret

0000000080001e3a <growproc>:
{
    80001e3a:	1101                	addi	sp,sp,-32
    80001e3c:	ec06                	sd	ra,24(sp)
    80001e3e:	e822                	sd	s0,16(sp)
    80001e40:	e426                	sd	s1,8(sp)
    80001e42:	e04a                	sd	s2,0(sp)
    80001e44:	1000                	addi	s0,sp,32
    80001e46:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80001e48:	cedff0ef          	jal	80001b34 <myproc>
    80001e4c:	892a                	mv	s2,a0
  sz = p->sz;
    80001e4e:	652c                	ld	a1,72(a0)
  if(n > 0){
    80001e50:	02905263          	blez	s1,80001e74 <growproc+0x3a>
    if(sz + n > TRAPFRAME) {
    80001e54:	95a6                	add	a1,a1,s1
    80001e56:	020007b7          	lui	a5,0x2000
    80001e5a:	17fd                	addi	a5,a5,-1 # 1ffffff <_entry-0x7e000001>
    80001e5c:	07b6                	slli	a5,a5,0xd
    80001e5e:	02b7e463          	bltu	a5,a1,80001e86 <growproc+0x4c>
  p->sz = sz;
    80001e62:	04b93423          	sd	a1,72(s2)
  return 0;
    80001e66:	4501                	li	a0,0
}
    80001e68:	60e2                	ld	ra,24(sp)
    80001e6a:	6442                	ld	s0,16(sp)
    80001e6c:	64a2                	ld	s1,8(sp)
    80001e6e:	6902                	ld	s2,0(sp)
    80001e70:	6105                	addi	sp,sp,32
    80001e72:	8082                	ret
  } else if(n < 0){
    80001e74:	fe04d7e3          	bgez	s1,80001e62 <growproc+0x28>
    sz = uvmdealloc(p->pagetable, sz, sz + n);
    80001e78:	00b48633          	add	a2,s1,a1
    80001e7c:	6928                	ld	a0,80(a0)
    80001e7e:	c3aff0ef          	jal	800012b8 <uvmdealloc>
    80001e82:	85aa                	mv	a1,a0
    80001e84:	bff9                	j	80001e62 <growproc+0x28>
      return -1;
    80001e86:	557d                	li	a0,-1
    80001e88:	b7c5                	j	80001e68 <growproc+0x2e>

0000000080001e8a <kfork>:
{
    80001e8a:	7139                	addi	sp,sp,-64
    80001e8c:	fc06                	sd	ra,56(sp)
    80001e8e:	f822                	sd	s0,48(sp)
    80001e90:	f426                	sd	s1,40(sp)
    80001e92:	e456                	sd	s5,8(sp)
    80001e94:	0080                	addi	s0,sp,64
  struct proc *p = myproc();
    80001e96:	c9fff0ef          	jal	80001b34 <myproc>
    80001e9a:	8aaa                	mv	s5,a0
  if((np = allocproc()) == 0){
    80001e9c:	ebdff0ef          	jal	80001d58 <allocproc>
    80001ea0:	0e050a63          	beqz	a0,80001f94 <kfork+0x10a>
    80001ea4:	e852                	sd	s4,16(sp)
    80001ea6:	8a2a                	mv	s4,a0
  if(uvmcopy(p->pagetable, np->pagetable, p->sz) < 0){
    80001ea8:	048ab603          	ld	a2,72(s5)
    80001eac:	692c                	ld	a1,80(a0)
    80001eae:	050ab503          	ld	a0,80(s5)
    80001eb2:	d82ff0ef          	jal	80001434 <uvmcopy>
    80001eb6:	04054863          	bltz	a0,80001f06 <kfork+0x7c>
    80001eba:	f04a                	sd	s2,32(sp)
    80001ebc:	ec4e                	sd	s3,24(sp)
  np->sz = p->sz;
    80001ebe:	048ab783          	ld	a5,72(s5)
    80001ec2:	04fa3423          	sd	a5,72(s4)
  *(np->trapframe) = *(p->trapframe);
    80001ec6:	058ab683          	ld	a3,88(s5)
    80001eca:	87b6                	mv	a5,a3
    80001ecc:	058a3703          	ld	a4,88(s4)
    80001ed0:	12068693          	addi	a3,a3,288
    80001ed4:	6388                	ld	a0,0(a5)
    80001ed6:	678c                	ld	a1,8(a5)
    80001ed8:	6b90                	ld	a2,16(a5)
    80001eda:	e308                	sd	a0,0(a4)
    80001edc:	e70c                	sd	a1,8(a4)
    80001ede:	eb10                	sd	a2,16(a4)
    80001ee0:	6f90                	ld	a2,24(a5)
    80001ee2:	ef10                	sd	a2,24(a4)
    80001ee4:	02078793          	addi	a5,a5,32
    80001ee8:	02070713          	addi	a4,a4,32 # 1020 <_entry-0x7fffefe0>
    80001eec:	fed794e3          	bne	a5,a3,80001ed4 <kfork+0x4a>
  np->trapframe->a0 = 0;
    80001ef0:	058a3783          	ld	a5,88(s4)
    80001ef4:	0607b823          	sd	zero,112(a5)
  for(i = 0; i < NOFILE; i++)
    80001ef8:	0d0a8493          	addi	s1,s5,208
    80001efc:	0d0a0913          	addi	s2,s4,208
    80001f00:	150a8993          	addi	s3,s5,336
    80001f04:	a831                	j	80001f20 <kfork+0x96>
    freeproc(np);
    80001f06:	8552                	mv	a0,s4
    80001f08:	e01ff0ef          	jal	80001d08 <freeproc>
    release(&np->lock);
    80001f0c:	8552                	mv	a0,s4
    80001f0e:	daffe0ef          	jal	80000cbc <release>
    return -1;
    80001f12:	54fd                	li	s1,-1
    80001f14:	6a42                	ld	s4,16(sp)
    80001f16:	a885                	j	80001f86 <kfork+0xfc>
  for(i = 0; i < NOFILE; i++)
    80001f18:	04a1                	addi	s1,s1,8
    80001f1a:	0921                	addi	s2,s2,8
    80001f1c:	01348963          	beq	s1,s3,80001f2e <kfork+0xa4>
    if(p->ofile[i])
    80001f20:	6088                	ld	a0,0(s1)
    80001f22:	d97d                	beqz	a0,80001f18 <kfork+0x8e>
      np->ofile[i] = filedup(p->ofile[i]);
    80001f24:	2c8020ef          	jal	800041ec <filedup>
    80001f28:	00a93023          	sd	a0,0(s2)
    80001f2c:	b7f5                	j	80001f18 <kfork+0x8e>
  np->cwd = idup(p->cwd);
    80001f2e:	150ab503          	ld	a0,336(s5)
    80001f32:	49a010ef          	jal	800033cc <idup>
    80001f36:	14aa3823          	sd	a0,336(s4)
  safestrcpy(np->name, p->name, sizeof(p->name));
    80001f3a:	4641                	li	a2,16
    80001f3c:	158a8593          	addi	a1,s5,344
    80001f40:	158a0513          	addi	a0,s4,344
    80001f44:	f09fe0ef          	jal	80000e4c <safestrcpy>
  pid = np->pid;
    80001f48:	030a2483          	lw	s1,48(s4)
  release(&np->lock);
    80001f4c:	8552                	mv	a0,s4
    80001f4e:	d6ffe0ef          	jal	80000cbc <release>
  acquire(&wait_lock);
    80001f52:	0000e517          	auipc	a0,0xe
    80001f56:	bbe50513          	addi	a0,a0,-1090 # 8000fb10 <wait_lock>
    80001f5a:	ccffe0ef          	jal	80000c28 <acquire>
  np->parent = p;
    80001f5e:	035a3c23          	sd	s5,56(s4)
  release(&wait_lock);
    80001f62:	0000e517          	auipc	a0,0xe
    80001f66:	bae50513          	addi	a0,a0,-1106 # 8000fb10 <wait_lock>
    80001f6a:	d53fe0ef          	jal	80000cbc <release>
  acquire(&np->lock);
    80001f6e:	8552                	mv	a0,s4
    80001f70:	cb9fe0ef          	jal	80000c28 <acquire>
  np->state = RUNNABLE;
    80001f74:	478d                	li	a5,3
    80001f76:	00fa2c23          	sw	a5,24(s4)
  release(&np->lock);
    80001f7a:	8552                	mv	a0,s4
    80001f7c:	d41fe0ef          	jal	80000cbc <release>
  return pid;
    80001f80:	7902                	ld	s2,32(sp)
    80001f82:	69e2                	ld	s3,24(sp)
    80001f84:	6a42                	ld	s4,16(sp)
}
    80001f86:	8526                	mv	a0,s1
    80001f88:	70e2                	ld	ra,56(sp)
    80001f8a:	7442                	ld	s0,48(sp)
    80001f8c:	74a2                	ld	s1,40(sp)
    80001f8e:	6aa2                	ld	s5,8(sp)
    80001f90:	6121                	addi	sp,sp,64
    80001f92:	8082                	ret
    return -1;
    80001f94:	54fd                	li	s1,-1
    80001f96:	bfc5                	j	80001f86 <kfork+0xfc>

0000000080001f98 <scheduler>:
{
    80001f98:	715d                	addi	sp,sp,-80
    80001f9a:	e486                	sd	ra,72(sp)
    80001f9c:	e0a2                	sd	s0,64(sp)
    80001f9e:	fc26                	sd	s1,56(sp)
    80001fa0:	f84a                	sd	s2,48(sp)
    80001fa2:	f44e                	sd	s3,40(sp)
    80001fa4:	f052                	sd	s4,32(sp)
    80001fa6:	ec56                	sd	s5,24(sp)
    80001fa8:	e85a                	sd	s6,16(sp)
    80001faa:	e45e                	sd	s7,8(sp)
    80001fac:	e062                	sd	s8,0(sp)
    80001fae:	0880                	addi	s0,sp,80
    80001fb0:	8792                	mv	a5,tp
  int id = r_tp();
    80001fb2:	2781                	sext.w	a5,a5
  c->proc = 0;
    80001fb4:	00779b13          	slli	s6,a5,0x7
    80001fb8:	0000e717          	auipc	a4,0xe
    80001fbc:	b4070713          	addi	a4,a4,-1216 # 8000faf8 <pid_lock>
    80001fc0:	975a                	add	a4,a4,s6
    80001fc2:	02073823          	sd	zero,48(a4)
        swtch(&c->context, &p->context);
    80001fc6:	0000e717          	auipc	a4,0xe
    80001fca:	b6a70713          	addi	a4,a4,-1174 # 8000fb30 <cpus+0x8>
    80001fce:	9b3a                	add	s6,s6,a4
        p->state = RUNNING;
    80001fd0:	4c11                	li	s8,4
        c->proc = p;
    80001fd2:	079e                	slli	a5,a5,0x7
    80001fd4:	0000ea17          	auipc	s4,0xe
    80001fd8:	b24a0a13          	addi	s4,s4,-1244 # 8000faf8 <pid_lock>
    80001fdc:	9a3e                	add	s4,s4,a5
        found = 1;
    80001fde:	4b85                	li	s7,1
    80001fe0:	a83d                	j	8000201e <scheduler+0x86>
      release(&p->lock);
    80001fe2:	8526                	mv	a0,s1
    80001fe4:	cd9fe0ef          	jal	80000cbc <release>
    for(p = proc; p < &proc[NPROC]; p++) {
    80001fe8:	50048493          	addi	s1,s1,1280
    80001fec:	03248563          	beq	s1,s2,80002016 <scheduler+0x7e>
      acquire(&p->lock);
    80001ff0:	8526                	mv	a0,s1
    80001ff2:	c37fe0ef          	jal	80000c28 <acquire>
      if(p->state == RUNNABLE) {
    80001ff6:	4c9c                	lw	a5,24(s1)
    80001ff8:	ff3795e3          	bne	a5,s3,80001fe2 <scheduler+0x4a>
        p->state = RUNNING;
    80001ffc:	0184ac23          	sw	s8,24(s1)
        c->proc = p;
    80002000:	029a3823          	sd	s1,48(s4)
        swtch(&c->context, &p->context);
    80002004:	06048593          	addi	a1,s1,96
    80002008:	855a                	mv	a0,s6
    8000200a:	5ba000ef          	jal	800025c4 <swtch>
        c->proc = 0;
    8000200e:	020a3823          	sd	zero,48(s4)
        found = 1;
    80002012:	8ade                	mv	s5,s7
    80002014:	b7f9                	j	80001fe2 <scheduler+0x4a>
    if(found == 0) {
    80002016:	000a9463          	bnez	s5,8000201e <scheduler+0x86>
      asm volatile("wfi");
    8000201a:	10500073          	wfi
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    8000201e:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80002022:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80002026:	10079073          	csrw	sstatus,a5
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    8000202a:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    8000202e:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80002030:	10079073          	csrw	sstatus,a5
    int found = 0;
    80002034:	4a81                	li	s5,0
    for(p = proc; p < &proc[NPROC]; p++) {
    80002036:	0000e497          	auipc	s1,0xe
    8000203a:	ef248493          	addi	s1,s1,-270 # 8000ff28 <proc>
      if(p->state == RUNNABLE) {
    8000203e:	498d                	li	s3,3
    for(p = proc; p < &proc[NPROC]; p++) {
    80002040:	00022917          	auipc	s2,0x22
    80002044:	ee890913          	addi	s2,s2,-280 # 80023f28 <tickslock>
    80002048:	b765                	j	80001ff0 <scheduler+0x58>

000000008000204a <sched>:
{
    8000204a:	7179                	addi	sp,sp,-48
    8000204c:	f406                	sd	ra,40(sp)
    8000204e:	f022                	sd	s0,32(sp)
    80002050:	ec26                	sd	s1,24(sp)
    80002052:	e84a                	sd	s2,16(sp)
    80002054:	e44e                	sd	s3,8(sp)
    80002056:	1800                	addi	s0,sp,48
  struct proc *p = myproc();
    80002058:	addff0ef          	jal	80001b34 <myproc>
    8000205c:	84aa                	mv	s1,a0
  if(!holding(&p->lock))
    8000205e:	b5bfe0ef          	jal	80000bb8 <holding>
    80002062:	c935                	beqz	a0,800020d6 <sched+0x8c>
  asm volatile("mv %0, tp" : "=r" (x) );
    80002064:	8792                	mv	a5,tp
  if(mycpu()->noff != 1)
    80002066:	2781                	sext.w	a5,a5
    80002068:	079e                	slli	a5,a5,0x7
    8000206a:	0000e717          	auipc	a4,0xe
    8000206e:	a8e70713          	addi	a4,a4,-1394 # 8000faf8 <pid_lock>
    80002072:	97ba                	add	a5,a5,a4
    80002074:	0a87a703          	lw	a4,168(a5)
    80002078:	4785                	li	a5,1
    8000207a:	06f71463          	bne	a4,a5,800020e2 <sched+0x98>
  if(p->state == RUNNING)
    8000207e:	4c98                	lw	a4,24(s1)
    80002080:	4791                	li	a5,4
    80002082:	06f70663          	beq	a4,a5,800020ee <sched+0xa4>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002086:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    8000208a:	8b89                	andi	a5,a5,2
  if(intr_get())
    8000208c:	e7bd                	bnez	a5,800020fa <sched+0xb0>
  asm volatile("mv %0, tp" : "=r" (x) );
    8000208e:	8792                	mv	a5,tp
  intena = mycpu()->intena;
    80002090:	0000e917          	auipc	s2,0xe
    80002094:	a6890913          	addi	s2,s2,-1432 # 8000faf8 <pid_lock>
    80002098:	2781                	sext.w	a5,a5
    8000209a:	079e                	slli	a5,a5,0x7
    8000209c:	97ca                	add	a5,a5,s2
    8000209e:	0ac7a983          	lw	s3,172(a5)
    800020a2:	8792                	mv	a5,tp
  swtch(&p->context, &mycpu()->context);
    800020a4:	2781                	sext.w	a5,a5
    800020a6:	079e                	slli	a5,a5,0x7
    800020a8:	07a1                	addi	a5,a5,8
    800020aa:	0000e597          	auipc	a1,0xe
    800020ae:	a7e58593          	addi	a1,a1,-1410 # 8000fb28 <cpus>
    800020b2:	95be                	add	a1,a1,a5
    800020b4:	06048513          	addi	a0,s1,96
    800020b8:	50c000ef          	jal	800025c4 <swtch>
    800020bc:	8792                	mv	a5,tp
  mycpu()->intena = intena;
    800020be:	2781                	sext.w	a5,a5
    800020c0:	079e                	slli	a5,a5,0x7
    800020c2:	993e                	add	s2,s2,a5
    800020c4:	0b392623          	sw	s3,172(s2)
}
    800020c8:	70a2                	ld	ra,40(sp)
    800020ca:	7402                	ld	s0,32(sp)
    800020cc:	64e2                	ld	s1,24(sp)
    800020ce:	6942                	ld	s2,16(sp)
    800020d0:	69a2                	ld	s3,8(sp)
    800020d2:	6145                	addi	sp,sp,48
    800020d4:	8082                	ret
    panic("sched p->lock");
    800020d6:	00005517          	auipc	a0,0x5
    800020da:	21a50513          	addi	a0,a0,538 # 800072f0 <etext+0x2f0>
    800020de:	f46fe0ef          	jal	80000824 <panic>
    panic("sched locks");
    800020e2:	00005517          	auipc	a0,0x5
    800020e6:	21e50513          	addi	a0,a0,542 # 80007300 <etext+0x300>
    800020ea:	f3afe0ef          	jal	80000824 <panic>
    panic("sched RUNNING");
    800020ee:	00005517          	auipc	a0,0x5
    800020f2:	22250513          	addi	a0,a0,546 # 80007310 <etext+0x310>
    800020f6:	f2efe0ef          	jal	80000824 <panic>
    panic("sched interruptible");
    800020fa:	00005517          	auipc	a0,0x5
    800020fe:	22650513          	addi	a0,a0,550 # 80007320 <etext+0x320>
    80002102:	f22fe0ef          	jal	80000824 <panic>

0000000080002106 <yield>:
{
    80002106:	1101                	addi	sp,sp,-32
    80002108:	ec06                	sd	ra,24(sp)
    8000210a:	e822                	sd	s0,16(sp)
    8000210c:	e426                	sd	s1,8(sp)
    8000210e:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    80002110:	a25ff0ef          	jal	80001b34 <myproc>
    80002114:	84aa                	mv	s1,a0
  acquire(&p->lock);
    80002116:	b13fe0ef          	jal	80000c28 <acquire>
  p->state = RUNNABLE;
    8000211a:	478d                	li	a5,3
    8000211c:	cc9c                	sw	a5,24(s1)
  sched();
    8000211e:	f2dff0ef          	jal	8000204a <sched>
  release(&p->lock);
    80002122:	8526                	mv	a0,s1
    80002124:	b99fe0ef          	jal	80000cbc <release>
}
    80002128:	60e2                	ld	ra,24(sp)
    8000212a:	6442                	ld	s0,16(sp)
    8000212c:	64a2                	ld	s1,8(sp)
    8000212e:	6105                	addi	sp,sp,32
    80002130:	8082                	ret

0000000080002132 <sleep>:

// Sleep on channel chan, releasing condition lock lk.
// Re-acquires lk when awakened.
void
sleep(void *chan, struct spinlock *lk)
{
    80002132:	7179                	addi	sp,sp,-48
    80002134:	f406                	sd	ra,40(sp)
    80002136:	f022                	sd	s0,32(sp)
    80002138:	ec26                	sd	s1,24(sp)
    8000213a:	e84a                	sd	s2,16(sp)
    8000213c:	e44e                	sd	s3,8(sp)
    8000213e:	1800                	addi	s0,sp,48
    80002140:	89aa                	mv	s3,a0
    80002142:	892e                	mv	s2,a1
  struct proc *p = myproc();
    80002144:	9f1ff0ef          	jal	80001b34 <myproc>
    80002148:	84aa                	mv	s1,a0
  // Once we hold p->lock, we can be
  // guaranteed that we won't miss any wakeup
  // (wakeup locks p->lock),
  // so it's okay to release lk.

  acquire(&p->lock);  //DOC: sleeplock1
    8000214a:	adffe0ef          	jal	80000c28 <acquire>
  release(lk);
    8000214e:	854a                	mv	a0,s2
    80002150:	b6dfe0ef          	jal	80000cbc <release>

  // Go to sleep.
  p->chan = chan;
    80002154:	0334b023          	sd	s3,32(s1)
  p->state = SLEEPING;
    80002158:	4789                	li	a5,2
    8000215a:	cc9c                	sw	a5,24(s1)

  sched();
    8000215c:	eefff0ef          	jal	8000204a <sched>

  // Tidy up.
  p->chan = 0;
    80002160:	0204b023          	sd	zero,32(s1)

  // Reacquire original lock.
  release(&p->lock);
    80002164:	8526                	mv	a0,s1
    80002166:	b57fe0ef          	jal	80000cbc <release>
  acquire(lk);
    8000216a:	854a                	mv	a0,s2
    8000216c:	abdfe0ef          	jal	80000c28 <acquire>
}
    80002170:	70a2                	ld	ra,40(sp)
    80002172:	7402                	ld	s0,32(sp)
    80002174:	64e2                	ld	s1,24(sp)
    80002176:	6942                	ld	s2,16(sp)
    80002178:	69a2                	ld	s3,8(sp)
    8000217a:	6145                	addi	sp,sp,48
    8000217c:	8082                	ret

000000008000217e <wakeup>:

// Wake up all processes sleeping on channel chan.
// Caller should hold the condition lock.
void
wakeup(void *chan)
{
    8000217e:	7139                	addi	sp,sp,-64
    80002180:	fc06                	sd	ra,56(sp)
    80002182:	f822                	sd	s0,48(sp)
    80002184:	f426                	sd	s1,40(sp)
    80002186:	f04a                	sd	s2,32(sp)
    80002188:	ec4e                	sd	s3,24(sp)
    8000218a:	e852                	sd	s4,16(sp)
    8000218c:	e456                	sd	s5,8(sp)
    8000218e:	0080                	addi	s0,sp,64
    80002190:	8a2a                	mv	s4,a0
  struct proc *p;

  for(p = proc; p < &proc[NPROC]; p++) {
    80002192:	0000e497          	auipc	s1,0xe
    80002196:	d9648493          	addi	s1,s1,-618 # 8000ff28 <proc>
    if(p != myproc()){
      acquire(&p->lock);
      if(p->state == SLEEPING && p->chan == chan) {
    8000219a:	4989                	li	s3,2
        p->state = RUNNABLE;
    8000219c:	4a8d                	li	s5,3
  for(p = proc; p < &proc[NPROC]; p++) {
    8000219e:	00022917          	auipc	s2,0x22
    800021a2:	d8a90913          	addi	s2,s2,-630 # 80023f28 <tickslock>
    800021a6:	a801                	j	800021b6 <wakeup+0x38>
      }
      release(&p->lock);
    800021a8:	8526                	mv	a0,s1
    800021aa:	b13fe0ef          	jal	80000cbc <release>
  for(p = proc; p < &proc[NPROC]; p++) {
    800021ae:	50048493          	addi	s1,s1,1280
    800021b2:	03248263          	beq	s1,s2,800021d6 <wakeup+0x58>
    if(p != myproc()){
    800021b6:	97fff0ef          	jal	80001b34 <myproc>
    800021ba:	fe950ae3          	beq	a0,s1,800021ae <wakeup+0x30>
      acquire(&p->lock);
    800021be:	8526                	mv	a0,s1
    800021c0:	a69fe0ef          	jal	80000c28 <acquire>
      if(p->state == SLEEPING && p->chan == chan) {
    800021c4:	4c9c                	lw	a5,24(s1)
    800021c6:	ff3791e3          	bne	a5,s3,800021a8 <wakeup+0x2a>
    800021ca:	709c                	ld	a5,32(s1)
    800021cc:	fd479ee3          	bne	a5,s4,800021a8 <wakeup+0x2a>
        p->state = RUNNABLE;
    800021d0:	0154ac23          	sw	s5,24(s1)
    800021d4:	bfd1                	j	800021a8 <wakeup+0x2a>
    }
  }
}
    800021d6:	70e2                	ld	ra,56(sp)
    800021d8:	7442                	ld	s0,48(sp)
    800021da:	74a2                	ld	s1,40(sp)
    800021dc:	7902                	ld	s2,32(sp)
    800021de:	69e2                	ld	s3,24(sp)
    800021e0:	6a42                	ld	s4,16(sp)
    800021e2:	6aa2                	ld	s5,8(sp)
    800021e4:	6121                	addi	sp,sp,64
    800021e6:	8082                	ret

00000000800021e8 <reparent>:
{
    800021e8:	7179                	addi	sp,sp,-48
    800021ea:	f406                	sd	ra,40(sp)
    800021ec:	f022                	sd	s0,32(sp)
    800021ee:	ec26                	sd	s1,24(sp)
    800021f0:	e84a                	sd	s2,16(sp)
    800021f2:	e44e                	sd	s3,8(sp)
    800021f4:	e052                	sd	s4,0(sp)
    800021f6:	1800                	addi	s0,sp,48
    800021f8:	892a                	mv	s2,a0
  for(pp = proc; pp < &proc[NPROC]; pp++){
    800021fa:	0000e497          	auipc	s1,0xe
    800021fe:	d2e48493          	addi	s1,s1,-722 # 8000ff28 <proc>
      pp->parent = initproc;
    80002202:	00005a17          	auipc	s4,0x5
    80002206:	7eea0a13          	addi	s4,s4,2030 # 800079f0 <initproc>
  for(pp = proc; pp < &proc[NPROC]; pp++){
    8000220a:	00022997          	auipc	s3,0x22
    8000220e:	d1e98993          	addi	s3,s3,-738 # 80023f28 <tickslock>
    80002212:	a029                	j	8000221c <reparent+0x34>
    80002214:	50048493          	addi	s1,s1,1280
    80002218:	01348b63          	beq	s1,s3,8000222e <reparent+0x46>
    if(pp->parent == p){
    8000221c:	7c9c                	ld	a5,56(s1)
    8000221e:	ff279be3          	bne	a5,s2,80002214 <reparent+0x2c>
      pp->parent = initproc;
    80002222:	000a3503          	ld	a0,0(s4)
    80002226:	fc88                	sd	a0,56(s1)
      wakeup(initproc);
    80002228:	f57ff0ef          	jal	8000217e <wakeup>
    8000222c:	b7e5                	j	80002214 <reparent+0x2c>
}
    8000222e:	70a2                	ld	ra,40(sp)
    80002230:	7402                	ld	s0,32(sp)
    80002232:	64e2                	ld	s1,24(sp)
    80002234:	6942                	ld	s2,16(sp)
    80002236:	69a2                	ld	s3,8(sp)
    80002238:	6a02                	ld	s4,0(sp)
    8000223a:	6145                	addi	sp,sp,48
    8000223c:	8082                	ret

000000008000223e <kexit>:
{
    8000223e:	7179                	addi	sp,sp,-48
    80002240:	f406                	sd	ra,40(sp)
    80002242:	f022                	sd	s0,32(sp)
    80002244:	ec26                	sd	s1,24(sp)
    80002246:	e84a                	sd	s2,16(sp)
    80002248:	e44e                	sd	s3,8(sp)
    8000224a:	e052                	sd	s4,0(sp)
    8000224c:	1800                	addi	s0,sp,48
    8000224e:	8a2a                	mv	s4,a0
  struct proc *p = myproc();
    80002250:	8e5ff0ef          	jal	80001b34 <myproc>
    80002254:	89aa                	mv	s3,a0
  if(p == initproc)
    80002256:	00005797          	auipc	a5,0x5
    8000225a:	79a7b783          	ld	a5,1946(a5) # 800079f0 <initproc>
    8000225e:	0d050493          	addi	s1,a0,208
    80002262:	15050913          	addi	s2,a0,336
    80002266:	00a79b63          	bne	a5,a0,8000227c <kexit+0x3e>
    panic("init exiting");
    8000226a:	00005517          	auipc	a0,0x5
    8000226e:	0ce50513          	addi	a0,a0,206 # 80007338 <etext+0x338>
    80002272:	db2fe0ef          	jal	80000824 <panic>
  for(int fd = 0; fd < NOFILE; fd++){
    80002276:	04a1                	addi	s1,s1,8
    80002278:	01248963          	beq	s1,s2,8000228a <kexit+0x4c>
    if(p->ofile[fd]){
    8000227c:	6088                	ld	a0,0(s1)
    8000227e:	dd65                	beqz	a0,80002276 <kexit+0x38>
      fileclose(f);
    80002280:	7b3010ef          	jal	80004232 <fileclose>
      p->ofile[fd] = 0;
    80002284:	0004b023          	sd	zero,0(s1)
    80002288:	b7fd                	j	80002276 <kexit+0x38>
  begin_op();
    8000228a:	385010ef          	jal	80003e0e <begin_op>
  iput(p->cwd);
    8000228e:	1509b503          	ld	a0,336(s3)
    80002292:	2f2010ef          	jal	80003584 <iput>
  end_op();
    80002296:	3e9010ef          	jal	80003e7e <end_op>
  p->cwd = 0;
    8000229a:	1409b823          	sd	zero,336(s3)
  acquire(&wait_lock);
    8000229e:	0000e517          	auipc	a0,0xe
    800022a2:	87250513          	addi	a0,a0,-1934 # 8000fb10 <wait_lock>
    800022a6:	983fe0ef          	jal	80000c28 <acquire>
  reparent(p);
    800022aa:	854e                	mv	a0,s3
    800022ac:	f3dff0ef          	jal	800021e8 <reparent>
  wakeup(p->parent);
    800022b0:	0389b503          	ld	a0,56(s3)
    800022b4:	ecbff0ef          	jal	8000217e <wakeup>
  acquire(&p->lock);
    800022b8:	854e                	mv	a0,s3
    800022ba:	96ffe0ef          	jal	80000c28 <acquire>
  p->xstate = status;
    800022be:	0349a623          	sw	s4,44(s3)
  p->state = ZOMBIE;
    800022c2:	4795                	li	a5,5
    800022c4:	00f9ac23          	sw	a5,24(s3)
  release(&wait_lock);
    800022c8:	0000e517          	auipc	a0,0xe
    800022cc:	84850513          	addi	a0,a0,-1976 # 8000fb10 <wait_lock>
    800022d0:	9edfe0ef          	jal	80000cbc <release>
  sched();
    800022d4:	d77ff0ef          	jal	8000204a <sched>
  panic("zombie exit");
    800022d8:	00005517          	auipc	a0,0x5
    800022dc:	07050513          	addi	a0,a0,112 # 80007348 <etext+0x348>
    800022e0:	d44fe0ef          	jal	80000824 <panic>

00000000800022e4 <kkill>:
// Kill the process with the given pid.
// The victim won't exit until it tries to return
// to user space (see usertrap() in trap.c).
int
kkill(int pid)
{
    800022e4:	7179                	addi	sp,sp,-48
    800022e6:	f406                	sd	ra,40(sp)
    800022e8:	f022                	sd	s0,32(sp)
    800022ea:	ec26                	sd	s1,24(sp)
    800022ec:	e84a                	sd	s2,16(sp)
    800022ee:	e44e                	sd	s3,8(sp)
    800022f0:	1800                	addi	s0,sp,48
    800022f2:	892a                	mv	s2,a0
  struct proc *p;

  for(p = proc; p < &proc[NPROC]; p++){
    800022f4:	0000e497          	auipc	s1,0xe
    800022f8:	c3448493          	addi	s1,s1,-972 # 8000ff28 <proc>
    800022fc:	00022997          	auipc	s3,0x22
    80002300:	c2c98993          	addi	s3,s3,-980 # 80023f28 <tickslock>
    acquire(&p->lock);
    80002304:	8526                	mv	a0,s1
    80002306:	923fe0ef          	jal	80000c28 <acquire>
    if(p->pid == pid){
    8000230a:	589c                	lw	a5,48(s1)
    8000230c:	01278b63          	beq	a5,s2,80002322 <kkill+0x3e>
        p->state = RUNNABLE;
      }
      release(&p->lock);
      return 0;
    }
    release(&p->lock);
    80002310:	8526                	mv	a0,s1
    80002312:	9abfe0ef          	jal	80000cbc <release>
  for(p = proc; p < &proc[NPROC]; p++){
    80002316:	50048493          	addi	s1,s1,1280
    8000231a:	ff3495e3          	bne	s1,s3,80002304 <kkill+0x20>
  }
  return -1;
    8000231e:	557d                	li	a0,-1
    80002320:	a819                	j	80002336 <kkill+0x52>
      p->killed = 1;
    80002322:	4785                	li	a5,1
    80002324:	d49c                	sw	a5,40(s1)
      if(p->state == SLEEPING){
    80002326:	4c98                	lw	a4,24(s1)
    80002328:	4789                	li	a5,2
    8000232a:	00f70d63          	beq	a4,a5,80002344 <kkill+0x60>
      release(&p->lock);
    8000232e:	8526                	mv	a0,s1
    80002330:	98dfe0ef          	jal	80000cbc <release>
      return 0;
    80002334:	4501                	li	a0,0
}
    80002336:	70a2                	ld	ra,40(sp)
    80002338:	7402                	ld	s0,32(sp)
    8000233a:	64e2                	ld	s1,24(sp)
    8000233c:	6942                	ld	s2,16(sp)
    8000233e:	69a2                	ld	s3,8(sp)
    80002340:	6145                	addi	sp,sp,48
    80002342:	8082                	ret
        p->state = RUNNABLE;
    80002344:	478d                	li	a5,3
    80002346:	cc9c                	sw	a5,24(s1)
    80002348:	b7dd                	j	8000232e <kkill+0x4a>

000000008000234a <setkilled>:

void
setkilled(struct proc *p)
{
    8000234a:	1101                	addi	sp,sp,-32
    8000234c:	ec06                	sd	ra,24(sp)
    8000234e:	e822                	sd	s0,16(sp)
    80002350:	e426                	sd	s1,8(sp)
    80002352:	1000                	addi	s0,sp,32
    80002354:	84aa                	mv	s1,a0
  acquire(&p->lock);
    80002356:	8d3fe0ef          	jal	80000c28 <acquire>
  p->killed = 1;
    8000235a:	4785                	li	a5,1
    8000235c:	d49c                	sw	a5,40(s1)
  release(&p->lock);
    8000235e:	8526                	mv	a0,s1
    80002360:	95dfe0ef          	jal	80000cbc <release>
}
    80002364:	60e2                	ld	ra,24(sp)
    80002366:	6442                	ld	s0,16(sp)
    80002368:	64a2                	ld	s1,8(sp)
    8000236a:	6105                	addi	sp,sp,32
    8000236c:	8082                	ret

000000008000236e <killed>:

int
killed(struct proc *p)
{
    8000236e:	1101                	addi	sp,sp,-32
    80002370:	ec06                	sd	ra,24(sp)
    80002372:	e822                	sd	s0,16(sp)
    80002374:	e426                	sd	s1,8(sp)
    80002376:	e04a                	sd	s2,0(sp)
    80002378:	1000                	addi	s0,sp,32
    8000237a:	84aa                	mv	s1,a0
  int k;
  
  acquire(&p->lock);
    8000237c:	8adfe0ef          	jal	80000c28 <acquire>
  k = p->killed;
    80002380:	549c                	lw	a5,40(s1)
    80002382:	893e                	mv	s2,a5
  release(&p->lock);
    80002384:	8526                	mv	a0,s1
    80002386:	937fe0ef          	jal	80000cbc <release>
  return k;
}
    8000238a:	854a                	mv	a0,s2
    8000238c:	60e2                	ld	ra,24(sp)
    8000238e:	6442                	ld	s0,16(sp)
    80002390:	64a2                	ld	s1,8(sp)
    80002392:	6902                	ld	s2,0(sp)
    80002394:	6105                	addi	sp,sp,32
    80002396:	8082                	ret

0000000080002398 <kwait>:
{
    80002398:	715d                	addi	sp,sp,-80
    8000239a:	e486                	sd	ra,72(sp)
    8000239c:	e0a2                	sd	s0,64(sp)
    8000239e:	fc26                	sd	s1,56(sp)
    800023a0:	f84a                	sd	s2,48(sp)
    800023a2:	f44e                	sd	s3,40(sp)
    800023a4:	f052                	sd	s4,32(sp)
    800023a6:	ec56                	sd	s5,24(sp)
    800023a8:	e85a                	sd	s6,16(sp)
    800023aa:	e45e                	sd	s7,8(sp)
    800023ac:	0880                	addi	s0,sp,80
    800023ae:	8baa                	mv	s7,a0
  struct proc *p = myproc();
    800023b0:	f84ff0ef          	jal	80001b34 <myproc>
    800023b4:	892a                	mv	s2,a0
  acquire(&wait_lock);
    800023b6:	0000d517          	auipc	a0,0xd
    800023ba:	75a50513          	addi	a0,a0,1882 # 8000fb10 <wait_lock>
    800023be:	86bfe0ef          	jal	80000c28 <acquire>
        if(pp->state == ZOMBIE){
    800023c2:	4a15                	li	s4,5
        havekids = 1;
    800023c4:	4a85                	li	s5,1
    for(pp = proc; pp < &proc[NPROC]; pp++){
    800023c6:	00022997          	auipc	s3,0x22
    800023ca:	b6298993          	addi	s3,s3,-1182 # 80023f28 <tickslock>
    sleep(p, &wait_lock);  //DOC: wait-sleep
    800023ce:	0000db17          	auipc	s6,0xd
    800023d2:	742b0b13          	addi	s6,s6,1858 # 8000fb10 <wait_lock>
    800023d6:	a869                	j	80002470 <kwait+0xd8>
          pid = pp->pid;
    800023d8:	0304a983          	lw	s3,48(s1)
          if(addr != 0 && copyout(p->pagetable, addr, (char *)&pp->xstate,
    800023dc:	000b8c63          	beqz	s7,800023f4 <kwait+0x5c>
    800023e0:	4691                	li	a3,4
    800023e2:	02c48613          	addi	a2,s1,44
    800023e6:	85de                	mv	a1,s7
    800023e8:	05093503          	ld	a0,80(s2)
    800023ec:	a68ff0ef          	jal	80001654 <copyout>
    800023f0:	02054a63          	bltz	a0,80002424 <kwait+0x8c>
          freeproc(pp);
    800023f4:	8526                	mv	a0,s1
    800023f6:	913ff0ef          	jal	80001d08 <freeproc>
          release(&pp->lock);
    800023fa:	8526                	mv	a0,s1
    800023fc:	8c1fe0ef          	jal	80000cbc <release>
          release(&wait_lock);
    80002400:	0000d517          	auipc	a0,0xd
    80002404:	71050513          	addi	a0,a0,1808 # 8000fb10 <wait_lock>
    80002408:	8b5fe0ef          	jal	80000cbc <release>
}
    8000240c:	854e                	mv	a0,s3
    8000240e:	60a6                	ld	ra,72(sp)
    80002410:	6406                	ld	s0,64(sp)
    80002412:	74e2                	ld	s1,56(sp)
    80002414:	7942                	ld	s2,48(sp)
    80002416:	79a2                	ld	s3,40(sp)
    80002418:	7a02                	ld	s4,32(sp)
    8000241a:	6ae2                	ld	s5,24(sp)
    8000241c:	6b42                	ld	s6,16(sp)
    8000241e:	6ba2                	ld	s7,8(sp)
    80002420:	6161                	addi	sp,sp,80
    80002422:	8082                	ret
            release(&pp->lock);
    80002424:	8526                	mv	a0,s1
    80002426:	897fe0ef          	jal	80000cbc <release>
            release(&wait_lock);
    8000242a:	0000d517          	auipc	a0,0xd
    8000242e:	6e650513          	addi	a0,a0,1766 # 8000fb10 <wait_lock>
    80002432:	88bfe0ef          	jal	80000cbc <release>
            return -1;
    80002436:	59fd                	li	s3,-1
    80002438:	bfd1                	j	8000240c <kwait+0x74>
    for(pp = proc; pp < &proc[NPROC]; pp++){
    8000243a:	50048493          	addi	s1,s1,1280
    8000243e:	03348063          	beq	s1,s3,8000245e <kwait+0xc6>
      if(pp->parent == p){
    80002442:	7c9c                	ld	a5,56(s1)
    80002444:	ff279be3          	bne	a5,s2,8000243a <kwait+0xa2>
        acquire(&pp->lock);
    80002448:	8526                	mv	a0,s1
    8000244a:	fdefe0ef          	jal	80000c28 <acquire>
        if(pp->state == ZOMBIE){
    8000244e:	4c9c                	lw	a5,24(s1)
    80002450:	f94784e3          	beq	a5,s4,800023d8 <kwait+0x40>
        release(&pp->lock);
    80002454:	8526                	mv	a0,s1
    80002456:	867fe0ef          	jal	80000cbc <release>
        havekids = 1;
    8000245a:	8756                	mv	a4,s5
    8000245c:	bff9                	j	8000243a <kwait+0xa2>
    if(!havekids || killed(p)){
    8000245e:	cf19                	beqz	a4,8000247c <kwait+0xe4>
    80002460:	854a                	mv	a0,s2
    80002462:	f0dff0ef          	jal	8000236e <killed>
    80002466:	e919                	bnez	a0,8000247c <kwait+0xe4>
    sleep(p, &wait_lock);  //DOC: wait-sleep
    80002468:	85da                	mv	a1,s6
    8000246a:	854a                	mv	a0,s2
    8000246c:	cc7ff0ef          	jal	80002132 <sleep>
    havekids = 0;
    80002470:	4701                	li	a4,0
    for(pp = proc; pp < &proc[NPROC]; pp++){
    80002472:	0000e497          	auipc	s1,0xe
    80002476:	ab648493          	addi	s1,s1,-1354 # 8000ff28 <proc>
    8000247a:	b7e1                	j	80002442 <kwait+0xaa>
      release(&wait_lock);
    8000247c:	0000d517          	auipc	a0,0xd
    80002480:	69450513          	addi	a0,a0,1684 # 8000fb10 <wait_lock>
    80002484:	839fe0ef          	jal	80000cbc <release>
      return -1;
    80002488:	59fd                	li	s3,-1
    8000248a:	b749                	j	8000240c <kwait+0x74>

000000008000248c <either_copyout>:
// Copy to either a user address, or kernel address,
// depending on usr_dst.
// Returns 0 on success, -1 on error.
int
either_copyout(int user_dst, uint64 dst, void *src, uint64 len)
{
    8000248c:	7179                	addi	sp,sp,-48
    8000248e:	f406                	sd	ra,40(sp)
    80002490:	f022                	sd	s0,32(sp)
    80002492:	ec26                	sd	s1,24(sp)
    80002494:	e84a                	sd	s2,16(sp)
    80002496:	e44e                	sd	s3,8(sp)
    80002498:	e052                	sd	s4,0(sp)
    8000249a:	1800                	addi	s0,sp,48
    8000249c:	84aa                	mv	s1,a0
    8000249e:	8a2e                	mv	s4,a1
    800024a0:	89b2                	mv	s3,a2
    800024a2:	8936                	mv	s2,a3
  struct proc *p = myproc();
    800024a4:	e90ff0ef          	jal	80001b34 <myproc>
  if(user_dst){
    800024a8:	cc99                	beqz	s1,800024c6 <either_copyout+0x3a>
    return copyout(p->pagetable, dst, src, len);
    800024aa:	86ca                	mv	a3,s2
    800024ac:	864e                	mv	a2,s3
    800024ae:	85d2                	mv	a1,s4
    800024b0:	6928                	ld	a0,80(a0)
    800024b2:	9a2ff0ef          	jal	80001654 <copyout>
  } else {
    memmove((char *)dst, src, len);
    return 0;
  }
}
    800024b6:	70a2                	ld	ra,40(sp)
    800024b8:	7402                	ld	s0,32(sp)
    800024ba:	64e2                	ld	s1,24(sp)
    800024bc:	6942                	ld	s2,16(sp)
    800024be:	69a2                	ld	s3,8(sp)
    800024c0:	6a02                	ld	s4,0(sp)
    800024c2:	6145                	addi	sp,sp,48
    800024c4:	8082                	ret
    memmove((char *)dst, src, len);
    800024c6:	0009061b          	sext.w	a2,s2
    800024ca:	85ce                	mv	a1,s3
    800024cc:	8552                	mv	a0,s4
    800024ce:	88bfe0ef          	jal	80000d58 <memmove>
    return 0;
    800024d2:	8526                	mv	a0,s1
    800024d4:	b7cd                	j	800024b6 <either_copyout+0x2a>

00000000800024d6 <either_copyin>:
// Copy from either a user address, or kernel address,
// depending on usr_src.
// Returns 0 on success, -1 on error.
int
either_copyin(void *dst, int user_src, uint64 src, uint64 len)
{
    800024d6:	7179                	addi	sp,sp,-48
    800024d8:	f406                	sd	ra,40(sp)
    800024da:	f022                	sd	s0,32(sp)
    800024dc:	ec26                	sd	s1,24(sp)
    800024de:	e84a                	sd	s2,16(sp)
    800024e0:	e44e                	sd	s3,8(sp)
    800024e2:	e052                	sd	s4,0(sp)
    800024e4:	1800                	addi	s0,sp,48
    800024e6:	8a2a                	mv	s4,a0
    800024e8:	84ae                	mv	s1,a1
    800024ea:	89b2                	mv	s3,a2
    800024ec:	8936                	mv	s2,a3
  struct proc *p = myproc();
    800024ee:	e46ff0ef          	jal	80001b34 <myproc>
  if(user_src){
    800024f2:	cc99                	beqz	s1,80002510 <either_copyin+0x3a>
    return copyin(p->pagetable, dst, src, len);
    800024f4:	86ca                	mv	a3,s2
    800024f6:	864e                	mv	a2,s3
    800024f8:	85d2                	mv	a1,s4
    800024fa:	6928                	ld	a0,80(a0)
    800024fc:	a16ff0ef          	jal	80001712 <copyin>
  } else {
    memmove(dst, (char*)src, len);
    return 0;
  }
}
    80002500:	70a2                	ld	ra,40(sp)
    80002502:	7402                	ld	s0,32(sp)
    80002504:	64e2                	ld	s1,24(sp)
    80002506:	6942                	ld	s2,16(sp)
    80002508:	69a2                	ld	s3,8(sp)
    8000250a:	6a02                	ld	s4,0(sp)
    8000250c:	6145                	addi	sp,sp,48
    8000250e:	8082                	ret
    memmove(dst, (char*)src, len);
    80002510:	0009061b          	sext.w	a2,s2
    80002514:	85ce                	mv	a1,s3
    80002516:	8552                	mv	a0,s4
    80002518:	841fe0ef          	jal	80000d58 <memmove>
    return 0;
    8000251c:	8526                	mv	a0,s1
    8000251e:	b7cd                	j	80002500 <either_copyin+0x2a>

0000000080002520 <procdump>:
// Print a process listing to console.  For debugging.
// Runs when user types ^P on console.
// No lock to avoid wedging a stuck machine further.
void
procdump(void)
{
    80002520:	715d                	addi	sp,sp,-80
    80002522:	e486                	sd	ra,72(sp)
    80002524:	e0a2                	sd	s0,64(sp)
    80002526:	fc26                	sd	s1,56(sp)
    80002528:	f84a                	sd	s2,48(sp)
    8000252a:	f44e                	sd	s3,40(sp)
    8000252c:	f052                	sd	s4,32(sp)
    8000252e:	ec56                	sd	s5,24(sp)
    80002530:	e85a                	sd	s6,16(sp)
    80002532:	e45e                	sd	s7,8(sp)
    80002534:	0880                	addi	s0,sp,80
  [ZOMBIE]    "zombie"
  };
  struct proc *p;
  char *state;

  printf("\n");
    80002536:	00005517          	auipc	a0,0x5
    8000253a:	cca50513          	addi	a0,a0,-822 # 80007200 <etext+0x200>
    8000253e:	fbdfd0ef          	jal	800004fa <printf>
  for(p = proc; p < &proc[NPROC]; p++){
    80002542:	0000e497          	auipc	s1,0xe
    80002546:	b3e48493          	addi	s1,s1,-1218 # 80010080 <proc+0x158>
    8000254a:	00022917          	auipc	s2,0x22
    8000254e:	b3690913          	addi	s2,s2,-1226 # 80024080 <bcache+0x140>
    if(p->state == UNUSED)
      continue;
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80002552:	4b15                	li	s6,5
      state = states[p->state];
    else
      state = "???";
    80002554:	00005997          	auipc	s3,0x5
    80002558:	e0498993          	addi	s3,s3,-508 # 80007358 <etext+0x358>
    printf("%d %s %s", p->pid, state, p->name);
    8000255c:	00005a97          	auipc	s5,0x5
    80002560:	e04a8a93          	addi	s5,s5,-508 # 80007360 <etext+0x360>
    printf("\n");
    80002564:	00005a17          	auipc	s4,0x5
    80002568:	c9ca0a13          	addi	s4,s4,-868 # 80007200 <etext+0x200>
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    8000256c:	00005b97          	auipc	s7,0x5
    80002570:	354b8b93          	addi	s7,s7,852 # 800078c0 <states.0>
    80002574:	a829                	j	8000258e <procdump+0x6e>
    printf("%d %s %s", p->pid, state, p->name);
    80002576:	ed86a583          	lw	a1,-296(a3)
    8000257a:	8556                	mv	a0,s5
    8000257c:	f7ffd0ef          	jal	800004fa <printf>
    printf("\n");
    80002580:	8552                	mv	a0,s4
    80002582:	f79fd0ef          	jal	800004fa <printf>
  for(p = proc; p < &proc[NPROC]; p++){
    80002586:	50048493          	addi	s1,s1,1280
    8000258a:	03248263          	beq	s1,s2,800025ae <procdump+0x8e>
    if(p->state == UNUSED)
    8000258e:	86a6                	mv	a3,s1
    80002590:	ec04a783          	lw	a5,-320(s1)
    80002594:	dbed                	beqz	a5,80002586 <procdump+0x66>
      state = "???";
    80002596:	864e                	mv	a2,s3
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80002598:	fcfb6fe3          	bltu	s6,a5,80002576 <procdump+0x56>
    8000259c:	02079713          	slli	a4,a5,0x20
    800025a0:	01d75793          	srli	a5,a4,0x1d
    800025a4:	97de                	add	a5,a5,s7
    800025a6:	6390                	ld	a2,0(a5)
    800025a8:	f679                	bnez	a2,80002576 <procdump+0x56>
      state = "???";
    800025aa:	864e                	mv	a2,s3
    800025ac:	b7e9                	j	80002576 <procdump+0x56>
  }
}
    800025ae:	60a6                	ld	ra,72(sp)
    800025b0:	6406                	ld	s0,64(sp)
    800025b2:	74e2                	ld	s1,56(sp)
    800025b4:	7942                	ld	s2,48(sp)
    800025b6:	79a2                	ld	s3,40(sp)
    800025b8:	7a02                	ld	s4,32(sp)
    800025ba:	6ae2                	ld	s5,24(sp)
    800025bc:	6b42                	ld	s6,16(sp)
    800025be:	6ba2                	ld	s7,8(sp)
    800025c0:	6161                	addi	sp,sp,80
    800025c2:	8082                	ret

00000000800025c4 <swtch>:
# Save current registers in old. Load from new.	


.globl swtch
swtch:
        sd ra, 0(a0)
    800025c4:	00153023          	sd	ra,0(a0)
        sd sp, 8(a0)
    800025c8:	00253423          	sd	sp,8(a0)
        sd s0, 16(a0)
    800025cc:	e900                	sd	s0,16(a0)
        sd s1, 24(a0)
    800025ce:	ed04                	sd	s1,24(a0)
        sd s2, 32(a0)
    800025d0:	03253023          	sd	s2,32(a0)
        sd s3, 40(a0)
    800025d4:	03353423          	sd	s3,40(a0)
        sd s4, 48(a0)
    800025d8:	03453823          	sd	s4,48(a0)
        sd s5, 56(a0)
    800025dc:	03553c23          	sd	s5,56(a0)
        sd s6, 64(a0)
    800025e0:	05653023          	sd	s6,64(a0)
        sd s7, 72(a0)
    800025e4:	05753423          	sd	s7,72(a0)
        sd s8, 80(a0)
    800025e8:	05853823          	sd	s8,80(a0)
        sd s9, 88(a0)
    800025ec:	05953c23          	sd	s9,88(a0)
        sd s10, 96(a0)
    800025f0:	07a53023          	sd	s10,96(a0)
        sd s11, 104(a0)
    800025f4:	07b53423          	sd	s11,104(a0)

        ld ra, 0(a1)
    800025f8:	0005b083          	ld	ra,0(a1)
        ld sp, 8(a1)
    800025fc:	0085b103          	ld	sp,8(a1)
        ld s0, 16(a1)
    80002600:	6980                	ld	s0,16(a1)
        ld s1, 24(a1)
    80002602:	6d84                	ld	s1,24(a1)
        ld s2, 32(a1)
    80002604:	0205b903          	ld	s2,32(a1)
        ld s3, 40(a1)
    80002608:	0285b983          	ld	s3,40(a1)
        ld s4, 48(a1)
    8000260c:	0305ba03          	ld	s4,48(a1)
        ld s5, 56(a1)
    80002610:	0385ba83          	ld	s5,56(a1)
        ld s6, 64(a1)
    80002614:	0405bb03          	ld	s6,64(a1)
        ld s7, 72(a1)
    80002618:	0485bb83          	ld	s7,72(a1)
        ld s8, 80(a1)
    8000261c:	0505bc03          	ld	s8,80(a1)
        ld s9, 88(a1)
    80002620:	0585bc83          	ld	s9,88(a1)
        ld s10, 96(a1)
    80002624:	0605bd03          	ld	s10,96(a1)
        ld s11, 104(a1)
    80002628:	0685bd83          	ld	s11,104(a1)
        
        ret
    8000262c:	8082                	ret

000000008000262e <trapinit>:

extern int devintr();

void
trapinit(void)
{
    8000262e:	1141                	addi	sp,sp,-16
    80002630:	e406                	sd	ra,8(sp)
    80002632:	e022                	sd	s0,0(sp)
    80002634:	0800                	addi	s0,sp,16
  initlock(&tickslock, "time");
    80002636:	00005597          	auipc	a1,0x5
    8000263a:	d6a58593          	addi	a1,a1,-662 # 800073a0 <etext+0x3a0>
    8000263e:	00022517          	auipc	a0,0x22
    80002642:	8ea50513          	addi	a0,a0,-1814 # 80023f28 <tickslock>
    80002646:	d58fe0ef          	jal	80000b9e <initlock>
}
    8000264a:	60a2                	ld	ra,8(sp)
    8000264c:	6402                	ld	s0,0(sp)
    8000264e:	0141                	addi	sp,sp,16
    80002650:	8082                	ret

0000000080002652 <trapinithart>:

// set up to take exceptions and traps while in the kernel.
void
trapinithart(void)
{
    80002652:	1141                	addi	sp,sp,-16
    80002654:	e406                	sd	ra,8(sp)
    80002656:	e022                	sd	s0,0(sp)
    80002658:	0800                	addi	s0,sp,16
  asm volatile("csrw stvec, %0" : : "r" (x));
    8000265a:	00003797          	auipc	a5,0x3
    8000265e:	fd678793          	addi	a5,a5,-42 # 80005630 <kernelvec>
    80002662:	10579073          	csrw	stvec,a5
  w_stvec((uint64)kernelvec);
}
    80002666:	60a2                	ld	ra,8(sp)
    80002668:	6402                	ld	s0,0(sp)
    8000266a:	0141                	addi	sp,sp,16
    8000266c:	8082                	ret

000000008000266e <prepare_return>:
//
// set up trapframe and control registers for a return to user space
//
void
prepare_return(void)
{
    8000266e:	1141                	addi	sp,sp,-16
    80002670:	e406                	sd	ra,8(sp)
    80002672:	e022                	sd	s0,0(sp)
    80002674:	0800                	addi	s0,sp,16
  struct proc *p = myproc();
    80002676:	cbeff0ef          	jal	80001b34 <myproc>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    8000267a:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    8000267e:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80002680:	10079073          	csrw	sstatus,a5
  // kerneltrap() to usertrap(). because a trap from kernel
  // code to usertrap would be a disaster, turn off interrupts.
  intr_off();

  // send syscalls, interrupts, and exceptions to uservec in trampoline.S
  uint64 trampoline_uservec = TRAMPOLINE + (uservec - trampoline);
    80002684:	04000737          	lui	a4,0x4000
    80002688:	177d                	addi	a4,a4,-1 # 3ffffff <_entry-0x7c000001>
    8000268a:	0732                	slli	a4,a4,0xc
    8000268c:	00004797          	auipc	a5,0x4
    80002690:	97478793          	addi	a5,a5,-1676 # 80006000 <_trampoline>
    80002694:	00004697          	auipc	a3,0x4
    80002698:	96c68693          	addi	a3,a3,-1684 # 80006000 <_trampoline>
    8000269c:	8f95                	sub	a5,a5,a3
    8000269e:	97ba                	add	a5,a5,a4
  asm volatile("csrw stvec, %0" : : "r" (x));
    800026a0:	10579073          	csrw	stvec,a5
  w_stvec(trampoline_uservec);

  // set up trapframe values that uservec will need when
  // the process next traps into the kernel.
  p->trapframe->kernel_satp = r_satp();         // kernel page table
    800026a4:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, satp" : "=r" (x) );
    800026a6:	18002773          	csrr	a4,satp
    800026aa:	e398                	sd	a4,0(a5)
  p->trapframe->kernel_sp = p->kstack + PGSIZE; // process's kernel stack
    800026ac:	6d38                	ld	a4,88(a0)
    800026ae:	613c                	ld	a5,64(a0)
    800026b0:	6685                	lui	a3,0x1
    800026b2:	97b6                	add	a5,a5,a3
    800026b4:	e71c                	sd	a5,8(a4)
  p->trapframe->kernel_trap = (uint64)usertrap;
    800026b6:	6d3c                	ld	a5,88(a0)
    800026b8:	00000717          	auipc	a4,0x0
    800026bc:	0fc70713          	addi	a4,a4,252 # 800027b4 <usertrap>
    800026c0:	eb98                	sd	a4,16(a5)
  p->trapframe->kernel_hartid = r_tp();         // hartid for cpuid()
    800026c2:	6d3c                	ld	a5,88(a0)
  asm volatile("mv %0, tp" : "=r" (x) );
    800026c4:	8712                	mv	a4,tp
    800026c6:	f398                	sd	a4,32(a5)
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800026c8:	100027f3          	csrr	a5,sstatus
  // set up the registers that trampoline.S's sret will use
  // to get to user space.
  
  // set S Previous Privilege mode to User.
  unsigned long x = r_sstatus();
  x &= ~SSTATUS_SPP; // clear SPP to 0 for user mode
    800026cc:	eff7f793          	andi	a5,a5,-257
  x |= SSTATUS_SPIE; // enable interrupts in user mode
    800026d0:	0207e793          	ori	a5,a5,32
  asm volatile("csrw sstatus, %0" : : "r" (x));
    800026d4:	10079073          	csrw	sstatus,a5
  w_sstatus(x);

  // set S Exception Program Counter to the saved user pc.
  w_sepc(p->trapframe->epc);
    800026d8:	6d3c                	ld	a5,88(a0)
  asm volatile("csrw sepc, %0" : : "r" (x));
    800026da:	6f9c                	ld	a5,24(a5)
    800026dc:	14179073          	csrw	sepc,a5
}
    800026e0:	60a2                	ld	ra,8(sp)
    800026e2:	6402                	ld	s0,0(sp)
    800026e4:	0141                	addi	sp,sp,16
    800026e6:	8082                	ret

00000000800026e8 <clockintr>:
  w_sstatus(sstatus);
}

void
clockintr()
{
    800026e8:	1141                	addi	sp,sp,-16
    800026ea:	e406                	sd	ra,8(sp)
    800026ec:	e022                	sd	s0,0(sp)
    800026ee:	0800                	addi	s0,sp,16
  if(cpuid() == 0){
    800026f0:	c10ff0ef          	jal	80001b00 <cpuid>
    800026f4:	cd11                	beqz	a0,80002710 <clockintr+0x28>
  asm volatile("csrr %0, time" : "=r" (x) );
    800026f6:	c01027f3          	rdtime	a5
  }

  // ask for the next timer interrupt. this also clears
  // the interrupt request. 1000000 is about a tenth
  // of a second.
  w_stimecmp(r_time() + 1000000);
    800026fa:	000f4737          	lui	a4,0xf4
    800026fe:	24070713          	addi	a4,a4,576 # f4240 <_entry-0x7ff0bdc0>
    80002702:	97ba                	add	a5,a5,a4
  asm volatile("csrw 0x14d, %0" : : "r" (x));
    80002704:	14d79073          	csrw	stimecmp,a5
}
    80002708:	60a2                	ld	ra,8(sp)
    8000270a:	6402                	ld	s0,0(sp)
    8000270c:	0141                	addi	sp,sp,16
    8000270e:	8082                	ret
    acquire(&tickslock);
    80002710:	00022517          	auipc	a0,0x22
    80002714:	81850513          	addi	a0,a0,-2024 # 80023f28 <tickslock>
    80002718:	d10fe0ef          	jal	80000c28 <acquire>
    ticks++;
    8000271c:	00005717          	auipc	a4,0x5
    80002720:	2dc70713          	addi	a4,a4,732 # 800079f8 <ticks>
    80002724:	431c                	lw	a5,0(a4)
    80002726:	2785                	addiw	a5,a5,1
    80002728:	c31c                	sw	a5,0(a4)
    wakeup(&ticks);
    8000272a:	853a                	mv	a0,a4
    8000272c:	a53ff0ef          	jal	8000217e <wakeup>
    release(&tickslock);
    80002730:	00021517          	auipc	a0,0x21
    80002734:	7f850513          	addi	a0,a0,2040 # 80023f28 <tickslock>
    80002738:	d84fe0ef          	jal	80000cbc <release>
    8000273c:	bf6d                	j	800026f6 <clockintr+0xe>

000000008000273e <devintr>:
// returns 2 if timer interrupt,
// 1 if other device,
// 0 if not recognized.
int
devintr()
{
    8000273e:	1101                	addi	sp,sp,-32
    80002740:	ec06                	sd	ra,24(sp)
    80002742:	e822                	sd	s0,16(sp)
    80002744:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, scause" : "=r" (x) );
    80002746:	14202773          	csrr	a4,scause
  uint64 scause = r_scause();

  if(scause == 0x8000000000000009L){
    8000274a:	57fd                	li	a5,-1
    8000274c:	17fe                	slli	a5,a5,0x3f
    8000274e:	07a5                	addi	a5,a5,9
    80002750:	00f70c63          	beq	a4,a5,80002768 <devintr+0x2a>
    // now allowed to interrupt again.
    if(irq)
      plic_complete(irq);

    return 1;
  } else if(scause == 0x8000000000000005L){
    80002754:	57fd                	li	a5,-1
    80002756:	17fe                	slli	a5,a5,0x3f
    80002758:	0795                	addi	a5,a5,5
    // timer interrupt.
    clockintr();
    return 2;
  } else {
    return 0;
    8000275a:	4501                	li	a0,0
  } else if(scause == 0x8000000000000005L){
    8000275c:	04f70863          	beq	a4,a5,800027ac <devintr+0x6e>
  }
}
    80002760:	60e2                	ld	ra,24(sp)
    80002762:	6442                	ld	s0,16(sp)
    80002764:	6105                	addi	sp,sp,32
    80002766:	8082                	ret
    80002768:	e426                	sd	s1,8(sp)
    int irq = plic_claim();
    8000276a:	773020ef          	jal	800056dc <plic_claim>
    8000276e:	872a                	mv	a4,a0
    80002770:	84aa                	mv	s1,a0
    if(irq == UART0_IRQ){
    80002772:	47a9                	li	a5,10
    80002774:	00f50963          	beq	a0,a5,80002786 <devintr+0x48>
    } else if(irq == VIRTIO0_IRQ){
    80002778:	4785                	li	a5,1
    8000277a:	00f50963          	beq	a0,a5,8000278c <devintr+0x4e>
    return 1;
    8000277e:	4505                	li	a0,1
    } else if(irq){
    80002780:	eb09                	bnez	a4,80002792 <devintr+0x54>
    80002782:	64a2                	ld	s1,8(sp)
    80002784:	bff1                	j	80002760 <devintr+0x22>
      uartintr();
    80002786:	a6efe0ef          	jal	800009f4 <uartintr>
    if(irq)
    8000278a:	a819                	j	800027a0 <devintr+0x62>
      virtio_disk_intr();
    8000278c:	3e6030ef          	jal	80005b72 <virtio_disk_intr>
    if(irq)
    80002790:	a801                	j	800027a0 <devintr+0x62>
      printf("unexpected interrupt irq=%d\n", irq);
    80002792:	85ba                	mv	a1,a4
    80002794:	00005517          	auipc	a0,0x5
    80002798:	c1450513          	addi	a0,a0,-1004 # 800073a8 <etext+0x3a8>
    8000279c:	d5ffd0ef          	jal	800004fa <printf>
      plic_complete(irq);
    800027a0:	8526                	mv	a0,s1
    800027a2:	75b020ef          	jal	800056fc <plic_complete>
    return 1;
    800027a6:	4505                	li	a0,1
    800027a8:	64a2                	ld	s1,8(sp)
    800027aa:	bf5d                	j	80002760 <devintr+0x22>
    clockintr();
    800027ac:	f3dff0ef          	jal	800026e8 <clockintr>
    return 2;
    800027b0:	4509                	li	a0,2
    800027b2:	b77d                	j	80002760 <devintr+0x22>

00000000800027b4 <usertrap>:
{
    800027b4:	1101                	addi	sp,sp,-32
    800027b6:	ec06                	sd	ra,24(sp)
    800027b8:	e822                	sd	s0,16(sp)
    800027ba:	e426                	sd	s1,8(sp)
    800027bc:	e04a                	sd	s2,0(sp)
    800027be:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800027c0:	100027f3          	csrr	a5,sstatus
  if((r_sstatus() & SSTATUS_SPP) != 0)
    800027c4:	1007f793          	andi	a5,a5,256
    800027c8:	e3b5                	bnez	a5,8000282c <usertrap+0x78>
  asm volatile("csrw stvec, %0" : : "r" (x));
    800027ca:	00003797          	auipc	a5,0x3
    800027ce:	e6678793          	addi	a5,a5,-410 # 80005630 <kernelvec>
    800027d2:	10579073          	csrw	stvec,a5
  struct proc *p = myproc();
    800027d6:	b5eff0ef          	jal	80001b34 <myproc>
    800027da:	84aa                	mv	s1,a0
  p->trapframe->epc = r_sepc();
    800027dc:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, sepc" : "=r" (x) );
    800027de:	14102773          	csrr	a4,sepc
    800027e2:	ef98                	sd	a4,24(a5)
  asm volatile("csrr %0, scause" : "=r" (x) );
    800027e4:	14202773          	csrr	a4,scause
  if(r_scause() == 8){
    800027e8:	47a1                	li	a5,8
    800027ea:	04f70763          	beq	a4,a5,80002838 <usertrap+0x84>
  } else if((which_dev = devintr()) != 0){
    800027ee:	f51ff0ef          	jal	8000273e <devintr>
    800027f2:	892a                	mv	s2,a0
    800027f4:	ed4d                	bnez	a0,800028ae <usertrap+0xfa>
    800027f6:	14202773          	csrr	a4,scause
  } else if(r_scause() == 12 || r_scause() == 13 || r_scause() == 15) {
    800027fa:	47b1                	li	a5,12
    800027fc:	00f70c63          	beq	a4,a5,80002814 <usertrap+0x60>
    80002800:	14202773          	csrr	a4,scause
    80002804:	47b5                	li	a5,13
    80002806:	00f70763          	beq	a4,a5,80002814 <usertrap+0x60>
    8000280a:	14202773          	csrr	a4,scause
    8000280e:	47bd                	li	a5,15
    80002810:	06f71863          	bne	a4,a5,80002880 <usertrap+0xcc>
  asm volatile("csrr %0, stval" : "=r" (x) );
    80002814:	14302573          	csrr	a0,stval
  asm volatile("csrr %0, scause" : "=r" (x) );
    80002818:	142025f3          	csrr	a1,scause
    if (handle_page_fault(r_stval(), r_scause()) < 0) {
    8000281c:	f85fe0ef          	jal	800017a0 <handle_page_fault>
    80002820:	02055b63          	bgez	a0,80002856 <usertrap+0xa2>
      setkilled(p);
    80002824:	8526                	mv	a0,s1
    80002826:	b25ff0ef          	jal	8000234a <setkilled>
    8000282a:	a035                	j	80002856 <usertrap+0xa2>
    panic("usertrap: not from user mode");
    8000282c:	00005517          	auipc	a0,0x5
    80002830:	b9c50513          	addi	a0,a0,-1124 # 800073c8 <etext+0x3c8>
    80002834:	ff1fd0ef          	jal	80000824 <panic>
    if(killed(p))
    80002838:	b37ff0ef          	jal	8000236e <killed>
    8000283c:	ed15                	bnez	a0,80002878 <usertrap+0xc4>
    p->trapframe->epc += 4;
    8000283e:	6cb8                	ld	a4,88(s1)
    80002840:	6f1c                	ld	a5,24(a4)
    80002842:	0791                	addi	a5,a5,4
    80002844:	ef1c                	sd	a5,24(a4)
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002846:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    8000284a:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    8000284e:	10079073          	csrw	sstatus,a5
    syscall();
    80002852:	256000ef          	jal	80002aa8 <syscall>
  if(killed(p))
    80002856:	8526                	mv	a0,s1
    80002858:	b17ff0ef          	jal	8000236e <killed>
    8000285c:	ed31                	bnez	a0,800028b8 <usertrap+0x104>
  prepare_return();
    8000285e:	e11ff0ef          	jal	8000266e <prepare_return>
  uint64 satp = MAKE_SATP(p->pagetable);
    80002862:	68a8                	ld	a0,80(s1)
    80002864:	8131                	srli	a0,a0,0xc
    80002866:	57fd                	li	a5,-1
    80002868:	17fe                	slli	a5,a5,0x3f
    8000286a:	8d5d                	or	a0,a0,a5
}
    8000286c:	60e2                	ld	ra,24(sp)
    8000286e:	6442                	ld	s0,16(sp)
    80002870:	64a2                	ld	s1,8(sp)
    80002872:	6902                	ld	s2,0(sp)
    80002874:	6105                	addi	sp,sp,32
    80002876:	8082                	ret
      kexit(-1);
    80002878:	557d                	li	a0,-1
    8000287a:	9c5ff0ef          	jal	8000223e <kexit>
    8000287e:	b7c1                	j	8000283e <usertrap+0x8a>
  asm volatile("csrr %0, scause" : "=r" (x) );
    80002880:	142025f3          	csrr	a1,scause
    printf("usertrap(): unexpected scause 0x%lx pid=%d\n", r_scause(), p->pid);
    80002884:	5890                	lw	a2,48(s1)
    80002886:	00005517          	auipc	a0,0x5
    8000288a:	b6250513          	addi	a0,a0,-1182 # 800073e8 <etext+0x3e8>
    8000288e:	c6dfd0ef          	jal	800004fa <printf>
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80002892:	141025f3          	csrr	a1,sepc
  asm volatile("csrr %0, stval" : "=r" (x) );
    80002896:	14302673          	csrr	a2,stval
    printf("             sepc=0x%lx stval=0x%lx\n", r_sepc(), r_stval());
    8000289a:	00005517          	auipc	a0,0x5
    8000289e:	b7e50513          	addi	a0,a0,-1154 # 80007418 <etext+0x418>
    800028a2:	c59fd0ef          	jal	800004fa <printf>
    setkilled(p);
    800028a6:	8526                	mv	a0,s1
    800028a8:	aa3ff0ef          	jal	8000234a <setkilled>
    800028ac:	b76d                	j	80002856 <usertrap+0xa2>
  if(killed(p))
    800028ae:	8526                	mv	a0,s1
    800028b0:	abfff0ef          	jal	8000236e <killed>
    800028b4:	c511                	beqz	a0,800028c0 <usertrap+0x10c>
    800028b6:	a011                	j	800028ba <usertrap+0x106>
    800028b8:	4901                	li	s2,0
    kexit(-1);
    800028ba:	557d                	li	a0,-1
    800028bc:	983ff0ef          	jal	8000223e <kexit>
  if(which_dev == 2)
    800028c0:	4789                	li	a5,2
    800028c2:	f8f91ee3          	bne	s2,a5,8000285e <usertrap+0xaa>
    yield();
    800028c6:	841ff0ef          	jal	80002106 <yield>
    800028ca:	bf51                	j	8000285e <usertrap+0xaa>

00000000800028cc <kerneltrap>:
{
    800028cc:	7179                	addi	sp,sp,-48
    800028ce:	f406                	sd	ra,40(sp)
    800028d0:	f022                	sd	s0,32(sp)
    800028d2:	ec26                	sd	s1,24(sp)
    800028d4:	e84a                	sd	s2,16(sp)
    800028d6:	e44e                	sd	s3,8(sp)
    800028d8:	1800                	addi	s0,sp,48
  asm volatile("csrr %0, sepc" : "=r" (x) );
    800028da:	14102973          	csrr	s2,sepc
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800028de:	100024f3          	csrr	s1,sstatus
  asm volatile("csrr %0, scause" : "=r" (x) );
    800028e2:	142027f3          	csrr	a5,scause
    800028e6:	89be                	mv	s3,a5
  if((sstatus & SSTATUS_SPP) == 0)
    800028e8:	1004f793          	andi	a5,s1,256
    800028ec:	c795                	beqz	a5,80002918 <kerneltrap+0x4c>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800028ee:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    800028f2:	8b89                	andi	a5,a5,2
  if(intr_get() != 0)
    800028f4:	eb85                	bnez	a5,80002924 <kerneltrap+0x58>
  if((which_dev = devintr()) == 0){
    800028f6:	e49ff0ef          	jal	8000273e <devintr>
    800028fa:	c91d                	beqz	a0,80002930 <kerneltrap+0x64>
  if(which_dev == 2 && myproc() != 0)
    800028fc:	4789                	li	a5,2
    800028fe:	04f50a63          	beq	a0,a5,80002952 <kerneltrap+0x86>
  asm volatile("csrw sepc, %0" : : "r" (x));
    80002902:	14191073          	csrw	sepc,s2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80002906:	10049073          	csrw	sstatus,s1
}
    8000290a:	70a2                	ld	ra,40(sp)
    8000290c:	7402                	ld	s0,32(sp)
    8000290e:	64e2                	ld	s1,24(sp)
    80002910:	6942                	ld	s2,16(sp)
    80002912:	69a2                	ld	s3,8(sp)
    80002914:	6145                	addi	sp,sp,48
    80002916:	8082                	ret
    panic("kerneltrap: not from supervisor mode");
    80002918:	00005517          	auipc	a0,0x5
    8000291c:	b2850513          	addi	a0,a0,-1240 # 80007440 <etext+0x440>
    80002920:	f05fd0ef          	jal	80000824 <panic>
    panic("kerneltrap: interrupts enabled");
    80002924:	00005517          	auipc	a0,0x5
    80002928:	b4450513          	addi	a0,a0,-1212 # 80007468 <etext+0x468>
    8000292c:	ef9fd0ef          	jal	80000824 <panic>
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80002930:	14102673          	csrr	a2,sepc
  asm volatile("csrr %0, stval" : "=r" (x) );
    80002934:	143026f3          	csrr	a3,stval
    printf("scause=0x%lx sepc=0x%lx stval=0x%lx\n", scause, r_sepc(), r_stval());
    80002938:	85ce                	mv	a1,s3
    8000293a:	00005517          	auipc	a0,0x5
    8000293e:	b4e50513          	addi	a0,a0,-1202 # 80007488 <etext+0x488>
    80002942:	bb9fd0ef          	jal	800004fa <printf>
    panic("kerneltrap");
    80002946:	00005517          	auipc	a0,0x5
    8000294a:	b6a50513          	addi	a0,a0,-1174 # 800074b0 <etext+0x4b0>
    8000294e:	ed7fd0ef          	jal	80000824 <panic>
  if(which_dev == 2 && myproc() != 0)
    80002952:	9e2ff0ef          	jal	80001b34 <myproc>
    80002956:	d555                	beqz	a0,80002902 <kerneltrap+0x36>
    yield();
    80002958:	faeff0ef          	jal	80002106 <yield>
    8000295c:	b75d                	j	80002902 <kerneltrap+0x36>

000000008000295e <argraw>:
  return strlen(buf);
}

static uint64
argraw(int n)
{
    8000295e:	1101                	addi	sp,sp,-32
    80002960:	ec06                	sd	ra,24(sp)
    80002962:	e822                	sd	s0,16(sp)
    80002964:	e426                	sd	s1,8(sp)
    80002966:	1000                	addi	s0,sp,32
    80002968:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    8000296a:	9caff0ef          	jal	80001b34 <myproc>
  switch (n) {
    8000296e:	4795                	li	a5,5
    80002970:	0497e163          	bltu	a5,s1,800029b2 <argraw+0x54>
    80002974:	048a                	slli	s1,s1,0x2
    80002976:	00005717          	auipc	a4,0x5
    8000297a:	f7a70713          	addi	a4,a4,-134 # 800078f0 <states.0+0x30>
    8000297e:	94ba                	add	s1,s1,a4
    80002980:	409c                	lw	a5,0(s1)
    80002982:	97ba                	add	a5,a5,a4
    80002984:	8782                	jr	a5
  case 0:
    return p->trapframe->a0;
    80002986:	6d3c                	ld	a5,88(a0)
    80002988:	7ba8                	ld	a0,112(a5)
  case 5:
    return p->trapframe->a5;
  }
  panic("argraw");
  return -1;
}
    8000298a:	60e2                	ld	ra,24(sp)
    8000298c:	6442                	ld	s0,16(sp)
    8000298e:	64a2                	ld	s1,8(sp)
    80002990:	6105                	addi	sp,sp,32
    80002992:	8082                	ret
    return p->trapframe->a1;
    80002994:	6d3c                	ld	a5,88(a0)
    80002996:	7fa8                	ld	a0,120(a5)
    80002998:	bfcd                	j	8000298a <argraw+0x2c>
    return p->trapframe->a2;
    8000299a:	6d3c                	ld	a5,88(a0)
    8000299c:	63c8                	ld	a0,128(a5)
    8000299e:	b7f5                	j	8000298a <argraw+0x2c>
    return p->trapframe->a3;
    800029a0:	6d3c                	ld	a5,88(a0)
    800029a2:	67c8                	ld	a0,136(a5)
    800029a4:	b7dd                	j	8000298a <argraw+0x2c>
    return p->trapframe->a4;
    800029a6:	6d3c                	ld	a5,88(a0)
    800029a8:	6bc8                	ld	a0,144(a5)
    800029aa:	b7c5                	j	8000298a <argraw+0x2c>
    return p->trapframe->a5;
    800029ac:	6d3c                	ld	a5,88(a0)
    800029ae:	6fc8                	ld	a0,152(a5)
    800029b0:	bfe9                	j	8000298a <argraw+0x2c>
  panic("argraw");
    800029b2:	00005517          	auipc	a0,0x5
    800029b6:	b0e50513          	addi	a0,a0,-1266 # 800074c0 <etext+0x4c0>
    800029ba:	e6bfd0ef          	jal	80000824 <panic>

00000000800029be <fetchaddr>:
{
    800029be:	1101                	addi	sp,sp,-32
    800029c0:	ec06                	sd	ra,24(sp)
    800029c2:	e822                	sd	s0,16(sp)
    800029c4:	e426                	sd	s1,8(sp)
    800029c6:	e04a                	sd	s2,0(sp)
    800029c8:	1000                	addi	s0,sp,32
    800029ca:	84aa                	mv	s1,a0
    800029cc:	892e                	mv	s2,a1
  struct proc *p = myproc();
    800029ce:	966ff0ef          	jal	80001b34 <myproc>
  if(addr >= p->sz || addr+sizeof(uint64) > p->sz) // both tests needed, in case of overflow
    800029d2:	653c                	ld	a5,72(a0)
    800029d4:	02f4f663          	bgeu	s1,a5,80002a00 <fetchaddr+0x42>
    800029d8:	00848713          	addi	a4,s1,8
    800029dc:	02e7e463          	bltu	a5,a4,80002a04 <fetchaddr+0x46>
  if(copyin(p->pagetable, (char *)ip, addr, sizeof(*ip)) != 0)
    800029e0:	46a1                	li	a3,8
    800029e2:	8626                	mv	a2,s1
    800029e4:	85ca                	mv	a1,s2
    800029e6:	6928                	ld	a0,80(a0)
    800029e8:	d2bfe0ef          	jal	80001712 <copyin>
    800029ec:	00a03533          	snez	a0,a0
    800029f0:	40a0053b          	negw	a0,a0
}
    800029f4:	60e2                	ld	ra,24(sp)
    800029f6:	6442                	ld	s0,16(sp)
    800029f8:	64a2                	ld	s1,8(sp)
    800029fa:	6902                	ld	s2,0(sp)
    800029fc:	6105                	addi	sp,sp,32
    800029fe:	8082                	ret
    return -1;
    80002a00:	557d                	li	a0,-1
    80002a02:	bfcd                	j	800029f4 <fetchaddr+0x36>
    80002a04:	557d                	li	a0,-1
    80002a06:	b7fd                	j	800029f4 <fetchaddr+0x36>

0000000080002a08 <fetchstr>:
{
    80002a08:	7179                	addi	sp,sp,-48
    80002a0a:	f406                	sd	ra,40(sp)
    80002a0c:	f022                	sd	s0,32(sp)
    80002a0e:	ec26                	sd	s1,24(sp)
    80002a10:	e84a                	sd	s2,16(sp)
    80002a12:	e44e                	sd	s3,8(sp)
    80002a14:	1800                	addi	s0,sp,48
    80002a16:	89aa                	mv	s3,a0
    80002a18:	84ae                	mv	s1,a1
    80002a1a:	8932                	mv	s2,a2
  struct proc *p = myproc();
    80002a1c:	918ff0ef          	jal	80001b34 <myproc>
  if(copyinstr(p->pagetable, buf, addr, max) < 0)
    80002a20:	86ca                	mv	a3,s2
    80002a22:	864e                	mv	a2,s3
    80002a24:	85a6                	mv	a1,s1
    80002a26:	6928                	ld	a0,80(a0)
    80002a28:	ad1fe0ef          	jal	800014f8 <copyinstr>
    80002a2c:	00054c63          	bltz	a0,80002a44 <fetchstr+0x3c>
  return strlen(buf);
    80002a30:	8526                	mv	a0,s1
    80002a32:	c50fe0ef          	jal	80000e82 <strlen>
}
    80002a36:	70a2                	ld	ra,40(sp)
    80002a38:	7402                	ld	s0,32(sp)
    80002a3a:	64e2                	ld	s1,24(sp)
    80002a3c:	6942                	ld	s2,16(sp)
    80002a3e:	69a2                	ld	s3,8(sp)
    80002a40:	6145                	addi	sp,sp,48
    80002a42:	8082                	ret
    return -1;
    80002a44:	557d                	li	a0,-1
    80002a46:	bfc5                	j	80002a36 <fetchstr+0x2e>

0000000080002a48 <argint>:

// Fetch the nth 32-bit system call argument.
void
argint(int n, int *ip)
{
    80002a48:	1101                	addi	sp,sp,-32
    80002a4a:	ec06                	sd	ra,24(sp)
    80002a4c:	e822                	sd	s0,16(sp)
    80002a4e:	e426                	sd	s1,8(sp)
    80002a50:	1000                	addi	s0,sp,32
    80002a52:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80002a54:	f0bff0ef          	jal	8000295e <argraw>
    80002a58:	c088                	sw	a0,0(s1)
}
    80002a5a:	60e2                	ld	ra,24(sp)
    80002a5c:	6442                	ld	s0,16(sp)
    80002a5e:	64a2                	ld	s1,8(sp)
    80002a60:	6105                	addi	sp,sp,32
    80002a62:	8082                	ret

0000000080002a64 <argaddr>:
// Retrieve an argument as a pointer.
// Doesn't check for legality, since
// copyin/copyout will do that.
void
argaddr(int n, uint64 *ip)
{
    80002a64:	1101                	addi	sp,sp,-32
    80002a66:	ec06                	sd	ra,24(sp)
    80002a68:	e822                	sd	s0,16(sp)
    80002a6a:	e426                	sd	s1,8(sp)
    80002a6c:	1000                	addi	s0,sp,32
    80002a6e:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80002a70:	eefff0ef          	jal	8000295e <argraw>
    80002a74:	e088                	sd	a0,0(s1)
}
    80002a76:	60e2                	ld	ra,24(sp)
    80002a78:	6442                	ld	s0,16(sp)
    80002a7a:	64a2                	ld	s1,8(sp)
    80002a7c:	6105                	addi	sp,sp,32
    80002a7e:	8082                	ret

0000000080002a80 <argstr>:
// Fetch the nth word-sized system call argument as a null-terminated string.
// Copies into buf, at most max.
// Returns string length if OK (including nul), -1 if error.
int
argstr(int n, char *buf, int max)
{
    80002a80:	1101                	addi	sp,sp,-32
    80002a82:	ec06                	sd	ra,24(sp)
    80002a84:	e822                	sd	s0,16(sp)
    80002a86:	e426                	sd	s1,8(sp)
    80002a88:	e04a                	sd	s2,0(sp)
    80002a8a:	1000                	addi	s0,sp,32
    80002a8c:	892e                	mv	s2,a1
    80002a8e:	84b2                	mv	s1,a2
  *ip = argraw(n);
    80002a90:	ecfff0ef          	jal	8000295e <argraw>
  uint64 addr;
  argaddr(n, &addr);
  return fetchstr(addr, buf, max);
    80002a94:	8626                	mv	a2,s1
    80002a96:	85ca                	mv	a1,s2
    80002a98:	f71ff0ef          	jal	80002a08 <fetchstr>
}
    80002a9c:	60e2                	ld	ra,24(sp)
    80002a9e:	6442                	ld	s0,16(sp)
    80002aa0:	64a2                	ld	s1,8(sp)
    80002aa2:	6902                	ld	s2,0(sp)
    80002aa4:	6105                	addi	sp,sp,32
    80002aa6:	8082                	ret

0000000080002aa8 <syscall>:
[SYS_close]   sys_close,
};

void
syscall(void)
{
    80002aa8:	1101                	addi	sp,sp,-32
    80002aaa:	ec06                	sd	ra,24(sp)
    80002aac:	e822                	sd	s0,16(sp)
    80002aae:	e426                	sd	s1,8(sp)
    80002ab0:	e04a                	sd	s2,0(sp)
    80002ab2:	1000                	addi	s0,sp,32
  int num;
  struct proc *p = myproc();
    80002ab4:	880ff0ef          	jal	80001b34 <myproc>
    80002ab8:	84aa                	mv	s1,a0

  num = p->trapframe->a7;
    80002aba:	05853903          	ld	s2,88(a0)
    80002abe:	0a893783          	ld	a5,168(s2)
    80002ac2:	0007869b          	sext.w	a3,a5
  if(num > 0 && num < NELEM(syscalls) && syscalls[num]) {
    80002ac6:	37fd                	addiw	a5,a5,-1
    80002ac8:	4751                	li	a4,20
    80002aca:	00f76f63          	bltu	a4,a5,80002ae8 <syscall+0x40>
    80002ace:	00369713          	slli	a4,a3,0x3
    80002ad2:	00005797          	auipc	a5,0x5
    80002ad6:	e3678793          	addi	a5,a5,-458 # 80007908 <syscalls>
    80002ada:	97ba                	add	a5,a5,a4
    80002adc:	639c                	ld	a5,0(a5)
    80002ade:	c789                	beqz	a5,80002ae8 <syscall+0x40>
    // Use num to lookup the system call function for num, call it,
    // and store its return value in p->trapframe->a0
    p->trapframe->a0 = syscalls[num]();
    80002ae0:	9782                	jalr	a5
    80002ae2:	06a93823          	sd	a0,112(s2)
    80002ae6:	a829                	j	80002b00 <syscall+0x58>
  } else {
    printf("%d %s: unknown sys call %d\n",
    80002ae8:	15848613          	addi	a2,s1,344
    80002aec:	588c                	lw	a1,48(s1)
    80002aee:	00005517          	auipc	a0,0x5
    80002af2:	9da50513          	addi	a0,a0,-1574 # 800074c8 <etext+0x4c8>
    80002af6:	a05fd0ef          	jal	800004fa <printf>
            p->pid, p->name, num);
    p->trapframe->a0 = -1;
    80002afa:	6cbc                	ld	a5,88(s1)
    80002afc:	577d                	li	a4,-1
    80002afe:	fbb8                	sd	a4,112(a5)
  }
}
    80002b00:	60e2                	ld	ra,24(sp)
    80002b02:	6442                	ld	s0,16(sp)
    80002b04:	64a2                	ld	s1,8(sp)
    80002b06:	6902                	ld	s2,0(sp)
    80002b08:	6105                	addi	sp,sp,32
    80002b0a:	8082                	ret

0000000080002b0c <sys_exit>:
#include "proc.h"
#include "vm.h"

uint64
sys_exit(void)
{
    80002b0c:	1101                	addi	sp,sp,-32
    80002b0e:	ec06                	sd	ra,24(sp)
    80002b10:	e822                	sd	s0,16(sp)
    80002b12:	1000                	addi	s0,sp,32
  int n;
  argint(0, &n);
    80002b14:	fec40593          	addi	a1,s0,-20
    80002b18:	4501                	li	a0,0
    80002b1a:	f2fff0ef          	jal	80002a48 <argint>
  kexit(n);
    80002b1e:	fec42503          	lw	a0,-20(s0)
    80002b22:	f1cff0ef          	jal	8000223e <kexit>
  return 0;  // not reached
}
    80002b26:	4501                	li	a0,0
    80002b28:	60e2                	ld	ra,24(sp)
    80002b2a:	6442                	ld	s0,16(sp)
    80002b2c:	6105                	addi	sp,sp,32
    80002b2e:	8082                	ret

0000000080002b30 <sys_getpid>:

uint64
sys_getpid(void)
{
    80002b30:	1141                	addi	sp,sp,-16
    80002b32:	e406                	sd	ra,8(sp)
    80002b34:	e022                	sd	s0,0(sp)
    80002b36:	0800                	addi	s0,sp,16
  return myproc()->pid;
    80002b38:	ffdfe0ef          	jal	80001b34 <myproc>
}
    80002b3c:	5908                	lw	a0,48(a0)
    80002b3e:	60a2                	ld	ra,8(sp)
    80002b40:	6402                	ld	s0,0(sp)
    80002b42:	0141                	addi	sp,sp,16
    80002b44:	8082                	ret

0000000080002b46 <sys_fork>:

uint64
sys_fork(void)
{
    80002b46:	1141                	addi	sp,sp,-16
    80002b48:	e406                	sd	ra,8(sp)
    80002b4a:	e022                	sd	s0,0(sp)
    80002b4c:	0800                	addi	s0,sp,16
  return kfork();
    80002b4e:	b3cff0ef          	jal	80001e8a <kfork>
}
    80002b52:	60a2                	ld	ra,8(sp)
    80002b54:	6402                	ld	s0,0(sp)
    80002b56:	0141                	addi	sp,sp,16
    80002b58:	8082                	ret

0000000080002b5a <sys_wait>:

uint64
sys_wait(void)
{
    80002b5a:	1101                	addi	sp,sp,-32
    80002b5c:	ec06                	sd	ra,24(sp)
    80002b5e:	e822                	sd	s0,16(sp)
    80002b60:	1000                	addi	s0,sp,32
  uint64 p;
  argaddr(0, &p);
    80002b62:	fe840593          	addi	a1,s0,-24
    80002b66:	4501                	li	a0,0
    80002b68:	efdff0ef          	jal	80002a64 <argaddr>
  return kwait(p);
    80002b6c:	fe843503          	ld	a0,-24(s0)
    80002b70:	829ff0ef          	jal	80002398 <kwait>
}
    80002b74:	60e2                	ld	ra,24(sp)
    80002b76:	6442                	ld	s0,16(sp)
    80002b78:	6105                	addi	sp,sp,32
    80002b7a:	8082                	ret

0000000080002b7c <sys_sbrk>:

uint64
sys_sbrk(void)
{
    80002b7c:	7179                	addi	sp,sp,-48
    80002b7e:	f406                	sd	ra,40(sp)
    80002b80:	f022                	sd	s0,32(sp)
    80002b82:	ec26                	sd	s1,24(sp)
    80002b84:	1800                	addi	s0,sp,48
  uint64 addr;
  int t;
  int n;

  argint(0, &n);
    80002b86:	fd840593          	addi	a1,s0,-40
    80002b8a:	4501                	li	a0,0
    80002b8c:	ebdff0ef          	jal	80002a48 <argint>
  argint(1, &t);
    80002b90:	fdc40593          	addi	a1,s0,-36
    80002b94:	4505                	li	a0,1
    80002b96:	eb3ff0ef          	jal	80002a48 <argint>
  addr = myproc()->sz;
    80002b9a:	f9bfe0ef          	jal	80001b34 <myproc>
    80002b9e:	6524                	ld	s1,72(a0)

  if(n < 0) {
    80002ba0:	fd842503          	lw	a0,-40(s0)
    80002ba4:	02054863          	bltz	a0,80002bd4 <sys_sbrk+0x58>
    }
  } else {
    // Lazily allocate memory for this process: increase its memory
    // size but don't allocate memory. If the processes uses the
    // memory, vmfault() will allocate it.
    if(addr + n < addr)
    80002ba8:	9526                	add	a0,a0,s1
      return -1;
    if(addr + n > TRAPFRAME)
    80002baa:	020007b7          	lui	a5,0x2000
    80002bae:	17fd                	addi	a5,a5,-1 # 1ffffff <_entry-0x7e000001>
    80002bb0:	07b6                	slli	a5,a5,0xd
    80002bb2:	02a7e763          	bltu	a5,a0,80002be0 <sys_sbrk+0x64>
    80002bb6:	02956563          	bltu	a0,s1,80002be0 <sys_sbrk+0x64>
      return -1;
    myproc()->sz += n;
    80002bba:	f7bfe0ef          	jal	80001b34 <myproc>
    80002bbe:	fd842703          	lw	a4,-40(s0)
    80002bc2:	653c                	ld	a5,72(a0)
    80002bc4:	97ba                	add	a5,a5,a4
    80002bc6:	e53c                	sd	a5,72(a0)
  }
  return addr;
}
    80002bc8:	8526                	mv	a0,s1
    80002bca:	70a2                	ld	ra,40(sp)
    80002bcc:	7402                	ld	s0,32(sp)
    80002bce:	64e2                	ld	s1,24(sp)
    80002bd0:	6145                	addi	sp,sp,48
    80002bd2:	8082                	ret
    if(growproc(n) < 0) {
    80002bd4:	a66ff0ef          	jal	80001e3a <growproc>
    80002bd8:	fe0558e3          	bgez	a0,80002bc8 <sys_sbrk+0x4c>
      return -1;
    80002bdc:	54fd                	li	s1,-1
    80002bde:	b7ed                	j	80002bc8 <sys_sbrk+0x4c>
      return -1;
    80002be0:	54fd                	li	s1,-1
    80002be2:	b7dd                	j	80002bc8 <sys_sbrk+0x4c>

0000000080002be4 <sys_pause>:

uint64
sys_pause(void)
{
    80002be4:	7139                	addi	sp,sp,-64
    80002be6:	fc06                	sd	ra,56(sp)
    80002be8:	f822                	sd	s0,48(sp)
    80002bea:	0080                	addi	s0,sp,64
  int n;
  uint ticks0;

  argint(0, &n);
    80002bec:	fcc40593          	addi	a1,s0,-52
    80002bf0:	4501                	li	a0,0
    80002bf2:	e57ff0ef          	jal	80002a48 <argint>
  if(n < 0)
    80002bf6:	fcc42783          	lw	a5,-52(s0)
    80002bfa:	0607c863          	bltz	a5,80002c6a <sys_pause+0x86>
    n = 0;
  acquire(&tickslock);
    80002bfe:	00021517          	auipc	a0,0x21
    80002c02:	32a50513          	addi	a0,a0,810 # 80023f28 <tickslock>
    80002c06:	822fe0ef          	jal	80000c28 <acquire>
  ticks0 = ticks;
  while(ticks - ticks0 < n){
    80002c0a:	fcc42783          	lw	a5,-52(s0)
    80002c0e:	c3b9                	beqz	a5,80002c54 <sys_pause+0x70>
    80002c10:	f426                	sd	s1,40(sp)
    80002c12:	f04a                	sd	s2,32(sp)
    80002c14:	ec4e                	sd	s3,24(sp)
  ticks0 = ticks;
    80002c16:	00005997          	auipc	s3,0x5
    80002c1a:	de29a983          	lw	s3,-542(s3) # 800079f8 <ticks>
    if(killed(myproc())){
      release(&tickslock);
      return -1;
    }
    sleep(&ticks, &tickslock);
    80002c1e:	00021917          	auipc	s2,0x21
    80002c22:	30a90913          	addi	s2,s2,778 # 80023f28 <tickslock>
    80002c26:	00005497          	auipc	s1,0x5
    80002c2a:	dd248493          	addi	s1,s1,-558 # 800079f8 <ticks>
    if(killed(myproc())){
    80002c2e:	f07fe0ef          	jal	80001b34 <myproc>
    80002c32:	f3cff0ef          	jal	8000236e <killed>
    80002c36:	ed0d                	bnez	a0,80002c70 <sys_pause+0x8c>
    sleep(&ticks, &tickslock);
    80002c38:	85ca                	mv	a1,s2
    80002c3a:	8526                	mv	a0,s1
    80002c3c:	cf6ff0ef          	jal	80002132 <sleep>
  while(ticks - ticks0 < n){
    80002c40:	409c                	lw	a5,0(s1)
    80002c42:	413787bb          	subw	a5,a5,s3
    80002c46:	fcc42703          	lw	a4,-52(s0)
    80002c4a:	fee7e2e3          	bltu	a5,a4,80002c2e <sys_pause+0x4a>
    80002c4e:	74a2                	ld	s1,40(sp)
    80002c50:	7902                	ld	s2,32(sp)
    80002c52:	69e2                	ld	s3,24(sp)
  }
  release(&tickslock);
    80002c54:	00021517          	auipc	a0,0x21
    80002c58:	2d450513          	addi	a0,a0,724 # 80023f28 <tickslock>
    80002c5c:	860fe0ef          	jal	80000cbc <release>
  return 0;
    80002c60:	4501                	li	a0,0
}
    80002c62:	70e2                	ld	ra,56(sp)
    80002c64:	7442                	ld	s0,48(sp)
    80002c66:	6121                	addi	sp,sp,64
    80002c68:	8082                	ret
    n = 0;
    80002c6a:	fc042623          	sw	zero,-52(s0)
    80002c6e:	bf41                	j	80002bfe <sys_pause+0x1a>
      release(&tickslock);
    80002c70:	00021517          	auipc	a0,0x21
    80002c74:	2b850513          	addi	a0,a0,696 # 80023f28 <tickslock>
    80002c78:	844fe0ef          	jal	80000cbc <release>
      return -1;
    80002c7c:	557d                	li	a0,-1
    80002c7e:	74a2                	ld	s1,40(sp)
    80002c80:	7902                	ld	s2,32(sp)
    80002c82:	69e2                	ld	s3,24(sp)
    80002c84:	bff9                	j	80002c62 <sys_pause+0x7e>

0000000080002c86 <sys_kill>:

uint64
sys_kill(void)
{
    80002c86:	1101                	addi	sp,sp,-32
    80002c88:	ec06                	sd	ra,24(sp)
    80002c8a:	e822                	sd	s0,16(sp)
    80002c8c:	1000                	addi	s0,sp,32
  int pid;

  argint(0, &pid);
    80002c8e:	fec40593          	addi	a1,s0,-20
    80002c92:	4501                	li	a0,0
    80002c94:	db5ff0ef          	jal	80002a48 <argint>
  return kkill(pid);
    80002c98:	fec42503          	lw	a0,-20(s0)
    80002c9c:	e48ff0ef          	jal	800022e4 <kkill>
}
    80002ca0:	60e2                	ld	ra,24(sp)
    80002ca2:	6442                	ld	s0,16(sp)
    80002ca4:	6105                	addi	sp,sp,32
    80002ca6:	8082                	ret

0000000080002ca8 <sys_uptime>:

// return how many clock tick interrupts have occurred
// since start.
uint64
sys_uptime(void)
{
    80002ca8:	1101                	addi	sp,sp,-32
    80002caa:	ec06                	sd	ra,24(sp)
    80002cac:	e822                	sd	s0,16(sp)
    80002cae:	e426                	sd	s1,8(sp)
    80002cb0:	1000                	addi	s0,sp,32
  uint xticks;

  acquire(&tickslock);
    80002cb2:	00021517          	auipc	a0,0x21
    80002cb6:	27650513          	addi	a0,a0,630 # 80023f28 <tickslock>
    80002cba:	f6ffd0ef          	jal	80000c28 <acquire>
  xticks = ticks;
    80002cbe:	00005797          	auipc	a5,0x5
    80002cc2:	d3a7a783          	lw	a5,-710(a5) # 800079f8 <ticks>
    80002cc6:	84be                	mv	s1,a5
  release(&tickslock);
    80002cc8:	00021517          	auipc	a0,0x21
    80002ccc:	26050513          	addi	a0,a0,608 # 80023f28 <tickslock>
    80002cd0:	fedfd0ef          	jal	80000cbc <release>
  return xticks;
}
    80002cd4:	02049513          	slli	a0,s1,0x20
    80002cd8:	9101                	srli	a0,a0,0x20
    80002cda:	60e2                	ld	ra,24(sp)
    80002cdc:	6442                	ld	s0,16(sp)
    80002cde:	64a2                	ld	s1,8(sp)
    80002ce0:	6105                	addi	sp,sp,32
    80002ce2:	8082                	ret

0000000080002ce4 <binit>:
  struct buf head;
} bcache;

void
binit(void)
{
    80002ce4:	7179                	addi	sp,sp,-48
    80002ce6:	f406                	sd	ra,40(sp)
    80002ce8:	f022                	sd	s0,32(sp)
    80002cea:	ec26                	sd	s1,24(sp)
    80002cec:	e84a                	sd	s2,16(sp)
    80002cee:	e44e                	sd	s3,8(sp)
    80002cf0:	e052                	sd	s4,0(sp)
    80002cf2:	1800                	addi	s0,sp,48
  struct buf *b;

  initlock(&bcache.lock, "bcache");
    80002cf4:	00004597          	auipc	a1,0x4
    80002cf8:	7f458593          	addi	a1,a1,2036 # 800074e8 <etext+0x4e8>
    80002cfc:	00021517          	auipc	a0,0x21
    80002d00:	24450513          	addi	a0,a0,580 # 80023f40 <bcache>
    80002d04:	e9bfd0ef          	jal	80000b9e <initlock>

  // Create linked list of buffers
  bcache.head.prev = &bcache.head;
    80002d08:	00029797          	auipc	a5,0x29
    80002d0c:	23878793          	addi	a5,a5,568 # 8002bf40 <bcache+0x8000>
    80002d10:	00029717          	auipc	a4,0x29
    80002d14:	49870713          	addi	a4,a4,1176 # 8002c1a8 <bcache+0x8268>
    80002d18:	2ae7b823          	sd	a4,688(a5)
  bcache.head.next = &bcache.head;
    80002d1c:	2ae7bc23          	sd	a4,696(a5)
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
    80002d20:	00021497          	auipc	s1,0x21
    80002d24:	23848493          	addi	s1,s1,568 # 80023f58 <bcache+0x18>
    b->next = bcache.head.next;
    80002d28:	893e                	mv	s2,a5
    b->prev = &bcache.head;
    80002d2a:	89ba                	mv	s3,a4
    initsleeplock(&b->lock, "buffer");
    80002d2c:	00004a17          	auipc	s4,0x4
    80002d30:	7c4a0a13          	addi	s4,s4,1988 # 800074f0 <etext+0x4f0>
    b->next = bcache.head.next;
    80002d34:	2b893783          	ld	a5,696(s2)
    80002d38:	e8bc                	sd	a5,80(s1)
    b->prev = &bcache.head;
    80002d3a:	0534b423          	sd	s3,72(s1)
    initsleeplock(&b->lock, "buffer");
    80002d3e:	85d2                	mv	a1,s4
    80002d40:	01048513          	addi	a0,s1,16
    80002d44:	328010ef          	jal	8000406c <initsleeplock>
    bcache.head.next->prev = b;
    80002d48:	2b893783          	ld	a5,696(s2)
    80002d4c:	e7a4                	sd	s1,72(a5)
    bcache.head.next = b;
    80002d4e:	2a993c23          	sd	s1,696(s2)
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
    80002d52:	45848493          	addi	s1,s1,1112
    80002d56:	fd349fe3          	bne	s1,s3,80002d34 <binit+0x50>
  }
}
    80002d5a:	70a2                	ld	ra,40(sp)
    80002d5c:	7402                	ld	s0,32(sp)
    80002d5e:	64e2                	ld	s1,24(sp)
    80002d60:	6942                	ld	s2,16(sp)
    80002d62:	69a2                	ld	s3,8(sp)
    80002d64:	6a02                	ld	s4,0(sp)
    80002d66:	6145                	addi	sp,sp,48
    80002d68:	8082                	ret

0000000080002d6a <bread>:
}

// Return a locked buf with the contents of the indicated block.
struct buf*
bread(uint dev, uint blockno)
{
    80002d6a:	7179                	addi	sp,sp,-48
    80002d6c:	f406                	sd	ra,40(sp)
    80002d6e:	f022                	sd	s0,32(sp)
    80002d70:	ec26                	sd	s1,24(sp)
    80002d72:	e84a                	sd	s2,16(sp)
    80002d74:	e44e                	sd	s3,8(sp)
    80002d76:	1800                	addi	s0,sp,48
    80002d78:	892a                	mv	s2,a0
    80002d7a:	89ae                	mv	s3,a1
  acquire(&bcache.lock);
    80002d7c:	00021517          	auipc	a0,0x21
    80002d80:	1c450513          	addi	a0,a0,452 # 80023f40 <bcache>
    80002d84:	ea5fd0ef          	jal	80000c28 <acquire>
  for(b = bcache.head.next; b != &bcache.head; b = b->next){
    80002d88:	00029497          	auipc	s1,0x29
    80002d8c:	4704b483          	ld	s1,1136(s1) # 8002c1f8 <bcache+0x82b8>
    80002d90:	00029797          	auipc	a5,0x29
    80002d94:	41878793          	addi	a5,a5,1048 # 8002c1a8 <bcache+0x8268>
    80002d98:	02f48b63          	beq	s1,a5,80002dce <bread+0x64>
    80002d9c:	873e                	mv	a4,a5
    80002d9e:	a021                	j	80002da6 <bread+0x3c>
    80002da0:	68a4                	ld	s1,80(s1)
    80002da2:	02e48663          	beq	s1,a4,80002dce <bread+0x64>
    if(b->dev == dev && b->blockno == blockno){
    80002da6:	449c                	lw	a5,8(s1)
    80002da8:	ff279ce3          	bne	a5,s2,80002da0 <bread+0x36>
    80002dac:	44dc                	lw	a5,12(s1)
    80002dae:	ff3799e3          	bne	a5,s3,80002da0 <bread+0x36>
      b->refcnt++;
    80002db2:	40bc                	lw	a5,64(s1)
    80002db4:	2785                	addiw	a5,a5,1
    80002db6:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80002db8:	00021517          	auipc	a0,0x21
    80002dbc:	18850513          	addi	a0,a0,392 # 80023f40 <bcache>
    80002dc0:	efdfd0ef          	jal	80000cbc <release>
      acquiresleep(&b->lock);
    80002dc4:	01048513          	addi	a0,s1,16
    80002dc8:	2da010ef          	jal	800040a2 <acquiresleep>
      return b;
    80002dcc:	a889                	j	80002e1e <bread+0xb4>
  for(b = bcache.head.prev; b != &bcache.head; b = b->prev){
    80002dce:	00029497          	auipc	s1,0x29
    80002dd2:	4224b483          	ld	s1,1058(s1) # 8002c1f0 <bcache+0x82b0>
    80002dd6:	00029797          	auipc	a5,0x29
    80002dda:	3d278793          	addi	a5,a5,978 # 8002c1a8 <bcache+0x8268>
    80002dde:	00f48863          	beq	s1,a5,80002dee <bread+0x84>
    80002de2:	873e                	mv	a4,a5
    if(b->refcnt == 0) {
    80002de4:	40bc                	lw	a5,64(s1)
    80002de6:	cb91                	beqz	a5,80002dfa <bread+0x90>
  for(b = bcache.head.prev; b != &bcache.head; b = b->prev){
    80002de8:	64a4                	ld	s1,72(s1)
    80002dea:	fee49de3          	bne	s1,a4,80002de4 <bread+0x7a>
  panic("bget: no buffers");
    80002dee:	00004517          	auipc	a0,0x4
    80002df2:	70a50513          	addi	a0,a0,1802 # 800074f8 <etext+0x4f8>
    80002df6:	a2ffd0ef          	jal	80000824 <panic>
      b->dev = dev;
    80002dfa:	0124a423          	sw	s2,8(s1)
      b->blockno = blockno;
    80002dfe:	0134a623          	sw	s3,12(s1)
      b->valid = 0;
    80002e02:	0004a023          	sw	zero,0(s1)
      b->refcnt = 1;
    80002e06:	4785                	li	a5,1
    80002e08:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80002e0a:	00021517          	auipc	a0,0x21
    80002e0e:	13650513          	addi	a0,a0,310 # 80023f40 <bcache>
    80002e12:	eabfd0ef          	jal	80000cbc <release>
      acquiresleep(&b->lock);
    80002e16:	01048513          	addi	a0,s1,16
    80002e1a:	288010ef          	jal	800040a2 <acquiresleep>
  struct buf *b;

  b = bget(dev, blockno);
  if(!b->valid) {
    80002e1e:	409c                	lw	a5,0(s1)
    80002e20:	cb89                	beqz	a5,80002e32 <bread+0xc8>
    virtio_disk_rw(b, 0);
    b->valid = 1;
  }
  return b;
}
    80002e22:	8526                	mv	a0,s1
    80002e24:	70a2                	ld	ra,40(sp)
    80002e26:	7402                	ld	s0,32(sp)
    80002e28:	64e2                	ld	s1,24(sp)
    80002e2a:	6942                	ld	s2,16(sp)
    80002e2c:	69a2                	ld	s3,8(sp)
    80002e2e:	6145                	addi	sp,sp,48
    80002e30:	8082                	ret
    virtio_disk_rw(b, 0);
    80002e32:	4581                	li	a1,0
    80002e34:	8526                	mv	a0,s1
    80002e36:	32b020ef          	jal	80005960 <virtio_disk_rw>
    b->valid = 1;
    80002e3a:	4785                	li	a5,1
    80002e3c:	c09c                	sw	a5,0(s1)
  return b;
    80002e3e:	b7d5                	j	80002e22 <bread+0xb8>

0000000080002e40 <bwrite>:

// Write b's contents to disk.  Must be locked.
void
bwrite(struct buf *b)
{
    80002e40:	1101                	addi	sp,sp,-32
    80002e42:	ec06                	sd	ra,24(sp)
    80002e44:	e822                	sd	s0,16(sp)
    80002e46:	e426                	sd	s1,8(sp)
    80002e48:	1000                	addi	s0,sp,32
    80002e4a:	84aa                	mv	s1,a0
  if(!holdingsleep(&b->lock))
    80002e4c:	0541                	addi	a0,a0,16
    80002e4e:	2d2010ef          	jal	80004120 <holdingsleep>
    80002e52:	c911                	beqz	a0,80002e66 <bwrite+0x26>
    panic("bwrite");
  virtio_disk_rw(b, 1);
    80002e54:	4585                	li	a1,1
    80002e56:	8526                	mv	a0,s1
    80002e58:	309020ef          	jal	80005960 <virtio_disk_rw>
}
    80002e5c:	60e2                	ld	ra,24(sp)
    80002e5e:	6442                	ld	s0,16(sp)
    80002e60:	64a2                	ld	s1,8(sp)
    80002e62:	6105                	addi	sp,sp,32
    80002e64:	8082                	ret
    panic("bwrite");
    80002e66:	00004517          	auipc	a0,0x4
    80002e6a:	6aa50513          	addi	a0,a0,1706 # 80007510 <etext+0x510>
    80002e6e:	9b7fd0ef          	jal	80000824 <panic>

0000000080002e72 <brelse>:

// Release a locked buffer.
// Move to the head of the most-recently-used list.
void
brelse(struct buf *b)
{
    80002e72:	1101                	addi	sp,sp,-32
    80002e74:	ec06                	sd	ra,24(sp)
    80002e76:	e822                	sd	s0,16(sp)
    80002e78:	e426                	sd	s1,8(sp)
    80002e7a:	e04a                	sd	s2,0(sp)
    80002e7c:	1000                	addi	s0,sp,32
    80002e7e:	84aa                	mv	s1,a0
  if(!holdingsleep(&b->lock))
    80002e80:	01050913          	addi	s2,a0,16
    80002e84:	854a                	mv	a0,s2
    80002e86:	29a010ef          	jal	80004120 <holdingsleep>
    80002e8a:	c125                	beqz	a0,80002eea <brelse+0x78>
    panic("brelse");

  releasesleep(&b->lock);
    80002e8c:	854a                	mv	a0,s2
    80002e8e:	25a010ef          	jal	800040e8 <releasesleep>

  acquire(&bcache.lock);
    80002e92:	00021517          	auipc	a0,0x21
    80002e96:	0ae50513          	addi	a0,a0,174 # 80023f40 <bcache>
    80002e9a:	d8ffd0ef          	jal	80000c28 <acquire>
  b->refcnt--;
    80002e9e:	40bc                	lw	a5,64(s1)
    80002ea0:	37fd                	addiw	a5,a5,-1
    80002ea2:	c0bc                	sw	a5,64(s1)
  if (b->refcnt == 0) {
    80002ea4:	e79d                	bnez	a5,80002ed2 <brelse+0x60>
    // no one is waiting for it.
    b->next->prev = b->prev;
    80002ea6:	68b8                	ld	a4,80(s1)
    80002ea8:	64bc                	ld	a5,72(s1)
    80002eaa:	e73c                	sd	a5,72(a4)
    b->prev->next = b->next;
    80002eac:	68b8                	ld	a4,80(s1)
    80002eae:	ebb8                	sd	a4,80(a5)
    b->next = bcache.head.next;
    80002eb0:	00029797          	auipc	a5,0x29
    80002eb4:	09078793          	addi	a5,a5,144 # 8002bf40 <bcache+0x8000>
    80002eb8:	2b87b703          	ld	a4,696(a5)
    80002ebc:	e8b8                	sd	a4,80(s1)
    b->prev = &bcache.head;
    80002ebe:	00029717          	auipc	a4,0x29
    80002ec2:	2ea70713          	addi	a4,a4,746 # 8002c1a8 <bcache+0x8268>
    80002ec6:	e4b8                	sd	a4,72(s1)
    bcache.head.next->prev = b;
    80002ec8:	2b87b703          	ld	a4,696(a5)
    80002ecc:	e724                	sd	s1,72(a4)
    bcache.head.next = b;
    80002ece:	2a97bc23          	sd	s1,696(a5)
  }
  
  release(&bcache.lock);
    80002ed2:	00021517          	auipc	a0,0x21
    80002ed6:	06e50513          	addi	a0,a0,110 # 80023f40 <bcache>
    80002eda:	de3fd0ef          	jal	80000cbc <release>
}
    80002ede:	60e2                	ld	ra,24(sp)
    80002ee0:	6442                	ld	s0,16(sp)
    80002ee2:	64a2                	ld	s1,8(sp)
    80002ee4:	6902                	ld	s2,0(sp)
    80002ee6:	6105                	addi	sp,sp,32
    80002ee8:	8082                	ret
    panic("brelse");
    80002eea:	00004517          	auipc	a0,0x4
    80002eee:	62e50513          	addi	a0,a0,1582 # 80007518 <etext+0x518>
    80002ef2:	933fd0ef          	jal	80000824 <panic>

0000000080002ef6 <bpin>:

void
bpin(struct buf *b) {
    80002ef6:	1101                	addi	sp,sp,-32
    80002ef8:	ec06                	sd	ra,24(sp)
    80002efa:	e822                	sd	s0,16(sp)
    80002efc:	e426                	sd	s1,8(sp)
    80002efe:	1000                	addi	s0,sp,32
    80002f00:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    80002f02:	00021517          	auipc	a0,0x21
    80002f06:	03e50513          	addi	a0,a0,62 # 80023f40 <bcache>
    80002f0a:	d1ffd0ef          	jal	80000c28 <acquire>
  b->refcnt++;
    80002f0e:	40bc                	lw	a5,64(s1)
    80002f10:	2785                	addiw	a5,a5,1
    80002f12:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    80002f14:	00021517          	auipc	a0,0x21
    80002f18:	02c50513          	addi	a0,a0,44 # 80023f40 <bcache>
    80002f1c:	da1fd0ef          	jal	80000cbc <release>
}
    80002f20:	60e2                	ld	ra,24(sp)
    80002f22:	6442                	ld	s0,16(sp)
    80002f24:	64a2                	ld	s1,8(sp)
    80002f26:	6105                	addi	sp,sp,32
    80002f28:	8082                	ret

0000000080002f2a <bunpin>:

void
bunpin(struct buf *b) {
    80002f2a:	1101                	addi	sp,sp,-32
    80002f2c:	ec06                	sd	ra,24(sp)
    80002f2e:	e822                	sd	s0,16(sp)
    80002f30:	e426                	sd	s1,8(sp)
    80002f32:	1000                	addi	s0,sp,32
    80002f34:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    80002f36:	00021517          	auipc	a0,0x21
    80002f3a:	00a50513          	addi	a0,a0,10 # 80023f40 <bcache>
    80002f3e:	cebfd0ef          	jal	80000c28 <acquire>
  b->refcnt--;
    80002f42:	40bc                	lw	a5,64(s1)
    80002f44:	37fd                	addiw	a5,a5,-1
    80002f46:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    80002f48:	00021517          	auipc	a0,0x21
    80002f4c:	ff850513          	addi	a0,a0,-8 # 80023f40 <bcache>
    80002f50:	d6dfd0ef          	jal	80000cbc <release>
}
    80002f54:	60e2                	ld	ra,24(sp)
    80002f56:	6442                	ld	s0,16(sp)
    80002f58:	64a2                	ld	s1,8(sp)
    80002f5a:	6105                	addi	sp,sp,32
    80002f5c:	8082                	ret

0000000080002f5e <bfree>:
}

// Free a disk block.
static void
bfree(int dev, uint b)
{
    80002f5e:	1101                	addi	sp,sp,-32
    80002f60:	ec06                	sd	ra,24(sp)
    80002f62:	e822                	sd	s0,16(sp)
    80002f64:	e426                	sd	s1,8(sp)
    80002f66:	e04a                	sd	s2,0(sp)
    80002f68:	1000                	addi	s0,sp,32
    80002f6a:	84ae                	mv	s1,a1
  struct buf *bp;
  int bi, m;

  bp = bread(dev, BBLOCK(b, sb));
    80002f6c:	00d5d79b          	srliw	a5,a1,0xd
    80002f70:	00029597          	auipc	a1,0x29
    80002f74:	6ac5a583          	lw	a1,1708(a1) # 8002c61c <sb+0x1c>
    80002f78:	9dbd                	addw	a1,a1,a5
    80002f7a:	df1ff0ef          	jal	80002d6a <bread>
  bi = b % BPB;
  m = 1 << (bi % 8);
    80002f7e:	0074f713          	andi	a4,s1,7
    80002f82:	4785                	li	a5,1
    80002f84:	00e797bb          	sllw	a5,a5,a4
  bi = b % BPB;
    80002f88:	14ce                	slli	s1,s1,0x33
  if((bp->data[bi/8] & m) == 0)
    80002f8a:	90d9                	srli	s1,s1,0x36
    80002f8c:	00950733          	add	a4,a0,s1
    80002f90:	05874703          	lbu	a4,88(a4)
    80002f94:	00e7f6b3          	and	a3,a5,a4
    80002f98:	c29d                	beqz	a3,80002fbe <bfree+0x60>
    80002f9a:	892a                	mv	s2,a0
    panic("freeing free block");
  bp->data[bi/8] &= ~m;
    80002f9c:	94aa                	add	s1,s1,a0
    80002f9e:	fff7c793          	not	a5,a5
    80002fa2:	8f7d                	and	a4,a4,a5
    80002fa4:	04e48c23          	sb	a4,88(s1)
  log_write(bp);
    80002fa8:	000010ef          	jal	80003fa8 <log_write>
  brelse(bp);
    80002fac:	854a                	mv	a0,s2
    80002fae:	ec5ff0ef          	jal	80002e72 <brelse>
}
    80002fb2:	60e2                	ld	ra,24(sp)
    80002fb4:	6442                	ld	s0,16(sp)
    80002fb6:	64a2                	ld	s1,8(sp)
    80002fb8:	6902                	ld	s2,0(sp)
    80002fba:	6105                	addi	sp,sp,32
    80002fbc:	8082                	ret
    panic("freeing free block");
    80002fbe:	00004517          	auipc	a0,0x4
    80002fc2:	56250513          	addi	a0,a0,1378 # 80007520 <etext+0x520>
    80002fc6:	85ffd0ef          	jal	80000824 <panic>

0000000080002fca <balloc>:
{
    80002fca:	715d                	addi	sp,sp,-80
    80002fcc:	e486                	sd	ra,72(sp)
    80002fce:	e0a2                	sd	s0,64(sp)
    80002fd0:	fc26                	sd	s1,56(sp)
    80002fd2:	0880                	addi	s0,sp,80
  for(b = 0; b < sb.size; b += BPB){
    80002fd4:	00029797          	auipc	a5,0x29
    80002fd8:	6307a783          	lw	a5,1584(a5) # 8002c604 <sb+0x4>
    80002fdc:	0e078263          	beqz	a5,800030c0 <balloc+0xf6>
    80002fe0:	f84a                	sd	s2,48(sp)
    80002fe2:	f44e                	sd	s3,40(sp)
    80002fe4:	f052                	sd	s4,32(sp)
    80002fe6:	ec56                	sd	s5,24(sp)
    80002fe8:	e85a                	sd	s6,16(sp)
    80002fea:	e45e                	sd	s7,8(sp)
    80002fec:	e062                	sd	s8,0(sp)
    80002fee:	8baa                	mv	s7,a0
    80002ff0:	4a81                	li	s5,0
    bp = bread(dev, BBLOCK(b, sb));
    80002ff2:	00029b17          	auipc	s6,0x29
    80002ff6:	60eb0b13          	addi	s6,s6,1550 # 8002c600 <sb>
      m = 1 << (bi % 8);
    80002ffa:	4985                	li	s3,1
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    80002ffc:	6a09                	lui	s4,0x2
  for(b = 0; b < sb.size; b += BPB){
    80002ffe:	6c09                	lui	s8,0x2
    80003000:	a09d                	j	80003066 <balloc+0x9c>
        bp->data[bi/8] |= m;  // Mark block in use.
    80003002:	97ca                	add	a5,a5,s2
    80003004:	8e55                	or	a2,a2,a3
    80003006:	04c78c23          	sb	a2,88(a5)
        log_write(bp);
    8000300a:	854a                	mv	a0,s2
    8000300c:	79d000ef          	jal	80003fa8 <log_write>
        brelse(bp);
    80003010:	854a                	mv	a0,s2
    80003012:	e61ff0ef          	jal	80002e72 <brelse>
  bp = bread(dev, bno);
    80003016:	85a6                	mv	a1,s1
    80003018:	855e                	mv	a0,s7
    8000301a:	d51ff0ef          	jal	80002d6a <bread>
    8000301e:	892a                	mv	s2,a0
  memset(bp->data, 0, BSIZE);
    80003020:	40000613          	li	a2,1024
    80003024:	4581                	li	a1,0
    80003026:	05850513          	addi	a0,a0,88
    8000302a:	ccffd0ef          	jal	80000cf8 <memset>
  log_write(bp);
    8000302e:	854a                	mv	a0,s2
    80003030:	779000ef          	jal	80003fa8 <log_write>
  brelse(bp);
    80003034:	854a                	mv	a0,s2
    80003036:	e3dff0ef          	jal	80002e72 <brelse>
}
    8000303a:	7942                	ld	s2,48(sp)
    8000303c:	79a2                	ld	s3,40(sp)
    8000303e:	7a02                	ld	s4,32(sp)
    80003040:	6ae2                	ld	s5,24(sp)
    80003042:	6b42                	ld	s6,16(sp)
    80003044:	6ba2                	ld	s7,8(sp)
    80003046:	6c02                	ld	s8,0(sp)
}
    80003048:	8526                	mv	a0,s1
    8000304a:	60a6                	ld	ra,72(sp)
    8000304c:	6406                	ld	s0,64(sp)
    8000304e:	74e2                	ld	s1,56(sp)
    80003050:	6161                	addi	sp,sp,80
    80003052:	8082                	ret
    brelse(bp);
    80003054:	854a                	mv	a0,s2
    80003056:	e1dff0ef          	jal	80002e72 <brelse>
  for(b = 0; b < sb.size; b += BPB){
    8000305a:	015c0abb          	addw	s5,s8,s5
    8000305e:	004b2783          	lw	a5,4(s6)
    80003062:	04faf863          	bgeu	s5,a5,800030b2 <balloc+0xe8>
    bp = bread(dev, BBLOCK(b, sb));
    80003066:	40dad59b          	sraiw	a1,s5,0xd
    8000306a:	01cb2783          	lw	a5,28(s6)
    8000306e:	9dbd                	addw	a1,a1,a5
    80003070:	855e                	mv	a0,s7
    80003072:	cf9ff0ef          	jal	80002d6a <bread>
    80003076:	892a                	mv	s2,a0
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    80003078:	004b2503          	lw	a0,4(s6)
    8000307c:	84d6                	mv	s1,s5
    8000307e:	4701                	li	a4,0
    80003080:	fca4fae3          	bgeu	s1,a0,80003054 <balloc+0x8a>
      m = 1 << (bi % 8);
    80003084:	00777693          	andi	a3,a4,7
    80003088:	00d996bb          	sllw	a3,s3,a3
      if((bp->data[bi/8] & m) == 0){  // Is block free?
    8000308c:	41f7579b          	sraiw	a5,a4,0x1f
    80003090:	01d7d79b          	srliw	a5,a5,0x1d
    80003094:	9fb9                	addw	a5,a5,a4
    80003096:	4037d79b          	sraiw	a5,a5,0x3
    8000309a:	00f90633          	add	a2,s2,a5
    8000309e:	05864603          	lbu	a2,88(a2) # 1058 <_entry-0x7fffefa8>
    800030a2:	00c6f5b3          	and	a1,a3,a2
    800030a6:	ddb1                	beqz	a1,80003002 <balloc+0x38>
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    800030a8:	2705                	addiw	a4,a4,1
    800030aa:	2485                	addiw	s1,s1,1
    800030ac:	fd471ae3          	bne	a4,s4,80003080 <balloc+0xb6>
    800030b0:	b755                	j	80003054 <balloc+0x8a>
    800030b2:	7942                	ld	s2,48(sp)
    800030b4:	79a2                	ld	s3,40(sp)
    800030b6:	7a02                	ld	s4,32(sp)
    800030b8:	6ae2                	ld	s5,24(sp)
    800030ba:	6b42                	ld	s6,16(sp)
    800030bc:	6ba2                	ld	s7,8(sp)
    800030be:	6c02                	ld	s8,0(sp)
  printf("balloc: out of blocks\n");
    800030c0:	00004517          	auipc	a0,0x4
    800030c4:	47850513          	addi	a0,a0,1144 # 80007538 <etext+0x538>
    800030c8:	c32fd0ef          	jal	800004fa <printf>
  return 0;
    800030cc:	4481                	li	s1,0
    800030ce:	bfad                	j	80003048 <balloc+0x7e>

00000000800030d0 <bmap>:
// Return the disk block address of the nth block in inode ip.
// If there is no such block, bmap allocates one.
// returns 0 if out of disk space.
static uint
bmap(struct inode *ip, uint bn)
{
    800030d0:	7179                	addi	sp,sp,-48
    800030d2:	f406                	sd	ra,40(sp)
    800030d4:	f022                	sd	s0,32(sp)
    800030d6:	ec26                	sd	s1,24(sp)
    800030d8:	e84a                	sd	s2,16(sp)
    800030da:	e44e                	sd	s3,8(sp)
    800030dc:	1800                	addi	s0,sp,48
    800030de:	892a                	mv	s2,a0
  uint addr, *a;
  struct buf *bp;

  if(bn < NDIRECT){
    800030e0:	47ad                	li	a5,11
    800030e2:	02b7e363          	bltu	a5,a1,80003108 <bmap+0x38>
    if((addr = ip->addrs[bn]) == 0){
    800030e6:	02059793          	slli	a5,a1,0x20
    800030ea:	01e7d593          	srli	a1,a5,0x1e
    800030ee:	00b509b3          	add	s3,a0,a1
    800030f2:	0509a483          	lw	s1,80(s3)
    800030f6:	e0b5                	bnez	s1,8000315a <bmap+0x8a>
      addr = balloc(ip->dev);
    800030f8:	4108                	lw	a0,0(a0)
    800030fa:	ed1ff0ef          	jal	80002fca <balloc>
    800030fe:	84aa                	mv	s1,a0
      if(addr == 0)
    80003100:	cd29                	beqz	a0,8000315a <bmap+0x8a>
        return 0;
      ip->addrs[bn] = addr;
    80003102:	04a9a823          	sw	a0,80(s3)
    80003106:	a891                	j	8000315a <bmap+0x8a>
    }
    return addr;
  }
  bn -= NDIRECT;
    80003108:	ff45879b          	addiw	a5,a1,-12
    8000310c:	873e                	mv	a4,a5
    8000310e:	89be                	mv	s3,a5

  if(bn < NINDIRECT){
    80003110:	0ff00793          	li	a5,255
    80003114:	06e7e763          	bltu	a5,a4,80003182 <bmap+0xb2>
    // Load indirect block, allocating if necessary.
    if((addr = ip->addrs[NDIRECT]) == 0){
    80003118:	08052483          	lw	s1,128(a0)
    8000311c:	e891                	bnez	s1,80003130 <bmap+0x60>
      addr = balloc(ip->dev);
    8000311e:	4108                	lw	a0,0(a0)
    80003120:	eabff0ef          	jal	80002fca <balloc>
    80003124:	84aa                	mv	s1,a0
      if(addr == 0)
    80003126:	c915                	beqz	a0,8000315a <bmap+0x8a>
    80003128:	e052                	sd	s4,0(sp)
        return 0;
      ip->addrs[NDIRECT] = addr;
    8000312a:	08a92023          	sw	a0,128(s2)
    8000312e:	a011                	j	80003132 <bmap+0x62>
    80003130:	e052                	sd	s4,0(sp)
    }
    bp = bread(ip->dev, addr);
    80003132:	85a6                	mv	a1,s1
    80003134:	00092503          	lw	a0,0(s2)
    80003138:	c33ff0ef          	jal	80002d6a <bread>
    8000313c:	8a2a                	mv	s4,a0
    a = (uint*)bp->data;
    8000313e:	05850793          	addi	a5,a0,88
    if((addr = a[bn]) == 0){
    80003142:	02099713          	slli	a4,s3,0x20
    80003146:	01e75593          	srli	a1,a4,0x1e
    8000314a:	97ae                	add	a5,a5,a1
    8000314c:	89be                	mv	s3,a5
    8000314e:	4384                	lw	s1,0(a5)
    80003150:	cc89                	beqz	s1,8000316a <bmap+0x9a>
      if(addr){
        a[bn] = addr;
        log_write(bp);
      }
    }
    brelse(bp);
    80003152:	8552                	mv	a0,s4
    80003154:	d1fff0ef          	jal	80002e72 <brelse>
    return addr;
    80003158:	6a02                	ld	s4,0(sp)
  }

  panic("bmap: out of range");
}
    8000315a:	8526                	mv	a0,s1
    8000315c:	70a2                	ld	ra,40(sp)
    8000315e:	7402                	ld	s0,32(sp)
    80003160:	64e2                	ld	s1,24(sp)
    80003162:	6942                	ld	s2,16(sp)
    80003164:	69a2                	ld	s3,8(sp)
    80003166:	6145                	addi	sp,sp,48
    80003168:	8082                	ret
      addr = balloc(ip->dev);
    8000316a:	00092503          	lw	a0,0(s2)
    8000316e:	e5dff0ef          	jal	80002fca <balloc>
    80003172:	84aa                	mv	s1,a0
      if(addr){
    80003174:	dd79                	beqz	a0,80003152 <bmap+0x82>
        a[bn] = addr;
    80003176:	00a9a023          	sw	a0,0(s3)
        log_write(bp);
    8000317a:	8552                	mv	a0,s4
    8000317c:	62d000ef          	jal	80003fa8 <log_write>
    80003180:	bfc9                	j	80003152 <bmap+0x82>
    80003182:	e052                	sd	s4,0(sp)
  panic("bmap: out of range");
    80003184:	00004517          	auipc	a0,0x4
    80003188:	3cc50513          	addi	a0,a0,972 # 80007550 <etext+0x550>
    8000318c:	e98fd0ef          	jal	80000824 <panic>

0000000080003190 <iget>:
{
    80003190:	7179                	addi	sp,sp,-48
    80003192:	f406                	sd	ra,40(sp)
    80003194:	f022                	sd	s0,32(sp)
    80003196:	ec26                	sd	s1,24(sp)
    80003198:	e84a                	sd	s2,16(sp)
    8000319a:	e44e                	sd	s3,8(sp)
    8000319c:	e052                	sd	s4,0(sp)
    8000319e:	1800                	addi	s0,sp,48
    800031a0:	892a                	mv	s2,a0
    800031a2:	8a2e                	mv	s4,a1
  acquire(&itable.lock);
    800031a4:	00029517          	auipc	a0,0x29
    800031a8:	47c50513          	addi	a0,a0,1148 # 8002c620 <itable>
    800031ac:	a7dfd0ef          	jal	80000c28 <acquire>
  empty = 0;
    800031b0:	4981                	li	s3,0
  for(ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++){
    800031b2:	00029497          	auipc	s1,0x29
    800031b6:	48648493          	addi	s1,s1,1158 # 8002c638 <itable+0x18>
    800031ba:	0002b697          	auipc	a3,0x2b
    800031be:	f0e68693          	addi	a3,a3,-242 # 8002e0c8 <log>
    800031c2:	a809                	j	800031d4 <iget+0x44>
    if(empty == 0 && ip->ref == 0)    // Remember empty slot.
    800031c4:	e781                	bnez	a5,800031cc <iget+0x3c>
    800031c6:	00099363          	bnez	s3,800031cc <iget+0x3c>
      empty = ip;
    800031ca:	89a6                	mv	s3,s1
  for(ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++){
    800031cc:	08848493          	addi	s1,s1,136
    800031d0:	02d48563          	beq	s1,a3,800031fa <iget+0x6a>
    if(ip->ref > 0 && ip->dev == dev && ip->inum == inum){
    800031d4:	449c                	lw	a5,8(s1)
    800031d6:	fef057e3          	blez	a5,800031c4 <iget+0x34>
    800031da:	4098                	lw	a4,0(s1)
    800031dc:	ff2718e3          	bne	a4,s2,800031cc <iget+0x3c>
    800031e0:	40d8                	lw	a4,4(s1)
    800031e2:	ff4715e3          	bne	a4,s4,800031cc <iget+0x3c>
      ip->ref++;
    800031e6:	2785                	addiw	a5,a5,1
    800031e8:	c49c                	sw	a5,8(s1)
      release(&itable.lock);
    800031ea:	00029517          	auipc	a0,0x29
    800031ee:	43650513          	addi	a0,a0,1078 # 8002c620 <itable>
    800031f2:	acbfd0ef          	jal	80000cbc <release>
      return ip;
    800031f6:	89a6                	mv	s3,s1
    800031f8:	a015                	j	8000321c <iget+0x8c>
  if(empty == 0)
    800031fa:	02098a63          	beqz	s3,8000322e <iget+0x9e>
  ip->dev = dev;
    800031fe:	0129a023          	sw	s2,0(s3)
  ip->inum = inum;
    80003202:	0149a223          	sw	s4,4(s3)
  ip->ref = 1;
    80003206:	4785                	li	a5,1
    80003208:	00f9a423          	sw	a5,8(s3)
  ip->valid = 0;
    8000320c:	0409a023          	sw	zero,64(s3)
  release(&itable.lock);
    80003210:	00029517          	auipc	a0,0x29
    80003214:	41050513          	addi	a0,a0,1040 # 8002c620 <itable>
    80003218:	aa5fd0ef          	jal	80000cbc <release>
}
    8000321c:	854e                	mv	a0,s3
    8000321e:	70a2                	ld	ra,40(sp)
    80003220:	7402                	ld	s0,32(sp)
    80003222:	64e2                	ld	s1,24(sp)
    80003224:	6942                	ld	s2,16(sp)
    80003226:	69a2                	ld	s3,8(sp)
    80003228:	6a02                	ld	s4,0(sp)
    8000322a:	6145                	addi	sp,sp,48
    8000322c:	8082                	ret
    panic("iget: no inodes");
    8000322e:	00004517          	auipc	a0,0x4
    80003232:	33a50513          	addi	a0,a0,826 # 80007568 <etext+0x568>
    80003236:	deefd0ef          	jal	80000824 <panic>

000000008000323a <iinit>:
{
    8000323a:	7179                	addi	sp,sp,-48
    8000323c:	f406                	sd	ra,40(sp)
    8000323e:	f022                	sd	s0,32(sp)
    80003240:	ec26                	sd	s1,24(sp)
    80003242:	e84a                	sd	s2,16(sp)
    80003244:	e44e                	sd	s3,8(sp)
    80003246:	1800                	addi	s0,sp,48
  initlock(&itable.lock, "itable");
    80003248:	00004597          	auipc	a1,0x4
    8000324c:	33058593          	addi	a1,a1,816 # 80007578 <etext+0x578>
    80003250:	00029517          	auipc	a0,0x29
    80003254:	3d050513          	addi	a0,a0,976 # 8002c620 <itable>
    80003258:	947fd0ef          	jal	80000b9e <initlock>
  for(i = 0; i < NINODE; i++) {
    8000325c:	00029497          	auipc	s1,0x29
    80003260:	3ec48493          	addi	s1,s1,1004 # 8002c648 <itable+0x28>
    80003264:	0002b997          	auipc	s3,0x2b
    80003268:	e7498993          	addi	s3,s3,-396 # 8002e0d8 <log+0x10>
    initsleeplock(&itable.inode[i].lock, "inode");
    8000326c:	00004917          	auipc	s2,0x4
    80003270:	31490913          	addi	s2,s2,788 # 80007580 <etext+0x580>
    80003274:	85ca                	mv	a1,s2
    80003276:	8526                	mv	a0,s1
    80003278:	5f5000ef          	jal	8000406c <initsleeplock>
  for(i = 0; i < NINODE; i++) {
    8000327c:	08848493          	addi	s1,s1,136
    80003280:	ff349ae3          	bne	s1,s3,80003274 <iinit+0x3a>
}
    80003284:	70a2                	ld	ra,40(sp)
    80003286:	7402                	ld	s0,32(sp)
    80003288:	64e2                	ld	s1,24(sp)
    8000328a:	6942                	ld	s2,16(sp)
    8000328c:	69a2                	ld	s3,8(sp)
    8000328e:	6145                	addi	sp,sp,48
    80003290:	8082                	ret

0000000080003292 <ialloc>:
{
    80003292:	7139                	addi	sp,sp,-64
    80003294:	fc06                	sd	ra,56(sp)
    80003296:	f822                	sd	s0,48(sp)
    80003298:	0080                	addi	s0,sp,64
  for(inum = 1; inum < sb.ninodes; inum++){
    8000329a:	00029717          	auipc	a4,0x29
    8000329e:	37272703          	lw	a4,882(a4) # 8002c60c <sb+0xc>
    800032a2:	4785                	li	a5,1
    800032a4:	06e7f063          	bgeu	a5,a4,80003304 <ialloc+0x72>
    800032a8:	f426                	sd	s1,40(sp)
    800032aa:	f04a                	sd	s2,32(sp)
    800032ac:	ec4e                	sd	s3,24(sp)
    800032ae:	e852                	sd	s4,16(sp)
    800032b0:	e456                	sd	s5,8(sp)
    800032b2:	e05a                	sd	s6,0(sp)
    800032b4:	8aaa                	mv	s5,a0
    800032b6:	8b2e                	mv	s6,a1
    800032b8:	893e                	mv	s2,a5
    bp = bread(dev, IBLOCK(inum, sb));
    800032ba:	00029a17          	auipc	s4,0x29
    800032be:	346a0a13          	addi	s4,s4,838 # 8002c600 <sb>
    800032c2:	00495593          	srli	a1,s2,0x4
    800032c6:	018a2783          	lw	a5,24(s4)
    800032ca:	9dbd                	addw	a1,a1,a5
    800032cc:	8556                	mv	a0,s5
    800032ce:	a9dff0ef          	jal	80002d6a <bread>
    800032d2:	84aa                	mv	s1,a0
    dip = (struct dinode*)bp->data + inum%IPB;
    800032d4:	05850993          	addi	s3,a0,88
    800032d8:	00f97793          	andi	a5,s2,15
    800032dc:	079a                	slli	a5,a5,0x6
    800032de:	99be                	add	s3,s3,a5
    if(dip->type == 0){  // a free inode
    800032e0:	00099783          	lh	a5,0(s3)
    800032e4:	cb9d                	beqz	a5,8000331a <ialloc+0x88>
    brelse(bp);
    800032e6:	b8dff0ef          	jal	80002e72 <brelse>
  for(inum = 1; inum < sb.ninodes; inum++){
    800032ea:	0905                	addi	s2,s2,1
    800032ec:	00ca2703          	lw	a4,12(s4)
    800032f0:	0009079b          	sext.w	a5,s2
    800032f4:	fce7e7e3          	bltu	a5,a4,800032c2 <ialloc+0x30>
    800032f8:	74a2                	ld	s1,40(sp)
    800032fa:	7902                	ld	s2,32(sp)
    800032fc:	69e2                	ld	s3,24(sp)
    800032fe:	6a42                	ld	s4,16(sp)
    80003300:	6aa2                	ld	s5,8(sp)
    80003302:	6b02                	ld	s6,0(sp)
  printf("ialloc: no inodes\n");
    80003304:	00004517          	auipc	a0,0x4
    80003308:	28450513          	addi	a0,a0,644 # 80007588 <etext+0x588>
    8000330c:	9eefd0ef          	jal	800004fa <printf>
  return 0;
    80003310:	4501                	li	a0,0
}
    80003312:	70e2                	ld	ra,56(sp)
    80003314:	7442                	ld	s0,48(sp)
    80003316:	6121                	addi	sp,sp,64
    80003318:	8082                	ret
      memset(dip, 0, sizeof(*dip));
    8000331a:	04000613          	li	a2,64
    8000331e:	4581                	li	a1,0
    80003320:	854e                	mv	a0,s3
    80003322:	9d7fd0ef          	jal	80000cf8 <memset>
      dip->type = type;
    80003326:	01699023          	sh	s6,0(s3)
      log_write(bp);   // mark it allocated on the disk
    8000332a:	8526                	mv	a0,s1
    8000332c:	47d000ef          	jal	80003fa8 <log_write>
      brelse(bp);
    80003330:	8526                	mv	a0,s1
    80003332:	b41ff0ef          	jal	80002e72 <brelse>
      return iget(dev, inum);
    80003336:	0009059b          	sext.w	a1,s2
    8000333a:	8556                	mv	a0,s5
    8000333c:	e55ff0ef          	jal	80003190 <iget>
    80003340:	74a2                	ld	s1,40(sp)
    80003342:	7902                	ld	s2,32(sp)
    80003344:	69e2                	ld	s3,24(sp)
    80003346:	6a42                	ld	s4,16(sp)
    80003348:	6aa2                	ld	s5,8(sp)
    8000334a:	6b02                	ld	s6,0(sp)
    8000334c:	b7d9                	j	80003312 <ialloc+0x80>

000000008000334e <iupdate>:
{
    8000334e:	1101                	addi	sp,sp,-32
    80003350:	ec06                	sd	ra,24(sp)
    80003352:	e822                	sd	s0,16(sp)
    80003354:	e426                	sd	s1,8(sp)
    80003356:	e04a                	sd	s2,0(sp)
    80003358:	1000                	addi	s0,sp,32
    8000335a:	84aa                	mv	s1,a0
  bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    8000335c:	415c                	lw	a5,4(a0)
    8000335e:	0047d79b          	srliw	a5,a5,0x4
    80003362:	00029597          	auipc	a1,0x29
    80003366:	2b65a583          	lw	a1,694(a1) # 8002c618 <sb+0x18>
    8000336a:	9dbd                	addw	a1,a1,a5
    8000336c:	4108                	lw	a0,0(a0)
    8000336e:	9fdff0ef          	jal	80002d6a <bread>
    80003372:	892a                	mv	s2,a0
  dip = (struct dinode*)bp->data + ip->inum%IPB;
    80003374:	05850793          	addi	a5,a0,88
    80003378:	40d8                	lw	a4,4(s1)
    8000337a:	8b3d                	andi	a4,a4,15
    8000337c:	071a                	slli	a4,a4,0x6
    8000337e:	97ba                	add	a5,a5,a4
  dip->type = ip->type;
    80003380:	04449703          	lh	a4,68(s1)
    80003384:	00e79023          	sh	a4,0(a5)
  dip->major = ip->major;
    80003388:	04649703          	lh	a4,70(s1)
    8000338c:	00e79123          	sh	a4,2(a5)
  dip->minor = ip->minor;
    80003390:	04849703          	lh	a4,72(s1)
    80003394:	00e79223          	sh	a4,4(a5)
  dip->nlink = ip->nlink;
    80003398:	04a49703          	lh	a4,74(s1)
    8000339c:	00e79323          	sh	a4,6(a5)
  dip->size = ip->size;
    800033a0:	44f8                	lw	a4,76(s1)
    800033a2:	c798                	sw	a4,8(a5)
  memmove(dip->addrs, ip->addrs, sizeof(ip->addrs));
    800033a4:	03400613          	li	a2,52
    800033a8:	05048593          	addi	a1,s1,80
    800033ac:	00c78513          	addi	a0,a5,12
    800033b0:	9a9fd0ef          	jal	80000d58 <memmove>
  log_write(bp);
    800033b4:	854a                	mv	a0,s2
    800033b6:	3f3000ef          	jal	80003fa8 <log_write>
  brelse(bp);
    800033ba:	854a                	mv	a0,s2
    800033bc:	ab7ff0ef          	jal	80002e72 <brelse>
}
    800033c0:	60e2                	ld	ra,24(sp)
    800033c2:	6442                	ld	s0,16(sp)
    800033c4:	64a2                	ld	s1,8(sp)
    800033c6:	6902                	ld	s2,0(sp)
    800033c8:	6105                	addi	sp,sp,32
    800033ca:	8082                	ret

00000000800033cc <idup>:
{
    800033cc:	1101                	addi	sp,sp,-32
    800033ce:	ec06                	sd	ra,24(sp)
    800033d0:	e822                	sd	s0,16(sp)
    800033d2:	e426                	sd	s1,8(sp)
    800033d4:	1000                	addi	s0,sp,32
    800033d6:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    800033d8:	00029517          	auipc	a0,0x29
    800033dc:	24850513          	addi	a0,a0,584 # 8002c620 <itable>
    800033e0:	849fd0ef          	jal	80000c28 <acquire>
  ip->ref++;
    800033e4:	449c                	lw	a5,8(s1)
    800033e6:	2785                	addiw	a5,a5,1
    800033e8:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    800033ea:	00029517          	auipc	a0,0x29
    800033ee:	23650513          	addi	a0,a0,566 # 8002c620 <itable>
    800033f2:	8cbfd0ef          	jal	80000cbc <release>
}
    800033f6:	8526                	mv	a0,s1
    800033f8:	60e2                	ld	ra,24(sp)
    800033fa:	6442                	ld	s0,16(sp)
    800033fc:	64a2                	ld	s1,8(sp)
    800033fe:	6105                	addi	sp,sp,32
    80003400:	8082                	ret

0000000080003402 <ilock>:
{
    80003402:	1101                	addi	sp,sp,-32
    80003404:	ec06                	sd	ra,24(sp)
    80003406:	e822                	sd	s0,16(sp)
    80003408:	e426                	sd	s1,8(sp)
    8000340a:	1000                	addi	s0,sp,32
  if(ip == 0 || ip->ref < 1)
    8000340c:	cd19                	beqz	a0,8000342a <ilock+0x28>
    8000340e:	84aa                	mv	s1,a0
    80003410:	451c                	lw	a5,8(a0)
    80003412:	00f05c63          	blez	a5,8000342a <ilock+0x28>
  acquiresleep(&ip->lock);
    80003416:	0541                	addi	a0,a0,16
    80003418:	48b000ef          	jal	800040a2 <acquiresleep>
  if(ip->valid == 0){
    8000341c:	40bc                	lw	a5,64(s1)
    8000341e:	cf89                	beqz	a5,80003438 <ilock+0x36>
}
    80003420:	60e2                	ld	ra,24(sp)
    80003422:	6442                	ld	s0,16(sp)
    80003424:	64a2                	ld	s1,8(sp)
    80003426:	6105                	addi	sp,sp,32
    80003428:	8082                	ret
    8000342a:	e04a                	sd	s2,0(sp)
    panic("ilock");
    8000342c:	00004517          	auipc	a0,0x4
    80003430:	17450513          	addi	a0,a0,372 # 800075a0 <etext+0x5a0>
    80003434:	bf0fd0ef          	jal	80000824 <panic>
    80003438:	e04a                	sd	s2,0(sp)
    bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    8000343a:	40dc                	lw	a5,4(s1)
    8000343c:	0047d79b          	srliw	a5,a5,0x4
    80003440:	00029597          	auipc	a1,0x29
    80003444:	1d85a583          	lw	a1,472(a1) # 8002c618 <sb+0x18>
    80003448:	9dbd                	addw	a1,a1,a5
    8000344a:	4088                	lw	a0,0(s1)
    8000344c:	91fff0ef          	jal	80002d6a <bread>
    80003450:	892a                	mv	s2,a0
    dip = (struct dinode*)bp->data + ip->inum%IPB;
    80003452:	05850593          	addi	a1,a0,88
    80003456:	40dc                	lw	a5,4(s1)
    80003458:	8bbd                	andi	a5,a5,15
    8000345a:	079a                	slli	a5,a5,0x6
    8000345c:	95be                	add	a1,a1,a5
    ip->type = dip->type;
    8000345e:	00059783          	lh	a5,0(a1)
    80003462:	04f49223          	sh	a5,68(s1)
    ip->major = dip->major;
    80003466:	00259783          	lh	a5,2(a1)
    8000346a:	04f49323          	sh	a5,70(s1)
    ip->minor = dip->minor;
    8000346e:	00459783          	lh	a5,4(a1)
    80003472:	04f49423          	sh	a5,72(s1)
    ip->nlink = dip->nlink;
    80003476:	00659783          	lh	a5,6(a1)
    8000347a:	04f49523          	sh	a5,74(s1)
    ip->size = dip->size;
    8000347e:	459c                	lw	a5,8(a1)
    80003480:	c4fc                	sw	a5,76(s1)
    memmove(ip->addrs, dip->addrs, sizeof(ip->addrs));
    80003482:	03400613          	li	a2,52
    80003486:	05b1                	addi	a1,a1,12
    80003488:	05048513          	addi	a0,s1,80
    8000348c:	8cdfd0ef          	jal	80000d58 <memmove>
    brelse(bp);
    80003490:	854a                	mv	a0,s2
    80003492:	9e1ff0ef          	jal	80002e72 <brelse>
    ip->valid = 1;
    80003496:	4785                	li	a5,1
    80003498:	c0bc                	sw	a5,64(s1)
    if(ip->type == 0)
    8000349a:	04449783          	lh	a5,68(s1)
    8000349e:	c399                	beqz	a5,800034a4 <ilock+0xa2>
    800034a0:	6902                	ld	s2,0(sp)
    800034a2:	bfbd                	j	80003420 <ilock+0x1e>
      panic("ilock: no type");
    800034a4:	00004517          	auipc	a0,0x4
    800034a8:	10450513          	addi	a0,a0,260 # 800075a8 <etext+0x5a8>
    800034ac:	b78fd0ef          	jal	80000824 <panic>

00000000800034b0 <iunlock>:
{
    800034b0:	1101                	addi	sp,sp,-32
    800034b2:	ec06                	sd	ra,24(sp)
    800034b4:	e822                	sd	s0,16(sp)
    800034b6:	e426                	sd	s1,8(sp)
    800034b8:	e04a                	sd	s2,0(sp)
    800034ba:	1000                	addi	s0,sp,32
  if(ip == 0 || !holdingsleep(&ip->lock) || ip->ref < 1)
    800034bc:	c505                	beqz	a0,800034e4 <iunlock+0x34>
    800034be:	84aa                	mv	s1,a0
    800034c0:	01050913          	addi	s2,a0,16
    800034c4:	854a                	mv	a0,s2
    800034c6:	45b000ef          	jal	80004120 <holdingsleep>
    800034ca:	cd09                	beqz	a0,800034e4 <iunlock+0x34>
    800034cc:	449c                	lw	a5,8(s1)
    800034ce:	00f05b63          	blez	a5,800034e4 <iunlock+0x34>
  releasesleep(&ip->lock);
    800034d2:	854a                	mv	a0,s2
    800034d4:	415000ef          	jal	800040e8 <releasesleep>
}
    800034d8:	60e2                	ld	ra,24(sp)
    800034da:	6442                	ld	s0,16(sp)
    800034dc:	64a2                	ld	s1,8(sp)
    800034de:	6902                	ld	s2,0(sp)
    800034e0:	6105                	addi	sp,sp,32
    800034e2:	8082                	ret
    panic("iunlock");
    800034e4:	00004517          	auipc	a0,0x4
    800034e8:	0d450513          	addi	a0,a0,212 # 800075b8 <etext+0x5b8>
    800034ec:	b38fd0ef          	jal	80000824 <panic>

00000000800034f0 <itrunc>:

// Truncate inode (discard contents).
// Caller must hold ip->lock.
void
itrunc(struct inode *ip)
{
    800034f0:	7179                	addi	sp,sp,-48
    800034f2:	f406                	sd	ra,40(sp)
    800034f4:	f022                	sd	s0,32(sp)
    800034f6:	ec26                	sd	s1,24(sp)
    800034f8:	e84a                	sd	s2,16(sp)
    800034fa:	e44e                	sd	s3,8(sp)
    800034fc:	1800                	addi	s0,sp,48
    800034fe:	89aa                	mv	s3,a0
  int i, j;
  struct buf *bp;
  uint *a;

  for(i = 0; i < NDIRECT; i++){
    80003500:	05050493          	addi	s1,a0,80
    80003504:	08050913          	addi	s2,a0,128
    80003508:	a021                	j	80003510 <itrunc+0x20>
    8000350a:	0491                	addi	s1,s1,4
    8000350c:	01248b63          	beq	s1,s2,80003522 <itrunc+0x32>
    if(ip->addrs[i]){
    80003510:	408c                	lw	a1,0(s1)
    80003512:	dde5                	beqz	a1,8000350a <itrunc+0x1a>
      bfree(ip->dev, ip->addrs[i]);
    80003514:	0009a503          	lw	a0,0(s3)
    80003518:	a47ff0ef          	jal	80002f5e <bfree>
      ip->addrs[i] = 0;
    8000351c:	0004a023          	sw	zero,0(s1)
    80003520:	b7ed                	j	8000350a <itrunc+0x1a>
    }
  }

  if(ip->addrs[NDIRECT]){
    80003522:	0809a583          	lw	a1,128(s3)
    80003526:	ed89                	bnez	a1,80003540 <itrunc+0x50>
    brelse(bp);
    bfree(ip->dev, ip->addrs[NDIRECT]);
    ip->addrs[NDIRECT] = 0;
  }

  ip->size = 0;
    80003528:	0409a623          	sw	zero,76(s3)
  iupdate(ip);
    8000352c:	854e                	mv	a0,s3
    8000352e:	e21ff0ef          	jal	8000334e <iupdate>
}
    80003532:	70a2                	ld	ra,40(sp)
    80003534:	7402                	ld	s0,32(sp)
    80003536:	64e2                	ld	s1,24(sp)
    80003538:	6942                	ld	s2,16(sp)
    8000353a:	69a2                	ld	s3,8(sp)
    8000353c:	6145                	addi	sp,sp,48
    8000353e:	8082                	ret
    80003540:	e052                	sd	s4,0(sp)
    bp = bread(ip->dev, ip->addrs[NDIRECT]);
    80003542:	0009a503          	lw	a0,0(s3)
    80003546:	825ff0ef          	jal	80002d6a <bread>
    8000354a:	8a2a                	mv	s4,a0
    for(j = 0; j < NINDIRECT; j++){
    8000354c:	05850493          	addi	s1,a0,88
    80003550:	45850913          	addi	s2,a0,1112
    80003554:	a021                	j	8000355c <itrunc+0x6c>
    80003556:	0491                	addi	s1,s1,4
    80003558:	01248963          	beq	s1,s2,8000356a <itrunc+0x7a>
      if(a[j])
    8000355c:	408c                	lw	a1,0(s1)
    8000355e:	dde5                	beqz	a1,80003556 <itrunc+0x66>
        bfree(ip->dev, a[j]);
    80003560:	0009a503          	lw	a0,0(s3)
    80003564:	9fbff0ef          	jal	80002f5e <bfree>
    80003568:	b7fd                	j	80003556 <itrunc+0x66>
    brelse(bp);
    8000356a:	8552                	mv	a0,s4
    8000356c:	907ff0ef          	jal	80002e72 <brelse>
    bfree(ip->dev, ip->addrs[NDIRECT]);
    80003570:	0809a583          	lw	a1,128(s3)
    80003574:	0009a503          	lw	a0,0(s3)
    80003578:	9e7ff0ef          	jal	80002f5e <bfree>
    ip->addrs[NDIRECT] = 0;
    8000357c:	0809a023          	sw	zero,128(s3)
    80003580:	6a02                	ld	s4,0(sp)
    80003582:	b75d                	j	80003528 <itrunc+0x38>

0000000080003584 <iput>:
{
    80003584:	1101                	addi	sp,sp,-32
    80003586:	ec06                	sd	ra,24(sp)
    80003588:	e822                	sd	s0,16(sp)
    8000358a:	e426                	sd	s1,8(sp)
    8000358c:	1000                	addi	s0,sp,32
    8000358e:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    80003590:	00029517          	auipc	a0,0x29
    80003594:	09050513          	addi	a0,a0,144 # 8002c620 <itable>
    80003598:	e90fd0ef          	jal	80000c28 <acquire>
  if(ip->ref == 1 && ip->valid && ip->nlink == 0){
    8000359c:	4498                	lw	a4,8(s1)
    8000359e:	4785                	li	a5,1
    800035a0:	02f70063          	beq	a4,a5,800035c0 <iput+0x3c>
  ip->ref--;
    800035a4:	449c                	lw	a5,8(s1)
    800035a6:	37fd                	addiw	a5,a5,-1
    800035a8:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    800035aa:	00029517          	auipc	a0,0x29
    800035ae:	07650513          	addi	a0,a0,118 # 8002c620 <itable>
    800035b2:	f0afd0ef          	jal	80000cbc <release>
}
    800035b6:	60e2                	ld	ra,24(sp)
    800035b8:	6442                	ld	s0,16(sp)
    800035ba:	64a2                	ld	s1,8(sp)
    800035bc:	6105                	addi	sp,sp,32
    800035be:	8082                	ret
  if(ip->ref == 1 && ip->valid && ip->nlink == 0){
    800035c0:	40bc                	lw	a5,64(s1)
    800035c2:	d3ed                	beqz	a5,800035a4 <iput+0x20>
    800035c4:	04a49783          	lh	a5,74(s1)
    800035c8:	fff1                	bnez	a5,800035a4 <iput+0x20>
    800035ca:	e04a                	sd	s2,0(sp)
    acquiresleep(&ip->lock);
    800035cc:	01048793          	addi	a5,s1,16
    800035d0:	893e                	mv	s2,a5
    800035d2:	853e                	mv	a0,a5
    800035d4:	2cf000ef          	jal	800040a2 <acquiresleep>
    release(&itable.lock);
    800035d8:	00029517          	auipc	a0,0x29
    800035dc:	04850513          	addi	a0,a0,72 # 8002c620 <itable>
    800035e0:	edcfd0ef          	jal	80000cbc <release>
    itrunc(ip);
    800035e4:	8526                	mv	a0,s1
    800035e6:	f0bff0ef          	jal	800034f0 <itrunc>
    ip->type = 0;
    800035ea:	04049223          	sh	zero,68(s1)
    iupdate(ip);
    800035ee:	8526                	mv	a0,s1
    800035f0:	d5fff0ef          	jal	8000334e <iupdate>
    ip->valid = 0;
    800035f4:	0404a023          	sw	zero,64(s1)
    releasesleep(&ip->lock);
    800035f8:	854a                	mv	a0,s2
    800035fa:	2ef000ef          	jal	800040e8 <releasesleep>
    acquire(&itable.lock);
    800035fe:	00029517          	auipc	a0,0x29
    80003602:	02250513          	addi	a0,a0,34 # 8002c620 <itable>
    80003606:	e22fd0ef          	jal	80000c28 <acquire>
    8000360a:	6902                	ld	s2,0(sp)
    8000360c:	bf61                	j	800035a4 <iput+0x20>

000000008000360e <iunlockput>:
{
    8000360e:	1101                	addi	sp,sp,-32
    80003610:	ec06                	sd	ra,24(sp)
    80003612:	e822                	sd	s0,16(sp)
    80003614:	e426                	sd	s1,8(sp)
    80003616:	1000                	addi	s0,sp,32
    80003618:	84aa                	mv	s1,a0
  iunlock(ip);
    8000361a:	e97ff0ef          	jal	800034b0 <iunlock>
  iput(ip);
    8000361e:	8526                	mv	a0,s1
    80003620:	f65ff0ef          	jal	80003584 <iput>
}
    80003624:	60e2                	ld	ra,24(sp)
    80003626:	6442                	ld	s0,16(sp)
    80003628:	64a2                	ld	s1,8(sp)
    8000362a:	6105                	addi	sp,sp,32
    8000362c:	8082                	ret

000000008000362e <ireclaim>:
  for (int inum = 1; inum < sb.ninodes; inum++) {
    8000362e:	00029717          	auipc	a4,0x29
    80003632:	fde72703          	lw	a4,-34(a4) # 8002c60c <sb+0xc>
    80003636:	4785                	li	a5,1
    80003638:	0ae7fe63          	bgeu	a5,a4,800036f4 <ireclaim+0xc6>
{
    8000363c:	7139                	addi	sp,sp,-64
    8000363e:	fc06                	sd	ra,56(sp)
    80003640:	f822                	sd	s0,48(sp)
    80003642:	f426                	sd	s1,40(sp)
    80003644:	f04a                	sd	s2,32(sp)
    80003646:	ec4e                	sd	s3,24(sp)
    80003648:	e852                	sd	s4,16(sp)
    8000364a:	e456                	sd	s5,8(sp)
    8000364c:	e05a                	sd	s6,0(sp)
    8000364e:	0080                	addi	s0,sp,64
    80003650:	8aaa                	mv	s5,a0
  for (int inum = 1; inum < sb.ninodes; inum++) {
    80003652:	84be                	mv	s1,a5
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    80003654:	00029a17          	auipc	s4,0x29
    80003658:	faca0a13          	addi	s4,s4,-84 # 8002c600 <sb>
      printf("ireclaim: orphaned inode %d\n", inum);
    8000365c:	00004b17          	auipc	s6,0x4
    80003660:	f64b0b13          	addi	s6,s6,-156 # 800075c0 <etext+0x5c0>
    80003664:	a099                	j	800036aa <ireclaim+0x7c>
    80003666:	85ce                	mv	a1,s3
    80003668:	855a                	mv	a0,s6
    8000366a:	e91fc0ef          	jal	800004fa <printf>
      ip = iget(dev, inum);
    8000366e:	85ce                	mv	a1,s3
    80003670:	8556                	mv	a0,s5
    80003672:	b1fff0ef          	jal	80003190 <iget>
    80003676:	89aa                	mv	s3,a0
    brelse(bp);
    80003678:	854a                	mv	a0,s2
    8000367a:	ff8ff0ef          	jal	80002e72 <brelse>
    if (ip) {
    8000367e:	00098f63          	beqz	s3,8000369c <ireclaim+0x6e>
      begin_op();
    80003682:	78c000ef          	jal	80003e0e <begin_op>
      ilock(ip);
    80003686:	854e                	mv	a0,s3
    80003688:	d7bff0ef          	jal	80003402 <ilock>
      iunlock(ip);
    8000368c:	854e                	mv	a0,s3
    8000368e:	e23ff0ef          	jal	800034b0 <iunlock>
      iput(ip);
    80003692:	854e                	mv	a0,s3
    80003694:	ef1ff0ef          	jal	80003584 <iput>
      end_op();
    80003698:	7e6000ef          	jal	80003e7e <end_op>
  for (int inum = 1; inum < sb.ninodes; inum++) {
    8000369c:	0485                	addi	s1,s1,1
    8000369e:	00ca2703          	lw	a4,12(s4)
    800036a2:	0004879b          	sext.w	a5,s1
    800036a6:	02e7fd63          	bgeu	a5,a4,800036e0 <ireclaim+0xb2>
    800036aa:	0004899b          	sext.w	s3,s1
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    800036ae:	0044d593          	srli	a1,s1,0x4
    800036b2:	018a2783          	lw	a5,24(s4)
    800036b6:	9dbd                	addw	a1,a1,a5
    800036b8:	8556                	mv	a0,s5
    800036ba:	eb0ff0ef          	jal	80002d6a <bread>
    800036be:	892a                	mv	s2,a0
    struct dinode *dip = (struct dinode *)bp->data + inum % IPB;
    800036c0:	05850793          	addi	a5,a0,88
    800036c4:	00f9f713          	andi	a4,s3,15
    800036c8:	071a                	slli	a4,a4,0x6
    800036ca:	97ba                	add	a5,a5,a4
    if (dip->type != 0 && dip->nlink == 0) {  // is an orphaned inode
    800036cc:	00079703          	lh	a4,0(a5)
    800036d0:	c701                	beqz	a4,800036d8 <ireclaim+0xaa>
    800036d2:	00679783          	lh	a5,6(a5)
    800036d6:	dbc1                	beqz	a5,80003666 <ireclaim+0x38>
    brelse(bp);
    800036d8:	854a                	mv	a0,s2
    800036da:	f98ff0ef          	jal	80002e72 <brelse>
    if (ip) {
    800036de:	bf7d                	j	8000369c <ireclaim+0x6e>
}
    800036e0:	70e2                	ld	ra,56(sp)
    800036e2:	7442                	ld	s0,48(sp)
    800036e4:	74a2                	ld	s1,40(sp)
    800036e6:	7902                	ld	s2,32(sp)
    800036e8:	69e2                	ld	s3,24(sp)
    800036ea:	6a42                	ld	s4,16(sp)
    800036ec:	6aa2                	ld	s5,8(sp)
    800036ee:	6b02                	ld	s6,0(sp)
    800036f0:	6121                	addi	sp,sp,64
    800036f2:	8082                	ret
    800036f4:	8082                	ret

00000000800036f6 <fsinit>:
fsinit(int dev) {
    800036f6:	1101                	addi	sp,sp,-32
    800036f8:	ec06                	sd	ra,24(sp)
    800036fa:	e822                	sd	s0,16(sp)
    800036fc:	e426                	sd	s1,8(sp)
    800036fe:	e04a                	sd	s2,0(sp)
    80003700:	1000                	addi	s0,sp,32
    80003702:	892a                	mv	s2,a0
  bp = bread(dev, 1);
    80003704:	4585                	li	a1,1
    80003706:	e64ff0ef          	jal	80002d6a <bread>
    8000370a:	84aa                	mv	s1,a0
  memmove(sb, bp->data, sizeof(*sb));
    8000370c:	02000613          	li	a2,32
    80003710:	05850593          	addi	a1,a0,88
    80003714:	00029517          	auipc	a0,0x29
    80003718:	eec50513          	addi	a0,a0,-276 # 8002c600 <sb>
    8000371c:	e3cfd0ef          	jal	80000d58 <memmove>
  brelse(bp);
    80003720:	8526                	mv	a0,s1
    80003722:	f50ff0ef          	jal	80002e72 <brelse>
  if(sb.magic != FSMAGIC)
    80003726:	00029717          	auipc	a4,0x29
    8000372a:	eda72703          	lw	a4,-294(a4) # 8002c600 <sb>
    8000372e:	102037b7          	lui	a5,0x10203
    80003732:	04078793          	addi	a5,a5,64 # 10203040 <_entry-0x6fdfcfc0>
    80003736:	02f71263          	bne	a4,a5,8000375a <fsinit+0x64>
  initlog(dev, &sb);
    8000373a:	00029597          	auipc	a1,0x29
    8000373e:	ec658593          	addi	a1,a1,-314 # 8002c600 <sb>
    80003742:	854a                	mv	a0,s2
    80003744:	648000ef          	jal	80003d8c <initlog>
  ireclaim(dev);
    80003748:	854a                	mv	a0,s2
    8000374a:	ee5ff0ef          	jal	8000362e <ireclaim>
}
    8000374e:	60e2                	ld	ra,24(sp)
    80003750:	6442                	ld	s0,16(sp)
    80003752:	64a2                	ld	s1,8(sp)
    80003754:	6902                	ld	s2,0(sp)
    80003756:	6105                	addi	sp,sp,32
    80003758:	8082                	ret
    panic("invalid file system");
    8000375a:	00004517          	auipc	a0,0x4
    8000375e:	e8650513          	addi	a0,a0,-378 # 800075e0 <etext+0x5e0>
    80003762:	8c2fd0ef          	jal	80000824 <panic>

0000000080003766 <stati>:

// Copy stat information from inode.
// Caller must hold ip->lock.
void
stati(struct inode *ip, struct stat *st)
{
    80003766:	1141                	addi	sp,sp,-16
    80003768:	e406                	sd	ra,8(sp)
    8000376a:	e022                	sd	s0,0(sp)
    8000376c:	0800                	addi	s0,sp,16
  st->dev = ip->dev;
    8000376e:	411c                	lw	a5,0(a0)
    80003770:	c19c                	sw	a5,0(a1)
  st->ino = ip->inum;
    80003772:	415c                	lw	a5,4(a0)
    80003774:	c1dc                	sw	a5,4(a1)
  st->type = ip->type;
    80003776:	04451783          	lh	a5,68(a0)
    8000377a:	00f59423          	sh	a5,8(a1)
  st->nlink = ip->nlink;
    8000377e:	04a51783          	lh	a5,74(a0)
    80003782:	00f59523          	sh	a5,10(a1)
  st->size = ip->size;
    80003786:	04c56783          	lwu	a5,76(a0)
    8000378a:	e99c                	sd	a5,16(a1)
}
    8000378c:	60a2                	ld	ra,8(sp)
    8000378e:	6402                	ld	s0,0(sp)
    80003790:	0141                	addi	sp,sp,16
    80003792:	8082                	ret

0000000080003794 <readi>:
readi(struct inode *ip, int user_dst, uint64 dst, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if(off > ip->size || off + n < off)
    80003794:	457c                	lw	a5,76(a0)
    80003796:	0ed7e663          	bltu	a5,a3,80003882 <readi+0xee>
{
    8000379a:	7159                	addi	sp,sp,-112
    8000379c:	f486                	sd	ra,104(sp)
    8000379e:	f0a2                	sd	s0,96(sp)
    800037a0:	eca6                	sd	s1,88(sp)
    800037a2:	e0d2                	sd	s4,64(sp)
    800037a4:	fc56                	sd	s5,56(sp)
    800037a6:	f85a                	sd	s6,48(sp)
    800037a8:	f45e                	sd	s7,40(sp)
    800037aa:	1880                	addi	s0,sp,112
    800037ac:	8b2a                	mv	s6,a0
    800037ae:	8bae                	mv	s7,a1
    800037b0:	8a32                	mv	s4,a2
    800037b2:	84b6                	mv	s1,a3
    800037b4:	8aba                	mv	s5,a4
  if(off > ip->size || off + n < off)
    800037b6:	9f35                	addw	a4,a4,a3
    return 0;
    800037b8:	4501                	li	a0,0
  if(off > ip->size || off + n < off)
    800037ba:	0ad76b63          	bltu	a4,a3,80003870 <readi+0xdc>
    800037be:	e4ce                	sd	s3,72(sp)
  if(off + n > ip->size)
    800037c0:	00e7f463          	bgeu	a5,a4,800037c8 <readi+0x34>
    n = ip->size - off;
    800037c4:	40d78abb          	subw	s5,a5,a3

  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    800037c8:	080a8b63          	beqz	s5,8000385e <readi+0xca>
    800037cc:	e8ca                	sd	s2,80(sp)
    800037ce:	f062                	sd	s8,32(sp)
    800037d0:	ec66                	sd	s9,24(sp)
    800037d2:	e86a                	sd	s10,16(sp)
    800037d4:	e46e                	sd	s11,8(sp)
    800037d6:	4981                	li	s3,0
    uint addr = bmap(ip, off/BSIZE);
    if(addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off%BSIZE);
    800037d8:	40000c93          	li	s9,1024
    if(either_copyout(user_dst, dst, bp->data + (off % BSIZE), m) == -1) {
    800037dc:	5c7d                	li	s8,-1
    800037de:	a80d                	j	80003810 <readi+0x7c>
    800037e0:	020d1d93          	slli	s11,s10,0x20
    800037e4:	020ddd93          	srli	s11,s11,0x20
    800037e8:	05890613          	addi	a2,s2,88
    800037ec:	86ee                	mv	a3,s11
    800037ee:	963e                	add	a2,a2,a5
    800037f0:	85d2                	mv	a1,s4
    800037f2:	855e                	mv	a0,s7
    800037f4:	c99fe0ef          	jal	8000248c <either_copyout>
    800037f8:	05850363          	beq	a0,s8,8000383e <readi+0xaa>
      brelse(bp);
      tot = -1;
      break;
    }
    brelse(bp);
    800037fc:	854a                	mv	a0,s2
    800037fe:	e74ff0ef          	jal	80002e72 <brelse>
  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    80003802:	013d09bb          	addw	s3,s10,s3
    80003806:	009d04bb          	addw	s1,s10,s1
    8000380a:	9a6e                	add	s4,s4,s11
    8000380c:	0559f363          	bgeu	s3,s5,80003852 <readi+0xbe>
    uint addr = bmap(ip, off/BSIZE);
    80003810:	00a4d59b          	srliw	a1,s1,0xa
    80003814:	855a                	mv	a0,s6
    80003816:	8bbff0ef          	jal	800030d0 <bmap>
    8000381a:	85aa                	mv	a1,a0
    if(addr == 0)
    8000381c:	c139                	beqz	a0,80003862 <readi+0xce>
    bp = bread(ip->dev, addr);
    8000381e:	000b2503          	lw	a0,0(s6)
    80003822:	d48ff0ef          	jal	80002d6a <bread>
    80003826:	892a                	mv	s2,a0
    m = min(n - tot, BSIZE - off%BSIZE);
    80003828:	3ff4f793          	andi	a5,s1,1023
    8000382c:	40fc873b          	subw	a4,s9,a5
    80003830:	413a86bb          	subw	a3,s5,s3
    80003834:	8d3a                	mv	s10,a4
    80003836:	fae6f5e3          	bgeu	a3,a4,800037e0 <readi+0x4c>
    8000383a:	8d36                	mv	s10,a3
    8000383c:	b755                	j	800037e0 <readi+0x4c>
      brelse(bp);
    8000383e:	854a                	mv	a0,s2
    80003840:	e32ff0ef          	jal	80002e72 <brelse>
      tot = -1;
    80003844:	59fd                	li	s3,-1
      break;
    80003846:	6946                	ld	s2,80(sp)
    80003848:	7c02                	ld	s8,32(sp)
    8000384a:	6ce2                	ld	s9,24(sp)
    8000384c:	6d42                	ld	s10,16(sp)
    8000384e:	6da2                	ld	s11,8(sp)
    80003850:	a831                	j	8000386c <readi+0xd8>
    80003852:	6946                	ld	s2,80(sp)
    80003854:	7c02                	ld	s8,32(sp)
    80003856:	6ce2                	ld	s9,24(sp)
    80003858:	6d42                	ld	s10,16(sp)
    8000385a:	6da2                	ld	s11,8(sp)
    8000385c:	a801                	j	8000386c <readi+0xd8>
  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    8000385e:	89d6                	mv	s3,s5
    80003860:	a031                	j	8000386c <readi+0xd8>
    80003862:	6946                	ld	s2,80(sp)
    80003864:	7c02                	ld	s8,32(sp)
    80003866:	6ce2                	ld	s9,24(sp)
    80003868:	6d42                	ld	s10,16(sp)
    8000386a:	6da2                	ld	s11,8(sp)
  }
  return tot;
    8000386c:	854e                	mv	a0,s3
    8000386e:	69a6                	ld	s3,72(sp)
}
    80003870:	70a6                	ld	ra,104(sp)
    80003872:	7406                	ld	s0,96(sp)
    80003874:	64e6                	ld	s1,88(sp)
    80003876:	6a06                	ld	s4,64(sp)
    80003878:	7ae2                	ld	s5,56(sp)
    8000387a:	7b42                	ld	s6,48(sp)
    8000387c:	7ba2                	ld	s7,40(sp)
    8000387e:	6165                	addi	sp,sp,112
    80003880:	8082                	ret
    return 0;
    80003882:	4501                	li	a0,0
}
    80003884:	8082                	ret

0000000080003886 <writei>:
writei(struct inode *ip, int user_src, uint64 src, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if(off > ip->size || off + n < off)
    80003886:	457c                	lw	a5,76(a0)
    80003888:	0ed7eb63          	bltu	a5,a3,8000397e <writei+0xf8>
{
    8000388c:	7159                	addi	sp,sp,-112
    8000388e:	f486                	sd	ra,104(sp)
    80003890:	f0a2                	sd	s0,96(sp)
    80003892:	e8ca                	sd	s2,80(sp)
    80003894:	e0d2                	sd	s4,64(sp)
    80003896:	fc56                	sd	s5,56(sp)
    80003898:	f85a                	sd	s6,48(sp)
    8000389a:	f45e                	sd	s7,40(sp)
    8000389c:	1880                	addi	s0,sp,112
    8000389e:	8aaa                	mv	s5,a0
    800038a0:	8bae                	mv	s7,a1
    800038a2:	8a32                	mv	s4,a2
    800038a4:	8936                	mv	s2,a3
    800038a6:	8b3a                	mv	s6,a4
  if(off > ip->size || off + n < off)
    800038a8:	00e687bb          	addw	a5,a3,a4
    return -1;
  if(off + n > MAXFILE*BSIZE)
    800038ac:	00043737          	lui	a4,0x43
    800038b0:	0cf76963          	bltu	a4,a5,80003982 <writei+0xfc>
    800038b4:	0cd7e763          	bltu	a5,a3,80003982 <writei+0xfc>
    800038b8:	e4ce                	sd	s3,72(sp)
    return -1;

  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    800038ba:	0a0b0a63          	beqz	s6,8000396e <writei+0xe8>
    800038be:	eca6                	sd	s1,88(sp)
    800038c0:	f062                	sd	s8,32(sp)
    800038c2:	ec66                	sd	s9,24(sp)
    800038c4:	e86a                	sd	s10,16(sp)
    800038c6:	e46e                	sd	s11,8(sp)
    800038c8:	4981                	li	s3,0
    uint addr = bmap(ip, off/BSIZE);
    if(addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off%BSIZE);
    800038ca:	40000c93          	li	s9,1024
    if(either_copyin(bp->data + (off % BSIZE), user_src, src, m) == -1) {
    800038ce:	5c7d                	li	s8,-1
    800038d0:	a825                	j	80003908 <writei+0x82>
    800038d2:	020d1d93          	slli	s11,s10,0x20
    800038d6:	020ddd93          	srli	s11,s11,0x20
    800038da:	05848513          	addi	a0,s1,88
    800038de:	86ee                	mv	a3,s11
    800038e0:	8652                	mv	a2,s4
    800038e2:	85de                	mv	a1,s7
    800038e4:	953e                	add	a0,a0,a5
    800038e6:	bf1fe0ef          	jal	800024d6 <either_copyin>
    800038ea:	05850663          	beq	a0,s8,80003936 <writei+0xb0>
      brelse(bp);
      break;
    }
    log_write(bp);
    800038ee:	8526                	mv	a0,s1
    800038f0:	6b8000ef          	jal	80003fa8 <log_write>
    brelse(bp);
    800038f4:	8526                	mv	a0,s1
    800038f6:	d7cff0ef          	jal	80002e72 <brelse>
  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    800038fa:	013d09bb          	addw	s3,s10,s3
    800038fe:	012d093b          	addw	s2,s10,s2
    80003902:	9a6e                	add	s4,s4,s11
    80003904:	0369fc63          	bgeu	s3,s6,8000393c <writei+0xb6>
    uint addr = bmap(ip, off/BSIZE);
    80003908:	00a9559b          	srliw	a1,s2,0xa
    8000390c:	8556                	mv	a0,s5
    8000390e:	fc2ff0ef          	jal	800030d0 <bmap>
    80003912:	85aa                	mv	a1,a0
    if(addr == 0)
    80003914:	c505                	beqz	a0,8000393c <writei+0xb6>
    bp = bread(ip->dev, addr);
    80003916:	000aa503          	lw	a0,0(s5)
    8000391a:	c50ff0ef          	jal	80002d6a <bread>
    8000391e:	84aa                	mv	s1,a0
    m = min(n - tot, BSIZE - off%BSIZE);
    80003920:	3ff97793          	andi	a5,s2,1023
    80003924:	40fc873b          	subw	a4,s9,a5
    80003928:	413b06bb          	subw	a3,s6,s3
    8000392c:	8d3a                	mv	s10,a4
    8000392e:	fae6f2e3          	bgeu	a3,a4,800038d2 <writei+0x4c>
    80003932:	8d36                	mv	s10,a3
    80003934:	bf79                	j	800038d2 <writei+0x4c>
      brelse(bp);
    80003936:	8526                	mv	a0,s1
    80003938:	d3aff0ef          	jal	80002e72 <brelse>
  }

  if(off > ip->size)
    8000393c:	04caa783          	lw	a5,76(s5)
    80003940:	0327f963          	bgeu	a5,s2,80003972 <writei+0xec>
    ip->size = off;
    80003944:	052aa623          	sw	s2,76(s5)
    80003948:	64e6                	ld	s1,88(sp)
    8000394a:	7c02                	ld	s8,32(sp)
    8000394c:	6ce2                	ld	s9,24(sp)
    8000394e:	6d42                	ld	s10,16(sp)
    80003950:	6da2                	ld	s11,8(sp)

  // write the i-node back to disk even if the size didn't change
  // because the loop above might have called bmap() and added a new
  // block to ip->addrs[].
  iupdate(ip);
    80003952:	8556                	mv	a0,s5
    80003954:	9fbff0ef          	jal	8000334e <iupdate>

  return tot;
    80003958:	854e                	mv	a0,s3
    8000395a:	69a6                	ld	s3,72(sp)
}
    8000395c:	70a6                	ld	ra,104(sp)
    8000395e:	7406                	ld	s0,96(sp)
    80003960:	6946                	ld	s2,80(sp)
    80003962:	6a06                	ld	s4,64(sp)
    80003964:	7ae2                	ld	s5,56(sp)
    80003966:	7b42                	ld	s6,48(sp)
    80003968:	7ba2                	ld	s7,40(sp)
    8000396a:	6165                	addi	sp,sp,112
    8000396c:	8082                	ret
  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    8000396e:	89da                	mv	s3,s6
    80003970:	b7cd                	j	80003952 <writei+0xcc>
    80003972:	64e6                	ld	s1,88(sp)
    80003974:	7c02                	ld	s8,32(sp)
    80003976:	6ce2                	ld	s9,24(sp)
    80003978:	6d42                	ld	s10,16(sp)
    8000397a:	6da2                	ld	s11,8(sp)
    8000397c:	bfd9                	j	80003952 <writei+0xcc>
    return -1;
    8000397e:	557d                	li	a0,-1
}
    80003980:	8082                	ret
    return -1;
    80003982:	557d                	li	a0,-1
    80003984:	bfe1                	j	8000395c <writei+0xd6>

0000000080003986 <namecmp>:

// Directories

int
namecmp(const char *s, const char *t)
{
    80003986:	1141                	addi	sp,sp,-16
    80003988:	e406                	sd	ra,8(sp)
    8000398a:	e022                	sd	s0,0(sp)
    8000398c:	0800                	addi	s0,sp,16
  return strncmp(s, t, DIRSIZ);
    8000398e:	4639                	li	a2,14
    80003990:	c3cfd0ef          	jal	80000dcc <strncmp>
}
    80003994:	60a2                	ld	ra,8(sp)
    80003996:	6402                	ld	s0,0(sp)
    80003998:	0141                	addi	sp,sp,16
    8000399a:	8082                	ret

000000008000399c <dirlookup>:

// Look for a directory entry in a directory.
// If found, set *poff to byte offset of entry.
struct inode*
dirlookup(struct inode *dp, char *name, uint *poff)
{
    8000399c:	711d                	addi	sp,sp,-96
    8000399e:	ec86                	sd	ra,88(sp)
    800039a0:	e8a2                	sd	s0,80(sp)
    800039a2:	e4a6                	sd	s1,72(sp)
    800039a4:	e0ca                	sd	s2,64(sp)
    800039a6:	fc4e                	sd	s3,56(sp)
    800039a8:	f852                	sd	s4,48(sp)
    800039aa:	f456                	sd	s5,40(sp)
    800039ac:	f05a                	sd	s6,32(sp)
    800039ae:	ec5e                	sd	s7,24(sp)
    800039b0:	1080                	addi	s0,sp,96
  uint off, inum;
  struct dirent de;

  if(dp->type != T_DIR)
    800039b2:	04451703          	lh	a4,68(a0)
    800039b6:	4785                	li	a5,1
    800039b8:	00f71f63          	bne	a4,a5,800039d6 <dirlookup+0x3a>
    800039bc:	892a                	mv	s2,a0
    800039be:	8aae                	mv	s5,a1
    800039c0:	8bb2                	mv	s7,a2
    panic("dirlookup not DIR");

  for(off = 0; off < dp->size; off += sizeof(de)){
    800039c2:	457c                	lw	a5,76(a0)
    800039c4:	4481                	li	s1,0
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    800039c6:	fa040a13          	addi	s4,s0,-96
    800039ca:	49c1                	li	s3,16
      panic("dirlookup read");
    if(de.inum == 0)
      continue;
    if(namecmp(name, de.name) == 0){
    800039cc:	fa240b13          	addi	s6,s0,-94
      inum = de.inum;
      return iget(dp->dev, inum);
    }
  }

  return 0;
    800039d0:	4501                	li	a0,0
  for(off = 0; off < dp->size; off += sizeof(de)){
    800039d2:	e39d                	bnez	a5,800039f8 <dirlookup+0x5c>
    800039d4:	a8b9                	j	80003a32 <dirlookup+0x96>
    panic("dirlookup not DIR");
    800039d6:	00004517          	auipc	a0,0x4
    800039da:	c2250513          	addi	a0,a0,-990 # 800075f8 <etext+0x5f8>
    800039de:	e47fc0ef          	jal	80000824 <panic>
      panic("dirlookup read");
    800039e2:	00004517          	auipc	a0,0x4
    800039e6:	c2e50513          	addi	a0,a0,-978 # 80007610 <etext+0x610>
    800039ea:	e3bfc0ef          	jal	80000824 <panic>
  for(off = 0; off < dp->size; off += sizeof(de)){
    800039ee:	24c1                	addiw	s1,s1,16
    800039f0:	04c92783          	lw	a5,76(s2)
    800039f4:	02f4fe63          	bgeu	s1,a5,80003a30 <dirlookup+0x94>
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    800039f8:	874e                	mv	a4,s3
    800039fa:	86a6                	mv	a3,s1
    800039fc:	8652                	mv	a2,s4
    800039fe:	4581                	li	a1,0
    80003a00:	854a                	mv	a0,s2
    80003a02:	d93ff0ef          	jal	80003794 <readi>
    80003a06:	fd351ee3          	bne	a0,s3,800039e2 <dirlookup+0x46>
    if(de.inum == 0)
    80003a0a:	fa045783          	lhu	a5,-96(s0)
    80003a0e:	d3e5                	beqz	a5,800039ee <dirlookup+0x52>
    if(namecmp(name, de.name) == 0){
    80003a10:	85da                	mv	a1,s6
    80003a12:	8556                	mv	a0,s5
    80003a14:	f73ff0ef          	jal	80003986 <namecmp>
    80003a18:	f979                	bnez	a0,800039ee <dirlookup+0x52>
      if(poff)
    80003a1a:	000b8463          	beqz	s7,80003a22 <dirlookup+0x86>
        *poff = off;
    80003a1e:	009ba023          	sw	s1,0(s7)
      return iget(dp->dev, inum);
    80003a22:	fa045583          	lhu	a1,-96(s0)
    80003a26:	00092503          	lw	a0,0(s2)
    80003a2a:	f66ff0ef          	jal	80003190 <iget>
    80003a2e:	a011                	j	80003a32 <dirlookup+0x96>
  return 0;
    80003a30:	4501                	li	a0,0
}
    80003a32:	60e6                	ld	ra,88(sp)
    80003a34:	6446                	ld	s0,80(sp)
    80003a36:	64a6                	ld	s1,72(sp)
    80003a38:	6906                	ld	s2,64(sp)
    80003a3a:	79e2                	ld	s3,56(sp)
    80003a3c:	7a42                	ld	s4,48(sp)
    80003a3e:	7aa2                	ld	s5,40(sp)
    80003a40:	7b02                	ld	s6,32(sp)
    80003a42:	6be2                	ld	s7,24(sp)
    80003a44:	6125                	addi	sp,sp,96
    80003a46:	8082                	ret

0000000080003a48 <namex>:
// If parent != 0, return the inode for the parent and copy the final
// path element into name, which must have room for DIRSIZ bytes.
// Must be called inside a transaction since it calls iput().
static struct inode*
namex(char *path, int nameiparent, char *name)
{
    80003a48:	711d                	addi	sp,sp,-96
    80003a4a:	ec86                	sd	ra,88(sp)
    80003a4c:	e8a2                	sd	s0,80(sp)
    80003a4e:	e4a6                	sd	s1,72(sp)
    80003a50:	e0ca                	sd	s2,64(sp)
    80003a52:	fc4e                	sd	s3,56(sp)
    80003a54:	f852                	sd	s4,48(sp)
    80003a56:	f456                	sd	s5,40(sp)
    80003a58:	f05a                	sd	s6,32(sp)
    80003a5a:	ec5e                	sd	s7,24(sp)
    80003a5c:	e862                	sd	s8,16(sp)
    80003a5e:	e466                	sd	s9,8(sp)
    80003a60:	e06a                	sd	s10,0(sp)
    80003a62:	1080                	addi	s0,sp,96
    80003a64:	84aa                	mv	s1,a0
    80003a66:	8b2e                	mv	s6,a1
    80003a68:	8ab2                	mv	s5,a2
  struct inode *ip, *next;

  if(*path == '/')
    80003a6a:	00054703          	lbu	a4,0(a0)
    80003a6e:	02f00793          	li	a5,47
    80003a72:	00f70f63          	beq	a4,a5,80003a90 <namex+0x48>
    ip = iget(ROOTDEV, ROOTINO);
  else
    ip = idup(myproc()->cwd);
    80003a76:	8befe0ef          	jal	80001b34 <myproc>
    80003a7a:	15053503          	ld	a0,336(a0)
    80003a7e:	94fff0ef          	jal	800033cc <idup>
    80003a82:	8a2a                	mv	s4,a0
  while(*path == '/')
    80003a84:	02f00993          	li	s3,47
  if(len >= DIRSIZ)
    80003a88:	4c35                	li	s8,13
    memmove(name, s, DIRSIZ);
    80003a8a:	4cb9                	li	s9,14

  while((path = skipelem(path, name)) != 0){
    ilock(ip);
    if(ip->type != T_DIR){
    80003a8c:	4b85                	li	s7,1
    80003a8e:	a879                	j	80003b2c <namex+0xe4>
    ip = iget(ROOTDEV, ROOTINO);
    80003a90:	4585                	li	a1,1
    80003a92:	852e                	mv	a0,a1
    80003a94:	efcff0ef          	jal	80003190 <iget>
    80003a98:	8a2a                	mv	s4,a0
    80003a9a:	b7ed                	j	80003a84 <namex+0x3c>
      iunlockput(ip);
    80003a9c:	8552                	mv	a0,s4
    80003a9e:	b71ff0ef          	jal	8000360e <iunlockput>
      return 0;
    80003aa2:	4a01                	li	s4,0
  if(nameiparent){
    iput(ip);
    return 0;
  }
  return ip;
}
    80003aa4:	8552                	mv	a0,s4
    80003aa6:	60e6                	ld	ra,88(sp)
    80003aa8:	6446                	ld	s0,80(sp)
    80003aaa:	64a6                	ld	s1,72(sp)
    80003aac:	6906                	ld	s2,64(sp)
    80003aae:	79e2                	ld	s3,56(sp)
    80003ab0:	7a42                	ld	s4,48(sp)
    80003ab2:	7aa2                	ld	s5,40(sp)
    80003ab4:	7b02                	ld	s6,32(sp)
    80003ab6:	6be2                	ld	s7,24(sp)
    80003ab8:	6c42                	ld	s8,16(sp)
    80003aba:	6ca2                	ld	s9,8(sp)
    80003abc:	6d02                	ld	s10,0(sp)
    80003abe:	6125                	addi	sp,sp,96
    80003ac0:	8082                	ret
      iunlock(ip);
    80003ac2:	8552                	mv	a0,s4
    80003ac4:	9edff0ef          	jal	800034b0 <iunlock>
      return ip;
    80003ac8:	bff1                	j	80003aa4 <namex+0x5c>
      iunlockput(ip);
    80003aca:	8552                	mv	a0,s4
    80003acc:	b43ff0ef          	jal	8000360e <iunlockput>
      return 0;
    80003ad0:	8a4a                	mv	s4,s2
    80003ad2:	bfc9                	j	80003aa4 <namex+0x5c>
  len = path - s;
    80003ad4:	40990633          	sub	a2,s2,s1
    80003ad8:	00060d1b          	sext.w	s10,a2
  if(len >= DIRSIZ)
    80003adc:	09ac5463          	bge	s8,s10,80003b64 <namex+0x11c>
    memmove(name, s, DIRSIZ);
    80003ae0:	8666                	mv	a2,s9
    80003ae2:	85a6                	mv	a1,s1
    80003ae4:	8556                	mv	a0,s5
    80003ae6:	a72fd0ef          	jal	80000d58 <memmove>
    80003aea:	84ca                	mv	s1,s2
  while(*path == '/')
    80003aec:	0004c783          	lbu	a5,0(s1)
    80003af0:	01379763          	bne	a5,s3,80003afe <namex+0xb6>
    path++;
    80003af4:	0485                	addi	s1,s1,1
  while(*path == '/')
    80003af6:	0004c783          	lbu	a5,0(s1)
    80003afa:	ff378de3          	beq	a5,s3,80003af4 <namex+0xac>
    ilock(ip);
    80003afe:	8552                	mv	a0,s4
    80003b00:	903ff0ef          	jal	80003402 <ilock>
    if(ip->type != T_DIR){
    80003b04:	044a1783          	lh	a5,68(s4)
    80003b08:	f9779ae3          	bne	a5,s7,80003a9c <namex+0x54>
    if(nameiparent && *path == '\0'){
    80003b0c:	000b0563          	beqz	s6,80003b16 <namex+0xce>
    80003b10:	0004c783          	lbu	a5,0(s1)
    80003b14:	d7dd                	beqz	a5,80003ac2 <namex+0x7a>
    if((next = dirlookup(ip, name, 0)) == 0){
    80003b16:	4601                	li	a2,0
    80003b18:	85d6                	mv	a1,s5
    80003b1a:	8552                	mv	a0,s4
    80003b1c:	e81ff0ef          	jal	8000399c <dirlookup>
    80003b20:	892a                	mv	s2,a0
    80003b22:	d545                	beqz	a0,80003aca <namex+0x82>
    iunlockput(ip);
    80003b24:	8552                	mv	a0,s4
    80003b26:	ae9ff0ef          	jal	8000360e <iunlockput>
    ip = next;
    80003b2a:	8a4a                	mv	s4,s2
  while(*path == '/')
    80003b2c:	0004c783          	lbu	a5,0(s1)
    80003b30:	01379763          	bne	a5,s3,80003b3e <namex+0xf6>
    path++;
    80003b34:	0485                	addi	s1,s1,1
  while(*path == '/')
    80003b36:	0004c783          	lbu	a5,0(s1)
    80003b3a:	ff378de3          	beq	a5,s3,80003b34 <namex+0xec>
  if(*path == 0)
    80003b3e:	cf8d                	beqz	a5,80003b78 <namex+0x130>
  while(*path != '/' && *path != 0)
    80003b40:	0004c783          	lbu	a5,0(s1)
    80003b44:	fd178713          	addi	a4,a5,-47
    80003b48:	cb19                	beqz	a4,80003b5e <namex+0x116>
    80003b4a:	cb91                	beqz	a5,80003b5e <namex+0x116>
    80003b4c:	8926                	mv	s2,s1
    path++;
    80003b4e:	0905                	addi	s2,s2,1
  while(*path != '/' && *path != 0)
    80003b50:	00094783          	lbu	a5,0(s2)
    80003b54:	fd178713          	addi	a4,a5,-47
    80003b58:	df35                	beqz	a4,80003ad4 <namex+0x8c>
    80003b5a:	fbf5                	bnez	a5,80003b4e <namex+0x106>
    80003b5c:	bfa5                	j	80003ad4 <namex+0x8c>
    80003b5e:	8926                	mv	s2,s1
  len = path - s;
    80003b60:	4d01                	li	s10,0
    80003b62:	4601                	li	a2,0
    memmove(name, s, len);
    80003b64:	2601                	sext.w	a2,a2
    80003b66:	85a6                	mv	a1,s1
    80003b68:	8556                	mv	a0,s5
    80003b6a:	9eefd0ef          	jal	80000d58 <memmove>
    name[len] = 0;
    80003b6e:	9d56                	add	s10,s10,s5
    80003b70:	000d0023          	sb	zero,0(s10) # fffffffffffff000 <end+0xffffffff7ffcfcf8>
    80003b74:	84ca                	mv	s1,s2
    80003b76:	bf9d                	j	80003aec <namex+0xa4>
  if(nameiparent){
    80003b78:	f20b06e3          	beqz	s6,80003aa4 <namex+0x5c>
    iput(ip);
    80003b7c:	8552                	mv	a0,s4
    80003b7e:	a07ff0ef          	jal	80003584 <iput>
    return 0;
    80003b82:	4a01                	li	s4,0
    80003b84:	b705                	j	80003aa4 <namex+0x5c>

0000000080003b86 <dirlink>:
{
    80003b86:	715d                	addi	sp,sp,-80
    80003b88:	e486                	sd	ra,72(sp)
    80003b8a:	e0a2                	sd	s0,64(sp)
    80003b8c:	f84a                	sd	s2,48(sp)
    80003b8e:	ec56                	sd	s5,24(sp)
    80003b90:	e85a                	sd	s6,16(sp)
    80003b92:	0880                	addi	s0,sp,80
    80003b94:	892a                	mv	s2,a0
    80003b96:	8aae                	mv	s5,a1
    80003b98:	8b32                	mv	s6,a2
  if((ip = dirlookup(dp, name, 0)) != 0){
    80003b9a:	4601                	li	a2,0
    80003b9c:	e01ff0ef          	jal	8000399c <dirlookup>
    80003ba0:	ed1d                	bnez	a0,80003bde <dirlink+0x58>
    80003ba2:	fc26                	sd	s1,56(sp)
  for(off = 0; off < dp->size; off += sizeof(de)){
    80003ba4:	04c92483          	lw	s1,76(s2)
    80003ba8:	c4b9                	beqz	s1,80003bf6 <dirlink+0x70>
    80003baa:	f44e                	sd	s3,40(sp)
    80003bac:	f052                	sd	s4,32(sp)
    80003bae:	4481                	li	s1,0
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003bb0:	fb040a13          	addi	s4,s0,-80
    80003bb4:	49c1                	li	s3,16
    80003bb6:	874e                	mv	a4,s3
    80003bb8:	86a6                	mv	a3,s1
    80003bba:	8652                	mv	a2,s4
    80003bbc:	4581                	li	a1,0
    80003bbe:	854a                	mv	a0,s2
    80003bc0:	bd5ff0ef          	jal	80003794 <readi>
    80003bc4:	03351163          	bne	a0,s3,80003be6 <dirlink+0x60>
    if(de.inum == 0)
    80003bc8:	fb045783          	lhu	a5,-80(s0)
    80003bcc:	c39d                	beqz	a5,80003bf2 <dirlink+0x6c>
  for(off = 0; off < dp->size; off += sizeof(de)){
    80003bce:	24c1                	addiw	s1,s1,16
    80003bd0:	04c92783          	lw	a5,76(s2)
    80003bd4:	fef4e1e3          	bltu	s1,a5,80003bb6 <dirlink+0x30>
    80003bd8:	79a2                	ld	s3,40(sp)
    80003bda:	7a02                	ld	s4,32(sp)
    80003bdc:	a829                	j	80003bf6 <dirlink+0x70>
    iput(ip);
    80003bde:	9a7ff0ef          	jal	80003584 <iput>
    return -1;
    80003be2:	557d                	li	a0,-1
    80003be4:	a83d                	j	80003c22 <dirlink+0x9c>
      panic("dirlink read");
    80003be6:	00004517          	auipc	a0,0x4
    80003bea:	a3a50513          	addi	a0,a0,-1478 # 80007620 <etext+0x620>
    80003bee:	c37fc0ef          	jal	80000824 <panic>
    80003bf2:	79a2                	ld	s3,40(sp)
    80003bf4:	7a02                	ld	s4,32(sp)
  strncpy(de.name, name, DIRSIZ);
    80003bf6:	4639                	li	a2,14
    80003bf8:	85d6                	mv	a1,s5
    80003bfa:	fb240513          	addi	a0,s0,-78
    80003bfe:	a08fd0ef          	jal	80000e06 <strncpy>
  de.inum = inum;
    80003c02:	fb641823          	sh	s6,-80(s0)
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003c06:	4741                	li	a4,16
    80003c08:	86a6                	mv	a3,s1
    80003c0a:	fb040613          	addi	a2,s0,-80
    80003c0e:	4581                	li	a1,0
    80003c10:	854a                	mv	a0,s2
    80003c12:	c75ff0ef          	jal	80003886 <writei>
    80003c16:	1541                	addi	a0,a0,-16
    80003c18:	00a03533          	snez	a0,a0
    80003c1c:	40a0053b          	negw	a0,a0
    80003c20:	74e2                	ld	s1,56(sp)
}
    80003c22:	60a6                	ld	ra,72(sp)
    80003c24:	6406                	ld	s0,64(sp)
    80003c26:	7942                	ld	s2,48(sp)
    80003c28:	6ae2                	ld	s5,24(sp)
    80003c2a:	6b42                	ld	s6,16(sp)
    80003c2c:	6161                	addi	sp,sp,80
    80003c2e:	8082                	ret

0000000080003c30 <namei>:

struct inode*
namei(char *path)
{
    80003c30:	1101                	addi	sp,sp,-32
    80003c32:	ec06                	sd	ra,24(sp)
    80003c34:	e822                	sd	s0,16(sp)
    80003c36:	1000                	addi	s0,sp,32
  char name[DIRSIZ];
  return namex(path, 0, name);
    80003c38:	fe040613          	addi	a2,s0,-32
    80003c3c:	4581                	li	a1,0
    80003c3e:	e0bff0ef          	jal	80003a48 <namex>
}
    80003c42:	60e2                	ld	ra,24(sp)
    80003c44:	6442                	ld	s0,16(sp)
    80003c46:	6105                	addi	sp,sp,32
    80003c48:	8082                	ret

0000000080003c4a <nameiparent>:

struct inode*
nameiparent(char *path, char *name)
{
    80003c4a:	1141                	addi	sp,sp,-16
    80003c4c:	e406                	sd	ra,8(sp)
    80003c4e:	e022                	sd	s0,0(sp)
    80003c50:	0800                	addi	s0,sp,16
    80003c52:	862e                	mv	a2,a1
  return namex(path, 1, name);
    80003c54:	4585                	li	a1,1
    80003c56:	df3ff0ef          	jal	80003a48 <namex>
}
    80003c5a:	60a2                	ld	ra,8(sp)
    80003c5c:	6402                	ld	s0,0(sp)
    80003c5e:	0141                	addi	sp,sp,16
    80003c60:	8082                	ret

0000000080003c62 <write_head>:
// Write in-memory log header to disk.
// This is the true point at which the
// current transaction commits.
static void
write_head(void)
{
    80003c62:	1101                	addi	sp,sp,-32
    80003c64:	ec06                	sd	ra,24(sp)
    80003c66:	e822                	sd	s0,16(sp)
    80003c68:	e426                	sd	s1,8(sp)
    80003c6a:	e04a                	sd	s2,0(sp)
    80003c6c:	1000                	addi	s0,sp,32
  struct buf *buf = bread(log.dev, log.start);
    80003c6e:	0002a917          	auipc	s2,0x2a
    80003c72:	45a90913          	addi	s2,s2,1114 # 8002e0c8 <log>
    80003c76:	01892583          	lw	a1,24(s2)
    80003c7a:	02492503          	lw	a0,36(s2)
    80003c7e:	8ecff0ef          	jal	80002d6a <bread>
    80003c82:	84aa                	mv	s1,a0
  struct logheader *hb = (struct logheader *) (buf->data);
  int i;
  hb->n = log.lh.n;
    80003c84:	02892603          	lw	a2,40(s2)
    80003c88:	cd30                	sw	a2,88(a0)
  for (i = 0; i < log.lh.n; i++) {
    80003c8a:	00c05f63          	blez	a2,80003ca8 <write_head+0x46>
    80003c8e:	0002a717          	auipc	a4,0x2a
    80003c92:	46670713          	addi	a4,a4,1126 # 8002e0f4 <log+0x2c>
    80003c96:	87aa                	mv	a5,a0
    80003c98:	060a                	slli	a2,a2,0x2
    80003c9a:	962a                	add	a2,a2,a0
    hb->block[i] = log.lh.block[i];
    80003c9c:	4314                	lw	a3,0(a4)
    80003c9e:	cff4                	sw	a3,92(a5)
  for (i = 0; i < log.lh.n; i++) {
    80003ca0:	0711                	addi	a4,a4,4
    80003ca2:	0791                	addi	a5,a5,4
    80003ca4:	fec79ce3          	bne	a5,a2,80003c9c <write_head+0x3a>
  }
  bwrite(buf);
    80003ca8:	8526                	mv	a0,s1
    80003caa:	996ff0ef          	jal	80002e40 <bwrite>
  brelse(buf);
    80003cae:	8526                	mv	a0,s1
    80003cb0:	9c2ff0ef          	jal	80002e72 <brelse>
}
    80003cb4:	60e2                	ld	ra,24(sp)
    80003cb6:	6442                	ld	s0,16(sp)
    80003cb8:	64a2                	ld	s1,8(sp)
    80003cba:	6902                	ld	s2,0(sp)
    80003cbc:	6105                	addi	sp,sp,32
    80003cbe:	8082                	ret

0000000080003cc0 <install_trans>:
  for (tail = 0; tail < log.lh.n; tail++) {
    80003cc0:	0002a797          	auipc	a5,0x2a
    80003cc4:	4307a783          	lw	a5,1072(a5) # 8002e0f0 <log+0x28>
    80003cc8:	0cf05163          	blez	a5,80003d8a <install_trans+0xca>
{
    80003ccc:	715d                	addi	sp,sp,-80
    80003cce:	e486                	sd	ra,72(sp)
    80003cd0:	e0a2                	sd	s0,64(sp)
    80003cd2:	fc26                	sd	s1,56(sp)
    80003cd4:	f84a                	sd	s2,48(sp)
    80003cd6:	f44e                	sd	s3,40(sp)
    80003cd8:	f052                	sd	s4,32(sp)
    80003cda:	ec56                	sd	s5,24(sp)
    80003cdc:	e85a                	sd	s6,16(sp)
    80003cde:	e45e                	sd	s7,8(sp)
    80003ce0:	e062                	sd	s8,0(sp)
    80003ce2:	0880                	addi	s0,sp,80
    80003ce4:	8b2a                	mv	s6,a0
    80003ce6:	0002aa97          	auipc	s5,0x2a
    80003cea:	40ea8a93          	addi	s5,s5,1038 # 8002e0f4 <log+0x2c>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003cee:	4981                	li	s3,0
      printf("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    80003cf0:	00004c17          	auipc	s8,0x4
    80003cf4:	940c0c13          	addi	s8,s8,-1728 # 80007630 <etext+0x630>
    struct buf *lbuf = bread(log.dev, log.start+tail+1); // read log block
    80003cf8:	0002aa17          	auipc	s4,0x2a
    80003cfc:	3d0a0a13          	addi	s4,s4,976 # 8002e0c8 <log>
    memmove(dbuf->data, lbuf->data, BSIZE);  // copy block to dst
    80003d00:	40000b93          	li	s7,1024
    80003d04:	a025                	j	80003d2c <install_trans+0x6c>
      printf("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    80003d06:	000aa603          	lw	a2,0(s5)
    80003d0a:	85ce                	mv	a1,s3
    80003d0c:	8562                	mv	a0,s8
    80003d0e:	fecfc0ef          	jal	800004fa <printf>
    80003d12:	a839                	j	80003d30 <install_trans+0x70>
    brelse(lbuf);
    80003d14:	854a                	mv	a0,s2
    80003d16:	95cff0ef          	jal	80002e72 <brelse>
    brelse(dbuf);
    80003d1a:	8526                	mv	a0,s1
    80003d1c:	956ff0ef          	jal	80002e72 <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003d20:	2985                	addiw	s3,s3,1
    80003d22:	0a91                	addi	s5,s5,4
    80003d24:	028a2783          	lw	a5,40(s4)
    80003d28:	04f9d563          	bge	s3,a5,80003d72 <install_trans+0xb2>
    if(recovering) {
    80003d2c:	fc0b1de3          	bnez	s6,80003d06 <install_trans+0x46>
    struct buf *lbuf = bread(log.dev, log.start+tail+1); // read log block
    80003d30:	018a2583          	lw	a1,24(s4)
    80003d34:	013585bb          	addw	a1,a1,s3
    80003d38:	2585                	addiw	a1,a1,1
    80003d3a:	024a2503          	lw	a0,36(s4)
    80003d3e:	82cff0ef          	jal	80002d6a <bread>
    80003d42:	892a                	mv	s2,a0
    struct buf *dbuf = bread(log.dev, log.lh.block[tail]); // read dst
    80003d44:	000aa583          	lw	a1,0(s5)
    80003d48:	024a2503          	lw	a0,36(s4)
    80003d4c:	81eff0ef          	jal	80002d6a <bread>
    80003d50:	84aa                	mv	s1,a0
    memmove(dbuf->data, lbuf->data, BSIZE);  // copy block to dst
    80003d52:	865e                	mv	a2,s7
    80003d54:	05890593          	addi	a1,s2,88
    80003d58:	05850513          	addi	a0,a0,88
    80003d5c:	ffdfc0ef          	jal	80000d58 <memmove>
    bwrite(dbuf);  // write dst to disk
    80003d60:	8526                	mv	a0,s1
    80003d62:	8deff0ef          	jal	80002e40 <bwrite>
    if(recovering == 0)
    80003d66:	fa0b17e3          	bnez	s6,80003d14 <install_trans+0x54>
      bunpin(dbuf);
    80003d6a:	8526                	mv	a0,s1
    80003d6c:	9beff0ef          	jal	80002f2a <bunpin>
    80003d70:	b755                	j	80003d14 <install_trans+0x54>
}
    80003d72:	60a6                	ld	ra,72(sp)
    80003d74:	6406                	ld	s0,64(sp)
    80003d76:	74e2                	ld	s1,56(sp)
    80003d78:	7942                	ld	s2,48(sp)
    80003d7a:	79a2                	ld	s3,40(sp)
    80003d7c:	7a02                	ld	s4,32(sp)
    80003d7e:	6ae2                	ld	s5,24(sp)
    80003d80:	6b42                	ld	s6,16(sp)
    80003d82:	6ba2                	ld	s7,8(sp)
    80003d84:	6c02                	ld	s8,0(sp)
    80003d86:	6161                	addi	sp,sp,80
    80003d88:	8082                	ret
    80003d8a:	8082                	ret

0000000080003d8c <initlog>:
{
    80003d8c:	7179                	addi	sp,sp,-48
    80003d8e:	f406                	sd	ra,40(sp)
    80003d90:	f022                	sd	s0,32(sp)
    80003d92:	ec26                	sd	s1,24(sp)
    80003d94:	e84a                	sd	s2,16(sp)
    80003d96:	e44e                	sd	s3,8(sp)
    80003d98:	1800                	addi	s0,sp,48
    80003d9a:	84aa                	mv	s1,a0
    80003d9c:	89ae                	mv	s3,a1
  initlock(&log.lock, "log");
    80003d9e:	0002a917          	auipc	s2,0x2a
    80003da2:	32a90913          	addi	s2,s2,810 # 8002e0c8 <log>
    80003da6:	00004597          	auipc	a1,0x4
    80003daa:	8aa58593          	addi	a1,a1,-1878 # 80007650 <etext+0x650>
    80003dae:	854a                	mv	a0,s2
    80003db0:	deffc0ef          	jal	80000b9e <initlock>
  log.start = sb->logstart;
    80003db4:	0149a583          	lw	a1,20(s3)
    80003db8:	00b92c23          	sw	a1,24(s2)
  log.dev = dev;
    80003dbc:	02992223          	sw	s1,36(s2)
  struct buf *buf = bread(log.dev, log.start);
    80003dc0:	8526                	mv	a0,s1
    80003dc2:	fa9fe0ef          	jal	80002d6a <bread>
  log.lh.n = lh->n;
    80003dc6:	4d30                	lw	a2,88(a0)
    80003dc8:	02c92423          	sw	a2,40(s2)
  for (i = 0; i < log.lh.n; i++) {
    80003dcc:	00c05f63          	blez	a2,80003dea <initlog+0x5e>
    80003dd0:	87aa                	mv	a5,a0
    80003dd2:	0002a717          	auipc	a4,0x2a
    80003dd6:	32270713          	addi	a4,a4,802 # 8002e0f4 <log+0x2c>
    80003dda:	060a                	slli	a2,a2,0x2
    80003ddc:	962a                	add	a2,a2,a0
    log.lh.block[i] = lh->block[i];
    80003dde:	4ff4                	lw	a3,92(a5)
    80003de0:	c314                	sw	a3,0(a4)
  for (i = 0; i < log.lh.n; i++) {
    80003de2:	0791                	addi	a5,a5,4
    80003de4:	0711                	addi	a4,a4,4
    80003de6:	fec79ce3          	bne	a5,a2,80003dde <initlog+0x52>
  brelse(buf);
    80003dea:	888ff0ef          	jal	80002e72 <brelse>

static void
recover_from_log(void)
{
  read_head();
  install_trans(1); // if committed, copy from log to disk
    80003dee:	4505                	li	a0,1
    80003df0:	ed1ff0ef          	jal	80003cc0 <install_trans>
  log.lh.n = 0;
    80003df4:	0002a797          	auipc	a5,0x2a
    80003df8:	2e07ae23          	sw	zero,764(a5) # 8002e0f0 <log+0x28>
  write_head(); // clear the log
    80003dfc:	e67ff0ef          	jal	80003c62 <write_head>
}
    80003e00:	70a2                	ld	ra,40(sp)
    80003e02:	7402                	ld	s0,32(sp)
    80003e04:	64e2                	ld	s1,24(sp)
    80003e06:	6942                	ld	s2,16(sp)
    80003e08:	69a2                	ld	s3,8(sp)
    80003e0a:	6145                	addi	sp,sp,48
    80003e0c:	8082                	ret

0000000080003e0e <begin_op>:
}

// called at the start of each FS system call.
void
begin_op(void)
{
    80003e0e:	1101                	addi	sp,sp,-32
    80003e10:	ec06                	sd	ra,24(sp)
    80003e12:	e822                	sd	s0,16(sp)
    80003e14:	e426                	sd	s1,8(sp)
    80003e16:	e04a                	sd	s2,0(sp)
    80003e18:	1000                	addi	s0,sp,32
  acquire(&log.lock);
    80003e1a:	0002a517          	auipc	a0,0x2a
    80003e1e:	2ae50513          	addi	a0,a0,686 # 8002e0c8 <log>
    80003e22:	e07fc0ef          	jal	80000c28 <acquire>
  while(1){
    if(log.committing){
    80003e26:	0002a497          	auipc	s1,0x2a
    80003e2a:	2a248493          	addi	s1,s1,674 # 8002e0c8 <log>
      sleep(&log, &log.lock);
    } else if(log.lh.n + (log.outstanding+1)*MAXOPBLOCKS > LOGBLOCKS){
    80003e2e:	4979                	li	s2,30
    80003e30:	a029                	j	80003e3a <begin_op+0x2c>
      sleep(&log, &log.lock);
    80003e32:	85a6                	mv	a1,s1
    80003e34:	8526                	mv	a0,s1
    80003e36:	afcfe0ef          	jal	80002132 <sleep>
    if(log.committing){
    80003e3a:	509c                	lw	a5,32(s1)
    80003e3c:	fbfd                	bnez	a5,80003e32 <begin_op+0x24>
    } else if(log.lh.n + (log.outstanding+1)*MAXOPBLOCKS > LOGBLOCKS){
    80003e3e:	4cd8                	lw	a4,28(s1)
    80003e40:	2705                	addiw	a4,a4,1
    80003e42:	0027179b          	slliw	a5,a4,0x2
    80003e46:	9fb9                	addw	a5,a5,a4
    80003e48:	0017979b          	slliw	a5,a5,0x1
    80003e4c:	5494                	lw	a3,40(s1)
    80003e4e:	9fb5                	addw	a5,a5,a3
    80003e50:	00f95763          	bge	s2,a5,80003e5e <begin_op+0x50>
      // this op might exhaust log space; wait for commit.
      sleep(&log, &log.lock);
    80003e54:	85a6                	mv	a1,s1
    80003e56:	8526                	mv	a0,s1
    80003e58:	adafe0ef          	jal	80002132 <sleep>
    80003e5c:	bff9                	j	80003e3a <begin_op+0x2c>
    } else {
      log.outstanding += 1;
    80003e5e:	0002a797          	auipc	a5,0x2a
    80003e62:	28e7a323          	sw	a4,646(a5) # 8002e0e4 <log+0x1c>
      release(&log.lock);
    80003e66:	0002a517          	auipc	a0,0x2a
    80003e6a:	26250513          	addi	a0,a0,610 # 8002e0c8 <log>
    80003e6e:	e4ffc0ef          	jal	80000cbc <release>
      break;
    }
  }
}
    80003e72:	60e2                	ld	ra,24(sp)
    80003e74:	6442                	ld	s0,16(sp)
    80003e76:	64a2                	ld	s1,8(sp)
    80003e78:	6902                	ld	s2,0(sp)
    80003e7a:	6105                	addi	sp,sp,32
    80003e7c:	8082                	ret

0000000080003e7e <end_op>:

// called at the end of each FS system call.
// commits if this was the last outstanding operation.
void
end_op(void)
{
    80003e7e:	7139                	addi	sp,sp,-64
    80003e80:	fc06                	sd	ra,56(sp)
    80003e82:	f822                	sd	s0,48(sp)
    80003e84:	f426                	sd	s1,40(sp)
    80003e86:	f04a                	sd	s2,32(sp)
    80003e88:	0080                	addi	s0,sp,64
  int do_commit = 0;

  acquire(&log.lock);
    80003e8a:	0002a497          	auipc	s1,0x2a
    80003e8e:	23e48493          	addi	s1,s1,574 # 8002e0c8 <log>
    80003e92:	8526                	mv	a0,s1
    80003e94:	d95fc0ef          	jal	80000c28 <acquire>
  log.outstanding -= 1;
    80003e98:	4cdc                	lw	a5,28(s1)
    80003e9a:	37fd                	addiw	a5,a5,-1
    80003e9c:	893e                	mv	s2,a5
    80003e9e:	ccdc                	sw	a5,28(s1)
  if(log.committing)
    80003ea0:	509c                	lw	a5,32(s1)
    80003ea2:	e7b1                	bnez	a5,80003eee <end_op+0x70>
    panic("log.committing");
  if(log.outstanding == 0){
    80003ea4:	04091e63          	bnez	s2,80003f00 <end_op+0x82>
    do_commit = 1;
    log.committing = 1;
    80003ea8:	0002a497          	auipc	s1,0x2a
    80003eac:	22048493          	addi	s1,s1,544 # 8002e0c8 <log>
    80003eb0:	4785                	li	a5,1
    80003eb2:	d09c                	sw	a5,32(s1)
    // begin_op() may be waiting for log space,
    // and decrementing log.outstanding has decreased
    // the amount of reserved space.
    wakeup(&log);
  }
  release(&log.lock);
    80003eb4:	8526                	mv	a0,s1
    80003eb6:	e07fc0ef          	jal	80000cbc <release>
}

static void
commit()
{
  if (log.lh.n > 0) {
    80003eba:	549c                	lw	a5,40(s1)
    80003ebc:	06f04463          	bgtz	a5,80003f24 <end_op+0xa6>
    acquire(&log.lock);
    80003ec0:	0002a517          	auipc	a0,0x2a
    80003ec4:	20850513          	addi	a0,a0,520 # 8002e0c8 <log>
    80003ec8:	d61fc0ef          	jal	80000c28 <acquire>
    log.committing = 0;
    80003ecc:	0002a797          	auipc	a5,0x2a
    80003ed0:	2007ae23          	sw	zero,540(a5) # 8002e0e8 <log+0x20>
    wakeup(&log);
    80003ed4:	0002a517          	auipc	a0,0x2a
    80003ed8:	1f450513          	addi	a0,a0,500 # 8002e0c8 <log>
    80003edc:	aa2fe0ef          	jal	8000217e <wakeup>
    release(&log.lock);
    80003ee0:	0002a517          	auipc	a0,0x2a
    80003ee4:	1e850513          	addi	a0,a0,488 # 8002e0c8 <log>
    80003ee8:	dd5fc0ef          	jal	80000cbc <release>
}
    80003eec:	a035                	j	80003f18 <end_op+0x9a>
    80003eee:	ec4e                	sd	s3,24(sp)
    80003ef0:	e852                	sd	s4,16(sp)
    80003ef2:	e456                	sd	s5,8(sp)
    panic("log.committing");
    80003ef4:	00003517          	auipc	a0,0x3
    80003ef8:	76450513          	addi	a0,a0,1892 # 80007658 <etext+0x658>
    80003efc:	929fc0ef          	jal	80000824 <panic>
    wakeup(&log);
    80003f00:	0002a517          	auipc	a0,0x2a
    80003f04:	1c850513          	addi	a0,a0,456 # 8002e0c8 <log>
    80003f08:	a76fe0ef          	jal	8000217e <wakeup>
  release(&log.lock);
    80003f0c:	0002a517          	auipc	a0,0x2a
    80003f10:	1bc50513          	addi	a0,a0,444 # 8002e0c8 <log>
    80003f14:	da9fc0ef          	jal	80000cbc <release>
}
    80003f18:	70e2                	ld	ra,56(sp)
    80003f1a:	7442                	ld	s0,48(sp)
    80003f1c:	74a2                	ld	s1,40(sp)
    80003f1e:	7902                	ld	s2,32(sp)
    80003f20:	6121                	addi	sp,sp,64
    80003f22:	8082                	ret
    80003f24:	ec4e                	sd	s3,24(sp)
    80003f26:	e852                	sd	s4,16(sp)
    80003f28:	e456                	sd	s5,8(sp)
  for (tail = 0; tail < log.lh.n; tail++) {
    80003f2a:	0002aa97          	auipc	s5,0x2a
    80003f2e:	1caa8a93          	addi	s5,s5,458 # 8002e0f4 <log+0x2c>
    struct buf *to = bread(log.dev, log.start+tail+1); // log block
    80003f32:	0002aa17          	auipc	s4,0x2a
    80003f36:	196a0a13          	addi	s4,s4,406 # 8002e0c8 <log>
    80003f3a:	018a2583          	lw	a1,24(s4)
    80003f3e:	012585bb          	addw	a1,a1,s2
    80003f42:	2585                	addiw	a1,a1,1
    80003f44:	024a2503          	lw	a0,36(s4)
    80003f48:	e23fe0ef          	jal	80002d6a <bread>
    80003f4c:	84aa                	mv	s1,a0
    struct buf *from = bread(log.dev, log.lh.block[tail]); // cache block
    80003f4e:	000aa583          	lw	a1,0(s5)
    80003f52:	024a2503          	lw	a0,36(s4)
    80003f56:	e15fe0ef          	jal	80002d6a <bread>
    80003f5a:	89aa                	mv	s3,a0
    memmove(to->data, from->data, BSIZE);
    80003f5c:	40000613          	li	a2,1024
    80003f60:	05850593          	addi	a1,a0,88
    80003f64:	05848513          	addi	a0,s1,88
    80003f68:	df1fc0ef          	jal	80000d58 <memmove>
    bwrite(to);  // write the log
    80003f6c:	8526                	mv	a0,s1
    80003f6e:	ed3fe0ef          	jal	80002e40 <bwrite>
    brelse(from);
    80003f72:	854e                	mv	a0,s3
    80003f74:	efffe0ef          	jal	80002e72 <brelse>
    brelse(to);
    80003f78:	8526                	mv	a0,s1
    80003f7a:	ef9fe0ef          	jal	80002e72 <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003f7e:	2905                	addiw	s2,s2,1
    80003f80:	0a91                	addi	s5,s5,4
    80003f82:	028a2783          	lw	a5,40(s4)
    80003f86:	faf94ae3          	blt	s2,a5,80003f3a <end_op+0xbc>
    write_log();     // Write modified blocks from cache to log
    write_head();    // Write header to disk -- the real commit
    80003f8a:	cd9ff0ef          	jal	80003c62 <write_head>
    install_trans(0); // Now install writes to home locations
    80003f8e:	4501                	li	a0,0
    80003f90:	d31ff0ef          	jal	80003cc0 <install_trans>
    log.lh.n = 0;
    80003f94:	0002a797          	auipc	a5,0x2a
    80003f98:	1407ae23          	sw	zero,348(a5) # 8002e0f0 <log+0x28>
    write_head();    // Erase the transaction from the log
    80003f9c:	cc7ff0ef          	jal	80003c62 <write_head>
    80003fa0:	69e2                	ld	s3,24(sp)
    80003fa2:	6a42                	ld	s4,16(sp)
    80003fa4:	6aa2                	ld	s5,8(sp)
    80003fa6:	bf29                	j	80003ec0 <end_op+0x42>

0000000080003fa8 <log_write>:
//   modify bp->data[]
//   log_write(bp)
//   brelse(bp)
void
log_write(struct buf *b)
{
    80003fa8:	1101                	addi	sp,sp,-32
    80003faa:	ec06                	sd	ra,24(sp)
    80003fac:	e822                	sd	s0,16(sp)
    80003fae:	e426                	sd	s1,8(sp)
    80003fb0:	1000                	addi	s0,sp,32
    80003fb2:	84aa                	mv	s1,a0
  int i;

  acquire(&log.lock);
    80003fb4:	0002a517          	auipc	a0,0x2a
    80003fb8:	11450513          	addi	a0,a0,276 # 8002e0c8 <log>
    80003fbc:	c6dfc0ef          	jal	80000c28 <acquire>
  if (log.lh.n >= LOGBLOCKS)
    80003fc0:	0002a617          	auipc	a2,0x2a
    80003fc4:	13062603          	lw	a2,304(a2) # 8002e0f0 <log+0x28>
    80003fc8:	47f5                	li	a5,29
    80003fca:	04c7cd63          	blt	a5,a2,80004024 <log_write+0x7c>
    panic("too big a transaction");
  if (log.outstanding < 1)
    80003fce:	0002a797          	auipc	a5,0x2a
    80003fd2:	1167a783          	lw	a5,278(a5) # 8002e0e4 <log+0x1c>
    80003fd6:	04f05d63          	blez	a5,80004030 <log_write+0x88>
    panic("log_write outside of trans");

  for (i = 0; i < log.lh.n; i++) {
    80003fda:	4781                	li	a5,0
    80003fdc:	06c05063          	blez	a2,8000403c <log_write+0x94>
    if (log.lh.block[i] == b->blockno)   // log absorption
    80003fe0:	44cc                	lw	a1,12(s1)
    80003fe2:	0002a717          	auipc	a4,0x2a
    80003fe6:	11270713          	addi	a4,a4,274 # 8002e0f4 <log+0x2c>
  for (i = 0; i < log.lh.n; i++) {
    80003fea:	4781                	li	a5,0
    if (log.lh.block[i] == b->blockno)   // log absorption
    80003fec:	4314                	lw	a3,0(a4)
    80003fee:	04b68763          	beq	a3,a1,8000403c <log_write+0x94>
  for (i = 0; i < log.lh.n; i++) {
    80003ff2:	2785                	addiw	a5,a5,1
    80003ff4:	0711                	addi	a4,a4,4
    80003ff6:	fef61be3          	bne	a2,a5,80003fec <log_write+0x44>
      break;
  }
  log.lh.block[i] = b->blockno;
    80003ffa:	060a                	slli	a2,a2,0x2
    80003ffc:	02060613          	addi	a2,a2,32
    80004000:	0002a797          	auipc	a5,0x2a
    80004004:	0c878793          	addi	a5,a5,200 # 8002e0c8 <log>
    80004008:	97b2                	add	a5,a5,a2
    8000400a:	44d8                	lw	a4,12(s1)
    8000400c:	c7d8                	sw	a4,12(a5)
  if (i == log.lh.n) {  // Add new block to log?
    bpin(b);
    8000400e:	8526                	mv	a0,s1
    80004010:	ee7fe0ef          	jal	80002ef6 <bpin>
    log.lh.n++;
    80004014:	0002a717          	auipc	a4,0x2a
    80004018:	0b470713          	addi	a4,a4,180 # 8002e0c8 <log>
    8000401c:	571c                	lw	a5,40(a4)
    8000401e:	2785                	addiw	a5,a5,1
    80004020:	d71c                	sw	a5,40(a4)
    80004022:	a815                	j	80004056 <log_write+0xae>
    panic("too big a transaction");
    80004024:	00003517          	auipc	a0,0x3
    80004028:	64450513          	addi	a0,a0,1604 # 80007668 <etext+0x668>
    8000402c:	ff8fc0ef          	jal	80000824 <panic>
    panic("log_write outside of trans");
    80004030:	00003517          	auipc	a0,0x3
    80004034:	65050513          	addi	a0,a0,1616 # 80007680 <etext+0x680>
    80004038:	fecfc0ef          	jal	80000824 <panic>
  log.lh.block[i] = b->blockno;
    8000403c:	00279693          	slli	a3,a5,0x2
    80004040:	02068693          	addi	a3,a3,32
    80004044:	0002a717          	auipc	a4,0x2a
    80004048:	08470713          	addi	a4,a4,132 # 8002e0c8 <log>
    8000404c:	9736                	add	a4,a4,a3
    8000404e:	44d4                	lw	a3,12(s1)
    80004050:	c754                	sw	a3,12(a4)
  if (i == log.lh.n) {  // Add new block to log?
    80004052:	faf60ee3          	beq	a2,a5,8000400e <log_write+0x66>
  }
  release(&log.lock);
    80004056:	0002a517          	auipc	a0,0x2a
    8000405a:	07250513          	addi	a0,a0,114 # 8002e0c8 <log>
    8000405e:	c5ffc0ef          	jal	80000cbc <release>
}
    80004062:	60e2                	ld	ra,24(sp)
    80004064:	6442                	ld	s0,16(sp)
    80004066:	64a2                	ld	s1,8(sp)
    80004068:	6105                	addi	sp,sp,32
    8000406a:	8082                	ret

000000008000406c <initsleeplock>:
#include "proc.h"
#include "sleeplock.h"

void
initsleeplock(struct sleeplock *lk, char *name)
{
    8000406c:	1101                	addi	sp,sp,-32
    8000406e:	ec06                	sd	ra,24(sp)
    80004070:	e822                	sd	s0,16(sp)
    80004072:	e426                	sd	s1,8(sp)
    80004074:	e04a                	sd	s2,0(sp)
    80004076:	1000                	addi	s0,sp,32
    80004078:	84aa                	mv	s1,a0
    8000407a:	892e                	mv	s2,a1
  initlock(&lk->lk, "sleep lock");
    8000407c:	00003597          	auipc	a1,0x3
    80004080:	62458593          	addi	a1,a1,1572 # 800076a0 <etext+0x6a0>
    80004084:	0521                	addi	a0,a0,8
    80004086:	b19fc0ef          	jal	80000b9e <initlock>
  lk->name = name;
    8000408a:	0324b023          	sd	s2,32(s1)
  lk->locked = 0;
    8000408e:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    80004092:	0204a423          	sw	zero,40(s1)
}
    80004096:	60e2                	ld	ra,24(sp)
    80004098:	6442                	ld	s0,16(sp)
    8000409a:	64a2                	ld	s1,8(sp)
    8000409c:	6902                	ld	s2,0(sp)
    8000409e:	6105                	addi	sp,sp,32
    800040a0:	8082                	ret

00000000800040a2 <acquiresleep>:

void
acquiresleep(struct sleeplock *lk)
{
    800040a2:	1101                	addi	sp,sp,-32
    800040a4:	ec06                	sd	ra,24(sp)
    800040a6:	e822                	sd	s0,16(sp)
    800040a8:	e426                	sd	s1,8(sp)
    800040aa:	e04a                	sd	s2,0(sp)
    800040ac:	1000                	addi	s0,sp,32
    800040ae:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    800040b0:	00850913          	addi	s2,a0,8
    800040b4:	854a                	mv	a0,s2
    800040b6:	b73fc0ef          	jal	80000c28 <acquire>
  while (lk->locked) {
    800040ba:	409c                	lw	a5,0(s1)
    800040bc:	c799                	beqz	a5,800040ca <acquiresleep+0x28>
    sleep(lk, &lk->lk);
    800040be:	85ca                	mv	a1,s2
    800040c0:	8526                	mv	a0,s1
    800040c2:	870fe0ef          	jal	80002132 <sleep>
  while (lk->locked) {
    800040c6:	409c                	lw	a5,0(s1)
    800040c8:	fbfd                	bnez	a5,800040be <acquiresleep+0x1c>
  }
  lk->locked = 1;
    800040ca:	4785                	li	a5,1
    800040cc:	c09c                	sw	a5,0(s1)
  lk->pid = myproc()->pid;
    800040ce:	a67fd0ef          	jal	80001b34 <myproc>
    800040d2:	591c                	lw	a5,48(a0)
    800040d4:	d49c                	sw	a5,40(s1)
  release(&lk->lk);
    800040d6:	854a                	mv	a0,s2
    800040d8:	be5fc0ef          	jal	80000cbc <release>
}
    800040dc:	60e2                	ld	ra,24(sp)
    800040de:	6442                	ld	s0,16(sp)
    800040e0:	64a2                	ld	s1,8(sp)
    800040e2:	6902                	ld	s2,0(sp)
    800040e4:	6105                	addi	sp,sp,32
    800040e6:	8082                	ret

00000000800040e8 <releasesleep>:

void
releasesleep(struct sleeplock *lk)
{
    800040e8:	1101                	addi	sp,sp,-32
    800040ea:	ec06                	sd	ra,24(sp)
    800040ec:	e822                	sd	s0,16(sp)
    800040ee:	e426                	sd	s1,8(sp)
    800040f0:	e04a                	sd	s2,0(sp)
    800040f2:	1000                	addi	s0,sp,32
    800040f4:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    800040f6:	00850913          	addi	s2,a0,8
    800040fa:	854a                	mv	a0,s2
    800040fc:	b2dfc0ef          	jal	80000c28 <acquire>
  lk->locked = 0;
    80004100:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    80004104:	0204a423          	sw	zero,40(s1)
  wakeup(lk);
    80004108:	8526                	mv	a0,s1
    8000410a:	874fe0ef          	jal	8000217e <wakeup>
  release(&lk->lk);
    8000410e:	854a                	mv	a0,s2
    80004110:	badfc0ef          	jal	80000cbc <release>
}
    80004114:	60e2                	ld	ra,24(sp)
    80004116:	6442                	ld	s0,16(sp)
    80004118:	64a2                	ld	s1,8(sp)
    8000411a:	6902                	ld	s2,0(sp)
    8000411c:	6105                	addi	sp,sp,32
    8000411e:	8082                	ret

0000000080004120 <holdingsleep>:

int
holdingsleep(struct sleeplock *lk)
{
    80004120:	7179                	addi	sp,sp,-48
    80004122:	f406                	sd	ra,40(sp)
    80004124:	f022                	sd	s0,32(sp)
    80004126:	ec26                	sd	s1,24(sp)
    80004128:	e84a                	sd	s2,16(sp)
    8000412a:	1800                	addi	s0,sp,48
    8000412c:	84aa                	mv	s1,a0
  int r;
  
  acquire(&lk->lk);
    8000412e:	00850913          	addi	s2,a0,8
    80004132:	854a                	mv	a0,s2
    80004134:	af5fc0ef          	jal	80000c28 <acquire>
  r = lk->locked && (lk->pid == myproc()->pid);
    80004138:	409c                	lw	a5,0(s1)
    8000413a:	ef81                	bnez	a5,80004152 <holdingsleep+0x32>
    8000413c:	4481                	li	s1,0
  release(&lk->lk);
    8000413e:	854a                	mv	a0,s2
    80004140:	b7dfc0ef          	jal	80000cbc <release>
  return r;
}
    80004144:	8526                	mv	a0,s1
    80004146:	70a2                	ld	ra,40(sp)
    80004148:	7402                	ld	s0,32(sp)
    8000414a:	64e2                	ld	s1,24(sp)
    8000414c:	6942                	ld	s2,16(sp)
    8000414e:	6145                	addi	sp,sp,48
    80004150:	8082                	ret
    80004152:	e44e                	sd	s3,8(sp)
  r = lk->locked && (lk->pid == myproc()->pid);
    80004154:	0284a983          	lw	s3,40(s1)
    80004158:	9ddfd0ef          	jal	80001b34 <myproc>
    8000415c:	5904                	lw	s1,48(a0)
    8000415e:	413484b3          	sub	s1,s1,s3
    80004162:	0014b493          	seqz	s1,s1
    80004166:	69a2                	ld	s3,8(sp)
    80004168:	bfd9                	j	8000413e <holdingsleep+0x1e>

000000008000416a <fileinit>:
  struct file file[NFILE];
} ftable;

void
fileinit(void)
{
    8000416a:	1141                	addi	sp,sp,-16
    8000416c:	e406                	sd	ra,8(sp)
    8000416e:	e022                	sd	s0,0(sp)
    80004170:	0800                	addi	s0,sp,16
  initlock(&ftable.lock, "ftable");
    80004172:	00003597          	auipc	a1,0x3
    80004176:	53e58593          	addi	a1,a1,1342 # 800076b0 <etext+0x6b0>
    8000417a:	0002a517          	auipc	a0,0x2a
    8000417e:	09650513          	addi	a0,a0,150 # 8002e210 <ftable>
    80004182:	a1dfc0ef          	jal	80000b9e <initlock>
}
    80004186:	60a2                	ld	ra,8(sp)
    80004188:	6402                	ld	s0,0(sp)
    8000418a:	0141                	addi	sp,sp,16
    8000418c:	8082                	ret

000000008000418e <filealloc>:

// Allocate a file structure.
struct file*
filealloc(void)
{
    8000418e:	1101                	addi	sp,sp,-32
    80004190:	ec06                	sd	ra,24(sp)
    80004192:	e822                	sd	s0,16(sp)
    80004194:	e426                	sd	s1,8(sp)
    80004196:	1000                	addi	s0,sp,32
  struct file *f;

  acquire(&ftable.lock);
    80004198:	0002a517          	auipc	a0,0x2a
    8000419c:	07850513          	addi	a0,a0,120 # 8002e210 <ftable>
    800041a0:	a89fc0ef          	jal	80000c28 <acquire>
  for(f = ftable.file; f < ftable.file + NFILE; f++){
    800041a4:	0002a497          	auipc	s1,0x2a
    800041a8:	08448493          	addi	s1,s1,132 # 8002e228 <ftable+0x18>
    800041ac:	0002b717          	auipc	a4,0x2b
    800041b0:	01c70713          	addi	a4,a4,28 # 8002f1c8 <disk>
    if(f->ref == 0){
    800041b4:	40dc                	lw	a5,4(s1)
    800041b6:	cf89                	beqz	a5,800041d0 <filealloc+0x42>
  for(f = ftable.file; f < ftable.file + NFILE; f++){
    800041b8:	02848493          	addi	s1,s1,40
    800041bc:	fee49ce3          	bne	s1,a4,800041b4 <filealloc+0x26>
      f->ref = 1;
      release(&ftable.lock);
      return f;
    }
  }
  release(&ftable.lock);
    800041c0:	0002a517          	auipc	a0,0x2a
    800041c4:	05050513          	addi	a0,a0,80 # 8002e210 <ftable>
    800041c8:	af5fc0ef          	jal	80000cbc <release>
  return 0;
    800041cc:	4481                	li	s1,0
    800041ce:	a809                	j	800041e0 <filealloc+0x52>
      f->ref = 1;
    800041d0:	4785                	li	a5,1
    800041d2:	c0dc                	sw	a5,4(s1)
      release(&ftable.lock);
    800041d4:	0002a517          	auipc	a0,0x2a
    800041d8:	03c50513          	addi	a0,a0,60 # 8002e210 <ftable>
    800041dc:	ae1fc0ef          	jal	80000cbc <release>
}
    800041e0:	8526                	mv	a0,s1
    800041e2:	60e2                	ld	ra,24(sp)
    800041e4:	6442                	ld	s0,16(sp)
    800041e6:	64a2                	ld	s1,8(sp)
    800041e8:	6105                	addi	sp,sp,32
    800041ea:	8082                	ret

00000000800041ec <filedup>:

// Increment ref count for file f.
struct file*
filedup(struct file *f)
{
    800041ec:	1101                	addi	sp,sp,-32
    800041ee:	ec06                	sd	ra,24(sp)
    800041f0:	e822                	sd	s0,16(sp)
    800041f2:	e426                	sd	s1,8(sp)
    800041f4:	1000                	addi	s0,sp,32
    800041f6:	84aa                	mv	s1,a0
  acquire(&ftable.lock);
    800041f8:	0002a517          	auipc	a0,0x2a
    800041fc:	01850513          	addi	a0,a0,24 # 8002e210 <ftable>
    80004200:	a29fc0ef          	jal	80000c28 <acquire>
  if(f->ref < 1)
    80004204:	40dc                	lw	a5,4(s1)
    80004206:	02f05063          	blez	a5,80004226 <filedup+0x3a>
    panic("filedup");
  f->ref++;
    8000420a:	2785                	addiw	a5,a5,1
    8000420c:	c0dc                	sw	a5,4(s1)
  release(&ftable.lock);
    8000420e:	0002a517          	auipc	a0,0x2a
    80004212:	00250513          	addi	a0,a0,2 # 8002e210 <ftable>
    80004216:	aa7fc0ef          	jal	80000cbc <release>
  return f;
}
    8000421a:	8526                	mv	a0,s1
    8000421c:	60e2                	ld	ra,24(sp)
    8000421e:	6442                	ld	s0,16(sp)
    80004220:	64a2                	ld	s1,8(sp)
    80004222:	6105                	addi	sp,sp,32
    80004224:	8082                	ret
    panic("filedup");
    80004226:	00003517          	auipc	a0,0x3
    8000422a:	49250513          	addi	a0,a0,1170 # 800076b8 <etext+0x6b8>
    8000422e:	df6fc0ef          	jal	80000824 <panic>

0000000080004232 <fileclose>:

// Close file f.  (Decrement ref count, close when reaches 0.)
void
fileclose(struct file *f)
{
    80004232:	7139                	addi	sp,sp,-64
    80004234:	fc06                	sd	ra,56(sp)
    80004236:	f822                	sd	s0,48(sp)
    80004238:	f426                	sd	s1,40(sp)
    8000423a:	0080                	addi	s0,sp,64
    8000423c:	84aa                	mv	s1,a0
  struct file ff;

  acquire(&ftable.lock);
    8000423e:	0002a517          	auipc	a0,0x2a
    80004242:	fd250513          	addi	a0,a0,-46 # 8002e210 <ftable>
    80004246:	9e3fc0ef          	jal	80000c28 <acquire>
  if(f->ref < 1)
    8000424a:	40dc                	lw	a5,4(s1)
    8000424c:	04f05a63          	blez	a5,800042a0 <fileclose+0x6e>
    panic("fileclose");
  if(--f->ref > 0){
    80004250:	37fd                	addiw	a5,a5,-1
    80004252:	c0dc                	sw	a5,4(s1)
    80004254:	06f04063          	bgtz	a5,800042b4 <fileclose+0x82>
    80004258:	f04a                	sd	s2,32(sp)
    8000425a:	ec4e                	sd	s3,24(sp)
    8000425c:	e852                	sd	s4,16(sp)
    8000425e:	e456                	sd	s5,8(sp)
    release(&ftable.lock);
    return;
  }
  ff = *f;
    80004260:	0004a903          	lw	s2,0(s1)
    80004264:	0094c783          	lbu	a5,9(s1)
    80004268:	89be                	mv	s3,a5
    8000426a:	689c                	ld	a5,16(s1)
    8000426c:	8a3e                	mv	s4,a5
    8000426e:	6c9c                	ld	a5,24(s1)
    80004270:	8abe                	mv	s5,a5
  f->ref = 0;
    80004272:	0004a223          	sw	zero,4(s1)
  f->type = FD_NONE;
    80004276:	0004a023          	sw	zero,0(s1)
  release(&ftable.lock);
    8000427a:	0002a517          	auipc	a0,0x2a
    8000427e:	f9650513          	addi	a0,a0,-106 # 8002e210 <ftable>
    80004282:	a3bfc0ef          	jal	80000cbc <release>

  if(ff.type == FD_PIPE){
    80004286:	4785                	li	a5,1
    80004288:	04f90163          	beq	s2,a5,800042ca <fileclose+0x98>
    pipeclose(ff.pipe, ff.writable);
  } else if(ff.type == FD_INODE || ff.type == FD_DEVICE){
    8000428c:	ffe9079b          	addiw	a5,s2,-2
    80004290:	4705                	li	a4,1
    80004292:	04f77563          	bgeu	a4,a5,800042dc <fileclose+0xaa>
    80004296:	7902                	ld	s2,32(sp)
    80004298:	69e2                	ld	s3,24(sp)
    8000429a:	6a42                	ld	s4,16(sp)
    8000429c:	6aa2                	ld	s5,8(sp)
    8000429e:	a00d                	j	800042c0 <fileclose+0x8e>
    800042a0:	f04a                	sd	s2,32(sp)
    800042a2:	ec4e                	sd	s3,24(sp)
    800042a4:	e852                	sd	s4,16(sp)
    800042a6:	e456                	sd	s5,8(sp)
    panic("fileclose");
    800042a8:	00003517          	auipc	a0,0x3
    800042ac:	41850513          	addi	a0,a0,1048 # 800076c0 <etext+0x6c0>
    800042b0:	d74fc0ef          	jal	80000824 <panic>
    release(&ftable.lock);
    800042b4:	0002a517          	auipc	a0,0x2a
    800042b8:	f5c50513          	addi	a0,a0,-164 # 8002e210 <ftable>
    800042bc:	a01fc0ef          	jal	80000cbc <release>
    begin_op();
    iput(ff.ip);
    end_op();
  }
}
    800042c0:	70e2                	ld	ra,56(sp)
    800042c2:	7442                	ld	s0,48(sp)
    800042c4:	74a2                	ld	s1,40(sp)
    800042c6:	6121                	addi	sp,sp,64
    800042c8:	8082                	ret
    pipeclose(ff.pipe, ff.writable);
    800042ca:	85ce                	mv	a1,s3
    800042cc:	8552                	mv	a0,s4
    800042ce:	348000ef          	jal	80004616 <pipeclose>
    800042d2:	7902                	ld	s2,32(sp)
    800042d4:	69e2                	ld	s3,24(sp)
    800042d6:	6a42                	ld	s4,16(sp)
    800042d8:	6aa2                	ld	s5,8(sp)
    800042da:	b7dd                	j	800042c0 <fileclose+0x8e>
    begin_op();
    800042dc:	b33ff0ef          	jal	80003e0e <begin_op>
    iput(ff.ip);
    800042e0:	8556                	mv	a0,s5
    800042e2:	aa2ff0ef          	jal	80003584 <iput>
    end_op();
    800042e6:	b99ff0ef          	jal	80003e7e <end_op>
    800042ea:	7902                	ld	s2,32(sp)
    800042ec:	69e2                	ld	s3,24(sp)
    800042ee:	6a42                	ld	s4,16(sp)
    800042f0:	6aa2                	ld	s5,8(sp)
    800042f2:	b7f9                	j	800042c0 <fileclose+0x8e>

00000000800042f4 <filestat>:

// Get metadata about file f.
// addr is a user virtual address, pointing to a struct stat.
int
filestat(struct file *f, uint64 addr)
{
    800042f4:	715d                	addi	sp,sp,-80
    800042f6:	e486                	sd	ra,72(sp)
    800042f8:	e0a2                	sd	s0,64(sp)
    800042fa:	fc26                	sd	s1,56(sp)
    800042fc:	f052                	sd	s4,32(sp)
    800042fe:	0880                	addi	s0,sp,80
    80004300:	84aa                	mv	s1,a0
    80004302:	8a2e                	mv	s4,a1
  struct proc *p = myproc();
    80004304:	831fd0ef          	jal	80001b34 <myproc>
  struct stat st;
  
  if(f->type == FD_INODE || f->type == FD_DEVICE){
    80004308:	409c                	lw	a5,0(s1)
    8000430a:	37f9                	addiw	a5,a5,-2
    8000430c:	4705                	li	a4,1
    8000430e:	04f76263          	bltu	a4,a5,80004352 <filestat+0x5e>
    80004312:	f84a                	sd	s2,48(sp)
    80004314:	f44e                	sd	s3,40(sp)
    80004316:	89aa                	mv	s3,a0
    ilock(f->ip);
    80004318:	6c88                	ld	a0,24(s1)
    8000431a:	8e8ff0ef          	jal	80003402 <ilock>
    stati(f->ip, &st);
    8000431e:	fb840913          	addi	s2,s0,-72
    80004322:	85ca                	mv	a1,s2
    80004324:	6c88                	ld	a0,24(s1)
    80004326:	c40ff0ef          	jal	80003766 <stati>
    iunlock(f->ip);
    8000432a:	6c88                	ld	a0,24(s1)
    8000432c:	984ff0ef          	jal	800034b0 <iunlock>
    if(copyout(p->pagetable, addr, (char *)&st, sizeof(st)) < 0)
    80004330:	46e1                	li	a3,24
    80004332:	864a                	mv	a2,s2
    80004334:	85d2                	mv	a1,s4
    80004336:	0509b503          	ld	a0,80(s3)
    8000433a:	b1afd0ef          	jal	80001654 <copyout>
    8000433e:	41f5551b          	sraiw	a0,a0,0x1f
    80004342:	7942                	ld	s2,48(sp)
    80004344:	79a2                	ld	s3,40(sp)
      return -1;
    return 0;
  }
  return -1;
}
    80004346:	60a6                	ld	ra,72(sp)
    80004348:	6406                	ld	s0,64(sp)
    8000434a:	74e2                	ld	s1,56(sp)
    8000434c:	7a02                	ld	s4,32(sp)
    8000434e:	6161                	addi	sp,sp,80
    80004350:	8082                	ret
  return -1;
    80004352:	557d                	li	a0,-1
    80004354:	bfcd                	j	80004346 <filestat+0x52>

0000000080004356 <fileread>:

// Read from file f.
// addr is a user virtual address.
int
fileread(struct file *f, uint64 addr, int n)
{
    80004356:	7179                	addi	sp,sp,-48
    80004358:	f406                	sd	ra,40(sp)
    8000435a:	f022                	sd	s0,32(sp)
    8000435c:	e84a                	sd	s2,16(sp)
    8000435e:	1800                	addi	s0,sp,48
  int r = 0;

  if(f->readable == 0)
    80004360:	00854783          	lbu	a5,8(a0)
    80004364:	cfd1                	beqz	a5,80004400 <fileread+0xaa>
    80004366:	ec26                	sd	s1,24(sp)
    80004368:	e44e                	sd	s3,8(sp)
    8000436a:	84aa                	mv	s1,a0
    8000436c:	892e                	mv	s2,a1
    8000436e:	89b2                	mv	s3,a2
    return -1;

  if(f->type == FD_PIPE){
    80004370:	411c                	lw	a5,0(a0)
    80004372:	4705                	li	a4,1
    80004374:	04e78363          	beq	a5,a4,800043ba <fileread+0x64>
    r = piperead(f->pipe, addr, n);
  } else if(f->type == FD_DEVICE){
    80004378:	470d                	li	a4,3
    8000437a:	04e78763          	beq	a5,a4,800043c8 <fileread+0x72>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
      return -1;
    r = devsw[f->major].read(1, addr, n);
  } else if(f->type == FD_INODE){
    8000437e:	4709                	li	a4,2
    80004380:	06e79a63          	bne	a5,a4,800043f4 <fileread+0x9e>
    ilock(f->ip);
    80004384:	6d08                	ld	a0,24(a0)
    80004386:	87cff0ef          	jal	80003402 <ilock>
    if((r = readi(f->ip, 1, addr, f->off, n)) > 0)
    8000438a:	874e                	mv	a4,s3
    8000438c:	5094                	lw	a3,32(s1)
    8000438e:	864a                	mv	a2,s2
    80004390:	4585                	li	a1,1
    80004392:	6c88                	ld	a0,24(s1)
    80004394:	c00ff0ef          	jal	80003794 <readi>
    80004398:	892a                	mv	s2,a0
    8000439a:	00a05563          	blez	a0,800043a4 <fileread+0x4e>
      f->off += r;
    8000439e:	509c                	lw	a5,32(s1)
    800043a0:	9fa9                	addw	a5,a5,a0
    800043a2:	d09c                	sw	a5,32(s1)
    iunlock(f->ip);
    800043a4:	6c88                	ld	a0,24(s1)
    800043a6:	90aff0ef          	jal	800034b0 <iunlock>
    800043aa:	64e2                	ld	s1,24(sp)
    800043ac:	69a2                	ld	s3,8(sp)
  } else {
    panic("fileread");
  }

  return r;
}
    800043ae:	854a                	mv	a0,s2
    800043b0:	70a2                	ld	ra,40(sp)
    800043b2:	7402                	ld	s0,32(sp)
    800043b4:	6942                	ld	s2,16(sp)
    800043b6:	6145                	addi	sp,sp,48
    800043b8:	8082                	ret
    r = piperead(f->pipe, addr, n);
    800043ba:	6908                	ld	a0,16(a0)
    800043bc:	3b0000ef          	jal	8000476c <piperead>
    800043c0:	892a                	mv	s2,a0
    800043c2:	64e2                	ld	s1,24(sp)
    800043c4:	69a2                	ld	s3,8(sp)
    800043c6:	b7e5                	j	800043ae <fileread+0x58>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
    800043c8:	02451783          	lh	a5,36(a0)
    800043cc:	03079693          	slli	a3,a5,0x30
    800043d0:	92c1                	srli	a3,a3,0x30
    800043d2:	4725                	li	a4,9
    800043d4:	02d76963          	bltu	a4,a3,80004406 <fileread+0xb0>
    800043d8:	0792                	slli	a5,a5,0x4
    800043da:	0002a717          	auipc	a4,0x2a
    800043de:	d9670713          	addi	a4,a4,-618 # 8002e170 <devsw>
    800043e2:	97ba                	add	a5,a5,a4
    800043e4:	639c                	ld	a5,0(a5)
    800043e6:	c78d                	beqz	a5,80004410 <fileread+0xba>
    r = devsw[f->major].read(1, addr, n);
    800043e8:	4505                	li	a0,1
    800043ea:	9782                	jalr	a5
    800043ec:	892a                	mv	s2,a0
    800043ee:	64e2                	ld	s1,24(sp)
    800043f0:	69a2                	ld	s3,8(sp)
    800043f2:	bf75                	j	800043ae <fileread+0x58>
    panic("fileread");
    800043f4:	00003517          	auipc	a0,0x3
    800043f8:	2dc50513          	addi	a0,a0,732 # 800076d0 <etext+0x6d0>
    800043fc:	c28fc0ef          	jal	80000824 <panic>
    return -1;
    80004400:	57fd                	li	a5,-1
    80004402:	893e                	mv	s2,a5
    80004404:	b76d                	j	800043ae <fileread+0x58>
      return -1;
    80004406:	57fd                	li	a5,-1
    80004408:	893e                	mv	s2,a5
    8000440a:	64e2                	ld	s1,24(sp)
    8000440c:	69a2                	ld	s3,8(sp)
    8000440e:	b745                	j	800043ae <fileread+0x58>
    80004410:	57fd                	li	a5,-1
    80004412:	893e                	mv	s2,a5
    80004414:	64e2                	ld	s1,24(sp)
    80004416:	69a2                	ld	s3,8(sp)
    80004418:	bf59                	j	800043ae <fileread+0x58>

000000008000441a <filewrite>:
int
filewrite(struct file *f, uint64 addr, int n)
{
  int r, ret = 0;

  if(f->writable == 0)
    8000441a:	00954783          	lbu	a5,9(a0)
    8000441e:	10078f63          	beqz	a5,8000453c <filewrite+0x122>
{
    80004422:	711d                	addi	sp,sp,-96
    80004424:	ec86                	sd	ra,88(sp)
    80004426:	e8a2                	sd	s0,80(sp)
    80004428:	e0ca                	sd	s2,64(sp)
    8000442a:	f456                	sd	s5,40(sp)
    8000442c:	f05a                	sd	s6,32(sp)
    8000442e:	1080                	addi	s0,sp,96
    80004430:	892a                	mv	s2,a0
    80004432:	8b2e                	mv	s6,a1
    80004434:	8ab2                	mv	s5,a2
    return -1;

  if(f->type == FD_PIPE){
    80004436:	411c                	lw	a5,0(a0)
    80004438:	4705                	li	a4,1
    8000443a:	02e78a63          	beq	a5,a4,8000446e <filewrite+0x54>
    ret = pipewrite(f->pipe, addr, n);
  } else if(f->type == FD_DEVICE){
    8000443e:	470d                	li	a4,3
    80004440:	02e78b63          	beq	a5,a4,80004476 <filewrite+0x5c>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
      return -1;
    ret = devsw[f->major].write(1, addr, n);
  } else if(f->type == FD_INODE){
    80004444:	4709                	li	a4,2
    80004446:	0ce79f63          	bne	a5,a4,80004524 <filewrite+0x10a>
    8000444a:	f852                	sd	s4,48(sp)
    // the maximum log transaction size, including
    // i-node, indirect block, allocation blocks,
    // and 2 blocks of slop for non-aligned writes.
    int max = ((MAXOPBLOCKS-1-1-2) / 2) * BSIZE;
    int i = 0;
    while(i < n){
    8000444c:	0ac05a63          	blez	a2,80004500 <filewrite+0xe6>
    80004450:	e4a6                	sd	s1,72(sp)
    80004452:	fc4e                	sd	s3,56(sp)
    80004454:	ec5e                	sd	s7,24(sp)
    80004456:	e862                	sd	s8,16(sp)
    80004458:	e466                	sd	s9,8(sp)
    int i = 0;
    8000445a:	4a01                	li	s4,0
      int n1 = n - i;
      if(n1 > max)
    8000445c:	6b85                	lui	s7,0x1
    8000445e:	c00b8b93          	addi	s7,s7,-1024 # c00 <_entry-0x7ffff400>
    80004462:	6785                	lui	a5,0x1
    80004464:	c007879b          	addiw	a5,a5,-1024 # c00 <_entry-0x7ffff400>
    80004468:	8cbe                	mv	s9,a5
        n1 = max;

      begin_op();
      ilock(f->ip);
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    8000446a:	4c05                	li	s8,1
    8000446c:	a8ad                	j	800044e6 <filewrite+0xcc>
    ret = pipewrite(f->pipe, addr, n);
    8000446e:	6908                	ld	a0,16(a0)
    80004470:	204000ef          	jal	80004674 <pipewrite>
    80004474:	a04d                	j	80004516 <filewrite+0xfc>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
    80004476:	02451783          	lh	a5,36(a0)
    8000447a:	03079693          	slli	a3,a5,0x30
    8000447e:	92c1                	srli	a3,a3,0x30
    80004480:	4725                	li	a4,9
    80004482:	0ad76f63          	bltu	a4,a3,80004540 <filewrite+0x126>
    80004486:	0792                	slli	a5,a5,0x4
    80004488:	0002a717          	auipc	a4,0x2a
    8000448c:	ce870713          	addi	a4,a4,-792 # 8002e170 <devsw>
    80004490:	97ba                	add	a5,a5,a4
    80004492:	679c                	ld	a5,8(a5)
    80004494:	cbc5                	beqz	a5,80004544 <filewrite+0x12a>
    ret = devsw[f->major].write(1, addr, n);
    80004496:	4505                	li	a0,1
    80004498:	9782                	jalr	a5
    8000449a:	a8b5                	j	80004516 <filewrite+0xfc>
      if(n1 > max)
    8000449c:	2981                	sext.w	s3,s3
      begin_op();
    8000449e:	971ff0ef          	jal	80003e0e <begin_op>
      ilock(f->ip);
    800044a2:	01893503          	ld	a0,24(s2)
    800044a6:	f5dfe0ef          	jal	80003402 <ilock>
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    800044aa:	874e                	mv	a4,s3
    800044ac:	02092683          	lw	a3,32(s2)
    800044b0:	016a0633          	add	a2,s4,s6
    800044b4:	85e2                	mv	a1,s8
    800044b6:	01893503          	ld	a0,24(s2)
    800044ba:	bccff0ef          	jal	80003886 <writei>
    800044be:	84aa                	mv	s1,a0
    800044c0:	00a05763          	blez	a0,800044ce <filewrite+0xb4>
        f->off += r;
    800044c4:	02092783          	lw	a5,32(s2)
    800044c8:	9fa9                	addw	a5,a5,a0
    800044ca:	02f92023          	sw	a5,32(s2)
      iunlock(f->ip);
    800044ce:	01893503          	ld	a0,24(s2)
    800044d2:	fdffe0ef          	jal	800034b0 <iunlock>
      end_op();
    800044d6:	9a9ff0ef          	jal	80003e7e <end_op>

      if(r != n1){
    800044da:	02999563          	bne	s3,s1,80004504 <filewrite+0xea>
        // error from writei
        break;
      }
      i += r;
    800044de:	01448a3b          	addw	s4,s1,s4
    while(i < n){
    800044e2:	015a5963          	bge	s4,s5,800044f4 <filewrite+0xda>
      int n1 = n - i;
    800044e6:	414a87bb          	subw	a5,s5,s4
    800044ea:	89be                	mv	s3,a5
      if(n1 > max)
    800044ec:	fafbd8e3          	bge	s7,a5,8000449c <filewrite+0x82>
    800044f0:	89e6                	mv	s3,s9
    800044f2:	b76d                	j	8000449c <filewrite+0x82>
    800044f4:	64a6                	ld	s1,72(sp)
    800044f6:	79e2                	ld	s3,56(sp)
    800044f8:	6be2                	ld	s7,24(sp)
    800044fa:	6c42                	ld	s8,16(sp)
    800044fc:	6ca2                	ld	s9,8(sp)
    800044fe:	a801                	j	8000450e <filewrite+0xf4>
    int i = 0;
    80004500:	4a01                	li	s4,0
    80004502:	a031                	j	8000450e <filewrite+0xf4>
    80004504:	64a6                	ld	s1,72(sp)
    80004506:	79e2                	ld	s3,56(sp)
    80004508:	6be2                	ld	s7,24(sp)
    8000450a:	6c42                	ld	s8,16(sp)
    8000450c:	6ca2                	ld	s9,8(sp)
    }
    ret = (i == n ? n : -1);
    8000450e:	034a9d63          	bne	s5,s4,80004548 <filewrite+0x12e>
    80004512:	8556                	mv	a0,s5
    80004514:	7a42                	ld	s4,48(sp)
  } else {
    panic("filewrite");
  }

  return ret;
}
    80004516:	60e6                	ld	ra,88(sp)
    80004518:	6446                	ld	s0,80(sp)
    8000451a:	6906                	ld	s2,64(sp)
    8000451c:	7aa2                	ld	s5,40(sp)
    8000451e:	7b02                	ld	s6,32(sp)
    80004520:	6125                	addi	sp,sp,96
    80004522:	8082                	ret
    80004524:	e4a6                	sd	s1,72(sp)
    80004526:	fc4e                	sd	s3,56(sp)
    80004528:	f852                	sd	s4,48(sp)
    8000452a:	ec5e                	sd	s7,24(sp)
    8000452c:	e862                	sd	s8,16(sp)
    8000452e:	e466                	sd	s9,8(sp)
    panic("filewrite");
    80004530:	00003517          	auipc	a0,0x3
    80004534:	1b050513          	addi	a0,a0,432 # 800076e0 <etext+0x6e0>
    80004538:	aecfc0ef          	jal	80000824 <panic>
    return -1;
    8000453c:	557d                	li	a0,-1
}
    8000453e:	8082                	ret
      return -1;
    80004540:	557d                	li	a0,-1
    80004542:	bfd1                	j	80004516 <filewrite+0xfc>
    80004544:	557d                	li	a0,-1
    80004546:	bfc1                	j	80004516 <filewrite+0xfc>
    ret = (i == n ? n : -1);
    80004548:	557d                	li	a0,-1
    8000454a:	7a42                	ld	s4,48(sp)
    8000454c:	b7e9                	j	80004516 <filewrite+0xfc>

000000008000454e <pipealloc>:
  int writeopen;  // write fd is still open
};

int
pipealloc(struct file **f0, struct file **f1)
{
    8000454e:	7179                	addi	sp,sp,-48
    80004550:	f406                	sd	ra,40(sp)
    80004552:	f022                	sd	s0,32(sp)
    80004554:	ec26                	sd	s1,24(sp)
    80004556:	e052                	sd	s4,0(sp)
    80004558:	1800                	addi	s0,sp,48
    8000455a:	84aa                	mv	s1,a0
    8000455c:	8a2e                	mv	s4,a1
  struct pipe *pi;

  pi = 0;
  *f0 = *f1 = 0;
    8000455e:	0005b023          	sd	zero,0(a1)
    80004562:	00053023          	sd	zero,0(a0)
  if((*f0 = filealloc()) == 0 || (*f1 = filealloc()) == 0)
    80004566:	c29ff0ef          	jal	8000418e <filealloc>
    8000456a:	e088                	sd	a0,0(s1)
    8000456c:	c549                	beqz	a0,800045f6 <pipealloc+0xa8>
    8000456e:	c21ff0ef          	jal	8000418e <filealloc>
    80004572:	00aa3023          	sd	a0,0(s4)
    80004576:	cd25                	beqz	a0,800045ee <pipealloc+0xa0>
    80004578:	e84a                	sd	s2,16(sp)
    goto bad;
  if((pi = (struct pipe*)kalloc()) == 0)
    8000457a:	dcafc0ef          	jal	80000b44 <kalloc>
    8000457e:	892a                	mv	s2,a0
    80004580:	c12d                	beqz	a0,800045e2 <pipealloc+0x94>
    80004582:	e44e                	sd	s3,8(sp)
    goto bad;
  pi->readopen = 1;
    80004584:	4985                	li	s3,1
    80004586:	23352023          	sw	s3,544(a0)
  pi->writeopen = 1;
    8000458a:	23352223          	sw	s3,548(a0)
  pi->nwrite = 0;
    8000458e:	20052e23          	sw	zero,540(a0)
  pi->nread = 0;
    80004592:	20052c23          	sw	zero,536(a0)
  initlock(&pi->lock, "pipe");
    80004596:	00003597          	auipc	a1,0x3
    8000459a:	15a58593          	addi	a1,a1,346 # 800076f0 <etext+0x6f0>
    8000459e:	e00fc0ef          	jal	80000b9e <initlock>
  (*f0)->type = FD_PIPE;
    800045a2:	609c                	ld	a5,0(s1)
    800045a4:	0137a023          	sw	s3,0(a5)
  (*f0)->readable = 1;
    800045a8:	609c                	ld	a5,0(s1)
    800045aa:	01378423          	sb	s3,8(a5)
  (*f0)->writable = 0;
    800045ae:	609c                	ld	a5,0(s1)
    800045b0:	000784a3          	sb	zero,9(a5)
  (*f0)->pipe = pi;
    800045b4:	609c                	ld	a5,0(s1)
    800045b6:	0127b823          	sd	s2,16(a5)
  (*f1)->type = FD_PIPE;
    800045ba:	000a3783          	ld	a5,0(s4)
    800045be:	0137a023          	sw	s3,0(a5)
  (*f1)->readable = 0;
    800045c2:	000a3783          	ld	a5,0(s4)
    800045c6:	00078423          	sb	zero,8(a5)
  (*f1)->writable = 1;
    800045ca:	000a3783          	ld	a5,0(s4)
    800045ce:	013784a3          	sb	s3,9(a5)
  (*f1)->pipe = pi;
    800045d2:	000a3783          	ld	a5,0(s4)
    800045d6:	0127b823          	sd	s2,16(a5)
  return 0;
    800045da:	4501                	li	a0,0
    800045dc:	6942                	ld	s2,16(sp)
    800045de:	69a2                	ld	s3,8(sp)
    800045e0:	a01d                	j	80004606 <pipealloc+0xb8>

 bad:
  if(pi)
    kfree((char*)pi);
  if(*f0)
    800045e2:	6088                	ld	a0,0(s1)
    800045e4:	c119                	beqz	a0,800045ea <pipealloc+0x9c>
    800045e6:	6942                	ld	s2,16(sp)
    800045e8:	a029                	j	800045f2 <pipealloc+0xa4>
    800045ea:	6942                	ld	s2,16(sp)
    800045ec:	a029                	j	800045f6 <pipealloc+0xa8>
    800045ee:	6088                	ld	a0,0(s1)
    800045f0:	c10d                	beqz	a0,80004612 <pipealloc+0xc4>
    fileclose(*f0);
    800045f2:	c41ff0ef          	jal	80004232 <fileclose>
  if(*f1)
    800045f6:	000a3783          	ld	a5,0(s4)
    fileclose(*f1);
  return -1;
    800045fa:	557d                	li	a0,-1
  if(*f1)
    800045fc:	c789                	beqz	a5,80004606 <pipealloc+0xb8>
    fileclose(*f1);
    800045fe:	853e                	mv	a0,a5
    80004600:	c33ff0ef          	jal	80004232 <fileclose>
  return -1;
    80004604:	557d                	li	a0,-1
}
    80004606:	70a2                	ld	ra,40(sp)
    80004608:	7402                	ld	s0,32(sp)
    8000460a:	64e2                	ld	s1,24(sp)
    8000460c:	6a02                	ld	s4,0(sp)
    8000460e:	6145                	addi	sp,sp,48
    80004610:	8082                	ret
  return -1;
    80004612:	557d                	li	a0,-1
    80004614:	bfcd                	j	80004606 <pipealloc+0xb8>

0000000080004616 <pipeclose>:

void
pipeclose(struct pipe *pi, int writable)
{
    80004616:	1101                	addi	sp,sp,-32
    80004618:	ec06                	sd	ra,24(sp)
    8000461a:	e822                	sd	s0,16(sp)
    8000461c:	e426                	sd	s1,8(sp)
    8000461e:	e04a                	sd	s2,0(sp)
    80004620:	1000                	addi	s0,sp,32
    80004622:	84aa                	mv	s1,a0
    80004624:	892e                	mv	s2,a1
  acquire(&pi->lock);
    80004626:	e02fc0ef          	jal	80000c28 <acquire>
  if(writable){
    8000462a:	02090763          	beqz	s2,80004658 <pipeclose+0x42>
    pi->writeopen = 0;
    8000462e:	2204a223          	sw	zero,548(s1)
    wakeup(&pi->nread);
    80004632:	21848513          	addi	a0,s1,536
    80004636:	b49fd0ef          	jal	8000217e <wakeup>
  } else {
    pi->readopen = 0;
    wakeup(&pi->nwrite);
  }
  if(pi->readopen == 0 && pi->writeopen == 0){
    8000463a:	2204a783          	lw	a5,544(s1)
    8000463e:	e781                	bnez	a5,80004646 <pipeclose+0x30>
    80004640:	2244a783          	lw	a5,548(s1)
    80004644:	c38d                	beqz	a5,80004666 <pipeclose+0x50>
    release(&pi->lock);
    kfree((char*)pi);
  } else
    release(&pi->lock);
    80004646:	8526                	mv	a0,s1
    80004648:	e74fc0ef          	jal	80000cbc <release>
}
    8000464c:	60e2                	ld	ra,24(sp)
    8000464e:	6442                	ld	s0,16(sp)
    80004650:	64a2                	ld	s1,8(sp)
    80004652:	6902                	ld	s2,0(sp)
    80004654:	6105                	addi	sp,sp,32
    80004656:	8082                	ret
    pi->readopen = 0;
    80004658:	2204a023          	sw	zero,544(s1)
    wakeup(&pi->nwrite);
    8000465c:	21c48513          	addi	a0,s1,540
    80004660:	b1ffd0ef          	jal	8000217e <wakeup>
    80004664:	bfd9                	j	8000463a <pipeclose+0x24>
    release(&pi->lock);
    80004666:	8526                	mv	a0,s1
    80004668:	e54fc0ef          	jal	80000cbc <release>
    kfree((char*)pi);
    8000466c:	8526                	mv	a0,s1
    8000466e:	beefc0ef          	jal	80000a5c <kfree>
    80004672:	bfe9                	j	8000464c <pipeclose+0x36>

0000000080004674 <pipewrite>:

int
pipewrite(struct pipe *pi, uint64 addr, int n)
{
    80004674:	7159                	addi	sp,sp,-112
    80004676:	f486                	sd	ra,104(sp)
    80004678:	f0a2                	sd	s0,96(sp)
    8000467a:	eca6                	sd	s1,88(sp)
    8000467c:	e8ca                	sd	s2,80(sp)
    8000467e:	e4ce                	sd	s3,72(sp)
    80004680:	e0d2                	sd	s4,64(sp)
    80004682:	fc56                	sd	s5,56(sp)
    80004684:	1880                	addi	s0,sp,112
    80004686:	84aa                	mv	s1,a0
    80004688:	8aae                	mv	s5,a1
    8000468a:	8a32                	mv	s4,a2
  int i = 0;
  struct proc *pr = myproc();
    8000468c:	ca8fd0ef          	jal	80001b34 <myproc>
    80004690:	89aa                	mv	s3,a0

  acquire(&pi->lock);
    80004692:	8526                	mv	a0,s1
    80004694:	d94fc0ef          	jal	80000c28 <acquire>
  while(i < n){
    80004698:	0d405263          	blez	s4,8000475c <pipewrite+0xe8>
    8000469c:	f85a                	sd	s6,48(sp)
    8000469e:	f45e                	sd	s7,40(sp)
    800046a0:	f062                	sd	s8,32(sp)
    800046a2:	ec66                	sd	s9,24(sp)
    800046a4:	e86a                	sd	s10,16(sp)
  int i = 0;
    800046a6:	4901                	li	s2,0
    if(pi->nwrite == pi->nread + PIPESIZE){ //DOC: pipewrite-full
      wakeup(&pi->nread);
      sleep(&pi->nwrite, &pi->lock);
    } else {
      char ch;
      if(copyin(pr->pagetable, &ch, addr + i, 1) == -1)
    800046a8:	f9f40c13          	addi	s8,s0,-97
    800046ac:	4b85                	li	s7,1
    800046ae:	5b7d                	li	s6,-1
      wakeup(&pi->nread);
    800046b0:	21848d13          	addi	s10,s1,536
      sleep(&pi->nwrite, &pi->lock);
    800046b4:	21c48c93          	addi	s9,s1,540
    800046b8:	a82d                	j	800046f2 <pipewrite+0x7e>
      release(&pi->lock);
    800046ba:	8526                	mv	a0,s1
    800046bc:	e00fc0ef          	jal	80000cbc <release>
      return -1;
    800046c0:	597d                	li	s2,-1
    800046c2:	7b42                	ld	s6,48(sp)
    800046c4:	7ba2                	ld	s7,40(sp)
    800046c6:	7c02                	ld	s8,32(sp)
    800046c8:	6ce2                	ld	s9,24(sp)
    800046ca:	6d42                	ld	s10,16(sp)
  }
  wakeup(&pi->nread);
  release(&pi->lock);

  return i;
}
    800046cc:	854a                	mv	a0,s2
    800046ce:	70a6                	ld	ra,104(sp)
    800046d0:	7406                	ld	s0,96(sp)
    800046d2:	64e6                	ld	s1,88(sp)
    800046d4:	6946                	ld	s2,80(sp)
    800046d6:	69a6                	ld	s3,72(sp)
    800046d8:	6a06                	ld	s4,64(sp)
    800046da:	7ae2                	ld	s5,56(sp)
    800046dc:	6165                	addi	sp,sp,112
    800046de:	8082                	ret
      wakeup(&pi->nread);
    800046e0:	856a                	mv	a0,s10
    800046e2:	a9dfd0ef          	jal	8000217e <wakeup>
      sleep(&pi->nwrite, &pi->lock);
    800046e6:	85a6                	mv	a1,s1
    800046e8:	8566                	mv	a0,s9
    800046ea:	a49fd0ef          	jal	80002132 <sleep>
  while(i < n){
    800046ee:	05495a63          	bge	s2,s4,80004742 <pipewrite+0xce>
    if(pi->readopen == 0 || killed(pr)){
    800046f2:	2204a783          	lw	a5,544(s1)
    800046f6:	d3f1                	beqz	a5,800046ba <pipewrite+0x46>
    800046f8:	854e                	mv	a0,s3
    800046fa:	c75fd0ef          	jal	8000236e <killed>
    800046fe:	fd55                	bnez	a0,800046ba <pipewrite+0x46>
    if(pi->nwrite == pi->nread + PIPESIZE){ //DOC: pipewrite-full
    80004700:	2184a783          	lw	a5,536(s1)
    80004704:	21c4a703          	lw	a4,540(s1)
    80004708:	2007879b          	addiw	a5,a5,512
    8000470c:	fcf70ae3          	beq	a4,a5,800046e0 <pipewrite+0x6c>
      if(copyin(pr->pagetable, &ch, addr + i, 1) == -1)
    80004710:	86de                	mv	a3,s7
    80004712:	01590633          	add	a2,s2,s5
    80004716:	85e2                	mv	a1,s8
    80004718:	0509b503          	ld	a0,80(s3)
    8000471c:	ff7fc0ef          	jal	80001712 <copyin>
    80004720:	05650063          	beq	a0,s6,80004760 <pipewrite+0xec>
      pi->data[pi->nwrite++ % PIPESIZE] = ch;
    80004724:	21c4a783          	lw	a5,540(s1)
    80004728:	0017871b          	addiw	a4,a5,1
    8000472c:	20e4ae23          	sw	a4,540(s1)
    80004730:	1ff7f793          	andi	a5,a5,511
    80004734:	97a6                	add	a5,a5,s1
    80004736:	f9f44703          	lbu	a4,-97(s0)
    8000473a:	00e78c23          	sb	a4,24(a5)
      i++;
    8000473e:	2905                	addiw	s2,s2,1
    80004740:	b77d                	j	800046ee <pipewrite+0x7a>
    80004742:	7b42                	ld	s6,48(sp)
    80004744:	7ba2                	ld	s7,40(sp)
    80004746:	7c02                	ld	s8,32(sp)
    80004748:	6ce2                	ld	s9,24(sp)
    8000474a:	6d42                	ld	s10,16(sp)
  wakeup(&pi->nread);
    8000474c:	21848513          	addi	a0,s1,536
    80004750:	a2ffd0ef          	jal	8000217e <wakeup>
  release(&pi->lock);
    80004754:	8526                	mv	a0,s1
    80004756:	d66fc0ef          	jal	80000cbc <release>
  return i;
    8000475a:	bf8d                	j	800046cc <pipewrite+0x58>
  int i = 0;
    8000475c:	4901                	li	s2,0
    8000475e:	b7fd                	j	8000474c <pipewrite+0xd8>
    80004760:	7b42                	ld	s6,48(sp)
    80004762:	7ba2                	ld	s7,40(sp)
    80004764:	7c02                	ld	s8,32(sp)
    80004766:	6ce2                	ld	s9,24(sp)
    80004768:	6d42                	ld	s10,16(sp)
    8000476a:	b7cd                	j	8000474c <pipewrite+0xd8>

000000008000476c <piperead>:

int
piperead(struct pipe *pi, uint64 addr, int n)
{
    8000476c:	711d                	addi	sp,sp,-96
    8000476e:	ec86                	sd	ra,88(sp)
    80004770:	e8a2                	sd	s0,80(sp)
    80004772:	e4a6                	sd	s1,72(sp)
    80004774:	e0ca                	sd	s2,64(sp)
    80004776:	fc4e                	sd	s3,56(sp)
    80004778:	f852                	sd	s4,48(sp)
    8000477a:	f456                	sd	s5,40(sp)
    8000477c:	1080                	addi	s0,sp,96
    8000477e:	84aa                	mv	s1,a0
    80004780:	892e                	mv	s2,a1
    80004782:	8ab2                	mv	s5,a2
  int i;
  struct proc *pr = myproc();
    80004784:	bb0fd0ef          	jal	80001b34 <myproc>
    80004788:	8a2a                	mv	s4,a0
  char ch;

  acquire(&pi->lock);
    8000478a:	8526                	mv	a0,s1
    8000478c:	c9cfc0ef          	jal	80000c28 <acquire>
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    80004790:	2184a703          	lw	a4,536(s1)
    80004794:	21c4a783          	lw	a5,540(s1)
    if(killed(pr)){
      release(&pi->lock);
      return -1;
    }
    sleep(&pi->nread, &pi->lock); //DOC: piperead-sleep
    80004798:	21848993          	addi	s3,s1,536
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    8000479c:	02f71763          	bne	a4,a5,800047ca <piperead+0x5e>
    800047a0:	2244a783          	lw	a5,548(s1)
    800047a4:	cf85                	beqz	a5,800047dc <piperead+0x70>
    if(killed(pr)){
    800047a6:	8552                	mv	a0,s4
    800047a8:	bc7fd0ef          	jal	8000236e <killed>
    800047ac:	e11d                	bnez	a0,800047d2 <piperead+0x66>
    sleep(&pi->nread, &pi->lock); //DOC: piperead-sleep
    800047ae:	85a6                	mv	a1,s1
    800047b0:	854e                	mv	a0,s3
    800047b2:	981fd0ef          	jal	80002132 <sleep>
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    800047b6:	2184a703          	lw	a4,536(s1)
    800047ba:	21c4a783          	lw	a5,540(s1)
    800047be:	fef701e3          	beq	a4,a5,800047a0 <piperead+0x34>
    800047c2:	f05a                	sd	s6,32(sp)
    800047c4:	ec5e                	sd	s7,24(sp)
    800047c6:	e862                	sd	s8,16(sp)
    800047c8:	a829                	j	800047e2 <piperead+0x76>
    800047ca:	f05a                	sd	s6,32(sp)
    800047cc:	ec5e                	sd	s7,24(sp)
    800047ce:	e862                	sd	s8,16(sp)
    800047d0:	a809                	j	800047e2 <piperead+0x76>
      release(&pi->lock);
    800047d2:	8526                	mv	a0,s1
    800047d4:	ce8fc0ef          	jal	80000cbc <release>
      return -1;
    800047d8:	59fd                	li	s3,-1
    800047da:	a0a5                	j	80004842 <piperead+0xd6>
    800047dc:	f05a                	sd	s6,32(sp)
    800047de:	ec5e                	sd	s7,24(sp)
    800047e0:	e862                	sd	s8,16(sp)
  }
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    800047e2:	4981                	li	s3,0
    if(pi->nread == pi->nwrite)
      break;
    ch = pi->data[pi->nread % PIPESIZE];
    if(copyout(pr->pagetable, addr + i, &ch, 1) == -1) {
    800047e4:	faf40c13          	addi	s8,s0,-81
    800047e8:	4b85                	li	s7,1
    800047ea:	5b7d                	li	s6,-1
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    800047ec:	05505163          	blez	s5,8000482e <piperead+0xc2>
    if(pi->nread == pi->nwrite)
    800047f0:	2184a783          	lw	a5,536(s1)
    800047f4:	21c4a703          	lw	a4,540(s1)
    800047f8:	02f70b63          	beq	a4,a5,8000482e <piperead+0xc2>
    ch = pi->data[pi->nread % PIPESIZE];
    800047fc:	1ff7f793          	andi	a5,a5,511
    80004800:	97a6                	add	a5,a5,s1
    80004802:	0187c783          	lbu	a5,24(a5)
    80004806:	faf407a3          	sb	a5,-81(s0)
    if(copyout(pr->pagetable, addr + i, &ch, 1) == -1) {
    8000480a:	86de                	mv	a3,s7
    8000480c:	8662                	mv	a2,s8
    8000480e:	85ca                	mv	a1,s2
    80004810:	050a3503          	ld	a0,80(s4)
    80004814:	e41fc0ef          	jal	80001654 <copyout>
    80004818:	03650f63          	beq	a0,s6,80004856 <piperead+0xea>
      if(i == 0)
        i = -1;
      break;
    }
    pi->nread++;
    8000481c:	2184a783          	lw	a5,536(s1)
    80004820:	2785                	addiw	a5,a5,1
    80004822:	20f4ac23          	sw	a5,536(s1)
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    80004826:	2985                	addiw	s3,s3,1
    80004828:	0905                	addi	s2,s2,1
    8000482a:	fd3a93e3          	bne	s5,s3,800047f0 <piperead+0x84>
  }
  wakeup(&pi->nwrite);  //DOC: piperead-wakeup
    8000482e:	21c48513          	addi	a0,s1,540
    80004832:	94dfd0ef          	jal	8000217e <wakeup>
  release(&pi->lock);
    80004836:	8526                	mv	a0,s1
    80004838:	c84fc0ef          	jal	80000cbc <release>
    8000483c:	7b02                	ld	s6,32(sp)
    8000483e:	6be2                	ld	s7,24(sp)
    80004840:	6c42                	ld	s8,16(sp)
  return i;
}
    80004842:	854e                	mv	a0,s3
    80004844:	60e6                	ld	ra,88(sp)
    80004846:	6446                	ld	s0,80(sp)
    80004848:	64a6                	ld	s1,72(sp)
    8000484a:	6906                	ld	s2,64(sp)
    8000484c:	79e2                	ld	s3,56(sp)
    8000484e:	7a42                	ld	s4,48(sp)
    80004850:	7aa2                	ld	s5,40(sp)
    80004852:	6125                	addi	sp,sp,96
    80004854:	8082                	ret
      if(i == 0)
    80004856:	fc099ce3          	bnez	s3,8000482e <piperead+0xc2>
        i = -1;
    8000485a:	89aa                	mv	s3,a0
    8000485c:	bfc9                	j	8000482e <piperead+0xc2>

000000008000485e <flags2perm>:

//static int loadseg(pde_t *, uint64, struct inode *, uint, uint);

// map ELF permissions to PTE permission bits.
int flags2perm(int flags)
{
    8000485e:	1141                	addi	sp,sp,-16
    80004860:	e406                	sd	ra,8(sp)
    80004862:	e022                	sd	s0,0(sp)
    80004864:	0800                	addi	s0,sp,16
    80004866:	87aa                	mv	a5,a0
    int perm = 0;
    if(flags & 0x1)
    80004868:	0035151b          	slliw	a0,a0,0x3
    8000486c:	8921                	andi	a0,a0,8
      perm = PTE_X;
    if(flags & 0x2)
    8000486e:	8b89                	andi	a5,a5,2
    80004870:	c399                	beqz	a5,80004876 <flags2perm+0x18>
      perm |= PTE_W;
    80004872:	00456513          	ori	a0,a0,4
    return perm;
}
    80004876:	60a2                	ld	ra,8(sp)
    80004878:	6402                	ld	s0,0(sp)
    8000487a:	0141                	addi	sp,sp,16
    8000487c:	8082                	ret

000000008000487e <kexec>:
//
// the implementation of the exec() system call
//
int
kexec(char *path, char **argv)
{
    8000487e:	de010113          	addi	sp,sp,-544
    80004882:	20113c23          	sd	ra,536(sp)
    80004886:	20813823          	sd	s0,528(sp)
    8000488a:	20913423          	sd	s1,520(sp)
    8000488e:	21213023          	sd	s2,512(sp)
    80004892:	ebe2                	sd	s8,464(sp)
    80004894:	e7e6                	sd	s9,456(sp)
    80004896:	1400                	addi	s0,sp,544
    80004898:	84aa                	mv	s1,a0
    8000489a:	8caa                	mv	s9,a0
    8000489c:	8c2e                	mv	s8,a1
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
  struct elfhdr elf;
  struct inode *ip;
  struct proghdr ph;
  pagetable_t pagetable = 0, oldpagetable;
  struct proc *p = myproc(); // this is the access to the process information
    8000489e:	a96fd0ef          	jal	80001b34 <myproc>
    800048a2:	892a                	mv	s2,a0
  uint64 data_start = 0, data_end = 0;
  uint64 heap_start = 0, stack_top = 0;
//############## LLM Generated Code Ends ################


  begin_op();
    800048a4:	d6aff0ef          	jal	80003e0e <begin_op>

  // Open the executable file.
  if((ip = namei(path)) == 0){
    800048a8:	8526                	mv	a0,s1
    800048aa:	b86ff0ef          	jal	80003c30 <namei>
    800048ae:	cd21                	beqz	a0,80004906 <kexec+0x88>
    800048b0:	84aa                	mv	s1,a0
    end_op();
    return -1;
  }
  ilock(ip);
    800048b2:	b51fe0ef          	jal	80003402 <ilock>

  // Read the ELF header.
  if(readi(ip, 0, (uint64)&elf, 0, sizeof(elf)) != sizeof(elf))
    800048b6:	04000713          	li	a4,64
    800048ba:	4681                	li	a3,0
    800048bc:	e5040613          	addi	a2,s0,-432
    800048c0:	4581                	li	a1,0
    800048c2:	8526                	mv	a0,s1
    800048c4:	ed1fe0ef          	jal	80003794 <readi>
    800048c8:	04000793          	li	a5,64
    800048cc:	00f51a63          	bne	a0,a5,800048e0 <kexec+0x62>
    goto bad;

  // Is this really an ELF file?
  if(elf.magic != ELF_MAGIC)
    800048d0:	e5042703          	lw	a4,-432(s0)
    800048d4:	464c47b7          	lui	a5,0x464c4
    800048d8:	57f78793          	addi	a5,a5,1407 # 464c457f <_entry-0x39b3ba81>
    800048dc:	02f70963          	beq	a4,a5,8000490e <kexec+0x90>

bad:
  if(pagetable)
    proc_freepagetable(pagetable, sz);
  if(ip){
    iunlockput(ip);
    800048e0:	8526                	mv	a0,s1
    800048e2:	d2dfe0ef          	jal	8000360e <iunlockput>
    end_op();
    800048e6:	d98ff0ef          	jal	80003e7e <end_op>
  }
  return -1;
    800048ea:	557d                	li	a0,-1
}
    800048ec:	21813083          	ld	ra,536(sp)
    800048f0:	21013403          	ld	s0,528(sp)
    800048f4:	20813483          	ld	s1,520(sp)
    800048f8:	20013903          	ld	s2,512(sp)
    800048fc:	6c5e                	ld	s8,464(sp)
    800048fe:	6cbe                	ld	s9,456(sp)
    80004900:	22010113          	addi	sp,sp,544
    80004904:	8082                	ret
    end_op();
    80004906:	d78ff0ef          	jal	80003e7e <end_op>
    return -1;
    8000490a:	557d                	li	a0,-1
    8000490c:	b7c5                	j	800048ec <kexec+0x6e>
  if((pagetable = proc_pagetable(p)) == 0)
    8000490e:	854a                	mv	a0,s2
    80004910:	b2efd0ef          	jal	80001c3e <proc_pagetable>
    80004914:	dea43823          	sd	a0,-528(s0)
    80004918:	d561                	beqz	a0,800048e0 <kexec+0x62>
    8000491a:	ffce                	sd	s3,504(sp)
    8000491c:	fbd2                	sd	s4,496(sp)
    8000491e:	f7d6                	sd	s5,488(sp)
    80004920:	f3da                	sd	s6,480(sp)
    80004922:	efde                	sd	s7,472(sp)
    80004924:	e3ea                	sd	s10,448(sp)
    80004926:	ff6e                	sd	s11,440(sp)
  p->num_proghdrs = 0;
    80004928:	4e092c23          	sw	zero,1272(s2)
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    8000492c:	e8845783          	lhu	a5,-376(s0)
    80004930:	c7fd                	beqz	a5,80004a1e <kexec+0x1a0>
    80004932:	e7042683          	lw	a3,-400(s0)
  uint64 data_start = 0, data_end = 0;
    80004936:	de043c23          	sd	zero,-520(s0)
    8000493a:	e0043423          	sd	zero,-504(s0)
  uint64 text_start = 0, text_end = 0;
    8000493e:	e0043023          	sd	zero,-512(s0)
    80004942:	4d81                	li	s11,0
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    80004944:	4b81                	li	s7,0
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    80004946:	4981                	li	s3,0
    if(readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
    80004948:	03800a13          	li	s4,56
    if(ph.type == ELF_PROG_LOAD) {
    8000494c:	4b05                	li	s6,1
    if(ph.vaddr % PGSIZE != 0)
    8000494e:	6785                	lui	a5,0x1
    80004950:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    80004952:	8d3e                	mv	s10,a5
    80004954:	a005                	j	80004974 <kexec+0xf6>
        if (data_start == 0) data_start = ph.vaddr;
    80004956:	e0843703          	ld	a4,-504(s0)
    8000495a:	cf4d                	beqz	a4,80004a14 <kexec+0x196>
        data_end = ph.vaddr + ph.memsz;
    8000495c:	def43c23          	sd	a5,-520(s0)
    if(ph.vaddr + ph.memsz > sz) // this allocates the total size of the program to allow it to increase to the necessary size and let a handler take care of the rest
    80004960:	00fbf363          	bgeu	s7,a5,80004966 <kexec+0xe8>
    80004964:	8bbe                	mv	s7,a5
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    80004966:	2985                	addiw	s3,s3,1
    80004968:	038a869b          	addiw	a3,s5,56
    8000496c:	e8845783          	lhu	a5,-376(s0)
    80004970:	0af9df63          	bge	s3,a5,80004a2e <kexec+0x1b0>
    if(readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
    80004974:	8ab6                	mv	s5,a3
    80004976:	8752                	mv	a4,s4
    80004978:	e1840613          	addi	a2,s0,-488
    8000497c:	4581                	li	a1,0
    8000497e:	8526                	mv	a0,s1
    80004980:	e15fe0ef          	jal	80003794 <readi>
    80004984:	27451863          	bne	a0,s4,80004bf4 <kexec+0x376>
    if(ph.type == ELF_PROG_LOAD) {
    80004988:	e1842783          	lw	a5,-488(s0)
    8000498c:	fd679de3          	bne	a5,s6,80004966 <kexec+0xe8>
        if(p->num_proghdrs >= 16) { // Safety check against too many segments
    80004990:	4f892683          	lw	a3,1272(s2)
    80004994:	47bd                	li	a5,15
    80004996:	24d7cf63          	blt	a5,a3,80004bf4 <kexec+0x376>
        p->proghdrs[p->num_proghdrs] = ph;
    8000499a:	00369793          	slli	a5,a3,0x3
    8000499e:	8f95                	sub	a5,a5,a3
    800049a0:	078e                	slli	a5,a5,0x3
    800049a2:	97ca                	add	a5,a5,s2
    800049a4:	e3843603          	ld	a2,-456(s0)
    800049a8:	e4043703          	ld	a4,-448(s0)
    800049ac:	e1843583          	ld	a1,-488(s0)
    800049b0:	16b7bc23          	sd	a1,376(a5)
    800049b4:	e2043583          	ld	a1,-480(s0)
    800049b8:	18b7b023          	sd	a1,384(a5)
    800049bc:	e2843583          	ld	a1,-472(s0)
    800049c0:	18b7b423          	sd	a1,392(a5)
    800049c4:	e3043583          	ld	a1,-464(s0)
    800049c8:	18b7b823          	sd	a1,400(a5)
    800049cc:	18c7bc23          	sd	a2,408(a5)
    800049d0:	1ae7b023          	sd	a4,416(a5)
    800049d4:	e4843583          	ld	a1,-440(s0)
    800049d8:	1ab7b423          	sd	a1,424(a5)
        p->num_proghdrs++;
    800049dc:	2685                	addiw	a3,a3,1
    800049de:	4ed92c23          	sw	a3,1272(s2)
    if(ph.memsz < ph.filesz)
    800049e2:	20c76963          	bltu	a4,a2,80004bf4 <kexec+0x376>
    if(ph.vaddr + ph.memsz < ph.vaddr)
    800049e6:	e2843683          	ld	a3,-472(s0)
    800049ea:	00d707b3          	add	a5,a4,a3
    800049ee:	20d7e363          	bltu	a5,a3,80004bf4 <kexec+0x376>
    if(ph.vaddr % PGSIZE != 0)
    800049f2:	01a6f733          	and	a4,a3,s10
    800049f6:	1e071f63          	bnez	a4,80004bf4 <kexec+0x376>
    if (ph.flags & ELF_PROG_FLAG_EXEC) { // Text segment
    800049fa:	e1c42703          	lw	a4,-484(s0)
    800049fe:	8b05                	andi	a4,a4,1
    80004a00:	db39                	beqz	a4,80004956 <kexec+0xd8>
        if (text_start == 0) text_start = ph.vaddr;
    80004a02:	000d8563          	beqz	s11,80004a0c <kexec+0x18e>
        text_end = ph.vaddr + ph.memsz;
    80004a06:	e0f43023          	sd	a5,-512(s0)
    80004a0a:	bf99                	j	80004960 <kexec+0xe2>
    80004a0c:	e0f43023          	sd	a5,-512(s0)
        if (text_start == 0) text_start = ph.vaddr;
    80004a10:	8db6                	mv	s11,a3
    80004a12:	b7b9                	j	80004960 <kexec+0xe2>
        data_end = ph.vaddr + ph.memsz;
    80004a14:	def43c23          	sd	a5,-520(s0)
        if (data_start == 0) data_start = ph.vaddr;
    80004a18:	e0d43423          	sd	a3,-504(s0)
    80004a1c:	b791                	j	80004960 <kexec+0xe2>
  uint64 data_start = 0, data_end = 0;
    80004a1e:	de043c23          	sd	zero,-520(s0)
    80004a22:	e0043423          	sd	zero,-504(s0)
  uint64 text_start = 0, text_end = 0;
    80004a26:	e0043023          	sd	zero,-512(s0)
    80004a2a:	4d81                	li	s11,0
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    80004a2c:	4b81                	li	s7,0
  p->exe_inode = idup(ip); // store the metadata for future usage
    80004a2e:	8526                	mv	a0,s1
    80004a30:	99dfe0ef          	jal	800033cc <idup>
    80004a34:	16a93423          	sd	a0,360(s2)
  iunlockput(ip);
    80004a38:	8526                	mv	a0,s1
    80004a3a:	bd5fe0ef          	jal	8000360e <iunlockput>
  end_op();
    80004a3e:	c40ff0ef          	jal	80003e7e <end_op>
  p = myproc();
    80004a42:	8f2fd0ef          	jal	80001b34 <myproc>
    80004a46:	dea43423          	sd	a0,-536(s0)
  uint64 oldsz = p->sz;
    80004a4a:	653c                	ld	a5,72(a0)
    80004a4c:	def43023          	sd	a5,-544(s0)
  sz = PGROUNDUP(sz);
    80004a50:	6905                	lui	s2,0x1
    80004a52:	197d                	addi	s2,s2,-1 # fff <_entry-0x7ffff001>
    80004a54:	995e                	add	s2,s2,s7
    80004a56:	77fd                	lui	a5,0xfffff
    80004a58:	00f97933          	and	s2,s2,a5
  if((sz1 = uvmalloc(pagetable, sz, sz + (USERSTACK+1)*PGSIZE, PTE_W)) == 0)
    80004a5c:	4691                	li	a3,4
    80004a5e:	6609                	lui	a2,0x2
    80004a60:	964a                	add	a2,a2,s2
    80004a62:	85ca                	mv	a1,s2
    80004a64:	df043483          	ld	s1,-528(s0)
    80004a68:	8526                	mv	a0,s1
    80004a6a:	893fc0ef          	jal	800012fc <uvmalloc>
    80004a6e:	8d2a                	mv	s10,a0
    80004a70:	ed19                	bnez	a0,80004a8e <kexec+0x210>
    proc_freepagetable(pagetable, sz);
    80004a72:	85ca                	mv	a1,s2
    80004a74:	df043503          	ld	a0,-528(s0)
    80004a78:	a4afd0ef          	jal	80001cc2 <proc_freepagetable>
  return -1;
    80004a7c:	557d                	li	a0,-1
    80004a7e:	79fe                	ld	s3,504(sp)
    80004a80:	7a5e                	ld	s4,496(sp)
    80004a82:	7abe                	ld	s5,488(sp)
    80004a84:	7b1e                	ld	s6,480(sp)
    80004a86:	6bfe                	ld	s7,472(sp)
    80004a88:	6d1e                	ld	s10,448(sp)
    80004a8a:	7dfa                	ld	s11,440(sp)
    80004a8c:	b585                	j	800048ec <kexec+0x6e>
  uvmclear(pagetable, sz-(USERSTACK+1)*PGSIZE);
    80004a8e:	75f9                	lui	a1,0xffffe
    80004a90:	892a                	mv	s2,a0
    80004a92:	95aa                	add	a1,a1,a0
    80004a94:	8526                	mv	a0,s1
    80004a96:	a39fc0ef          	jal	800014ce <uvmclear>
  stackbase = sp - USERSTACK*PGSIZE;
    80004a9a:	800d0a13          	addi	s4,s10,-2048
    80004a9e:	800a0a13          	addi	s4,s4,-2048
  for(argc = 0; argv[argc]; argc++) {
    80004aa2:	000c3503          	ld	a0,0(s8)
    80004aa6:	4481                	li	s1,0
    ustack[argc] = sp;
    80004aa8:	e9040a93          	addi	s5,s0,-368
    if(argc >= MAXARG)
    80004aac:	02000b13          	li	s6,32
  for(argc = 0; argv[argc]; argc++) {
    80004ab0:	c931                	beqz	a0,80004b04 <kexec+0x286>
    sp -= strlen(argv[argc]) + 1;
    80004ab2:	bd0fc0ef          	jal	80000e82 <strlen>
    80004ab6:	2505                	addiw	a0,a0,1
    80004ab8:	40a90533          	sub	a0,s2,a0
    sp -= sp % 16; // riscv sp must be 16-byte aligned
    80004abc:	ff057913          	andi	s2,a0,-16
    if(sp < stackbase)
    80004ac0:	15496763          	bltu	s2,s4,80004c0e <kexec+0x390>
    if(copyout(pagetable, sp, argv[argc], strlen(argv[argc]) + 1) < 0)
    80004ac4:	8be2                	mv	s7,s8
    80004ac6:	000c3983          	ld	s3,0(s8)
    80004aca:	854e                	mv	a0,s3
    80004acc:	bb6fc0ef          	jal	80000e82 <strlen>
    80004ad0:	0015069b          	addiw	a3,a0,1
    80004ad4:	864e                	mv	a2,s3
    80004ad6:	85ca                	mv	a1,s2
    80004ad8:	df043503          	ld	a0,-528(s0)
    80004adc:	b79fc0ef          	jal	80001654 <copyout>
    80004ae0:	12054963          	bltz	a0,80004c12 <kexec+0x394>
    ustack[argc] = sp;
    80004ae4:	00349793          	slli	a5,s1,0x3
    80004ae8:	97d6                	add	a5,a5,s5
    80004aea:	0127b023          	sd	s2,0(a5) # fffffffffffff000 <end+0xffffffff7ffcfcf8>
  for(argc = 0; argv[argc]; argc++) {
    80004aee:	0485                	addi	s1,s1,1
    80004af0:	008c0793          	addi	a5,s8,8
    80004af4:	8c3e                	mv	s8,a5
    80004af6:	008bb503          	ld	a0,8(s7)
    80004afa:	c509                	beqz	a0,80004b04 <kexec+0x286>
    if(argc >= MAXARG)
    80004afc:	fb649be3          	bne	s1,s6,80004ab2 <kexec+0x234>
  sz = sz1;
    80004b00:	896a                	mv	s2,s10
    80004b02:	bf85                	j	80004a72 <kexec+0x1f4>
  ustack[argc] = 0;
    80004b04:	00349793          	slli	a5,s1,0x3
    80004b08:	fc078793          	addi	a5,a5,-64
    80004b0c:	fd040713          	addi	a4,s0,-48
    80004b10:	97ba                	add	a5,a5,a4
    80004b12:	f007b023          	sd	zero,-256(a5)
  sp -= (argc+1) * sizeof(uint64);
    80004b16:	00349693          	slli	a3,s1,0x3
    80004b1a:	06a1                	addi	a3,a3,8
    80004b1c:	40d90933          	sub	s2,s2,a3
  sp -= sp % 16;
    80004b20:	ff097993          	andi	s3,s2,-16
  sz = sz1;
    80004b24:	896a                	mv	s2,s10
  if(sp < stackbase)
    80004b26:	f549e6e3          	bltu	s3,s4,80004a72 <kexec+0x1f4>
  if(copyout(pagetable, sp, (char *)ustack, (argc+1)*sizeof(uint64)) < 0)
    80004b2a:	e9040613          	addi	a2,s0,-368
    80004b2e:	85ce                	mv	a1,s3
    80004b30:	df043503          	ld	a0,-528(s0)
    80004b34:	b21fc0ef          	jal	80001654 <copyout>
    80004b38:	f2054de3          	bltz	a0,80004a72 <kexec+0x1f4>
  p->trapframe->a1 = sp;
    80004b3c:	de843783          	ld	a5,-536(s0)
    80004b40:	6fbc                	ld	a5,88(a5)
    80004b42:	0737bc23          	sd	s3,120(a5)
  for(last=s=path; *s; s++)
    80004b46:	000cc703          	lbu	a4,0(s9)
    80004b4a:	cf11                	beqz	a4,80004b66 <kexec+0x2e8>
    80004b4c:	001c8793          	addi	a5,s9,1
    if(*s == '/')
    80004b50:	02f00693          	li	a3,47
    80004b54:	a029                	j	80004b5e <kexec+0x2e0>
  for(last=s=path; *s; s++)
    80004b56:	0785                	addi	a5,a5,1
    80004b58:	fff7c703          	lbu	a4,-1(a5)
    80004b5c:	c709                	beqz	a4,80004b66 <kexec+0x2e8>
    if(*s == '/')
    80004b5e:	fed71ce3          	bne	a4,a3,80004b56 <kexec+0x2d8>
      last = s+1;
    80004b62:	8cbe                	mv	s9,a5
    80004b64:	bfcd                	j	80004b56 <kexec+0x2d8>
  safestrcpy(p->name, last, sizeof(p->name));
    80004b66:	4641                	li	a2,16
    80004b68:	85e6                	mv	a1,s9
    80004b6a:	de843783          	ld	a5,-536(s0)
    80004b6e:	15878513          	addi	a0,a5,344
    80004b72:	adafc0ef          	jal	80000e4c <safestrcpy>
  heap_start = PGROUNDUP(data_end > text_end ? data_end : text_end);
    80004b76:	e0043703          	ld	a4,-512(s0)
    80004b7a:	87ba                	mv	a5,a4
    80004b7c:	df843683          	ld	a3,-520(s0)
    80004b80:	00d77363          	bgeu	a4,a3,80004b86 <kexec+0x308>
    80004b84:	87b6                	mv	a5,a3
    80004b86:	6705                	lui	a4,0x1
    80004b88:	177d                	addi	a4,a4,-1 # fff <_entry-0x7ffff001>
    80004b8a:	97ba                	add	a5,a5,a4
printf("[pid %d] INIT-LAZYMAP text=[0x%lx,0x%lx) data=[0x%lx,0x%lx) heap_start=0x%lx stack_top=0x%lx\n",
    80004b8c:	88ea                	mv	a7,s10
    80004b8e:	787d                	lui	a6,0xfffff
    80004b90:	0107f833          	and	a6,a5,a6
    80004b94:	df843783          	ld	a5,-520(s0)
    80004b98:	e0843703          	ld	a4,-504(s0)
    80004b9c:	e0043683          	ld	a3,-512(s0)
    80004ba0:	866e                	mv	a2,s11
    80004ba2:	de843903          	ld	s2,-536(s0)
    80004ba6:	03092583          	lw	a1,48(s2)
    80004baa:	00003517          	auipc	a0,0x3
    80004bae:	b4e50513          	addi	a0,a0,-1202 # 800076f8 <etext+0x6f8>
    80004bb2:	949fb0ef          	jal	800004fa <printf>
  oldpagetable = p->pagetable;
    80004bb6:	05093503          	ld	a0,80(s2)
  p->pagetable = pagetable;
    80004bba:	df043703          	ld	a4,-528(s0)
    80004bbe:	04e93823          	sd	a4,80(s2)
  p->sz = sz;
    80004bc2:	05a93423          	sd	s10,72(s2)
  p->trapframe->epc = elf.entry;  // initial program counter = ulib.c:start()
    80004bc6:	05893783          	ld	a5,88(s2)
    80004bca:	e6843703          	ld	a4,-408(s0)
    80004bce:	ef98                	sd	a4,24(a5)
  p->trapframe->sp = sp; // initial stack pointer
    80004bd0:	05893783          	ld	a5,88(s2)
    80004bd4:	0337b823          	sd	s3,48(a5)
  proc_freepagetable(oldpagetable, oldsz);
    80004bd8:	de043583          	ld	a1,-544(s0)
    80004bdc:	8e6fd0ef          	jal	80001cc2 <proc_freepagetable>
  return argc; // this ends up in a0, the first argument to main(argc, argv)
    80004be0:	0004851b          	sext.w	a0,s1
    80004be4:	79fe                	ld	s3,504(sp)
    80004be6:	7a5e                	ld	s4,496(sp)
    80004be8:	7abe                	ld	s5,488(sp)
    80004bea:	7b1e                	ld	s6,480(sp)
    80004bec:	6bfe                	ld	s7,472(sp)
    80004bee:	6d1e                	ld	s10,448(sp)
    80004bf0:	7dfa                	ld	s11,440(sp)
    80004bf2:	b9ed                	j	800048ec <kexec+0x6e>
    proc_freepagetable(pagetable, sz);
    80004bf4:	85de                	mv	a1,s7
    80004bf6:	df043503          	ld	a0,-528(s0)
    80004bfa:	8c8fd0ef          	jal	80001cc2 <proc_freepagetable>
  if(ip){
    80004bfe:	79fe                	ld	s3,504(sp)
    80004c00:	7a5e                	ld	s4,496(sp)
    80004c02:	7abe                	ld	s5,488(sp)
    80004c04:	7b1e                	ld	s6,480(sp)
    80004c06:	6bfe                	ld	s7,472(sp)
    80004c08:	6d1e                	ld	s10,448(sp)
    80004c0a:	7dfa                	ld	s11,440(sp)
    80004c0c:	b9d1                	j	800048e0 <kexec+0x62>
  sz = sz1;
    80004c0e:	896a                	mv	s2,s10
    80004c10:	b58d                	j	80004a72 <kexec+0x1f4>
    80004c12:	896a                	mv	s2,s10
    80004c14:	bdb9                	j	80004a72 <kexec+0x1f4>

0000000080004c16 <argfd>:

// Fetch the nth word-sized system call argument as a file descriptor
// and return both the descriptor and the corresponding struct file.
static int
argfd(int n, int *pfd, struct file **pf)
{
    80004c16:	7179                	addi	sp,sp,-48
    80004c18:	f406                	sd	ra,40(sp)
    80004c1a:	f022                	sd	s0,32(sp)
    80004c1c:	ec26                	sd	s1,24(sp)
    80004c1e:	e84a                	sd	s2,16(sp)
    80004c20:	1800                	addi	s0,sp,48
    80004c22:	892e                	mv	s2,a1
    80004c24:	84b2                	mv	s1,a2
  int fd;
  struct file *f;

  argint(n, &fd);
    80004c26:	fdc40593          	addi	a1,s0,-36
    80004c2a:	e1ffd0ef          	jal	80002a48 <argint>
  if(fd < 0 || fd >= NOFILE || (f=myproc()->ofile[fd]) == 0)
    80004c2e:	fdc42703          	lw	a4,-36(s0)
    80004c32:	47bd                	li	a5,15
    80004c34:	02e7ea63          	bltu	a5,a4,80004c68 <argfd+0x52>
    80004c38:	efdfc0ef          	jal	80001b34 <myproc>
    80004c3c:	fdc42703          	lw	a4,-36(s0)
    80004c40:	00371793          	slli	a5,a4,0x3
    80004c44:	0d078793          	addi	a5,a5,208
    80004c48:	953e                	add	a0,a0,a5
    80004c4a:	611c                	ld	a5,0(a0)
    80004c4c:	c385                	beqz	a5,80004c6c <argfd+0x56>
    return -1;
  if(pfd)
    80004c4e:	00090463          	beqz	s2,80004c56 <argfd+0x40>
    *pfd = fd;
    80004c52:	00e92023          	sw	a4,0(s2)
  if(pf)
    *pf = f;
  return 0;
    80004c56:	4501                	li	a0,0
  if(pf)
    80004c58:	c091                	beqz	s1,80004c5c <argfd+0x46>
    *pf = f;
    80004c5a:	e09c                	sd	a5,0(s1)
}
    80004c5c:	70a2                	ld	ra,40(sp)
    80004c5e:	7402                	ld	s0,32(sp)
    80004c60:	64e2                	ld	s1,24(sp)
    80004c62:	6942                	ld	s2,16(sp)
    80004c64:	6145                	addi	sp,sp,48
    80004c66:	8082                	ret
    return -1;
    80004c68:	557d                	li	a0,-1
    80004c6a:	bfcd                	j	80004c5c <argfd+0x46>
    80004c6c:	557d                	li	a0,-1
    80004c6e:	b7fd                	j	80004c5c <argfd+0x46>

0000000080004c70 <fdalloc>:

// Allocate a file descriptor for the given file.
// Takes over file reference from caller on success.
static int
fdalloc(struct file *f)
{
    80004c70:	1101                	addi	sp,sp,-32
    80004c72:	ec06                	sd	ra,24(sp)
    80004c74:	e822                	sd	s0,16(sp)
    80004c76:	e426                	sd	s1,8(sp)
    80004c78:	1000                	addi	s0,sp,32
    80004c7a:	84aa                	mv	s1,a0
  int fd;
  struct proc *p = myproc();
    80004c7c:	eb9fc0ef          	jal	80001b34 <myproc>
    80004c80:	862a                	mv	a2,a0

  for(fd = 0; fd < NOFILE; fd++){
    80004c82:	0d050793          	addi	a5,a0,208
    80004c86:	4501                	li	a0,0
    80004c88:	46c1                	li	a3,16
    if(p->ofile[fd] == 0){
    80004c8a:	6398                	ld	a4,0(a5)
    80004c8c:	cb19                	beqz	a4,80004ca2 <fdalloc+0x32>
  for(fd = 0; fd < NOFILE; fd++){
    80004c8e:	2505                	addiw	a0,a0,1
    80004c90:	07a1                	addi	a5,a5,8
    80004c92:	fed51ce3          	bne	a0,a3,80004c8a <fdalloc+0x1a>
      p->ofile[fd] = f;
      return fd;
    }
  }
  return -1;
    80004c96:	557d                	li	a0,-1
}
    80004c98:	60e2                	ld	ra,24(sp)
    80004c9a:	6442                	ld	s0,16(sp)
    80004c9c:	64a2                	ld	s1,8(sp)
    80004c9e:	6105                	addi	sp,sp,32
    80004ca0:	8082                	ret
      p->ofile[fd] = f;
    80004ca2:	00351793          	slli	a5,a0,0x3
    80004ca6:	0d078793          	addi	a5,a5,208
    80004caa:	963e                	add	a2,a2,a5
    80004cac:	e204                	sd	s1,0(a2)
      return fd;
    80004cae:	b7ed                	j	80004c98 <fdalloc+0x28>

0000000080004cb0 <create>:
  return -1;
}

static struct inode*
create(char *path, short type, short major, short minor)
{
    80004cb0:	715d                	addi	sp,sp,-80
    80004cb2:	e486                	sd	ra,72(sp)
    80004cb4:	e0a2                	sd	s0,64(sp)
    80004cb6:	fc26                	sd	s1,56(sp)
    80004cb8:	f84a                	sd	s2,48(sp)
    80004cba:	f44e                	sd	s3,40(sp)
    80004cbc:	f052                	sd	s4,32(sp)
    80004cbe:	ec56                	sd	s5,24(sp)
    80004cc0:	e85a                	sd	s6,16(sp)
    80004cc2:	0880                	addi	s0,sp,80
    80004cc4:	892e                	mv	s2,a1
    80004cc6:	8a2e                	mv	s4,a1
    80004cc8:	8ab2                	mv	s5,a2
    80004cca:	8b36                	mv	s6,a3
  struct inode *ip, *dp;
  char name[DIRSIZ];

  if((dp = nameiparent(path, name)) == 0)
    80004ccc:	fb040593          	addi	a1,s0,-80
    80004cd0:	f7bfe0ef          	jal	80003c4a <nameiparent>
    80004cd4:	84aa                	mv	s1,a0
    80004cd6:	10050763          	beqz	a0,80004de4 <create+0x134>
    return 0;

  ilock(dp);
    80004cda:	f28fe0ef          	jal	80003402 <ilock>

  if((ip = dirlookup(dp, name, 0)) != 0){
    80004cde:	4601                	li	a2,0
    80004ce0:	fb040593          	addi	a1,s0,-80
    80004ce4:	8526                	mv	a0,s1
    80004ce6:	cb7fe0ef          	jal	8000399c <dirlookup>
    80004cea:	89aa                	mv	s3,a0
    80004cec:	c131                	beqz	a0,80004d30 <create+0x80>
    iunlockput(dp);
    80004cee:	8526                	mv	a0,s1
    80004cf0:	91ffe0ef          	jal	8000360e <iunlockput>
    ilock(ip);
    80004cf4:	854e                	mv	a0,s3
    80004cf6:	f0cfe0ef          	jal	80003402 <ilock>
    if(type == T_FILE && (ip->type == T_FILE || ip->type == T_DEVICE))
    80004cfa:	4789                	li	a5,2
    80004cfc:	02f91563          	bne	s2,a5,80004d26 <create+0x76>
    80004d00:	0449d783          	lhu	a5,68(s3)
    80004d04:	37f9                	addiw	a5,a5,-2
    80004d06:	17c2                	slli	a5,a5,0x30
    80004d08:	93c1                	srli	a5,a5,0x30
    80004d0a:	4705                	li	a4,1
    80004d0c:	00f76d63          	bltu	a4,a5,80004d26 <create+0x76>
  ip->nlink = 0;
  iupdate(ip);
  iunlockput(ip);
  iunlockput(dp);
  return 0;
}
    80004d10:	854e                	mv	a0,s3
    80004d12:	60a6                	ld	ra,72(sp)
    80004d14:	6406                	ld	s0,64(sp)
    80004d16:	74e2                	ld	s1,56(sp)
    80004d18:	7942                	ld	s2,48(sp)
    80004d1a:	79a2                	ld	s3,40(sp)
    80004d1c:	7a02                	ld	s4,32(sp)
    80004d1e:	6ae2                	ld	s5,24(sp)
    80004d20:	6b42                	ld	s6,16(sp)
    80004d22:	6161                	addi	sp,sp,80
    80004d24:	8082                	ret
    iunlockput(ip);
    80004d26:	854e                	mv	a0,s3
    80004d28:	8e7fe0ef          	jal	8000360e <iunlockput>
    return 0;
    80004d2c:	4981                	li	s3,0
    80004d2e:	b7cd                	j	80004d10 <create+0x60>
  if((ip = ialloc(dp->dev, type)) == 0){
    80004d30:	85ca                	mv	a1,s2
    80004d32:	4088                	lw	a0,0(s1)
    80004d34:	d5efe0ef          	jal	80003292 <ialloc>
    80004d38:	892a                	mv	s2,a0
    80004d3a:	cd15                	beqz	a0,80004d76 <create+0xc6>
  ilock(ip);
    80004d3c:	ec6fe0ef          	jal	80003402 <ilock>
  ip->major = major;
    80004d40:	05591323          	sh	s5,70(s2)
  ip->minor = minor;
    80004d44:	05691423          	sh	s6,72(s2)
  ip->nlink = 1;
    80004d48:	4785                	li	a5,1
    80004d4a:	04f91523          	sh	a5,74(s2)
  iupdate(ip);
    80004d4e:	854a                	mv	a0,s2
    80004d50:	dfefe0ef          	jal	8000334e <iupdate>
  if(type == T_DIR){  // Create . and .. entries.
    80004d54:	4705                	li	a4,1
    80004d56:	02ea0463          	beq	s4,a4,80004d7e <create+0xce>
  if(dirlink(dp, name, ip->inum) < 0)
    80004d5a:	00492603          	lw	a2,4(s2)
    80004d5e:	fb040593          	addi	a1,s0,-80
    80004d62:	8526                	mv	a0,s1
    80004d64:	e23fe0ef          	jal	80003b86 <dirlink>
    80004d68:	06054263          	bltz	a0,80004dcc <create+0x11c>
  iunlockput(dp);
    80004d6c:	8526                	mv	a0,s1
    80004d6e:	8a1fe0ef          	jal	8000360e <iunlockput>
  return ip;
    80004d72:	89ca                	mv	s3,s2
    80004d74:	bf71                	j	80004d10 <create+0x60>
    iunlockput(dp);
    80004d76:	8526                	mv	a0,s1
    80004d78:	897fe0ef          	jal	8000360e <iunlockput>
    return 0;
    80004d7c:	bf51                	j	80004d10 <create+0x60>
    if(dirlink(ip, ".", ip->inum) < 0 || dirlink(ip, "..", dp->inum) < 0)
    80004d7e:	00492603          	lw	a2,4(s2)
    80004d82:	00003597          	auipc	a1,0x3
    80004d86:	9d658593          	addi	a1,a1,-1578 # 80007758 <etext+0x758>
    80004d8a:	854a                	mv	a0,s2
    80004d8c:	dfbfe0ef          	jal	80003b86 <dirlink>
    80004d90:	02054e63          	bltz	a0,80004dcc <create+0x11c>
    80004d94:	40d0                	lw	a2,4(s1)
    80004d96:	00003597          	auipc	a1,0x3
    80004d9a:	9ca58593          	addi	a1,a1,-1590 # 80007760 <etext+0x760>
    80004d9e:	854a                	mv	a0,s2
    80004da0:	de7fe0ef          	jal	80003b86 <dirlink>
    80004da4:	02054463          	bltz	a0,80004dcc <create+0x11c>
  if(dirlink(dp, name, ip->inum) < 0)
    80004da8:	00492603          	lw	a2,4(s2)
    80004dac:	fb040593          	addi	a1,s0,-80
    80004db0:	8526                	mv	a0,s1
    80004db2:	dd5fe0ef          	jal	80003b86 <dirlink>
    80004db6:	00054b63          	bltz	a0,80004dcc <create+0x11c>
    dp->nlink++;  // for ".."
    80004dba:	04a4d783          	lhu	a5,74(s1)
    80004dbe:	2785                	addiw	a5,a5,1
    80004dc0:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    80004dc4:	8526                	mv	a0,s1
    80004dc6:	d88fe0ef          	jal	8000334e <iupdate>
    80004dca:	b74d                	j	80004d6c <create+0xbc>
  ip->nlink = 0;
    80004dcc:	04091523          	sh	zero,74(s2)
  iupdate(ip);
    80004dd0:	854a                	mv	a0,s2
    80004dd2:	d7cfe0ef          	jal	8000334e <iupdate>
  iunlockput(ip);
    80004dd6:	854a                	mv	a0,s2
    80004dd8:	837fe0ef          	jal	8000360e <iunlockput>
  iunlockput(dp);
    80004ddc:	8526                	mv	a0,s1
    80004dde:	831fe0ef          	jal	8000360e <iunlockput>
  return 0;
    80004de2:	b73d                	j	80004d10 <create+0x60>
    return 0;
    80004de4:	89aa                	mv	s3,a0
    80004de6:	b72d                	j	80004d10 <create+0x60>

0000000080004de8 <sys_dup>:
{
    80004de8:	7179                	addi	sp,sp,-48
    80004dea:	f406                	sd	ra,40(sp)
    80004dec:	f022                	sd	s0,32(sp)
    80004dee:	1800                	addi	s0,sp,48
  if(argfd(0, 0, &f) < 0)
    80004df0:	fd840613          	addi	a2,s0,-40
    80004df4:	4581                	li	a1,0
    80004df6:	4501                	li	a0,0
    80004df8:	e1fff0ef          	jal	80004c16 <argfd>
    return -1;
    80004dfc:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0)
    80004dfe:	02054363          	bltz	a0,80004e24 <sys_dup+0x3c>
    80004e02:	ec26                	sd	s1,24(sp)
    80004e04:	e84a                	sd	s2,16(sp)
  if((fd=fdalloc(f)) < 0)
    80004e06:	fd843483          	ld	s1,-40(s0)
    80004e0a:	8526                	mv	a0,s1
    80004e0c:	e65ff0ef          	jal	80004c70 <fdalloc>
    80004e10:	892a                	mv	s2,a0
    return -1;
    80004e12:	57fd                	li	a5,-1
  if((fd=fdalloc(f)) < 0)
    80004e14:	00054d63          	bltz	a0,80004e2e <sys_dup+0x46>
  filedup(f);
    80004e18:	8526                	mv	a0,s1
    80004e1a:	bd2ff0ef          	jal	800041ec <filedup>
  return fd;
    80004e1e:	87ca                	mv	a5,s2
    80004e20:	64e2                	ld	s1,24(sp)
    80004e22:	6942                	ld	s2,16(sp)
}
    80004e24:	853e                	mv	a0,a5
    80004e26:	70a2                	ld	ra,40(sp)
    80004e28:	7402                	ld	s0,32(sp)
    80004e2a:	6145                	addi	sp,sp,48
    80004e2c:	8082                	ret
    80004e2e:	64e2                	ld	s1,24(sp)
    80004e30:	6942                	ld	s2,16(sp)
    80004e32:	bfcd                	j	80004e24 <sys_dup+0x3c>

0000000080004e34 <sys_read>:
{
    80004e34:	7179                	addi	sp,sp,-48
    80004e36:	f406                	sd	ra,40(sp)
    80004e38:	f022                	sd	s0,32(sp)
    80004e3a:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    80004e3c:	fd840593          	addi	a1,s0,-40
    80004e40:	4505                	li	a0,1
    80004e42:	c23fd0ef          	jal	80002a64 <argaddr>
  argint(2, &n);
    80004e46:	fe440593          	addi	a1,s0,-28
    80004e4a:	4509                	li	a0,2
    80004e4c:	bfdfd0ef          	jal	80002a48 <argint>
  if(argfd(0, 0, &f) < 0)
    80004e50:	fe840613          	addi	a2,s0,-24
    80004e54:	4581                	li	a1,0
    80004e56:	4501                	li	a0,0
    80004e58:	dbfff0ef          	jal	80004c16 <argfd>
    80004e5c:	87aa                	mv	a5,a0
    return -1;
    80004e5e:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    80004e60:	0007ca63          	bltz	a5,80004e74 <sys_read+0x40>
  return fileread(f, p, n);
    80004e64:	fe442603          	lw	a2,-28(s0)
    80004e68:	fd843583          	ld	a1,-40(s0)
    80004e6c:	fe843503          	ld	a0,-24(s0)
    80004e70:	ce6ff0ef          	jal	80004356 <fileread>
}
    80004e74:	70a2                	ld	ra,40(sp)
    80004e76:	7402                	ld	s0,32(sp)
    80004e78:	6145                	addi	sp,sp,48
    80004e7a:	8082                	ret

0000000080004e7c <sys_write>:
{
    80004e7c:	7179                	addi	sp,sp,-48
    80004e7e:	f406                	sd	ra,40(sp)
    80004e80:	f022                	sd	s0,32(sp)
    80004e82:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    80004e84:	fd840593          	addi	a1,s0,-40
    80004e88:	4505                	li	a0,1
    80004e8a:	bdbfd0ef          	jal	80002a64 <argaddr>
  argint(2, &n);
    80004e8e:	fe440593          	addi	a1,s0,-28
    80004e92:	4509                	li	a0,2
    80004e94:	bb5fd0ef          	jal	80002a48 <argint>
  if(argfd(0, 0, &f) < 0)
    80004e98:	fe840613          	addi	a2,s0,-24
    80004e9c:	4581                	li	a1,0
    80004e9e:	4501                	li	a0,0
    80004ea0:	d77ff0ef          	jal	80004c16 <argfd>
    80004ea4:	87aa                	mv	a5,a0
    return -1;
    80004ea6:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    80004ea8:	0007ca63          	bltz	a5,80004ebc <sys_write+0x40>
  return filewrite(f, p, n);
    80004eac:	fe442603          	lw	a2,-28(s0)
    80004eb0:	fd843583          	ld	a1,-40(s0)
    80004eb4:	fe843503          	ld	a0,-24(s0)
    80004eb8:	d62ff0ef          	jal	8000441a <filewrite>
}
    80004ebc:	70a2                	ld	ra,40(sp)
    80004ebe:	7402                	ld	s0,32(sp)
    80004ec0:	6145                	addi	sp,sp,48
    80004ec2:	8082                	ret

0000000080004ec4 <sys_close>:
{
    80004ec4:	1101                	addi	sp,sp,-32
    80004ec6:	ec06                	sd	ra,24(sp)
    80004ec8:	e822                	sd	s0,16(sp)
    80004eca:	1000                	addi	s0,sp,32
  if(argfd(0, &fd, &f) < 0)
    80004ecc:	fe040613          	addi	a2,s0,-32
    80004ed0:	fec40593          	addi	a1,s0,-20
    80004ed4:	4501                	li	a0,0
    80004ed6:	d41ff0ef          	jal	80004c16 <argfd>
    return -1;
    80004eda:	57fd                	li	a5,-1
  if(argfd(0, &fd, &f) < 0)
    80004edc:	02054163          	bltz	a0,80004efe <sys_close+0x3a>
  myproc()->ofile[fd] = 0;
    80004ee0:	c55fc0ef          	jal	80001b34 <myproc>
    80004ee4:	fec42783          	lw	a5,-20(s0)
    80004ee8:	078e                	slli	a5,a5,0x3
    80004eea:	0d078793          	addi	a5,a5,208
    80004eee:	953e                	add	a0,a0,a5
    80004ef0:	00053023          	sd	zero,0(a0)
  fileclose(f);
    80004ef4:	fe043503          	ld	a0,-32(s0)
    80004ef8:	b3aff0ef          	jal	80004232 <fileclose>
  return 0;
    80004efc:	4781                	li	a5,0
}
    80004efe:	853e                	mv	a0,a5
    80004f00:	60e2                	ld	ra,24(sp)
    80004f02:	6442                	ld	s0,16(sp)
    80004f04:	6105                	addi	sp,sp,32
    80004f06:	8082                	ret

0000000080004f08 <sys_fstat>:
{
    80004f08:	1101                	addi	sp,sp,-32
    80004f0a:	ec06                	sd	ra,24(sp)
    80004f0c:	e822                	sd	s0,16(sp)
    80004f0e:	1000                	addi	s0,sp,32
  argaddr(1, &st);
    80004f10:	fe040593          	addi	a1,s0,-32
    80004f14:	4505                	li	a0,1
    80004f16:	b4ffd0ef          	jal	80002a64 <argaddr>
  if(argfd(0, 0, &f) < 0)
    80004f1a:	fe840613          	addi	a2,s0,-24
    80004f1e:	4581                	li	a1,0
    80004f20:	4501                	li	a0,0
    80004f22:	cf5ff0ef          	jal	80004c16 <argfd>
    80004f26:	87aa                	mv	a5,a0
    return -1;
    80004f28:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    80004f2a:	0007c863          	bltz	a5,80004f3a <sys_fstat+0x32>
  return filestat(f, st);
    80004f2e:	fe043583          	ld	a1,-32(s0)
    80004f32:	fe843503          	ld	a0,-24(s0)
    80004f36:	bbeff0ef          	jal	800042f4 <filestat>
}
    80004f3a:	60e2                	ld	ra,24(sp)
    80004f3c:	6442                	ld	s0,16(sp)
    80004f3e:	6105                	addi	sp,sp,32
    80004f40:	8082                	ret

0000000080004f42 <sys_link>:
{
    80004f42:	7169                	addi	sp,sp,-304
    80004f44:	f606                	sd	ra,296(sp)
    80004f46:	f222                	sd	s0,288(sp)
    80004f48:	1a00                	addi	s0,sp,304
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80004f4a:	08000613          	li	a2,128
    80004f4e:	ed040593          	addi	a1,s0,-304
    80004f52:	4501                	li	a0,0
    80004f54:	b2dfd0ef          	jal	80002a80 <argstr>
    return -1;
    80004f58:	57fd                	li	a5,-1
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80004f5a:	0c054e63          	bltz	a0,80005036 <sys_link+0xf4>
    80004f5e:	08000613          	li	a2,128
    80004f62:	f5040593          	addi	a1,s0,-176
    80004f66:	4505                	li	a0,1
    80004f68:	b19fd0ef          	jal	80002a80 <argstr>
    return -1;
    80004f6c:	57fd                	li	a5,-1
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80004f6e:	0c054463          	bltz	a0,80005036 <sys_link+0xf4>
    80004f72:	ee26                	sd	s1,280(sp)
  begin_op();
    80004f74:	e9bfe0ef          	jal	80003e0e <begin_op>
  if((ip = namei(old)) == 0){
    80004f78:	ed040513          	addi	a0,s0,-304
    80004f7c:	cb5fe0ef          	jal	80003c30 <namei>
    80004f80:	84aa                	mv	s1,a0
    80004f82:	c53d                	beqz	a0,80004ff0 <sys_link+0xae>
  ilock(ip);
    80004f84:	c7efe0ef          	jal	80003402 <ilock>
  if(ip->type == T_DIR){
    80004f88:	04449703          	lh	a4,68(s1)
    80004f8c:	4785                	li	a5,1
    80004f8e:	06f70663          	beq	a4,a5,80004ffa <sys_link+0xb8>
    80004f92:	ea4a                	sd	s2,272(sp)
  ip->nlink++;
    80004f94:	04a4d783          	lhu	a5,74(s1)
    80004f98:	2785                	addiw	a5,a5,1
    80004f9a:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    80004f9e:	8526                	mv	a0,s1
    80004fa0:	baefe0ef          	jal	8000334e <iupdate>
  iunlock(ip);
    80004fa4:	8526                	mv	a0,s1
    80004fa6:	d0afe0ef          	jal	800034b0 <iunlock>
  if((dp = nameiparent(new, name)) == 0)
    80004faa:	fd040593          	addi	a1,s0,-48
    80004fae:	f5040513          	addi	a0,s0,-176
    80004fb2:	c99fe0ef          	jal	80003c4a <nameiparent>
    80004fb6:	892a                	mv	s2,a0
    80004fb8:	cd21                	beqz	a0,80005010 <sys_link+0xce>
  ilock(dp);
    80004fba:	c48fe0ef          	jal	80003402 <ilock>
  if(dp->dev != ip->dev || dirlink(dp, name, ip->inum) < 0){
    80004fbe:	854a                	mv	a0,s2
    80004fc0:	00092703          	lw	a4,0(s2)
    80004fc4:	409c                	lw	a5,0(s1)
    80004fc6:	04f71263          	bne	a4,a5,8000500a <sys_link+0xc8>
    80004fca:	40d0                	lw	a2,4(s1)
    80004fcc:	fd040593          	addi	a1,s0,-48
    80004fd0:	bb7fe0ef          	jal	80003b86 <dirlink>
    80004fd4:	02054b63          	bltz	a0,8000500a <sys_link+0xc8>
  iunlockput(dp);
    80004fd8:	854a                	mv	a0,s2
    80004fda:	e34fe0ef          	jal	8000360e <iunlockput>
  iput(ip);
    80004fde:	8526                	mv	a0,s1
    80004fe0:	da4fe0ef          	jal	80003584 <iput>
  end_op();
    80004fe4:	e9bfe0ef          	jal	80003e7e <end_op>
  return 0;
    80004fe8:	4781                	li	a5,0
    80004fea:	64f2                	ld	s1,280(sp)
    80004fec:	6952                	ld	s2,272(sp)
    80004fee:	a0a1                	j	80005036 <sys_link+0xf4>
    end_op();
    80004ff0:	e8ffe0ef          	jal	80003e7e <end_op>
    return -1;
    80004ff4:	57fd                	li	a5,-1
    80004ff6:	64f2                	ld	s1,280(sp)
    80004ff8:	a83d                	j	80005036 <sys_link+0xf4>
    iunlockput(ip);
    80004ffa:	8526                	mv	a0,s1
    80004ffc:	e12fe0ef          	jal	8000360e <iunlockput>
    end_op();
    80005000:	e7ffe0ef          	jal	80003e7e <end_op>
    return -1;
    80005004:	57fd                	li	a5,-1
    80005006:	64f2                	ld	s1,280(sp)
    80005008:	a03d                	j	80005036 <sys_link+0xf4>
    iunlockput(dp);
    8000500a:	854a                	mv	a0,s2
    8000500c:	e02fe0ef          	jal	8000360e <iunlockput>
  ilock(ip);
    80005010:	8526                	mv	a0,s1
    80005012:	bf0fe0ef          	jal	80003402 <ilock>
  ip->nlink--;
    80005016:	04a4d783          	lhu	a5,74(s1)
    8000501a:	37fd                	addiw	a5,a5,-1
    8000501c:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    80005020:	8526                	mv	a0,s1
    80005022:	b2cfe0ef          	jal	8000334e <iupdate>
  iunlockput(ip);
    80005026:	8526                	mv	a0,s1
    80005028:	de6fe0ef          	jal	8000360e <iunlockput>
  end_op();
    8000502c:	e53fe0ef          	jal	80003e7e <end_op>
  return -1;
    80005030:	57fd                	li	a5,-1
    80005032:	64f2                	ld	s1,280(sp)
    80005034:	6952                	ld	s2,272(sp)
}
    80005036:	853e                	mv	a0,a5
    80005038:	70b2                	ld	ra,296(sp)
    8000503a:	7412                	ld	s0,288(sp)
    8000503c:	6155                	addi	sp,sp,304
    8000503e:	8082                	ret

0000000080005040 <sys_unlink>:
{
    80005040:	7151                	addi	sp,sp,-240
    80005042:	f586                	sd	ra,232(sp)
    80005044:	f1a2                	sd	s0,224(sp)
    80005046:	1980                	addi	s0,sp,240
  if(argstr(0, path, MAXPATH) < 0)
    80005048:	08000613          	li	a2,128
    8000504c:	f3040593          	addi	a1,s0,-208
    80005050:	4501                	li	a0,0
    80005052:	a2ffd0ef          	jal	80002a80 <argstr>
    80005056:	14054d63          	bltz	a0,800051b0 <sys_unlink+0x170>
    8000505a:	eda6                	sd	s1,216(sp)
  begin_op();
    8000505c:	db3fe0ef          	jal	80003e0e <begin_op>
  if((dp = nameiparent(path, name)) == 0){
    80005060:	fb040593          	addi	a1,s0,-80
    80005064:	f3040513          	addi	a0,s0,-208
    80005068:	be3fe0ef          	jal	80003c4a <nameiparent>
    8000506c:	84aa                	mv	s1,a0
    8000506e:	c955                	beqz	a0,80005122 <sys_unlink+0xe2>
  ilock(dp);
    80005070:	b92fe0ef          	jal	80003402 <ilock>
  if(namecmp(name, ".") == 0 || namecmp(name, "..") == 0)
    80005074:	00002597          	auipc	a1,0x2
    80005078:	6e458593          	addi	a1,a1,1764 # 80007758 <etext+0x758>
    8000507c:	fb040513          	addi	a0,s0,-80
    80005080:	907fe0ef          	jal	80003986 <namecmp>
    80005084:	10050b63          	beqz	a0,8000519a <sys_unlink+0x15a>
    80005088:	00002597          	auipc	a1,0x2
    8000508c:	6d858593          	addi	a1,a1,1752 # 80007760 <etext+0x760>
    80005090:	fb040513          	addi	a0,s0,-80
    80005094:	8f3fe0ef          	jal	80003986 <namecmp>
    80005098:	10050163          	beqz	a0,8000519a <sys_unlink+0x15a>
    8000509c:	e9ca                	sd	s2,208(sp)
  if((ip = dirlookup(dp, name, &off)) == 0)
    8000509e:	f2c40613          	addi	a2,s0,-212
    800050a2:	fb040593          	addi	a1,s0,-80
    800050a6:	8526                	mv	a0,s1
    800050a8:	8f5fe0ef          	jal	8000399c <dirlookup>
    800050ac:	892a                	mv	s2,a0
    800050ae:	0e050563          	beqz	a0,80005198 <sys_unlink+0x158>
    800050b2:	e5ce                	sd	s3,200(sp)
  ilock(ip);
    800050b4:	b4efe0ef          	jal	80003402 <ilock>
  if(ip->nlink < 1)
    800050b8:	04a91783          	lh	a5,74(s2)
    800050bc:	06f05863          	blez	a5,8000512c <sys_unlink+0xec>
  if(ip->type == T_DIR && !isdirempty(ip)){
    800050c0:	04491703          	lh	a4,68(s2)
    800050c4:	4785                	li	a5,1
    800050c6:	06f70963          	beq	a4,a5,80005138 <sys_unlink+0xf8>
  memset(&de, 0, sizeof(de));
    800050ca:	fc040993          	addi	s3,s0,-64
    800050ce:	4641                	li	a2,16
    800050d0:	4581                	li	a1,0
    800050d2:	854e                	mv	a0,s3
    800050d4:	c25fb0ef          	jal	80000cf8 <memset>
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    800050d8:	4741                	li	a4,16
    800050da:	f2c42683          	lw	a3,-212(s0)
    800050de:	864e                	mv	a2,s3
    800050e0:	4581                	li	a1,0
    800050e2:	8526                	mv	a0,s1
    800050e4:	fa2fe0ef          	jal	80003886 <writei>
    800050e8:	47c1                	li	a5,16
    800050ea:	08f51863          	bne	a0,a5,8000517a <sys_unlink+0x13a>
  if(ip->type == T_DIR){
    800050ee:	04491703          	lh	a4,68(s2)
    800050f2:	4785                	li	a5,1
    800050f4:	08f70963          	beq	a4,a5,80005186 <sys_unlink+0x146>
  iunlockput(dp);
    800050f8:	8526                	mv	a0,s1
    800050fa:	d14fe0ef          	jal	8000360e <iunlockput>
  ip->nlink--;
    800050fe:	04a95783          	lhu	a5,74(s2)
    80005102:	37fd                	addiw	a5,a5,-1
    80005104:	04f91523          	sh	a5,74(s2)
  iupdate(ip);
    80005108:	854a                	mv	a0,s2
    8000510a:	a44fe0ef          	jal	8000334e <iupdate>
  iunlockput(ip);
    8000510e:	854a                	mv	a0,s2
    80005110:	cfefe0ef          	jal	8000360e <iunlockput>
  end_op();
    80005114:	d6bfe0ef          	jal	80003e7e <end_op>
  return 0;
    80005118:	4501                	li	a0,0
    8000511a:	64ee                	ld	s1,216(sp)
    8000511c:	694e                	ld	s2,208(sp)
    8000511e:	69ae                	ld	s3,200(sp)
    80005120:	a061                	j	800051a8 <sys_unlink+0x168>
    end_op();
    80005122:	d5dfe0ef          	jal	80003e7e <end_op>
    return -1;
    80005126:	557d                	li	a0,-1
    80005128:	64ee                	ld	s1,216(sp)
    8000512a:	a8bd                	j	800051a8 <sys_unlink+0x168>
    panic("unlink: nlink < 1");
    8000512c:	00002517          	auipc	a0,0x2
    80005130:	63c50513          	addi	a0,a0,1596 # 80007768 <etext+0x768>
    80005134:	ef0fb0ef          	jal	80000824 <panic>
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
    80005138:	04c92703          	lw	a4,76(s2)
    8000513c:	02000793          	li	a5,32
    80005140:	f8e7f5e3          	bgeu	a5,a4,800050ca <sys_unlink+0x8a>
    80005144:	89be                	mv	s3,a5
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80005146:	4741                	li	a4,16
    80005148:	86ce                	mv	a3,s3
    8000514a:	f1840613          	addi	a2,s0,-232
    8000514e:	4581                	li	a1,0
    80005150:	854a                	mv	a0,s2
    80005152:	e42fe0ef          	jal	80003794 <readi>
    80005156:	47c1                	li	a5,16
    80005158:	00f51b63          	bne	a0,a5,8000516e <sys_unlink+0x12e>
    if(de.inum != 0)
    8000515c:	f1845783          	lhu	a5,-232(s0)
    80005160:	ebb1                	bnez	a5,800051b4 <sys_unlink+0x174>
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
    80005162:	29c1                	addiw	s3,s3,16
    80005164:	04c92783          	lw	a5,76(s2)
    80005168:	fcf9efe3          	bltu	s3,a5,80005146 <sys_unlink+0x106>
    8000516c:	bfb9                	j	800050ca <sys_unlink+0x8a>
      panic("isdirempty: readi");
    8000516e:	00002517          	auipc	a0,0x2
    80005172:	61250513          	addi	a0,a0,1554 # 80007780 <etext+0x780>
    80005176:	eaefb0ef          	jal	80000824 <panic>
    panic("unlink: writei");
    8000517a:	00002517          	auipc	a0,0x2
    8000517e:	61e50513          	addi	a0,a0,1566 # 80007798 <etext+0x798>
    80005182:	ea2fb0ef          	jal	80000824 <panic>
    dp->nlink--;
    80005186:	04a4d783          	lhu	a5,74(s1)
    8000518a:	37fd                	addiw	a5,a5,-1
    8000518c:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    80005190:	8526                	mv	a0,s1
    80005192:	9bcfe0ef          	jal	8000334e <iupdate>
    80005196:	b78d                	j	800050f8 <sys_unlink+0xb8>
    80005198:	694e                	ld	s2,208(sp)
  iunlockput(dp);
    8000519a:	8526                	mv	a0,s1
    8000519c:	c72fe0ef          	jal	8000360e <iunlockput>
  end_op();
    800051a0:	cdffe0ef          	jal	80003e7e <end_op>
  return -1;
    800051a4:	557d                	li	a0,-1
    800051a6:	64ee                	ld	s1,216(sp)
}
    800051a8:	70ae                	ld	ra,232(sp)
    800051aa:	740e                	ld	s0,224(sp)
    800051ac:	616d                	addi	sp,sp,240
    800051ae:	8082                	ret
    return -1;
    800051b0:	557d                	li	a0,-1
    800051b2:	bfdd                	j	800051a8 <sys_unlink+0x168>
    iunlockput(ip);
    800051b4:	854a                	mv	a0,s2
    800051b6:	c58fe0ef          	jal	8000360e <iunlockput>
    goto bad;
    800051ba:	694e                	ld	s2,208(sp)
    800051bc:	69ae                	ld	s3,200(sp)
    800051be:	bff1                	j	8000519a <sys_unlink+0x15a>

00000000800051c0 <sys_open>:

uint64
sys_open(void)
{
    800051c0:	7131                	addi	sp,sp,-192
    800051c2:	fd06                	sd	ra,184(sp)
    800051c4:	f922                	sd	s0,176(sp)
    800051c6:	0180                	addi	s0,sp,192
  int fd, omode;
  struct file *f;
  struct inode *ip;
  int n;

  argint(1, &omode);
    800051c8:	f4c40593          	addi	a1,s0,-180
    800051cc:	4505                	li	a0,1
    800051ce:	87bfd0ef          	jal	80002a48 <argint>
  if((n = argstr(0, path, MAXPATH)) < 0)
    800051d2:	08000613          	li	a2,128
    800051d6:	f5040593          	addi	a1,s0,-176
    800051da:	4501                	li	a0,0
    800051dc:	8a5fd0ef          	jal	80002a80 <argstr>
    800051e0:	87aa                	mv	a5,a0
    return -1;
    800051e2:	557d                	li	a0,-1
  if((n = argstr(0, path, MAXPATH)) < 0)
    800051e4:	0a07c363          	bltz	a5,8000528a <sys_open+0xca>
    800051e8:	f526                	sd	s1,168(sp)

  begin_op();
    800051ea:	c25fe0ef          	jal	80003e0e <begin_op>

  if(omode & O_CREATE){
    800051ee:	f4c42783          	lw	a5,-180(s0)
    800051f2:	2007f793          	andi	a5,a5,512
    800051f6:	c3dd                	beqz	a5,8000529c <sys_open+0xdc>
    ip = create(path, T_FILE, 0, 0);
    800051f8:	4681                	li	a3,0
    800051fa:	4601                	li	a2,0
    800051fc:	4589                	li	a1,2
    800051fe:	f5040513          	addi	a0,s0,-176
    80005202:	aafff0ef          	jal	80004cb0 <create>
    80005206:	84aa                	mv	s1,a0
    if(ip == 0){
    80005208:	c549                	beqz	a0,80005292 <sys_open+0xd2>
      end_op();
      return -1;
    }
  }

  if(ip->type == T_DEVICE && (ip->major < 0 || ip->major >= NDEV)){
    8000520a:	04449703          	lh	a4,68(s1)
    8000520e:	478d                	li	a5,3
    80005210:	00f71763          	bne	a4,a5,8000521e <sys_open+0x5e>
    80005214:	0464d703          	lhu	a4,70(s1)
    80005218:	47a5                	li	a5,9
    8000521a:	0ae7ee63          	bltu	a5,a4,800052d6 <sys_open+0x116>
    8000521e:	f14a                	sd	s2,160(sp)
    iunlockput(ip);
    end_op();
    return -1;
  }

  if((f = filealloc()) == 0 || (fd = fdalloc(f)) < 0){
    80005220:	f6ffe0ef          	jal	8000418e <filealloc>
    80005224:	892a                	mv	s2,a0
    80005226:	c561                	beqz	a0,800052ee <sys_open+0x12e>
    80005228:	ed4e                	sd	s3,152(sp)
    8000522a:	a47ff0ef          	jal	80004c70 <fdalloc>
    8000522e:	89aa                	mv	s3,a0
    80005230:	0a054b63          	bltz	a0,800052e6 <sys_open+0x126>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if(ip->type == T_DEVICE){
    80005234:	04449703          	lh	a4,68(s1)
    80005238:	478d                	li	a5,3
    8000523a:	0cf70363          	beq	a4,a5,80005300 <sys_open+0x140>
    f->type = FD_DEVICE;
    f->major = ip->major;
  } else {
    f->type = FD_INODE;
    8000523e:	4789                	li	a5,2
    80005240:	00f92023          	sw	a5,0(s2)
    f->off = 0;
    80005244:	02092023          	sw	zero,32(s2)
  }
  f->ip = ip;
    80005248:	00993c23          	sd	s1,24(s2)
  f->readable = !(omode & O_WRONLY);
    8000524c:	f4c42783          	lw	a5,-180(s0)
    80005250:	0017f713          	andi	a4,a5,1
    80005254:	00174713          	xori	a4,a4,1
    80005258:	00e90423          	sb	a4,8(s2)
  f->writable = (omode & O_WRONLY) || (omode & O_RDWR);
    8000525c:	0037f713          	andi	a4,a5,3
    80005260:	00e03733          	snez	a4,a4
    80005264:	00e904a3          	sb	a4,9(s2)

  if((omode & O_TRUNC) && ip->type == T_FILE){
    80005268:	4007f793          	andi	a5,a5,1024
    8000526c:	c791                	beqz	a5,80005278 <sys_open+0xb8>
    8000526e:	04449703          	lh	a4,68(s1)
    80005272:	4789                	li	a5,2
    80005274:	08f70d63          	beq	a4,a5,8000530e <sys_open+0x14e>
    itrunc(ip);
  }

  iunlock(ip);
    80005278:	8526                	mv	a0,s1
    8000527a:	a36fe0ef          	jal	800034b0 <iunlock>
  end_op();
    8000527e:	c01fe0ef          	jal	80003e7e <end_op>

  return fd;
    80005282:	854e                	mv	a0,s3
    80005284:	74aa                	ld	s1,168(sp)
    80005286:	790a                	ld	s2,160(sp)
    80005288:	69ea                	ld	s3,152(sp)
}
    8000528a:	70ea                	ld	ra,184(sp)
    8000528c:	744a                	ld	s0,176(sp)
    8000528e:	6129                	addi	sp,sp,192
    80005290:	8082                	ret
      end_op();
    80005292:	bedfe0ef          	jal	80003e7e <end_op>
      return -1;
    80005296:	557d                	li	a0,-1
    80005298:	74aa                	ld	s1,168(sp)
    8000529a:	bfc5                	j	8000528a <sys_open+0xca>
    if((ip = namei(path)) == 0){
    8000529c:	f5040513          	addi	a0,s0,-176
    800052a0:	991fe0ef          	jal	80003c30 <namei>
    800052a4:	84aa                	mv	s1,a0
    800052a6:	c11d                	beqz	a0,800052cc <sys_open+0x10c>
    ilock(ip);
    800052a8:	95afe0ef          	jal	80003402 <ilock>
    if(ip->type == T_DIR && omode != O_RDONLY){
    800052ac:	04449703          	lh	a4,68(s1)
    800052b0:	4785                	li	a5,1
    800052b2:	f4f71ce3          	bne	a4,a5,8000520a <sys_open+0x4a>
    800052b6:	f4c42783          	lw	a5,-180(s0)
    800052ba:	d3b5                	beqz	a5,8000521e <sys_open+0x5e>
      iunlockput(ip);
    800052bc:	8526                	mv	a0,s1
    800052be:	b50fe0ef          	jal	8000360e <iunlockput>
      end_op();
    800052c2:	bbdfe0ef          	jal	80003e7e <end_op>
      return -1;
    800052c6:	557d                	li	a0,-1
    800052c8:	74aa                	ld	s1,168(sp)
    800052ca:	b7c1                	j	8000528a <sys_open+0xca>
      end_op();
    800052cc:	bb3fe0ef          	jal	80003e7e <end_op>
      return -1;
    800052d0:	557d                	li	a0,-1
    800052d2:	74aa                	ld	s1,168(sp)
    800052d4:	bf5d                	j	8000528a <sys_open+0xca>
    iunlockput(ip);
    800052d6:	8526                	mv	a0,s1
    800052d8:	b36fe0ef          	jal	8000360e <iunlockput>
    end_op();
    800052dc:	ba3fe0ef          	jal	80003e7e <end_op>
    return -1;
    800052e0:	557d                	li	a0,-1
    800052e2:	74aa                	ld	s1,168(sp)
    800052e4:	b75d                	j	8000528a <sys_open+0xca>
      fileclose(f);
    800052e6:	854a                	mv	a0,s2
    800052e8:	f4bfe0ef          	jal	80004232 <fileclose>
    800052ec:	69ea                	ld	s3,152(sp)
    iunlockput(ip);
    800052ee:	8526                	mv	a0,s1
    800052f0:	b1efe0ef          	jal	8000360e <iunlockput>
    end_op();
    800052f4:	b8bfe0ef          	jal	80003e7e <end_op>
    return -1;
    800052f8:	557d                	li	a0,-1
    800052fa:	74aa                	ld	s1,168(sp)
    800052fc:	790a                	ld	s2,160(sp)
    800052fe:	b771                	j	8000528a <sys_open+0xca>
    f->type = FD_DEVICE;
    80005300:	00e92023          	sw	a4,0(s2)
    f->major = ip->major;
    80005304:	04649783          	lh	a5,70(s1)
    80005308:	02f91223          	sh	a5,36(s2)
    8000530c:	bf35                	j	80005248 <sys_open+0x88>
    itrunc(ip);
    8000530e:	8526                	mv	a0,s1
    80005310:	9e0fe0ef          	jal	800034f0 <itrunc>
    80005314:	b795                	j	80005278 <sys_open+0xb8>

0000000080005316 <sys_mkdir>:

uint64
sys_mkdir(void)
{
    80005316:	7175                	addi	sp,sp,-144
    80005318:	e506                	sd	ra,136(sp)
    8000531a:	e122                	sd	s0,128(sp)
    8000531c:	0900                	addi	s0,sp,144
  char path[MAXPATH];
  struct inode *ip;

  begin_op();
    8000531e:	af1fe0ef          	jal	80003e0e <begin_op>
  if(argstr(0, path, MAXPATH) < 0 || (ip = create(path, T_DIR, 0, 0)) == 0){
    80005322:	08000613          	li	a2,128
    80005326:	f7040593          	addi	a1,s0,-144
    8000532a:	4501                	li	a0,0
    8000532c:	f54fd0ef          	jal	80002a80 <argstr>
    80005330:	02054363          	bltz	a0,80005356 <sys_mkdir+0x40>
    80005334:	4681                	li	a3,0
    80005336:	4601                	li	a2,0
    80005338:	4585                	li	a1,1
    8000533a:	f7040513          	addi	a0,s0,-144
    8000533e:	973ff0ef          	jal	80004cb0 <create>
    80005342:	c911                	beqz	a0,80005356 <sys_mkdir+0x40>
    end_op();
    return -1;
  }
  iunlockput(ip);
    80005344:	acafe0ef          	jal	8000360e <iunlockput>
  end_op();
    80005348:	b37fe0ef          	jal	80003e7e <end_op>
  return 0;
    8000534c:	4501                	li	a0,0
}
    8000534e:	60aa                	ld	ra,136(sp)
    80005350:	640a                	ld	s0,128(sp)
    80005352:	6149                	addi	sp,sp,144
    80005354:	8082                	ret
    end_op();
    80005356:	b29fe0ef          	jal	80003e7e <end_op>
    return -1;
    8000535a:	557d                	li	a0,-1
    8000535c:	bfcd                	j	8000534e <sys_mkdir+0x38>

000000008000535e <sys_mknod>:

uint64
sys_mknod(void)
{
    8000535e:	7135                	addi	sp,sp,-160
    80005360:	ed06                	sd	ra,152(sp)
    80005362:	e922                	sd	s0,144(sp)
    80005364:	1100                	addi	s0,sp,160
  struct inode *ip;
  char path[MAXPATH];
  int major, minor;

  begin_op();
    80005366:	aa9fe0ef          	jal	80003e0e <begin_op>
  argint(1, &major);
    8000536a:	f6c40593          	addi	a1,s0,-148
    8000536e:	4505                	li	a0,1
    80005370:	ed8fd0ef          	jal	80002a48 <argint>
  argint(2, &minor);
    80005374:	f6840593          	addi	a1,s0,-152
    80005378:	4509                	li	a0,2
    8000537a:	ecefd0ef          	jal	80002a48 <argint>
  if((argstr(0, path, MAXPATH)) < 0 ||
    8000537e:	08000613          	li	a2,128
    80005382:	f7040593          	addi	a1,s0,-144
    80005386:	4501                	li	a0,0
    80005388:	ef8fd0ef          	jal	80002a80 <argstr>
    8000538c:	02054563          	bltz	a0,800053b6 <sys_mknod+0x58>
     (ip = create(path, T_DEVICE, major, minor)) == 0){
    80005390:	f6841683          	lh	a3,-152(s0)
    80005394:	f6c41603          	lh	a2,-148(s0)
    80005398:	458d                	li	a1,3
    8000539a:	f7040513          	addi	a0,s0,-144
    8000539e:	913ff0ef          	jal	80004cb0 <create>
  if((argstr(0, path, MAXPATH)) < 0 ||
    800053a2:	c911                	beqz	a0,800053b6 <sys_mknod+0x58>
    end_op();
    return -1;
  }
  iunlockput(ip);
    800053a4:	a6afe0ef          	jal	8000360e <iunlockput>
  end_op();
    800053a8:	ad7fe0ef          	jal	80003e7e <end_op>
  return 0;
    800053ac:	4501                	li	a0,0
}
    800053ae:	60ea                	ld	ra,152(sp)
    800053b0:	644a                	ld	s0,144(sp)
    800053b2:	610d                	addi	sp,sp,160
    800053b4:	8082                	ret
    end_op();
    800053b6:	ac9fe0ef          	jal	80003e7e <end_op>
    return -1;
    800053ba:	557d                	li	a0,-1
    800053bc:	bfcd                	j	800053ae <sys_mknod+0x50>

00000000800053be <sys_chdir>:

uint64
sys_chdir(void)
{
    800053be:	7135                	addi	sp,sp,-160
    800053c0:	ed06                	sd	ra,152(sp)
    800053c2:	e922                	sd	s0,144(sp)
    800053c4:	e14a                	sd	s2,128(sp)
    800053c6:	1100                	addi	s0,sp,160
  char path[MAXPATH];
  struct inode *ip;
  struct proc *p = myproc();
    800053c8:	f6cfc0ef          	jal	80001b34 <myproc>
    800053cc:	892a                	mv	s2,a0
  
  begin_op();
    800053ce:	a41fe0ef          	jal	80003e0e <begin_op>
  if(argstr(0, path, MAXPATH) < 0 || (ip = namei(path)) == 0){
    800053d2:	08000613          	li	a2,128
    800053d6:	f6040593          	addi	a1,s0,-160
    800053da:	4501                	li	a0,0
    800053dc:	ea4fd0ef          	jal	80002a80 <argstr>
    800053e0:	04054363          	bltz	a0,80005426 <sys_chdir+0x68>
    800053e4:	e526                	sd	s1,136(sp)
    800053e6:	f6040513          	addi	a0,s0,-160
    800053ea:	847fe0ef          	jal	80003c30 <namei>
    800053ee:	84aa                	mv	s1,a0
    800053f0:	c915                	beqz	a0,80005424 <sys_chdir+0x66>
    end_op();
    return -1;
  }
  ilock(ip);
    800053f2:	810fe0ef          	jal	80003402 <ilock>
  if(ip->type != T_DIR){
    800053f6:	04449703          	lh	a4,68(s1)
    800053fa:	4785                	li	a5,1
    800053fc:	02f71963          	bne	a4,a5,8000542e <sys_chdir+0x70>
    iunlockput(ip);
    end_op();
    return -1;
  }
  iunlock(ip);
    80005400:	8526                	mv	a0,s1
    80005402:	8aefe0ef          	jal	800034b0 <iunlock>
  iput(p->cwd);
    80005406:	15093503          	ld	a0,336(s2)
    8000540a:	97afe0ef          	jal	80003584 <iput>
  end_op();
    8000540e:	a71fe0ef          	jal	80003e7e <end_op>
  p->cwd = ip;
    80005412:	14993823          	sd	s1,336(s2)
  return 0;
    80005416:	4501                	li	a0,0
    80005418:	64aa                	ld	s1,136(sp)
}
    8000541a:	60ea                	ld	ra,152(sp)
    8000541c:	644a                	ld	s0,144(sp)
    8000541e:	690a                	ld	s2,128(sp)
    80005420:	610d                	addi	sp,sp,160
    80005422:	8082                	ret
    80005424:	64aa                	ld	s1,136(sp)
    end_op();
    80005426:	a59fe0ef          	jal	80003e7e <end_op>
    return -1;
    8000542a:	557d                	li	a0,-1
    8000542c:	b7fd                	j	8000541a <sys_chdir+0x5c>
    iunlockput(ip);
    8000542e:	8526                	mv	a0,s1
    80005430:	9defe0ef          	jal	8000360e <iunlockput>
    end_op();
    80005434:	a4bfe0ef          	jal	80003e7e <end_op>
    return -1;
    80005438:	557d                	li	a0,-1
    8000543a:	64aa                	ld	s1,136(sp)
    8000543c:	bff9                	j	8000541a <sys_chdir+0x5c>

000000008000543e <sys_exec>:

uint64
sys_exec(void)
{
    8000543e:	7105                	addi	sp,sp,-480
    80005440:	ef86                	sd	ra,472(sp)
    80005442:	eba2                	sd	s0,464(sp)
    80005444:	1380                	addi	s0,sp,480
  char path[MAXPATH], *argv[MAXARG];
  int i;
  uint64 uargv, uarg;

  argaddr(1, &uargv);
    80005446:	e2840593          	addi	a1,s0,-472
    8000544a:	4505                	li	a0,1
    8000544c:	e18fd0ef          	jal	80002a64 <argaddr>
  if(argstr(0, path, MAXPATH) < 0) {
    80005450:	08000613          	li	a2,128
    80005454:	f3040593          	addi	a1,s0,-208
    80005458:	4501                	li	a0,0
    8000545a:	e26fd0ef          	jal	80002a80 <argstr>
    8000545e:	87aa                	mv	a5,a0
    return -1;
    80005460:	557d                	li	a0,-1
  if(argstr(0, path, MAXPATH) < 0) {
    80005462:	0e07c063          	bltz	a5,80005542 <sys_exec+0x104>
    80005466:	e7a6                	sd	s1,456(sp)
    80005468:	e3ca                	sd	s2,448(sp)
    8000546a:	ff4e                	sd	s3,440(sp)
    8000546c:	fb52                	sd	s4,432(sp)
    8000546e:	f756                	sd	s5,424(sp)
    80005470:	f35a                	sd	s6,416(sp)
    80005472:	ef5e                	sd	s7,408(sp)
  }
  memset(argv, 0, sizeof(argv));
    80005474:	e3040a13          	addi	s4,s0,-464
    80005478:	10000613          	li	a2,256
    8000547c:	4581                	li	a1,0
    8000547e:	8552                	mv	a0,s4
    80005480:	879fb0ef          	jal	80000cf8 <memset>
  for(i=0;; i++){
    if(i >= NELEM(argv)){
    80005484:	84d2                	mv	s1,s4
  memset(argv, 0, sizeof(argv));
    80005486:	89d2                	mv	s3,s4
    80005488:	4901                	li	s2,0
      goto bad;
    }
    if(fetchaddr(uargv+sizeof(uint64)*i, (uint64*)&uarg) < 0){
    8000548a:	e2040a93          	addi	s5,s0,-480
      break;
    }
    argv[i] = kalloc();
    if(argv[i] == 0)
      goto bad;
    if(fetchstr(uarg, argv[i], PGSIZE) < 0)
    8000548e:	6b05                	lui	s6,0x1
    if(i >= NELEM(argv)){
    80005490:	02000b93          	li	s7,32
    if(fetchaddr(uargv+sizeof(uint64)*i, (uint64*)&uarg) < 0){
    80005494:	00391513          	slli	a0,s2,0x3
    80005498:	85d6                	mv	a1,s5
    8000549a:	e2843783          	ld	a5,-472(s0)
    8000549e:	953e                	add	a0,a0,a5
    800054a0:	d1efd0ef          	jal	800029be <fetchaddr>
    800054a4:	02054663          	bltz	a0,800054d0 <sys_exec+0x92>
    if(uarg == 0){
    800054a8:	e2043783          	ld	a5,-480(s0)
    800054ac:	c7a1                	beqz	a5,800054f4 <sys_exec+0xb6>
    argv[i] = kalloc();
    800054ae:	e96fb0ef          	jal	80000b44 <kalloc>
    800054b2:	85aa                	mv	a1,a0
    800054b4:	00a9b023          	sd	a0,0(s3)
    if(argv[i] == 0)
    800054b8:	cd01                	beqz	a0,800054d0 <sys_exec+0x92>
    if(fetchstr(uarg, argv[i], PGSIZE) < 0)
    800054ba:	865a                	mv	a2,s6
    800054bc:	e2043503          	ld	a0,-480(s0)
    800054c0:	d48fd0ef          	jal	80002a08 <fetchstr>
    800054c4:	00054663          	bltz	a0,800054d0 <sys_exec+0x92>
    if(i >= NELEM(argv)){
    800054c8:	0905                	addi	s2,s2,1
    800054ca:	09a1                	addi	s3,s3,8
    800054cc:	fd7914e3          	bne	s2,s7,80005494 <sys_exec+0x56>
    kfree(argv[i]);

  return ret;

 bad:
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    800054d0:	100a0a13          	addi	s4,s4,256
    800054d4:	6088                	ld	a0,0(s1)
    800054d6:	cd31                	beqz	a0,80005532 <sys_exec+0xf4>
    kfree(argv[i]);
    800054d8:	d84fb0ef          	jal	80000a5c <kfree>
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    800054dc:	04a1                	addi	s1,s1,8
    800054de:	ff449be3          	bne	s1,s4,800054d4 <sys_exec+0x96>
  return -1;
    800054e2:	557d                	li	a0,-1
    800054e4:	64be                	ld	s1,456(sp)
    800054e6:	691e                	ld	s2,448(sp)
    800054e8:	79fa                	ld	s3,440(sp)
    800054ea:	7a5a                	ld	s4,432(sp)
    800054ec:	7aba                	ld	s5,424(sp)
    800054ee:	7b1a                	ld	s6,416(sp)
    800054f0:	6bfa                	ld	s7,408(sp)
    800054f2:	a881                	j	80005542 <sys_exec+0x104>
      argv[i] = 0;
    800054f4:	0009079b          	sext.w	a5,s2
    800054f8:	e3040593          	addi	a1,s0,-464
    800054fc:	078e                	slli	a5,a5,0x3
    800054fe:	97ae                	add	a5,a5,a1
    80005500:	0007b023          	sd	zero,0(a5)
  int ret = kexec(path, argv);
    80005504:	f3040513          	addi	a0,s0,-208
    80005508:	b76ff0ef          	jal	8000487e <kexec>
    8000550c:	892a                	mv	s2,a0
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    8000550e:	100a0a13          	addi	s4,s4,256
    80005512:	6088                	ld	a0,0(s1)
    80005514:	c511                	beqz	a0,80005520 <sys_exec+0xe2>
    kfree(argv[i]);
    80005516:	d46fb0ef          	jal	80000a5c <kfree>
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    8000551a:	04a1                	addi	s1,s1,8
    8000551c:	ff449be3          	bne	s1,s4,80005512 <sys_exec+0xd4>
  return ret;
    80005520:	854a                	mv	a0,s2
    80005522:	64be                	ld	s1,456(sp)
    80005524:	691e                	ld	s2,448(sp)
    80005526:	79fa                	ld	s3,440(sp)
    80005528:	7a5a                	ld	s4,432(sp)
    8000552a:	7aba                	ld	s5,424(sp)
    8000552c:	7b1a                	ld	s6,416(sp)
    8000552e:	6bfa                	ld	s7,408(sp)
    80005530:	a809                	j	80005542 <sys_exec+0x104>
  return -1;
    80005532:	557d                	li	a0,-1
    80005534:	64be                	ld	s1,456(sp)
    80005536:	691e                	ld	s2,448(sp)
    80005538:	79fa                	ld	s3,440(sp)
    8000553a:	7a5a                	ld	s4,432(sp)
    8000553c:	7aba                	ld	s5,424(sp)
    8000553e:	7b1a                	ld	s6,416(sp)
    80005540:	6bfa                	ld	s7,408(sp)
}
    80005542:	60fe                	ld	ra,472(sp)
    80005544:	645e                	ld	s0,464(sp)
    80005546:	613d                	addi	sp,sp,480
    80005548:	8082                	ret

000000008000554a <sys_pipe>:

uint64
sys_pipe(void)
{
    8000554a:	7139                	addi	sp,sp,-64
    8000554c:	fc06                	sd	ra,56(sp)
    8000554e:	f822                	sd	s0,48(sp)
    80005550:	f426                	sd	s1,40(sp)
    80005552:	0080                	addi	s0,sp,64
  uint64 fdarray; // user pointer to array of two integers
  struct file *rf, *wf;
  int fd0, fd1;
  struct proc *p = myproc();
    80005554:	de0fc0ef          	jal	80001b34 <myproc>
    80005558:	84aa                	mv	s1,a0

  argaddr(0, &fdarray);
    8000555a:	fd840593          	addi	a1,s0,-40
    8000555e:	4501                	li	a0,0
    80005560:	d04fd0ef          	jal	80002a64 <argaddr>
  if(pipealloc(&rf, &wf) < 0)
    80005564:	fc840593          	addi	a1,s0,-56
    80005568:	fd040513          	addi	a0,s0,-48
    8000556c:	fe3fe0ef          	jal	8000454e <pipealloc>
    return -1;
    80005570:	57fd                	li	a5,-1
  if(pipealloc(&rf, &wf) < 0)
    80005572:	0a054763          	bltz	a0,80005620 <sys_pipe+0xd6>
  fd0 = -1;
    80005576:	fcf42223          	sw	a5,-60(s0)
  if((fd0 = fdalloc(rf)) < 0 || (fd1 = fdalloc(wf)) < 0){
    8000557a:	fd043503          	ld	a0,-48(s0)
    8000557e:	ef2ff0ef          	jal	80004c70 <fdalloc>
    80005582:	fca42223          	sw	a0,-60(s0)
    80005586:	08054463          	bltz	a0,8000560e <sys_pipe+0xc4>
    8000558a:	fc843503          	ld	a0,-56(s0)
    8000558e:	ee2ff0ef          	jal	80004c70 <fdalloc>
    80005592:	fca42023          	sw	a0,-64(s0)
    80005596:	06054263          	bltz	a0,800055fa <sys_pipe+0xb0>
      p->ofile[fd0] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  if(copyout(p->pagetable, fdarray, (char*)&fd0, sizeof(fd0)) < 0 ||
    8000559a:	4691                	li	a3,4
    8000559c:	fc440613          	addi	a2,s0,-60
    800055a0:	fd843583          	ld	a1,-40(s0)
    800055a4:	68a8                	ld	a0,80(s1)
    800055a6:	8aefc0ef          	jal	80001654 <copyout>
    800055aa:	00054e63          	bltz	a0,800055c6 <sys_pipe+0x7c>
     copyout(p->pagetable, fdarray+sizeof(fd0), (char *)&fd1, sizeof(fd1)) < 0){
    800055ae:	4691                	li	a3,4
    800055b0:	fc040613          	addi	a2,s0,-64
    800055b4:	fd843583          	ld	a1,-40(s0)
    800055b8:	95b6                	add	a1,a1,a3
    800055ba:	68a8                	ld	a0,80(s1)
    800055bc:	898fc0ef          	jal	80001654 <copyout>
    p->ofile[fd1] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  return 0;
    800055c0:	4781                	li	a5,0
  if(copyout(p->pagetable, fdarray, (char*)&fd0, sizeof(fd0)) < 0 ||
    800055c2:	04055f63          	bgez	a0,80005620 <sys_pipe+0xd6>
    p->ofile[fd0] = 0;
    800055c6:	fc442783          	lw	a5,-60(s0)
    800055ca:	078e                	slli	a5,a5,0x3
    800055cc:	0d078793          	addi	a5,a5,208
    800055d0:	97a6                	add	a5,a5,s1
    800055d2:	0007b023          	sd	zero,0(a5)
    p->ofile[fd1] = 0;
    800055d6:	fc042783          	lw	a5,-64(s0)
    800055da:	078e                	slli	a5,a5,0x3
    800055dc:	0d078793          	addi	a5,a5,208
    800055e0:	97a6                	add	a5,a5,s1
    800055e2:	0007b023          	sd	zero,0(a5)
    fileclose(rf);
    800055e6:	fd043503          	ld	a0,-48(s0)
    800055ea:	c49fe0ef          	jal	80004232 <fileclose>
    fileclose(wf);
    800055ee:	fc843503          	ld	a0,-56(s0)
    800055f2:	c41fe0ef          	jal	80004232 <fileclose>
    return -1;
    800055f6:	57fd                	li	a5,-1
    800055f8:	a025                	j	80005620 <sys_pipe+0xd6>
    if(fd0 >= 0)
    800055fa:	fc442783          	lw	a5,-60(s0)
    800055fe:	0007c863          	bltz	a5,8000560e <sys_pipe+0xc4>
      p->ofile[fd0] = 0;
    80005602:	078e                	slli	a5,a5,0x3
    80005604:	0d078793          	addi	a5,a5,208
    80005608:	97a6                	add	a5,a5,s1
    8000560a:	0007b023          	sd	zero,0(a5)
    fileclose(rf);
    8000560e:	fd043503          	ld	a0,-48(s0)
    80005612:	c21fe0ef          	jal	80004232 <fileclose>
    fileclose(wf);
    80005616:	fc843503          	ld	a0,-56(s0)
    8000561a:	c19fe0ef          	jal	80004232 <fileclose>
    return -1;
    8000561e:	57fd                	li	a5,-1
}
    80005620:	853e                	mv	a0,a5
    80005622:	70e2                	ld	ra,56(sp)
    80005624:	7442                	ld	s0,48(sp)
    80005626:	74a2                	ld	s1,40(sp)
    80005628:	6121                	addi	sp,sp,64
    8000562a:	8082                	ret
    8000562c:	0000                	unimp
	...

0000000080005630 <kernelvec>:
.globl kerneltrap
.globl kernelvec
.align 4
kernelvec:
        # make room to save registers.
        addi sp, sp, -256
    80005630:	7111                	addi	sp,sp,-256

        # save caller-saved registers.
        sd ra, 0(sp)
    80005632:	e006                	sd	ra,0(sp)
        # sd sp, 8(sp)
        sd gp, 16(sp)
    80005634:	e80e                	sd	gp,16(sp)
        sd tp, 24(sp)
    80005636:	ec12                	sd	tp,24(sp)
        sd t0, 32(sp)
    80005638:	f016                	sd	t0,32(sp)
        sd t1, 40(sp)
    8000563a:	f41a                	sd	t1,40(sp)
        sd t2, 48(sp)
    8000563c:	f81e                	sd	t2,48(sp)
        sd a0, 72(sp)
    8000563e:	e4aa                	sd	a0,72(sp)
        sd a1, 80(sp)
    80005640:	e8ae                	sd	a1,80(sp)
        sd a2, 88(sp)
    80005642:	ecb2                	sd	a2,88(sp)
        sd a3, 96(sp)
    80005644:	f0b6                	sd	a3,96(sp)
        sd a4, 104(sp)
    80005646:	f4ba                	sd	a4,104(sp)
        sd a5, 112(sp)
    80005648:	f8be                	sd	a5,112(sp)
        sd a6, 120(sp)
    8000564a:	fcc2                	sd	a6,120(sp)
        sd a7, 128(sp)
    8000564c:	e146                	sd	a7,128(sp)
        sd t3, 216(sp)
    8000564e:	edf2                	sd	t3,216(sp)
        sd t4, 224(sp)
    80005650:	f1f6                	sd	t4,224(sp)
        sd t5, 232(sp)
    80005652:	f5fa                	sd	t5,232(sp)
        sd t6, 240(sp)
    80005654:	f9fe                	sd	t6,240(sp)

        # call the C trap handler in trap.c
        call kerneltrap
    80005656:	a76fd0ef          	jal	800028cc <kerneltrap>

        # restore registers.
        ld ra, 0(sp)
    8000565a:	6082                	ld	ra,0(sp)
        # ld sp, 8(sp)
        ld gp, 16(sp)
    8000565c:	61c2                	ld	gp,16(sp)
        # not tp (contains hartid), in case we moved CPUs
        ld t0, 32(sp)
    8000565e:	7282                	ld	t0,32(sp)
        ld t1, 40(sp)
    80005660:	7322                	ld	t1,40(sp)
        ld t2, 48(sp)
    80005662:	73c2                	ld	t2,48(sp)
        ld a0, 72(sp)
    80005664:	6526                	ld	a0,72(sp)
        ld a1, 80(sp)
    80005666:	65c6                	ld	a1,80(sp)
        ld a2, 88(sp)
    80005668:	6666                	ld	a2,88(sp)
        ld a3, 96(sp)
    8000566a:	7686                	ld	a3,96(sp)
        ld a4, 104(sp)
    8000566c:	7726                	ld	a4,104(sp)
        ld a5, 112(sp)
    8000566e:	77c6                	ld	a5,112(sp)
        ld a6, 120(sp)
    80005670:	7866                	ld	a6,120(sp)
        ld a7, 128(sp)
    80005672:	688a                	ld	a7,128(sp)
        ld t3, 216(sp)
    80005674:	6e6e                	ld	t3,216(sp)
        ld t4, 224(sp)
    80005676:	7e8e                	ld	t4,224(sp)
        ld t5, 232(sp)
    80005678:	7f2e                	ld	t5,232(sp)
        ld t6, 240(sp)
    8000567a:	7fce                	ld	t6,240(sp)

        addi sp, sp, 256
    8000567c:	6111                	addi	sp,sp,256

        # return to whatever we were doing in the kernel.
        sret
    8000567e:	10200073          	sret
    80005682:	00000013          	nop
    80005686:	00000013          	nop
    8000568a:	00000013          	nop

000000008000568e <plicinit>:
// the riscv Platform Level Interrupt Controller (PLIC).
//

void
plicinit(void)
{
    8000568e:	1141                	addi	sp,sp,-16
    80005690:	e406                	sd	ra,8(sp)
    80005692:	e022                	sd	s0,0(sp)
    80005694:	0800                	addi	s0,sp,16
  // set desired IRQ priorities non-zero (otherwise disabled).
  *(uint32*)(PLIC + UART0_IRQ*4) = 1;
    80005696:	0c000737          	lui	a4,0xc000
    8000569a:	4785                	li	a5,1
    8000569c:	d71c                	sw	a5,40(a4)
  *(uint32*)(PLIC + VIRTIO0_IRQ*4) = 1;
    8000569e:	c35c                	sw	a5,4(a4)
}
    800056a0:	60a2                	ld	ra,8(sp)
    800056a2:	6402                	ld	s0,0(sp)
    800056a4:	0141                	addi	sp,sp,16
    800056a6:	8082                	ret

00000000800056a8 <plicinithart>:

void
plicinithart(void)
{
    800056a8:	1141                	addi	sp,sp,-16
    800056aa:	e406                	sd	ra,8(sp)
    800056ac:	e022                	sd	s0,0(sp)
    800056ae:	0800                	addi	s0,sp,16
  int hart = cpuid();
    800056b0:	c50fc0ef          	jal	80001b00 <cpuid>
  
  // set enable bits for this hart's S-mode
  // for the uart and virtio disk.
  *(uint32*)PLIC_SENABLE(hart) = (1 << UART0_IRQ) | (1 << VIRTIO0_IRQ);
    800056b4:	0085171b          	slliw	a4,a0,0x8
    800056b8:	0c0027b7          	lui	a5,0xc002
    800056bc:	97ba                	add	a5,a5,a4
    800056be:	40200713          	li	a4,1026
    800056c2:	08e7a023          	sw	a4,128(a5) # c002080 <_entry-0x73ffdf80>

  // set this hart's S-mode priority threshold to 0.
  *(uint32*)PLIC_SPRIORITY(hart) = 0;
    800056c6:	00d5151b          	slliw	a0,a0,0xd
    800056ca:	0c2017b7          	lui	a5,0xc201
    800056ce:	97aa                	add	a5,a5,a0
    800056d0:	0007a023          	sw	zero,0(a5) # c201000 <_entry-0x73dff000>
}
    800056d4:	60a2                	ld	ra,8(sp)
    800056d6:	6402                	ld	s0,0(sp)
    800056d8:	0141                	addi	sp,sp,16
    800056da:	8082                	ret

00000000800056dc <plic_claim>:

// ask the PLIC what interrupt we should serve.
int
plic_claim(void)
{
    800056dc:	1141                	addi	sp,sp,-16
    800056de:	e406                	sd	ra,8(sp)
    800056e0:	e022                	sd	s0,0(sp)
    800056e2:	0800                	addi	s0,sp,16
  int hart = cpuid();
    800056e4:	c1cfc0ef          	jal	80001b00 <cpuid>
  int irq = *(uint32*)PLIC_SCLAIM(hart);
    800056e8:	00d5151b          	slliw	a0,a0,0xd
    800056ec:	0c2017b7          	lui	a5,0xc201
    800056f0:	97aa                	add	a5,a5,a0
  return irq;
}
    800056f2:	43c8                	lw	a0,4(a5)
    800056f4:	60a2                	ld	ra,8(sp)
    800056f6:	6402                	ld	s0,0(sp)
    800056f8:	0141                	addi	sp,sp,16
    800056fa:	8082                	ret

00000000800056fc <plic_complete>:

// tell the PLIC we've served this IRQ.
void
plic_complete(int irq)
{
    800056fc:	1101                	addi	sp,sp,-32
    800056fe:	ec06                	sd	ra,24(sp)
    80005700:	e822                	sd	s0,16(sp)
    80005702:	e426                	sd	s1,8(sp)
    80005704:	1000                	addi	s0,sp,32
    80005706:	84aa                	mv	s1,a0
  int hart = cpuid();
    80005708:	bf8fc0ef          	jal	80001b00 <cpuid>
  *(uint32*)PLIC_SCLAIM(hart) = irq;
    8000570c:	00d5179b          	slliw	a5,a0,0xd
    80005710:	0c201737          	lui	a4,0xc201
    80005714:	97ba                	add	a5,a5,a4
    80005716:	c3c4                	sw	s1,4(a5)
}
    80005718:	60e2                	ld	ra,24(sp)
    8000571a:	6442                	ld	s0,16(sp)
    8000571c:	64a2                	ld	s1,8(sp)
    8000571e:	6105                	addi	sp,sp,32
    80005720:	8082                	ret

0000000080005722 <free_desc>:
}

// mark a descriptor as free.
static void
free_desc(int i)
{
    80005722:	1141                	addi	sp,sp,-16
    80005724:	e406                	sd	ra,8(sp)
    80005726:	e022                	sd	s0,0(sp)
    80005728:	0800                	addi	s0,sp,16
  if(i >= NUM)
    8000572a:	479d                	li	a5,7
    8000572c:	04a7ca63          	blt	a5,a0,80005780 <free_desc+0x5e>
    panic("free_desc 1");
  if(disk.free[i])
    80005730:	0002a797          	auipc	a5,0x2a
    80005734:	a9878793          	addi	a5,a5,-1384 # 8002f1c8 <disk>
    80005738:	97aa                	add	a5,a5,a0
    8000573a:	0187c783          	lbu	a5,24(a5)
    8000573e:	e7b9                	bnez	a5,8000578c <free_desc+0x6a>
    panic("free_desc 2");
  disk.desc[i].addr = 0;
    80005740:	00451693          	slli	a3,a0,0x4
    80005744:	0002a797          	auipc	a5,0x2a
    80005748:	a8478793          	addi	a5,a5,-1404 # 8002f1c8 <disk>
    8000574c:	6398                	ld	a4,0(a5)
    8000574e:	9736                	add	a4,a4,a3
    80005750:	00073023          	sd	zero,0(a4) # c201000 <_entry-0x73dff000>
  disk.desc[i].len = 0;
    80005754:	6398                	ld	a4,0(a5)
    80005756:	9736                	add	a4,a4,a3
    80005758:	00072423          	sw	zero,8(a4)
  disk.desc[i].flags = 0;
    8000575c:	00071623          	sh	zero,12(a4)
  disk.desc[i].next = 0;
    80005760:	00071723          	sh	zero,14(a4)
  disk.free[i] = 1;
    80005764:	97aa                	add	a5,a5,a0
    80005766:	4705                	li	a4,1
    80005768:	00e78c23          	sb	a4,24(a5)
  wakeup(&disk.free[0]);
    8000576c:	0002a517          	auipc	a0,0x2a
    80005770:	a7450513          	addi	a0,a0,-1420 # 8002f1e0 <disk+0x18>
    80005774:	a0bfc0ef          	jal	8000217e <wakeup>
}
    80005778:	60a2                	ld	ra,8(sp)
    8000577a:	6402                	ld	s0,0(sp)
    8000577c:	0141                	addi	sp,sp,16
    8000577e:	8082                	ret
    panic("free_desc 1");
    80005780:	00002517          	auipc	a0,0x2
    80005784:	02850513          	addi	a0,a0,40 # 800077a8 <etext+0x7a8>
    80005788:	89cfb0ef          	jal	80000824 <panic>
    panic("free_desc 2");
    8000578c:	00002517          	auipc	a0,0x2
    80005790:	02c50513          	addi	a0,a0,44 # 800077b8 <etext+0x7b8>
    80005794:	890fb0ef          	jal	80000824 <panic>

0000000080005798 <virtio_disk_init>:
{
    80005798:	1101                	addi	sp,sp,-32
    8000579a:	ec06                	sd	ra,24(sp)
    8000579c:	e822                	sd	s0,16(sp)
    8000579e:	e426                	sd	s1,8(sp)
    800057a0:	e04a                	sd	s2,0(sp)
    800057a2:	1000                	addi	s0,sp,32
  initlock(&disk.vdisk_lock, "virtio_disk");
    800057a4:	00002597          	auipc	a1,0x2
    800057a8:	02458593          	addi	a1,a1,36 # 800077c8 <etext+0x7c8>
    800057ac:	0002a517          	auipc	a0,0x2a
    800057b0:	b4450513          	addi	a0,a0,-1212 # 8002f2f0 <disk+0x128>
    800057b4:	beafb0ef          	jal	80000b9e <initlock>
  if(*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    800057b8:	100017b7          	lui	a5,0x10001
    800057bc:	4398                	lw	a4,0(a5)
    800057be:	2701                	sext.w	a4,a4
    800057c0:	747277b7          	lui	a5,0x74727
    800057c4:	97678793          	addi	a5,a5,-1674 # 74726976 <_entry-0xb8d968a>
    800057c8:	14f71863          	bne	a4,a5,80005918 <virtio_disk_init+0x180>
     *R(VIRTIO_MMIO_VERSION) != 2 ||
    800057cc:	100017b7          	lui	a5,0x10001
    800057d0:	43dc                	lw	a5,4(a5)
    800057d2:	2781                	sext.w	a5,a5
  if(*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    800057d4:	4709                	li	a4,2
    800057d6:	14e79163          	bne	a5,a4,80005918 <virtio_disk_init+0x180>
     *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    800057da:	100017b7          	lui	a5,0x10001
    800057de:	479c                	lw	a5,8(a5)
    800057e0:	2781                	sext.w	a5,a5
     *R(VIRTIO_MMIO_VERSION) != 2 ||
    800057e2:	12e79b63          	bne	a5,a4,80005918 <virtio_disk_init+0x180>
     *R(VIRTIO_MMIO_VENDOR_ID) != 0x554d4551){
    800057e6:	100017b7          	lui	a5,0x10001
    800057ea:	47d8                	lw	a4,12(a5)
    800057ec:	2701                	sext.w	a4,a4
     *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    800057ee:	554d47b7          	lui	a5,0x554d4
    800057f2:	55178793          	addi	a5,a5,1361 # 554d4551 <_entry-0x2ab2baaf>
    800057f6:	12f71163          	bne	a4,a5,80005918 <virtio_disk_init+0x180>
  *R(VIRTIO_MMIO_STATUS) = status;
    800057fa:	100017b7          	lui	a5,0x10001
    800057fe:	0607a823          	sw	zero,112(a5) # 10001070 <_entry-0x6fffef90>
  *R(VIRTIO_MMIO_STATUS) = status;
    80005802:	4705                	li	a4,1
    80005804:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005806:	470d                	li	a4,3
    80005808:	dbb8                	sw	a4,112(a5)
  uint64 features = *R(VIRTIO_MMIO_DEVICE_FEATURES);
    8000580a:	10001737          	lui	a4,0x10001
    8000580e:	4b18                	lw	a4,16(a4)
  features &= ~(1 << VIRTIO_RING_F_INDIRECT_DESC);
    80005810:	c7ffe6b7          	lui	a3,0xc7ffe
    80005814:	75f68693          	addi	a3,a3,1887 # ffffffffc7ffe75f <end+0xffffffff47fcf457>
  *R(VIRTIO_MMIO_DRIVER_FEATURES) = features;
    80005818:	8f75                	and	a4,a4,a3
    8000581a:	100016b7          	lui	a3,0x10001
    8000581e:	d298                	sw	a4,32(a3)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005820:	472d                	li	a4,11
    80005822:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005824:	07078793          	addi	a5,a5,112
  status = *R(VIRTIO_MMIO_STATUS);
    80005828:	439c                	lw	a5,0(a5)
    8000582a:	0007891b          	sext.w	s2,a5
  if(!(status & VIRTIO_CONFIG_S_FEATURES_OK))
    8000582e:	8ba1                	andi	a5,a5,8
    80005830:	0e078a63          	beqz	a5,80005924 <virtio_disk_init+0x18c>
  *R(VIRTIO_MMIO_QUEUE_SEL) = 0;
    80005834:	100017b7          	lui	a5,0x10001
    80005838:	0207a823          	sw	zero,48(a5) # 10001030 <_entry-0x6fffefd0>
  if(*R(VIRTIO_MMIO_QUEUE_READY))
    8000583c:	43fc                	lw	a5,68(a5)
    8000583e:	2781                	sext.w	a5,a5
    80005840:	0e079863          	bnez	a5,80005930 <virtio_disk_init+0x198>
  uint32 max = *R(VIRTIO_MMIO_QUEUE_NUM_MAX);
    80005844:	100017b7          	lui	a5,0x10001
    80005848:	5bdc                	lw	a5,52(a5)
    8000584a:	2781                	sext.w	a5,a5
  if(max == 0)
    8000584c:	0e078863          	beqz	a5,8000593c <virtio_disk_init+0x1a4>
  if(max < NUM)
    80005850:	471d                	li	a4,7
    80005852:	0ef77b63          	bgeu	a4,a5,80005948 <virtio_disk_init+0x1b0>
  disk.desc = kalloc();
    80005856:	aeefb0ef          	jal	80000b44 <kalloc>
    8000585a:	0002a497          	auipc	s1,0x2a
    8000585e:	96e48493          	addi	s1,s1,-1682 # 8002f1c8 <disk>
    80005862:	e088                	sd	a0,0(s1)
  disk.avail = kalloc();
    80005864:	ae0fb0ef          	jal	80000b44 <kalloc>
    80005868:	e488                	sd	a0,8(s1)
  disk.used = kalloc();
    8000586a:	adafb0ef          	jal	80000b44 <kalloc>
    8000586e:	87aa                	mv	a5,a0
    80005870:	e888                	sd	a0,16(s1)
  if(!disk.desc || !disk.avail || !disk.used)
    80005872:	6088                	ld	a0,0(s1)
    80005874:	0e050063          	beqz	a0,80005954 <virtio_disk_init+0x1bc>
    80005878:	0002a717          	auipc	a4,0x2a
    8000587c:	95873703          	ld	a4,-1704(a4) # 8002f1d0 <disk+0x8>
    80005880:	cb71                	beqz	a4,80005954 <virtio_disk_init+0x1bc>
    80005882:	cbe9                	beqz	a5,80005954 <virtio_disk_init+0x1bc>
  memset(disk.desc, 0, PGSIZE);
    80005884:	6605                	lui	a2,0x1
    80005886:	4581                	li	a1,0
    80005888:	c70fb0ef          	jal	80000cf8 <memset>
  memset(disk.avail, 0, PGSIZE);
    8000588c:	0002a497          	auipc	s1,0x2a
    80005890:	93c48493          	addi	s1,s1,-1732 # 8002f1c8 <disk>
    80005894:	6605                	lui	a2,0x1
    80005896:	4581                	li	a1,0
    80005898:	6488                	ld	a0,8(s1)
    8000589a:	c5efb0ef          	jal	80000cf8 <memset>
  memset(disk.used, 0, PGSIZE);
    8000589e:	6605                	lui	a2,0x1
    800058a0:	4581                	li	a1,0
    800058a2:	6888                	ld	a0,16(s1)
    800058a4:	c54fb0ef          	jal	80000cf8 <memset>
  *R(VIRTIO_MMIO_QUEUE_NUM) = NUM;
    800058a8:	100017b7          	lui	a5,0x10001
    800058ac:	4721                	li	a4,8
    800058ae:	df98                	sw	a4,56(a5)
  *R(VIRTIO_MMIO_QUEUE_DESC_LOW) = (uint64)disk.desc;
    800058b0:	4098                	lw	a4,0(s1)
    800058b2:	08e7a023          	sw	a4,128(a5) # 10001080 <_entry-0x6fffef80>
  *R(VIRTIO_MMIO_QUEUE_DESC_HIGH) = (uint64)disk.desc >> 32;
    800058b6:	40d8                	lw	a4,4(s1)
    800058b8:	08e7a223          	sw	a4,132(a5)
  *R(VIRTIO_MMIO_DRIVER_DESC_LOW) = (uint64)disk.avail;
    800058bc:	649c                	ld	a5,8(s1)
    800058be:	0007869b          	sext.w	a3,a5
    800058c2:	10001737          	lui	a4,0x10001
    800058c6:	08d72823          	sw	a3,144(a4) # 10001090 <_entry-0x6fffef70>
  *R(VIRTIO_MMIO_DRIVER_DESC_HIGH) = (uint64)disk.avail >> 32;
    800058ca:	9781                	srai	a5,a5,0x20
    800058cc:	08f72a23          	sw	a5,148(a4)
  *R(VIRTIO_MMIO_DEVICE_DESC_LOW) = (uint64)disk.used;
    800058d0:	689c                	ld	a5,16(s1)
    800058d2:	0007869b          	sext.w	a3,a5
    800058d6:	0ad72023          	sw	a3,160(a4)
  *R(VIRTIO_MMIO_DEVICE_DESC_HIGH) = (uint64)disk.used >> 32;
    800058da:	9781                	srai	a5,a5,0x20
    800058dc:	0af72223          	sw	a5,164(a4)
  *R(VIRTIO_MMIO_QUEUE_READY) = 0x1;
    800058e0:	4785                	li	a5,1
    800058e2:	c37c                	sw	a5,68(a4)
    disk.free[i] = 1;
    800058e4:	00f48c23          	sb	a5,24(s1)
    800058e8:	00f48ca3          	sb	a5,25(s1)
    800058ec:	00f48d23          	sb	a5,26(s1)
    800058f0:	00f48da3          	sb	a5,27(s1)
    800058f4:	00f48e23          	sb	a5,28(s1)
    800058f8:	00f48ea3          	sb	a5,29(s1)
    800058fc:	00f48f23          	sb	a5,30(s1)
    80005900:	00f48fa3          	sb	a5,31(s1)
  status |= VIRTIO_CONFIG_S_DRIVER_OK;
    80005904:	00496913          	ori	s2,s2,4
  *R(VIRTIO_MMIO_STATUS) = status;
    80005908:	07272823          	sw	s2,112(a4)
}
    8000590c:	60e2                	ld	ra,24(sp)
    8000590e:	6442                	ld	s0,16(sp)
    80005910:	64a2                	ld	s1,8(sp)
    80005912:	6902                	ld	s2,0(sp)
    80005914:	6105                	addi	sp,sp,32
    80005916:	8082                	ret
    panic("could not find virtio disk");
    80005918:	00002517          	auipc	a0,0x2
    8000591c:	ec050513          	addi	a0,a0,-320 # 800077d8 <etext+0x7d8>
    80005920:	f05fa0ef          	jal	80000824 <panic>
    panic("virtio disk FEATURES_OK unset");
    80005924:	00002517          	auipc	a0,0x2
    80005928:	ed450513          	addi	a0,a0,-300 # 800077f8 <etext+0x7f8>
    8000592c:	ef9fa0ef          	jal	80000824 <panic>
    panic("virtio disk should not be ready");
    80005930:	00002517          	auipc	a0,0x2
    80005934:	ee850513          	addi	a0,a0,-280 # 80007818 <etext+0x818>
    80005938:	eedfa0ef          	jal	80000824 <panic>
    panic("virtio disk has no queue 0");
    8000593c:	00002517          	auipc	a0,0x2
    80005940:	efc50513          	addi	a0,a0,-260 # 80007838 <etext+0x838>
    80005944:	ee1fa0ef          	jal	80000824 <panic>
    panic("virtio disk max queue too short");
    80005948:	00002517          	auipc	a0,0x2
    8000594c:	f1050513          	addi	a0,a0,-240 # 80007858 <etext+0x858>
    80005950:	ed5fa0ef          	jal	80000824 <panic>
    panic("virtio disk kalloc");
    80005954:	00002517          	auipc	a0,0x2
    80005958:	f2450513          	addi	a0,a0,-220 # 80007878 <etext+0x878>
    8000595c:	ec9fa0ef          	jal	80000824 <panic>

0000000080005960 <virtio_disk_rw>:
  return 0;
}

void
virtio_disk_rw(struct buf *b, int write)
{
    80005960:	711d                	addi	sp,sp,-96
    80005962:	ec86                	sd	ra,88(sp)
    80005964:	e8a2                	sd	s0,80(sp)
    80005966:	e4a6                	sd	s1,72(sp)
    80005968:	e0ca                	sd	s2,64(sp)
    8000596a:	fc4e                	sd	s3,56(sp)
    8000596c:	f852                	sd	s4,48(sp)
    8000596e:	f456                	sd	s5,40(sp)
    80005970:	f05a                	sd	s6,32(sp)
    80005972:	ec5e                	sd	s7,24(sp)
    80005974:	e862                	sd	s8,16(sp)
    80005976:	1080                	addi	s0,sp,96
    80005978:	89aa                	mv	s3,a0
    8000597a:	8b2e                	mv	s6,a1
  uint64 sector = b->blockno * (BSIZE / 512);
    8000597c:	00c52b83          	lw	s7,12(a0)
    80005980:	001b9b9b          	slliw	s7,s7,0x1
    80005984:	1b82                	slli	s7,s7,0x20
    80005986:	020bdb93          	srli	s7,s7,0x20

  acquire(&disk.vdisk_lock);
    8000598a:	0002a517          	auipc	a0,0x2a
    8000598e:	96650513          	addi	a0,a0,-1690 # 8002f2f0 <disk+0x128>
    80005992:	a96fb0ef          	jal	80000c28 <acquire>
  for(int i = 0; i < NUM; i++){
    80005996:	44a1                	li	s1,8
      disk.free[i] = 0;
    80005998:	0002aa97          	auipc	s5,0x2a
    8000599c:	830a8a93          	addi	s5,s5,-2000 # 8002f1c8 <disk>
  for(int i = 0; i < 3; i++){
    800059a0:	4a0d                	li	s4,3
    idx[i] = alloc_desc();
    800059a2:	5c7d                	li	s8,-1
    800059a4:	a095                	j	80005a08 <virtio_disk_rw+0xa8>
      disk.free[i] = 0;
    800059a6:	00fa8733          	add	a4,s5,a5
    800059aa:	00070c23          	sb	zero,24(a4)
    idx[i] = alloc_desc();
    800059ae:	c19c                	sw	a5,0(a1)
    if(idx[i] < 0){
    800059b0:	0207c563          	bltz	a5,800059da <virtio_disk_rw+0x7a>
  for(int i = 0; i < 3; i++){
    800059b4:	2905                	addiw	s2,s2,1
    800059b6:	0611                	addi	a2,a2,4 # 1004 <_entry-0x7fffeffc>
    800059b8:	05490c63          	beq	s2,s4,80005a10 <virtio_disk_rw+0xb0>
    idx[i] = alloc_desc();
    800059bc:	85b2                	mv	a1,a2
  for(int i = 0; i < NUM; i++){
    800059be:	0002a717          	auipc	a4,0x2a
    800059c2:	80a70713          	addi	a4,a4,-2038 # 8002f1c8 <disk>
    800059c6:	4781                	li	a5,0
    if(disk.free[i]){
    800059c8:	01874683          	lbu	a3,24(a4)
    800059cc:	fee9                	bnez	a3,800059a6 <virtio_disk_rw+0x46>
  for(int i = 0; i < NUM; i++){
    800059ce:	2785                	addiw	a5,a5,1
    800059d0:	0705                	addi	a4,a4,1
    800059d2:	fe979be3          	bne	a5,s1,800059c8 <virtio_disk_rw+0x68>
    idx[i] = alloc_desc();
    800059d6:	0185a023          	sw	s8,0(a1)
      for(int j = 0; j < i; j++)
    800059da:	01205d63          	blez	s2,800059f4 <virtio_disk_rw+0x94>
        free_desc(idx[j]);
    800059de:	fa042503          	lw	a0,-96(s0)
    800059e2:	d41ff0ef          	jal	80005722 <free_desc>
      for(int j = 0; j < i; j++)
    800059e6:	4785                	li	a5,1
    800059e8:	0127d663          	bge	a5,s2,800059f4 <virtio_disk_rw+0x94>
        free_desc(idx[j]);
    800059ec:	fa442503          	lw	a0,-92(s0)
    800059f0:	d33ff0ef          	jal	80005722 <free_desc>
  int idx[3];
  while(1){
    if(alloc3_desc(idx) == 0) {
      break;
    }
    sleep(&disk.free[0], &disk.vdisk_lock);
    800059f4:	0002a597          	auipc	a1,0x2a
    800059f8:	8fc58593          	addi	a1,a1,-1796 # 8002f2f0 <disk+0x128>
    800059fc:	00029517          	auipc	a0,0x29
    80005a00:	7e450513          	addi	a0,a0,2020 # 8002f1e0 <disk+0x18>
    80005a04:	f2efc0ef          	jal	80002132 <sleep>
  for(int i = 0; i < 3; i++){
    80005a08:	fa040613          	addi	a2,s0,-96
    80005a0c:	4901                	li	s2,0
    80005a0e:	b77d                	j	800059bc <virtio_disk_rw+0x5c>
  }

  // format the three descriptors.
  // qemu's virtio-blk.c reads them.

  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    80005a10:	fa042503          	lw	a0,-96(s0)
    80005a14:	00451693          	slli	a3,a0,0x4

  if(write)
    80005a18:	00029797          	auipc	a5,0x29
    80005a1c:	7b078793          	addi	a5,a5,1968 # 8002f1c8 <disk>
    80005a20:	00451713          	slli	a4,a0,0x4
    80005a24:	0a070713          	addi	a4,a4,160
    80005a28:	973e                	add	a4,a4,a5
    80005a2a:	01603633          	snez	a2,s6
    80005a2e:	c710                	sw	a2,8(a4)
    buf0->type = VIRTIO_BLK_T_OUT; // write the disk
  else
    buf0->type = VIRTIO_BLK_T_IN; // read the disk
  buf0->reserved = 0;
    80005a30:	00072623          	sw	zero,12(a4)
  buf0->sector = sector;
    80005a34:	01773823          	sd	s7,16(a4)

  disk.desc[idx[0]].addr = (uint64) buf0;
    80005a38:	6398                	ld	a4,0(a5)
    80005a3a:	9736                	add	a4,a4,a3
  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    80005a3c:	0a868613          	addi	a2,a3,168 # 100010a8 <_entry-0x6fffef58>
    80005a40:	963e                	add	a2,a2,a5
  disk.desc[idx[0]].addr = (uint64) buf0;
    80005a42:	e310                	sd	a2,0(a4)
  disk.desc[idx[0]].len = sizeof(struct virtio_blk_req);
    80005a44:	6390                	ld	a2,0(a5)
    80005a46:	00d60833          	add	a6,a2,a3
    80005a4a:	4741                	li	a4,16
    80005a4c:	00e82423          	sw	a4,8(a6) # fffffffffffff008 <end+0xffffffff7ffcfd00>
  disk.desc[idx[0]].flags = VRING_DESC_F_NEXT;
    80005a50:	4585                	li	a1,1
    80005a52:	00b81623          	sh	a1,12(a6)
  disk.desc[idx[0]].next = idx[1];
    80005a56:	fa442703          	lw	a4,-92(s0)
    80005a5a:	00e81723          	sh	a4,14(a6)

  disk.desc[idx[1]].addr = (uint64) b->data;
    80005a5e:	0712                	slli	a4,a4,0x4
    80005a60:	963a                	add	a2,a2,a4
    80005a62:	05898813          	addi	a6,s3,88
    80005a66:	01063023          	sd	a6,0(a2)
  disk.desc[idx[1]].len = BSIZE;
    80005a6a:	0007b883          	ld	a7,0(a5)
    80005a6e:	9746                	add	a4,a4,a7
    80005a70:	40000613          	li	a2,1024
    80005a74:	c710                	sw	a2,8(a4)
  if(write)
    80005a76:	001b3613          	seqz	a2,s6
    80005a7a:	0016161b          	slliw	a2,a2,0x1
    disk.desc[idx[1]].flags = 0; // device reads b->data
  else
    disk.desc[idx[1]].flags = VRING_DESC_F_WRITE; // device writes b->data
  disk.desc[idx[1]].flags |= VRING_DESC_F_NEXT;
    80005a7e:	8e4d                	or	a2,a2,a1
    80005a80:	00c71623          	sh	a2,12(a4)
  disk.desc[idx[1]].next = idx[2];
    80005a84:	fa842603          	lw	a2,-88(s0)
    80005a88:	00c71723          	sh	a2,14(a4)

  disk.info[idx[0]].status = 0xff; // device writes 0 on success
    80005a8c:	00451813          	slli	a6,a0,0x4
    80005a90:	02080813          	addi	a6,a6,32
    80005a94:	983e                	add	a6,a6,a5
    80005a96:	577d                	li	a4,-1
    80005a98:	00e80823          	sb	a4,16(a6)
  disk.desc[idx[2]].addr = (uint64) &disk.info[idx[0]].status;
    80005a9c:	0612                	slli	a2,a2,0x4
    80005a9e:	98b2                	add	a7,a7,a2
    80005aa0:	03068713          	addi	a4,a3,48
    80005aa4:	973e                	add	a4,a4,a5
    80005aa6:	00e8b023          	sd	a4,0(a7)
  disk.desc[idx[2]].len = 1;
    80005aaa:	6398                	ld	a4,0(a5)
    80005aac:	9732                	add	a4,a4,a2
    80005aae:	c70c                	sw	a1,8(a4)
  disk.desc[idx[2]].flags = VRING_DESC_F_WRITE; // device writes the status
    80005ab0:	4689                	li	a3,2
    80005ab2:	00d71623          	sh	a3,12(a4)
  disk.desc[idx[2]].next = 0;
    80005ab6:	00071723          	sh	zero,14(a4)

  // record struct buf for virtio_disk_intr().
  b->disk = 1;
    80005aba:	00b9a223          	sw	a1,4(s3)
  disk.info[idx[0]].b = b;
    80005abe:	01383423          	sd	s3,8(a6)

  // tell the device the first index in our chain of descriptors.
  disk.avail->ring[disk.avail->idx % NUM] = idx[0];
    80005ac2:	6794                	ld	a3,8(a5)
    80005ac4:	0026d703          	lhu	a4,2(a3)
    80005ac8:	8b1d                	andi	a4,a4,7
    80005aca:	0706                	slli	a4,a4,0x1
    80005acc:	96ba                	add	a3,a3,a4
    80005ace:	00a69223          	sh	a0,4(a3)

  __sync_synchronize();
    80005ad2:	0330000f          	fence	rw,rw

  // tell the device another avail ring entry is available.
  disk.avail->idx += 1; // not % NUM ...
    80005ad6:	6798                	ld	a4,8(a5)
    80005ad8:	00275783          	lhu	a5,2(a4)
    80005adc:	2785                	addiw	a5,a5,1
    80005ade:	00f71123          	sh	a5,2(a4)

  __sync_synchronize();
    80005ae2:	0330000f          	fence	rw,rw

  *R(VIRTIO_MMIO_QUEUE_NOTIFY) = 0; // value is queue number
    80005ae6:	100017b7          	lui	a5,0x10001
    80005aea:	0407a823          	sw	zero,80(a5) # 10001050 <_entry-0x6fffefb0>

  // Wait for virtio_disk_intr() to say request has finished.
  while(b->disk == 1) {
    80005aee:	0049a783          	lw	a5,4(s3)
    sleep(b, &disk.vdisk_lock);
    80005af2:	00029917          	auipc	s2,0x29
    80005af6:	7fe90913          	addi	s2,s2,2046 # 8002f2f0 <disk+0x128>
  while(b->disk == 1) {
    80005afa:	84ae                	mv	s1,a1
    80005afc:	00b79a63          	bne	a5,a1,80005b10 <virtio_disk_rw+0x1b0>
    sleep(b, &disk.vdisk_lock);
    80005b00:	85ca                	mv	a1,s2
    80005b02:	854e                	mv	a0,s3
    80005b04:	e2efc0ef          	jal	80002132 <sleep>
  while(b->disk == 1) {
    80005b08:	0049a783          	lw	a5,4(s3)
    80005b0c:	fe978ae3          	beq	a5,s1,80005b00 <virtio_disk_rw+0x1a0>
  }

  disk.info[idx[0]].b = 0;
    80005b10:	fa042903          	lw	s2,-96(s0)
    80005b14:	00491713          	slli	a4,s2,0x4
    80005b18:	02070713          	addi	a4,a4,32
    80005b1c:	00029797          	auipc	a5,0x29
    80005b20:	6ac78793          	addi	a5,a5,1708 # 8002f1c8 <disk>
    80005b24:	97ba                	add	a5,a5,a4
    80005b26:	0007b423          	sd	zero,8(a5)
    int flag = disk.desc[i].flags;
    80005b2a:	00029997          	auipc	s3,0x29
    80005b2e:	69e98993          	addi	s3,s3,1694 # 8002f1c8 <disk>
    80005b32:	00491713          	slli	a4,s2,0x4
    80005b36:	0009b783          	ld	a5,0(s3)
    80005b3a:	97ba                	add	a5,a5,a4
    80005b3c:	00c7d483          	lhu	s1,12(a5)
    int nxt = disk.desc[i].next;
    80005b40:	854a                	mv	a0,s2
    80005b42:	00e7d903          	lhu	s2,14(a5)
    free_desc(i);
    80005b46:	bddff0ef          	jal	80005722 <free_desc>
    if(flag & VRING_DESC_F_NEXT)
    80005b4a:	8885                	andi	s1,s1,1
    80005b4c:	f0fd                	bnez	s1,80005b32 <virtio_disk_rw+0x1d2>
  free_chain(idx[0]);

  release(&disk.vdisk_lock);
    80005b4e:	00029517          	auipc	a0,0x29
    80005b52:	7a250513          	addi	a0,a0,1954 # 8002f2f0 <disk+0x128>
    80005b56:	966fb0ef          	jal	80000cbc <release>
}
    80005b5a:	60e6                	ld	ra,88(sp)
    80005b5c:	6446                	ld	s0,80(sp)
    80005b5e:	64a6                	ld	s1,72(sp)
    80005b60:	6906                	ld	s2,64(sp)
    80005b62:	79e2                	ld	s3,56(sp)
    80005b64:	7a42                	ld	s4,48(sp)
    80005b66:	7aa2                	ld	s5,40(sp)
    80005b68:	7b02                	ld	s6,32(sp)
    80005b6a:	6be2                	ld	s7,24(sp)
    80005b6c:	6c42                	ld	s8,16(sp)
    80005b6e:	6125                	addi	sp,sp,96
    80005b70:	8082                	ret

0000000080005b72 <virtio_disk_intr>:

void
virtio_disk_intr()
{
    80005b72:	1101                	addi	sp,sp,-32
    80005b74:	ec06                	sd	ra,24(sp)
    80005b76:	e822                	sd	s0,16(sp)
    80005b78:	e426                	sd	s1,8(sp)
    80005b7a:	1000                	addi	s0,sp,32
  acquire(&disk.vdisk_lock);
    80005b7c:	00029497          	auipc	s1,0x29
    80005b80:	64c48493          	addi	s1,s1,1612 # 8002f1c8 <disk>
    80005b84:	00029517          	auipc	a0,0x29
    80005b88:	76c50513          	addi	a0,a0,1900 # 8002f2f0 <disk+0x128>
    80005b8c:	89cfb0ef          	jal	80000c28 <acquire>
  // we've seen this interrupt, which the following line does.
  // this may race with the device writing new entries to
  // the "used" ring, in which case we may process the new
  // completion entries in this interrupt, and have nothing to do
  // in the next interrupt, which is harmless.
  *R(VIRTIO_MMIO_INTERRUPT_ACK) = *R(VIRTIO_MMIO_INTERRUPT_STATUS) & 0x3;
    80005b90:	100017b7          	lui	a5,0x10001
    80005b94:	53bc                	lw	a5,96(a5)
    80005b96:	8b8d                	andi	a5,a5,3
    80005b98:	10001737          	lui	a4,0x10001
    80005b9c:	d37c                	sw	a5,100(a4)

  __sync_synchronize();
    80005b9e:	0330000f          	fence	rw,rw

  // the device increments disk.used->idx when it
  // adds an entry to the used ring.

  while(disk.used_idx != disk.used->idx){
    80005ba2:	689c                	ld	a5,16(s1)
    80005ba4:	0204d703          	lhu	a4,32(s1)
    80005ba8:	0027d783          	lhu	a5,2(a5) # 10001002 <_entry-0x6fffeffe>
    80005bac:	04f70863          	beq	a4,a5,80005bfc <virtio_disk_intr+0x8a>
    __sync_synchronize();
    80005bb0:	0330000f          	fence	rw,rw
    int id = disk.used->ring[disk.used_idx % NUM].id;
    80005bb4:	6898                	ld	a4,16(s1)
    80005bb6:	0204d783          	lhu	a5,32(s1)
    80005bba:	8b9d                	andi	a5,a5,7
    80005bbc:	078e                	slli	a5,a5,0x3
    80005bbe:	97ba                	add	a5,a5,a4
    80005bc0:	43dc                	lw	a5,4(a5)

    if(disk.info[id].status != 0)
    80005bc2:	00479713          	slli	a4,a5,0x4
    80005bc6:	02070713          	addi	a4,a4,32 # 10001020 <_entry-0x6fffefe0>
    80005bca:	9726                	add	a4,a4,s1
    80005bcc:	01074703          	lbu	a4,16(a4)
    80005bd0:	e329                	bnez	a4,80005c12 <virtio_disk_intr+0xa0>
      panic("virtio_disk_intr status");

    struct buf *b = disk.info[id].b;
    80005bd2:	0792                	slli	a5,a5,0x4
    80005bd4:	02078793          	addi	a5,a5,32
    80005bd8:	97a6                	add	a5,a5,s1
    80005bda:	6788                	ld	a0,8(a5)
    b->disk = 0;   // disk is done with buf
    80005bdc:	00052223          	sw	zero,4(a0)
    wakeup(b);
    80005be0:	d9efc0ef          	jal	8000217e <wakeup>

    disk.used_idx += 1;
    80005be4:	0204d783          	lhu	a5,32(s1)
    80005be8:	2785                	addiw	a5,a5,1
    80005bea:	17c2                	slli	a5,a5,0x30
    80005bec:	93c1                	srli	a5,a5,0x30
    80005bee:	02f49023          	sh	a5,32(s1)
  while(disk.used_idx != disk.used->idx){
    80005bf2:	6898                	ld	a4,16(s1)
    80005bf4:	00275703          	lhu	a4,2(a4)
    80005bf8:	faf71ce3          	bne	a4,a5,80005bb0 <virtio_disk_intr+0x3e>
  }

  release(&disk.vdisk_lock);
    80005bfc:	00029517          	auipc	a0,0x29
    80005c00:	6f450513          	addi	a0,a0,1780 # 8002f2f0 <disk+0x128>
    80005c04:	8b8fb0ef          	jal	80000cbc <release>
}
    80005c08:	60e2                	ld	ra,24(sp)
    80005c0a:	6442                	ld	s0,16(sp)
    80005c0c:	64a2                	ld	s1,8(sp)
    80005c0e:	6105                	addi	sp,sp,32
    80005c10:	8082                	ret
      panic("virtio_disk_intr status");
    80005c12:	00002517          	auipc	a0,0x2
    80005c16:	c7e50513          	addi	a0,a0,-898 # 80007890 <etext+0x890>
    80005c1a:	c0bfa0ef          	jal	80000824 <panic>
	...

0000000080006000 <_trampoline>:
    80006000:	14051073          	csrw	sscratch,a0
    80006004:	02000537          	lui	a0,0x2000
    80006008:	357d                	addiw	a0,a0,-1 # 1ffffff <_entry-0x7e000001>
    8000600a:	0536                	slli	a0,a0,0xd
    8000600c:	02153423          	sd	ra,40(a0)
    80006010:	02253823          	sd	sp,48(a0)
    80006014:	02353c23          	sd	gp,56(a0)
    80006018:	04453023          	sd	tp,64(a0)
    8000601c:	04553423          	sd	t0,72(a0)
    80006020:	04653823          	sd	t1,80(a0)
    80006024:	04753c23          	sd	t2,88(a0)
    80006028:	f120                	sd	s0,96(a0)
    8000602a:	f524                	sd	s1,104(a0)
    8000602c:	fd2c                	sd	a1,120(a0)
    8000602e:	e150                	sd	a2,128(a0)
    80006030:	e554                	sd	a3,136(a0)
    80006032:	e958                	sd	a4,144(a0)
    80006034:	ed5c                	sd	a5,152(a0)
    80006036:	0b053023          	sd	a6,160(a0)
    8000603a:	0b153423          	sd	a7,168(a0)
    8000603e:	0b253823          	sd	s2,176(a0)
    80006042:	0b353c23          	sd	s3,184(a0)
    80006046:	0d453023          	sd	s4,192(a0)
    8000604a:	0d553423          	sd	s5,200(a0)
    8000604e:	0d653823          	sd	s6,208(a0)
    80006052:	0d753c23          	sd	s7,216(a0)
    80006056:	0f853023          	sd	s8,224(a0)
    8000605a:	0f953423          	sd	s9,232(a0)
    8000605e:	0fa53823          	sd	s10,240(a0)
    80006062:	0fb53c23          	sd	s11,248(a0)
    80006066:	11c53023          	sd	t3,256(a0)
    8000606a:	11d53423          	sd	t4,264(a0)
    8000606e:	11e53823          	sd	t5,272(a0)
    80006072:	11f53c23          	sd	t6,280(a0)
    80006076:	140022f3          	csrr	t0,sscratch
    8000607a:	06553823          	sd	t0,112(a0)
    8000607e:	00853103          	ld	sp,8(a0)
    80006082:	02053203          	ld	tp,32(a0)
    80006086:	01053283          	ld	t0,16(a0)
    8000608a:	00053303          	ld	t1,0(a0)
    8000608e:	12000073          	sfence.vma
    80006092:	18031073          	csrw	satp,t1
    80006096:	12000073          	sfence.vma
    8000609a:	9282                	jalr	t0

000000008000609c <userret>:
    8000609c:	12000073          	sfence.vma
    800060a0:	18051073          	csrw	satp,a0
    800060a4:	12000073          	sfence.vma
    800060a8:	02000537          	lui	a0,0x2000
    800060ac:	357d                	addiw	a0,a0,-1 # 1ffffff <_entry-0x7e000001>
    800060ae:	0536                	slli	a0,a0,0xd
    800060b0:	02853083          	ld	ra,40(a0)
    800060b4:	03053103          	ld	sp,48(a0)
    800060b8:	03853183          	ld	gp,56(a0)
    800060bc:	04053203          	ld	tp,64(a0)
    800060c0:	04853283          	ld	t0,72(a0)
    800060c4:	05053303          	ld	t1,80(a0)
    800060c8:	05853383          	ld	t2,88(a0)
    800060cc:	7120                	ld	s0,96(a0)
    800060ce:	7524                	ld	s1,104(a0)
    800060d0:	7d2c                	ld	a1,120(a0)
    800060d2:	6150                	ld	a2,128(a0)
    800060d4:	6554                	ld	a3,136(a0)
    800060d6:	6958                	ld	a4,144(a0)
    800060d8:	6d5c                	ld	a5,152(a0)
    800060da:	0a053803          	ld	a6,160(a0)
    800060de:	0a853883          	ld	a7,168(a0)
    800060e2:	0b053903          	ld	s2,176(a0)
    800060e6:	0b853983          	ld	s3,184(a0)
    800060ea:	0c053a03          	ld	s4,192(a0)
    800060ee:	0c853a83          	ld	s5,200(a0)
    800060f2:	0d053b03          	ld	s6,208(a0)
    800060f6:	0d853b83          	ld	s7,216(a0)
    800060fa:	0e053c03          	ld	s8,224(a0)
    800060fe:	0e853c83          	ld	s9,232(a0)
    80006102:	0f053d03          	ld	s10,240(a0)
    80006106:	0f853d83          	ld	s11,248(a0)
    8000610a:	10053e03          	ld	t3,256(a0)
    8000610e:	10853e83          	ld	t4,264(a0)
    80006112:	11053f03          	ld	t5,272(a0)
    80006116:	11853f83          	ld	t6,280(a0)
    8000611a:	7928                	ld	a0,112(a0)
    8000611c:	10200073          	sret
	...
