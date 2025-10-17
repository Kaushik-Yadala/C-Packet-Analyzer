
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
    80000004:	a3010113          	addi	sp,sp,-1488 # 80007a30 <stack0>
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
    80000072:	7ff70713          	addi	a4,a4,2047 # ffffffffffffe7ff <end+0xffffffff7fdfd4c7>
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
    8000011a:	434020ef          	jal	8000254e <either_copyin>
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
    80000196:	89e50513          	addi	a0,a0,-1890 # 8000fa30 <cons>
    8000019a:	28f000ef          	jal	80000c28 <acquire>
  while(n > 0){
    // wait until interrupt handler has put some
    // input into cons.buffer.
    while(cons.r == cons.w){
    8000019e:	00010497          	auipc	s1,0x10
    800001a2:	89248493          	addi	s1,s1,-1902 # 8000fa30 <cons>
      if(killed(myproc())){
        release(&cons.lock);
        return -1;
      }
      sleep(&cons.r, &cons.lock);
    800001a6:	00010917          	auipc	s2,0x10
    800001aa:	92290913          	addi	s2,s2,-1758 # 8000fac8 <cons+0x98>
  while(n > 0){
    800001ae:	0b305b63          	blez	s3,80000264 <consoleread+0xee>
    while(cons.r == cons.w){
    800001b2:	0984a783          	lw	a5,152(s1)
    800001b6:	09c4a703          	lw	a4,156(s1)
    800001ba:	0af71063          	bne	a4,a5,8000025a <consoleread+0xe4>
      if(killed(myproc())){
    800001be:	1b7010ef          	jal	80001b74 <myproc>
    800001c2:	222020ef          	jal	800023e4 <killed>
    800001c6:	e12d                	bnez	a0,80000228 <consoleread+0xb2>
      sleep(&cons.r, &cons.lock);
    800001c8:	85a6                	mv	a1,s1
    800001ca:	854a                	mv	a0,s2
    800001cc:	7c5010ef          	jal	80002190 <sleep>
    while(cons.r == cons.w){
    800001d0:	0984a783          	lw	a5,152(s1)
    800001d4:	09c4a703          	lw	a4,156(s1)
    800001d8:	fef703e3          	beq	a4,a5,800001be <consoleread+0x48>
    800001dc:	f456                	sd	s5,40(sp)
    }

    c = cons.buf[cons.r++ % INPUT_BUF_SIZE];
    800001de:	00010717          	auipc	a4,0x10
    800001e2:	85270713          	addi	a4,a4,-1966 # 8000fa30 <cons>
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
    80000210:	2f4020ef          	jal	80002504 <either_copyout>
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
    80000228:	00010517          	auipc	a0,0x10
    8000022c:	80850513          	addi	a0,a0,-2040 # 8000fa30 <cons>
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
    80000252:	86f72d23          	sw	a5,-1926(a4) # 8000fac8 <cons+0x98>
    80000256:	7aa2                	ld	s5,40(sp)
    80000258:	a031                	j	80000264 <consoleread+0xee>
    8000025a:	f456                	sd	s5,40(sp)
    8000025c:	b749                	j	800001de <consoleread+0x68>
    8000025e:	7aa2                	ld	s5,40(sp)
    80000260:	a011                	j	80000264 <consoleread+0xee>
    80000262:	7aa2                	ld	s5,40(sp)
  release(&cons.lock);
    80000264:	0000f517          	auipc	a0,0xf
    80000268:	7cc50513          	addi	a0,a0,1996 # 8000fa30 <cons>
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
    800002bc:	77850513          	addi	a0,a0,1912 # 8000fa30 <cons>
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
    800002da:	2be020ef          	jal	80002598 <procdump>
      }
    }
    break;
  }
  
  release(&cons.lock);
    800002de:	0000f517          	auipc	a0,0xf
    800002e2:	75250513          	addi	a0,a0,1874 # 8000fa30 <cons>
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
    80000300:	73470713          	addi	a4,a4,1844 # 8000fa30 <cons>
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
    80000326:	70e70713          	addi	a4,a4,1806 # 8000fa30 <cons>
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
    80000350:	77c72703          	lw	a4,1916(a4) # 8000fac8 <cons+0x98>
    80000354:	9f99                	subw	a5,a5,a4
    80000356:	08000713          	li	a4,128
    8000035a:	f8e792e3          	bne	a5,a4,800002de <consoleintr+0x32>
    8000035e:	a075                	j	8000040a <consoleintr+0x15e>
    80000360:	e04a                	sd	s2,0(sp)
    while(cons.e != cons.w &&
    80000362:	0000f717          	auipc	a4,0xf
    80000366:	6ce70713          	addi	a4,a4,1742 # 8000fa30 <cons>
    8000036a:	0a072783          	lw	a5,160(a4)
    8000036e:	09c72703          	lw	a4,156(a4)
          cons.buf[(cons.e-1) % INPUT_BUF_SIZE] != '\n'){
    80000372:	0000f497          	auipc	s1,0xf
    80000376:	6be48493          	addi	s1,s1,1726 # 8000fa30 <cons>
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
    800003b8:	67c70713          	addi	a4,a4,1660 # 8000fa30 <cons>
    800003bc:	0a072783          	lw	a5,160(a4)
    800003c0:	09c72703          	lw	a4,156(a4)
    800003c4:	f0f70de3          	beq	a4,a5,800002de <consoleintr+0x32>
      cons.e--;
    800003c8:	37fd                	addiw	a5,a5,-1
    800003ca:	0000f717          	auipc	a4,0xf
    800003ce:	70f72323          	sw	a5,1798(a4) # 8000fad0 <cons+0xa0>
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
    800003ec:	64878793          	addi	a5,a5,1608 # 8000fa30 <cons>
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
    8000040e:	6cc7a123          	sw	a2,1730(a5) # 8000facc <cons+0x9c>
        wakeup(&cons.r);
    80000412:	0000f517          	auipc	a0,0xf
    80000416:	6b650513          	addi	a0,a0,1718 # 8000fac8 <cons+0x98>
    8000041a:	5c3010ef          	jal	800021dc <wakeup>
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
    80000434:	60050513          	addi	a0,a0,1536 # 8000fa30 <cons>
    80000438:	766000ef          	jal	80000b9e <initlock>

  uartinit();
    8000043c:	448000ef          	jal	80000884 <uartinit>

  // connect read and write system calls
  // to consoleread and consolewrite.
  devsw[CONSOLE].read = consoleread;
    80000440:	00200797          	auipc	a5,0x200
    80000444:	d6078793          	addi	a5,a5,-672 # 802001a0 <devsw>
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
    80000482:	46280813          	addi	a6,a6,1122 # 800078e0 <digits>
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
    8000051c:	4ec7a783          	lw	a5,1260(a5) # 80007a04 <panicking>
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
    80000562:	57a50513          	addi	a0,a0,1402 # 8000fad8 <pr>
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
    800006d6:	20ec8c93          	addi	s9,s9,526 # 800078e0 <digits>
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
    8000075e:	2aa7a783          	lw	a5,682(a5) # 80007a04 <panicking>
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
    80000788:	35450513          	addi	a0,a0,852 # 8000fad8 <pr>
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
    80000838:	1c97a823          	sw	s1,464(a5) # 80007a04 <panicking>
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
    8000085a:	1a97a523          	sw	s1,426(a5) # 80007a00 <panicked>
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
    80000874:	26850513          	addi	a0,a0,616 # 8000fad8 <pr>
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
    800008ca:	22a50513          	addi	a0,a0,554 # 8000faf0 <tx_lock>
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
    800008ee:	20650513          	addi	a0,a0,518 # 8000faf0 <tx_lock>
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
    8000090c:	10448493          	addi	s1,s1,260 # 80007a0c <tx_busy>
      // wait for a UART transmit-complete interrupt
      // to set tx_busy to 0.
      sleep(&tx_chan, &tx_lock);
    80000910:	0000f997          	auipc	s3,0xf
    80000914:	1e098993          	addi	s3,s3,480 # 8000faf0 <tx_lock>
    80000918:	00007917          	auipc	s2,0x7
    8000091c:	0f090913          	addi	s2,s2,240 # 80007a08 <tx_chan>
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
    8000092c:	065010ef          	jal	80002190 <sleep>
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
    8000095a:	19a50513          	addi	a0,a0,410 # 8000faf0 <tx_lock>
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
    8000097e:	08a7a783          	lw	a5,138(a5) # 80007a04 <panicking>
    80000982:	cf95                	beqz	a5,800009be <uartputc_sync+0x50>
    push_off();

  if(panicked){
    80000984:	00007797          	auipc	a5,0x7
    80000988:	07c7a783          	lw	a5,124(a5) # 80007a00 <panicked>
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
    800009ae:	05a7a783          	lw	a5,90(a5) # 80007a04 <panicking>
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
    80000a0a:	0ea50513          	addi	a0,a0,234 # 8000faf0 <tx_lock>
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
    80000a24:	0d050513          	addi	a0,a0,208 # 8000faf0 <tx_lock>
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
    80000a40:	fc07a823          	sw	zero,-48(a5) # 80007a0c <tx_busy>
    wakeup(&tx_chan);
    80000a44:	00007517          	auipc	a0,0x7
    80000a48:	fc450513          	addi	a0,a0,-60 # 80007a08 <tx_chan>
    80000a4c:	790010ef          	jal	800021dc <wakeup>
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
    80000a68:	00201797          	auipc	a5,0x201
    80000a6c:	8d078793          	addi	a5,a5,-1840 # 80201338 <end>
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
    80000a96:	07690913          	addi	s2,s2,118 # 8000fb08 <kmem>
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
    80000b24:	fe850513          	addi	a0,a0,-24 # 8000fb08 <kmem>
    80000b28:	076000ef          	jal	80000b9e <initlock>
  freerange(end, (void*)PHYSTOP);
    80000b2c:	45c5                	li	a1,17
    80000b2e:	05ee                	slli	a1,a1,0x1b
    80000b30:	00201517          	auipc	a0,0x201
    80000b34:	80850513          	addi	a0,a0,-2040 # 80201338 <end>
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
    80000b52:	fba50513          	addi	a0,a0,-70 # 8000fb08 <kmem>
    80000b56:	0d2000ef          	jal	80000c28 <acquire>
  r = kmem.freelist;
    80000b5a:	0000f497          	auipc	s1,0xf
    80000b5e:	fc64b483          	ld	s1,-58(s1) # 8000fb20 <kmem+0x18>
  if(r)
    80000b62:	c49d                	beqz	s1,80000b90 <kalloc+0x4c>
    kmem.freelist = r->next;
    80000b64:	609c                	ld	a5,0(s1)
    80000b66:	0000f717          	auipc	a4,0xf
    80000b6a:	faf73d23          	sd	a5,-70(a4) # 8000fb20 <kmem+0x18>
  release(&kmem.lock);
    80000b6e:	0000f517          	auipc	a0,0xf
    80000b72:	f9a50513          	addi	a0,a0,-102 # 8000fb08 <kmem>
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
    80000b94:	f7850513          	addi	a0,a0,-136 # 8000fb08 <kmem>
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
    80000bce:	787000ef          	jal	80001b54 <mycpu>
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
    80000bfe:	757000ef          	jal	80001b54 <mycpu>
    80000c02:	5d3c                	lw	a5,120(a0)
    80000c04:	cb99                	beqz	a5,80000c1a <push_off+0x36>
    mycpu()->intena = old;
  mycpu()->noff += 1;
    80000c06:	74f000ef          	jal	80001b54 <mycpu>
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
    80000c1a:	73b000ef          	jal	80001b54 <mycpu>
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
    80000c50:	705000ef          	jal	80001b54 <mycpu>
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
    80000c74:	6e1000ef          	jal	80001b54 <mycpu>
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
    80000eb6:	48b000ef          	jal	80001b40 <cpuid>
    virtio_disk_init(); // emulated hard disk
    userinit();      // first user process
    __sync_synchronize();
    started = 1;
  } else {
    while(started == 0)
    80000eba:	00007717          	auipc	a4,0x7
    80000ebe:	b5670713          	addi	a4,a4,-1194 # 80007a10 <started>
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
    80000ece:	473000ef          	jal	80001b40 <cpuid>
    80000ed2:	85aa                	mv	a1,a0
    80000ed4:	00006517          	auipc	a0,0x6
    80000ed8:	1bc50513          	addi	a0,a0,444 # 80007090 <etext+0x90>
    80000edc:	e1eff0ef          	jal	800004fa <printf>
    kvminithart();    // turn on paging
    80000ee0:	080000ef          	jal	80000f60 <kvminithart>
    trapinithart();   // install kernel trap vector
    80000ee4:	7ee010ef          	jal	800026d2 <trapinithart>
    plicinithart();   // ask PLIC for device interrupts
    80000ee8:	0b1040ef          	jal	80005798 <plicinithart>
  }

  scheduler();        
    80000eec:	106010ef          	jal	80001ff2 <scheduler>
    consoleinit();
    80000ef0:	d30ff0ef          	jal	80000420 <consoleinit>
    printfinit();
    80000ef4:	96dff0ef          	jal	80000860 <printfinit>
    printf("\n");
    80000ef8:	00006517          	auipc	a0,0x6
    80000efc:	31850513          	addi	a0,a0,792 # 80007210 <etext+0x210>
    80000f00:	dfaff0ef          	jal	800004fa <printf>
    printf("xv6 kernel is booting\n");
    80000f04:	00006517          	auipc	a0,0x6
    80000f08:	17450513          	addi	a0,a0,372 # 80007078 <etext+0x78>
    80000f0c:	deeff0ef          	jal	800004fa <printf>
    printf("\n");
    80000f10:	00006517          	auipc	a0,0x6
    80000f14:	30050513          	addi	a0,a0,768 # 80007210 <etext+0x210>
    80000f18:	de2ff0ef          	jal	800004fa <printf>
    kinit();         // physical page allocator
    80000f1c:	bf5ff0ef          	jal	80000b10 <kinit>
    kvminit();       // create kernel page table
    80000f20:	2cc000ef          	jal	800011ec <kvminit>
    kvminithart();   // turn on paging
    80000f24:	03c000ef          	jal	80000f60 <kvminithart>
    procinit();      // process table
    80000f28:	35f000ef          	jal	80001a86 <procinit>
    trapinit();      // trap vectors
    80000f2c:	782010ef          	jal	800026ae <trapinit>
    trapinithart();  // install kernel trap vector
    80000f30:	7a2010ef          	jal	800026d2 <trapinithart>
    plicinit();      // set up interrupt controller
    80000f34:	04b040ef          	jal	8000577e <plicinit>
    plicinithart();  // ask PLIC for device interrupts
    80000f38:	061040ef          	jal	80005798 <plicinithart>
    binit();         // buffer cache
    80000f3c:	629010ef          	jal	80002d64 <binit>
    iinit();         // inode table
    80000f40:	37a020ef          	jal	800032ba <iinit>
    fileinit();      // file table
    80000f44:	2a6030ef          	jal	800041ea <fileinit>
    virtio_disk_init(); // emulated hard disk
    80000f48:	141040ef          	jal	80005888 <virtio_disk_init>
    userinit();      // first user process
    80000f4c:	6fb000ef          	jal	80001e46 <userinit>
    __sync_synchronize();
    80000f50:	0330000f          	fence	rw,rw
    started = 1;
    80000f54:	4785                	li	a5,1
    80000f56:	00007717          	auipc	a4,0x7
    80000f5a:	aaf72d23          	sw	a5,-1350(a4) # 80007a10 <started>
    80000f5e:	b779                	j	80000eec <main+0x3e>

0000000080000f60 <kvminithart>:
}

// Switch the current CPU's h/w page table register to
// the kernel's page table, and enable paging.
void kvminithart()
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
    80000f70:	aac7b783          	ld	a5,-1364(a5) # 80007a18 <kernel_pagetable>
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
  if (va >= MAXVA)
    80000fa6:	57fd                	li	a5,-1
    80000fa8:	83e9                	srli	a5,a5,0x1a
    80000faa:	4a79                	li	s4,30
    panic("walk");

  for (int level = 2; level > 0; level--)
    80000fac:	4ab1                	li	s5,12
  if (va >= MAXVA)
    80000fae:	04b7e263          	bltu	a5,a1,80000ff2 <walk+0x66>
  {
    pte_t *pte = &pagetable[PX(level, va)];
    80000fb2:	0149d933          	srl	s2,s3,s4
    80000fb6:	1ff97913          	andi	s2,s2,511
    80000fba:	090e                	slli	s2,s2,0x3
    80000fbc:	9926                	add	s2,s2,s1
    if (*pte & PTE_V)
    80000fbe:	00093483          	ld	s1,0(s2)
    80000fc2:	0014f793          	andi	a5,s1,1
    80000fc6:	cf85                	beqz	a5,80000ffe <walk+0x72>
    {
      pagetable = (pagetable_t)PTE2PA(*pte);
    80000fc8:	80a9                	srli	s1,s1,0xa
    80000fca:	04b2                	slli	s1,s1,0xc
  for (int level = 2; level > 0; level--)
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
      if (!alloc || (pagetable = (pde_t *)kalloc()) == 0)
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

  if (va >= MAXVA)
    80001026:	57fd                	li	a5,-1
    80001028:	83e9                	srli	a5,a5,0x1a
    8000102a:	00b7f463          	bgeu	a5,a1,80001032 <walkaddr+0xc>
    return 0;
    8000102e:	4501                	li	a0,0
    return 0;
  if ((*pte & PTE_U) == 0)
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
  if (pte == 0)
    80001040:	c901                	beqz	a0,80001050 <walkaddr+0x2a>
  if ((*pte & PTE_V) == 0)
    80001042:	611c                	ld	a5,0(a0)
  if ((*pte & PTE_U) == 0)
    80001044:	0117f693          	andi	a3,a5,17
    80001048:	4745                	li	a4,17
    return 0;
    8000104a:	4501                	li	a0,0
  if ((*pte & PTE_U) == 0)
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
// physical addresses starting at pa.
// va and size MUST be page-aligned.
// Returns 0 on success, -1 if walk() couldn't
// allocate a needed page-table page.
int mappages(pagetable_t pagetable, uint64 va, uint64 size, uint64 pa, int perm)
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

  if ((va % PGSIZE) != 0)
    80001076:	03459793          	slli	a5,a1,0x34
    8000107a:	eba1                	bnez	a5,800010ca <mappages+0x6a>
    8000107c:	8a2a                	mv	s4,a0
    8000107e:	8aba                	mv	s5,a4
    panic("mappages: va not aligned");

  if ((size % PGSIZE) != 0)
    80001080:	03461793          	slli	a5,a2,0x34
    80001084:	eba9                	bnez	a5,800010d6 <mappages+0x76>
    panic("mappages: size not aligned");

  if (size == 0)
    80001086:	ce31                	beqz	a2,800010e2 <mappages+0x82>
    panic("mappages: size");

  a = va;
  last = va + size - PGSIZE;
    80001088:	80060613          	addi	a2,a2,-2048 # 800 <_entry-0x7ffff800>
    8000108c:	80060613          	addi	a2,a2,-2048
    80001090:	00b60933          	add	s2,a2,a1
  a = va;
    80001094:	84ae                	mv	s1,a1
  for (;;)
  {
    if ((pte = walk(pagetable, a, 1)) == 0)
    80001096:	4b05                	li	s6,1
    80001098:	40b689b3          	sub	s3,a3,a1
    if (*pte & PTE_V)
      panic("mappages: remap");
    *pte = PA2PTE(pa) | perm | PTE_V;
    if (a == last)
      break;
    a += PGSIZE;
    8000109c:	6b85                	lui	s7,0x1
    if ((pte = walk(pagetable, a, 1)) == 0)
    8000109e:	865a                	mv	a2,s6
    800010a0:	85a6                	mv	a1,s1
    800010a2:	8552                	mv	a0,s4
    800010a4:	ee9ff0ef          	jal	80000f8c <walk>
    800010a8:	c929                	beqz	a0,800010fa <mappages+0x9a>
    if (*pte & PTE_V)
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
    if (a == last)
    800010c2:	05248863          	beq	s1,s2,80001112 <mappages+0xb2>
    a += PGSIZE;
    800010c6:	94de                	add	s1,s1,s7
    if ((pte = walk(pagetable, a, 1)) == 0)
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
  if (mappages(kpgtbl, va, sz, pa, perm) != 0)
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
  kpgtbl = (pagetable_t)kalloc();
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
  kvmmap(kpgtbl, KERNBASE, KERNBASE, (uint64)etext - KERNBASE, PTE_R | PTE_X);
    80001188:	4729                	li	a4,10
    8000118a:	80006697          	auipc	a3,0x80006
    8000118e:	e7668693          	addi	a3,a3,-394 # 7000 <_entry-0x7fff9000>
    80001192:	4605                	li	a2,1
    80001194:	067e                	slli	a2,a2,0x1f
    80001196:	85b2                	mv	a1,a2
    80001198:	8526                	mv	a0,s1
    8000119a:	f7dff0ef          	jal	80001116 <kvmmap>
  kvmmap(kpgtbl, (uint64)etext, (uint64)etext, PHYSTOP - (uint64)etext, PTE_R | PTE_W);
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
    800011dc:	003000ef          	jal	800019de <proc_mapstacks>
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
    800011f8:	00007797          	auipc	a5,0x7
    800011fc:	82a7b023          	sd	a0,-2016(a5) # 80007a18 <kernel_pagetable>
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
  pagetable = (pagetable_t)kalloc();
    80001212:	933ff0ef          	jal	80000b44 <kalloc>
    80001216:	84aa                	mv	s1,a0
  if (pagetable == 0)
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
void uvmunmap(pagetable_t pagetable, uint64 va, uint64 npages, int do_free)
{
    8000122e:	7139                	addi	sp,sp,-64
    80001230:	fc06                	sd	ra,56(sp)
    80001232:	f822                	sd	s0,48(sp)
    80001234:	0080                	addi	s0,sp,64
  uint64 a;
  pte_t *pte;

  if ((va % PGSIZE) != 0)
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

  for (a = va; a < va + npages * PGSIZE; a += PGSIZE)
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
    if (do_free)
    {
      uint64 pa = PTE2PA(*pte);
      kfree((void *)pa);
    }
    *pte = 0;
    80001274:	0004b023          	sd	zero,0(s1)
  for (a = va; a < va + npages * PGSIZE; a += PGSIZE)
    80001278:	995a                	add	s2,s2,s6
    8000127a:	03397563          	bgeu	s2,s3,800012a4 <uvmunmap+0x76>
    if ((pte = walk(pagetable, a, 0)) == 0) // leaf page table entry allocated?
    8000127e:	4601                	li	a2,0
    80001280:	85ca                	mv	a1,s2
    80001282:	8552                	mv	a0,s4
    80001284:	d09ff0ef          	jal	80000f8c <walk>
    80001288:	84aa                	mv	s1,a0
    8000128a:	d57d                	beqz	a0,80001278 <uvmunmap+0x4a>
    if ((*pte & PTE_V) == 0) // has physical page been allocated?
    8000128c:	611c                	ld	a5,0(a0)
    8000128e:	0017f713          	andi	a4,a5,1
    80001292:	d37d                	beqz	a4,80001278 <uvmunmap+0x4a>
    if (do_free)
    80001294:	fe0a80e3          	beqz	s5,80001274 <uvmunmap+0x46>
      uint64 pa = PTE2PA(*pte);
    80001298:	83a9                	srli	a5,a5,0xa
      kfree((void *)pa);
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
  if (newsz >= oldsz)
    return oldsz;
    800012c2:	84ae                	mv	s1,a1
  if (newsz >= oldsz)
    800012c4:	00b67d63          	bgeu	a2,a1,800012de <uvmdealloc+0x26>
    800012c8:	84b2                	mv	s1,a2

  if (PGROUNDUP(newsz) < PGROUNDUP(oldsz))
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
  if (newsz < oldsz)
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
  for (a = oldsz; a < newsz; a += PGSIZE)
    80001322:	08c97063          	bgeu	s2,a2,800013a2 <uvmalloc+0xa6>
    80001326:	fc26                	sd	s1,56(sp)
    80001328:	f44e                	sd	s3,40(sp)
    8000132a:	e85a                	sd	s6,16(sp)
    memset(mem, 0, PGSIZE);
    8000132c:	6985                	lui	s3,0x1
    if (mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R | PTE_U | xperm) != 0)
    8000132e:	0126eb13          	ori	s6,a3,18
    mem = kalloc();
    80001332:	813ff0ef          	jal	80000b44 <kalloc>
    80001336:	84aa                	mv	s1,a0
    if (mem == 0)
    80001338:	c50d                	beqz	a0,80001362 <uvmalloc+0x66>
    memset(mem, 0, PGSIZE);
    8000133a:	864e                	mv	a2,s3
    8000133c:	4581                	li	a1,0
    8000133e:	9bbff0ef          	jal	80000cf8 <memset>
    if (mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R | PTE_U | xperm) != 0)
    80001342:	875a                	mv	a4,s6
    80001344:	86a6                	mv	a3,s1
    80001346:	864e                	mv	a2,s3
    80001348:	85ca                	mv	a1,s2
    8000134a:	8556                	mv	a0,s5
    8000134c:	d15ff0ef          	jal	80001060 <mappages>
    80001350:	e915                	bnez	a0,80001384 <uvmalloc+0x88>
  for (a = oldsz; a < newsz; a += PGSIZE)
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
void freewalk(pagetable_t pagetable)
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
  for (int i = 0; i < 512; i++)
    800013b6:	84aa                	mv	s1,a0
    800013b8:	6905                	lui	s2,0x1
    800013ba:	992a                	add	s2,s2,a0
    800013bc:	a811                	j	800013d0 <freewalk+0x2a>
      freewalk((pagetable_t)child);
      pagetable[i] = 0;
    }
    else if (pte & PTE_V)
    {
      panic("freewalk: leaf");
    800013be:	00006517          	auipc	a0,0x6
    800013c2:	d7250513          	addi	a0,a0,-654 # 80007130 <etext+0x130>
    800013c6:	c5eff0ef          	jal	80000824 <panic>
  for (int i = 0; i < 512; i++)
    800013ca:	04a1                	addi	s1,s1,8
    800013cc:	03248163          	beq	s1,s2,800013ee <freewalk+0x48>
    pte_t pte = pagetable[i];
    800013d0:	609c                	ld	a5,0(s1)
    if ((pte & PTE_V) && (pte & (PTE_R | PTE_W | PTE_X)) == 0)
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
    {
    800013ec:	bff9                	j	800013ca <freewalk+0x24>
    }
  }
  kfree((void *)pagetable);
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
void uvmfree(pagetable_t pagetable, uint64 sz)
{
    80001402:	1101                	addi	sp,sp,-32
    80001404:	ec06                	sd	ra,24(sp)
    80001406:	e822                	sd	s0,16(sp)
    80001408:	e426                	sd	s1,8(sp)
    8000140a:	1000                	addi	s0,sp,32
    8000140c:	84aa                	mv	s1,a0
  if (sz > 0)
    8000140e:	e989                	bnez	a1,80001420 <uvmfree+0x1e>
    uvmunmap(pagetable, 0, PGROUNDUP(sz) / PGSIZE, 1);
  freewalk(pagetable);
    80001410:	8526                	mv	a0,s1
    80001412:	f95ff0ef          	jal	800013a6 <freewalk>
}
    80001416:	60e2                	ld	ra,24(sp)
    80001418:	6442                	ld	s0,16(sp)
    8000141a:	64a2                	ld	s1,8(sp)
    8000141c:	6105                	addi	sp,sp,32
    8000141e:	8082                	ret
    uvmunmap(pagetable, 0, PGROUNDUP(sz) / PGSIZE, 1);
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

  for (i = 0; i < sz; i += PGSIZE)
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
  for (i = 0; i < sz; i += PGSIZE)
    80001452:	4481                	li	s1,0
      continue; // physical page hasn't been allocated
    pa = PTE2PA(*pte);
    flags = PTE_FLAGS(*pte);
    if ((mem = kalloc()) == 0)
      goto err;
    memmove(mem, (char *)pa, PGSIZE);
    80001454:	6a05                	lui	s4,0x1
    80001456:	a021                	j	8000145e <uvmcopy+0x2a>
  for (i = 0; i < sz; i += PGSIZE)
    80001458:	94d2                	add	s1,s1,s4
    8000145a:	0554fc63          	bgeu	s1,s5,800014b2 <uvmcopy+0x7e>
    if ((pte = walk(old, i, 0)) == 0)
    8000145e:	4601                	li	a2,0
    80001460:	85a6                	mv	a1,s1
    80001462:	855a                	mv	a0,s6
    80001464:	b29ff0ef          	jal	80000f8c <walk>
    80001468:	d965                	beqz	a0,80001458 <uvmcopy+0x24>
    if ((*pte & PTE_V) == 0)
    8000146a:	00053983          	ld	s3,0(a0)
    8000146e:	0019f793          	andi	a5,s3,1
    80001472:	d3fd                	beqz	a5,80001458 <uvmcopy+0x24>
    if ((mem = kalloc()) == 0)
    80001474:	ed0ff0ef          	jal	80000b44 <kalloc>
    80001478:	892a                	mv	s2,a0
    8000147a:	c11d                	beqz	a0,800014a0 <uvmcopy+0x6c>
    pa = PTE2PA(*pte);
    8000147c:	00a9d593          	srli	a1,s3,0xa
    memmove(mem, (char *)pa, PGSIZE);
    80001480:	8652                	mv	a2,s4
    80001482:	05b2                	slli	a1,a1,0xc
    80001484:	8d5ff0ef          	jal	80000d58 <memmove>
    if (mappages(new, i, PGSIZE, (uint64)mem, flags) != 0)
    80001488:	3ff9f713          	andi	a4,s3,1023
    8000148c:	86ca                	mv	a3,s2
    8000148e:	8652                	mv	a2,s4
    80001490:	85a6                	mv	a1,s1
    80001492:	855e                	mv	a0,s7
    80001494:	bcdff0ef          	jal	80001060 <mappages>
    80001498:	d161                	beqz	a0,80001458 <uvmcopy+0x24>
    {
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
void uvmclear(pagetable_t pagetable, uint64 va)
{
    800014ce:	1141                	addi	sp,sp,-16
    800014d0:	e406                	sd	ra,8(sp)
    800014d2:	e022                	sd	s0,0(sp)
    800014d4:	0800                	addi	s0,sp,16
  pte_t *pte;

  pte = walk(pagetable, va, 0);
    800014d6:	4601                	li	a2,0
    800014d8:	ab5ff0ef          	jal	80000f8c <walk>
  if (pte == 0)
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
int copyinstr(pagetable_t pagetable, char *dst, uint64 srcva, uint64 max)
{
  uint64 n, va0, pa0;
  int got_null = 0;

  while (got_null == 0 && max > 0)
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
  {
    va0 = PGROUNDDOWN(srcva);
    80001518:	7b7d                	lui	s6,0xfffff
    pa0 = walkaddr(pagetable, va0);
    if (pa0 == 0)
      return -1;
    n = PGSIZE - (srcva - va0);
    8000151a:	6a05                	lui	s4,0x1
    8000151c:	a82d                	j	80001556 <copyinstr+0x5e>
    char *p = (char *)(pa0 + (srcva - va0));
    while (n > 0)
    {
      if (*p == '\0')
      {
        *dst = '\0';
    8000151e:	00078023          	sb	zero,0(a5)
        got_null = 1;
    80001522:	4785                	li	a5,1
      dst++;
    }

    srcva = va0 + PGSIZE;
  }
  if (got_null)
    80001524:	0017c793          	xori	a5,a5,1
    80001528:	40f0053b          	negw	a0,a5
  }
  else
  {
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
  while (got_null == 0 && max > 0)
    80001550:	04e58463          	beq	a1,a4,80001598 <copyinstr+0xa0>
{
    80001554:	84be                	mv	s1,a5
    va0 = PGROUNDDOWN(srcva);
    80001556:	016bf933          	and	s2,s7,s6
    pa0 = walkaddr(pagetable, va0);
    8000155a:	85ca                	mv	a1,s2
    8000155c:	8556                	mv	a0,s5
    8000155e:	ac9ff0ef          	jal	80001026 <walkaddr>
    if (pa0 == 0)
    80001562:	cd0d                	beqz	a0,8000159c <copyinstr+0xa4>
    n = PGSIZE - (srcva - va0);
    80001564:	417906b3          	sub	a3,s2,s7
    80001568:	96d2                	add	a3,a3,s4
    if (n > max)
    8000156a:	00d9f363          	bgeu	s3,a3,80001570 <copyinstr+0x78>
    8000156e:	86ce                	mv	a3,s3
    while (n > 0)
    80001570:	ca85                	beqz	a3,800015a0 <copyinstr+0xa8>
    char *p = (char *)(pa0 + (srcva - va0));
    80001572:	01750633          	add	a2,a0,s7
    80001576:	41260633          	sub	a2,a2,s2
    8000157a:	87a6                	mv	a5,s1
      if (*p == '\0')
    8000157c:	8e05                	sub	a2,a2,s1
    while (n > 0)
    8000157e:	96a6                	add	a3,a3,s1
    80001580:	85be                	mv	a1,a5
      if (*p == '\0')
    80001582:	00f60733          	add	a4,a2,a5
    80001586:	00074703          	lbu	a4,0(a4)
    8000158a:	db51                	beqz	a4,8000151e <copyinstr+0x26>
        *dst = *p;
    8000158c:	00e78023          	sb	a4,0(a5)
      dst++;
    80001590:	0785                	addi	a5,a5,1
    while (n > 0)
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
  if (got_null)
    800015aa:	0017c793          	xori	a5,a5,1
    800015ae:	40f0053b          	negw	a0,a5
}
    800015b2:	8082                	ret

00000000800015b4 <ismapped>:
  }
  return mem;
}

int ismapped(pagetable_t pagetable, uint64 va)
{
    800015b4:	1141                	addi	sp,sp,-16
    800015b6:	e406                	sd	ra,8(sp)
    800015b8:	e022                	sd	s0,0(sp)
    800015ba:	0800                	addi	s0,sp,16
  pte_t *pte = walk(pagetable, va, 0);
    800015bc:	4601                	li	a2,0
    800015be:	9cfff0ef          	jal	80000f8c <walk>
  if (pte == 0)
    800015c2:	c119                	beqz	a0,800015c8 <ismapped+0x14>
  {
    return 0;
  }
  if (*pte & PTE_V)
    800015c4:	6108                	ld	a0,0(a0)
    800015c6:	8905                	andi	a0,a0,1
  {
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
    800015e0:	594000ef          	jal	80001b74 <myproc>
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
  if (ismapped(pagetable, va))
    80001606:	85d2                	mv	a1,s4
    80001608:	854e                	mv	a0,s3
    8000160a:	fabff0ef          	jal	800015b4 <ismapped>
    return 0;
    8000160e:	4981                	li	s3,0
  if (ismapped(pagetable, va))
    80001610:	c501                	beqz	a0,80001618 <vmfault+0x48>
    80001612:	64e2                	ld	s1,24(sp)
    80001614:	6a02                	ld	s4,0(sp)
    80001616:	bfd9                	j	800015ec <vmfault+0x1c>
  mem = (uint64)kalloc();
    80001618:	d2cff0ef          	jal	80000b44 <kalloc>
    8000161c:	892a                	mv	s2,a0
  if (mem == 0)
    8000161e:	c905                	beqz	a0,8000164e <vmfault+0x7e>
  mem = (uint64)kalloc();
    80001620:	89aa                	mv	s3,a0
  memset((void *)mem, 0, PGSIZE);
    80001622:	6605                	lui	a2,0x1
    80001624:	4581                	li	a1,0
    80001626:	ed2ff0ef          	jal	80000cf8 <memset>
  if (mappages(p->pagetable, va, PGSIZE, mem, PTE_W | PTE_U | PTE_R) != 0)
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
  while (len > 0)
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
    if (va0 >= MAXVA)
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
  while (len > 0)
    800016a0:	040a8263          	beqz	s5,800016e4 <copyout+0x90>
    va0 = PGROUNDDOWN(dstva);
    800016a4:	01aa74b3          	and	s1,s4,s10
    if (va0 >= MAXVA)
    800016a8:	049ce263          	bltu	s9,s1,800016ec <copyout+0x98>
    pa0 = walkaddr(pagetable, va0);
    800016ac:	85a6                	mv	a1,s1
    800016ae:	855e                	mv	a0,s7
    800016b0:	977ff0ef          	jal	80001026 <walkaddr>
    800016b4:	89aa                	mv	s3,a0
    if (pa0 == 0)
    800016b6:	e901                	bnez	a0,800016c6 <copyout+0x72>
      if ((pa0 = vmfault(pagetable, va0, 0)) == 0)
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
    if ((*pte & PTE_W) == 0)
    800016d0:	611c                	ld	a5,0(a0)
    800016d2:	8b91                	andi	a5,a5,4
    800016d4:	cf8d                	beqz	a5,8000170e <copyout+0xba>
    n = PGSIZE - (dstva - va0);
    800016d6:	41448933          	sub	s2,s1,s4
    800016da:	9962                	add	s2,s2,s8
    if (n > len)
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
  while (len > 0)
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
    if (n > len)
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
  while (len > 0)
    80001760:	020a0163          	beqz	s4,80001782 <copyin+0x70>
    va0 = PGROUNDDOWN(srcva);
    80001764:	018979b3          	and	s3,s2,s8
    pa0 = walkaddr(pagetable, va0);
    80001768:	85ce                	mv	a1,s3
    8000176a:	855e                	mv	a0,s7
    8000176c:	8bbff0ef          	jal	80001026 <walkaddr>
    if (pa0 == 0)
    80001770:	f569                	bnez	a0,8000173a <copyin+0x28>
      if ((pa0 = vmfault(pagetable, va0, 0)) == 0)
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
// Handles a page fault in user space.
// Returns 0 on success, -1 on failure.
// This is the corrected handle_page_fault function for kernel/vm.c

int handle_page_fault(uint64 va, uint64 scause)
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
    800017b6:	3be000ef          	jal	80001b74 <myproc>
    800017ba:	892a                	mv	s2,a0
  uint file_offset = 0;
  uint bytes_to_read = 0;

  // Determine the access type for logging
  char *access_type;
  if (scause == 12)
    800017bc:	47b1                	li	a5,12
    access_type = "exec";
    800017be:	00006a17          	auipc	s4,0x6
    800017c2:	992a0a13          	addi	s4,s4,-1646 # 80007150 <etext+0x150>
  if (scause == 12)
    800017c6:	00f98963          	beq	s3,a5,800017d8 <handle_page_fault+0x38>
  else if (scause == 13)
    800017ca:	47b5                	li	a5,13
    access_type = "read";
  else
    access_type = "write"; // scause == 15
    800017cc:	00006a17          	auipc	s4,0x6
    800017d0:	98ca0a13          	addi	s4,s4,-1652 # 80007158 <etext+0x158>
  else if (scause == 13)
    800017d4:	00f98e63          	beq	s3,a5,800017f0 <handle_page_fault+0x50>

  // Align the faulting address to a page boundary
  va = PGROUNDDOWN(va);
    800017d8:	77fd                	lui	a5,0xfffff
    800017da:	8cfd                	and	s1,s1,a5
  // int valid_perms = 0;

  // --- Step 1: Check if the memory access is valid using the stored blueprint ---

  // Loop through the saved program headers to see if 'va' falls within a valid segment.
  for (i = 0; i < p->num_proghdrs; i++)
    800017dc:	679d                	lui	a5,0x7
    800017de:	97ca                	add	a5,a5,s2
    800017e0:	1787a503          	lw	a0,376(a5) # 7178 <_entry-0x7fff8e88>
    800017e4:	12a05a63          	blez	a0,80001918 <handle_page_fault+0x178>
    800017e8:	18890613          	addi	a2,s2,392 # 1188 <_entry-0x7fffee78>
    800017ec:	4881                	li	a7,0
    800017ee:	a819                	j	80001804 <handle_page_fault+0x64>
    access_type = "read";
    800017f0:	00006a17          	auipc	s4,0x6
    800017f4:	e70a0a13          	addi	s4,s4,-400 # 80007660 <etext+0x660>
    800017f8:	b7c5                	j	800017d8 <handle_page_fault+0x38>
  for (i = 0; i < p->num_proghdrs; i++)
    800017fa:	2885                	addiw	a7,a7,1
    800017fc:	03860613          	addi	a2,a2,56 # 1038 <_entry-0x7fffefc8>
    80001800:	10a88c63          	beq	a7,a0,80001918 <handle_page_fault+0x178>
  {
    if (va >= p->proghdrs[i].vaddr && va < p->proghdrs[i].vaddr + p->proghdrs[i].memsz)
    80001804:	00063803          	ld	a6,0(a2)
    80001808:	ff04e9e3          	bltu	s1,a6,800017fa <handle_page_fault+0x5a>
    8000180c:	01863303          	ld	t1,24(a2)
    80001810:	981a                	add	a6,a6,t1
    80001812:	ff04f4e3          	bgeu	s1,a6,800017fa <handle_page_fault+0x5a>
    {
      ph = &p->proghdrs[i]; // Found the segment this address belongs to.
    80001816:	00389a93          	slli	s5,a7,0x3
    8000181a:	411a8ab3          	sub	s5,s5,a7
    8000181e:	0a8e                	slli	s5,s5,0x3
    80001820:	178a8a93          	addi	s5,s5,376
    80001824:	9aca                	add	s5,s5,s2
      break;
    }
  }

  // Determine the cause for logging.
  if (ph != 0)
    80001826:	0e0a8963          	beqz	s5,80001918 <handle_page_fault+0x178>
    8000182a:	e05a                	sd	s6,0(sp)
    printf("[pid %d] KILL invalid-access va=0x%lx access=%s scause=%ld\n", p->pid, va, access_type, scause);
    return -1; // Failure
  }

  // If we get here, the access is valid. Log the initial fault.
  printf("[pid %d] PAGEFAULT va=0x%lx access=%s cause=%s scause=%ld\n", p->pid, va, access_type, cause_str, scause);
    8000182c:	87ce                	mv	a5,s3
    8000182e:	00006717          	auipc	a4,0x6
    80001832:	a4270713          	addi	a4,a4,-1470 # 80007270 <etext+0x270>
    80001836:	86d2                	mv	a3,s4
    80001838:	8626                	mv	a2,s1
    8000183a:	03092583          	lw	a1,48(s2)
    8000183e:	00006517          	auipc	a0,0x6
    80001842:	a4250513          	addi	a0,a0,-1470 # 80007280 <etext+0x280>
    80001846:	cb5fe0ef          	jal	800004fa <printf>

  // --- Step 2: Allocate a physical page ---
  mem = kalloc();
    8000184a:	afaff0ef          	jal	80000b44 <kalloc>
    8000184e:	8a2a                	mv	s4,a0
  if (mem == 0)
    80001850:	16050563          	beqz	a0,800019ba <handle_page_fault+0x21a>
    return -1;
  }

  // --- Step 3: Fill the page with the correct data ---
  // Start by zeroing the page. This correctly handles heap and BSS sections.
  memset(mem, 0, PGSIZE);
    80001854:	6605                	lui	a2,0x1
    80001856:	4581                	li	a1,0
    80001858:	8552                	mv	a0,s4
    8000185a:	c9eff0ef          	jal	80000cf8 <memset>
  // If the fault was for a program segment, load from the executable.
  if (ph != 0)
  {
    // Calculate the correct offset in the file using the saved program header.
    // This is the CRITICAL fix for the "Illegal Instruction" bug.
    file_offset = ph->off + (va - ph->vaddr);
    8000185e:	010ab783          	ld	a5,16(s5)

    // Determine how many bytes to read from the file into the page.
    if (ph->filesz > (va - ph->vaddr))
    80001862:	020abb03          	ld	s6,32(s5)
    80001866:	40f48733          	sub	a4,s1,a5
    8000186a:	05677763          	bgeu	a4,s6,800018b8 <handle_page_fault+0x118>
    file_offset = ph->off + (va - ph->vaddr);
    8000186e:	0004869b          	sext.w	a3,s1
    80001872:	0007871b          	sext.w	a4,a5
    {
      bytes_to_read = ph->filesz - (va - ph->vaddr);
    80001876:	00fb0b3b          	addw	s6,s6,a5
    8000187a:	409b0b3b          	subw	s6,s6,s1
      if (bytes_to_read > PGSIZE)
    8000187e:	6785                	lui	a5,0x1
    80001880:	1167e663          	bltu	a5,s6,8000198c <handle_page_fault+0x1ec>
    else
    {
      bytes_to_read = 0; // Happens for BSS, which is zero-filled.
    }

    if (bytes_to_read > 0)
    80001884:	020b0a63          	beqz	s6,800018b8 <handle_page_fault+0x118>
    file_offset = ph->off + (va - ph->vaddr);
    80001888:	008aba83          	ld	s5,8(s5)
    8000188c:	00da8abb          	addw	s5,s5,a3
    80001890:	40ea8abb          	subw	s5,s5,a4
    {
      ilock(p->exe_inode);
    80001894:	16893503          	ld	a0,360(s2)
    80001898:	3eb010ef          	jal	80003482 <ilock>
      // Read from the file (at the correct offset) into our new 'mem' buffer.
      if (readi(p->exe_inode, 0, (uint64)mem, file_offset, bytes_to_read) != bytes_to_read)
    8000189c:	875a                	mv	a4,s6
    8000189e:	86d6                	mv	a3,s5
    800018a0:	8652                	mv	a2,s4
    800018a2:	4581                	li	a1,0
    800018a4:	16893503          	ld	a0,360(s2)
    800018a8:	76d010ef          	jal	80003814 <readi>
    800018ac:	0f651263          	bne	a0,s6,80001990 <handle_page_fault+0x1f0>
        iunlock(p->exe_inode);
        kfree(mem);
        setkilled(p);
        return -1;
      }
      iunlock(p->exe_inode);
    800018b0:	16893503          	ld	a0,360(s2)
    800018b4:	47d010ef          	jal	80003530 <iunlock>
    }
    printf("[pid %d] LOADEXEC va=0x%lx scause=%ld\n", p->pid, va, scause);
    800018b8:	86ce                	mv	a3,s3
    800018ba:	8626                	mv	a2,s1
    800018bc:	03092583          	lw	a1,48(s2)
    800018c0:	00006517          	auipc	a0,0x6
    800018c4:	95850513          	addi	a0,a0,-1704 # 80007218 <etext+0x218>
    800018c8:	c33fe0ef          	jal	800004fa <printf>
    800018cc:	6b02                	ld	s6,0(sp)
    // This must be a new heap page, which is already correctly zero-filled.
    printf("[pid %d] ALLOC va=0x%lx scause=%ld\n", p->pid, va, scause);
  }

  // --- Step 4: Map the page in the page table ---
  if (mappages(p->pagetable, va, PGSIZE, (uint64)mem, PTE_U | PTE_R | PTE_W | PTE_X) != 0)
    800018ce:	4779                	li	a4,30
    800018d0:	86d2                	mv	a3,s4
    800018d2:	6605                	lui	a2,0x1
    800018d4:	85a6                	mv	a1,s1
    800018d6:	05093503          	ld	a0,80(s2)
    800018da:	f86ff0ef          	jal	80001060 <mappages>
    800018de:	8aaa                	mv	s5,a0
    800018e0:	e569                	bnez	a0,800019aa <handle_page_fault+0x20a>
    setkilled(p);
    return -1;
  }

  // --- Step 5: Log the successful allocation ---
  printf("[pid %d] RESIDENT va=0x%lx seq=%d scause=%ld\n", p->pid, va, p->next_fifo_seq, scause);
    800018e2:	874e                	mv	a4,s3
    800018e4:	17092683          	lw	a3,368(s2)
    800018e8:	8626                	mv	a2,s1
    800018ea:	03092583          	lw	a1,48(s2)
    800018ee:	00006517          	auipc	a0,0x6
    800018f2:	95250513          	addi	a0,a0,-1710 # 80007240 <etext+0x240>
    800018f6:	c05fe0ef          	jal	800004fa <printf>
  p->next_fifo_seq++;
    800018fa:	17092783          	lw	a5,368(s2)
    800018fe:	2785                	addiw	a5,a5,1 # 1001 <_entry-0x7fffefff>
    80001900:	16f92823          	sw	a5,368(s2)

  return 0; // Success!
}
    80001904:	8556                	mv	a0,s5
    80001906:	70e2                	ld	ra,56(sp)
    80001908:	7442                	ld	s0,48(sp)
    8000190a:	74a2                	ld	s1,40(sp)
    8000190c:	7902                	ld	s2,32(sp)
    8000190e:	69e2                	ld	s3,24(sp)
    80001910:	6a42                	ld	s4,16(sp)
    80001912:	6aa2                	ld	s5,8(sp)
    80001914:	6121                	addi	sp,sp,64
    80001916:	8082                	ret
  else if (va < p->sz)
    80001918:	04893783          	ld	a5,72(s2)
    8000191c:	04f4f063          	bgeu	s1,a5,8000195c <handle_page_fault+0x1bc>
  printf("[pid %d] PAGEFAULT va=0x%lx access=%s cause=%s scause=%ld\n", p->pid, va, access_type, cause_str, scause);
    80001920:	87ce                	mv	a5,s3
    80001922:	00006717          	auipc	a4,0x6
    80001926:	9c670713          	addi	a4,a4,-1594 # 800072e8 <etext+0x2e8>
    8000192a:	86d2                	mv	a3,s4
    8000192c:	8626                	mv	a2,s1
    8000192e:	03092583          	lw	a1,48(s2)
    80001932:	00006517          	auipc	a0,0x6
    80001936:	94e50513          	addi	a0,a0,-1714 # 80007280 <etext+0x280>
    8000193a:	bc1fe0ef          	jal	800004fa <printf>
  mem = kalloc();
    8000193e:	a06ff0ef          	jal	80000b44 <kalloc>
    80001942:	8a2a                	mv	s4,a0
  if (mem == 0)
    80001944:	ed2d                	bnez	a0,800019be <handle_page_fault+0x21e>
    printf("handle_page_fault: kalloc failed (out of memory)\n");
    80001946:	00006517          	auipc	a0,0x6
    8000194a:	89a50513          	addi	a0,a0,-1894 # 800071e0 <etext+0x1e0>
    8000194e:	badfe0ef          	jal	800004fa <printf>
    setkilled(p);
    80001952:	854a                	mv	a0,s2
    80001954:	26d000ef          	jal	800023c0 <setkilled>
    return -1;
    80001958:	5afd                	li	s5,-1
    8000195a:	b76d                	j	80001904 <handle_page_fault+0x164>
    printf("[pid %d] PAGEFAULT va=0x%lx access=%s cause=invalid scause=%ld\n", p->pid, va, access_type, scause);
    8000195c:	874e                	mv	a4,s3
    8000195e:	86d2                	mv	a3,s4
    80001960:	8626                	mv	a2,s1
    80001962:	03092583          	lw	a1,48(s2)
    80001966:	00005517          	auipc	a0,0x5
    8000196a:	7fa50513          	addi	a0,a0,2042 # 80007160 <etext+0x160>
    8000196e:	b8dfe0ef          	jal	800004fa <printf>
    printf("[pid %d] KILL invalid-access va=0x%lx access=%s scause=%ld\n", p->pid, va, access_type, scause);
    80001972:	874e                	mv	a4,s3
    80001974:	86d2                	mv	a3,s4
    80001976:	8626                	mv	a2,s1
    80001978:	03092583          	lw	a1,48(s2)
    8000197c:	00006517          	auipc	a0,0x6
    80001980:	82450513          	addi	a0,a0,-2012 # 800071a0 <etext+0x1a0>
    80001984:	b77fe0ef          	jal	800004fa <printf>
    return -1; // Failure
    80001988:	5afd                	li	s5,-1
    8000198a:	bfad                	j	80001904 <handle_page_fault+0x164>
        bytes_to_read = PGSIZE;
    8000198c:	6b05                	lui	s6,0x1
    8000198e:	bded                	j	80001888 <handle_page_fault+0xe8>
        iunlock(p->exe_inode);
    80001990:	16893503          	ld	a0,360(s2)
    80001994:	39d010ef          	jal	80003530 <iunlock>
        kfree(mem);
    80001998:	8552                	mv	a0,s4
    8000199a:	8c2ff0ef          	jal	80000a5c <kfree>
        setkilled(p);
    8000199e:	854a                	mv	a0,s2
    800019a0:	221000ef          	jal	800023c0 <setkilled>
        return -1;
    800019a4:	5afd                	li	s5,-1
    800019a6:	6b02                	ld	s6,0(sp)
    800019a8:	bfb1                	j	80001904 <handle_page_fault+0x164>
    kfree(mem);
    800019aa:	8552                	mv	a0,s4
    800019ac:	8b0ff0ef          	jal	80000a5c <kfree>
    setkilled(p);
    800019b0:	854a                	mv	a0,s2
    800019b2:	20f000ef          	jal	800023c0 <setkilled>
    return -1;
    800019b6:	5afd                	li	s5,-1
    800019b8:	b7b1                	j	80001904 <handle_page_fault+0x164>
    800019ba:	6b02                	ld	s6,0(sp)
    800019bc:	b769                	j	80001946 <handle_page_fault+0x1a6>
  memset(mem, 0, PGSIZE);
    800019be:	6605                	lui	a2,0x1
    800019c0:	4581                	li	a1,0
    800019c2:	8552                	mv	a0,s4
    800019c4:	b34ff0ef          	jal	80000cf8 <memset>
    printf("[pid %d] ALLOC va=0x%lx scause=%ld\n", p->pid, va, scause);
    800019c8:	86ce                	mv	a3,s3
    800019ca:	8626                	mv	a2,s1
    800019cc:	03092583          	lw	a1,48(s2)
    800019d0:	00006517          	auipc	a0,0x6
    800019d4:	8f050513          	addi	a0,a0,-1808 # 800072c0 <etext+0x2c0>
    800019d8:	b23fe0ef          	jal	800004fa <printf>
    800019dc:	bdcd                	j	800018ce <handle_page_fault+0x12e>

00000000800019de <proc_mapstacks>:
// Allocate a page for each process's kernel stack.
// Map it high in memory, followed by an invalid
// guard page.
void
proc_mapstacks(pagetable_t kpgtbl)
{
    800019de:	711d                	addi	sp,sp,-96
    800019e0:	ec86                	sd	ra,88(sp)
    800019e2:	e8a2                	sd	s0,80(sp)
    800019e4:	e4a6                	sd	s1,72(sp)
    800019e6:	e0ca                	sd	s2,64(sp)
    800019e8:	fc4e                	sd	s3,56(sp)
    800019ea:	f852                	sd	s4,48(sp)
    800019ec:	f456                	sd	s5,40(sp)
    800019ee:	f05a                	sd	s6,32(sp)
    800019f0:	ec5e                	sd	s7,24(sp)
    800019f2:	e862                	sd	s8,16(sp)
    800019f4:	e466                	sd	s9,8(sp)
    800019f6:	1080                	addi	s0,sp,96
    800019f8:	8aaa                	mv	s5,a0
  struct proc *p;
  
  for(p = proc; p < &proc[NPROC]; p++) {
    800019fa:	0000e497          	auipc	s1,0xe
    800019fe:	55e48493          	addi	s1,s1,1374 # 8000ff58 <proc>
    char *pa = kalloc();
    if(pa == 0)
      panic("kalloc");
    uint64 va = KSTACK((int) (p - proc));
    80001a02:	8ca6                	mv	s9,s1
    80001a04:	695997b7          	lui	a5,0x69599
    80001a08:	0786                	slli	a5,a5,0x1
    80001a0a:	83b78793          	addi	a5,a5,-1989 # 6959883b <_entry-0x16a677c5>
    80001a0e:	64151937          	lui	s2,0x64151
    80001a12:	1e890913          	addi	s2,s2,488 # 641511e8 <_entry-0x1beaee18>
    80001a16:	1902                	slli	s2,s2,0x20
    80001a18:	993e                	add	s2,s2,a5
    80001a1a:	040009b7          	lui	s3,0x4000
    80001a1e:	19fd                	addi	s3,s3,-1 # 3ffffff <_entry-0x7c000001>
    80001a20:	09b2                	slli	s3,s3,0xc
    kvmmap(kpgtbl, va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    80001a22:	4c19                	li	s8,6
    80001a24:	6b85                	lui	s7,0x1
  for(p = proc; p < &proc[NPROC]; p++) {
    80001a26:	6a21                	lui	s4,0x8
    80001a28:	980a0a13          	addi	s4,s4,-1664 # 7980 <_entry-0x7fff8680>
    80001a2c:	001f4b17          	auipc	s6,0x1f4
    80001a30:	52cb0b13          	addi	s6,s6,1324 # 801f5f58 <tickslock>
    char *pa = kalloc();
    80001a34:	910ff0ef          	jal	80000b44 <kalloc>
    80001a38:	862a                	mv	a2,a0
    if(pa == 0)
    80001a3a:	c121                	beqz	a0,80001a7a <proc_mapstacks+0x9c>
    uint64 va = KSTACK((int) (p - proc));
    80001a3c:	419485b3          	sub	a1,s1,s9
    80001a40:	859d                	srai	a1,a1,0x7
    80001a42:	032585b3          	mul	a1,a1,s2
    80001a46:	05b6                	slli	a1,a1,0xd
    80001a48:	6789                	lui	a5,0x2
    80001a4a:	9dbd                	addw	a1,a1,a5
    kvmmap(kpgtbl, va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    80001a4c:	8762                	mv	a4,s8
    80001a4e:	86de                	mv	a3,s7
    80001a50:	40b985b3          	sub	a1,s3,a1
    80001a54:	8556                	mv	a0,s5
    80001a56:	ec0ff0ef          	jal	80001116 <kvmmap>
  for(p = proc; p < &proc[NPROC]; p++) {
    80001a5a:	94d2                	add	s1,s1,s4
    80001a5c:	fd649ce3          	bne	s1,s6,80001a34 <proc_mapstacks+0x56>
  }
}
    80001a60:	60e6                	ld	ra,88(sp)
    80001a62:	6446                	ld	s0,80(sp)
    80001a64:	64a6                	ld	s1,72(sp)
    80001a66:	6906                	ld	s2,64(sp)
    80001a68:	79e2                	ld	s3,56(sp)
    80001a6a:	7a42                	ld	s4,48(sp)
    80001a6c:	7aa2                	ld	s5,40(sp)
    80001a6e:	7b02                	ld	s6,32(sp)
    80001a70:	6be2                	ld	s7,24(sp)
    80001a72:	6c42                	ld	s8,16(sp)
    80001a74:	6ca2                	ld	s9,8(sp)
    80001a76:	6125                	addi	sp,sp,96
    80001a78:	8082                	ret
      panic("kalloc");
    80001a7a:	00006517          	auipc	a0,0x6
    80001a7e:	87650513          	addi	a0,a0,-1930 # 800072f0 <etext+0x2f0>
    80001a82:	da3fe0ef          	jal	80000824 <panic>

0000000080001a86 <procinit>:

// initialize the proc table.
void
procinit(void)
{
    80001a86:	715d                	addi	sp,sp,-80
    80001a88:	e486                	sd	ra,72(sp)
    80001a8a:	e0a2                	sd	s0,64(sp)
    80001a8c:	fc26                	sd	s1,56(sp)
    80001a8e:	f84a                	sd	s2,48(sp)
    80001a90:	f44e                	sd	s3,40(sp)
    80001a92:	f052                	sd	s4,32(sp)
    80001a94:	ec56                	sd	s5,24(sp)
    80001a96:	e85a                	sd	s6,16(sp)
    80001a98:	e45e                	sd	s7,8(sp)
    80001a9a:	0880                	addi	s0,sp,80
  struct proc *p;
  
  initlock(&pid_lock, "nextpid");
    80001a9c:	00006597          	auipc	a1,0x6
    80001aa0:	85c58593          	addi	a1,a1,-1956 # 800072f8 <etext+0x2f8>
    80001aa4:	0000e517          	auipc	a0,0xe
    80001aa8:	08450513          	addi	a0,a0,132 # 8000fb28 <pid_lock>
    80001aac:	8f2ff0ef          	jal	80000b9e <initlock>
  initlock(&wait_lock, "wait_lock");
    80001ab0:	00006597          	auipc	a1,0x6
    80001ab4:	85058593          	addi	a1,a1,-1968 # 80007300 <etext+0x300>
    80001ab8:	0000e517          	auipc	a0,0xe
    80001abc:	08850513          	addi	a0,a0,136 # 8000fb40 <wait_lock>
    80001ac0:	8deff0ef          	jal	80000b9e <initlock>
  for(p = proc; p < &proc[NPROC]; p++) {
    80001ac4:	0000e497          	auipc	s1,0xe
    80001ac8:	49448493          	addi	s1,s1,1172 # 8000ff58 <proc>
      initlock(&p->lock, "proc");
    80001acc:	00006b97          	auipc	s7,0x6
    80001ad0:	844b8b93          	addi	s7,s7,-1980 # 80007310 <etext+0x310>
      p->state = UNUSED;
      p->kstack = KSTACK((int) (p - proc));
    80001ad4:	8b26                	mv	s6,s1
    80001ad6:	695997b7          	lui	a5,0x69599
    80001ada:	0786                	slli	a5,a5,0x1
    80001adc:	83b78793          	addi	a5,a5,-1989 # 6959883b <_entry-0x16a677c5>
    80001ae0:	64151937          	lui	s2,0x64151
    80001ae4:	1e890913          	addi	s2,s2,488 # 641511e8 <_entry-0x1beaee18>
    80001ae8:	1902                	slli	s2,s2,0x20
    80001aea:	993e                	add	s2,s2,a5
    80001aec:	040009b7          	lui	s3,0x4000
    80001af0:	19fd                	addi	s3,s3,-1 # 3ffffff <_entry-0x7c000001>
    80001af2:	09b2                	slli	s3,s3,0xc
  for(p = proc; p < &proc[NPROC]; p++) {
    80001af4:	6a21                	lui	s4,0x8
    80001af6:	980a0a13          	addi	s4,s4,-1664 # 7980 <_entry-0x7fff8680>
    80001afa:	001f4a97          	auipc	s5,0x1f4
    80001afe:	45ea8a93          	addi	s5,s5,1118 # 801f5f58 <tickslock>
      initlock(&p->lock, "proc");
    80001b02:	85de                	mv	a1,s7
    80001b04:	8526                	mv	a0,s1
    80001b06:	898ff0ef          	jal	80000b9e <initlock>
      p->state = UNUSED;
    80001b0a:	0004ac23          	sw	zero,24(s1)
      p->kstack = KSTACK((int) (p - proc));
    80001b0e:	416487b3          	sub	a5,s1,s6
    80001b12:	879d                	srai	a5,a5,0x7
    80001b14:	032787b3          	mul	a5,a5,s2
    80001b18:	07b6                	slli	a5,a5,0xd
    80001b1a:	6709                	lui	a4,0x2
    80001b1c:	9fb9                	addw	a5,a5,a4
    80001b1e:	40f987b3          	sub	a5,s3,a5
    80001b22:	e0bc                	sd	a5,64(s1)
  for(p = proc; p < &proc[NPROC]; p++) {
    80001b24:	94d2                	add	s1,s1,s4
    80001b26:	fd549ee3          	bne	s1,s5,80001b02 <procinit+0x7c>
  }
}
    80001b2a:	60a6                	ld	ra,72(sp)
    80001b2c:	6406                	ld	s0,64(sp)
    80001b2e:	74e2                	ld	s1,56(sp)
    80001b30:	7942                	ld	s2,48(sp)
    80001b32:	79a2                	ld	s3,40(sp)
    80001b34:	7a02                	ld	s4,32(sp)
    80001b36:	6ae2                	ld	s5,24(sp)
    80001b38:	6b42                	ld	s6,16(sp)
    80001b3a:	6ba2                	ld	s7,8(sp)
    80001b3c:	6161                	addi	sp,sp,80
    80001b3e:	8082                	ret

0000000080001b40 <cpuid>:
// Must be called with interrupts disabled,
// to prevent race with process being moved
// to a different CPU.
int
cpuid()
{
    80001b40:	1141                	addi	sp,sp,-16
    80001b42:	e406                	sd	ra,8(sp)
    80001b44:	e022                	sd	s0,0(sp)
    80001b46:	0800                	addi	s0,sp,16
  asm volatile("mv %0, tp" : "=r" (x) );
    80001b48:	8512                	mv	a0,tp
  int id = r_tp();
  return id;
}
    80001b4a:	2501                	sext.w	a0,a0
    80001b4c:	60a2                	ld	ra,8(sp)
    80001b4e:	6402                	ld	s0,0(sp)
    80001b50:	0141                	addi	sp,sp,16
    80001b52:	8082                	ret

0000000080001b54 <mycpu>:

// Return this CPU's cpu struct.
// Interrupts must be disabled.
struct cpu*
mycpu(void)
{
    80001b54:	1141                	addi	sp,sp,-16
    80001b56:	e406                	sd	ra,8(sp)
    80001b58:	e022                	sd	s0,0(sp)
    80001b5a:	0800                	addi	s0,sp,16
    80001b5c:	8792                	mv	a5,tp
  int id = cpuid();
  struct cpu *c = &cpus[id];
    80001b5e:	2781                	sext.w	a5,a5
    80001b60:	079e                	slli	a5,a5,0x7
  return c;
}
    80001b62:	0000e517          	auipc	a0,0xe
    80001b66:	ff650513          	addi	a0,a0,-10 # 8000fb58 <cpus>
    80001b6a:	953e                	add	a0,a0,a5
    80001b6c:	60a2                	ld	ra,8(sp)
    80001b6e:	6402                	ld	s0,0(sp)
    80001b70:	0141                	addi	sp,sp,16
    80001b72:	8082                	ret

0000000080001b74 <myproc>:

// Return the current struct proc *, or zero if none.
struct proc*
myproc(void)
{
    80001b74:	1101                	addi	sp,sp,-32
    80001b76:	ec06                	sd	ra,24(sp)
    80001b78:	e822                	sd	s0,16(sp)
    80001b7a:	e426                	sd	s1,8(sp)
    80001b7c:	1000                	addi	s0,sp,32
  push_off();
    80001b7e:	866ff0ef          	jal	80000be4 <push_off>
    80001b82:	8792                	mv	a5,tp
  struct cpu *c = mycpu();
  struct proc *p = c->proc;
    80001b84:	2781                	sext.w	a5,a5
    80001b86:	079e                	slli	a5,a5,0x7
    80001b88:	0000e717          	auipc	a4,0xe
    80001b8c:	fa070713          	addi	a4,a4,-96 # 8000fb28 <pid_lock>
    80001b90:	97ba                	add	a5,a5,a4
    80001b92:	7b9c                	ld	a5,48(a5)
    80001b94:	84be                	mv	s1,a5
  pop_off();
    80001b96:	8d6ff0ef          	jal	80000c6c <pop_off>
  return p;
}
    80001b9a:	8526                	mv	a0,s1
    80001b9c:	60e2                	ld	ra,24(sp)
    80001b9e:	6442                	ld	s0,16(sp)
    80001ba0:	64a2                	ld	s1,8(sp)
    80001ba2:	6105                	addi	sp,sp,32
    80001ba4:	8082                	ret

0000000080001ba6 <forkret>:

// A fork child's very first scheduling by scheduler()
// will swtch to forkret.
void
forkret(void)
{
    80001ba6:	7179                	addi	sp,sp,-48
    80001ba8:	f406                	sd	ra,40(sp)
    80001baa:	f022                	sd	s0,32(sp)
    80001bac:	ec26                	sd	s1,24(sp)
    80001bae:	1800                	addi	s0,sp,48
  extern char userret[];
  static int first = 1;
  struct proc *p = myproc();
    80001bb0:	fc5ff0ef          	jal	80001b74 <myproc>
    80001bb4:	84aa                	mv	s1,a0

  // Still holding p->lock from scheduler.
  release(&p->lock);
    80001bb6:	906ff0ef          	jal	80000cbc <release>

  if (first) {
    80001bba:	00006797          	auipc	a5,0x6
    80001bbe:	e367a783          	lw	a5,-458(a5) # 800079f0 <first.1>
    80001bc2:	cf95                	beqz	a5,80001bfe <forkret+0x58>
    // File system initialization must be run in the context of a
    // regular process (e.g., because it calls sleep), and thus cannot
    // be run from main().
    fsinit(ROOTDEV);
    80001bc4:	4505                	li	a0,1
    80001bc6:	3b1010ef          	jal	80003776 <fsinit>

    first = 0;
    80001bca:	00006797          	auipc	a5,0x6
    80001bce:	e207a323          	sw	zero,-474(a5) # 800079f0 <first.1>
    // ensure other cores see first=0.
    __sync_synchronize();
    80001bd2:	0330000f          	fence	rw,rw

    // We can invoke kexec() now that file system is initialized.
    // Put the return value (argc) of kexec into a0.
    p->trapframe->a0 = kexec("/init", (char *[]){ "/init", 0 });
    80001bd6:	00005797          	auipc	a5,0x5
    80001bda:	74278793          	addi	a5,a5,1858 # 80007318 <etext+0x318>
    80001bde:	fcf43823          	sd	a5,-48(s0)
    80001be2:	fc043c23          	sd	zero,-40(s0)
    80001be6:	fd040593          	addi	a1,s0,-48
    80001bea:	853e                	mv	a0,a5
    80001bec:	513020ef          	jal	800048fe <kexec>
    80001bf0:	6cbc                	ld	a5,88(s1)
    80001bf2:	fba8                	sd	a0,112(a5)
    if (p->trapframe->a0 == -1) {
    80001bf4:	6cbc                	ld	a5,88(s1)
    80001bf6:	7bb8                	ld	a4,112(a5)
    80001bf8:	57fd                	li	a5,-1
    80001bfa:	02f70d63          	beq	a4,a5,80001c34 <forkret+0x8e>
      panic("exec");
    }
  }

  // return to user space, mimicing usertrap()'s return.
  prepare_return();
    80001bfe:	2f1000ef          	jal	800026ee <prepare_return>
  uint64 satp = MAKE_SATP(p->pagetable);
    80001c02:	68a8                	ld	a0,80(s1)
    80001c04:	8131                	srli	a0,a0,0xc
  uint64 trampoline_userret = TRAMPOLINE + (userret - trampoline);
    80001c06:	04000737          	lui	a4,0x4000
    80001c0a:	177d                	addi	a4,a4,-1 # 3ffffff <_entry-0x7c000001>
    80001c0c:	0732                	slli	a4,a4,0xc
    80001c0e:	00004797          	auipc	a5,0x4
    80001c12:	48e78793          	addi	a5,a5,1166 # 8000609c <userret>
    80001c16:	00004697          	auipc	a3,0x4
    80001c1a:	3ea68693          	addi	a3,a3,1002 # 80006000 <_trampoline>
    80001c1e:	8f95                	sub	a5,a5,a3
    80001c20:	97ba                	add	a5,a5,a4
  ((void (*)(uint64))trampoline_userret)(satp);
    80001c22:	577d                	li	a4,-1
    80001c24:	177e                	slli	a4,a4,0x3f
    80001c26:	8d59                	or	a0,a0,a4
    80001c28:	9782                	jalr	a5
}
    80001c2a:	70a2                	ld	ra,40(sp)
    80001c2c:	7402                	ld	s0,32(sp)
    80001c2e:	64e2                	ld	s1,24(sp)
    80001c30:	6145                	addi	sp,sp,48
    80001c32:	8082                	ret
      panic("exec");
    80001c34:	00005517          	auipc	a0,0x5
    80001c38:	51c50513          	addi	a0,a0,1308 # 80007150 <etext+0x150>
    80001c3c:	be9fe0ef          	jal	80000824 <panic>

0000000080001c40 <allocpid>:
{
    80001c40:	1101                	addi	sp,sp,-32
    80001c42:	ec06                	sd	ra,24(sp)
    80001c44:	e822                	sd	s0,16(sp)
    80001c46:	e426                	sd	s1,8(sp)
    80001c48:	1000                	addi	s0,sp,32
  acquire(&pid_lock);
    80001c4a:	0000e517          	auipc	a0,0xe
    80001c4e:	ede50513          	addi	a0,a0,-290 # 8000fb28 <pid_lock>
    80001c52:	fd7fe0ef          	jal	80000c28 <acquire>
  pid = nextpid;
    80001c56:	00006797          	auipc	a5,0x6
    80001c5a:	d9e78793          	addi	a5,a5,-610 # 800079f4 <nextpid>
    80001c5e:	4384                	lw	s1,0(a5)
  nextpid = nextpid + 1;
    80001c60:	0014871b          	addiw	a4,s1,1
    80001c64:	c398                	sw	a4,0(a5)
  release(&pid_lock);
    80001c66:	0000e517          	auipc	a0,0xe
    80001c6a:	ec250513          	addi	a0,a0,-318 # 8000fb28 <pid_lock>
    80001c6e:	84eff0ef          	jal	80000cbc <release>
}
    80001c72:	8526                	mv	a0,s1
    80001c74:	60e2                	ld	ra,24(sp)
    80001c76:	6442                	ld	s0,16(sp)
    80001c78:	64a2                	ld	s1,8(sp)
    80001c7a:	6105                	addi	sp,sp,32
    80001c7c:	8082                	ret

0000000080001c7e <proc_pagetable>:
{
    80001c7e:	1101                	addi	sp,sp,-32
    80001c80:	ec06                	sd	ra,24(sp)
    80001c82:	e822                	sd	s0,16(sp)
    80001c84:	e426                	sd	s1,8(sp)
    80001c86:	e04a                	sd	s2,0(sp)
    80001c88:	1000                	addi	s0,sp,32
    80001c8a:	892a                	mv	s2,a0
  pagetable = uvmcreate();
    80001c8c:	d7cff0ef          	jal	80001208 <uvmcreate>
    80001c90:	84aa                	mv	s1,a0
  if(pagetable == 0)
    80001c92:	cd05                	beqz	a0,80001cca <proc_pagetable+0x4c>
  if(mappages(pagetable, TRAMPOLINE, PGSIZE,
    80001c94:	4729                	li	a4,10
    80001c96:	00004697          	auipc	a3,0x4
    80001c9a:	36a68693          	addi	a3,a3,874 # 80006000 <_trampoline>
    80001c9e:	6605                	lui	a2,0x1
    80001ca0:	040005b7          	lui	a1,0x4000
    80001ca4:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001ca6:	05b2                	slli	a1,a1,0xc
    80001ca8:	bb8ff0ef          	jal	80001060 <mappages>
    80001cac:	02054663          	bltz	a0,80001cd8 <proc_pagetable+0x5a>
  if(mappages(pagetable, TRAPFRAME, PGSIZE,
    80001cb0:	4719                	li	a4,6
    80001cb2:	05893683          	ld	a3,88(s2)
    80001cb6:	6605                	lui	a2,0x1
    80001cb8:	020005b7          	lui	a1,0x2000
    80001cbc:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001cbe:	05b6                	slli	a1,a1,0xd
    80001cc0:	8526                	mv	a0,s1
    80001cc2:	b9eff0ef          	jal	80001060 <mappages>
    80001cc6:	00054f63          	bltz	a0,80001ce4 <proc_pagetable+0x66>
}
    80001cca:	8526                	mv	a0,s1
    80001ccc:	60e2                	ld	ra,24(sp)
    80001cce:	6442                	ld	s0,16(sp)
    80001cd0:	64a2                	ld	s1,8(sp)
    80001cd2:	6902                	ld	s2,0(sp)
    80001cd4:	6105                	addi	sp,sp,32
    80001cd6:	8082                	ret
    uvmfree(pagetable, 0);
    80001cd8:	4581                	li	a1,0
    80001cda:	8526                	mv	a0,s1
    80001cdc:	f26ff0ef          	jal	80001402 <uvmfree>
    return 0;
    80001ce0:	4481                	li	s1,0
    80001ce2:	b7e5                	j	80001cca <proc_pagetable+0x4c>
    uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001ce4:	4681                	li	a3,0
    80001ce6:	4605                	li	a2,1
    80001ce8:	040005b7          	lui	a1,0x4000
    80001cec:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001cee:	05b2                	slli	a1,a1,0xc
    80001cf0:	8526                	mv	a0,s1
    80001cf2:	d3cff0ef          	jal	8000122e <uvmunmap>
    uvmfree(pagetable, 0);
    80001cf6:	4581                	li	a1,0
    80001cf8:	8526                	mv	a0,s1
    80001cfa:	f08ff0ef          	jal	80001402 <uvmfree>
    return 0;
    80001cfe:	4481                	li	s1,0
    80001d00:	b7e9                	j	80001cca <proc_pagetable+0x4c>

0000000080001d02 <proc_freepagetable>:
{
    80001d02:	1101                	addi	sp,sp,-32
    80001d04:	ec06                	sd	ra,24(sp)
    80001d06:	e822                	sd	s0,16(sp)
    80001d08:	e426                	sd	s1,8(sp)
    80001d0a:	e04a                	sd	s2,0(sp)
    80001d0c:	1000                	addi	s0,sp,32
    80001d0e:	84aa                	mv	s1,a0
    80001d10:	892e                	mv	s2,a1
  uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001d12:	4681                	li	a3,0
    80001d14:	4605                	li	a2,1
    80001d16:	040005b7          	lui	a1,0x4000
    80001d1a:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001d1c:	05b2                	slli	a1,a1,0xc
    80001d1e:	d10ff0ef          	jal	8000122e <uvmunmap>
  uvmunmap(pagetable, TRAPFRAME, 1, 0);
    80001d22:	4681                	li	a3,0
    80001d24:	4605                	li	a2,1
    80001d26:	020005b7          	lui	a1,0x2000
    80001d2a:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001d2c:	05b6                	slli	a1,a1,0xd
    80001d2e:	8526                	mv	a0,s1
    80001d30:	cfeff0ef          	jal	8000122e <uvmunmap>
  uvmfree(pagetable, sz);
    80001d34:	85ca                	mv	a1,s2
    80001d36:	8526                	mv	a0,s1
    80001d38:	ecaff0ef          	jal	80001402 <uvmfree>
}
    80001d3c:	60e2                	ld	ra,24(sp)
    80001d3e:	6442                	ld	s0,16(sp)
    80001d40:	64a2                	ld	s1,8(sp)
    80001d42:	6902                	ld	s2,0(sp)
    80001d44:	6105                	addi	sp,sp,32
    80001d46:	8082                	ret

0000000080001d48 <freeproc>:
{
    80001d48:	1101                	addi	sp,sp,-32
    80001d4a:	ec06                	sd	ra,24(sp)
    80001d4c:	e822                	sd	s0,16(sp)
    80001d4e:	e426                	sd	s1,8(sp)
    80001d50:	1000                	addi	s0,sp,32
    80001d52:	84aa                	mv	s1,a0
  if(p->trapframe)
    80001d54:	6d28                	ld	a0,88(a0)
    80001d56:	c119                	beqz	a0,80001d5c <freeproc+0x14>
    kfree((void*)p->trapframe);
    80001d58:	d05fe0ef          	jal	80000a5c <kfree>
  p->trapframe = 0;
    80001d5c:	0404bc23          	sd	zero,88(s1)
  if(p->pagetable)
    80001d60:	68a8                	ld	a0,80(s1)
    80001d62:	c501                	beqz	a0,80001d6a <freeproc+0x22>
    proc_freepagetable(p->pagetable, p->sz);
    80001d64:	64ac                	ld	a1,72(s1)
    80001d66:	f9dff0ef          	jal	80001d02 <proc_freepagetable>
  p->pagetable = 0;
    80001d6a:	0404b823          	sd	zero,80(s1)
  p->sz = 0;
    80001d6e:	0404b423          	sd	zero,72(s1)
  p->pid = 0;
    80001d72:	0204a823          	sw	zero,48(s1)
  p->parent = 0;
    80001d76:	0204bc23          	sd	zero,56(s1)
  p->name[0] = 0;
    80001d7a:	14048c23          	sb	zero,344(s1)
  p->chan = 0;
    80001d7e:	0204b023          	sd	zero,32(s1)
  p->killed = 0;
    80001d82:	0204a423          	sw	zero,40(s1)
  p->xstate = 0;
    80001d86:	0204a623          	sw	zero,44(s1)
  p->state = UNUSED;
    80001d8a:	0004ac23          	sw	zero,24(s1)
}
    80001d8e:	60e2                	ld	ra,24(sp)
    80001d90:	6442                	ld	s0,16(sp)
    80001d92:	64a2                	ld	s1,8(sp)
    80001d94:	6105                	addi	sp,sp,32
    80001d96:	8082                	ret

0000000080001d98 <allocproc>:
{
    80001d98:	7179                	addi	sp,sp,-48
    80001d9a:	f406                	sd	ra,40(sp)
    80001d9c:	f022                	sd	s0,32(sp)
    80001d9e:	ec26                	sd	s1,24(sp)
    80001da0:	e84a                	sd	s2,16(sp)
    80001da2:	e44e                	sd	s3,8(sp)
    80001da4:	1800                	addi	s0,sp,48
  for(p = proc; p < &proc[NPROC]; p++) {
    80001da6:	0000e497          	auipc	s1,0xe
    80001daa:	1b248493          	addi	s1,s1,434 # 8000ff58 <proc>
    80001dae:	6921                	lui	s2,0x8
    80001db0:	98090913          	addi	s2,s2,-1664 # 7980 <_entry-0x7fff8680>
    80001db4:	001f4997          	auipc	s3,0x1f4
    80001db8:	1a498993          	addi	s3,s3,420 # 801f5f58 <tickslock>
    acquire(&p->lock);
    80001dbc:	8526                	mv	a0,s1
    80001dbe:	e6bfe0ef          	jal	80000c28 <acquire>
    if(p->state == UNUSED) {
    80001dc2:	4c9c                	lw	a5,24(s1)
    80001dc4:	cb89                	beqz	a5,80001dd6 <allocproc+0x3e>
      release(&p->lock);
    80001dc6:	8526                	mv	a0,s1
    80001dc8:	ef5fe0ef          	jal	80000cbc <release>
  for(p = proc; p < &proc[NPROC]; p++) {
    80001dcc:	94ca                	add	s1,s1,s2
    80001dce:	ff3497e3          	bne	s1,s3,80001dbc <allocproc+0x24>
  return 0;
    80001dd2:	4481                	li	s1,0
    80001dd4:	a089                	j	80001e16 <allocproc+0x7e>
  p->pid = allocpid();
    80001dd6:	e6bff0ef          	jal	80001c40 <allocpid>
    80001dda:	d888                	sw	a0,48(s1)
  p->state = USED;
    80001ddc:	4785                	li	a5,1
    80001dde:	cc9c                	sw	a5,24(s1)
  if((p->trapframe = (struct trapframe *)kalloc()) == 0){
    80001de0:	d65fe0ef          	jal	80000b44 <kalloc>
    80001de4:	892a                	mv	s2,a0
    80001de6:	eca8                	sd	a0,88(s1)
    80001de8:	cd1d                	beqz	a0,80001e26 <allocproc+0x8e>
  p->pagetable = proc_pagetable(p);
    80001dea:	8526                	mv	a0,s1
    80001dec:	e93ff0ef          	jal	80001c7e <proc_pagetable>
    80001df0:	892a                	mv	s2,a0
    80001df2:	e8a8                	sd	a0,80(s1)
  if(p->pagetable == 0){
    80001df4:	c129                	beqz	a0,80001e36 <allocproc+0x9e>
  memset(&p->context, 0, sizeof(p->context));
    80001df6:	07000613          	li	a2,112
    80001dfa:	4581                	li	a1,0
    80001dfc:	06048513          	addi	a0,s1,96
    80001e00:	ef9fe0ef          	jal	80000cf8 <memset>
  p->context.ra = (uint64)forkret;
    80001e04:	00000797          	auipc	a5,0x0
    80001e08:	da278793          	addi	a5,a5,-606 # 80001ba6 <forkret>
    80001e0c:	f0bc                	sd	a5,96(s1)
  p->context.sp = p->kstack + PGSIZE;
    80001e0e:	60bc                	ld	a5,64(s1)
    80001e10:	6705                	lui	a4,0x1
    80001e12:	97ba                	add	a5,a5,a4
    80001e14:	f4bc                	sd	a5,104(s1)
}
    80001e16:	8526                	mv	a0,s1
    80001e18:	70a2                	ld	ra,40(sp)
    80001e1a:	7402                	ld	s0,32(sp)
    80001e1c:	64e2                	ld	s1,24(sp)
    80001e1e:	6942                	ld	s2,16(sp)
    80001e20:	69a2                	ld	s3,8(sp)
    80001e22:	6145                	addi	sp,sp,48
    80001e24:	8082                	ret
    freeproc(p);
    80001e26:	8526                	mv	a0,s1
    80001e28:	f21ff0ef          	jal	80001d48 <freeproc>
    release(&p->lock);
    80001e2c:	8526                	mv	a0,s1
    80001e2e:	e8ffe0ef          	jal	80000cbc <release>
    return 0;
    80001e32:	84ca                	mv	s1,s2
    80001e34:	b7cd                	j	80001e16 <allocproc+0x7e>
    freeproc(p);
    80001e36:	8526                	mv	a0,s1
    80001e38:	f11ff0ef          	jal	80001d48 <freeproc>
    release(&p->lock);
    80001e3c:	8526                	mv	a0,s1
    80001e3e:	e7ffe0ef          	jal	80000cbc <release>
    return 0;
    80001e42:	84ca                	mv	s1,s2
    80001e44:	bfc9                	j	80001e16 <allocproc+0x7e>

0000000080001e46 <userinit>:
{
    80001e46:	1101                	addi	sp,sp,-32
    80001e48:	ec06                	sd	ra,24(sp)
    80001e4a:	e822                	sd	s0,16(sp)
    80001e4c:	e426                	sd	s1,8(sp)
    80001e4e:	1000                	addi	s0,sp,32
  p = allocproc();
    80001e50:	f49ff0ef          	jal	80001d98 <allocproc>
    80001e54:	84aa                	mv	s1,a0
  initproc = p;
    80001e56:	00006797          	auipc	a5,0x6
    80001e5a:	bca7b523          	sd	a0,-1078(a5) # 80007a20 <initproc>
  p->cwd = namei("/");
    80001e5e:	00005517          	auipc	a0,0x5
    80001e62:	4c250513          	addi	a0,a0,1218 # 80007320 <etext+0x320>
    80001e66:	64b010ef          	jal	80003cb0 <namei>
    80001e6a:	14a4b823          	sd	a0,336(s1)
  p->state = RUNNABLE;
    80001e6e:	478d                	li	a5,3
    80001e70:	cc9c                	sw	a5,24(s1)
  release(&p->lock);
    80001e72:	8526                	mv	a0,s1
    80001e74:	e49fe0ef          	jal	80000cbc <release>
}
    80001e78:	60e2                	ld	ra,24(sp)
    80001e7a:	6442                	ld	s0,16(sp)
    80001e7c:	64a2                	ld	s1,8(sp)
    80001e7e:	6105                	addi	sp,sp,32
    80001e80:	8082                	ret

0000000080001e82 <growproc>:
{
    80001e82:	1101                	addi	sp,sp,-32
    80001e84:	ec06                	sd	ra,24(sp)
    80001e86:	e822                	sd	s0,16(sp)
    80001e88:	e426                	sd	s1,8(sp)
    80001e8a:	e04a                	sd	s2,0(sp)
    80001e8c:	1000                	addi	s0,sp,32
    80001e8e:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80001e90:	ce5ff0ef          	jal	80001b74 <myproc>
    80001e94:	892a                	mv	s2,a0
  sz = p->sz;
    80001e96:	652c                	ld	a1,72(a0)
  if(n > 0){
    80001e98:	02905963          	blez	s1,80001eca <growproc+0x48>
    if(sz + n > TRAPFRAME) {
    80001e9c:	00b48633          	add	a2,s1,a1
    80001ea0:	020007b7          	lui	a5,0x2000
    80001ea4:	17fd                	addi	a5,a5,-1 # 1ffffff <_entry-0x7e000001>
    80001ea6:	07b6                	slli	a5,a5,0xd
    80001ea8:	02c7ea63          	bltu	a5,a2,80001edc <growproc+0x5a>
    if((sz = uvmalloc(p->pagetable, sz, sz + n, PTE_W)) == 0) {
    80001eac:	4691                	li	a3,4
    80001eae:	6928                	ld	a0,80(a0)
    80001eb0:	c4cff0ef          	jal	800012fc <uvmalloc>
    80001eb4:	85aa                	mv	a1,a0
    80001eb6:	c50d                	beqz	a0,80001ee0 <growproc+0x5e>
  p->sz = sz;
    80001eb8:	04b93423          	sd	a1,72(s2)
  return 0;
    80001ebc:	4501                	li	a0,0
}
    80001ebe:	60e2                	ld	ra,24(sp)
    80001ec0:	6442                	ld	s0,16(sp)
    80001ec2:	64a2                	ld	s1,8(sp)
    80001ec4:	6902                	ld	s2,0(sp)
    80001ec6:	6105                	addi	sp,sp,32
    80001ec8:	8082                	ret
  } else if(n < 0){
    80001eca:	fe04d7e3          	bgez	s1,80001eb8 <growproc+0x36>
    sz = uvmdealloc(p->pagetable, sz, sz + n);
    80001ece:	00b48633          	add	a2,s1,a1
    80001ed2:	6928                	ld	a0,80(a0)
    80001ed4:	be4ff0ef          	jal	800012b8 <uvmdealloc>
    80001ed8:	85aa                	mv	a1,a0
    80001eda:	bff9                	j	80001eb8 <growproc+0x36>
      return -1;
    80001edc:	557d                	li	a0,-1
    80001ede:	b7c5                	j	80001ebe <growproc+0x3c>
      return -1;
    80001ee0:	557d                	li	a0,-1
    80001ee2:	bff1                	j	80001ebe <growproc+0x3c>

0000000080001ee4 <kfork>:
{
    80001ee4:	7139                	addi	sp,sp,-64
    80001ee6:	fc06                	sd	ra,56(sp)
    80001ee8:	f822                	sd	s0,48(sp)
    80001eea:	f426                	sd	s1,40(sp)
    80001eec:	e456                	sd	s5,8(sp)
    80001eee:	0080                	addi	s0,sp,64
  struct proc *p = myproc();
    80001ef0:	c85ff0ef          	jal	80001b74 <myproc>
    80001ef4:	8aaa                	mv	s5,a0
  if((np = allocproc()) == 0){
    80001ef6:	ea3ff0ef          	jal	80001d98 <allocproc>
    80001efa:	0e050a63          	beqz	a0,80001fee <kfork+0x10a>
    80001efe:	e852                	sd	s4,16(sp)
    80001f00:	8a2a                	mv	s4,a0
  if(uvmcopy(p->pagetable, np->pagetable, p->sz) < 0){
    80001f02:	048ab603          	ld	a2,72(s5)
    80001f06:	692c                	ld	a1,80(a0)
    80001f08:	050ab503          	ld	a0,80(s5)
    80001f0c:	d28ff0ef          	jal	80001434 <uvmcopy>
    80001f10:	04054863          	bltz	a0,80001f60 <kfork+0x7c>
    80001f14:	f04a                	sd	s2,32(sp)
    80001f16:	ec4e                	sd	s3,24(sp)
  np->sz = p->sz;
    80001f18:	048ab783          	ld	a5,72(s5)
    80001f1c:	04fa3423          	sd	a5,72(s4)
  *(np->trapframe) = *(p->trapframe);
    80001f20:	058ab683          	ld	a3,88(s5)
    80001f24:	87b6                	mv	a5,a3
    80001f26:	058a3703          	ld	a4,88(s4)
    80001f2a:	12068693          	addi	a3,a3,288
    80001f2e:	6388                	ld	a0,0(a5)
    80001f30:	678c                	ld	a1,8(a5)
    80001f32:	6b90                	ld	a2,16(a5)
    80001f34:	e308                	sd	a0,0(a4)
    80001f36:	e70c                	sd	a1,8(a4)
    80001f38:	eb10                	sd	a2,16(a4)
    80001f3a:	6f90                	ld	a2,24(a5)
    80001f3c:	ef10                	sd	a2,24(a4)
    80001f3e:	02078793          	addi	a5,a5,32
    80001f42:	02070713          	addi	a4,a4,32 # 1020 <_entry-0x7fffefe0>
    80001f46:	fed794e3          	bne	a5,a3,80001f2e <kfork+0x4a>
  np->trapframe->a0 = 0;
    80001f4a:	058a3783          	ld	a5,88(s4)
    80001f4e:	0607b823          	sd	zero,112(a5)
  for(i = 0; i < NOFILE; i++)
    80001f52:	0d0a8493          	addi	s1,s5,208
    80001f56:	0d0a0913          	addi	s2,s4,208
    80001f5a:	150a8993          	addi	s3,s5,336
    80001f5e:	a831                	j	80001f7a <kfork+0x96>
    freeproc(np);
    80001f60:	8552                	mv	a0,s4
    80001f62:	de7ff0ef          	jal	80001d48 <freeproc>
    release(&np->lock);
    80001f66:	8552                	mv	a0,s4
    80001f68:	d55fe0ef          	jal	80000cbc <release>
    return -1;
    80001f6c:	54fd                	li	s1,-1
    80001f6e:	6a42                	ld	s4,16(sp)
    80001f70:	a885                	j	80001fe0 <kfork+0xfc>
  for(i = 0; i < NOFILE; i++)
    80001f72:	04a1                	addi	s1,s1,8
    80001f74:	0921                	addi	s2,s2,8
    80001f76:	01348963          	beq	s1,s3,80001f88 <kfork+0xa4>
    if(p->ofile[i])
    80001f7a:	6088                	ld	a0,0(s1)
    80001f7c:	d97d                	beqz	a0,80001f72 <kfork+0x8e>
      np->ofile[i] = filedup(p->ofile[i]);
    80001f7e:	2ee020ef          	jal	8000426c <filedup>
    80001f82:	00a93023          	sd	a0,0(s2)
    80001f86:	b7f5                	j	80001f72 <kfork+0x8e>
  np->cwd = idup(p->cwd);
    80001f88:	150ab503          	ld	a0,336(s5)
    80001f8c:	4c0010ef          	jal	8000344c <idup>
    80001f90:	14aa3823          	sd	a0,336(s4)
  safestrcpy(np->name, p->name, sizeof(p->name));
    80001f94:	4641                	li	a2,16
    80001f96:	158a8593          	addi	a1,s5,344
    80001f9a:	158a0513          	addi	a0,s4,344
    80001f9e:	eaffe0ef          	jal	80000e4c <safestrcpy>
  pid = np->pid;
    80001fa2:	030a2483          	lw	s1,48(s4)
  release(&np->lock);
    80001fa6:	8552                	mv	a0,s4
    80001fa8:	d15fe0ef          	jal	80000cbc <release>
  acquire(&wait_lock);
    80001fac:	0000e517          	auipc	a0,0xe
    80001fb0:	b9450513          	addi	a0,a0,-1132 # 8000fb40 <wait_lock>
    80001fb4:	c75fe0ef          	jal	80000c28 <acquire>
  np->parent = p;
    80001fb8:	035a3c23          	sd	s5,56(s4)
  release(&wait_lock);
    80001fbc:	0000e517          	auipc	a0,0xe
    80001fc0:	b8450513          	addi	a0,a0,-1148 # 8000fb40 <wait_lock>
    80001fc4:	cf9fe0ef          	jal	80000cbc <release>
  acquire(&np->lock);
    80001fc8:	8552                	mv	a0,s4
    80001fca:	c5ffe0ef          	jal	80000c28 <acquire>
  np->state = RUNNABLE;
    80001fce:	478d                	li	a5,3
    80001fd0:	00fa2c23          	sw	a5,24(s4)
  release(&np->lock);
    80001fd4:	8552                	mv	a0,s4
    80001fd6:	ce7fe0ef          	jal	80000cbc <release>
  return pid;
    80001fda:	7902                	ld	s2,32(sp)
    80001fdc:	69e2                	ld	s3,24(sp)
    80001fde:	6a42                	ld	s4,16(sp)
}
    80001fe0:	8526                	mv	a0,s1
    80001fe2:	70e2                	ld	ra,56(sp)
    80001fe4:	7442                	ld	s0,48(sp)
    80001fe6:	74a2                	ld	s1,40(sp)
    80001fe8:	6aa2                	ld	s5,8(sp)
    80001fea:	6121                	addi	sp,sp,64
    80001fec:	8082                	ret
    return -1;
    80001fee:	54fd                	li	s1,-1
    80001ff0:	bfc5                	j	80001fe0 <kfork+0xfc>

0000000080001ff2 <scheduler>:
{
    80001ff2:	715d                	addi	sp,sp,-80
    80001ff4:	e486                	sd	ra,72(sp)
    80001ff6:	e0a2                	sd	s0,64(sp)
    80001ff8:	fc26                	sd	s1,56(sp)
    80001ffa:	f84a                	sd	s2,48(sp)
    80001ffc:	f44e                	sd	s3,40(sp)
    80001ffe:	f052                	sd	s4,32(sp)
    80002000:	ec56                	sd	s5,24(sp)
    80002002:	e85a                	sd	s6,16(sp)
    80002004:	e45e                	sd	s7,8(sp)
    80002006:	e062                	sd	s8,0(sp)
    80002008:	0880                	addi	s0,sp,80
    8000200a:	8792                	mv	a5,tp
  int id = r_tp();
    8000200c:	2781                	sext.w	a5,a5
  c->proc = 0;
    8000200e:	00779b13          	slli	s6,a5,0x7
    80002012:	0000e717          	auipc	a4,0xe
    80002016:	b1670713          	addi	a4,a4,-1258 # 8000fb28 <pid_lock>
    8000201a:	975a                	add	a4,a4,s6
    8000201c:	02073823          	sd	zero,48(a4)
        swtch(&c->context, &p->context);
    80002020:	0000e717          	auipc	a4,0xe
    80002024:	b4070713          	addi	a4,a4,-1216 # 8000fb60 <cpus+0x8>
    80002028:	9b3a                	add	s6,s6,a4
        p->state = RUNNING;
    8000202a:	4c11                	li	s8,4
        c->proc = p;
    8000202c:	079e                	slli	a5,a5,0x7
    8000202e:	0000ea17          	auipc	s4,0xe
    80002032:	afaa0a13          	addi	s4,s4,-1286 # 8000fb28 <pid_lock>
    80002036:	9a3e                	add	s4,s4,a5
        found = 1;
    80002038:	4b85                	li	s7,1
    8000203a:	a091                	j	8000207e <scheduler+0x8c>
      release(&p->lock);
    8000203c:	8526                	mv	a0,s1
    8000203e:	c7ffe0ef          	jal	80000cbc <release>
    for(p = proc; p < &proc[NPROC]; p++) {
    80002042:	94ca                	add	s1,s1,s2
    80002044:	001f4797          	auipc	a5,0x1f4
    80002048:	f1478793          	addi	a5,a5,-236 # 801f5f58 <tickslock>
    8000204c:	02f48563          	beq	s1,a5,80002076 <scheduler+0x84>
      acquire(&p->lock);
    80002050:	8526                	mv	a0,s1
    80002052:	bd7fe0ef          	jal	80000c28 <acquire>
      if(p->state == RUNNABLE) {
    80002056:	4c9c                	lw	a5,24(s1)
    80002058:	ff3792e3          	bne	a5,s3,8000203c <scheduler+0x4a>
        p->state = RUNNING;
    8000205c:	0184ac23          	sw	s8,24(s1)
        c->proc = p;
    80002060:	029a3823          	sd	s1,48(s4)
        swtch(&c->context, &p->context);
    80002064:	06048593          	addi	a1,s1,96
    80002068:	855a                	mv	a0,s6
    8000206a:	5da000ef          	jal	80002644 <swtch>
        c->proc = 0;
    8000206e:	020a3823          	sd	zero,48(s4)
        found = 1;
    80002072:	8ade                	mv	s5,s7
    80002074:	b7e1                	j	8000203c <scheduler+0x4a>
    if(found == 0) {
    80002076:	000a9463          	bnez	s5,8000207e <scheduler+0x8c>
      asm volatile("wfi");
    8000207a:	10500073          	wfi
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    8000207e:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80002082:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80002086:	10079073          	csrw	sstatus,a5
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    8000208a:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    8000208e:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80002090:	10079073          	csrw	sstatus,a5
    int found = 0;
    80002094:	4a81                	li	s5,0
    for(p = proc; p < &proc[NPROC]; p++) {
    80002096:	0000e497          	auipc	s1,0xe
    8000209a:	ec248493          	addi	s1,s1,-318 # 8000ff58 <proc>
      if(p->state == RUNNABLE) {
    8000209e:	498d                	li	s3,3
    for(p = proc; p < &proc[NPROC]; p++) {
    800020a0:	6921                	lui	s2,0x8
    800020a2:	98090913          	addi	s2,s2,-1664 # 7980 <_entry-0x7fff8680>
    800020a6:	b76d                	j	80002050 <scheduler+0x5e>

00000000800020a8 <sched>:
{
    800020a8:	7179                	addi	sp,sp,-48
    800020aa:	f406                	sd	ra,40(sp)
    800020ac:	f022                	sd	s0,32(sp)
    800020ae:	ec26                	sd	s1,24(sp)
    800020b0:	e84a                	sd	s2,16(sp)
    800020b2:	e44e                	sd	s3,8(sp)
    800020b4:	1800                	addi	s0,sp,48
  struct proc *p = myproc();
    800020b6:	abfff0ef          	jal	80001b74 <myproc>
    800020ba:	84aa                	mv	s1,a0
  if(!holding(&p->lock))
    800020bc:	afdfe0ef          	jal	80000bb8 <holding>
    800020c0:	c935                	beqz	a0,80002134 <sched+0x8c>
  asm volatile("mv %0, tp" : "=r" (x) );
    800020c2:	8792                	mv	a5,tp
  if(mycpu()->noff != 1)
    800020c4:	2781                	sext.w	a5,a5
    800020c6:	079e                	slli	a5,a5,0x7
    800020c8:	0000e717          	auipc	a4,0xe
    800020cc:	a6070713          	addi	a4,a4,-1440 # 8000fb28 <pid_lock>
    800020d0:	97ba                	add	a5,a5,a4
    800020d2:	0a87a703          	lw	a4,168(a5)
    800020d6:	4785                	li	a5,1
    800020d8:	06f71463          	bne	a4,a5,80002140 <sched+0x98>
  if(p->state == RUNNING)
    800020dc:	4c98                	lw	a4,24(s1)
    800020de:	4791                	li	a5,4
    800020e0:	06f70663          	beq	a4,a5,8000214c <sched+0xa4>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800020e4:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    800020e8:	8b89                	andi	a5,a5,2
  if(intr_get())
    800020ea:	e7bd                	bnez	a5,80002158 <sched+0xb0>
  asm volatile("mv %0, tp" : "=r" (x) );
    800020ec:	8792                	mv	a5,tp
  intena = mycpu()->intena;
    800020ee:	0000e917          	auipc	s2,0xe
    800020f2:	a3a90913          	addi	s2,s2,-1478 # 8000fb28 <pid_lock>
    800020f6:	2781                	sext.w	a5,a5
    800020f8:	079e                	slli	a5,a5,0x7
    800020fa:	97ca                	add	a5,a5,s2
    800020fc:	0ac7a983          	lw	s3,172(a5)
    80002100:	8792                	mv	a5,tp
  swtch(&p->context, &mycpu()->context);
    80002102:	2781                	sext.w	a5,a5
    80002104:	079e                	slli	a5,a5,0x7
    80002106:	07a1                	addi	a5,a5,8
    80002108:	0000e597          	auipc	a1,0xe
    8000210c:	a5058593          	addi	a1,a1,-1456 # 8000fb58 <cpus>
    80002110:	95be                	add	a1,a1,a5
    80002112:	06048513          	addi	a0,s1,96
    80002116:	52e000ef          	jal	80002644 <swtch>
    8000211a:	8792                	mv	a5,tp
  mycpu()->intena = intena;
    8000211c:	2781                	sext.w	a5,a5
    8000211e:	079e                	slli	a5,a5,0x7
    80002120:	993e                	add	s2,s2,a5
    80002122:	0b392623          	sw	s3,172(s2)
}
    80002126:	70a2                	ld	ra,40(sp)
    80002128:	7402                	ld	s0,32(sp)
    8000212a:	64e2                	ld	s1,24(sp)
    8000212c:	6942                	ld	s2,16(sp)
    8000212e:	69a2                	ld	s3,8(sp)
    80002130:	6145                	addi	sp,sp,48
    80002132:	8082                	ret
    panic("sched p->lock");
    80002134:	00005517          	auipc	a0,0x5
    80002138:	1f450513          	addi	a0,a0,500 # 80007328 <etext+0x328>
    8000213c:	ee8fe0ef          	jal	80000824 <panic>
    panic("sched locks");
    80002140:	00005517          	auipc	a0,0x5
    80002144:	1f850513          	addi	a0,a0,504 # 80007338 <etext+0x338>
    80002148:	edcfe0ef          	jal	80000824 <panic>
    panic("sched RUNNING");
    8000214c:	00005517          	auipc	a0,0x5
    80002150:	1fc50513          	addi	a0,a0,508 # 80007348 <etext+0x348>
    80002154:	ed0fe0ef          	jal	80000824 <panic>
    panic("sched interruptible");
    80002158:	00005517          	auipc	a0,0x5
    8000215c:	20050513          	addi	a0,a0,512 # 80007358 <etext+0x358>
    80002160:	ec4fe0ef          	jal	80000824 <panic>

0000000080002164 <yield>:
{
    80002164:	1101                	addi	sp,sp,-32
    80002166:	ec06                	sd	ra,24(sp)
    80002168:	e822                	sd	s0,16(sp)
    8000216a:	e426                	sd	s1,8(sp)
    8000216c:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    8000216e:	a07ff0ef          	jal	80001b74 <myproc>
    80002172:	84aa                	mv	s1,a0
  acquire(&p->lock);
    80002174:	ab5fe0ef          	jal	80000c28 <acquire>
  p->state = RUNNABLE;
    80002178:	478d                	li	a5,3
    8000217a:	cc9c                	sw	a5,24(s1)
  sched();
    8000217c:	f2dff0ef          	jal	800020a8 <sched>
  release(&p->lock);
    80002180:	8526                	mv	a0,s1
    80002182:	b3bfe0ef          	jal	80000cbc <release>
}
    80002186:	60e2                	ld	ra,24(sp)
    80002188:	6442                	ld	s0,16(sp)
    8000218a:	64a2                	ld	s1,8(sp)
    8000218c:	6105                	addi	sp,sp,32
    8000218e:	8082                	ret

0000000080002190 <sleep>:

// Sleep on channel chan, releasing condition lock lk.
// Re-acquires lk when awakened.
void
sleep(void *chan, struct spinlock *lk)
{
    80002190:	7179                	addi	sp,sp,-48
    80002192:	f406                	sd	ra,40(sp)
    80002194:	f022                	sd	s0,32(sp)
    80002196:	ec26                	sd	s1,24(sp)
    80002198:	e84a                	sd	s2,16(sp)
    8000219a:	e44e                	sd	s3,8(sp)
    8000219c:	1800                	addi	s0,sp,48
    8000219e:	89aa                	mv	s3,a0
    800021a0:	892e                	mv	s2,a1
  struct proc *p = myproc();
    800021a2:	9d3ff0ef          	jal	80001b74 <myproc>
    800021a6:	84aa                	mv	s1,a0
  // Once we hold p->lock, we can be
  // guaranteed that we won't miss any wakeup
  // (wakeup locks p->lock),
  // so it's okay to release lk.

  acquire(&p->lock);  //DOC: sleeplock1
    800021a8:	a81fe0ef          	jal	80000c28 <acquire>
  release(lk);
    800021ac:	854a                	mv	a0,s2
    800021ae:	b0ffe0ef          	jal	80000cbc <release>

  // Go to sleep.
  p->chan = chan;
    800021b2:	0334b023          	sd	s3,32(s1)
  p->state = SLEEPING;
    800021b6:	4789                	li	a5,2
    800021b8:	cc9c                	sw	a5,24(s1)

  sched();
    800021ba:	eefff0ef          	jal	800020a8 <sched>

  // Tidy up.
  p->chan = 0;
    800021be:	0204b023          	sd	zero,32(s1)

  // Reacquire original lock.
  release(&p->lock);
    800021c2:	8526                	mv	a0,s1
    800021c4:	af9fe0ef          	jal	80000cbc <release>
  acquire(lk);
    800021c8:	854a                	mv	a0,s2
    800021ca:	a5ffe0ef          	jal	80000c28 <acquire>
}
    800021ce:	70a2                	ld	ra,40(sp)
    800021d0:	7402                	ld	s0,32(sp)
    800021d2:	64e2                	ld	s1,24(sp)
    800021d4:	6942                	ld	s2,16(sp)
    800021d6:	69a2                	ld	s3,8(sp)
    800021d8:	6145                	addi	sp,sp,48
    800021da:	8082                	ret

00000000800021dc <wakeup>:

// Wake up all processes sleeping on channel chan.
// Caller should hold the condition lock.
void
wakeup(void *chan)
{
    800021dc:	7139                	addi	sp,sp,-64
    800021de:	fc06                	sd	ra,56(sp)
    800021e0:	f822                	sd	s0,48(sp)
    800021e2:	f426                	sd	s1,40(sp)
    800021e4:	f04a                	sd	s2,32(sp)
    800021e6:	ec4e                	sd	s3,24(sp)
    800021e8:	e852                	sd	s4,16(sp)
    800021ea:	e456                	sd	s5,8(sp)
    800021ec:	e05a                	sd	s6,0(sp)
    800021ee:	0080                	addi	s0,sp,64
    800021f0:	8aaa                	mv	s5,a0
  struct proc *p;

  for(p = proc; p < &proc[NPROC]; p++) {
    800021f2:	0000e497          	auipc	s1,0xe
    800021f6:	d6648493          	addi	s1,s1,-666 # 8000ff58 <proc>
    if(p != myproc()){
      acquire(&p->lock);
      if(p->state == SLEEPING && p->chan == chan) {
    800021fa:	4a09                	li	s4,2
        p->state = RUNNABLE;
    800021fc:	4b0d                	li	s6,3
  for(p = proc; p < &proc[NPROC]; p++) {
    800021fe:	6921                	lui	s2,0x8
    80002200:	98090913          	addi	s2,s2,-1664 # 7980 <_entry-0x7fff8680>
    80002204:	001f4997          	auipc	s3,0x1f4
    80002208:	d5498993          	addi	s3,s3,-684 # 801f5f58 <tickslock>
    8000220c:	a039                	j	8000221a <wakeup+0x3e>
      }
      release(&p->lock);
    8000220e:	8526                	mv	a0,s1
    80002210:	aadfe0ef          	jal	80000cbc <release>
  for(p = proc; p < &proc[NPROC]; p++) {
    80002214:	94ca                	add	s1,s1,s2
    80002216:	03348263          	beq	s1,s3,8000223a <wakeup+0x5e>
    if(p != myproc()){
    8000221a:	95bff0ef          	jal	80001b74 <myproc>
    8000221e:	fe950be3          	beq	a0,s1,80002214 <wakeup+0x38>
      acquire(&p->lock);
    80002222:	8526                	mv	a0,s1
    80002224:	a05fe0ef          	jal	80000c28 <acquire>
      if(p->state == SLEEPING && p->chan == chan) {
    80002228:	4c9c                	lw	a5,24(s1)
    8000222a:	ff4792e3          	bne	a5,s4,8000220e <wakeup+0x32>
    8000222e:	709c                	ld	a5,32(s1)
    80002230:	fd579fe3          	bne	a5,s5,8000220e <wakeup+0x32>
        p->state = RUNNABLE;
    80002234:	0164ac23          	sw	s6,24(s1)
    80002238:	bfd9                	j	8000220e <wakeup+0x32>
    }
  }
}
    8000223a:	70e2                	ld	ra,56(sp)
    8000223c:	7442                	ld	s0,48(sp)
    8000223e:	74a2                	ld	s1,40(sp)
    80002240:	7902                	ld	s2,32(sp)
    80002242:	69e2                	ld	s3,24(sp)
    80002244:	6a42                	ld	s4,16(sp)
    80002246:	6aa2                	ld	s5,8(sp)
    80002248:	6b02                	ld	s6,0(sp)
    8000224a:	6121                	addi	sp,sp,64
    8000224c:	8082                	ret

000000008000224e <reparent>:
{
    8000224e:	7139                	addi	sp,sp,-64
    80002250:	fc06                	sd	ra,56(sp)
    80002252:	f822                	sd	s0,48(sp)
    80002254:	f426                	sd	s1,40(sp)
    80002256:	f04a                	sd	s2,32(sp)
    80002258:	ec4e                	sd	s3,24(sp)
    8000225a:	e852                	sd	s4,16(sp)
    8000225c:	e456                	sd	s5,8(sp)
    8000225e:	0080                	addi	s0,sp,64
    80002260:	89aa                	mv	s3,a0
  for(pp = proc; pp < &proc[NPROC]; pp++){
    80002262:	0000e497          	auipc	s1,0xe
    80002266:	cf648493          	addi	s1,s1,-778 # 8000ff58 <proc>
      pp->parent = initproc;
    8000226a:	00005a97          	auipc	s5,0x5
    8000226e:	7b6a8a93          	addi	s5,s5,1974 # 80007a20 <initproc>
  for(pp = proc; pp < &proc[NPROC]; pp++){
    80002272:	6921                	lui	s2,0x8
    80002274:	98090913          	addi	s2,s2,-1664 # 7980 <_entry-0x7fff8680>
    80002278:	001f4a17          	auipc	s4,0x1f4
    8000227c:	ce0a0a13          	addi	s4,s4,-800 # 801f5f58 <tickslock>
    80002280:	a021                	j	80002288 <reparent+0x3a>
    80002282:	94ca                	add	s1,s1,s2
    80002284:	01448b63          	beq	s1,s4,8000229a <reparent+0x4c>
    if(pp->parent == p){
    80002288:	7c9c                	ld	a5,56(s1)
    8000228a:	ff379ce3          	bne	a5,s3,80002282 <reparent+0x34>
      pp->parent = initproc;
    8000228e:	000ab503          	ld	a0,0(s5)
    80002292:	fc88                	sd	a0,56(s1)
      wakeup(initproc);
    80002294:	f49ff0ef          	jal	800021dc <wakeup>
    80002298:	b7ed                	j	80002282 <reparent+0x34>
}
    8000229a:	70e2                	ld	ra,56(sp)
    8000229c:	7442                	ld	s0,48(sp)
    8000229e:	74a2                	ld	s1,40(sp)
    800022a0:	7902                	ld	s2,32(sp)
    800022a2:	69e2                	ld	s3,24(sp)
    800022a4:	6a42                	ld	s4,16(sp)
    800022a6:	6aa2                	ld	s5,8(sp)
    800022a8:	6121                	addi	sp,sp,64
    800022aa:	8082                	ret

00000000800022ac <kexit>:
{
    800022ac:	7179                	addi	sp,sp,-48
    800022ae:	f406                	sd	ra,40(sp)
    800022b0:	f022                	sd	s0,32(sp)
    800022b2:	ec26                	sd	s1,24(sp)
    800022b4:	e84a                	sd	s2,16(sp)
    800022b6:	e44e                	sd	s3,8(sp)
    800022b8:	e052                	sd	s4,0(sp)
    800022ba:	1800                	addi	s0,sp,48
    800022bc:	8a2a                	mv	s4,a0
  struct proc *p = myproc();
    800022be:	8b7ff0ef          	jal	80001b74 <myproc>
    800022c2:	89aa                	mv	s3,a0
  if(p == initproc)
    800022c4:	00005797          	auipc	a5,0x5
    800022c8:	75c7b783          	ld	a5,1884(a5) # 80007a20 <initproc>
    800022cc:	0d050493          	addi	s1,a0,208
    800022d0:	15050913          	addi	s2,a0,336
    800022d4:	00a79b63          	bne	a5,a0,800022ea <kexit+0x3e>
    panic("init exiting");
    800022d8:	00005517          	auipc	a0,0x5
    800022dc:	09850513          	addi	a0,a0,152 # 80007370 <etext+0x370>
    800022e0:	d44fe0ef          	jal	80000824 <panic>
  for(int fd = 0; fd < NOFILE; fd++){
    800022e4:	04a1                	addi	s1,s1,8
    800022e6:	01248963          	beq	s1,s2,800022f8 <kexit+0x4c>
    if(p->ofile[fd]){
    800022ea:	6088                	ld	a0,0(s1)
    800022ec:	dd65                	beqz	a0,800022e4 <kexit+0x38>
      fileclose(f);
    800022ee:	7c5010ef          	jal	800042b2 <fileclose>
      p->ofile[fd] = 0;
    800022f2:	0004b023          	sd	zero,0(s1)
    800022f6:	b7fd                	j	800022e4 <kexit+0x38>
  begin_op();
    800022f8:	397010ef          	jal	80003e8e <begin_op>
  iput(p->cwd);
    800022fc:	1509b503          	ld	a0,336(s3)
    80002300:	304010ef          	jal	80003604 <iput>
  end_op();
    80002304:	3fb010ef          	jal	80003efe <end_op>
  p->cwd = 0;
    80002308:	1409b823          	sd	zero,336(s3)
  acquire(&wait_lock);
    8000230c:	0000e517          	auipc	a0,0xe
    80002310:	83450513          	addi	a0,a0,-1996 # 8000fb40 <wait_lock>
    80002314:	915fe0ef          	jal	80000c28 <acquire>
  reparent(p);
    80002318:	854e                	mv	a0,s3
    8000231a:	f35ff0ef          	jal	8000224e <reparent>
  wakeup(p->parent);
    8000231e:	0389b503          	ld	a0,56(s3)
    80002322:	ebbff0ef          	jal	800021dc <wakeup>
  acquire(&p->lock);
    80002326:	854e                	mv	a0,s3
    80002328:	901fe0ef          	jal	80000c28 <acquire>
  p->xstate = status;
    8000232c:	0349a623          	sw	s4,44(s3)
  p->state = ZOMBIE;
    80002330:	4795                	li	a5,5
    80002332:	00f9ac23          	sw	a5,24(s3)
  release(&wait_lock);
    80002336:	0000e517          	auipc	a0,0xe
    8000233a:	80a50513          	addi	a0,a0,-2038 # 8000fb40 <wait_lock>
    8000233e:	97ffe0ef          	jal	80000cbc <release>
  sched();
    80002342:	d67ff0ef          	jal	800020a8 <sched>
  panic("zombie exit");
    80002346:	00005517          	auipc	a0,0x5
    8000234a:	03a50513          	addi	a0,a0,58 # 80007380 <etext+0x380>
    8000234e:	cd6fe0ef          	jal	80000824 <panic>

0000000080002352 <kkill>:
// Kill the process with the given pid.
// The victim won't exit until it tries to return
// to user space (see usertrap() in trap.c).
int
kkill(int pid)
{
    80002352:	7179                	addi	sp,sp,-48
    80002354:	f406                	sd	ra,40(sp)
    80002356:	f022                	sd	s0,32(sp)
    80002358:	ec26                	sd	s1,24(sp)
    8000235a:	e84a                	sd	s2,16(sp)
    8000235c:	e44e                	sd	s3,8(sp)
    8000235e:	e052                	sd	s4,0(sp)
    80002360:	1800                	addi	s0,sp,48
    80002362:	892a                	mv	s2,a0
  struct proc *p;

  for(p = proc; p < &proc[NPROC]; p++){
    80002364:	0000e497          	auipc	s1,0xe
    80002368:	bf448493          	addi	s1,s1,-1036 # 8000ff58 <proc>
    8000236c:	69a1                	lui	s3,0x8
    8000236e:	98098993          	addi	s3,s3,-1664 # 7980 <_entry-0x7fff8680>
    80002372:	001f4a17          	auipc	s4,0x1f4
    80002376:	be6a0a13          	addi	s4,s4,-1050 # 801f5f58 <tickslock>
    acquire(&p->lock);
    8000237a:	8526                	mv	a0,s1
    8000237c:	8adfe0ef          	jal	80000c28 <acquire>
    if(p->pid == pid){
    80002380:	589c                	lw	a5,48(s1)
    80002382:	01278a63          	beq	a5,s2,80002396 <kkill+0x44>
        p->state = RUNNABLE;
      }
      release(&p->lock);
      return 0;
    }
    release(&p->lock);
    80002386:	8526                	mv	a0,s1
    80002388:	935fe0ef          	jal	80000cbc <release>
  for(p = proc; p < &proc[NPROC]; p++){
    8000238c:	94ce                	add	s1,s1,s3
    8000238e:	ff4496e3          	bne	s1,s4,8000237a <kkill+0x28>
  }
  return -1;
    80002392:	557d                	li	a0,-1
    80002394:	a819                	j	800023aa <kkill+0x58>
      p->killed = 1;
    80002396:	4785                	li	a5,1
    80002398:	d49c                	sw	a5,40(s1)
      if(p->state == SLEEPING){
    8000239a:	4c98                	lw	a4,24(s1)
    8000239c:	4789                	li	a5,2
    8000239e:	00f70e63          	beq	a4,a5,800023ba <kkill+0x68>
      release(&p->lock);
    800023a2:	8526                	mv	a0,s1
    800023a4:	919fe0ef          	jal	80000cbc <release>
      return 0;
    800023a8:	4501                	li	a0,0
}
    800023aa:	70a2                	ld	ra,40(sp)
    800023ac:	7402                	ld	s0,32(sp)
    800023ae:	64e2                	ld	s1,24(sp)
    800023b0:	6942                	ld	s2,16(sp)
    800023b2:	69a2                	ld	s3,8(sp)
    800023b4:	6a02                	ld	s4,0(sp)
    800023b6:	6145                	addi	sp,sp,48
    800023b8:	8082                	ret
        p->state = RUNNABLE;
    800023ba:	478d                	li	a5,3
    800023bc:	cc9c                	sw	a5,24(s1)
    800023be:	b7d5                	j	800023a2 <kkill+0x50>

00000000800023c0 <setkilled>:

void
setkilled(struct proc *p)
{
    800023c0:	1101                	addi	sp,sp,-32
    800023c2:	ec06                	sd	ra,24(sp)
    800023c4:	e822                	sd	s0,16(sp)
    800023c6:	e426                	sd	s1,8(sp)
    800023c8:	1000                	addi	s0,sp,32
    800023ca:	84aa                	mv	s1,a0
  acquire(&p->lock);
    800023cc:	85dfe0ef          	jal	80000c28 <acquire>
  p->killed = 1;
    800023d0:	4785                	li	a5,1
    800023d2:	d49c                	sw	a5,40(s1)
  release(&p->lock);
    800023d4:	8526                	mv	a0,s1
    800023d6:	8e7fe0ef          	jal	80000cbc <release>
}
    800023da:	60e2                	ld	ra,24(sp)
    800023dc:	6442                	ld	s0,16(sp)
    800023de:	64a2                	ld	s1,8(sp)
    800023e0:	6105                	addi	sp,sp,32
    800023e2:	8082                	ret

00000000800023e4 <killed>:

int
killed(struct proc *p)
{
    800023e4:	1101                	addi	sp,sp,-32
    800023e6:	ec06                	sd	ra,24(sp)
    800023e8:	e822                	sd	s0,16(sp)
    800023ea:	e426                	sd	s1,8(sp)
    800023ec:	e04a                	sd	s2,0(sp)
    800023ee:	1000                	addi	s0,sp,32
    800023f0:	84aa                	mv	s1,a0
  int k;
  
  acquire(&p->lock);
    800023f2:	837fe0ef          	jal	80000c28 <acquire>
  k = p->killed;
    800023f6:	549c                	lw	a5,40(s1)
    800023f8:	893e                	mv	s2,a5
  release(&p->lock);
    800023fa:	8526                	mv	a0,s1
    800023fc:	8c1fe0ef          	jal	80000cbc <release>
  return k;
}
    80002400:	854a                	mv	a0,s2
    80002402:	60e2                	ld	ra,24(sp)
    80002404:	6442                	ld	s0,16(sp)
    80002406:	64a2                	ld	s1,8(sp)
    80002408:	6902                	ld	s2,0(sp)
    8000240a:	6105                	addi	sp,sp,32
    8000240c:	8082                	ret

000000008000240e <kwait>:
{
    8000240e:	715d                	addi	sp,sp,-80
    80002410:	e486                	sd	ra,72(sp)
    80002412:	e0a2                	sd	s0,64(sp)
    80002414:	fc26                	sd	s1,56(sp)
    80002416:	f84a                	sd	s2,48(sp)
    80002418:	f44e                	sd	s3,40(sp)
    8000241a:	f052                	sd	s4,32(sp)
    8000241c:	ec56                	sd	s5,24(sp)
    8000241e:	e85a                	sd	s6,16(sp)
    80002420:	e45e                	sd	s7,8(sp)
    80002422:	0880                	addi	s0,sp,80
    80002424:	8baa                	mv	s7,a0
  struct proc *p = myproc();
    80002426:	f4eff0ef          	jal	80001b74 <myproc>
    8000242a:	892a                	mv	s2,a0
  acquire(&wait_lock);
    8000242c:	0000d517          	auipc	a0,0xd
    80002430:	71450513          	addi	a0,a0,1812 # 8000fb40 <wait_lock>
    80002434:	ff4fe0ef          	jal	80000c28 <acquire>
        if(pp->state == ZOMBIE){
    80002438:	4a95                	li	s5,5
        havekids = 1;
    8000243a:	4b05                	li	s6,1
    for(pp = proc; pp < &proc[NPROC]; pp++){
    8000243c:	69a1                	lui	s3,0x8
    8000243e:	98098993          	addi	s3,s3,-1664 # 7980 <_entry-0x7fff8680>
    80002442:	001f4a17          	auipc	s4,0x1f4
    80002446:	b16a0a13          	addi	s4,s4,-1258 # 801f5f58 <tickslock>
    8000244a:	a879                	j	800024e8 <kwait+0xda>
          pid = pp->pid;
    8000244c:	0304a983          	lw	s3,48(s1)
          if(addr != 0 && copyout(p->pagetable, addr, (char *)&pp->xstate,
    80002450:	000b8c63          	beqz	s7,80002468 <kwait+0x5a>
    80002454:	4691                	li	a3,4
    80002456:	02c48613          	addi	a2,s1,44
    8000245a:	85de                	mv	a1,s7
    8000245c:	05093503          	ld	a0,80(s2)
    80002460:	9f4ff0ef          	jal	80001654 <copyout>
    80002464:	02054a63          	bltz	a0,80002498 <kwait+0x8a>
          freeproc(pp);
    80002468:	8526                	mv	a0,s1
    8000246a:	8dfff0ef          	jal	80001d48 <freeproc>
          release(&pp->lock);
    8000246e:	8526                	mv	a0,s1
    80002470:	84dfe0ef          	jal	80000cbc <release>
          release(&wait_lock);
    80002474:	0000d517          	auipc	a0,0xd
    80002478:	6cc50513          	addi	a0,a0,1740 # 8000fb40 <wait_lock>
    8000247c:	841fe0ef          	jal	80000cbc <release>
}
    80002480:	854e                	mv	a0,s3
    80002482:	60a6                	ld	ra,72(sp)
    80002484:	6406                	ld	s0,64(sp)
    80002486:	74e2                	ld	s1,56(sp)
    80002488:	7942                	ld	s2,48(sp)
    8000248a:	79a2                	ld	s3,40(sp)
    8000248c:	7a02                	ld	s4,32(sp)
    8000248e:	6ae2                	ld	s5,24(sp)
    80002490:	6b42                	ld	s6,16(sp)
    80002492:	6ba2                	ld	s7,8(sp)
    80002494:	6161                	addi	sp,sp,80
    80002496:	8082                	ret
            release(&pp->lock);
    80002498:	8526                	mv	a0,s1
    8000249a:	823fe0ef          	jal	80000cbc <release>
            release(&wait_lock);
    8000249e:	0000d517          	auipc	a0,0xd
    800024a2:	6a250513          	addi	a0,a0,1698 # 8000fb40 <wait_lock>
    800024a6:	817fe0ef          	jal	80000cbc <release>
            return -1;
    800024aa:	59fd                	li	s3,-1
    800024ac:	bfd1                	j	80002480 <kwait+0x72>
    for(pp = proc; pp < &proc[NPROC]; pp++){
    800024ae:	94ce                	add	s1,s1,s3
    800024b0:	03448063          	beq	s1,s4,800024d0 <kwait+0xc2>
      if(pp->parent == p){
    800024b4:	7c9c                	ld	a5,56(s1)
    800024b6:	ff279ce3          	bne	a5,s2,800024ae <kwait+0xa0>
        acquire(&pp->lock);
    800024ba:	8526                	mv	a0,s1
    800024bc:	f6cfe0ef          	jal	80000c28 <acquire>
        if(pp->state == ZOMBIE){
    800024c0:	4c9c                	lw	a5,24(s1)
    800024c2:	f95785e3          	beq	a5,s5,8000244c <kwait+0x3e>
        release(&pp->lock);
    800024c6:	8526                	mv	a0,s1
    800024c8:	ff4fe0ef          	jal	80000cbc <release>
        havekids = 1;
    800024cc:	875a                	mv	a4,s6
    800024ce:	b7c5                	j	800024ae <kwait+0xa0>
    if(!havekids || killed(p)){
    800024d0:	c315                	beqz	a4,800024f4 <kwait+0xe6>
    800024d2:	854a                	mv	a0,s2
    800024d4:	f11ff0ef          	jal	800023e4 <killed>
    800024d8:	ed11                	bnez	a0,800024f4 <kwait+0xe6>
    sleep(p, &wait_lock);  //DOC: wait-sleep
    800024da:	0000d597          	auipc	a1,0xd
    800024de:	66658593          	addi	a1,a1,1638 # 8000fb40 <wait_lock>
    800024e2:	854a                	mv	a0,s2
    800024e4:	cadff0ef          	jal	80002190 <sleep>
    havekids = 0;
    800024e8:	4701                	li	a4,0
    for(pp = proc; pp < &proc[NPROC]; pp++){
    800024ea:	0000e497          	auipc	s1,0xe
    800024ee:	a6e48493          	addi	s1,s1,-1426 # 8000ff58 <proc>
    800024f2:	b7c9                	j	800024b4 <kwait+0xa6>
      release(&wait_lock);
    800024f4:	0000d517          	auipc	a0,0xd
    800024f8:	64c50513          	addi	a0,a0,1612 # 8000fb40 <wait_lock>
    800024fc:	fc0fe0ef          	jal	80000cbc <release>
      return -1;
    80002500:	59fd                	li	s3,-1
    80002502:	bfbd                	j	80002480 <kwait+0x72>

0000000080002504 <either_copyout>:
// Copy to either a user address, or kernel address,
// depending on usr_dst.
// Returns 0 on success, -1 on error.
int
either_copyout(int user_dst, uint64 dst, void *src, uint64 len)
{
    80002504:	7179                	addi	sp,sp,-48
    80002506:	f406                	sd	ra,40(sp)
    80002508:	f022                	sd	s0,32(sp)
    8000250a:	ec26                	sd	s1,24(sp)
    8000250c:	e84a                	sd	s2,16(sp)
    8000250e:	e44e                	sd	s3,8(sp)
    80002510:	e052                	sd	s4,0(sp)
    80002512:	1800                	addi	s0,sp,48
    80002514:	84aa                	mv	s1,a0
    80002516:	8a2e                	mv	s4,a1
    80002518:	89b2                	mv	s3,a2
    8000251a:	8936                	mv	s2,a3
  struct proc *p = myproc();
    8000251c:	e58ff0ef          	jal	80001b74 <myproc>
  if(user_dst){
    80002520:	cc99                	beqz	s1,8000253e <either_copyout+0x3a>
    return copyout(p->pagetable, dst, src, len);
    80002522:	86ca                	mv	a3,s2
    80002524:	864e                	mv	a2,s3
    80002526:	85d2                	mv	a1,s4
    80002528:	6928                	ld	a0,80(a0)
    8000252a:	92aff0ef          	jal	80001654 <copyout>
  } else {
    memmove((char *)dst, src, len);
    return 0;
  }
}
    8000252e:	70a2                	ld	ra,40(sp)
    80002530:	7402                	ld	s0,32(sp)
    80002532:	64e2                	ld	s1,24(sp)
    80002534:	6942                	ld	s2,16(sp)
    80002536:	69a2                	ld	s3,8(sp)
    80002538:	6a02                	ld	s4,0(sp)
    8000253a:	6145                	addi	sp,sp,48
    8000253c:	8082                	ret
    memmove((char *)dst, src, len);
    8000253e:	0009061b          	sext.w	a2,s2
    80002542:	85ce                	mv	a1,s3
    80002544:	8552                	mv	a0,s4
    80002546:	813fe0ef          	jal	80000d58 <memmove>
    return 0;
    8000254a:	8526                	mv	a0,s1
    8000254c:	b7cd                	j	8000252e <either_copyout+0x2a>

000000008000254e <either_copyin>:
// Copy from either a user address, or kernel address,
// depending on usr_src.
// Returns 0 on success, -1 on error.
int
either_copyin(void *dst, int user_src, uint64 src, uint64 len)
{
    8000254e:	7179                	addi	sp,sp,-48
    80002550:	f406                	sd	ra,40(sp)
    80002552:	f022                	sd	s0,32(sp)
    80002554:	ec26                	sd	s1,24(sp)
    80002556:	e84a                	sd	s2,16(sp)
    80002558:	e44e                	sd	s3,8(sp)
    8000255a:	e052                	sd	s4,0(sp)
    8000255c:	1800                	addi	s0,sp,48
    8000255e:	8a2a                	mv	s4,a0
    80002560:	84ae                	mv	s1,a1
    80002562:	89b2                	mv	s3,a2
    80002564:	8936                	mv	s2,a3
  struct proc *p = myproc();
    80002566:	e0eff0ef          	jal	80001b74 <myproc>
  if(user_src){
    8000256a:	cc99                	beqz	s1,80002588 <either_copyin+0x3a>
    return copyin(p->pagetable, dst, src, len);
    8000256c:	86ca                	mv	a3,s2
    8000256e:	864e                	mv	a2,s3
    80002570:	85d2                	mv	a1,s4
    80002572:	6928                	ld	a0,80(a0)
    80002574:	99eff0ef          	jal	80001712 <copyin>
  } else {
    memmove(dst, (char*)src, len);
    return 0;
  }
}
    80002578:	70a2                	ld	ra,40(sp)
    8000257a:	7402                	ld	s0,32(sp)
    8000257c:	64e2                	ld	s1,24(sp)
    8000257e:	6942                	ld	s2,16(sp)
    80002580:	69a2                	ld	s3,8(sp)
    80002582:	6a02                	ld	s4,0(sp)
    80002584:	6145                	addi	sp,sp,48
    80002586:	8082                	ret
    memmove(dst, (char*)src, len);
    80002588:	0009061b          	sext.w	a2,s2
    8000258c:	85ce                	mv	a1,s3
    8000258e:	8552                	mv	a0,s4
    80002590:	fc8fe0ef          	jal	80000d58 <memmove>
    return 0;
    80002594:	8526                	mv	a0,s1
    80002596:	b7cd                	j	80002578 <either_copyin+0x2a>

0000000080002598 <procdump>:
// Print a process listing to console.  For debugging.
// Runs when user types ^P on console.
// No lock to avoid wedging a stuck machine further.
void
procdump(void)
{
    80002598:	715d                	addi	sp,sp,-80
    8000259a:	e486                	sd	ra,72(sp)
    8000259c:	e0a2                	sd	s0,64(sp)
    8000259e:	fc26                	sd	s1,56(sp)
    800025a0:	f84a                	sd	s2,48(sp)
    800025a2:	f44e                	sd	s3,40(sp)
    800025a4:	f052                	sd	s4,32(sp)
    800025a6:	ec56                	sd	s5,24(sp)
    800025a8:	e85a                	sd	s6,16(sp)
    800025aa:	e45e                	sd	s7,8(sp)
    800025ac:	e062                	sd	s8,0(sp)
    800025ae:	0880                	addi	s0,sp,80
  [ZOMBIE]    "zombie"
  };
  struct proc *p;
  char *state;

  printf("\n");
    800025b0:	00005517          	auipc	a0,0x5
    800025b4:	c6050513          	addi	a0,a0,-928 # 80007210 <etext+0x210>
    800025b8:	f43fd0ef          	jal	800004fa <printf>
  for(p = proc; p < &proc[NPROC]; p++){
    800025bc:	0000e497          	auipc	s1,0xe
    800025c0:	af448493          	addi	s1,s1,-1292 # 800100b0 <proc+0x158>
    800025c4:	001f4997          	auipc	s3,0x1f4
    800025c8:	aec98993          	addi	s3,s3,-1300 # 801f60b0 <bcache+0x140>
    if(p->state == UNUSED)
      continue;
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    800025cc:	4b95                	li	s7,5
      state = states[p->state];
    else
      state = "???";
    800025ce:	00005a17          	auipc	s4,0x5
    800025d2:	dc2a0a13          	addi	s4,s4,-574 # 80007390 <etext+0x390>
    printf("%d %s %s", p->pid, state, p->name);
    800025d6:	00005b17          	auipc	s6,0x5
    800025da:	dc2b0b13          	addi	s6,s6,-574 # 80007398 <etext+0x398>
    printf("\n");
    800025de:	00005a97          	auipc	s5,0x5
    800025e2:	c32a8a93          	addi	s5,s5,-974 # 80007210 <etext+0x210>
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    800025e6:	00005c17          	auipc	s8,0x5
    800025ea:	312c0c13          	addi	s8,s8,786 # 800078f8 <states.0>
  for(p = proc; p < &proc[NPROC]; p++){
    800025ee:	6921                	lui	s2,0x8
    800025f0:	98090913          	addi	s2,s2,-1664 # 7980 <_entry-0x7fff8680>
    800025f4:	a821                	j	8000260c <procdump+0x74>
    printf("%d %s %s", p->pid, state, p->name);
    800025f6:	ed86a583          	lw	a1,-296(a3)
    800025fa:	855a                	mv	a0,s6
    800025fc:	efffd0ef          	jal	800004fa <printf>
    printf("\n");
    80002600:	8556                	mv	a0,s5
    80002602:	ef9fd0ef          	jal	800004fa <printf>
  for(p = proc; p < &proc[NPROC]; p++){
    80002606:	94ca                	add	s1,s1,s2
    80002608:	03348263          	beq	s1,s3,8000262c <procdump+0x94>
    if(p->state == UNUSED)
    8000260c:	86a6                	mv	a3,s1
    8000260e:	ec04a783          	lw	a5,-320(s1)
    80002612:	dbf5                	beqz	a5,80002606 <procdump+0x6e>
      state = "???";
    80002614:	8652                	mv	a2,s4
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80002616:	fefbe0e3          	bltu	s7,a5,800025f6 <procdump+0x5e>
    8000261a:	02079713          	slli	a4,a5,0x20
    8000261e:	01d75793          	srli	a5,a4,0x1d
    80002622:	97e2                	add	a5,a5,s8
    80002624:	6390                	ld	a2,0(a5)
    80002626:	fa61                	bnez	a2,800025f6 <procdump+0x5e>
      state = "???";
    80002628:	8652                	mv	a2,s4
    8000262a:	b7f1                	j	800025f6 <procdump+0x5e>
  }
}
    8000262c:	60a6                	ld	ra,72(sp)
    8000262e:	6406                	ld	s0,64(sp)
    80002630:	74e2                	ld	s1,56(sp)
    80002632:	7942                	ld	s2,48(sp)
    80002634:	79a2                	ld	s3,40(sp)
    80002636:	7a02                	ld	s4,32(sp)
    80002638:	6ae2                	ld	s5,24(sp)
    8000263a:	6b42                	ld	s6,16(sp)
    8000263c:	6ba2                	ld	s7,8(sp)
    8000263e:	6c02                	ld	s8,0(sp)
    80002640:	6161                	addi	sp,sp,80
    80002642:	8082                	ret

0000000080002644 <swtch>:
# Save current registers in old. Load from new.	


.globl swtch
swtch:
        sd ra, 0(a0)
    80002644:	00153023          	sd	ra,0(a0)
        sd sp, 8(a0)
    80002648:	00253423          	sd	sp,8(a0)
        sd s0, 16(a0)
    8000264c:	e900                	sd	s0,16(a0)
        sd s1, 24(a0)
    8000264e:	ed04                	sd	s1,24(a0)
        sd s2, 32(a0)
    80002650:	03253023          	sd	s2,32(a0)
        sd s3, 40(a0)
    80002654:	03353423          	sd	s3,40(a0)
        sd s4, 48(a0)
    80002658:	03453823          	sd	s4,48(a0)
        sd s5, 56(a0)
    8000265c:	03553c23          	sd	s5,56(a0)
        sd s6, 64(a0)
    80002660:	05653023          	sd	s6,64(a0)
        sd s7, 72(a0)
    80002664:	05753423          	sd	s7,72(a0)
        sd s8, 80(a0)
    80002668:	05853823          	sd	s8,80(a0)
        sd s9, 88(a0)
    8000266c:	05953c23          	sd	s9,88(a0)
        sd s10, 96(a0)
    80002670:	07a53023          	sd	s10,96(a0)
        sd s11, 104(a0)
    80002674:	07b53423          	sd	s11,104(a0)

        ld ra, 0(a1)
    80002678:	0005b083          	ld	ra,0(a1)
        ld sp, 8(a1)
    8000267c:	0085b103          	ld	sp,8(a1)
        ld s0, 16(a1)
    80002680:	6980                	ld	s0,16(a1)
        ld s1, 24(a1)
    80002682:	6d84                	ld	s1,24(a1)
        ld s2, 32(a1)
    80002684:	0205b903          	ld	s2,32(a1)
        ld s3, 40(a1)
    80002688:	0285b983          	ld	s3,40(a1)
        ld s4, 48(a1)
    8000268c:	0305ba03          	ld	s4,48(a1)
        ld s5, 56(a1)
    80002690:	0385ba83          	ld	s5,56(a1)
        ld s6, 64(a1)
    80002694:	0405bb03          	ld	s6,64(a1)
        ld s7, 72(a1)
    80002698:	0485bb83          	ld	s7,72(a1)
        ld s8, 80(a1)
    8000269c:	0505bc03          	ld	s8,80(a1)
        ld s9, 88(a1)
    800026a0:	0585bc83          	ld	s9,88(a1)
        ld s10, 96(a1)
    800026a4:	0605bd03          	ld	s10,96(a1)
        ld s11, 104(a1)
    800026a8:	0685bd83          	ld	s11,104(a1)
        
        ret
    800026ac:	8082                	ret

00000000800026ae <trapinit>:

extern int devintr();

void
trapinit(void)
{
    800026ae:	1141                	addi	sp,sp,-16
    800026b0:	e406                	sd	ra,8(sp)
    800026b2:	e022                	sd	s0,0(sp)
    800026b4:	0800                	addi	s0,sp,16
  initlock(&tickslock, "time");
    800026b6:	00005597          	auipc	a1,0x5
    800026ba:	d2258593          	addi	a1,a1,-734 # 800073d8 <etext+0x3d8>
    800026be:	001f4517          	auipc	a0,0x1f4
    800026c2:	89a50513          	addi	a0,a0,-1894 # 801f5f58 <tickslock>
    800026c6:	cd8fe0ef          	jal	80000b9e <initlock>
}
    800026ca:	60a2                	ld	ra,8(sp)
    800026cc:	6402                	ld	s0,0(sp)
    800026ce:	0141                	addi	sp,sp,16
    800026d0:	8082                	ret

00000000800026d2 <trapinithart>:

// set up to take exceptions and traps while in the kernel.
void
trapinithart(void)
{
    800026d2:	1141                	addi	sp,sp,-16
    800026d4:	e406                	sd	ra,8(sp)
    800026d6:	e022                	sd	s0,0(sp)
    800026d8:	0800                	addi	s0,sp,16
  asm volatile("csrw stvec, %0" : : "r" (x));
    800026da:	00003797          	auipc	a5,0x3
    800026de:	04678793          	addi	a5,a5,70 # 80005720 <kernelvec>
    800026e2:	10579073          	csrw	stvec,a5
  w_stvec((uint64)kernelvec);
}
    800026e6:	60a2                	ld	ra,8(sp)
    800026e8:	6402                	ld	s0,0(sp)
    800026ea:	0141                	addi	sp,sp,16
    800026ec:	8082                	ret

00000000800026ee <prepare_return>:
//
// set up trapframe and control registers for a return to user space
//
void
prepare_return(void)
{
    800026ee:	1141                	addi	sp,sp,-16
    800026f0:	e406                	sd	ra,8(sp)
    800026f2:	e022                	sd	s0,0(sp)
    800026f4:	0800                	addi	s0,sp,16
  struct proc *p = myproc();
    800026f6:	c7eff0ef          	jal	80001b74 <myproc>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800026fa:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    800026fe:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80002700:	10079073          	csrw	sstatus,a5
  // kerneltrap() to usertrap(). because a trap from kernel
  // code to usertrap would be a disaster, turn off interrupts.
  intr_off();

  // send syscalls, interrupts, and exceptions to uservec in trampoline.S
  uint64 trampoline_uservec = TRAMPOLINE + (uservec - trampoline);
    80002704:	04000737          	lui	a4,0x4000
    80002708:	177d                	addi	a4,a4,-1 # 3ffffff <_entry-0x7c000001>
    8000270a:	0732                	slli	a4,a4,0xc
    8000270c:	00004797          	auipc	a5,0x4
    80002710:	8f478793          	addi	a5,a5,-1804 # 80006000 <_trampoline>
    80002714:	00004697          	auipc	a3,0x4
    80002718:	8ec68693          	addi	a3,a3,-1812 # 80006000 <_trampoline>
    8000271c:	8f95                	sub	a5,a5,a3
    8000271e:	97ba                	add	a5,a5,a4
  asm volatile("csrw stvec, %0" : : "r" (x));
    80002720:	10579073          	csrw	stvec,a5
  w_stvec(trampoline_uservec);

  // set up trapframe values that uservec will need when
  // the process next traps into the kernel.
  p->trapframe->kernel_satp = r_satp();         // kernel page table
    80002724:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, satp" : "=r" (x) );
    80002726:	18002773          	csrr	a4,satp
    8000272a:	e398                	sd	a4,0(a5)
  p->trapframe->kernel_sp = p->kstack + PGSIZE; // process's kernel stack
    8000272c:	6d38                	ld	a4,88(a0)
    8000272e:	613c                	ld	a5,64(a0)
    80002730:	6685                	lui	a3,0x1
    80002732:	97b6                	add	a5,a5,a3
    80002734:	e71c                	sd	a5,8(a4)
  p->trapframe->kernel_trap = (uint64)usertrap;
    80002736:	6d3c                	ld	a5,88(a0)
    80002738:	00000717          	auipc	a4,0x0
    8000273c:	0fc70713          	addi	a4,a4,252 # 80002834 <usertrap>
    80002740:	eb98                	sd	a4,16(a5)
  p->trapframe->kernel_hartid = r_tp();         // hartid for cpuid()
    80002742:	6d3c                	ld	a5,88(a0)
  asm volatile("mv %0, tp" : "=r" (x) );
    80002744:	8712                	mv	a4,tp
    80002746:	f398                	sd	a4,32(a5)
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002748:	100027f3          	csrr	a5,sstatus
  // set up the registers that trampoline.S's sret will use
  // to get to user space.
  
  // set S Previous Privilege mode to User.
  unsigned long x = r_sstatus();
  x &= ~SSTATUS_SPP; // clear SPP to 0 for user mode
    8000274c:	eff7f793          	andi	a5,a5,-257
  x |= SSTATUS_SPIE; // enable interrupts in user mode
    80002750:	0207e793          	ori	a5,a5,32
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80002754:	10079073          	csrw	sstatus,a5
  w_sstatus(x);

  // set S Exception Program Counter to the saved user pc.
  w_sepc(p->trapframe->epc);
    80002758:	6d3c                	ld	a5,88(a0)
  asm volatile("csrw sepc, %0" : : "r" (x));
    8000275a:	6f9c                	ld	a5,24(a5)
    8000275c:	14179073          	csrw	sepc,a5
}
    80002760:	60a2                	ld	ra,8(sp)
    80002762:	6402                	ld	s0,0(sp)
    80002764:	0141                	addi	sp,sp,16
    80002766:	8082                	ret

0000000080002768 <clockintr>:
  w_sstatus(sstatus);
}

void
clockintr()
{
    80002768:	1141                	addi	sp,sp,-16
    8000276a:	e406                	sd	ra,8(sp)
    8000276c:	e022                	sd	s0,0(sp)
    8000276e:	0800                	addi	s0,sp,16
  if(cpuid() == 0){
    80002770:	bd0ff0ef          	jal	80001b40 <cpuid>
    80002774:	cd11                	beqz	a0,80002790 <clockintr+0x28>
  asm volatile("csrr %0, time" : "=r" (x) );
    80002776:	c01027f3          	rdtime	a5
  }

  // ask for the next timer interrupt. this also clears
  // the interrupt request. 1000000 is about a tenth
  // of a second.
  w_stimecmp(r_time() + 1000000);
    8000277a:	000f4737          	lui	a4,0xf4
    8000277e:	24070713          	addi	a4,a4,576 # f4240 <_entry-0x7ff0bdc0>
    80002782:	97ba                	add	a5,a5,a4
  asm volatile("csrw 0x14d, %0" : : "r" (x));
    80002784:	14d79073          	csrw	stimecmp,a5
}
    80002788:	60a2                	ld	ra,8(sp)
    8000278a:	6402                	ld	s0,0(sp)
    8000278c:	0141                	addi	sp,sp,16
    8000278e:	8082                	ret
    acquire(&tickslock);
    80002790:	001f3517          	auipc	a0,0x1f3
    80002794:	7c850513          	addi	a0,a0,1992 # 801f5f58 <tickslock>
    80002798:	c90fe0ef          	jal	80000c28 <acquire>
    ticks++;
    8000279c:	00005717          	auipc	a4,0x5
    800027a0:	28c70713          	addi	a4,a4,652 # 80007a28 <ticks>
    800027a4:	431c                	lw	a5,0(a4)
    800027a6:	2785                	addiw	a5,a5,1
    800027a8:	c31c                	sw	a5,0(a4)
    wakeup(&ticks);
    800027aa:	853a                	mv	a0,a4
    800027ac:	a31ff0ef          	jal	800021dc <wakeup>
    release(&tickslock);
    800027b0:	001f3517          	auipc	a0,0x1f3
    800027b4:	7a850513          	addi	a0,a0,1960 # 801f5f58 <tickslock>
    800027b8:	d04fe0ef          	jal	80000cbc <release>
    800027bc:	bf6d                	j	80002776 <clockintr+0xe>

00000000800027be <devintr>:
// returns 2 if timer interrupt,
// 1 if other device,
// 0 if not recognized.
int
devintr()
{
    800027be:	1101                	addi	sp,sp,-32
    800027c0:	ec06                	sd	ra,24(sp)
    800027c2:	e822                	sd	s0,16(sp)
    800027c4:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, scause" : "=r" (x) );
    800027c6:	14202773          	csrr	a4,scause
  uint64 scause = r_scause();

  if(scause == 0x8000000000000009L){
    800027ca:	57fd                	li	a5,-1
    800027cc:	17fe                	slli	a5,a5,0x3f
    800027ce:	07a5                	addi	a5,a5,9
    800027d0:	00f70c63          	beq	a4,a5,800027e8 <devintr+0x2a>
    // now allowed to interrupt again.
    if(irq)
      plic_complete(irq);

    return 1;
  } else if(scause == 0x8000000000000005L){
    800027d4:	57fd                	li	a5,-1
    800027d6:	17fe                	slli	a5,a5,0x3f
    800027d8:	0795                	addi	a5,a5,5
    // timer interrupt.
    clockintr();
    return 2;
  } else {
    return 0;
    800027da:	4501                	li	a0,0
  } else if(scause == 0x8000000000000005L){
    800027dc:	04f70863          	beq	a4,a5,8000282c <devintr+0x6e>
  }
}
    800027e0:	60e2                	ld	ra,24(sp)
    800027e2:	6442                	ld	s0,16(sp)
    800027e4:	6105                	addi	sp,sp,32
    800027e6:	8082                	ret
    800027e8:	e426                	sd	s1,8(sp)
    int irq = plic_claim();
    800027ea:	7e3020ef          	jal	800057cc <plic_claim>
    800027ee:	872a                	mv	a4,a0
    800027f0:	84aa                	mv	s1,a0
    if(irq == UART0_IRQ){
    800027f2:	47a9                	li	a5,10
    800027f4:	00f50963          	beq	a0,a5,80002806 <devintr+0x48>
    } else if(irq == VIRTIO0_IRQ){
    800027f8:	4785                	li	a5,1
    800027fa:	00f50963          	beq	a0,a5,8000280c <devintr+0x4e>
    return 1;
    800027fe:	4505                	li	a0,1
    } else if(irq){
    80002800:	eb09                	bnez	a4,80002812 <devintr+0x54>
    80002802:	64a2                	ld	s1,8(sp)
    80002804:	bff1                	j	800027e0 <devintr+0x22>
      uartintr();
    80002806:	9eefe0ef          	jal	800009f4 <uartintr>
    if(irq)
    8000280a:	a819                	j	80002820 <devintr+0x62>
      virtio_disk_intr();
    8000280c:	456030ef          	jal	80005c62 <virtio_disk_intr>
    if(irq)
    80002810:	a801                	j	80002820 <devintr+0x62>
      printf("unexpected interrupt irq=%d\n", irq);
    80002812:	85ba                	mv	a1,a4
    80002814:	00005517          	auipc	a0,0x5
    80002818:	bcc50513          	addi	a0,a0,-1076 # 800073e0 <etext+0x3e0>
    8000281c:	cdffd0ef          	jal	800004fa <printf>
      plic_complete(irq);
    80002820:	8526                	mv	a0,s1
    80002822:	7cb020ef          	jal	800057ec <plic_complete>
    return 1;
    80002826:	4505                	li	a0,1
    80002828:	64a2                	ld	s1,8(sp)
    8000282a:	bf5d                	j	800027e0 <devintr+0x22>
    clockintr();
    8000282c:	f3dff0ef          	jal	80002768 <clockintr>
    return 2;
    80002830:	4509                	li	a0,2
    80002832:	b77d                	j	800027e0 <devintr+0x22>

0000000080002834 <usertrap>:
{
    80002834:	1101                	addi	sp,sp,-32
    80002836:	ec06                	sd	ra,24(sp)
    80002838:	e822                	sd	s0,16(sp)
    8000283a:	e426                	sd	s1,8(sp)
    8000283c:	e04a                	sd	s2,0(sp)
    8000283e:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002840:	100027f3          	csrr	a5,sstatus
  if((r_sstatus() & SSTATUS_SPP) != 0)
    80002844:	1007f793          	andi	a5,a5,256
    80002848:	e3b5                	bnez	a5,800028ac <usertrap+0x78>
  asm volatile("csrw stvec, %0" : : "r" (x));
    8000284a:	00003797          	auipc	a5,0x3
    8000284e:	ed678793          	addi	a5,a5,-298 # 80005720 <kernelvec>
    80002852:	10579073          	csrw	stvec,a5
  struct proc *p = myproc();
    80002856:	b1eff0ef          	jal	80001b74 <myproc>
    8000285a:	84aa                	mv	s1,a0
  p->trapframe->epc = r_sepc();
    8000285c:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, sepc" : "=r" (x) );
    8000285e:	14102773          	csrr	a4,sepc
    80002862:	ef98                	sd	a4,24(a5)
  asm volatile("csrr %0, scause" : "=r" (x) );
    80002864:	14202773          	csrr	a4,scause
  if(r_scause() == 8){
    80002868:	47a1                	li	a5,8
    8000286a:	04f70763          	beq	a4,a5,800028b8 <usertrap+0x84>
  } else if((which_dev = devintr()) != 0){
    8000286e:	f51ff0ef          	jal	800027be <devintr>
    80002872:	892a                	mv	s2,a0
    80002874:	ed4d                	bnez	a0,8000292e <usertrap+0xfa>
    80002876:	14202773          	csrr	a4,scause
  } else if(r_scause() == 12 || r_scause() == 13 || r_scause() == 15) {
    8000287a:	47b1                	li	a5,12
    8000287c:	00f70c63          	beq	a4,a5,80002894 <usertrap+0x60>
    80002880:	14202773          	csrr	a4,scause
    80002884:	47b5                	li	a5,13
    80002886:	00f70763          	beq	a4,a5,80002894 <usertrap+0x60>
    8000288a:	14202773          	csrr	a4,scause
    8000288e:	47bd                	li	a5,15
    80002890:	06f71863          	bne	a4,a5,80002900 <usertrap+0xcc>
  asm volatile("csrr %0, stval" : "=r" (x) );
    80002894:	14302573          	csrr	a0,stval
  asm volatile("csrr %0, scause" : "=r" (x) );
    80002898:	142025f3          	csrr	a1,scause
    if (handle_page_fault(r_stval(), r_scause()) < 0) {
    8000289c:	f05fe0ef          	jal	800017a0 <handle_page_fault>
    800028a0:	02055b63          	bgez	a0,800028d6 <usertrap+0xa2>
      setkilled(p);
    800028a4:	8526                	mv	a0,s1
    800028a6:	b1bff0ef          	jal	800023c0 <setkilled>
    800028aa:	a035                	j	800028d6 <usertrap+0xa2>
    panic("usertrap: not from user mode");
    800028ac:	00005517          	auipc	a0,0x5
    800028b0:	b5450513          	addi	a0,a0,-1196 # 80007400 <etext+0x400>
    800028b4:	f71fd0ef          	jal	80000824 <panic>
    if(killed(p))
    800028b8:	b2dff0ef          	jal	800023e4 <killed>
    800028bc:	ed15                	bnez	a0,800028f8 <usertrap+0xc4>
    p->trapframe->epc += 4;
    800028be:	6cb8                	ld	a4,88(s1)
    800028c0:	6f1c                	ld	a5,24(a4)
    800028c2:	0791                	addi	a5,a5,4
    800028c4:	ef1c                	sd	a5,24(a4)
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800028c6:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    800028ca:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    800028ce:	10079073          	csrw	sstatus,a5
    syscall();
    800028d2:	256000ef          	jal	80002b28 <syscall>
  if(killed(p))
    800028d6:	8526                	mv	a0,s1
    800028d8:	b0dff0ef          	jal	800023e4 <killed>
    800028dc:	ed31                	bnez	a0,80002938 <usertrap+0x104>
  prepare_return();
    800028de:	e11ff0ef          	jal	800026ee <prepare_return>
  uint64 satp = MAKE_SATP(p->pagetable);
    800028e2:	68a8                	ld	a0,80(s1)
    800028e4:	8131                	srli	a0,a0,0xc
    800028e6:	57fd                	li	a5,-1
    800028e8:	17fe                	slli	a5,a5,0x3f
    800028ea:	8d5d                	or	a0,a0,a5
}
    800028ec:	60e2                	ld	ra,24(sp)
    800028ee:	6442                	ld	s0,16(sp)
    800028f0:	64a2                	ld	s1,8(sp)
    800028f2:	6902                	ld	s2,0(sp)
    800028f4:	6105                	addi	sp,sp,32
    800028f6:	8082                	ret
      kexit(-1);
    800028f8:	557d                	li	a0,-1
    800028fa:	9b3ff0ef          	jal	800022ac <kexit>
    800028fe:	b7c1                	j	800028be <usertrap+0x8a>
  asm volatile("csrr %0, scause" : "=r" (x) );
    80002900:	142025f3          	csrr	a1,scause
    printf("usertrap(): unexpected scause 0x%lx pid=%d\n", r_scause(), p->pid);
    80002904:	5890                	lw	a2,48(s1)
    80002906:	00005517          	auipc	a0,0x5
    8000290a:	b1a50513          	addi	a0,a0,-1254 # 80007420 <etext+0x420>
    8000290e:	bedfd0ef          	jal	800004fa <printf>
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80002912:	141025f3          	csrr	a1,sepc
  asm volatile("csrr %0, stval" : "=r" (x) );
    80002916:	14302673          	csrr	a2,stval
    printf("             sepc=0x%lx stval=0x%lx\n", r_sepc(), r_stval());
    8000291a:	00005517          	auipc	a0,0x5
    8000291e:	b3650513          	addi	a0,a0,-1226 # 80007450 <etext+0x450>
    80002922:	bd9fd0ef          	jal	800004fa <printf>
    setkilled(p);
    80002926:	8526                	mv	a0,s1
    80002928:	a99ff0ef          	jal	800023c0 <setkilled>
    8000292c:	b76d                	j	800028d6 <usertrap+0xa2>
  if(killed(p))
    8000292e:	8526                	mv	a0,s1
    80002930:	ab5ff0ef          	jal	800023e4 <killed>
    80002934:	c511                	beqz	a0,80002940 <usertrap+0x10c>
    80002936:	a011                	j	8000293a <usertrap+0x106>
    80002938:	4901                	li	s2,0
    kexit(-1);
    8000293a:	557d                	li	a0,-1
    8000293c:	971ff0ef          	jal	800022ac <kexit>
  if(which_dev == 2)
    80002940:	4789                	li	a5,2
    80002942:	f8f91ee3          	bne	s2,a5,800028de <usertrap+0xaa>
    yield();
    80002946:	81fff0ef          	jal	80002164 <yield>
    8000294a:	bf51                	j	800028de <usertrap+0xaa>

000000008000294c <kerneltrap>:
{
    8000294c:	7179                	addi	sp,sp,-48
    8000294e:	f406                	sd	ra,40(sp)
    80002950:	f022                	sd	s0,32(sp)
    80002952:	ec26                	sd	s1,24(sp)
    80002954:	e84a                	sd	s2,16(sp)
    80002956:	e44e                	sd	s3,8(sp)
    80002958:	1800                	addi	s0,sp,48
  asm volatile("csrr %0, sepc" : "=r" (x) );
    8000295a:	14102973          	csrr	s2,sepc
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    8000295e:	100024f3          	csrr	s1,sstatus
  asm volatile("csrr %0, scause" : "=r" (x) );
    80002962:	142027f3          	csrr	a5,scause
    80002966:	89be                	mv	s3,a5
  if((sstatus & SSTATUS_SPP) == 0)
    80002968:	1004f793          	andi	a5,s1,256
    8000296c:	c795                	beqz	a5,80002998 <kerneltrap+0x4c>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    8000296e:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80002972:	8b89                	andi	a5,a5,2
  if(intr_get() != 0)
    80002974:	eb85                	bnez	a5,800029a4 <kerneltrap+0x58>
  if((which_dev = devintr()) == 0){
    80002976:	e49ff0ef          	jal	800027be <devintr>
    8000297a:	c91d                	beqz	a0,800029b0 <kerneltrap+0x64>
  if(which_dev == 2 && myproc() != 0)
    8000297c:	4789                	li	a5,2
    8000297e:	04f50a63          	beq	a0,a5,800029d2 <kerneltrap+0x86>
  asm volatile("csrw sepc, %0" : : "r" (x));
    80002982:	14191073          	csrw	sepc,s2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80002986:	10049073          	csrw	sstatus,s1
}
    8000298a:	70a2                	ld	ra,40(sp)
    8000298c:	7402                	ld	s0,32(sp)
    8000298e:	64e2                	ld	s1,24(sp)
    80002990:	6942                	ld	s2,16(sp)
    80002992:	69a2                	ld	s3,8(sp)
    80002994:	6145                	addi	sp,sp,48
    80002996:	8082                	ret
    panic("kerneltrap: not from supervisor mode");
    80002998:	00005517          	auipc	a0,0x5
    8000299c:	ae050513          	addi	a0,a0,-1312 # 80007478 <etext+0x478>
    800029a0:	e85fd0ef          	jal	80000824 <panic>
    panic("kerneltrap: interrupts enabled");
    800029a4:	00005517          	auipc	a0,0x5
    800029a8:	afc50513          	addi	a0,a0,-1284 # 800074a0 <etext+0x4a0>
    800029ac:	e79fd0ef          	jal	80000824 <panic>
  asm volatile("csrr %0, sepc" : "=r" (x) );
    800029b0:	14102673          	csrr	a2,sepc
  asm volatile("csrr %0, stval" : "=r" (x) );
    800029b4:	143026f3          	csrr	a3,stval
    printf("scause=0x%lx sepc=0x%lx stval=0x%lx\n", scause, r_sepc(), r_stval());
    800029b8:	85ce                	mv	a1,s3
    800029ba:	00005517          	auipc	a0,0x5
    800029be:	b0650513          	addi	a0,a0,-1274 # 800074c0 <etext+0x4c0>
    800029c2:	b39fd0ef          	jal	800004fa <printf>
    panic("kerneltrap");
    800029c6:	00005517          	auipc	a0,0x5
    800029ca:	b2250513          	addi	a0,a0,-1246 # 800074e8 <etext+0x4e8>
    800029ce:	e57fd0ef          	jal	80000824 <panic>
  if(which_dev == 2 && myproc() != 0)
    800029d2:	9a2ff0ef          	jal	80001b74 <myproc>
    800029d6:	d555                	beqz	a0,80002982 <kerneltrap+0x36>
    yield();
    800029d8:	f8cff0ef          	jal	80002164 <yield>
    800029dc:	b75d                	j	80002982 <kerneltrap+0x36>

00000000800029de <argraw>:
  return strlen(buf);
}

static uint64
argraw(int n)
{
    800029de:	1101                	addi	sp,sp,-32
    800029e0:	ec06                	sd	ra,24(sp)
    800029e2:	e822                	sd	s0,16(sp)
    800029e4:	e426                	sd	s1,8(sp)
    800029e6:	1000                	addi	s0,sp,32
    800029e8:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    800029ea:	98aff0ef          	jal	80001b74 <myproc>
  switch (n) {
    800029ee:	4795                	li	a5,5
    800029f0:	0497e163          	bltu	a5,s1,80002a32 <argraw+0x54>
    800029f4:	048a                	slli	s1,s1,0x2
    800029f6:	00005717          	auipc	a4,0x5
    800029fa:	f3270713          	addi	a4,a4,-206 # 80007928 <states.0+0x30>
    800029fe:	94ba                	add	s1,s1,a4
    80002a00:	409c                	lw	a5,0(s1)
    80002a02:	97ba                	add	a5,a5,a4
    80002a04:	8782                	jr	a5
  case 0:
    return p->trapframe->a0;
    80002a06:	6d3c                	ld	a5,88(a0)
    80002a08:	7ba8                	ld	a0,112(a5)
  case 5:
    return p->trapframe->a5;
  }
  panic("argraw");
  return -1;
}
    80002a0a:	60e2                	ld	ra,24(sp)
    80002a0c:	6442                	ld	s0,16(sp)
    80002a0e:	64a2                	ld	s1,8(sp)
    80002a10:	6105                	addi	sp,sp,32
    80002a12:	8082                	ret
    return p->trapframe->a1;
    80002a14:	6d3c                	ld	a5,88(a0)
    80002a16:	7fa8                	ld	a0,120(a5)
    80002a18:	bfcd                	j	80002a0a <argraw+0x2c>
    return p->trapframe->a2;
    80002a1a:	6d3c                	ld	a5,88(a0)
    80002a1c:	63c8                	ld	a0,128(a5)
    80002a1e:	b7f5                	j	80002a0a <argraw+0x2c>
    return p->trapframe->a3;
    80002a20:	6d3c                	ld	a5,88(a0)
    80002a22:	67c8                	ld	a0,136(a5)
    80002a24:	b7dd                	j	80002a0a <argraw+0x2c>
    return p->trapframe->a4;
    80002a26:	6d3c                	ld	a5,88(a0)
    80002a28:	6bc8                	ld	a0,144(a5)
    80002a2a:	b7c5                	j	80002a0a <argraw+0x2c>
    return p->trapframe->a5;
    80002a2c:	6d3c                	ld	a5,88(a0)
    80002a2e:	6fc8                	ld	a0,152(a5)
    80002a30:	bfe9                	j	80002a0a <argraw+0x2c>
  panic("argraw");
    80002a32:	00005517          	auipc	a0,0x5
    80002a36:	ac650513          	addi	a0,a0,-1338 # 800074f8 <etext+0x4f8>
    80002a3a:	debfd0ef          	jal	80000824 <panic>

0000000080002a3e <fetchaddr>:
{
    80002a3e:	1101                	addi	sp,sp,-32
    80002a40:	ec06                	sd	ra,24(sp)
    80002a42:	e822                	sd	s0,16(sp)
    80002a44:	e426                	sd	s1,8(sp)
    80002a46:	e04a                	sd	s2,0(sp)
    80002a48:	1000                	addi	s0,sp,32
    80002a4a:	84aa                	mv	s1,a0
    80002a4c:	892e                	mv	s2,a1
  struct proc *p = myproc();
    80002a4e:	926ff0ef          	jal	80001b74 <myproc>
  if(addr >= p->sz || addr+sizeof(uint64) > p->sz) // both tests needed, in case of overflow
    80002a52:	653c                	ld	a5,72(a0)
    80002a54:	02f4f663          	bgeu	s1,a5,80002a80 <fetchaddr+0x42>
    80002a58:	00848713          	addi	a4,s1,8
    80002a5c:	02e7e463          	bltu	a5,a4,80002a84 <fetchaddr+0x46>
  if(copyin(p->pagetable, (char *)ip, addr, sizeof(*ip)) != 0)
    80002a60:	46a1                	li	a3,8
    80002a62:	8626                	mv	a2,s1
    80002a64:	85ca                	mv	a1,s2
    80002a66:	6928                	ld	a0,80(a0)
    80002a68:	cabfe0ef          	jal	80001712 <copyin>
    80002a6c:	00a03533          	snez	a0,a0
    80002a70:	40a0053b          	negw	a0,a0
}
    80002a74:	60e2                	ld	ra,24(sp)
    80002a76:	6442                	ld	s0,16(sp)
    80002a78:	64a2                	ld	s1,8(sp)
    80002a7a:	6902                	ld	s2,0(sp)
    80002a7c:	6105                	addi	sp,sp,32
    80002a7e:	8082                	ret
    return -1;
    80002a80:	557d                	li	a0,-1
    80002a82:	bfcd                	j	80002a74 <fetchaddr+0x36>
    80002a84:	557d                	li	a0,-1
    80002a86:	b7fd                	j	80002a74 <fetchaddr+0x36>

0000000080002a88 <fetchstr>:
{
    80002a88:	7179                	addi	sp,sp,-48
    80002a8a:	f406                	sd	ra,40(sp)
    80002a8c:	f022                	sd	s0,32(sp)
    80002a8e:	ec26                	sd	s1,24(sp)
    80002a90:	e84a                	sd	s2,16(sp)
    80002a92:	e44e                	sd	s3,8(sp)
    80002a94:	1800                	addi	s0,sp,48
    80002a96:	89aa                	mv	s3,a0
    80002a98:	84ae                	mv	s1,a1
    80002a9a:	8932                	mv	s2,a2
  struct proc *p = myproc();
    80002a9c:	8d8ff0ef          	jal	80001b74 <myproc>
  if(copyinstr(p->pagetable, buf, addr, max) < 0)
    80002aa0:	86ca                	mv	a3,s2
    80002aa2:	864e                	mv	a2,s3
    80002aa4:	85a6                	mv	a1,s1
    80002aa6:	6928                	ld	a0,80(a0)
    80002aa8:	a51fe0ef          	jal	800014f8 <copyinstr>
    80002aac:	00054c63          	bltz	a0,80002ac4 <fetchstr+0x3c>
  return strlen(buf);
    80002ab0:	8526                	mv	a0,s1
    80002ab2:	bd0fe0ef          	jal	80000e82 <strlen>
}
    80002ab6:	70a2                	ld	ra,40(sp)
    80002ab8:	7402                	ld	s0,32(sp)
    80002aba:	64e2                	ld	s1,24(sp)
    80002abc:	6942                	ld	s2,16(sp)
    80002abe:	69a2                	ld	s3,8(sp)
    80002ac0:	6145                	addi	sp,sp,48
    80002ac2:	8082                	ret
    return -1;
    80002ac4:	557d                	li	a0,-1
    80002ac6:	bfc5                	j	80002ab6 <fetchstr+0x2e>

0000000080002ac8 <argint>:

// Fetch the nth 32-bit system call argument.
void
argint(int n, int *ip)
{
    80002ac8:	1101                	addi	sp,sp,-32
    80002aca:	ec06                	sd	ra,24(sp)
    80002acc:	e822                	sd	s0,16(sp)
    80002ace:	e426                	sd	s1,8(sp)
    80002ad0:	1000                	addi	s0,sp,32
    80002ad2:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80002ad4:	f0bff0ef          	jal	800029de <argraw>
    80002ad8:	c088                	sw	a0,0(s1)
}
    80002ada:	60e2                	ld	ra,24(sp)
    80002adc:	6442                	ld	s0,16(sp)
    80002ade:	64a2                	ld	s1,8(sp)
    80002ae0:	6105                	addi	sp,sp,32
    80002ae2:	8082                	ret

0000000080002ae4 <argaddr>:
// Retrieve an argument as a pointer.
// Doesn't check for legality, since
// copyin/copyout will do that.
void
argaddr(int n, uint64 *ip)
{
    80002ae4:	1101                	addi	sp,sp,-32
    80002ae6:	ec06                	sd	ra,24(sp)
    80002ae8:	e822                	sd	s0,16(sp)
    80002aea:	e426                	sd	s1,8(sp)
    80002aec:	1000                	addi	s0,sp,32
    80002aee:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80002af0:	eefff0ef          	jal	800029de <argraw>
    80002af4:	e088                	sd	a0,0(s1)
}
    80002af6:	60e2                	ld	ra,24(sp)
    80002af8:	6442                	ld	s0,16(sp)
    80002afa:	64a2                	ld	s1,8(sp)
    80002afc:	6105                	addi	sp,sp,32
    80002afe:	8082                	ret

0000000080002b00 <argstr>:
// Fetch the nth word-sized system call argument as a null-terminated string.
// Copies into buf, at most max.
// Returns string length if OK (including nul), -1 if error.
int
argstr(int n, char *buf, int max)
{
    80002b00:	1101                	addi	sp,sp,-32
    80002b02:	ec06                	sd	ra,24(sp)
    80002b04:	e822                	sd	s0,16(sp)
    80002b06:	e426                	sd	s1,8(sp)
    80002b08:	e04a                	sd	s2,0(sp)
    80002b0a:	1000                	addi	s0,sp,32
    80002b0c:	892e                	mv	s2,a1
    80002b0e:	84b2                	mv	s1,a2
  *ip = argraw(n);
    80002b10:	ecfff0ef          	jal	800029de <argraw>
  uint64 addr;
  argaddr(n, &addr);
  return fetchstr(addr, buf, max);
    80002b14:	8626                	mv	a2,s1
    80002b16:	85ca                	mv	a1,s2
    80002b18:	f71ff0ef          	jal	80002a88 <fetchstr>
}
    80002b1c:	60e2                	ld	ra,24(sp)
    80002b1e:	6442                	ld	s0,16(sp)
    80002b20:	64a2                	ld	s1,8(sp)
    80002b22:	6902                	ld	s2,0(sp)
    80002b24:	6105                	addi	sp,sp,32
    80002b26:	8082                	ret

0000000080002b28 <syscall>:
[SYS_close]   sys_close,
};

void
syscall(void)
{
    80002b28:	1101                	addi	sp,sp,-32
    80002b2a:	ec06                	sd	ra,24(sp)
    80002b2c:	e822                	sd	s0,16(sp)
    80002b2e:	e426                	sd	s1,8(sp)
    80002b30:	e04a                	sd	s2,0(sp)
    80002b32:	1000                	addi	s0,sp,32
  int num;
  struct proc *p = myproc();
    80002b34:	840ff0ef          	jal	80001b74 <myproc>
    80002b38:	84aa                	mv	s1,a0

  num = p->trapframe->a7;
    80002b3a:	05853903          	ld	s2,88(a0)
    80002b3e:	0a893783          	ld	a5,168(s2)
    80002b42:	0007869b          	sext.w	a3,a5
  if(num > 0 && num < NELEM(syscalls) && syscalls[num]) {
    80002b46:	37fd                	addiw	a5,a5,-1
    80002b48:	4751                	li	a4,20
    80002b4a:	00f76f63          	bltu	a4,a5,80002b68 <syscall+0x40>
    80002b4e:	00369713          	slli	a4,a3,0x3
    80002b52:	00005797          	auipc	a5,0x5
    80002b56:	dee78793          	addi	a5,a5,-530 # 80007940 <syscalls>
    80002b5a:	97ba                	add	a5,a5,a4
    80002b5c:	639c                	ld	a5,0(a5)
    80002b5e:	c789                	beqz	a5,80002b68 <syscall+0x40>
    // Use num to lookup the system call function for num, call it,
    // and store its return value in p->trapframe->a0
    p->trapframe->a0 = syscalls[num]();
    80002b60:	9782                	jalr	a5
    80002b62:	06a93823          	sd	a0,112(s2)
    80002b66:	a829                	j	80002b80 <syscall+0x58>
  } else {
    printf("%d %s: unknown sys call %d\n",
    80002b68:	15848613          	addi	a2,s1,344
    80002b6c:	588c                	lw	a1,48(s1)
    80002b6e:	00005517          	auipc	a0,0x5
    80002b72:	99250513          	addi	a0,a0,-1646 # 80007500 <etext+0x500>
    80002b76:	985fd0ef          	jal	800004fa <printf>
            p->pid, p->name, num);
    p->trapframe->a0 = -1;
    80002b7a:	6cbc                	ld	a5,88(s1)
    80002b7c:	577d                	li	a4,-1
    80002b7e:	fbb8                	sd	a4,112(a5)
  }
}
    80002b80:	60e2                	ld	ra,24(sp)
    80002b82:	6442                	ld	s0,16(sp)
    80002b84:	64a2                	ld	s1,8(sp)
    80002b86:	6902                	ld	s2,0(sp)
    80002b88:	6105                	addi	sp,sp,32
    80002b8a:	8082                	ret

0000000080002b8c <sys_exit>:
#include "proc.h"
#include "vm.h"

uint64
sys_exit(void)
{
    80002b8c:	1101                	addi	sp,sp,-32
    80002b8e:	ec06                	sd	ra,24(sp)
    80002b90:	e822                	sd	s0,16(sp)
    80002b92:	1000                	addi	s0,sp,32
  int n;
  argint(0, &n);
    80002b94:	fec40593          	addi	a1,s0,-20
    80002b98:	4501                	li	a0,0
    80002b9a:	f2fff0ef          	jal	80002ac8 <argint>
  kexit(n);
    80002b9e:	fec42503          	lw	a0,-20(s0)
    80002ba2:	f0aff0ef          	jal	800022ac <kexit>
  return 0;  // not reached
}
    80002ba6:	4501                	li	a0,0
    80002ba8:	60e2                	ld	ra,24(sp)
    80002baa:	6442                	ld	s0,16(sp)
    80002bac:	6105                	addi	sp,sp,32
    80002bae:	8082                	ret

0000000080002bb0 <sys_getpid>:

uint64
sys_getpid(void)
{
    80002bb0:	1141                	addi	sp,sp,-16
    80002bb2:	e406                	sd	ra,8(sp)
    80002bb4:	e022                	sd	s0,0(sp)
    80002bb6:	0800                	addi	s0,sp,16
  return myproc()->pid;
    80002bb8:	fbdfe0ef          	jal	80001b74 <myproc>
}
    80002bbc:	5908                	lw	a0,48(a0)
    80002bbe:	60a2                	ld	ra,8(sp)
    80002bc0:	6402                	ld	s0,0(sp)
    80002bc2:	0141                	addi	sp,sp,16
    80002bc4:	8082                	ret

0000000080002bc6 <sys_fork>:

uint64
sys_fork(void)
{
    80002bc6:	1141                	addi	sp,sp,-16
    80002bc8:	e406                	sd	ra,8(sp)
    80002bca:	e022                	sd	s0,0(sp)
    80002bcc:	0800                	addi	s0,sp,16
  return kfork();
    80002bce:	b16ff0ef          	jal	80001ee4 <kfork>
}
    80002bd2:	60a2                	ld	ra,8(sp)
    80002bd4:	6402                	ld	s0,0(sp)
    80002bd6:	0141                	addi	sp,sp,16
    80002bd8:	8082                	ret

0000000080002bda <sys_wait>:

uint64
sys_wait(void)
{
    80002bda:	1101                	addi	sp,sp,-32
    80002bdc:	ec06                	sd	ra,24(sp)
    80002bde:	e822                	sd	s0,16(sp)
    80002be0:	1000                	addi	s0,sp,32
  uint64 p;
  argaddr(0, &p);
    80002be2:	fe840593          	addi	a1,s0,-24
    80002be6:	4501                	li	a0,0
    80002be8:	efdff0ef          	jal	80002ae4 <argaddr>
  return kwait(p);
    80002bec:	fe843503          	ld	a0,-24(s0)
    80002bf0:	81fff0ef          	jal	8000240e <kwait>
}
    80002bf4:	60e2                	ld	ra,24(sp)
    80002bf6:	6442                	ld	s0,16(sp)
    80002bf8:	6105                	addi	sp,sp,32
    80002bfa:	8082                	ret

0000000080002bfc <sys_sbrk>:

uint64
sys_sbrk(void)
{
    80002bfc:	7179                	addi	sp,sp,-48
    80002bfe:	f406                	sd	ra,40(sp)
    80002c00:	f022                	sd	s0,32(sp)
    80002c02:	ec26                	sd	s1,24(sp)
    80002c04:	1800                	addi	s0,sp,48
  uint64 addr;
  int t;
  int n;

  argint(0, &n);
    80002c06:	fd840593          	addi	a1,s0,-40
    80002c0a:	4501                	li	a0,0
    80002c0c:	ebdff0ef          	jal	80002ac8 <argint>
  argint(1, &t);
    80002c10:	fdc40593          	addi	a1,s0,-36
    80002c14:	4505                	li	a0,1
    80002c16:	eb3ff0ef          	jal	80002ac8 <argint>
  addr = myproc()->sz;
    80002c1a:	f5bfe0ef          	jal	80001b74 <myproc>
    80002c1e:	6524                	ld	s1,72(a0)

  if(n < 0) {
    80002c20:	fd842503          	lw	a0,-40(s0)
    80002c24:	02054863          	bltz	a0,80002c54 <sys_sbrk+0x58>
    }
  } else {
    // Lazily allocate memory for this process: increase its memory
    // size but don't allocate memory. If the processes uses the
    // memory, vmfault() will allocate it.
    if(addr + n < addr)
    80002c28:	9526                	add	a0,a0,s1
      return -1;
    if(addr + n > TRAPFRAME)
    80002c2a:	020007b7          	lui	a5,0x2000
    80002c2e:	17fd                	addi	a5,a5,-1 # 1ffffff <_entry-0x7e000001>
    80002c30:	07b6                	slli	a5,a5,0xd
    80002c32:	02a7e763          	bltu	a5,a0,80002c60 <sys_sbrk+0x64>
    80002c36:	02956563          	bltu	a0,s1,80002c60 <sys_sbrk+0x64>
      return -1;
    myproc()->sz += n;
    80002c3a:	f3bfe0ef          	jal	80001b74 <myproc>
    80002c3e:	fd842703          	lw	a4,-40(s0)
    80002c42:	653c                	ld	a5,72(a0)
    80002c44:	97ba                	add	a5,a5,a4
    80002c46:	e53c                	sd	a5,72(a0)
  }
  return addr;
}
    80002c48:	8526                	mv	a0,s1
    80002c4a:	70a2                	ld	ra,40(sp)
    80002c4c:	7402                	ld	s0,32(sp)
    80002c4e:	64e2                	ld	s1,24(sp)
    80002c50:	6145                	addi	sp,sp,48
    80002c52:	8082                	ret
    if(growproc(n) < 0) {
    80002c54:	a2eff0ef          	jal	80001e82 <growproc>
    80002c58:	fe0558e3          	bgez	a0,80002c48 <sys_sbrk+0x4c>
      return -1;
    80002c5c:	54fd                	li	s1,-1
    80002c5e:	b7ed                	j	80002c48 <sys_sbrk+0x4c>
      return -1;
    80002c60:	54fd                	li	s1,-1
    80002c62:	b7dd                	j	80002c48 <sys_sbrk+0x4c>

0000000080002c64 <sys_pause>:

uint64
sys_pause(void)
{
    80002c64:	7139                	addi	sp,sp,-64
    80002c66:	fc06                	sd	ra,56(sp)
    80002c68:	f822                	sd	s0,48(sp)
    80002c6a:	0080                	addi	s0,sp,64
  int n;
  uint ticks0;

  argint(0, &n);
    80002c6c:	fcc40593          	addi	a1,s0,-52
    80002c70:	4501                	li	a0,0
    80002c72:	e57ff0ef          	jal	80002ac8 <argint>
  if(n < 0)
    80002c76:	fcc42783          	lw	a5,-52(s0)
    80002c7a:	0607c863          	bltz	a5,80002cea <sys_pause+0x86>
    n = 0;
  acquire(&tickslock);
    80002c7e:	001f3517          	auipc	a0,0x1f3
    80002c82:	2da50513          	addi	a0,a0,730 # 801f5f58 <tickslock>
    80002c86:	fa3fd0ef          	jal	80000c28 <acquire>
  ticks0 = ticks;
  while(ticks - ticks0 < n){
    80002c8a:	fcc42783          	lw	a5,-52(s0)
    80002c8e:	c3b9                	beqz	a5,80002cd4 <sys_pause+0x70>
    80002c90:	f426                	sd	s1,40(sp)
    80002c92:	f04a                	sd	s2,32(sp)
    80002c94:	ec4e                	sd	s3,24(sp)
  ticks0 = ticks;
    80002c96:	00005997          	auipc	s3,0x5
    80002c9a:	d929a983          	lw	s3,-622(s3) # 80007a28 <ticks>
    if(killed(myproc())){
      release(&tickslock);
      return -1;
    }
    sleep(&ticks, &tickslock);
    80002c9e:	001f3917          	auipc	s2,0x1f3
    80002ca2:	2ba90913          	addi	s2,s2,698 # 801f5f58 <tickslock>
    80002ca6:	00005497          	auipc	s1,0x5
    80002caa:	d8248493          	addi	s1,s1,-638 # 80007a28 <ticks>
    if(killed(myproc())){
    80002cae:	ec7fe0ef          	jal	80001b74 <myproc>
    80002cb2:	f32ff0ef          	jal	800023e4 <killed>
    80002cb6:	ed0d                	bnez	a0,80002cf0 <sys_pause+0x8c>
    sleep(&ticks, &tickslock);
    80002cb8:	85ca                	mv	a1,s2
    80002cba:	8526                	mv	a0,s1
    80002cbc:	cd4ff0ef          	jal	80002190 <sleep>
  while(ticks - ticks0 < n){
    80002cc0:	409c                	lw	a5,0(s1)
    80002cc2:	413787bb          	subw	a5,a5,s3
    80002cc6:	fcc42703          	lw	a4,-52(s0)
    80002cca:	fee7e2e3          	bltu	a5,a4,80002cae <sys_pause+0x4a>
    80002cce:	74a2                	ld	s1,40(sp)
    80002cd0:	7902                	ld	s2,32(sp)
    80002cd2:	69e2                	ld	s3,24(sp)
  }
  release(&tickslock);
    80002cd4:	001f3517          	auipc	a0,0x1f3
    80002cd8:	28450513          	addi	a0,a0,644 # 801f5f58 <tickslock>
    80002cdc:	fe1fd0ef          	jal	80000cbc <release>
  return 0;
    80002ce0:	4501                	li	a0,0
}
    80002ce2:	70e2                	ld	ra,56(sp)
    80002ce4:	7442                	ld	s0,48(sp)
    80002ce6:	6121                	addi	sp,sp,64
    80002ce8:	8082                	ret
    n = 0;
    80002cea:	fc042623          	sw	zero,-52(s0)
    80002cee:	bf41                	j	80002c7e <sys_pause+0x1a>
      release(&tickslock);
    80002cf0:	001f3517          	auipc	a0,0x1f3
    80002cf4:	26850513          	addi	a0,a0,616 # 801f5f58 <tickslock>
    80002cf8:	fc5fd0ef          	jal	80000cbc <release>
      return -1;
    80002cfc:	557d                	li	a0,-1
    80002cfe:	74a2                	ld	s1,40(sp)
    80002d00:	7902                	ld	s2,32(sp)
    80002d02:	69e2                	ld	s3,24(sp)
    80002d04:	bff9                	j	80002ce2 <sys_pause+0x7e>

0000000080002d06 <sys_kill>:

uint64
sys_kill(void)
{
    80002d06:	1101                	addi	sp,sp,-32
    80002d08:	ec06                	sd	ra,24(sp)
    80002d0a:	e822                	sd	s0,16(sp)
    80002d0c:	1000                	addi	s0,sp,32
  int pid;

  argint(0, &pid);
    80002d0e:	fec40593          	addi	a1,s0,-20
    80002d12:	4501                	li	a0,0
    80002d14:	db5ff0ef          	jal	80002ac8 <argint>
  return kkill(pid);
    80002d18:	fec42503          	lw	a0,-20(s0)
    80002d1c:	e36ff0ef          	jal	80002352 <kkill>
}
    80002d20:	60e2                	ld	ra,24(sp)
    80002d22:	6442                	ld	s0,16(sp)
    80002d24:	6105                	addi	sp,sp,32
    80002d26:	8082                	ret

0000000080002d28 <sys_uptime>:

// return how many clock tick interrupts have occurred
// since start.
uint64
sys_uptime(void)
{
    80002d28:	1101                	addi	sp,sp,-32
    80002d2a:	ec06                	sd	ra,24(sp)
    80002d2c:	e822                	sd	s0,16(sp)
    80002d2e:	e426                	sd	s1,8(sp)
    80002d30:	1000                	addi	s0,sp,32
  uint xticks;

  acquire(&tickslock);
    80002d32:	001f3517          	auipc	a0,0x1f3
    80002d36:	22650513          	addi	a0,a0,550 # 801f5f58 <tickslock>
    80002d3a:	eeffd0ef          	jal	80000c28 <acquire>
  xticks = ticks;
    80002d3e:	00005797          	auipc	a5,0x5
    80002d42:	cea7a783          	lw	a5,-790(a5) # 80007a28 <ticks>
    80002d46:	84be                	mv	s1,a5
  release(&tickslock);
    80002d48:	001f3517          	auipc	a0,0x1f3
    80002d4c:	21050513          	addi	a0,a0,528 # 801f5f58 <tickslock>
    80002d50:	f6dfd0ef          	jal	80000cbc <release>
  return xticks;
}
    80002d54:	02049513          	slli	a0,s1,0x20
    80002d58:	9101                	srli	a0,a0,0x20
    80002d5a:	60e2                	ld	ra,24(sp)
    80002d5c:	6442                	ld	s0,16(sp)
    80002d5e:	64a2                	ld	s1,8(sp)
    80002d60:	6105                	addi	sp,sp,32
    80002d62:	8082                	ret

0000000080002d64 <binit>:
  struct buf head;
} bcache;

void
binit(void)
{
    80002d64:	7179                	addi	sp,sp,-48
    80002d66:	f406                	sd	ra,40(sp)
    80002d68:	f022                	sd	s0,32(sp)
    80002d6a:	ec26                	sd	s1,24(sp)
    80002d6c:	e84a                	sd	s2,16(sp)
    80002d6e:	e44e                	sd	s3,8(sp)
    80002d70:	e052                	sd	s4,0(sp)
    80002d72:	1800                	addi	s0,sp,48
  struct buf *b;

  initlock(&bcache.lock, "bcache");
    80002d74:	00004597          	auipc	a1,0x4
    80002d78:	7ac58593          	addi	a1,a1,1964 # 80007520 <etext+0x520>
    80002d7c:	001f3517          	auipc	a0,0x1f3
    80002d80:	1f450513          	addi	a0,a0,500 # 801f5f70 <bcache>
    80002d84:	e1bfd0ef          	jal	80000b9e <initlock>

  // Create linked list of buffers
  bcache.head.prev = &bcache.head;
    80002d88:	001fb797          	auipc	a5,0x1fb
    80002d8c:	1e878793          	addi	a5,a5,488 # 801fdf70 <bcache+0x8000>
    80002d90:	001fb717          	auipc	a4,0x1fb
    80002d94:	44870713          	addi	a4,a4,1096 # 801fe1d8 <bcache+0x8268>
    80002d98:	2ae7b823          	sd	a4,688(a5)
  bcache.head.next = &bcache.head;
    80002d9c:	2ae7bc23          	sd	a4,696(a5)
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
    80002da0:	001f3497          	auipc	s1,0x1f3
    80002da4:	1e848493          	addi	s1,s1,488 # 801f5f88 <bcache+0x18>
    b->next = bcache.head.next;
    80002da8:	893e                	mv	s2,a5
    b->prev = &bcache.head;
    80002daa:	89ba                	mv	s3,a4
    initsleeplock(&b->lock, "buffer");
    80002dac:	00004a17          	auipc	s4,0x4
    80002db0:	77ca0a13          	addi	s4,s4,1916 # 80007528 <etext+0x528>
    b->next = bcache.head.next;
    80002db4:	2b893783          	ld	a5,696(s2)
    80002db8:	e8bc                	sd	a5,80(s1)
    b->prev = &bcache.head;
    80002dba:	0534b423          	sd	s3,72(s1)
    initsleeplock(&b->lock, "buffer");
    80002dbe:	85d2                	mv	a1,s4
    80002dc0:	01048513          	addi	a0,s1,16
    80002dc4:	328010ef          	jal	800040ec <initsleeplock>
    bcache.head.next->prev = b;
    80002dc8:	2b893783          	ld	a5,696(s2)
    80002dcc:	e7a4                	sd	s1,72(a5)
    bcache.head.next = b;
    80002dce:	2a993c23          	sd	s1,696(s2)
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
    80002dd2:	45848493          	addi	s1,s1,1112
    80002dd6:	fd349fe3          	bne	s1,s3,80002db4 <binit+0x50>
  }
}
    80002dda:	70a2                	ld	ra,40(sp)
    80002ddc:	7402                	ld	s0,32(sp)
    80002dde:	64e2                	ld	s1,24(sp)
    80002de0:	6942                	ld	s2,16(sp)
    80002de2:	69a2                	ld	s3,8(sp)
    80002de4:	6a02                	ld	s4,0(sp)
    80002de6:	6145                	addi	sp,sp,48
    80002de8:	8082                	ret

0000000080002dea <bread>:
}

// Return a locked buf with the contents of the indicated block.
struct buf*
bread(uint dev, uint blockno)
{
    80002dea:	7179                	addi	sp,sp,-48
    80002dec:	f406                	sd	ra,40(sp)
    80002dee:	f022                	sd	s0,32(sp)
    80002df0:	ec26                	sd	s1,24(sp)
    80002df2:	e84a                	sd	s2,16(sp)
    80002df4:	e44e                	sd	s3,8(sp)
    80002df6:	1800                	addi	s0,sp,48
    80002df8:	892a                	mv	s2,a0
    80002dfa:	89ae                	mv	s3,a1
  acquire(&bcache.lock);
    80002dfc:	001f3517          	auipc	a0,0x1f3
    80002e00:	17450513          	addi	a0,a0,372 # 801f5f70 <bcache>
    80002e04:	e25fd0ef          	jal	80000c28 <acquire>
  for(b = bcache.head.next; b != &bcache.head; b = b->next){
    80002e08:	001fb497          	auipc	s1,0x1fb
    80002e0c:	4204b483          	ld	s1,1056(s1) # 801fe228 <bcache+0x82b8>
    80002e10:	001fb797          	auipc	a5,0x1fb
    80002e14:	3c878793          	addi	a5,a5,968 # 801fe1d8 <bcache+0x8268>
    80002e18:	02f48b63          	beq	s1,a5,80002e4e <bread+0x64>
    80002e1c:	873e                	mv	a4,a5
    80002e1e:	a021                	j	80002e26 <bread+0x3c>
    80002e20:	68a4                	ld	s1,80(s1)
    80002e22:	02e48663          	beq	s1,a4,80002e4e <bread+0x64>
    if(b->dev == dev && b->blockno == blockno){
    80002e26:	449c                	lw	a5,8(s1)
    80002e28:	ff279ce3          	bne	a5,s2,80002e20 <bread+0x36>
    80002e2c:	44dc                	lw	a5,12(s1)
    80002e2e:	ff3799e3          	bne	a5,s3,80002e20 <bread+0x36>
      b->refcnt++;
    80002e32:	40bc                	lw	a5,64(s1)
    80002e34:	2785                	addiw	a5,a5,1
    80002e36:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80002e38:	001f3517          	auipc	a0,0x1f3
    80002e3c:	13850513          	addi	a0,a0,312 # 801f5f70 <bcache>
    80002e40:	e7dfd0ef          	jal	80000cbc <release>
      acquiresleep(&b->lock);
    80002e44:	01048513          	addi	a0,s1,16
    80002e48:	2da010ef          	jal	80004122 <acquiresleep>
      return b;
    80002e4c:	a889                	j	80002e9e <bread+0xb4>
  for(b = bcache.head.prev; b != &bcache.head; b = b->prev){
    80002e4e:	001fb497          	auipc	s1,0x1fb
    80002e52:	3d24b483          	ld	s1,978(s1) # 801fe220 <bcache+0x82b0>
    80002e56:	001fb797          	auipc	a5,0x1fb
    80002e5a:	38278793          	addi	a5,a5,898 # 801fe1d8 <bcache+0x8268>
    80002e5e:	00f48863          	beq	s1,a5,80002e6e <bread+0x84>
    80002e62:	873e                	mv	a4,a5
    if(b->refcnt == 0) {
    80002e64:	40bc                	lw	a5,64(s1)
    80002e66:	cb91                	beqz	a5,80002e7a <bread+0x90>
  for(b = bcache.head.prev; b != &bcache.head; b = b->prev){
    80002e68:	64a4                	ld	s1,72(s1)
    80002e6a:	fee49de3          	bne	s1,a4,80002e64 <bread+0x7a>
  panic("bget: no buffers");
    80002e6e:	00004517          	auipc	a0,0x4
    80002e72:	6c250513          	addi	a0,a0,1730 # 80007530 <etext+0x530>
    80002e76:	9affd0ef          	jal	80000824 <panic>
      b->dev = dev;
    80002e7a:	0124a423          	sw	s2,8(s1)
      b->blockno = blockno;
    80002e7e:	0134a623          	sw	s3,12(s1)
      b->valid = 0;
    80002e82:	0004a023          	sw	zero,0(s1)
      b->refcnt = 1;
    80002e86:	4785                	li	a5,1
    80002e88:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80002e8a:	001f3517          	auipc	a0,0x1f3
    80002e8e:	0e650513          	addi	a0,a0,230 # 801f5f70 <bcache>
    80002e92:	e2bfd0ef          	jal	80000cbc <release>
      acquiresleep(&b->lock);
    80002e96:	01048513          	addi	a0,s1,16
    80002e9a:	288010ef          	jal	80004122 <acquiresleep>
  struct buf *b;

  b = bget(dev, blockno);
  if(!b->valid) {
    80002e9e:	409c                	lw	a5,0(s1)
    80002ea0:	cb89                	beqz	a5,80002eb2 <bread+0xc8>
    virtio_disk_rw(b, 0);
    b->valid = 1;
  }
  return b;
}
    80002ea2:	8526                	mv	a0,s1
    80002ea4:	70a2                	ld	ra,40(sp)
    80002ea6:	7402                	ld	s0,32(sp)
    80002ea8:	64e2                	ld	s1,24(sp)
    80002eaa:	6942                	ld	s2,16(sp)
    80002eac:	69a2                	ld	s3,8(sp)
    80002eae:	6145                	addi	sp,sp,48
    80002eb0:	8082                	ret
    virtio_disk_rw(b, 0);
    80002eb2:	4581                	li	a1,0
    80002eb4:	8526                	mv	a0,s1
    80002eb6:	39b020ef          	jal	80005a50 <virtio_disk_rw>
    b->valid = 1;
    80002eba:	4785                	li	a5,1
    80002ebc:	c09c                	sw	a5,0(s1)
  return b;
    80002ebe:	b7d5                	j	80002ea2 <bread+0xb8>

0000000080002ec0 <bwrite>:

// Write b's contents to disk.  Must be locked.
void
bwrite(struct buf *b)
{
    80002ec0:	1101                	addi	sp,sp,-32
    80002ec2:	ec06                	sd	ra,24(sp)
    80002ec4:	e822                	sd	s0,16(sp)
    80002ec6:	e426                	sd	s1,8(sp)
    80002ec8:	1000                	addi	s0,sp,32
    80002eca:	84aa                	mv	s1,a0
  if(!holdingsleep(&b->lock))
    80002ecc:	0541                	addi	a0,a0,16
    80002ece:	2d2010ef          	jal	800041a0 <holdingsleep>
    80002ed2:	c911                	beqz	a0,80002ee6 <bwrite+0x26>
    panic("bwrite");
  virtio_disk_rw(b, 1);
    80002ed4:	4585                	li	a1,1
    80002ed6:	8526                	mv	a0,s1
    80002ed8:	379020ef          	jal	80005a50 <virtio_disk_rw>
}
    80002edc:	60e2                	ld	ra,24(sp)
    80002ede:	6442                	ld	s0,16(sp)
    80002ee0:	64a2                	ld	s1,8(sp)
    80002ee2:	6105                	addi	sp,sp,32
    80002ee4:	8082                	ret
    panic("bwrite");
    80002ee6:	00004517          	auipc	a0,0x4
    80002eea:	66250513          	addi	a0,a0,1634 # 80007548 <etext+0x548>
    80002eee:	937fd0ef          	jal	80000824 <panic>

0000000080002ef2 <brelse>:

// Release a locked buffer.
// Move to the head of the most-recently-used list.
void
brelse(struct buf *b)
{
    80002ef2:	1101                	addi	sp,sp,-32
    80002ef4:	ec06                	sd	ra,24(sp)
    80002ef6:	e822                	sd	s0,16(sp)
    80002ef8:	e426                	sd	s1,8(sp)
    80002efa:	e04a                	sd	s2,0(sp)
    80002efc:	1000                	addi	s0,sp,32
    80002efe:	84aa                	mv	s1,a0
  if(!holdingsleep(&b->lock))
    80002f00:	01050913          	addi	s2,a0,16
    80002f04:	854a                	mv	a0,s2
    80002f06:	29a010ef          	jal	800041a0 <holdingsleep>
    80002f0a:	c125                	beqz	a0,80002f6a <brelse+0x78>
    panic("brelse");

  releasesleep(&b->lock);
    80002f0c:	854a                	mv	a0,s2
    80002f0e:	25a010ef          	jal	80004168 <releasesleep>

  acquire(&bcache.lock);
    80002f12:	001f3517          	auipc	a0,0x1f3
    80002f16:	05e50513          	addi	a0,a0,94 # 801f5f70 <bcache>
    80002f1a:	d0ffd0ef          	jal	80000c28 <acquire>
  b->refcnt--;
    80002f1e:	40bc                	lw	a5,64(s1)
    80002f20:	37fd                	addiw	a5,a5,-1
    80002f22:	c0bc                	sw	a5,64(s1)
  if (b->refcnt == 0) {
    80002f24:	e79d                	bnez	a5,80002f52 <brelse+0x60>
    // no one is waiting for it.
    b->next->prev = b->prev;
    80002f26:	68b8                	ld	a4,80(s1)
    80002f28:	64bc                	ld	a5,72(s1)
    80002f2a:	e73c                	sd	a5,72(a4)
    b->prev->next = b->next;
    80002f2c:	68b8                	ld	a4,80(s1)
    80002f2e:	ebb8                	sd	a4,80(a5)
    b->next = bcache.head.next;
    80002f30:	001fb797          	auipc	a5,0x1fb
    80002f34:	04078793          	addi	a5,a5,64 # 801fdf70 <bcache+0x8000>
    80002f38:	2b87b703          	ld	a4,696(a5)
    80002f3c:	e8b8                	sd	a4,80(s1)
    b->prev = &bcache.head;
    80002f3e:	001fb717          	auipc	a4,0x1fb
    80002f42:	29a70713          	addi	a4,a4,666 # 801fe1d8 <bcache+0x8268>
    80002f46:	e4b8                	sd	a4,72(s1)
    bcache.head.next->prev = b;
    80002f48:	2b87b703          	ld	a4,696(a5)
    80002f4c:	e724                	sd	s1,72(a4)
    bcache.head.next = b;
    80002f4e:	2a97bc23          	sd	s1,696(a5)
  }
  
  release(&bcache.lock);
    80002f52:	001f3517          	auipc	a0,0x1f3
    80002f56:	01e50513          	addi	a0,a0,30 # 801f5f70 <bcache>
    80002f5a:	d63fd0ef          	jal	80000cbc <release>
}
    80002f5e:	60e2                	ld	ra,24(sp)
    80002f60:	6442                	ld	s0,16(sp)
    80002f62:	64a2                	ld	s1,8(sp)
    80002f64:	6902                	ld	s2,0(sp)
    80002f66:	6105                	addi	sp,sp,32
    80002f68:	8082                	ret
    panic("brelse");
    80002f6a:	00004517          	auipc	a0,0x4
    80002f6e:	5e650513          	addi	a0,a0,1510 # 80007550 <etext+0x550>
    80002f72:	8b3fd0ef          	jal	80000824 <panic>

0000000080002f76 <bpin>:

void
bpin(struct buf *b) {
    80002f76:	1101                	addi	sp,sp,-32
    80002f78:	ec06                	sd	ra,24(sp)
    80002f7a:	e822                	sd	s0,16(sp)
    80002f7c:	e426                	sd	s1,8(sp)
    80002f7e:	1000                	addi	s0,sp,32
    80002f80:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    80002f82:	001f3517          	auipc	a0,0x1f3
    80002f86:	fee50513          	addi	a0,a0,-18 # 801f5f70 <bcache>
    80002f8a:	c9ffd0ef          	jal	80000c28 <acquire>
  b->refcnt++;
    80002f8e:	40bc                	lw	a5,64(s1)
    80002f90:	2785                	addiw	a5,a5,1
    80002f92:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    80002f94:	001f3517          	auipc	a0,0x1f3
    80002f98:	fdc50513          	addi	a0,a0,-36 # 801f5f70 <bcache>
    80002f9c:	d21fd0ef          	jal	80000cbc <release>
}
    80002fa0:	60e2                	ld	ra,24(sp)
    80002fa2:	6442                	ld	s0,16(sp)
    80002fa4:	64a2                	ld	s1,8(sp)
    80002fa6:	6105                	addi	sp,sp,32
    80002fa8:	8082                	ret

0000000080002faa <bunpin>:

void
bunpin(struct buf *b) {
    80002faa:	1101                	addi	sp,sp,-32
    80002fac:	ec06                	sd	ra,24(sp)
    80002fae:	e822                	sd	s0,16(sp)
    80002fb0:	e426                	sd	s1,8(sp)
    80002fb2:	1000                	addi	s0,sp,32
    80002fb4:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    80002fb6:	001f3517          	auipc	a0,0x1f3
    80002fba:	fba50513          	addi	a0,a0,-70 # 801f5f70 <bcache>
    80002fbe:	c6bfd0ef          	jal	80000c28 <acquire>
  b->refcnt--;
    80002fc2:	40bc                	lw	a5,64(s1)
    80002fc4:	37fd                	addiw	a5,a5,-1
    80002fc6:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    80002fc8:	001f3517          	auipc	a0,0x1f3
    80002fcc:	fa850513          	addi	a0,a0,-88 # 801f5f70 <bcache>
    80002fd0:	cedfd0ef          	jal	80000cbc <release>
}
    80002fd4:	60e2                	ld	ra,24(sp)
    80002fd6:	6442                	ld	s0,16(sp)
    80002fd8:	64a2                	ld	s1,8(sp)
    80002fda:	6105                	addi	sp,sp,32
    80002fdc:	8082                	ret

0000000080002fde <bfree>:
}

// Free a disk block.
static void
bfree(int dev, uint b)
{
    80002fde:	1101                	addi	sp,sp,-32
    80002fe0:	ec06                	sd	ra,24(sp)
    80002fe2:	e822                	sd	s0,16(sp)
    80002fe4:	e426                	sd	s1,8(sp)
    80002fe6:	e04a                	sd	s2,0(sp)
    80002fe8:	1000                	addi	s0,sp,32
    80002fea:	84ae                	mv	s1,a1
  struct buf *bp;
  int bi, m;

  bp = bread(dev, BBLOCK(b, sb));
    80002fec:	00d5d79b          	srliw	a5,a1,0xd
    80002ff0:	001fb597          	auipc	a1,0x1fb
    80002ff4:	65c5a583          	lw	a1,1628(a1) # 801fe64c <sb+0x1c>
    80002ff8:	9dbd                	addw	a1,a1,a5
    80002ffa:	df1ff0ef          	jal	80002dea <bread>
  bi = b % BPB;
  m = 1 << (bi % 8);
    80002ffe:	0074f713          	andi	a4,s1,7
    80003002:	4785                	li	a5,1
    80003004:	00e797bb          	sllw	a5,a5,a4
  bi = b % BPB;
    80003008:	14ce                	slli	s1,s1,0x33
  if((bp->data[bi/8] & m) == 0)
    8000300a:	90d9                	srli	s1,s1,0x36
    8000300c:	00950733          	add	a4,a0,s1
    80003010:	05874703          	lbu	a4,88(a4)
    80003014:	00e7f6b3          	and	a3,a5,a4
    80003018:	c29d                	beqz	a3,8000303e <bfree+0x60>
    8000301a:	892a                	mv	s2,a0
    panic("freeing free block");
  bp->data[bi/8] &= ~m;
    8000301c:	94aa                	add	s1,s1,a0
    8000301e:	fff7c793          	not	a5,a5
    80003022:	8f7d                	and	a4,a4,a5
    80003024:	04e48c23          	sb	a4,88(s1)
  log_write(bp);
    80003028:	000010ef          	jal	80004028 <log_write>
  brelse(bp);
    8000302c:	854a                	mv	a0,s2
    8000302e:	ec5ff0ef          	jal	80002ef2 <brelse>
}
    80003032:	60e2                	ld	ra,24(sp)
    80003034:	6442                	ld	s0,16(sp)
    80003036:	64a2                	ld	s1,8(sp)
    80003038:	6902                	ld	s2,0(sp)
    8000303a:	6105                	addi	sp,sp,32
    8000303c:	8082                	ret
    panic("freeing free block");
    8000303e:	00004517          	auipc	a0,0x4
    80003042:	51a50513          	addi	a0,a0,1306 # 80007558 <etext+0x558>
    80003046:	fdefd0ef          	jal	80000824 <panic>

000000008000304a <balloc>:
{
    8000304a:	715d                	addi	sp,sp,-80
    8000304c:	e486                	sd	ra,72(sp)
    8000304e:	e0a2                	sd	s0,64(sp)
    80003050:	fc26                	sd	s1,56(sp)
    80003052:	0880                	addi	s0,sp,80
  for(b = 0; b < sb.size; b += BPB){
    80003054:	001fb797          	auipc	a5,0x1fb
    80003058:	5e07a783          	lw	a5,1504(a5) # 801fe634 <sb+0x4>
    8000305c:	0e078263          	beqz	a5,80003140 <balloc+0xf6>
    80003060:	f84a                	sd	s2,48(sp)
    80003062:	f44e                	sd	s3,40(sp)
    80003064:	f052                	sd	s4,32(sp)
    80003066:	ec56                	sd	s5,24(sp)
    80003068:	e85a                	sd	s6,16(sp)
    8000306a:	e45e                	sd	s7,8(sp)
    8000306c:	e062                	sd	s8,0(sp)
    8000306e:	8baa                	mv	s7,a0
    80003070:	4a81                	li	s5,0
    bp = bread(dev, BBLOCK(b, sb));
    80003072:	001fbb17          	auipc	s6,0x1fb
    80003076:	5beb0b13          	addi	s6,s6,1470 # 801fe630 <sb>
      m = 1 << (bi % 8);
    8000307a:	4985                	li	s3,1
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    8000307c:	6a09                	lui	s4,0x2
  for(b = 0; b < sb.size; b += BPB){
    8000307e:	6c09                	lui	s8,0x2
    80003080:	a09d                	j	800030e6 <balloc+0x9c>
        bp->data[bi/8] |= m;  // Mark block in use.
    80003082:	97ca                	add	a5,a5,s2
    80003084:	8e55                	or	a2,a2,a3
    80003086:	04c78c23          	sb	a2,88(a5)
        log_write(bp);
    8000308a:	854a                	mv	a0,s2
    8000308c:	79d000ef          	jal	80004028 <log_write>
        brelse(bp);
    80003090:	854a                	mv	a0,s2
    80003092:	e61ff0ef          	jal	80002ef2 <brelse>
  bp = bread(dev, bno);
    80003096:	85a6                	mv	a1,s1
    80003098:	855e                	mv	a0,s7
    8000309a:	d51ff0ef          	jal	80002dea <bread>
    8000309e:	892a                	mv	s2,a0
  memset(bp->data, 0, BSIZE);
    800030a0:	40000613          	li	a2,1024
    800030a4:	4581                	li	a1,0
    800030a6:	05850513          	addi	a0,a0,88
    800030aa:	c4ffd0ef          	jal	80000cf8 <memset>
  log_write(bp);
    800030ae:	854a                	mv	a0,s2
    800030b0:	779000ef          	jal	80004028 <log_write>
  brelse(bp);
    800030b4:	854a                	mv	a0,s2
    800030b6:	e3dff0ef          	jal	80002ef2 <brelse>
}
    800030ba:	7942                	ld	s2,48(sp)
    800030bc:	79a2                	ld	s3,40(sp)
    800030be:	7a02                	ld	s4,32(sp)
    800030c0:	6ae2                	ld	s5,24(sp)
    800030c2:	6b42                	ld	s6,16(sp)
    800030c4:	6ba2                	ld	s7,8(sp)
    800030c6:	6c02                	ld	s8,0(sp)
}
    800030c8:	8526                	mv	a0,s1
    800030ca:	60a6                	ld	ra,72(sp)
    800030cc:	6406                	ld	s0,64(sp)
    800030ce:	74e2                	ld	s1,56(sp)
    800030d0:	6161                	addi	sp,sp,80
    800030d2:	8082                	ret
    brelse(bp);
    800030d4:	854a                	mv	a0,s2
    800030d6:	e1dff0ef          	jal	80002ef2 <brelse>
  for(b = 0; b < sb.size; b += BPB){
    800030da:	015c0abb          	addw	s5,s8,s5
    800030de:	004b2783          	lw	a5,4(s6)
    800030e2:	04faf863          	bgeu	s5,a5,80003132 <balloc+0xe8>
    bp = bread(dev, BBLOCK(b, sb));
    800030e6:	40dad59b          	sraiw	a1,s5,0xd
    800030ea:	01cb2783          	lw	a5,28(s6)
    800030ee:	9dbd                	addw	a1,a1,a5
    800030f0:	855e                	mv	a0,s7
    800030f2:	cf9ff0ef          	jal	80002dea <bread>
    800030f6:	892a                	mv	s2,a0
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    800030f8:	004b2503          	lw	a0,4(s6)
    800030fc:	84d6                	mv	s1,s5
    800030fe:	4701                	li	a4,0
    80003100:	fca4fae3          	bgeu	s1,a0,800030d4 <balloc+0x8a>
      m = 1 << (bi % 8);
    80003104:	00777693          	andi	a3,a4,7
    80003108:	00d996bb          	sllw	a3,s3,a3
      if((bp->data[bi/8] & m) == 0){  // Is block free?
    8000310c:	41f7579b          	sraiw	a5,a4,0x1f
    80003110:	01d7d79b          	srliw	a5,a5,0x1d
    80003114:	9fb9                	addw	a5,a5,a4
    80003116:	4037d79b          	sraiw	a5,a5,0x3
    8000311a:	00f90633          	add	a2,s2,a5
    8000311e:	05864603          	lbu	a2,88(a2) # 1058 <_entry-0x7fffefa8>
    80003122:	00c6f5b3          	and	a1,a3,a2
    80003126:	ddb1                	beqz	a1,80003082 <balloc+0x38>
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    80003128:	2705                	addiw	a4,a4,1
    8000312a:	2485                	addiw	s1,s1,1
    8000312c:	fd471ae3          	bne	a4,s4,80003100 <balloc+0xb6>
    80003130:	b755                	j	800030d4 <balloc+0x8a>
    80003132:	7942                	ld	s2,48(sp)
    80003134:	79a2                	ld	s3,40(sp)
    80003136:	7a02                	ld	s4,32(sp)
    80003138:	6ae2                	ld	s5,24(sp)
    8000313a:	6b42                	ld	s6,16(sp)
    8000313c:	6ba2                	ld	s7,8(sp)
    8000313e:	6c02                	ld	s8,0(sp)
  printf("balloc: out of blocks\n");
    80003140:	00004517          	auipc	a0,0x4
    80003144:	43050513          	addi	a0,a0,1072 # 80007570 <etext+0x570>
    80003148:	bb2fd0ef          	jal	800004fa <printf>
  return 0;
    8000314c:	4481                	li	s1,0
    8000314e:	bfad                	j	800030c8 <balloc+0x7e>

0000000080003150 <bmap>:
// Return the disk block address of the nth block in inode ip.
// If there is no such block, bmap allocates one.
// returns 0 if out of disk space.
static uint
bmap(struct inode *ip, uint bn)
{
    80003150:	7179                	addi	sp,sp,-48
    80003152:	f406                	sd	ra,40(sp)
    80003154:	f022                	sd	s0,32(sp)
    80003156:	ec26                	sd	s1,24(sp)
    80003158:	e84a                	sd	s2,16(sp)
    8000315a:	e44e                	sd	s3,8(sp)
    8000315c:	1800                	addi	s0,sp,48
    8000315e:	892a                	mv	s2,a0
  uint addr, *a;
  struct buf *bp;

  if(bn < NDIRECT){
    80003160:	47ad                	li	a5,11
    80003162:	02b7e363          	bltu	a5,a1,80003188 <bmap+0x38>
    if((addr = ip->addrs[bn]) == 0){
    80003166:	02059793          	slli	a5,a1,0x20
    8000316a:	01e7d593          	srli	a1,a5,0x1e
    8000316e:	00b509b3          	add	s3,a0,a1
    80003172:	0509a483          	lw	s1,80(s3)
    80003176:	e0b5                	bnez	s1,800031da <bmap+0x8a>
      addr = balloc(ip->dev);
    80003178:	4108                	lw	a0,0(a0)
    8000317a:	ed1ff0ef          	jal	8000304a <balloc>
    8000317e:	84aa                	mv	s1,a0
      if(addr == 0)
    80003180:	cd29                	beqz	a0,800031da <bmap+0x8a>
        return 0;
      ip->addrs[bn] = addr;
    80003182:	04a9a823          	sw	a0,80(s3)
    80003186:	a891                	j	800031da <bmap+0x8a>
    }
    return addr;
  }
  bn -= NDIRECT;
    80003188:	ff45879b          	addiw	a5,a1,-12
    8000318c:	873e                	mv	a4,a5
    8000318e:	89be                	mv	s3,a5

  if(bn < NINDIRECT){
    80003190:	0ff00793          	li	a5,255
    80003194:	06e7e763          	bltu	a5,a4,80003202 <bmap+0xb2>
    // Load indirect block, allocating if necessary.
    if((addr = ip->addrs[NDIRECT]) == 0){
    80003198:	08052483          	lw	s1,128(a0)
    8000319c:	e891                	bnez	s1,800031b0 <bmap+0x60>
      addr = balloc(ip->dev);
    8000319e:	4108                	lw	a0,0(a0)
    800031a0:	eabff0ef          	jal	8000304a <balloc>
    800031a4:	84aa                	mv	s1,a0
      if(addr == 0)
    800031a6:	c915                	beqz	a0,800031da <bmap+0x8a>
    800031a8:	e052                	sd	s4,0(sp)
        return 0;
      ip->addrs[NDIRECT] = addr;
    800031aa:	08a92023          	sw	a0,128(s2)
    800031ae:	a011                	j	800031b2 <bmap+0x62>
    800031b0:	e052                	sd	s4,0(sp)
    }
    bp = bread(ip->dev, addr);
    800031b2:	85a6                	mv	a1,s1
    800031b4:	00092503          	lw	a0,0(s2)
    800031b8:	c33ff0ef          	jal	80002dea <bread>
    800031bc:	8a2a                	mv	s4,a0
    a = (uint*)bp->data;
    800031be:	05850793          	addi	a5,a0,88
    if((addr = a[bn]) == 0){
    800031c2:	02099713          	slli	a4,s3,0x20
    800031c6:	01e75593          	srli	a1,a4,0x1e
    800031ca:	97ae                	add	a5,a5,a1
    800031cc:	89be                	mv	s3,a5
    800031ce:	4384                	lw	s1,0(a5)
    800031d0:	cc89                	beqz	s1,800031ea <bmap+0x9a>
      if(addr){
        a[bn] = addr;
        log_write(bp);
      }
    }
    brelse(bp);
    800031d2:	8552                	mv	a0,s4
    800031d4:	d1fff0ef          	jal	80002ef2 <brelse>
    return addr;
    800031d8:	6a02                	ld	s4,0(sp)
  }

  panic("bmap: out of range");
}
    800031da:	8526                	mv	a0,s1
    800031dc:	70a2                	ld	ra,40(sp)
    800031de:	7402                	ld	s0,32(sp)
    800031e0:	64e2                	ld	s1,24(sp)
    800031e2:	6942                	ld	s2,16(sp)
    800031e4:	69a2                	ld	s3,8(sp)
    800031e6:	6145                	addi	sp,sp,48
    800031e8:	8082                	ret
      addr = balloc(ip->dev);
    800031ea:	00092503          	lw	a0,0(s2)
    800031ee:	e5dff0ef          	jal	8000304a <balloc>
    800031f2:	84aa                	mv	s1,a0
      if(addr){
    800031f4:	dd79                	beqz	a0,800031d2 <bmap+0x82>
        a[bn] = addr;
    800031f6:	00a9a023          	sw	a0,0(s3)
        log_write(bp);
    800031fa:	8552                	mv	a0,s4
    800031fc:	62d000ef          	jal	80004028 <log_write>
    80003200:	bfc9                	j	800031d2 <bmap+0x82>
    80003202:	e052                	sd	s4,0(sp)
  panic("bmap: out of range");
    80003204:	00004517          	auipc	a0,0x4
    80003208:	38450513          	addi	a0,a0,900 # 80007588 <etext+0x588>
    8000320c:	e18fd0ef          	jal	80000824 <panic>

0000000080003210 <iget>:
{
    80003210:	7179                	addi	sp,sp,-48
    80003212:	f406                	sd	ra,40(sp)
    80003214:	f022                	sd	s0,32(sp)
    80003216:	ec26                	sd	s1,24(sp)
    80003218:	e84a                	sd	s2,16(sp)
    8000321a:	e44e                	sd	s3,8(sp)
    8000321c:	e052                	sd	s4,0(sp)
    8000321e:	1800                	addi	s0,sp,48
    80003220:	892a                	mv	s2,a0
    80003222:	8a2e                	mv	s4,a1
  acquire(&itable.lock);
    80003224:	001fb517          	auipc	a0,0x1fb
    80003228:	42c50513          	addi	a0,a0,1068 # 801fe650 <itable>
    8000322c:	9fdfd0ef          	jal	80000c28 <acquire>
  empty = 0;
    80003230:	4981                	li	s3,0
  for(ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++){
    80003232:	001fb497          	auipc	s1,0x1fb
    80003236:	43648493          	addi	s1,s1,1078 # 801fe668 <itable+0x18>
    8000323a:	001fd697          	auipc	a3,0x1fd
    8000323e:	ebe68693          	addi	a3,a3,-322 # 802000f8 <log>
    80003242:	a809                	j	80003254 <iget+0x44>
    if(empty == 0 && ip->ref == 0)    // Remember empty slot.
    80003244:	e781                	bnez	a5,8000324c <iget+0x3c>
    80003246:	00099363          	bnez	s3,8000324c <iget+0x3c>
      empty = ip;
    8000324a:	89a6                	mv	s3,s1
  for(ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++){
    8000324c:	08848493          	addi	s1,s1,136
    80003250:	02d48563          	beq	s1,a3,8000327a <iget+0x6a>
    if(ip->ref > 0 && ip->dev == dev && ip->inum == inum){
    80003254:	449c                	lw	a5,8(s1)
    80003256:	fef057e3          	blez	a5,80003244 <iget+0x34>
    8000325a:	4098                	lw	a4,0(s1)
    8000325c:	ff2718e3          	bne	a4,s2,8000324c <iget+0x3c>
    80003260:	40d8                	lw	a4,4(s1)
    80003262:	ff4715e3          	bne	a4,s4,8000324c <iget+0x3c>
      ip->ref++;
    80003266:	2785                	addiw	a5,a5,1
    80003268:	c49c                	sw	a5,8(s1)
      release(&itable.lock);
    8000326a:	001fb517          	auipc	a0,0x1fb
    8000326e:	3e650513          	addi	a0,a0,998 # 801fe650 <itable>
    80003272:	a4bfd0ef          	jal	80000cbc <release>
      return ip;
    80003276:	89a6                	mv	s3,s1
    80003278:	a015                	j	8000329c <iget+0x8c>
  if(empty == 0)
    8000327a:	02098a63          	beqz	s3,800032ae <iget+0x9e>
  ip->dev = dev;
    8000327e:	0129a023          	sw	s2,0(s3)
  ip->inum = inum;
    80003282:	0149a223          	sw	s4,4(s3)
  ip->ref = 1;
    80003286:	4785                	li	a5,1
    80003288:	00f9a423          	sw	a5,8(s3)
  ip->valid = 0;
    8000328c:	0409a023          	sw	zero,64(s3)
  release(&itable.lock);
    80003290:	001fb517          	auipc	a0,0x1fb
    80003294:	3c050513          	addi	a0,a0,960 # 801fe650 <itable>
    80003298:	a25fd0ef          	jal	80000cbc <release>
}
    8000329c:	854e                	mv	a0,s3
    8000329e:	70a2                	ld	ra,40(sp)
    800032a0:	7402                	ld	s0,32(sp)
    800032a2:	64e2                	ld	s1,24(sp)
    800032a4:	6942                	ld	s2,16(sp)
    800032a6:	69a2                	ld	s3,8(sp)
    800032a8:	6a02                	ld	s4,0(sp)
    800032aa:	6145                	addi	sp,sp,48
    800032ac:	8082                	ret
    panic("iget: no inodes");
    800032ae:	00004517          	auipc	a0,0x4
    800032b2:	2f250513          	addi	a0,a0,754 # 800075a0 <etext+0x5a0>
    800032b6:	d6efd0ef          	jal	80000824 <panic>

00000000800032ba <iinit>:
{
    800032ba:	7179                	addi	sp,sp,-48
    800032bc:	f406                	sd	ra,40(sp)
    800032be:	f022                	sd	s0,32(sp)
    800032c0:	ec26                	sd	s1,24(sp)
    800032c2:	e84a                	sd	s2,16(sp)
    800032c4:	e44e                	sd	s3,8(sp)
    800032c6:	1800                	addi	s0,sp,48
  initlock(&itable.lock, "itable");
    800032c8:	00004597          	auipc	a1,0x4
    800032cc:	2e858593          	addi	a1,a1,744 # 800075b0 <etext+0x5b0>
    800032d0:	001fb517          	auipc	a0,0x1fb
    800032d4:	38050513          	addi	a0,a0,896 # 801fe650 <itable>
    800032d8:	8c7fd0ef          	jal	80000b9e <initlock>
  for(i = 0; i < NINODE; i++) {
    800032dc:	001fb497          	auipc	s1,0x1fb
    800032e0:	39c48493          	addi	s1,s1,924 # 801fe678 <itable+0x28>
    800032e4:	001fd997          	auipc	s3,0x1fd
    800032e8:	e2498993          	addi	s3,s3,-476 # 80200108 <log+0x10>
    initsleeplock(&itable.inode[i].lock, "inode");
    800032ec:	00004917          	auipc	s2,0x4
    800032f0:	2cc90913          	addi	s2,s2,716 # 800075b8 <etext+0x5b8>
    800032f4:	85ca                	mv	a1,s2
    800032f6:	8526                	mv	a0,s1
    800032f8:	5f5000ef          	jal	800040ec <initsleeplock>
  for(i = 0; i < NINODE; i++) {
    800032fc:	08848493          	addi	s1,s1,136
    80003300:	ff349ae3          	bne	s1,s3,800032f4 <iinit+0x3a>
}
    80003304:	70a2                	ld	ra,40(sp)
    80003306:	7402                	ld	s0,32(sp)
    80003308:	64e2                	ld	s1,24(sp)
    8000330a:	6942                	ld	s2,16(sp)
    8000330c:	69a2                	ld	s3,8(sp)
    8000330e:	6145                	addi	sp,sp,48
    80003310:	8082                	ret

0000000080003312 <ialloc>:
{
    80003312:	7139                	addi	sp,sp,-64
    80003314:	fc06                	sd	ra,56(sp)
    80003316:	f822                	sd	s0,48(sp)
    80003318:	0080                	addi	s0,sp,64
  for(inum = 1; inum < sb.ninodes; inum++){
    8000331a:	001fb717          	auipc	a4,0x1fb
    8000331e:	32272703          	lw	a4,802(a4) # 801fe63c <sb+0xc>
    80003322:	4785                	li	a5,1
    80003324:	06e7f063          	bgeu	a5,a4,80003384 <ialloc+0x72>
    80003328:	f426                	sd	s1,40(sp)
    8000332a:	f04a                	sd	s2,32(sp)
    8000332c:	ec4e                	sd	s3,24(sp)
    8000332e:	e852                	sd	s4,16(sp)
    80003330:	e456                	sd	s5,8(sp)
    80003332:	e05a                	sd	s6,0(sp)
    80003334:	8aaa                	mv	s5,a0
    80003336:	8b2e                	mv	s6,a1
    80003338:	893e                	mv	s2,a5
    bp = bread(dev, IBLOCK(inum, sb));
    8000333a:	001fba17          	auipc	s4,0x1fb
    8000333e:	2f6a0a13          	addi	s4,s4,758 # 801fe630 <sb>
    80003342:	00495593          	srli	a1,s2,0x4
    80003346:	018a2783          	lw	a5,24(s4)
    8000334a:	9dbd                	addw	a1,a1,a5
    8000334c:	8556                	mv	a0,s5
    8000334e:	a9dff0ef          	jal	80002dea <bread>
    80003352:	84aa                	mv	s1,a0
    dip = (struct dinode*)bp->data + inum%IPB;
    80003354:	05850993          	addi	s3,a0,88
    80003358:	00f97793          	andi	a5,s2,15
    8000335c:	079a                	slli	a5,a5,0x6
    8000335e:	99be                	add	s3,s3,a5
    if(dip->type == 0){  // a free inode
    80003360:	00099783          	lh	a5,0(s3)
    80003364:	cb9d                	beqz	a5,8000339a <ialloc+0x88>
    brelse(bp);
    80003366:	b8dff0ef          	jal	80002ef2 <brelse>
  for(inum = 1; inum < sb.ninodes; inum++){
    8000336a:	0905                	addi	s2,s2,1
    8000336c:	00ca2703          	lw	a4,12(s4)
    80003370:	0009079b          	sext.w	a5,s2
    80003374:	fce7e7e3          	bltu	a5,a4,80003342 <ialloc+0x30>
    80003378:	74a2                	ld	s1,40(sp)
    8000337a:	7902                	ld	s2,32(sp)
    8000337c:	69e2                	ld	s3,24(sp)
    8000337e:	6a42                	ld	s4,16(sp)
    80003380:	6aa2                	ld	s5,8(sp)
    80003382:	6b02                	ld	s6,0(sp)
  printf("ialloc: no inodes\n");
    80003384:	00004517          	auipc	a0,0x4
    80003388:	23c50513          	addi	a0,a0,572 # 800075c0 <etext+0x5c0>
    8000338c:	96efd0ef          	jal	800004fa <printf>
  return 0;
    80003390:	4501                	li	a0,0
}
    80003392:	70e2                	ld	ra,56(sp)
    80003394:	7442                	ld	s0,48(sp)
    80003396:	6121                	addi	sp,sp,64
    80003398:	8082                	ret
      memset(dip, 0, sizeof(*dip));
    8000339a:	04000613          	li	a2,64
    8000339e:	4581                	li	a1,0
    800033a0:	854e                	mv	a0,s3
    800033a2:	957fd0ef          	jal	80000cf8 <memset>
      dip->type = type;
    800033a6:	01699023          	sh	s6,0(s3)
      log_write(bp);   // mark it allocated on the disk
    800033aa:	8526                	mv	a0,s1
    800033ac:	47d000ef          	jal	80004028 <log_write>
      brelse(bp);
    800033b0:	8526                	mv	a0,s1
    800033b2:	b41ff0ef          	jal	80002ef2 <brelse>
      return iget(dev, inum);
    800033b6:	0009059b          	sext.w	a1,s2
    800033ba:	8556                	mv	a0,s5
    800033bc:	e55ff0ef          	jal	80003210 <iget>
    800033c0:	74a2                	ld	s1,40(sp)
    800033c2:	7902                	ld	s2,32(sp)
    800033c4:	69e2                	ld	s3,24(sp)
    800033c6:	6a42                	ld	s4,16(sp)
    800033c8:	6aa2                	ld	s5,8(sp)
    800033ca:	6b02                	ld	s6,0(sp)
    800033cc:	b7d9                	j	80003392 <ialloc+0x80>

00000000800033ce <iupdate>:
{
    800033ce:	1101                	addi	sp,sp,-32
    800033d0:	ec06                	sd	ra,24(sp)
    800033d2:	e822                	sd	s0,16(sp)
    800033d4:	e426                	sd	s1,8(sp)
    800033d6:	e04a                	sd	s2,0(sp)
    800033d8:	1000                	addi	s0,sp,32
    800033da:	84aa                	mv	s1,a0
  bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    800033dc:	415c                	lw	a5,4(a0)
    800033de:	0047d79b          	srliw	a5,a5,0x4
    800033e2:	001fb597          	auipc	a1,0x1fb
    800033e6:	2665a583          	lw	a1,614(a1) # 801fe648 <sb+0x18>
    800033ea:	9dbd                	addw	a1,a1,a5
    800033ec:	4108                	lw	a0,0(a0)
    800033ee:	9fdff0ef          	jal	80002dea <bread>
    800033f2:	892a                	mv	s2,a0
  dip = (struct dinode*)bp->data + ip->inum%IPB;
    800033f4:	05850793          	addi	a5,a0,88
    800033f8:	40d8                	lw	a4,4(s1)
    800033fa:	8b3d                	andi	a4,a4,15
    800033fc:	071a                	slli	a4,a4,0x6
    800033fe:	97ba                	add	a5,a5,a4
  dip->type = ip->type;
    80003400:	04449703          	lh	a4,68(s1)
    80003404:	00e79023          	sh	a4,0(a5)
  dip->major = ip->major;
    80003408:	04649703          	lh	a4,70(s1)
    8000340c:	00e79123          	sh	a4,2(a5)
  dip->minor = ip->minor;
    80003410:	04849703          	lh	a4,72(s1)
    80003414:	00e79223          	sh	a4,4(a5)
  dip->nlink = ip->nlink;
    80003418:	04a49703          	lh	a4,74(s1)
    8000341c:	00e79323          	sh	a4,6(a5)
  dip->size = ip->size;
    80003420:	44f8                	lw	a4,76(s1)
    80003422:	c798                	sw	a4,8(a5)
  memmove(dip->addrs, ip->addrs, sizeof(ip->addrs));
    80003424:	03400613          	li	a2,52
    80003428:	05048593          	addi	a1,s1,80
    8000342c:	00c78513          	addi	a0,a5,12
    80003430:	929fd0ef          	jal	80000d58 <memmove>
  log_write(bp);
    80003434:	854a                	mv	a0,s2
    80003436:	3f3000ef          	jal	80004028 <log_write>
  brelse(bp);
    8000343a:	854a                	mv	a0,s2
    8000343c:	ab7ff0ef          	jal	80002ef2 <brelse>
}
    80003440:	60e2                	ld	ra,24(sp)
    80003442:	6442                	ld	s0,16(sp)
    80003444:	64a2                	ld	s1,8(sp)
    80003446:	6902                	ld	s2,0(sp)
    80003448:	6105                	addi	sp,sp,32
    8000344a:	8082                	ret

000000008000344c <idup>:
{
    8000344c:	1101                	addi	sp,sp,-32
    8000344e:	ec06                	sd	ra,24(sp)
    80003450:	e822                	sd	s0,16(sp)
    80003452:	e426                	sd	s1,8(sp)
    80003454:	1000                	addi	s0,sp,32
    80003456:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    80003458:	001fb517          	auipc	a0,0x1fb
    8000345c:	1f850513          	addi	a0,a0,504 # 801fe650 <itable>
    80003460:	fc8fd0ef          	jal	80000c28 <acquire>
  ip->ref++;
    80003464:	449c                	lw	a5,8(s1)
    80003466:	2785                	addiw	a5,a5,1
    80003468:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    8000346a:	001fb517          	auipc	a0,0x1fb
    8000346e:	1e650513          	addi	a0,a0,486 # 801fe650 <itable>
    80003472:	84bfd0ef          	jal	80000cbc <release>
}
    80003476:	8526                	mv	a0,s1
    80003478:	60e2                	ld	ra,24(sp)
    8000347a:	6442                	ld	s0,16(sp)
    8000347c:	64a2                	ld	s1,8(sp)
    8000347e:	6105                	addi	sp,sp,32
    80003480:	8082                	ret

0000000080003482 <ilock>:
{
    80003482:	1101                	addi	sp,sp,-32
    80003484:	ec06                	sd	ra,24(sp)
    80003486:	e822                	sd	s0,16(sp)
    80003488:	e426                	sd	s1,8(sp)
    8000348a:	1000                	addi	s0,sp,32
  if(ip == 0 || ip->ref < 1)
    8000348c:	cd19                	beqz	a0,800034aa <ilock+0x28>
    8000348e:	84aa                	mv	s1,a0
    80003490:	451c                	lw	a5,8(a0)
    80003492:	00f05c63          	blez	a5,800034aa <ilock+0x28>
  acquiresleep(&ip->lock);
    80003496:	0541                	addi	a0,a0,16
    80003498:	48b000ef          	jal	80004122 <acquiresleep>
  if(ip->valid == 0){
    8000349c:	40bc                	lw	a5,64(s1)
    8000349e:	cf89                	beqz	a5,800034b8 <ilock+0x36>
}
    800034a0:	60e2                	ld	ra,24(sp)
    800034a2:	6442                	ld	s0,16(sp)
    800034a4:	64a2                	ld	s1,8(sp)
    800034a6:	6105                	addi	sp,sp,32
    800034a8:	8082                	ret
    800034aa:	e04a                	sd	s2,0(sp)
    panic("ilock");
    800034ac:	00004517          	auipc	a0,0x4
    800034b0:	12c50513          	addi	a0,a0,300 # 800075d8 <etext+0x5d8>
    800034b4:	b70fd0ef          	jal	80000824 <panic>
    800034b8:	e04a                	sd	s2,0(sp)
    bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    800034ba:	40dc                	lw	a5,4(s1)
    800034bc:	0047d79b          	srliw	a5,a5,0x4
    800034c0:	001fb597          	auipc	a1,0x1fb
    800034c4:	1885a583          	lw	a1,392(a1) # 801fe648 <sb+0x18>
    800034c8:	9dbd                	addw	a1,a1,a5
    800034ca:	4088                	lw	a0,0(s1)
    800034cc:	91fff0ef          	jal	80002dea <bread>
    800034d0:	892a                	mv	s2,a0
    dip = (struct dinode*)bp->data + ip->inum%IPB;
    800034d2:	05850593          	addi	a1,a0,88
    800034d6:	40dc                	lw	a5,4(s1)
    800034d8:	8bbd                	andi	a5,a5,15
    800034da:	079a                	slli	a5,a5,0x6
    800034dc:	95be                	add	a1,a1,a5
    ip->type = dip->type;
    800034de:	00059783          	lh	a5,0(a1)
    800034e2:	04f49223          	sh	a5,68(s1)
    ip->major = dip->major;
    800034e6:	00259783          	lh	a5,2(a1)
    800034ea:	04f49323          	sh	a5,70(s1)
    ip->minor = dip->minor;
    800034ee:	00459783          	lh	a5,4(a1)
    800034f2:	04f49423          	sh	a5,72(s1)
    ip->nlink = dip->nlink;
    800034f6:	00659783          	lh	a5,6(a1)
    800034fa:	04f49523          	sh	a5,74(s1)
    ip->size = dip->size;
    800034fe:	459c                	lw	a5,8(a1)
    80003500:	c4fc                	sw	a5,76(s1)
    memmove(ip->addrs, dip->addrs, sizeof(ip->addrs));
    80003502:	03400613          	li	a2,52
    80003506:	05b1                	addi	a1,a1,12
    80003508:	05048513          	addi	a0,s1,80
    8000350c:	84dfd0ef          	jal	80000d58 <memmove>
    brelse(bp);
    80003510:	854a                	mv	a0,s2
    80003512:	9e1ff0ef          	jal	80002ef2 <brelse>
    ip->valid = 1;
    80003516:	4785                	li	a5,1
    80003518:	c0bc                	sw	a5,64(s1)
    if(ip->type == 0)
    8000351a:	04449783          	lh	a5,68(s1)
    8000351e:	c399                	beqz	a5,80003524 <ilock+0xa2>
    80003520:	6902                	ld	s2,0(sp)
    80003522:	bfbd                	j	800034a0 <ilock+0x1e>
      panic("ilock: no type");
    80003524:	00004517          	auipc	a0,0x4
    80003528:	0bc50513          	addi	a0,a0,188 # 800075e0 <etext+0x5e0>
    8000352c:	af8fd0ef          	jal	80000824 <panic>

0000000080003530 <iunlock>:
{
    80003530:	1101                	addi	sp,sp,-32
    80003532:	ec06                	sd	ra,24(sp)
    80003534:	e822                	sd	s0,16(sp)
    80003536:	e426                	sd	s1,8(sp)
    80003538:	e04a                	sd	s2,0(sp)
    8000353a:	1000                	addi	s0,sp,32
  if(ip == 0 || !holdingsleep(&ip->lock) || ip->ref < 1)
    8000353c:	c505                	beqz	a0,80003564 <iunlock+0x34>
    8000353e:	84aa                	mv	s1,a0
    80003540:	01050913          	addi	s2,a0,16
    80003544:	854a                	mv	a0,s2
    80003546:	45b000ef          	jal	800041a0 <holdingsleep>
    8000354a:	cd09                	beqz	a0,80003564 <iunlock+0x34>
    8000354c:	449c                	lw	a5,8(s1)
    8000354e:	00f05b63          	blez	a5,80003564 <iunlock+0x34>
  releasesleep(&ip->lock);
    80003552:	854a                	mv	a0,s2
    80003554:	415000ef          	jal	80004168 <releasesleep>
}
    80003558:	60e2                	ld	ra,24(sp)
    8000355a:	6442                	ld	s0,16(sp)
    8000355c:	64a2                	ld	s1,8(sp)
    8000355e:	6902                	ld	s2,0(sp)
    80003560:	6105                	addi	sp,sp,32
    80003562:	8082                	ret
    panic("iunlock");
    80003564:	00004517          	auipc	a0,0x4
    80003568:	08c50513          	addi	a0,a0,140 # 800075f0 <etext+0x5f0>
    8000356c:	ab8fd0ef          	jal	80000824 <panic>

0000000080003570 <itrunc>:

// Truncate inode (discard contents).
// Caller must hold ip->lock.
void
itrunc(struct inode *ip)
{
    80003570:	7179                	addi	sp,sp,-48
    80003572:	f406                	sd	ra,40(sp)
    80003574:	f022                	sd	s0,32(sp)
    80003576:	ec26                	sd	s1,24(sp)
    80003578:	e84a                	sd	s2,16(sp)
    8000357a:	e44e                	sd	s3,8(sp)
    8000357c:	1800                	addi	s0,sp,48
    8000357e:	89aa                	mv	s3,a0
  int i, j;
  struct buf *bp;
  uint *a;

  for(i = 0; i < NDIRECT; i++){
    80003580:	05050493          	addi	s1,a0,80
    80003584:	08050913          	addi	s2,a0,128
    80003588:	a021                	j	80003590 <itrunc+0x20>
    8000358a:	0491                	addi	s1,s1,4
    8000358c:	01248b63          	beq	s1,s2,800035a2 <itrunc+0x32>
    if(ip->addrs[i]){
    80003590:	408c                	lw	a1,0(s1)
    80003592:	dde5                	beqz	a1,8000358a <itrunc+0x1a>
      bfree(ip->dev, ip->addrs[i]);
    80003594:	0009a503          	lw	a0,0(s3)
    80003598:	a47ff0ef          	jal	80002fde <bfree>
      ip->addrs[i] = 0;
    8000359c:	0004a023          	sw	zero,0(s1)
    800035a0:	b7ed                	j	8000358a <itrunc+0x1a>
    }
  }

  if(ip->addrs[NDIRECT]){
    800035a2:	0809a583          	lw	a1,128(s3)
    800035a6:	ed89                	bnez	a1,800035c0 <itrunc+0x50>
    brelse(bp);
    bfree(ip->dev, ip->addrs[NDIRECT]);
    ip->addrs[NDIRECT] = 0;
  }

  ip->size = 0;
    800035a8:	0409a623          	sw	zero,76(s3)
  iupdate(ip);
    800035ac:	854e                	mv	a0,s3
    800035ae:	e21ff0ef          	jal	800033ce <iupdate>
}
    800035b2:	70a2                	ld	ra,40(sp)
    800035b4:	7402                	ld	s0,32(sp)
    800035b6:	64e2                	ld	s1,24(sp)
    800035b8:	6942                	ld	s2,16(sp)
    800035ba:	69a2                	ld	s3,8(sp)
    800035bc:	6145                	addi	sp,sp,48
    800035be:	8082                	ret
    800035c0:	e052                	sd	s4,0(sp)
    bp = bread(ip->dev, ip->addrs[NDIRECT]);
    800035c2:	0009a503          	lw	a0,0(s3)
    800035c6:	825ff0ef          	jal	80002dea <bread>
    800035ca:	8a2a                	mv	s4,a0
    for(j = 0; j < NINDIRECT; j++){
    800035cc:	05850493          	addi	s1,a0,88
    800035d0:	45850913          	addi	s2,a0,1112
    800035d4:	a021                	j	800035dc <itrunc+0x6c>
    800035d6:	0491                	addi	s1,s1,4
    800035d8:	01248963          	beq	s1,s2,800035ea <itrunc+0x7a>
      if(a[j])
    800035dc:	408c                	lw	a1,0(s1)
    800035de:	dde5                	beqz	a1,800035d6 <itrunc+0x66>
        bfree(ip->dev, a[j]);
    800035e0:	0009a503          	lw	a0,0(s3)
    800035e4:	9fbff0ef          	jal	80002fde <bfree>
    800035e8:	b7fd                	j	800035d6 <itrunc+0x66>
    brelse(bp);
    800035ea:	8552                	mv	a0,s4
    800035ec:	907ff0ef          	jal	80002ef2 <brelse>
    bfree(ip->dev, ip->addrs[NDIRECT]);
    800035f0:	0809a583          	lw	a1,128(s3)
    800035f4:	0009a503          	lw	a0,0(s3)
    800035f8:	9e7ff0ef          	jal	80002fde <bfree>
    ip->addrs[NDIRECT] = 0;
    800035fc:	0809a023          	sw	zero,128(s3)
    80003600:	6a02                	ld	s4,0(sp)
    80003602:	b75d                	j	800035a8 <itrunc+0x38>

0000000080003604 <iput>:
{
    80003604:	1101                	addi	sp,sp,-32
    80003606:	ec06                	sd	ra,24(sp)
    80003608:	e822                	sd	s0,16(sp)
    8000360a:	e426                	sd	s1,8(sp)
    8000360c:	1000                	addi	s0,sp,32
    8000360e:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    80003610:	001fb517          	auipc	a0,0x1fb
    80003614:	04050513          	addi	a0,a0,64 # 801fe650 <itable>
    80003618:	e10fd0ef          	jal	80000c28 <acquire>
  if(ip->ref == 1 && ip->valid && ip->nlink == 0){
    8000361c:	4498                	lw	a4,8(s1)
    8000361e:	4785                	li	a5,1
    80003620:	02f70063          	beq	a4,a5,80003640 <iput+0x3c>
  ip->ref--;
    80003624:	449c                	lw	a5,8(s1)
    80003626:	37fd                	addiw	a5,a5,-1
    80003628:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    8000362a:	001fb517          	auipc	a0,0x1fb
    8000362e:	02650513          	addi	a0,a0,38 # 801fe650 <itable>
    80003632:	e8afd0ef          	jal	80000cbc <release>
}
    80003636:	60e2                	ld	ra,24(sp)
    80003638:	6442                	ld	s0,16(sp)
    8000363a:	64a2                	ld	s1,8(sp)
    8000363c:	6105                	addi	sp,sp,32
    8000363e:	8082                	ret
  if(ip->ref == 1 && ip->valid && ip->nlink == 0){
    80003640:	40bc                	lw	a5,64(s1)
    80003642:	d3ed                	beqz	a5,80003624 <iput+0x20>
    80003644:	04a49783          	lh	a5,74(s1)
    80003648:	fff1                	bnez	a5,80003624 <iput+0x20>
    8000364a:	e04a                	sd	s2,0(sp)
    acquiresleep(&ip->lock);
    8000364c:	01048793          	addi	a5,s1,16
    80003650:	893e                	mv	s2,a5
    80003652:	853e                	mv	a0,a5
    80003654:	2cf000ef          	jal	80004122 <acquiresleep>
    release(&itable.lock);
    80003658:	001fb517          	auipc	a0,0x1fb
    8000365c:	ff850513          	addi	a0,a0,-8 # 801fe650 <itable>
    80003660:	e5cfd0ef          	jal	80000cbc <release>
    itrunc(ip);
    80003664:	8526                	mv	a0,s1
    80003666:	f0bff0ef          	jal	80003570 <itrunc>
    ip->type = 0;
    8000366a:	04049223          	sh	zero,68(s1)
    iupdate(ip);
    8000366e:	8526                	mv	a0,s1
    80003670:	d5fff0ef          	jal	800033ce <iupdate>
    ip->valid = 0;
    80003674:	0404a023          	sw	zero,64(s1)
    releasesleep(&ip->lock);
    80003678:	854a                	mv	a0,s2
    8000367a:	2ef000ef          	jal	80004168 <releasesleep>
    acquire(&itable.lock);
    8000367e:	001fb517          	auipc	a0,0x1fb
    80003682:	fd250513          	addi	a0,a0,-46 # 801fe650 <itable>
    80003686:	da2fd0ef          	jal	80000c28 <acquire>
    8000368a:	6902                	ld	s2,0(sp)
    8000368c:	bf61                	j	80003624 <iput+0x20>

000000008000368e <iunlockput>:
{
    8000368e:	1101                	addi	sp,sp,-32
    80003690:	ec06                	sd	ra,24(sp)
    80003692:	e822                	sd	s0,16(sp)
    80003694:	e426                	sd	s1,8(sp)
    80003696:	1000                	addi	s0,sp,32
    80003698:	84aa                	mv	s1,a0
  iunlock(ip);
    8000369a:	e97ff0ef          	jal	80003530 <iunlock>
  iput(ip);
    8000369e:	8526                	mv	a0,s1
    800036a0:	f65ff0ef          	jal	80003604 <iput>
}
    800036a4:	60e2                	ld	ra,24(sp)
    800036a6:	6442                	ld	s0,16(sp)
    800036a8:	64a2                	ld	s1,8(sp)
    800036aa:	6105                	addi	sp,sp,32
    800036ac:	8082                	ret

00000000800036ae <ireclaim>:
  for (int inum = 1; inum < sb.ninodes; inum++) {
    800036ae:	001fb717          	auipc	a4,0x1fb
    800036b2:	f8e72703          	lw	a4,-114(a4) # 801fe63c <sb+0xc>
    800036b6:	4785                	li	a5,1
    800036b8:	0ae7fe63          	bgeu	a5,a4,80003774 <ireclaim+0xc6>
{
    800036bc:	7139                	addi	sp,sp,-64
    800036be:	fc06                	sd	ra,56(sp)
    800036c0:	f822                	sd	s0,48(sp)
    800036c2:	f426                	sd	s1,40(sp)
    800036c4:	f04a                	sd	s2,32(sp)
    800036c6:	ec4e                	sd	s3,24(sp)
    800036c8:	e852                	sd	s4,16(sp)
    800036ca:	e456                	sd	s5,8(sp)
    800036cc:	e05a                	sd	s6,0(sp)
    800036ce:	0080                	addi	s0,sp,64
    800036d0:	8aaa                	mv	s5,a0
  for (int inum = 1; inum < sb.ninodes; inum++) {
    800036d2:	84be                	mv	s1,a5
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    800036d4:	001fba17          	auipc	s4,0x1fb
    800036d8:	f5ca0a13          	addi	s4,s4,-164 # 801fe630 <sb>
      printf("ireclaim: orphaned inode %d\n", inum);
    800036dc:	00004b17          	auipc	s6,0x4
    800036e0:	f1cb0b13          	addi	s6,s6,-228 # 800075f8 <etext+0x5f8>
    800036e4:	a099                	j	8000372a <ireclaim+0x7c>
    800036e6:	85ce                	mv	a1,s3
    800036e8:	855a                	mv	a0,s6
    800036ea:	e11fc0ef          	jal	800004fa <printf>
      ip = iget(dev, inum);
    800036ee:	85ce                	mv	a1,s3
    800036f0:	8556                	mv	a0,s5
    800036f2:	b1fff0ef          	jal	80003210 <iget>
    800036f6:	89aa                	mv	s3,a0
    brelse(bp);
    800036f8:	854a                	mv	a0,s2
    800036fa:	ff8ff0ef          	jal	80002ef2 <brelse>
    if (ip) {
    800036fe:	00098f63          	beqz	s3,8000371c <ireclaim+0x6e>
      begin_op();
    80003702:	78c000ef          	jal	80003e8e <begin_op>
      ilock(ip);
    80003706:	854e                	mv	a0,s3
    80003708:	d7bff0ef          	jal	80003482 <ilock>
      iunlock(ip);
    8000370c:	854e                	mv	a0,s3
    8000370e:	e23ff0ef          	jal	80003530 <iunlock>
      iput(ip);
    80003712:	854e                	mv	a0,s3
    80003714:	ef1ff0ef          	jal	80003604 <iput>
      end_op();
    80003718:	7e6000ef          	jal	80003efe <end_op>
  for (int inum = 1; inum < sb.ninodes; inum++) {
    8000371c:	0485                	addi	s1,s1,1
    8000371e:	00ca2703          	lw	a4,12(s4)
    80003722:	0004879b          	sext.w	a5,s1
    80003726:	02e7fd63          	bgeu	a5,a4,80003760 <ireclaim+0xb2>
    8000372a:	0004899b          	sext.w	s3,s1
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    8000372e:	0044d593          	srli	a1,s1,0x4
    80003732:	018a2783          	lw	a5,24(s4)
    80003736:	9dbd                	addw	a1,a1,a5
    80003738:	8556                	mv	a0,s5
    8000373a:	eb0ff0ef          	jal	80002dea <bread>
    8000373e:	892a                	mv	s2,a0
    struct dinode *dip = (struct dinode *)bp->data + inum % IPB;
    80003740:	05850793          	addi	a5,a0,88
    80003744:	00f9f713          	andi	a4,s3,15
    80003748:	071a                	slli	a4,a4,0x6
    8000374a:	97ba                	add	a5,a5,a4
    if (dip->type != 0 && dip->nlink == 0) {  // is an orphaned inode
    8000374c:	00079703          	lh	a4,0(a5)
    80003750:	c701                	beqz	a4,80003758 <ireclaim+0xaa>
    80003752:	00679783          	lh	a5,6(a5)
    80003756:	dbc1                	beqz	a5,800036e6 <ireclaim+0x38>
    brelse(bp);
    80003758:	854a                	mv	a0,s2
    8000375a:	f98ff0ef          	jal	80002ef2 <brelse>
    if (ip) {
    8000375e:	bf7d                	j	8000371c <ireclaim+0x6e>
}
    80003760:	70e2                	ld	ra,56(sp)
    80003762:	7442                	ld	s0,48(sp)
    80003764:	74a2                	ld	s1,40(sp)
    80003766:	7902                	ld	s2,32(sp)
    80003768:	69e2                	ld	s3,24(sp)
    8000376a:	6a42                	ld	s4,16(sp)
    8000376c:	6aa2                	ld	s5,8(sp)
    8000376e:	6b02                	ld	s6,0(sp)
    80003770:	6121                	addi	sp,sp,64
    80003772:	8082                	ret
    80003774:	8082                	ret

0000000080003776 <fsinit>:
fsinit(int dev) {
    80003776:	1101                	addi	sp,sp,-32
    80003778:	ec06                	sd	ra,24(sp)
    8000377a:	e822                	sd	s0,16(sp)
    8000377c:	e426                	sd	s1,8(sp)
    8000377e:	e04a                	sd	s2,0(sp)
    80003780:	1000                	addi	s0,sp,32
    80003782:	892a                	mv	s2,a0
  bp = bread(dev, 1);
    80003784:	4585                	li	a1,1
    80003786:	e64ff0ef          	jal	80002dea <bread>
    8000378a:	84aa                	mv	s1,a0
  memmove(sb, bp->data, sizeof(*sb));
    8000378c:	02000613          	li	a2,32
    80003790:	05850593          	addi	a1,a0,88
    80003794:	001fb517          	auipc	a0,0x1fb
    80003798:	e9c50513          	addi	a0,a0,-356 # 801fe630 <sb>
    8000379c:	dbcfd0ef          	jal	80000d58 <memmove>
  brelse(bp);
    800037a0:	8526                	mv	a0,s1
    800037a2:	f50ff0ef          	jal	80002ef2 <brelse>
  if(sb.magic != FSMAGIC)
    800037a6:	001fb717          	auipc	a4,0x1fb
    800037aa:	e8a72703          	lw	a4,-374(a4) # 801fe630 <sb>
    800037ae:	102037b7          	lui	a5,0x10203
    800037b2:	04078793          	addi	a5,a5,64 # 10203040 <_entry-0x6fdfcfc0>
    800037b6:	02f71263          	bne	a4,a5,800037da <fsinit+0x64>
  initlog(dev, &sb);
    800037ba:	001fb597          	auipc	a1,0x1fb
    800037be:	e7658593          	addi	a1,a1,-394 # 801fe630 <sb>
    800037c2:	854a                	mv	a0,s2
    800037c4:	648000ef          	jal	80003e0c <initlog>
  ireclaim(dev);
    800037c8:	854a                	mv	a0,s2
    800037ca:	ee5ff0ef          	jal	800036ae <ireclaim>
}
    800037ce:	60e2                	ld	ra,24(sp)
    800037d0:	6442                	ld	s0,16(sp)
    800037d2:	64a2                	ld	s1,8(sp)
    800037d4:	6902                	ld	s2,0(sp)
    800037d6:	6105                	addi	sp,sp,32
    800037d8:	8082                	ret
    panic("invalid file system");
    800037da:	00004517          	auipc	a0,0x4
    800037de:	e3e50513          	addi	a0,a0,-450 # 80007618 <etext+0x618>
    800037e2:	842fd0ef          	jal	80000824 <panic>

00000000800037e6 <stati>:

// Copy stat information from inode.
// Caller must hold ip->lock.
void
stati(struct inode *ip, struct stat *st)
{
    800037e6:	1141                	addi	sp,sp,-16
    800037e8:	e406                	sd	ra,8(sp)
    800037ea:	e022                	sd	s0,0(sp)
    800037ec:	0800                	addi	s0,sp,16
  st->dev = ip->dev;
    800037ee:	411c                	lw	a5,0(a0)
    800037f0:	c19c                	sw	a5,0(a1)
  st->ino = ip->inum;
    800037f2:	415c                	lw	a5,4(a0)
    800037f4:	c1dc                	sw	a5,4(a1)
  st->type = ip->type;
    800037f6:	04451783          	lh	a5,68(a0)
    800037fa:	00f59423          	sh	a5,8(a1)
  st->nlink = ip->nlink;
    800037fe:	04a51783          	lh	a5,74(a0)
    80003802:	00f59523          	sh	a5,10(a1)
  st->size = ip->size;
    80003806:	04c56783          	lwu	a5,76(a0)
    8000380a:	e99c                	sd	a5,16(a1)
}
    8000380c:	60a2                	ld	ra,8(sp)
    8000380e:	6402                	ld	s0,0(sp)
    80003810:	0141                	addi	sp,sp,16
    80003812:	8082                	ret

0000000080003814 <readi>:
readi(struct inode *ip, int user_dst, uint64 dst, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if(off > ip->size || off + n < off)
    80003814:	457c                	lw	a5,76(a0)
    80003816:	0ed7e663          	bltu	a5,a3,80003902 <readi+0xee>
{
    8000381a:	7159                	addi	sp,sp,-112
    8000381c:	f486                	sd	ra,104(sp)
    8000381e:	f0a2                	sd	s0,96(sp)
    80003820:	eca6                	sd	s1,88(sp)
    80003822:	e0d2                	sd	s4,64(sp)
    80003824:	fc56                	sd	s5,56(sp)
    80003826:	f85a                	sd	s6,48(sp)
    80003828:	f45e                	sd	s7,40(sp)
    8000382a:	1880                	addi	s0,sp,112
    8000382c:	8b2a                	mv	s6,a0
    8000382e:	8bae                	mv	s7,a1
    80003830:	8a32                	mv	s4,a2
    80003832:	84b6                	mv	s1,a3
    80003834:	8aba                	mv	s5,a4
  if(off > ip->size || off + n < off)
    80003836:	9f35                	addw	a4,a4,a3
    return 0;
    80003838:	4501                	li	a0,0
  if(off > ip->size || off + n < off)
    8000383a:	0ad76b63          	bltu	a4,a3,800038f0 <readi+0xdc>
    8000383e:	e4ce                	sd	s3,72(sp)
  if(off + n > ip->size)
    80003840:	00e7f463          	bgeu	a5,a4,80003848 <readi+0x34>
    n = ip->size - off;
    80003844:	40d78abb          	subw	s5,a5,a3

  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    80003848:	080a8b63          	beqz	s5,800038de <readi+0xca>
    8000384c:	e8ca                	sd	s2,80(sp)
    8000384e:	f062                	sd	s8,32(sp)
    80003850:	ec66                	sd	s9,24(sp)
    80003852:	e86a                	sd	s10,16(sp)
    80003854:	e46e                	sd	s11,8(sp)
    80003856:	4981                	li	s3,0
    uint addr = bmap(ip, off/BSIZE);
    if(addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off%BSIZE);
    80003858:	40000c93          	li	s9,1024
    if(either_copyout(user_dst, dst, bp->data + (off % BSIZE), m) == -1) {
    8000385c:	5c7d                	li	s8,-1
    8000385e:	a80d                	j	80003890 <readi+0x7c>
    80003860:	020d1d93          	slli	s11,s10,0x20
    80003864:	020ddd93          	srli	s11,s11,0x20
    80003868:	05890613          	addi	a2,s2,88
    8000386c:	86ee                	mv	a3,s11
    8000386e:	963e                	add	a2,a2,a5
    80003870:	85d2                	mv	a1,s4
    80003872:	855e                	mv	a0,s7
    80003874:	c91fe0ef          	jal	80002504 <either_copyout>
    80003878:	05850363          	beq	a0,s8,800038be <readi+0xaa>
      brelse(bp);
      tot = -1;
      break;
    }
    brelse(bp);
    8000387c:	854a                	mv	a0,s2
    8000387e:	e74ff0ef          	jal	80002ef2 <brelse>
  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    80003882:	013d09bb          	addw	s3,s10,s3
    80003886:	009d04bb          	addw	s1,s10,s1
    8000388a:	9a6e                	add	s4,s4,s11
    8000388c:	0559f363          	bgeu	s3,s5,800038d2 <readi+0xbe>
    uint addr = bmap(ip, off/BSIZE);
    80003890:	00a4d59b          	srliw	a1,s1,0xa
    80003894:	855a                	mv	a0,s6
    80003896:	8bbff0ef          	jal	80003150 <bmap>
    8000389a:	85aa                	mv	a1,a0
    if(addr == 0)
    8000389c:	c139                	beqz	a0,800038e2 <readi+0xce>
    bp = bread(ip->dev, addr);
    8000389e:	000b2503          	lw	a0,0(s6)
    800038a2:	d48ff0ef          	jal	80002dea <bread>
    800038a6:	892a                	mv	s2,a0
    m = min(n - tot, BSIZE - off%BSIZE);
    800038a8:	3ff4f793          	andi	a5,s1,1023
    800038ac:	40fc873b          	subw	a4,s9,a5
    800038b0:	413a86bb          	subw	a3,s5,s3
    800038b4:	8d3a                	mv	s10,a4
    800038b6:	fae6f5e3          	bgeu	a3,a4,80003860 <readi+0x4c>
    800038ba:	8d36                	mv	s10,a3
    800038bc:	b755                	j	80003860 <readi+0x4c>
      brelse(bp);
    800038be:	854a                	mv	a0,s2
    800038c0:	e32ff0ef          	jal	80002ef2 <brelse>
      tot = -1;
    800038c4:	59fd                	li	s3,-1
      break;
    800038c6:	6946                	ld	s2,80(sp)
    800038c8:	7c02                	ld	s8,32(sp)
    800038ca:	6ce2                	ld	s9,24(sp)
    800038cc:	6d42                	ld	s10,16(sp)
    800038ce:	6da2                	ld	s11,8(sp)
    800038d0:	a831                	j	800038ec <readi+0xd8>
    800038d2:	6946                	ld	s2,80(sp)
    800038d4:	7c02                	ld	s8,32(sp)
    800038d6:	6ce2                	ld	s9,24(sp)
    800038d8:	6d42                	ld	s10,16(sp)
    800038da:	6da2                	ld	s11,8(sp)
    800038dc:	a801                	j	800038ec <readi+0xd8>
  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    800038de:	89d6                	mv	s3,s5
    800038e0:	a031                	j	800038ec <readi+0xd8>
    800038e2:	6946                	ld	s2,80(sp)
    800038e4:	7c02                	ld	s8,32(sp)
    800038e6:	6ce2                	ld	s9,24(sp)
    800038e8:	6d42                	ld	s10,16(sp)
    800038ea:	6da2                	ld	s11,8(sp)
  }
  return tot;
    800038ec:	854e                	mv	a0,s3
    800038ee:	69a6                	ld	s3,72(sp)
}
    800038f0:	70a6                	ld	ra,104(sp)
    800038f2:	7406                	ld	s0,96(sp)
    800038f4:	64e6                	ld	s1,88(sp)
    800038f6:	6a06                	ld	s4,64(sp)
    800038f8:	7ae2                	ld	s5,56(sp)
    800038fa:	7b42                	ld	s6,48(sp)
    800038fc:	7ba2                	ld	s7,40(sp)
    800038fe:	6165                	addi	sp,sp,112
    80003900:	8082                	ret
    return 0;
    80003902:	4501                	li	a0,0
}
    80003904:	8082                	ret

0000000080003906 <writei>:
writei(struct inode *ip, int user_src, uint64 src, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if(off > ip->size || off + n < off)
    80003906:	457c                	lw	a5,76(a0)
    80003908:	0ed7eb63          	bltu	a5,a3,800039fe <writei+0xf8>
{
    8000390c:	7159                	addi	sp,sp,-112
    8000390e:	f486                	sd	ra,104(sp)
    80003910:	f0a2                	sd	s0,96(sp)
    80003912:	e8ca                	sd	s2,80(sp)
    80003914:	e0d2                	sd	s4,64(sp)
    80003916:	fc56                	sd	s5,56(sp)
    80003918:	f85a                	sd	s6,48(sp)
    8000391a:	f45e                	sd	s7,40(sp)
    8000391c:	1880                	addi	s0,sp,112
    8000391e:	8aaa                	mv	s5,a0
    80003920:	8bae                	mv	s7,a1
    80003922:	8a32                	mv	s4,a2
    80003924:	8936                	mv	s2,a3
    80003926:	8b3a                	mv	s6,a4
  if(off > ip->size || off + n < off)
    80003928:	00e687bb          	addw	a5,a3,a4
    return -1;
  if(off + n > MAXFILE*BSIZE)
    8000392c:	00043737          	lui	a4,0x43
    80003930:	0cf76963          	bltu	a4,a5,80003a02 <writei+0xfc>
    80003934:	0cd7e763          	bltu	a5,a3,80003a02 <writei+0xfc>
    80003938:	e4ce                	sd	s3,72(sp)
    return -1;

  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    8000393a:	0a0b0a63          	beqz	s6,800039ee <writei+0xe8>
    8000393e:	eca6                	sd	s1,88(sp)
    80003940:	f062                	sd	s8,32(sp)
    80003942:	ec66                	sd	s9,24(sp)
    80003944:	e86a                	sd	s10,16(sp)
    80003946:	e46e                	sd	s11,8(sp)
    80003948:	4981                	li	s3,0
    uint addr = bmap(ip, off/BSIZE);
    if(addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off%BSIZE);
    8000394a:	40000c93          	li	s9,1024
    if(either_copyin(bp->data + (off % BSIZE), user_src, src, m) == -1) {
    8000394e:	5c7d                	li	s8,-1
    80003950:	a825                	j	80003988 <writei+0x82>
    80003952:	020d1d93          	slli	s11,s10,0x20
    80003956:	020ddd93          	srli	s11,s11,0x20
    8000395a:	05848513          	addi	a0,s1,88
    8000395e:	86ee                	mv	a3,s11
    80003960:	8652                	mv	a2,s4
    80003962:	85de                	mv	a1,s7
    80003964:	953e                	add	a0,a0,a5
    80003966:	be9fe0ef          	jal	8000254e <either_copyin>
    8000396a:	05850663          	beq	a0,s8,800039b6 <writei+0xb0>
      brelse(bp);
      break;
    }
    log_write(bp);
    8000396e:	8526                	mv	a0,s1
    80003970:	6b8000ef          	jal	80004028 <log_write>
    brelse(bp);
    80003974:	8526                	mv	a0,s1
    80003976:	d7cff0ef          	jal	80002ef2 <brelse>
  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    8000397a:	013d09bb          	addw	s3,s10,s3
    8000397e:	012d093b          	addw	s2,s10,s2
    80003982:	9a6e                	add	s4,s4,s11
    80003984:	0369fc63          	bgeu	s3,s6,800039bc <writei+0xb6>
    uint addr = bmap(ip, off/BSIZE);
    80003988:	00a9559b          	srliw	a1,s2,0xa
    8000398c:	8556                	mv	a0,s5
    8000398e:	fc2ff0ef          	jal	80003150 <bmap>
    80003992:	85aa                	mv	a1,a0
    if(addr == 0)
    80003994:	c505                	beqz	a0,800039bc <writei+0xb6>
    bp = bread(ip->dev, addr);
    80003996:	000aa503          	lw	a0,0(s5)
    8000399a:	c50ff0ef          	jal	80002dea <bread>
    8000399e:	84aa                	mv	s1,a0
    m = min(n - tot, BSIZE - off%BSIZE);
    800039a0:	3ff97793          	andi	a5,s2,1023
    800039a4:	40fc873b          	subw	a4,s9,a5
    800039a8:	413b06bb          	subw	a3,s6,s3
    800039ac:	8d3a                	mv	s10,a4
    800039ae:	fae6f2e3          	bgeu	a3,a4,80003952 <writei+0x4c>
    800039b2:	8d36                	mv	s10,a3
    800039b4:	bf79                	j	80003952 <writei+0x4c>
      brelse(bp);
    800039b6:	8526                	mv	a0,s1
    800039b8:	d3aff0ef          	jal	80002ef2 <brelse>
  }

  if(off > ip->size)
    800039bc:	04caa783          	lw	a5,76(s5)
    800039c0:	0327f963          	bgeu	a5,s2,800039f2 <writei+0xec>
    ip->size = off;
    800039c4:	052aa623          	sw	s2,76(s5)
    800039c8:	64e6                	ld	s1,88(sp)
    800039ca:	7c02                	ld	s8,32(sp)
    800039cc:	6ce2                	ld	s9,24(sp)
    800039ce:	6d42                	ld	s10,16(sp)
    800039d0:	6da2                	ld	s11,8(sp)

  // write the i-node back to disk even if the size didn't change
  // because the loop above might have called bmap() and added a new
  // block to ip->addrs[].
  iupdate(ip);
    800039d2:	8556                	mv	a0,s5
    800039d4:	9fbff0ef          	jal	800033ce <iupdate>

  return tot;
    800039d8:	854e                	mv	a0,s3
    800039da:	69a6                	ld	s3,72(sp)
}
    800039dc:	70a6                	ld	ra,104(sp)
    800039de:	7406                	ld	s0,96(sp)
    800039e0:	6946                	ld	s2,80(sp)
    800039e2:	6a06                	ld	s4,64(sp)
    800039e4:	7ae2                	ld	s5,56(sp)
    800039e6:	7b42                	ld	s6,48(sp)
    800039e8:	7ba2                	ld	s7,40(sp)
    800039ea:	6165                	addi	sp,sp,112
    800039ec:	8082                	ret
  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    800039ee:	89da                	mv	s3,s6
    800039f0:	b7cd                	j	800039d2 <writei+0xcc>
    800039f2:	64e6                	ld	s1,88(sp)
    800039f4:	7c02                	ld	s8,32(sp)
    800039f6:	6ce2                	ld	s9,24(sp)
    800039f8:	6d42                	ld	s10,16(sp)
    800039fa:	6da2                	ld	s11,8(sp)
    800039fc:	bfd9                	j	800039d2 <writei+0xcc>
    return -1;
    800039fe:	557d                	li	a0,-1
}
    80003a00:	8082                	ret
    return -1;
    80003a02:	557d                	li	a0,-1
    80003a04:	bfe1                	j	800039dc <writei+0xd6>

0000000080003a06 <namecmp>:

// Directories

int
namecmp(const char *s, const char *t)
{
    80003a06:	1141                	addi	sp,sp,-16
    80003a08:	e406                	sd	ra,8(sp)
    80003a0a:	e022                	sd	s0,0(sp)
    80003a0c:	0800                	addi	s0,sp,16
  return strncmp(s, t, DIRSIZ);
    80003a0e:	4639                	li	a2,14
    80003a10:	bbcfd0ef          	jal	80000dcc <strncmp>
}
    80003a14:	60a2                	ld	ra,8(sp)
    80003a16:	6402                	ld	s0,0(sp)
    80003a18:	0141                	addi	sp,sp,16
    80003a1a:	8082                	ret

0000000080003a1c <dirlookup>:

// Look for a directory entry in a directory.
// If found, set *poff to byte offset of entry.
struct inode*
dirlookup(struct inode *dp, char *name, uint *poff)
{
    80003a1c:	711d                	addi	sp,sp,-96
    80003a1e:	ec86                	sd	ra,88(sp)
    80003a20:	e8a2                	sd	s0,80(sp)
    80003a22:	e4a6                	sd	s1,72(sp)
    80003a24:	e0ca                	sd	s2,64(sp)
    80003a26:	fc4e                	sd	s3,56(sp)
    80003a28:	f852                	sd	s4,48(sp)
    80003a2a:	f456                	sd	s5,40(sp)
    80003a2c:	f05a                	sd	s6,32(sp)
    80003a2e:	ec5e                	sd	s7,24(sp)
    80003a30:	1080                	addi	s0,sp,96
  uint off, inum;
  struct dirent de;

  if(dp->type != T_DIR)
    80003a32:	04451703          	lh	a4,68(a0)
    80003a36:	4785                	li	a5,1
    80003a38:	00f71f63          	bne	a4,a5,80003a56 <dirlookup+0x3a>
    80003a3c:	892a                	mv	s2,a0
    80003a3e:	8aae                	mv	s5,a1
    80003a40:	8bb2                	mv	s7,a2
    panic("dirlookup not DIR");

  for(off = 0; off < dp->size; off += sizeof(de)){
    80003a42:	457c                	lw	a5,76(a0)
    80003a44:	4481                	li	s1,0
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003a46:	fa040a13          	addi	s4,s0,-96
    80003a4a:	49c1                	li	s3,16
      panic("dirlookup read");
    if(de.inum == 0)
      continue;
    if(namecmp(name, de.name) == 0){
    80003a4c:	fa240b13          	addi	s6,s0,-94
      inum = de.inum;
      return iget(dp->dev, inum);
    }
  }

  return 0;
    80003a50:	4501                	li	a0,0
  for(off = 0; off < dp->size; off += sizeof(de)){
    80003a52:	e39d                	bnez	a5,80003a78 <dirlookup+0x5c>
    80003a54:	a8b9                	j	80003ab2 <dirlookup+0x96>
    panic("dirlookup not DIR");
    80003a56:	00004517          	auipc	a0,0x4
    80003a5a:	bda50513          	addi	a0,a0,-1062 # 80007630 <etext+0x630>
    80003a5e:	dc7fc0ef          	jal	80000824 <panic>
      panic("dirlookup read");
    80003a62:	00004517          	auipc	a0,0x4
    80003a66:	be650513          	addi	a0,a0,-1050 # 80007648 <etext+0x648>
    80003a6a:	dbbfc0ef          	jal	80000824 <panic>
  for(off = 0; off < dp->size; off += sizeof(de)){
    80003a6e:	24c1                	addiw	s1,s1,16
    80003a70:	04c92783          	lw	a5,76(s2)
    80003a74:	02f4fe63          	bgeu	s1,a5,80003ab0 <dirlookup+0x94>
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003a78:	874e                	mv	a4,s3
    80003a7a:	86a6                	mv	a3,s1
    80003a7c:	8652                	mv	a2,s4
    80003a7e:	4581                	li	a1,0
    80003a80:	854a                	mv	a0,s2
    80003a82:	d93ff0ef          	jal	80003814 <readi>
    80003a86:	fd351ee3          	bne	a0,s3,80003a62 <dirlookup+0x46>
    if(de.inum == 0)
    80003a8a:	fa045783          	lhu	a5,-96(s0)
    80003a8e:	d3e5                	beqz	a5,80003a6e <dirlookup+0x52>
    if(namecmp(name, de.name) == 0){
    80003a90:	85da                	mv	a1,s6
    80003a92:	8556                	mv	a0,s5
    80003a94:	f73ff0ef          	jal	80003a06 <namecmp>
    80003a98:	f979                	bnez	a0,80003a6e <dirlookup+0x52>
      if(poff)
    80003a9a:	000b8463          	beqz	s7,80003aa2 <dirlookup+0x86>
        *poff = off;
    80003a9e:	009ba023          	sw	s1,0(s7)
      return iget(dp->dev, inum);
    80003aa2:	fa045583          	lhu	a1,-96(s0)
    80003aa6:	00092503          	lw	a0,0(s2)
    80003aaa:	f66ff0ef          	jal	80003210 <iget>
    80003aae:	a011                	j	80003ab2 <dirlookup+0x96>
  return 0;
    80003ab0:	4501                	li	a0,0
}
    80003ab2:	60e6                	ld	ra,88(sp)
    80003ab4:	6446                	ld	s0,80(sp)
    80003ab6:	64a6                	ld	s1,72(sp)
    80003ab8:	6906                	ld	s2,64(sp)
    80003aba:	79e2                	ld	s3,56(sp)
    80003abc:	7a42                	ld	s4,48(sp)
    80003abe:	7aa2                	ld	s5,40(sp)
    80003ac0:	7b02                	ld	s6,32(sp)
    80003ac2:	6be2                	ld	s7,24(sp)
    80003ac4:	6125                	addi	sp,sp,96
    80003ac6:	8082                	ret

0000000080003ac8 <namex>:
// If parent != 0, return the inode for the parent and copy the final
// path element into name, which must have room for DIRSIZ bytes.
// Must be called inside a transaction since it calls iput().
static struct inode*
namex(char *path, int nameiparent, char *name)
{
    80003ac8:	711d                	addi	sp,sp,-96
    80003aca:	ec86                	sd	ra,88(sp)
    80003acc:	e8a2                	sd	s0,80(sp)
    80003ace:	e4a6                	sd	s1,72(sp)
    80003ad0:	e0ca                	sd	s2,64(sp)
    80003ad2:	fc4e                	sd	s3,56(sp)
    80003ad4:	f852                	sd	s4,48(sp)
    80003ad6:	f456                	sd	s5,40(sp)
    80003ad8:	f05a                	sd	s6,32(sp)
    80003ada:	ec5e                	sd	s7,24(sp)
    80003adc:	e862                	sd	s8,16(sp)
    80003ade:	e466                	sd	s9,8(sp)
    80003ae0:	e06a                	sd	s10,0(sp)
    80003ae2:	1080                	addi	s0,sp,96
    80003ae4:	84aa                	mv	s1,a0
    80003ae6:	8b2e                	mv	s6,a1
    80003ae8:	8ab2                	mv	s5,a2
  struct inode *ip, *next;

  if(*path == '/')
    80003aea:	00054703          	lbu	a4,0(a0)
    80003aee:	02f00793          	li	a5,47
    80003af2:	00f70f63          	beq	a4,a5,80003b10 <namex+0x48>
    ip = iget(ROOTDEV, ROOTINO);
  else
    ip = idup(myproc()->cwd);
    80003af6:	87efe0ef          	jal	80001b74 <myproc>
    80003afa:	15053503          	ld	a0,336(a0)
    80003afe:	94fff0ef          	jal	8000344c <idup>
    80003b02:	8a2a                	mv	s4,a0
  while(*path == '/')
    80003b04:	02f00993          	li	s3,47
  if(len >= DIRSIZ)
    80003b08:	4c35                	li	s8,13
    memmove(name, s, DIRSIZ);
    80003b0a:	4cb9                	li	s9,14

  while((path = skipelem(path, name)) != 0){
    ilock(ip);
    if(ip->type != T_DIR){
    80003b0c:	4b85                	li	s7,1
    80003b0e:	a879                	j	80003bac <namex+0xe4>
    ip = iget(ROOTDEV, ROOTINO);
    80003b10:	4585                	li	a1,1
    80003b12:	852e                	mv	a0,a1
    80003b14:	efcff0ef          	jal	80003210 <iget>
    80003b18:	8a2a                	mv	s4,a0
    80003b1a:	b7ed                	j	80003b04 <namex+0x3c>
      iunlockput(ip);
    80003b1c:	8552                	mv	a0,s4
    80003b1e:	b71ff0ef          	jal	8000368e <iunlockput>
      return 0;
    80003b22:	4a01                	li	s4,0
  if(nameiparent){
    iput(ip);
    return 0;
  }
  return ip;
}
    80003b24:	8552                	mv	a0,s4
    80003b26:	60e6                	ld	ra,88(sp)
    80003b28:	6446                	ld	s0,80(sp)
    80003b2a:	64a6                	ld	s1,72(sp)
    80003b2c:	6906                	ld	s2,64(sp)
    80003b2e:	79e2                	ld	s3,56(sp)
    80003b30:	7a42                	ld	s4,48(sp)
    80003b32:	7aa2                	ld	s5,40(sp)
    80003b34:	7b02                	ld	s6,32(sp)
    80003b36:	6be2                	ld	s7,24(sp)
    80003b38:	6c42                	ld	s8,16(sp)
    80003b3a:	6ca2                	ld	s9,8(sp)
    80003b3c:	6d02                	ld	s10,0(sp)
    80003b3e:	6125                	addi	sp,sp,96
    80003b40:	8082                	ret
      iunlock(ip);
    80003b42:	8552                	mv	a0,s4
    80003b44:	9edff0ef          	jal	80003530 <iunlock>
      return ip;
    80003b48:	bff1                	j	80003b24 <namex+0x5c>
      iunlockput(ip);
    80003b4a:	8552                	mv	a0,s4
    80003b4c:	b43ff0ef          	jal	8000368e <iunlockput>
      return 0;
    80003b50:	8a4a                	mv	s4,s2
    80003b52:	bfc9                	j	80003b24 <namex+0x5c>
  len = path - s;
    80003b54:	40990633          	sub	a2,s2,s1
    80003b58:	00060d1b          	sext.w	s10,a2
  if(len >= DIRSIZ)
    80003b5c:	09ac5463          	bge	s8,s10,80003be4 <namex+0x11c>
    memmove(name, s, DIRSIZ);
    80003b60:	8666                	mv	a2,s9
    80003b62:	85a6                	mv	a1,s1
    80003b64:	8556                	mv	a0,s5
    80003b66:	9f2fd0ef          	jal	80000d58 <memmove>
    80003b6a:	84ca                	mv	s1,s2
  while(*path == '/')
    80003b6c:	0004c783          	lbu	a5,0(s1)
    80003b70:	01379763          	bne	a5,s3,80003b7e <namex+0xb6>
    path++;
    80003b74:	0485                	addi	s1,s1,1
  while(*path == '/')
    80003b76:	0004c783          	lbu	a5,0(s1)
    80003b7a:	ff378de3          	beq	a5,s3,80003b74 <namex+0xac>
    ilock(ip);
    80003b7e:	8552                	mv	a0,s4
    80003b80:	903ff0ef          	jal	80003482 <ilock>
    if(ip->type != T_DIR){
    80003b84:	044a1783          	lh	a5,68(s4)
    80003b88:	f9779ae3          	bne	a5,s7,80003b1c <namex+0x54>
    if(nameiparent && *path == '\0'){
    80003b8c:	000b0563          	beqz	s6,80003b96 <namex+0xce>
    80003b90:	0004c783          	lbu	a5,0(s1)
    80003b94:	d7dd                	beqz	a5,80003b42 <namex+0x7a>
    if((next = dirlookup(ip, name, 0)) == 0){
    80003b96:	4601                	li	a2,0
    80003b98:	85d6                	mv	a1,s5
    80003b9a:	8552                	mv	a0,s4
    80003b9c:	e81ff0ef          	jal	80003a1c <dirlookup>
    80003ba0:	892a                	mv	s2,a0
    80003ba2:	d545                	beqz	a0,80003b4a <namex+0x82>
    iunlockput(ip);
    80003ba4:	8552                	mv	a0,s4
    80003ba6:	ae9ff0ef          	jal	8000368e <iunlockput>
    ip = next;
    80003baa:	8a4a                	mv	s4,s2
  while(*path == '/')
    80003bac:	0004c783          	lbu	a5,0(s1)
    80003bb0:	01379763          	bne	a5,s3,80003bbe <namex+0xf6>
    path++;
    80003bb4:	0485                	addi	s1,s1,1
  while(*path == '/')
    80003bb6:	0004c783          	lbu	a5,0(s1)
    80003bba:	ff378de3          	beq	a5,s3,80003bb4 <namex+0xec>
  if(*path == 0)
    80003bbe:	cf8d                	beqz	a5,80003bf8 <namex+0x130>
  while(*path != '/' && *path != 0)
    80003bc0:	0004c783          	lbu	a5,0(s1)
    80003bc4:	fd178713          	addi	a4,a5,-47
    80003bc8:	cb19                	beqz	a4,80003bde <namex+0x116>
    80003bca:	cb91                	beqz	a5,80003bde <namex+0x116>
    80003bcc:	8926                	mv	s2,s1
    path++;
    80003bce:	0905                	addi	s2,s2,1
  while(*path != '/' && *path != 0)
    80003bd0:	00094783          	lbu	a5,0(s2)
    80003bd4:	fd178713          	addi	a4,a5,-47
    80003bd8:	df35                	beqz	a4,80003b54 <namex+0x8c>
    80003bda:	fbf5                	bnez	a5,80003bce <namex+0x106>
    80003bdc:	bfa5                	j	80003b54 <namex+0x8c>
    80003bde:	8926                	mv	s2,s1
  len = path - s;
    80003be0:	4d01                	li	s10,0
    80003be2:	4601                	li	a2,0
    memmove(name, s, len);
    80003be4:	2601                	sext.w	a2,a2
    80003be6:	85a6                	mv	a1,s1
    80003be8:	8556                	mv	a0,s5
    80003bea:	96efd0ef          	jal	80000d58 <memmove>
    name[len] = 0;
    80003bee:	9d56                	add	s10,s10,s5
    80003bf0:	000d0023          	sb	zero,0(s10) # fffffffffffff000 <end+0xffffffff7fdfdcc8>
    80003bf4:	84ca                	mv	s1,s2
    80003bf6:	bf9d                	j	80003b6c <namex+0xa4>
  if(nameiparent){
    80003bf8:	f20b06e3          	beqz	s6,80003b24 <namex+0x5c>
    iput(ip);
    80003bfc:	8552                	mv	a0,s4
    80003bfe:	a07ff0ef          	jal	80003604 <iput>
    return 0;
    80003c02:	4a01                	li	s4,0
    80003c04:	b705                	j	80003b24 <namex+0x5c>

0000000080003c06 <dirlink>:
{
    80003c06:	715d                	addi	sp,sp,-80
    80003c08:	e486                	sd	ra,72(sp)
    80003c0a:	e0a2                	sd	s0,64(sp)
    80003c0c:	f84a                	sd	s2,48(sp)
    80003c0e:	ec56                	sd	s5,24(sp)
    80003c10:	e85a                	sd	s6,16(sp)
    80003c12:	0880                	addi	s0,sp,80
    80003c14:	892a                	mv	s2,a0
    80003c16:	8aae                	mv	s5,a1
    80003c18:	8b32                	mv	s6,a2
  if((ip = dirlookup(dp, name, 0)) != 0){
    80003c1a:	4601                	li	a2,0
    80003c1c:	e01ff0ef          	jal	80003a1c <dirlookup>
    80003c20:	ed1d                	bnez	a0,80003c5e <dirlink+0x58>
    80003c22:	fc26                	sd	s1,56(sp)
  for(off = 0; off < dp->size; off += sizeof(de)){
    80003c24:	04c92483          	lw	s1,76(s2)
    80003c28:	c4b9                	beqz	s1,80003c76 <dirlink+0x70>
    80003c2a:	f44e                	sd	s3,40(sp)
    80003c2c:	f052                	sd	s4,32(sp)
    80003c2e:	4481                	li	s1,0
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003c30:	fb040a13          	addi	s4,s0,-80
    80003c34:	49c1                	li	s3,16
    80003c36:	874e                	mv	a4,s3
    80003c38:	86a6                	mv	a3,s1
    80003c3a:	8652                	mv	a2,s4
    80003c3c:	4581                	li	a1,0
    80003c3e:	854a                	mv	a0,s2
    80003c40:	bd5ff0ef          	jal	80003814 <readi>
    80003c44:	03351163          	bne	a0,s3,80003c66 <dirlink+0x60>
    if(de.inum == 0)
    80003c48:	fb045783          	lhu	a5,-80(s0)
    80003c4c:	c39d                	beqz	a5,80003c72 <dirlink+0x6c>
  for(off = 0; off < dp->size; off += sizeof(de)){
    80003c4e:	24c1                	addiw	s1,s1,16
    80003c50:	04c92783          	lw	a5,76(s2)
    80003c54:	fef4e1e3          	bltu	s1,a5,80003c36 <dirlink+0x30>
    80003c58:	79a2                	ld	s3,40(sp)
    80003c5a:	7a02                	ld	s4,32(sp)
    80003c5c:	a829                	j	80003c76 <dirlink+0x70>
    iput(ip);
    80003c5e:	9a7ff0ef          	jal	80003604 <iput>
    return -1;
    80003c62:	557d                	li	a0,-1
    80003c64:	a83d                	j	80003ca2 <dirlink+0x9c>
      panic("dirlink read");
    80003c66:	00004517          	auipc	a0,0x4
    80003c6a:	9f250513          	addi	a0,a0,-1550 # 80007658 <etext+0x658>
    80003c6e:	bb7fc0ef          	jal	80000824 <panic>
    80003c72:	79a2                	ld	s3,40(sp)
    80003c74:	7a02                	ld	s4,32(sp)
  strncpy(de.name, name, DIRSIZ);
    80003c76:	4639                	li	a2,14
    80003c78:	85d6                	mv	a1,s5
    80003c7a:	fb240513          	addi	a0,s0,-78
    80003c7e:	988fd0ef          	jal	80000e06 <strncpy>
  de.inum = inum;
    80003c82:	fb641823          	sh	s6,-80(s0)
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003c86:	4741                	li	a4,16
    80003c88:	86a6                	mv	a3,s1
    80003c8a:	fb040613          	addi	a2,s0,-80
    80003c8e:	4581                	li	a1,0
    80003c90:	854a                	mv	a0,s2
    80003c92:	c75ff0ef          	jal	80003906 <writei>
    80003c96:	1541                	addi	a0,a0,-16
    80003c98:	00a03533          	snez	a0,a0
    80003c9c:	40a0053b          	negw	a0,a0
    80003ca0:	74e2                	ld	s1,56(sp)
}
    80003ca2:	60a6                	ld	ra,72(sp)
    80003ca4:	6406                	ld	s0,64(sp)
    80003ca6:	7942                	ld	s2,48(sp)
    80003ca8:	6ae2                	ld	s5,24(sp)
    80003caa:	6b42                	ld	s6,16(sp)
    80003cac:	6161                	addi	sp,sp,80
    80003cae:	8082                	ret

0000000080003cb0 <namei>:

struct inode*
namei(char *path)
{
    80003cb0:	1101                	addi	sp,sp,-32
    80003cb2:	ec06                	sd	ra,24(sp)
    80003cb4:	e822                	sd	s0,16(sp)
    80003cb6:	1000                	addi	s0,sp,32
  char name[DIRSIZ];
  return namex(path, 0, name);
    80003cb8:	fe040613          	addi	a2,s0,-32
    80003cbc:	4581                	li	a1,0
    80003cbe:	e0bff0ef          	jal	80003ac8 <namex>
}
    80003cc2:	60e2                	ld	ra,24(sp)
    80003cc4:	6442                	ld	s0,16(sp)
    80003cc6:	6105                	addi	sp,sp,32
    80003cc8:	8082                	ret

0000000080003cca <nameiparent>:

struct inode*
nameiparent(char *path, char *name)
{
    80003cca:	1141                	addi	sp,sp,-16
    80003ccc:	e406                	sd	ra,8(sp)
    80003cce:	e022                	sd	s0,0(sp)
    80003cd0:	0800                	addi	s0,sp,16
    80003cd2:	862e                	mv	a2,a1
  return namex(path, 1, name);
    80003cd4:	4585                	li	a1,1
    80003cd6:	df3ff0ef          	jal	80003ac8 <namex>
}
    80003cda:	60a2                	ld	ra,8(sp)
    80003cdc:	6402                	ld	s0,0(sp)
    80003cde:	0141                	addi	sp,sp,16
    80003ce0:	8082                	ret

0000000080003ce2 <write_head>:
// Write in-memory log header to disk.
// This is the true point at which the
// current transaction commits.
static void
write_head(void)
{
    80003ce2:	1101                	addi	sp,sp,-32
    80003ce4:	ec06                	sd	ra,24(sp)
    80003ce6:	e822                	sd	s0,16(sp)
    80003ce8:	e426                	sd	s1,8(sp)
    80003cea:	e04a                	sd	s2,0(sp)
    80003cec:	1000                	addi	s0,sp,32
  struct buf *buf = bread(log.dev, log.start);
    80003cee:	001fc917          	auipc	s2,0x1fc
    80003cf2:	40a90913          	addi	s2,s2,1034 # 802000f8 <log>
    80003cf6:	01892583          	lw	a1,24(s2)
    80003cfa:	02492503          	lw	a0,36(s2)
    80003cfe:	8ecff0ef          	jal	80002dea <bread>
    80003d02:	84aa                	mv	s1,a0
  struct logheader *hb = (struct logheader *) (buf->data);
  int i;
  hb->n = log.lh.n;
    80003d04:	02892603          	lw	a2,40(s2)
    80003d08:	cd30                	sw	a2,88(a0)
  for (i = 0; i < log.lh.n; i++) {
    80003d0a:	00c05f63          	blez	a2,80003d28 <write_head+0x46>
    80003d0e:	001fc717          	auipc	a4,0x1fc
    80003d12:	41670713          	addi	a4,a4,1046 # 80200124 <log+0x2c>
    80003d16:	87aa                	mv	a5,a0
    80003d18:	060a                	slli	a2,a2,0x2
    80003d1a:	962a                	add	a2,a2,a0
    hb->block[i] = log.lh.block[i];
    80003d1c:	4314                	lw	a3,0(a4)
    80003d1e:	cff4                	sw	a3,92(a5)
  for (i = 0; i < log.lh.n; i++) {
    80003d20:	0711                	addi	a4,a4,4
    80003d22:	0791                	addi	a5,a5,4
    80003d24:	fec79ce3          	bne	a5,a2,80003d1c <write_head+0x3a>
  }
  bwrite(buf);
    80003d28:	8526                	mv	a0,s1
    80003d2a:	996ff0ef          	jal	80002ec0 <bwrite>
  brelse(buf);
    80003d2e:	8526                	mv	a0,s1
    80003d30:	9c2ff0ef          	jal	80002ef2 <brelse>
}
    80003d34:	60e2                	ld	ra,24(sp)
    80003d36:	6442                	ld	s0,16(sp)
    80003d38:	64a2                	ld	s1,8(sp)
    80003d3a:	6902                	ld	s2,0(sp)
    80003d3c:	6105                	addi	sp,sp,32
    80003d3e:	8082                	ret

0000000080003d40 <install_trans>:
  for (tail = 0; tail < log.lh.n; tail++) {
    80003d40:	001fc797          	auipc	a5,0x1fc
    80003d44:	3e07a783          	lw	a5,992(a5) # 80200120 <log+0x28>
    80003d48:	0cf05163          	blez	a5,80003e0a <install_trans+0xca>
{
    80003d4c:	715d                	addi	sp,sp,-80
    80003d4e:	e486                	sd	ra,72(sp)
    80003d50:	e0a2                	sd	s0,64(sp)
    80003d52:	fc26                	sd	s1,56(sp)
    80003d54:	f84a                	sd	s2,48(sp)
    80003d56:	f44e                	sd	s3,40(sp)
    80003d58:	f052                	sd	s4,32(sp)
    80003d5a:	ec56                	sd	s5,24(sp)
    80003d5c:	e85a                	sd	s6,16(sp)
    80003d5e:	e45e                	sd	s7,8(sp)
    80003d60:	e062                	sd	s8,0(sp)
    80003d62:	0880                	addi	s0,sp,80
    80003d64:	8b2a                	mv	s6,a0
    80003d66:	001fca97          	auipc	s5,0x1fc
    80003d6a:	3bea8a93          	addi	s5,s5,958 # 80200124 <log+0x2c>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003d6e:	4981                	li	s3,0
      printf("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    80003d70:	00004c17          	auipc	s8,0x4
    80003d74:	8f8c0c13          	addi	s8,s8,-1800 # 80007668 <etext+0x668>
    struct buf *lbuf = bread(log.dev, log.start+tail+1); // read log block
    80003d78:	001fca17          	auipc	s4,0x1fc
    80003d7c:	380a0a13          	addi	s4,s4,896 # 802000f8 <log>
    memmove(dbuf->data, lbuf->data, BSIZE);  // copy block to dst
    80003d80:	40000b93          	li	s7,1024
    80003d84:	a025                	j	80003dac <install_trans+0x6c>
      printf("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    80003d86:	000aa603          	lw	a2,0(s5)
    80003d8a:	85ce                	mv	a1,s3
    80003d8c:	8562                	mv	a0,s8
    80003d8e:	f6cfc0ef          	jal	800004fa <printf>
    80003d92:	a839                	j	80003db0 <install_trans+0x70>
    brelse(lbuf);
    80003d94:	854a                	mv	a0,s2
    80003d96:	95cff0ef          	jal	80002ef2 <brelse>
    brelse(dbuf);
    80003d9a:	8526                	mv	a0,s1
    80003d9c:	956ff0ef          	jal	80002ef2 <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003da0:	2985                	addiw	s3,s3,1
    80003da2:	0a91                	addi	s5,s5,4
    80003da4:	028a2783          	lw	a5,40(s4)
    80003da8:	04f9d563          	bge	s3,a5,80003df2 <install_trans+0xb2>
    if(recovering) {
    80003dac:	fc0b1de3          	bnez	s6,80003d86 <install_trans+0x46>
    struct buf *lbuf = bread(log.dev, log.start+tail+1); // read log block
    80003db0:	018a2583          	lw	a1,24(s4)
    80003db4:	013585bb          	addw	a1,a1,s3
    80003db8:	2585                	addiw	a1,a1,1
    80003dba:	024a2503          	lw	a0,36(s4)
    80003dbe:	82cff0ef          	jal	80002dea <bread>
    80003dc2:	892a                	mv	s2,a0
    struct buf *dbuf = bread(log.dev, log.lh.block[tail]); // read dst
    80003dc4:	000aa583          	lw	a1,0(s5)
    80003dc8:	024a2503          	lw	a0,36(s4)
    80003dcc:	81eff0ef          	jal	80002dea <bread>
    80003dd0:	84aa                	mv	s1,a0
    memmove(dbuf->data, lbuf->data, BSIZE);  // copy block to dst
    80003dd2:	865e                	mv	a2,s7
    80003dd4:	05890593          	addi	a1,s2,88
    80003dd8:	05850513          	addi	a0,a0,88
    80003ddc:	f7dfc0ef          	jal	80000d58 <memmove>
    bwrite(dbuf);  // write dst to disk
    80003de0:	8526                	mv	a0,s1
    80003de2:	8deff0ef          	jal	80002ec0 <bwrite>
    if(recovering == 0)
    80003de6:	fa0b17e3          	bnez	s6,80003d94 <install_trans+0x54>
      bunpin(dbuf);
    80003dea:	8526                	mv	a0,s1
    80003dec:	9beff0ef          	jal	80002faa <bunpin>
    80003df0:	b755                	j	80003d94 <install_trans+0x54>
}
    80003df2:	60a6                	ld	ra,72(sp)
    80003df4:	6406                	ld	s0,64(sp)
    80003df6:	74e2                	ld	s1,56(sp)
    80003df8:	7942                	ld	s2,48(sp)
    80003dfa:	79a2                	ld	s3,40(sp)
    80003dfc:	7a02                	ld	s4,32(sp)
    80003dfe:	6ae2                	ld	s5,24(sp)
    80003e00:	6b42                	ld	s6,16(sp)
    80003e02:	6ba2                	ld	s7,8(sp)
    80003e04:	6c02                	ld	s8,0(sp)
    80003e06:	6161                	addi	sp,sp,80
    80003e08:	8082                	ret
    80003e0a:	8082                	ret

0000000080003e0c <initlog>:
{
    80003e0c:	7179                	addi	sp,sp,-48
    80003e0e:	f406                	sd	ra,40(sp)
    80003e10:	f022                	sd	s0,32(sp)
    80003e12:	ec26                	sd	s1,24(sp)
    80003e14:	e84a                	sd	s2,16(sp)
    80003e16:	e44e                	sd	s3,8(sp)
    80003e18:	1800                	addi	s0,sp,48
    80003e1a:	84aa                	mv	s1,a0
    80003e1c:	89ae                	mv	s3,a1
  initlock(&log.lock, "log");
    80003e1e:	001fc917          	auipc	s2,0x1fc
    80003e22:	2da90913          	addi	s2,s2,730 # 802000f8 <log>
    80003e26:	00004597          	auipc	a1,0x4
    80003e2a:	86258593          	addi	a1,a1,-1950 # 80007688 <etext+0x688>
    80003e2e:	854a                	mv	a0,s2
    80003e30:	d6ffc0ef          	jal	80000b9e <initlock>
  log.start = sb->logstart;
    80003e34:	0149a583          	lw	a1,20(s3)
    80003e38:	00b92c23          	sw	a1,24(s2)
  log.dev = dev;
    80003e3c:	02992223          	sw	s1,36(s2)
  struct buf *buf = bread(log.dev, log.start);
    80003e40:	8526                	mv	a0,s1
    80003e42:	fa9fe0ef          	jal	80002dea <bread>
  log.lh.n = lh->n;
    80003e46:	4d30                	lw	a2,88(a0)
    80003e48:	02c92423          	sw	a2,40(s2)
  for (i = 0; i < log.lh.n; i++) {
    80003e4c:	00c05f63          	blez	a2,80003e6a <initlog+0x5e>
    80003e50:	87aa                	mv	a5,a0
    80003e52:	001fc717          	auipc	a4,0x1fc
    80003e56:	2d270713          	addi	a4,a4,722 # 80200124 <log+0x2c>
    80003e5a:	060a                	slli	a2,a2,0x2
    80003e5c:	962a                	add	a2,a2,a0
    log.lh.block[i] = lh->block[i];
    80003e5e:	4ff4                	lw	a3,92(a5)
    80003e60:	c314                	sw	a3,0(a4)
  for (i = 0; i < log.lh.n; i++) {
    80003e62:	0791                	addi	a5,a5,4
    80003e64:	0711                	addi	a4,a4,4
    80003e66:	fec79ce3          	bne	a5,a2,80003e5e <initlog+0x52>
  brelse(buf);
    80003e6a:	888ff0ef          	jal	80002ef2 <brelse>

static void
recover_from_log(void)
{
  read_head();
  install_trans(1); // if committed, copy from log to disk
    80003e6e:	4505                	li	a0,1
    80003e70:	ed1ff0ef          	jal	80003d40 <install_trans>
  log.lh.n = 0;
    80003e74:	001fc797          	auipc	a5,0x1fc
    80003e78:	2a07a623          	sw	zero,684(a5) # 80200120 <log+0x28>
  write_head(); // clear the log
    80003e7c:	e67ff0ef          	jal	80003ce2 <write_head>
}
    80003e80:	70a2                	ld	ra,40(sp)
    80003e82:	7402                	ld	s0,32(sp)
    80003e84:	64e2                	ld	s1,24(sp)
    80003e86:	6942                	ld	s2,16(sp)
    80003e88:	69a2                	ld	s3,8(sp)
    80003e8a:	6145                	addi	sp,sp,48
    80003e8c:	8082                	ret

0000000080003e8e <begin_op>:
}

// called at the start of each FS system call.
void
begin_op(void)
{
    80003e8e:	1101                	addi	sp,sp,-32
    80003e90:	ec06                	sd	ra,24(sp)
    80003e92:	e822                	sd	s0,16(sp)
    80003e94:	e426                	sd	s1,8(sp)
    80003e96:	e04a                	sd	s2,0(sp)
    80003e98:	1000                	addi	s0,sp,32
  acquire(&log.lock);
    80003e9a:	001fc517          	auipc	a0,0x1fc
    80003e9e:	25e50513          	addi	a0,a0,606 # 802000f8 <log>
    80003ea2:	d87fc0ef          	jal	80000c28 <acquire>
  while(1){
    if(log.committing){
    80003ea6:	001fc497          	auipc	s1,0x1fc
    80003eaa:	25248493          	addi	s1,s1,594 # 802000f8 <log>
      sleep(&log, &log.lock);
    } else if(log.lh.n + (log.outstanding+1)*MAXOPBLOCKS > LOGBLOCKS){
    80003eae:	4979                	li	s2,30
    80003eb0:	a029                	j	80003eba <begin_op+0x2c>
      sleep(&log, &log.lock);
    80003eb2:	85a6                	mv	a1,s1
    80003eb4:	8526                	mv	a0,s1
    80003eb6:	adafe0ef          	jal	80002190 <sleep>
    if(log.committing){
    80003eba:	509c                	lw	a5,32(s1)
    80003ebc:	fbfd                	bnez	a5,80003eb2 <begin_op+0x24>
    } else if(log.lh.n + (log.outstanding+1)*MAXOPBLOCKS > LOGBLOCKS){
    80003ebe:	4cd8                	lw	a4,28(s1)
    80003ec0:	2705                	addiw	a4,a4,1
    80003ec2:	0027179b          	slliw	a5,a4,0x2
    80003ec6:	9fb9                	addw	a5,a5,a4
    80003ec8:	0017979b          	slliw	a5,a5,0x1
    80003ecc:	5494                	lw	a3,40(s1)
    80003ece:	9fb5                	addw	a5,a5,a3
    80003ed0:	00f95763          	bge	s2,a5,80003ede <begin_op+0x50>
      // this op might exhaust log space; wait for commit.
      sleep(&log, &log.lock);
    80003ed4:	85a6                	mv	a1,s1
    80003ed6:	8526                	mv	a0,s1
    80003ed8:	ab8fe0ef          	jal	80002190 <sleep>
    80003edc:	bff9                	j	80003eba <begin_op+0x2c>
    } else {
      log.outstanding += 1;
    80003ede:	001fc797          	auipc	a5,0x1fc
    80003ee2:	22e7ab23          	sw	a4,566(a5) # 80200114 <log+0x1c>
      release(&log.lock);
    80003ee6:	001fc517          	auipc	a0,0x1fc
    80003eea:	21250513          	addi	a0,a0,530 # 802000f8 <log>
    80003eee:	dcffc0ef          	jal	80000cbc <release>
      break;
    }
  }
}
    80003ef2:	60e2                	ld	ra,24(sp)
    80003ef4:	6442                	ld	s0,16(sp)
    80003ef6:	64a2                	ld	s1,8(sp)
    80003ef8:	6902                	ld	s2,0(sp)
    80003efa:	6105                	addi	sp,sp,32
    80003efc:	8082                	ret

0000000080003efe <end_op>:

// called at the end of each FS system call.
// commits if this was the last outstanding operation.
void
end_op(void)
{
    80003efe:	7139                	addi	sp,sp,-64
    80003f00:	fc06                	sd	ra,56(sp)
    80003f02:	f822                	sd	s0,48(sp)
    80003f04:	f426                	sd	s1,40(sp)
    80003f06:	f04a                	sd	s2,32(sp)
    80003f08:	0080                	addi	s0,sp,64
  int do_commit = 0;

  acquire(&log.lock);
    80003f0a:	001fc497          	auipc	s1,0x1fc
    80003f0e:	1ee48493          	addi	s1,s1,494 # 802000f8 <log>
    80003f12:	8526                	mv	a0,s1
    80003f14:	d15fc0ef          	jal	80000c28 <acquire>
  log.outstanding -= 1;
    80003f18:	4cdc                	lw	a5,28(s1)
    80003f1a:	37fd                	addiw	a5,a5,-1
    80003f1c:	893e                	mv	s2,a5
    80003f1e:	ccdc                	sw	a5,28(s1)
  if(log.committing)
    80003f20:	509c                	lw	a5,32(s1)
    80003f22:	e7b1                	bnez	a5,80003f6e <end_op+0x70>
    panic("log.committing");
  if(log.outstanding == 0){
    80003f24:	04091e63          	bnez	s2,80003f80 <end_op+0x82>
    do_commit = 1;
    log.committing = 1;
    80003f28:	001fc497          	auipc	s1,0x1fc
    80003f2c:	1d048493          	addi	s1,s1,464 # 802000f8 <log>
    80003f30:	4785                	li	a5,1
    80003f32:	d09c                	sw	a5,32(s1)
    // begin_op() may be waiting for log space,
    // and decrementing log.outstanding has decreased
    // the amount of reserved space.
    wakeup(&log);
  }
  release(&log.lock);
    80003f34:	8526                	mv	a0,s1
    80003f36:	d87fc0ef          	jal	80000cbc <release>
}

static void
commit()
{
  if (log.lh.n > 0) {
    80003f3a:	549c                	lw	a5,40(s1)
    80003f3c:	06f04463          	bgtz	a5,80003fa4 <end_op+0xa6>
    acquire(&log.lock);
    80003f40:	001fc517          	auipc	a0,0x1fc
    80003f44:	1b850513          	addi	a0,a0,440 # 802000f8 <log>
    80003f48:	ce1fc0ef          	jal	80000c28 <acquire>
    log.committing = 0;
    80003f4c:	001fc797          	auipc	a5,0x1fc
    80003f50:	1c07a623          	sw	zero,460(a5) # 80200118 <log+0x20>
    wakeup(&log);
    80003f54:	001fc517          	auipc	a0,0x1fc
    80003f58:	1a450513          	addi	a0,a0,420 # 802000f8 <log>
    80003f5c:	a80fe0ef          	jal	800021dc <wakeup>
    release(&log.lock);
    80003f60:	001fc517          	auipc	a0,0x1fc
    80003f64:	19850513          	addi	a0,a0,408 # 802000f8 <log>
    80003f68:	d55fc0ef          	jal	80000cbc <release>
}
    80003f6c:	a035                	j	80003f98 <end_op+0x9a>
    80003f6e:	ec4e                	sd	s3,24(sp)
    80003f70:	e852                	sd	s4,16(sp)
    80003f72:	e456                	sd	s5,8(sp)
    panic("log.committing");
    80003f74:	00003517          	auipc	a0,0x3
    80003f78:	71c50513          	addi	a0,a0,1820 # 80007690 <etext+0x690>
    80003f7c:	8a9fc0ef          	jal	80000824 <panic>
    wakeup(&log);
    80003f80:	001fc517          	auipc	a0,0x1fc
    80003f84:	17850513          	addi	a0,a0,376 # 802000f8 <log>
    80003f88:	a54fe0ef          	jal	800021dc <wakeup>
  release(&log.lock);
    80003f8c:	001fc517          	auipc	a0,0x1fc
    80003f90:	16c50513          	addi	a0,a0,364 # 802000f8 <log>
    80003f94:	d29fc0ef          	jal	80000cbc <release>
}
    80003f98:	70e2                	ld	ra,56(sp)
    80003f9a:	7442                	ld	s0,48(sp)
    80003f9c:	74a2                	ld	s1,40(sp)
    80003f9e:	7902                	ld	s2,32(sp)
    80003fa0:	6121                	addi	sp,sp,64
    80003fa2:	8082                	ret
    80003fa4:	ec4e                	sd	s3,24(sp)
    80003fa6:	e852                	sd	s4,16(sp)
    80003fa8:	e456                	sd	s5,8(sp)
  for (tail = 0; tail < log.lh.n; tail++) {
    80003faa:	001fca97          	auipc	s5,0x1fc
    80003fae:	17aa8a93          	addi	s5,s5,378 # 80200124 <log+0x2c>
    struct buf *to = bread(log.dev, log.start+tail+1); // log block
    80003fb2:	001fca17          	auipc	s4,0x1fc
    80003fb6:	146a0a13          	addi	s4,s4,326 # 802000f8 <log>
    80003fba:	018a2583          	lw	a1,24(s4)
    80003fbe:	012585bb          	addw	a1,a1,s2
    80003fc2:	2585                	addiw	a1,a1,1
    80003fc4:	024a2503          	lw	a0,36(s4)
    80003fc8:	e23fe0ef          	jal	80002dea <bread>
    80003fcc:	84aa                	mv	s1,a0
    struct buf *from = bread(log.dev, log.lh.block[tail]); // cache block
    80003fce:	000aa583          	lw	a1,0(s5)
    80003fd2:	024a2503          	lw	a0,36(s4)
    80003fd6:	e15fe0ef          	jal	80002dea <bread>
    80003fda:	89aa                	mv	s3,a0
    memmove(to->data, from->data, BSIZE);
    80003fdc:	40000613          	li	a2,1024
    80003fe0:	05850593          	addi	a1,a0,88
    80003fe4:	05848513          	addi	a0,s1,88
    80003fe8:	d71fc0ef          	jal	80000d58 <memmove>
    bwrite(to);  // write the log
    80003fec:	8526                	mv	a0,s1
    80003fee:	ed3fe0ef          	jal	80002ec0 <bwrite>
    brelse(from);
    80003ff2:	854e                	mv	a0,s3
    80003ff4:	efffe0ef          	jal	80002ef2 <brelse>
    brelse(to);
    80003ff8:	8526                	mv	a0,s1
    80003ffa:	ef9fe0ef          	jal	80002ef2 <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003ffe:	2905                	addiw	s2,s2,1
    80004000:	0a91                	addi	s5,s5,4
    80004002:	028a2783          	lw	a5,40(s4)
    80004006:	faf94ae3          	blt	s2,a5,80003fba <end_op+0xbc>
    write_log();     // Write modified blocks from cache to log
    write_head();    // Write header to disk -- the real commit
    8000400a:	cd9ff0ef          	jal	80003ce2 <write_head>
    install_trans(0); // Now install writes to home locations
    8000400e:	4501                	li	a0,0
    80004010:	d31ff0ef          	jal	80003d40 <install_trans>
    log.lh.n = 0;
    80004014:	001fc797          	auipc	a5,0x1fc
    80004018:	1007a623          	sw	zero,268(a5) # 80200120 <log+0x28>
    write_head();    // Erase the transaction from the log
    8000401c:	cc7ff0ef          	jal	80003ce2 <write_head>
    80004020:	69e2                	ld	s3,24(sp)
    80004022:	6a42                	ld	s4,16(sp)
    80004024:	6aa2                	ld	s5,8(sp)
    80004026:	bf29                	j	80003f40 <end_op+0x42>

0000000080004028 <log_write>:
//   modify bp->data[]
//   log_write(bp)
//   brelse(bp)
void
log_write(struct buf *b)
{
    80004028:	1101                	addi	sp,sp,-32
    8000402a:	ec06                	sd	ra,24(sp)
    8000402c:	e822                	sd	s0,16(sp)
    8000402e:	e426                	sd	s1,8(sp)
    80004030:	1000                	addi	s0,sp,32
    80004032:	84aa                	mv	s1,a0
  int i;

  acquire(&log.lock);
    80004034:	001fc517          	auipc	a0,0x1fc
    80004038:	0c450513          	addi	a0,a0,196 # 802000f8 <log>
    8000403c:	bedfc0ef          	jal	80000c28 <acquire>
  if (log.lh.n >= LOGBLOCKS)
    80004040:	001fc617          	auipc	a2,0x1fc
    80004044:	0e062603          	lw	a2,224(a2) # 80200120 <log+0x28>
    80004048:	47f5                	li	a5,29
    8000404a:	04c7cd63          	blt	a5,a2,800040a4 <log_write+0x7c>
    panic("too big a transaction");
  if (log.outstanding < 1)
    8000404e:	001fc797          	auipc	a5,0x1fc
    80004052:	0c67a783          	lw	a5,198(a5) # 80200114 <log+0x1c>
    80004056:	04f05d63          	blez	a5,800040b0 <log_write+0x88>
    panic("log_write outside of trans");

  for (i = 0; i < log.lh.n; i++) {
    8000405a:	4781                	li	a5,0
    8000405c:	06c05063          	blez	a2,800040bc <log_write+0x94>
    if (log.lh.block[i] == b->blockno)   // log absorption
    80004060:	44cc                	lw	a1,12(s1)
    80004062:	001fc717          	auipc	a4,0x1fc
    80004066:	0c270713          	addi	a4,a4,194 # 80200124 <log+0x2c>
  for (i = 0; i < log.lh.n; i++) {
    8000406a:	4781                	li	a5,0
    if (log.lh.block[i] == b->blockno)   // log absorption
    8000406c:	4314                	lw	a3,0(a4)
    8000406e:	04b68763          	beq	a3,a1,800040bc <log_write+0x94>
  for (i = 0; i < log.lh.n; i++) {
    80004072:	2785                	addiw	a5,a5,1
    80004074:	0711                	addi	a4,a4,4
    80004076:	fef61be3          	bne	a2,a5,8000406c <log_write+0x44>
      break;
  }
  log.lh.block[i] = b->blockno;
    8000407a:	060a                	slli	a2,a2,0x2
    8000407c:	02060613          	addi	a2,a2,32
    80004080:	001fc797          	auipc	a5,0x1fc
    80004084:	07878793          	addi	a5,a5,120 # 802000f8 <log>
    80004088:	97b2                	add	a5,a5,a2
    8000408a:	44d8                	lw	a4,12(s1)
    8000408c:	c7d8                	sw	a4,12(a5)
  if (i == log.lh.n) {  // Add new block to log?
    bpin(b);
    8000408e:	8526                	mv	a0,s1
    80004090:	ee7fe0ef          	jal	80002f76 <bpin>
    log.lh.n++;
    80004094:	001fc717          	auipc	a4,0x1fc
    80004098:	06470713          	addi	a4,a4,100 # 802000f8 <log>
    8000409c:	571c                	lw	a5,40(a4)
    8000409e:	2785                	addiw	a5,a5,1
    800040a0:	d71c                	sw	a5,40(a4)
    800040a2:	a815                	j	800040d6 <log_write+0xae>
    panic("too big a transaction");
    800040a4:	00003517          	auipc	a0,0x3
    800040a8:	5fc50513          	addi	a0,a0,1532 # 800076a0 <etext+0x6a0>
    800040ac:	f78fc0ef          	jal	80000824 <panic>
    panic("log_write outside of trans");
    800040b0:	00003517          	auipc	a0,0x3
    800040b4:	60850513          	addi	a0,a0,1544 # 800076b8 <etext+0x6b8>
    800040b8:	f6cfc0ef          	jal	80000824 <panic>
  log.lh.block[i] = b->blockno;
    800040bc:	00279693          	slli	a3,a5,0x2
    800040c0:	02068693          	addi	a3,a3,32
    800040c4:	001fc717          	auipc	a4,0x1fc
    800040c8:	03470713          	addi	a4,a4,52 # 802000f8 <log>
    800040cc:	9736                	add	a4,a4,a3
    800040ce:	44d4                	lw	a3,12(s1)
    800040d0:	c754                	sw	a3,12(a4)
  if (i == log.lh.n) {  // Add new block to log?
    800040d2:	faf60ee3          	beq	a2,a5,8000408e <log_write+0x66>
  }
  release(&log.lock);
    800040d6:	001fc517          	auipc	a0,0x1fc
    800040da:	02250513          	addi	a0,a0,34 # 802000f8 <log>
    800040de:	bdffc0ef          	jal	80000cbc <release>
}
    800040e2:	60e2                	ld	ra,24(sp)
    800040e4:	6442                	ld	s0,16(sp)
    800040e6:	64a2                	ld	s1,8(sp)
    800040e8:	6105                	addi	sp,sp,32
    800040ea:	8082                	ret

00000000800040ec <initsleeplock>:
#include "proc.h"
#include "sleeplock.h"

void
initsleeplock(struct sleeplock *lk, char *name)
{
    800040ec:	1101                	addi	sp,sp,-32
    800040ee:	ec06                	sd	ra,24(sp)
    800040f0:	e822                	sd	s0,16(sp)
    800040f2:	e426                	sd	s1,8(sp)
    800040f4:	e04a                	sd	s2,0(sp)
    800040f6:	1000                	addi	s0,sp,32
    800040f8:	84aa                	mv	s1,a0
    800040fa:	892e                	mv	s2,a1
  initlock(&lk->lk, "sleep lock");
    800040fc:	00003597          	auipc	a1,0x3
    80004100:	5dc58593          	addi	a1,a1,1500 # 800076d8 <etext+0x6d8>
    80004104:	0521                	addi	a0,a0,8
    80004106:	a99fc0ef          	jal	80000b9e <initlock>
  lk->name = name;
    8000410a:	0324b023          	sd	s2,32(s1)
  lk->locked = 0;
    8000410e:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    80004112:	0204a423          	sw	zero,40(s1)
}
    80004116:	60e2                	ld	ra,24(sp)
    80004118:	6442                	ld	s0,16(sp)
    8000411a:	64a2                	ld	s1,8(sp)
    8000411c:	6902                	ld	s2,0(sp)
    8000411e:	6105                	addi	sp,sp,32
    80004120:	8082                	ret

0000000080004122 <acquiresleep>:

void
acquiresleep(struct sleeplock *lk)
{
    80004122:	1101                	addi	sp,sp,-32
    80004124:	ec06                	sd	ra,24(sp)
    80004126:	e822                	sd	s0,16(sp)
    80004128:	e426                	sd	s1,8(sp)
    8000412a:	e04a                	sd	s2,0(sp)
    8000412c:	1000                	addi	s0,sp,32
    8000412e:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    80004130:	00850913          	addi	s2,a0,8
    80004134:	854a                	mv	a0,s2
    80004136:	af3fc0ef          	jal	80000c28 <acquire>
  while (lk->locked) {
    8000413a:	409c                	lw	a5,0(s1)
    8000413c:	c799                	beqz	a5,8000414a <acquiresleep+0x28>
    sleep(lk, &lk->lk);
    8000413e:	85ca                	mv	a1,s2
    80004140:	8526                	mv	a0,s1
    80004142:	84efe0ef          	jal	80002190 <sleep>
  while (lk->locked) {
    80004146:	409c                	lw	a5,0(s1)
    80004148:	fbfd                	bnez	a5,8000413e <acquiresleep+0x1c>
  }
  lk->locked = 1;
    8000414a:	4785                	li	a5,1
    8000414c:	c09c                	sw	a5,0(s1)
  lk->pid = myproc()->pid;
    8000414e:	a27fd0ef          	jal	80001b74 <myproc>
    80004152:	591c                	lw	a5,48(a0)
    80004154:	d49c                	sw	a5,40(s1)
  release(&lk->lk);
    80004156:	854a                	mv	a0,s2
    80004158:	b65fc0ef          	jal	80000cbc <release>
}
    8000415c:	60e2                	ld	ra,24(sp)
    8000415e:	6442                	ld	s0,16(sp)
    80004160:	64a2                	ld	s1,8(sp)
    80004162:	6902                	ld	s2,0(sp)
    80004164:	6105                	addi	sp,sp,32
    80004166:	8082                	ret

0000000080004168 <releasesleep>:

void
releasesleep(struct sleeplock *lk)
{
    80004168:	1101                	addi	sp,sp,-32
    8000416a:	ec06                	sd	ra,24(sp)
    8000416c:	e822                	sd	s0,16(sp)
    8000416e:	e426                	sd	s1,8(sp)
    80004170:	e04a                	sd	s2,0(sp)
    80004172:	1000                	addi	s0,sp,32
    80004174:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    80004176:	00850913          	addi	s2,a0,8
    8000417a:	854a                	mv	a0,s2
    8000417c:	aadfc0ef          	jal	80000c28 <acquire>
  lk->locked = 0;
    80004180:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    80004184:	0204a423          	sw	zero,40(s1)
  wakeup(lk);
    80004188:	8526                	mv	a0,s1
    8000418a:	852fe0ef          	jal	800021dc <wakeup>
  release(&lk->lk);
    8000418e:	854a                	mv	a0,s2
    80004190:	b2dfc0ef          	jal	80000cbc <release>
}
    80004194:	60e2                	ld	ra,24(sp)
    80004196:	6442                	ld	s0,16(sp)
    80004198:	64a2                	ld	s1,8(sp)
    8000419a:	6902                	ld	s2,0(sp)
    8000419c:	6105                	addi	sp,sp,32
    8000419e:	8082                	ret

00000000800041a0 <holdingsleep>:

int
holdingsleep(struct sleeplock *lk)
{
    800041a0:	7179                	addi	sp,sp,-48
    800041a2:	f406                	sd	ra,40(sp)
    800041a4:	f022                	sd	s0,32(sp)
    800041a6:	ec26                	sd	s1,24(sp)
    800041a8:	e84a                	sd	s2,16(sp)
    800041aa:	1800                	addi	s0,sp,48
    800041ac:	84aa                	mv	s1,a0
  int r;
  
  acquire(&lk->lk);
    800041ae:	00850913          	addi	s2,a0,8
    800041b2:	854a                	mv	a0,s2
    800041b4:	a75fc0ef          	jal	80000c28 <acquire>
  r = lk->locked && (lk->pid == myproc()->pid);
    800041b8:	409c                	lw	a5,0(s1)
    800041ba:	ef81                	bnez	a5,800041d2 <holdingsleep+0x32>
    800041bc:	4481                	li	s1,0
  release(&lk->lk);
    800041be:	854a                	mv	a0,s2
    800041c0:	afdfc0ef          	jal	80000cbc <release>
  return r;
}
    800041c4:	8526                	mv	a0,s1
    800041c6:	70a2                	ld	ra,40(sp)
    800041c8:	7402                	ld	s0,32(sp)
    800041ca:	64e2                	ld	s1,24(sp)
    800041cc:	6942                	ld	s2,16(sp)
    800041ce:	6145                	addi	sp,sp,48
    800041d0:	8082                	ret
    800041d2:	e44e                	sd	s3,8(sp)
  r = lk->locked && (lk->pid == myproc()->pid);
    800041d4:	0284a983          	lw	s3,40(s1)
    800041d8:	99dfd0ef          	jal	80001b74 <myproc>
    800041dc:	5904                	lw	s1,48(a0)
    800041de:	413484b3          	sub	s1,s1,s3
    800041e2:	0014b493          	seqz	s1,s1
    800041e6:	69a2                	ld	s3,8(sp)
    800041e8:	bfd9                	j	800041be <holdingsleep+0x1e>

00000000800041ea <fileinit>:
  struct file file[NFILE];
} ftable;

void
fileinit(void)
{
    800041ea:	1141                	addi	sp,sp,-16
    800041ec:	e406                	sd	ra,8(sp)
    800041ee:	e022                	sd	s0,0(sp)
    800041f0:	0800                	addi	s0,sp,16
  initlock(&ftable.lock, "ftable");
    800041f2:	00003597          	auipc	a1,0x3
    800041f6:	4f658593          	addi	a1,a1,1270 # 800076e8 <etext+0x6e8>
    800041fa:	001fc517          	auipc	a0,0x1fc
    800041fe:	04650513          	addi	a0,a0,70 # 80200240 <ftable>
    80004202:	99dfc0ef          	jal	80000b9e <initlock>
}
    80004206:	60a2                	ld	ra,8(sp)
    80004208:	6402                	ld	s0,0(sp)
    8000420a:	0141                	addi	sp,sp,16
    8000420c:	8082                	ret

000000008000420e <filealloc>:

// Allocate a file structure.
struct file*
filealloc(void)
{
    8000420e:	1101                	addi	sp,sp,-32
    80004210:	ec06                	sd	ra,24(sp)
    80004212:	e822                	sd	s0,16(sp)
    80004214:	e426                	sd	s1,8(sp)
    80004216:	1000                	addi	s0,sp,32
  struct file *f;

  acquire(&ftable.lock);
    80004218:	001fc517          	auipc	a0,0x1fc
    8000421c:	02850513          	addi	a0,a0,40 # 80200240 <ftable>
    80004220:	a09fc0ef          	jal	80000c28 <acquire>
  for(f = ftable.file; f < ftable.file + NFILE; f++){
    80004224:	001fc497          	auipc	s1,0x1fc
    80004228:	03448493          	addi	s1,s1,52 # 80200258 <ftable+0x18>
    8000422c:	001fd717          	auipc	a4,0x1fd
    80004230:	fcc70713          	addi	a4,a4,-52 # 802011f8 <disk>
    if(f->ref == 0){
    80004234:	40dc                	lw	a5,4(s1)
    80004236:	cf89                	beqz	a5,80004250 <filealloc+0x42>
  for(f = ftable.file; f < ftable.file + NFILE; f++){
    80004238:	02848493          	addi	s1,s1,40
    8000423c:	fee49ce3          	bne	s1,a4,80004234 <filealloc+0x26>
      f->ref = 1;
      release(&ftable.lock);
      return f;
    }
  }
  release(&ftable.lock);
    80004240:	001fc517          	auipc	a0,0x1fc
    80004244:	00050513          	mv	a0,a0
    80004248:	a75fc0ef          	jal	80000cbc <release>
  return 0;
    8000424c:	4481                	li	s1,0
    8000424e:	a809                	j	80004260 <filealloc+0x52>
      f->ref = 1;
    80004250:	4785                	li	a5,1
    80004252:	c0dc                	sw	a5,4(s1)
      release(&ftable.lock);
    80004254:	001fc517          	auipc	a0,0x1fc
    80004258:	fec50513          	addi	a0,a0,-20 # 80200240 <ftable>
    8000425c:	a61fc0ef          	jal	80000cbc <release>
}
    80004260:	8526                	mv	a0,s1
    80004262:	60e2                	ld	ra,24(sp)
    80004264:	6442                	ld	s0,16(sp)
    80004266:	64a2                	ld	s1,8(sp)
    80004268:	6105                	addi	sp,sp,32
    8000426a:	8082                	ret

000000008000426c <filedup>:

// Increment ref count for file f.
struct file*
filedup(struct file *f)
{
    8000426c:	1101                	addi	sp,sp,-32
    8000426e:	ec06                	sd	ra,24(sp)
    80004270:	e822                	sd	s0,16(sp)
    80004272:	e426                	sd	s1,8(sp)
    80004274:	1000                	addi	s0,sp,32
    80004276:	84aa                	mv	s1,a0
  acquire(&ftable.lock);
    80004278:	001fc517          	auipc	a0,0x1fc
    8000427c:	fc850513          	addi	a0,a0,-56 # 80200240 <ftable>
    80004280:	9a9fc0ef          	jal	80000c28 <acquire>
  if(f->ref < 1)
    80004284:	40dc                	lw	a5,4(s1)
    80004286:	02f05063          	blez	a5,800042a6 <filedup+0x3a>
    panic("filedup");
  f->ref++;
    8000428a:	2785                	addiw	a5,a5,1
    8000428c:	c0dc                	sw	a5,4(s1)
  release(&ftable.lock);
    8000428e:	001fc517          	auipc	a0,0x1fc
    80004292:	fb250513          	addi	a0,a0,-78 # 80200240 <ftable>
    80004296:	a27fc0ef          	jal	80000cbc <release>
  return f;
}
    8000429a:	8526                	mv	a0,s1
    8000429c:	60e2                	ld	ra,24(sp)
    8000429e:	6442                	ld	s0,16(sp)
    800042a0:	64a2                	ld	s1,8(sp)
    800042a2:	6105                	addi	sp,sp,32
    800042a4:	8082                	ret
    panic("filedup");
    800042a6:	00003517          	auipc	a0,0x3
    800042aa:	44a50513          	addi	a0,a0,1098 # 800076f0 <etext+0x6f0>
    800042ae:	d76fc0ef          	jal	80000824 <panic>

00000000800042b2 <fileclose>:

// Close file f.  (Decrement ref count, close when reaches 0.)
void
fileclose(struct file *f)
{
    800042b2:	7139                	addi	sp,sp,-64
    800042b4:	fc06                	sd	ra,56(sp)
    800042b6:	f822                	sd	s0,48(sp)
    800042b8:	f426                	sd	s1,40(sp)
    800042ba:	0080                	addi	s0,sp,64
    800042bc:	84aa                	mv	s1,a0
  struct file ff;

  acquire(&ftable.lock);
    800042be:	001fc517          	auipc	a0,0x1fc
    800042c2:	f8250513          	addi	a0,a0,-126 # 80200240 <ftable>
    800042c6:	963fc0ef          	jal	80000c28 <acquire>
  if(f->ref < 1)
    800042ca:	40dc                	lw	a5,4(s1)
    800042cc:	04f05a63          	blez	a5,80004320 <fileclose+0x6e>
    panic("fileclose");
  if(--f->ref > 0){
    800042d0:	37fd                	addiw	a5,a5,-1
    800042d2:	c0dc                	sw	a5,4(s1)
    800042d4:	06f04063          	bgtz	a5,80004334 <fileclose+0x82>
    800042d8:	f04a                	sd	s2,32(sp)
    800042da:	ec4e                	sd	s3,24(sp)
    800042dc:	e852                	sd	s4,16(sp)
    800042de:	e456                	sd	s5,8(sp)
    release(&ftable.lock);
    return;
  }
  ff = *f;
    800042e0:	0004a903          	lw	s2,0(s1)
    800042e4:	0094c783          	lbu	a5,9(s1)
    800042e8:	89be                	mv	s3,a5
    800042ea:	689c                	ld	a5,16(s1)
    800042ec:	8a3e                	mv	s4,a5
    800042ee:	6c9c                	ld	a5,24(s1)
    800042f0:	8abe                	mv	s5,a5
  f->ref = 0;
    800042f2:	0004a223          	sw	zero,4(s1)
  f->type = FD_NONE;
    800042f6:	0004a023          	sw	zero,0(s1)
  release(&ftable.lock);
    800042fa:	001fc517          	auipc	a0,0x1fc
    800042fe:	f4650513          	addi	a0,a0,-186 # 80200240 <ftable>
    80004302:	9bbfc0ef          	jal	80000cbc <release>

  if(ff.type == FD_PIPE){
    80004306:	4785                	li	a5,1
    80004308:	04f90163          	beq	s2,a5,8000434a <fileclose+0x98>
    pipeclose(ff.pipe, ff.writable);
  } else if(ff.type == FD_INODE || ff.type == FD_DEVICE){
    8000430c:	ffe9079b          	addiw	a5,s2,-2
    80004310:	4705                	li	a4,1
    80004312:	04f77563          	bgeu	a4,a5,8000435c <fileclose+0xaa>
    80004316:	7902                	ld	s2,32(sp)
    80004318:	69e2                	ld	s3,24(sp)
    8000431a:	6a42                	ld	s4,16(sp)
    8000431c:	6aa2                	ld	s5,8(sp)
    8000431e:	a00d                	j	80004340 <fileclose+0x8e>
    80004320:	f04a                	sd	s2,32(sp)
    80004322:	ec4e                	sd	s3,24(sp)
    80004324:	e852                	sd	s4,16(sp)
    80004326:	e456                	sd	s5,8(sp)
    panic("fileclose");
    80004328:	00003517          	auipc	a0,0x3
    8000432c:	3d050513          	addi	a0,a0,976 # 800076f8 <etext+0x6f8>
    80004330:	cf4fc0ef          	jal	80000824 <panic>
    release(&ftable.lock);
    80004334:	001fc517          	auipc	a0,0x1fc
    80004338:	f0c50513          	addi	a0,a0,-244 # 80200240 <ftable>
    8000433c:	981fc0ef          	jal	80000cbc <release>
    begin_op();
    iput(ff.ip);
    end_op();
  }
}
    80004340:	70e2                	ld	ra,56(sp)
    80004342:	7442                	ld	s0,48(sp)
    80004344:	74a2                	ld	s1,40(sp)
    80004346:	6121                	addi	sp,sp,64
    80004348:	8082                	ret
    pipeclose(ff.pipe, ff.writable);
    8000434a:	85ce                	mv	a1,s3
    8000434c:	8552                	mv	a0,s4
    8000434e:	348000ef          	jal	80004696 <pipeclose>
    80004352:	7902                	ld	s2,32(sp)
    80004354:	69e2                	ld	s3,24(sp)
    80004356:	6a42                	ld	s4,16(sp)
    80004358:	6aa2                	ld	s5,8(sp)
    8000435a:	b7dd                	j	80004340 <fileclose+0x8e>
    begin_op();
    8000435c:	b33ff0ef          	jal	80003e8e <begin_op>
    iput(ff.ip);
    80004360:	8556                	mv	a0,s5
    80004362:	aa2ff0ef          	jal	80003604 <iput>
    end_op();
    80004366:	b99ff0ef          	jal	80003efe <end_op>
    8000436a:	7902                	ld	s2,32(sp)
    8000436c:	69e2                	ld	s3,24(sp)
    8000436e:	6a42                	ld	s4,16(sp)
    80004370:	6aa2                	ld	s5,8(sp)
    80004372:	b7f9                	j	80004340 <fileclose+0x8e>

0000000080004374 <filestat>:

// Get metadata about file f.
// addr is a user virtual address, pointing to a struct stat.
int
filestat(struct file *f, uint64 addr)
{
    80004374:	715d                	addi	sp,sp,-80
    80004376:	e486                	sd	ra,72(sp)
    80004378:	e0a2                	sd	s0,64(sp)
    8000437a:	fc26                	sd	s1,56(sp)
    8000437c:	f052                	sd	s4,32(sp)
    8000437e:	0880                	addi	s0,sp,80
    80004380:	84aa                	mv	s1,a0
    80004382:	8a2e                	mv	s4,a1
  struct proc *p = myproc();
    80004384:	ff0fd0ef          	jal	80001b74 <myproc>
  struct stat st;
  
  if(f->type == FD_INODE || f->type == FD_DEVICE){
    80004388:	409c                	lw	a5,0(s1)
    8000438a:	37f9                	addiw	a5,a5,-2
    8000438c:	4705                	li	a4,1
    8000438e:	04f76263          	bltu	a4,a5,800043d2 <filestat+0x5e>
    80004392:	f84a                	sd	s2,48(sp)
    80004394:	f44e                	sd	s3,40(sp)
    80004396:	89aa                	mv	s3,a0
    ilock(f->ip);
    80004398:	6c88                	ld	a0,24(s1)
    8000439a:	8e8ff0ef          	jal	80003482 <ilock>
    stati(f->ip, &st);
    8000439e:	fb840913          	addi	s2,s0,-72
    800043a2:	85ca                	mv	a1,s2
    800043a4:	6c88                	ld	a0,24(s1)
    800043a6:	c40ff0ef          	jal	800037e6 <stati>
    iunlock(f->ip);
    800043aa:	6c88                	ld	a0,24(s1)
    800043ac:	984ff0ef          	jal	80003530 <iunlock>
    if(copyout(p->pagetable, addr, (char *)&st, sizeof(st)) < 0)
    800043b0:	46e1                	li	a3,24
    800043b2:	864a                	mv	a2,s2
    800043b4:	85d2                	mv	a1,s4
    800043b6:	0509b503          	ld	a0,80(s3)
    800043ba:	a9afd0ef          	jal	80001654 <copyout>
    800043be:	41f5551b          	sraiw	a0,a0,0x1f
    800043c2:	7942                	ld	s2,48(sp)
    800043c4:	79a2                	ld	s3,40(sp)
      return -1;
    return 0;
  }
  return -1;
}
    800043c6:	60a6                	ld	ra,72(sp)
    800043c8:	6406                	ld	s0,64(sp)
    800043ca:	74e2                	ld	s1,56(sp)
    800043cc:	7a02                	ld	s4,32(sp)
    800043ce:	6161                	addi	sp,sp,80
    800043d0:	8082                	ret
  return -1;
    800043d2:	557d                	li	a0,-1
    800043d4:	bfcd                	j	800043c6 <filestat+0x52>

00000000800043d6 <fileread>:

// Read from file f.
// addr is a user virtual address.
int
fileread(struct file *f, uint64 addr, int n)
{
    800043d6:	7179                	addi	sp,sp,-48
    800043d8:	f406                	sd	ra,40(sp)
    800043da:	f022                	sd	s0,32(sp)
    800043dc:	e84a                	sd	s2,16(sp)
    800043de:	1800                	addi	s0,sp,48
  int r = 0;

  if(f->readable == 0)
    800043e0:	00854783          	lbu	a5,8(a0)
    800043e4:	cfd1                	beqz	a5,80004480 <fileread+0xaa>
    800043e6:	ec26                	sd	s1,24(sp)
    800043e8:	e44e                	sd	s3,8(sp)
    800043ea:	84aa                	mv	s1,a0
    800043ec:	892e                	mv	s2,a1
    800043ee:	89b2                	mv	s3,a2
    return -1;

  if(f->type == FD_PIPE){
    800043f0:	411c                	lw	a5,0(a0)
    800043f2:	4705                	li	a4,1
    800043f4:	04e78363          	beq	a5,a4,8000443a <fileread+0x64>
    r = piperead(f->pipe, addr, n);
  } else if(f->type == FD_DEVICE){
    800043f8:	470d                	li	a4,3
    800043fa:	04e78763          	beq	a5,a4,80004448 <fileread+0x72>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
      return -1;
    r = devsw[f->major].read(1, addr, n);
  } else if(f->type == FD_INODE){
    800043fe:	4709                	li	a4,2
    80004400:	06e79a63          	bne	a5,a4,80004474 <fileread+0x9e>
    ilock(f->ip);
    80004404:	6d08                	ld	a0,24(a0)
    80004406:	87cff0ef          	jal	80003482 <ilock>
    if((r = readi(f->ip, 1, addr, f->off, n)) > 0)
    8000440a:	874e                	mv	a4,s3
    8000440c:	5094                	lw	a3,32(s1)
    8000440e:	864a                	mv	a2,s2
    80004410:	4585                	li	a1,1
    80004412:	6c88                	ld	a0,24(s1)
    80004414:	c00ff0ef          	jal	80003814 <readi>
    80004418:	892a                	mv	s2,a0
    8000441a:	00a05563          	blez	a0,80004424 <fileread+0x4e>
      f->off += r;
    8000441e:	509c                	lw	a5,32(s1)
    80004420:	9fa9                	addw	a5,a5,a0
    80004422:	d09c                	sw	a5,32(s1)
    iunlock(f->ip);
    80004424:	6c88                	ld	a0,24(s1)
    80004426:	90aff0ef          	jal	80003530 <iunlock>
    8000442a:	64e2                	ld	s1,24(sp)
    8000442c:	69a2                	ld	s3,8(sp)
  } else {
    panic("fileread");
  }

  return r;
}
    8000442e:	854a                	mv	a0,s2
    80004430:	70a2                	ld	ra,40(sp)
    80004432:	7402                	ld	s0,32(sp)
    80004434:	6942                	ld	s2,16(sp)
    80004436:	6145                	addi	sp,sp,48
    80004438:	8082                	ret
    r = piperead(f->pipe, addr, n);
    8000443a:	6908                	ld	a0,16(a0)
    8000443c:	3b0000ef          	jal	800047ec <piperead>
    80004440:	892a                	mv	s2,a0
    80004442:	64e2                	ld	s1,24(sp)
    80004444:	69a2                	ld	s3,8(sp)
    80004446:	b7e5                	j	8000442e <fileread+0x58>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
    80004448:	02451783          	lh	a5,36(a0)
    8000444c:	03079693          	slli	a3,a5,0x30
    80004450:	92c1                	srli	a3,a3,0x30
    80004452:	4725                	li	a4,9
    80004454:	02d76963          	bltu	a4,a3,80004486 <fileread+0xb0>
    80004458:	0792                	slli	a5,a5,0x4
    8000445a:	001fc717          	auipc	a4,0x1fc
    8000445e:	d4670713          	addi	a4,a4,-698 # 802001a0 <devsw>
    80004462:	97ba                	add	a5,a5,a4
    80004464:	639c                	ld	a5,0(a5)
    80004466:	c78d                	beqz	a5,80004490 <fileread+0xba>
    r = devsw[f->major].read(1, addr, n);
    80004468:	4505                	li	a0,1
    8000446a:	9782                	jalr	a5
    8000446c:	892a                	mv	s2,a0
    8000446e:	64e2                	ld	s1,24(sp)
    80004470:	69a2                	ld	s3,8(sp)
    80004472:	bf75                	j	8000442e <fileread+0x58>
    panic("fileread");
    80004474:	00003517          	auipc	a0,0x3
    80004478:	29450513          	addi	a0,a0,660 # 80007708 <etext+0x708>
    8000447c:	ba8fc0ef          	jal	80000824 <panic>
    return -1;
    80004480:	57fd                	li	a5,-1
    80004482:	893e                	mv	s2,a5
    80004484:	b76d                	j	8000442e <fileread+0x58>
      return -1;
    80004486:	57fd                	li	a5,-1
    80004488:	893e                	mv	s2,a5
    8000448a:	64e2                	ld	s1,24(sp)
    8000448c:	69a2                	ld	s3,8(sp)
    8000448e:	b745                	j	8000442e <fileread+0x58>
    80004490:	57fd                	li	a5,-1
    80004492:	893e                	mv	s2,a5
    80004494:	64e2                	ld	s1,24(sp)
    80004496:	69a2                	ld	s3,8(sp)
    80004498:	bf59                	j	8000442e <fileread+0x58>

000000008000449a <filewrite>:
int
filewrite(struct file *f, uint64 addr, int n)
{
  int r, ret = 0;

  if(f->writable == 0)
    8000449a:	00954783          	lbu	a5,9(a0)
    8000449e:	10078f63          	beqz	a5,800045bc <filewrite+0x122>
{
    800044a2:	711d                	addi	sp,sp,-96
    800044a4:	ec86                	sd	ra,88(sp)
    800044a6:	e8a2                	sd	s0,80(sp)
    800044a8:	e0ca                	sd	s2,64(sp)
    800044aa:	f456                	sd	s5,40(sp)
    800044ac:	f05a                	sd	s6,32(sp)
    800044ae:	1080                	addi	s0,sp,96
    800044b0:	892a                	mv	s2,a0
    800044b2:	8b2e                	mv	s6,a1
    800044b4:	8ab2                	mv	s5,a2
    return -1;

  if(f->type == FD_PIPE){
    800044b6:	411c                	lw	a5,0(a0)
    800044b8:	4705                	li	a4,1
    800044ba:	02e78a63          	beq	a5,a4,800044ee <filewrite+0x54>
    ret = pipewrite(f->pipe, addr, n);
  } else if(f->type == FD_DEVICE){
    800044be:	470d                	li	a4,3
    800044c0:	02e78b63          	beq	a5,a4,800044f6 <filewrite+0x5c>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
      return -1;
    ret = devsw[f->major].write(1, addr, n);
  } else if(f->type == FD_INODE){
    800044c4:	4709                	li	a4,2
    800044c6:	0ce79f63          	bne	a5,a4,800045a4 <filewrite+0x10a>
    800044ca:	f852                	sd	s4,48(sp)
    // the maximum log transaction size, including
    // i-node, indirect block, allocation blocks,
    // and 2 blocks of slop for non-aligned writes.
    int max = ((MAXOPBLOCKS-1-1-2) / 2) * BSIZE;
    int i = 0;
    while(i < n){
    800044cc:	0ac05a63          	blez	a2,80004580 <filewrite+0xe6>
    800044d0:	e4a6                	sd	s1,72(sp)
    800044d2:	fc4e                	sd	s3,56(sp)
    800044d4:	ec5e                	sd	s7,24(sp)
    800044d6:	e862                	sd	s8,16(sp)
    800044d8:	e466                	sd	s9,8(sp)
    int i = 0;
    800044da:	4a01                	li	s4,0
      int n1 = n - i;
      if(n1 > max)
    800044dc:	6b85                	lui	s7,0x1
    800044de:	c00b8b93          	addi	s7,s7,-1024 # c00 <_entry-0x7ffff400>
    800044e2:	6785                	lui	a5,0x1
    800044e4:	c007879b          	addiw	a5,a5,-1024 # c00 <_entry-0x7ffff400>
    800044e8:	8cbe                	mv	s9,a5
        n1 = max;

      begin_op();
      ilock(f->ip);
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    800044ea:	4c05                	li	s8,1
    800044ec:	a8ad                	j	80004566 <filewrite+0xcc>
    ret = pipewrite(f->pipe, addr, n);
    800044ee:	6908                	ld	a0,16(a0)
    800044f0:	204000ef          	jal	800046f4 <pipewrite>
    800044f4:	a04d                	j	80004596 <filewrite+0xfc>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
    800044f6:	02451783          	lh	a5,36(a0)
    800044fa:	03079693          	slli	a3,a5,0x30
    800044fe:	92c1                	srli	a3,a3,0x30
    80004500:	4725                	li	a4,9
    80004502:	0ad76f63          	bltu	a4,a3,800045c0 <filewrite+0x126>
    80004506:	0792                	slli	a5,a5,0x4
    80004508:	001fc717          	auipc	a4,0x1fc
    8000450c:	c9870713          	addi	a4,a4,-872 # 802001a0 <devsw>
    80004510:	97ba                	add	a5,a5,a4
    80004512:	679c                	ld	a5,8(a5)
    80004514:	cbc5                	beqz	a5,800045c4 <filewrite+0x12a>
    ret = devsw[f->major].write(1, addr, n);
    80004516:	4505                	li	a0,1
    80004518:	9782                	jalr	a5
    8000451a:	a8b5                	j	80004596 <filewrite+0xfc>
      if(n1 > max)
    8000451c:	2981                	sext.w	s3,s3
      begin_op();
    8000451e:	971ff0ef          	jal	80003e8e <begin_op>
      ilock(f->ip);
    80004522:	01893503          	ld	a0,24(s2)
    80004526:	f5dfe0ef          	jal	80003482 <ilock>
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    8000452a:	874e                	mv	a4,s3
    8000452c:	02092683          	lw	a3,32(s2)
    80004530:	016a0633          	add	a2,s4,s6
    80004534:	85e2                	mv	a1,s8
    80004536:	01893503          	ld	a0,24(s2)
    8000453a:	bccff0ef          	jal	80003906 <writei>
    8000453e:	84aa                	mv	s1,a0
    80004540:	00a05763          	blez	a0,8000454e <filewrite+0xb4>
        f->off += r;
    80004544:	02092783          	lw	a5,32(s2)
    80004548:	9fa9                	addw	a5,a5,a0
    8000454a:	02f92023          	sw	a5,32(s2)
      iunlock(f->ip);
    8000454e:	01893503          	ld	a0,24(s2)
    80004552:	fdffe0ef          	jal	80003530 <iunlock>
      end_op();
    80004556:	9a9ff0ef          	jal	80003efe <end_op>

      if(r != n1){
    8000455a:	02999563          	bne	s3,s1,80004584 <filewrite+0xea>
        // error from writei
        break;
      }
      i += r;
    8000455e:	01448a3b          	addw	s4,s1,s4
    while(i < n){
    80004562:	015a5963          	bge	s4,s5,80004574 <filewrite+0xda>
      int n1 = n - i;
    80004566:	414a87bb          	subw	a5,s5,s4
    8000456a:	89be                	mv	s3,a5
      if(n1 > max)
    8000456c:	fafbd8e3          	bge	s7,a5,8000451c <filewrite+0x82>
    80004570:	89e6                	mv	s3,s9
    80004572:	b76d                	j	8000451c <filewrite+0x82>
    80004574:	64a6                	ld	s1,72(sp)
    80004576:	79e2                	ld	s3,56(sp)
    80004578:	6be2                	ld	s7,24(sp)
    8000457a:	6c42                	ld	s8,16(sp)
    8000457c:	6ca2                	ld	s9,8(sp)
    8000457e:	a801                	j	8000458e <filewrite+0xf4>
    int i = 0;
    80004580:	4a01                	li	s4,0
    80004582:	a031                	j	8000458e <filewrite+0xf4>
    80004584:	64a6                	ld	s1,72(sp)
    80004586:	79e2                	ld	s3,56(sp)
    80004588:	6be2                	ld	s7,24(sp)
    8000458a:	6c42                	ld	s8,16(sp)
    8000458c:	6ca2                	ld	s9,8(sp)
    }
    ret = (i == n ? n : -1);
    8000458e:	034a9d63          	bne	s5,s4,800045c8 <filewrite+0x12e>
    80004592:	8556                	mv	a0,s5
    80004594:	7a42                	ld	s4,48(sp)
  } else {
    panic("filewrite");
  }

  return ret;
}
    80004596:	60e6                	ld	ra,88(sp)
    80004598:	6446                	ld	s0,80(sp)
    8000459a:	6906                	ld	s2,64(sp)
    8000459c:	7aa2                	ld	s5,40(sp)
    8000459e:	7b02                	ld	s6,32(sp)
    800045a0:	6125                	addi	sp,sp,96
    800045a2:	8082                	ret
    800045a4:	e4a6                	sd	s1,72(sp)
    800045a6:	fc4e                	sd	s3,56(sp)
    800045a8:	f852                	sd	s4,48(sp)
    800045aa:	ec5e                	sd	s7,24(sp)
    800045ac:	e862                	sd	s8,16(sp)
    800045ae:	e466                	sd	s9,8(sp)
    panic("filewrite");
    800045b0:	00003517          	auipc	a0,0x3
    800045b4:	16850513          	addi	a0,a0,360 # 80007718 <etext+0x718>
    800045b8:	a6cfc0ef          	jal	80000824 <panic>
    return -1;
    800045bc:	557d                	li	a0,-1
}
    800045be:	8082                	ret
      return -1;
    800045c0:	557d                	li	a0,-1
    800045c2:	bfd1                	j	80004596 <filewrite+0xfc>
    800045c4:	557d                	li	a0,-1
    800045c6:	bfc1                	j	80004596 <filewrite+0xfc>
    ret = (i == n ? n : -1);
    800045c8:	557d                	li	a0,-1
    800045ca:	7a42                	ld	s4,48(sp)
    800045cc:	b7e9                	j	80004596 <filewrite+0xfc>

00000000800045ce <pipealloc>:
  int writeopen;  // write fd is still open
};

int
pipealloc(struct file **f0, struct file **f1)
{
    800045ce:	7179                	addi	sp,sp,-48
    800045d0:	f406                	sd	ra,40(sp)
    800045d2:	f022                	sd	s0,32(sp)
    800045d4:	ec26                	sd	s1,24(sp)
    800045d6:	e052                	sd	s4,0(sp)
    800045d8:	1800                	addi	s0,sp,48
    800045da:	84aa                	mv	s1,a0
    800045dc:	8a2e                	mv	s4,a1
  struct pipe *pi;

  pi = 0;
  *f0 = *f1 = 0;
    800045de:	0005b023          	sd	zero,0(a1)
    800045e2:	00053023          	sd	zero,0(a0)
  if((*f0 = filealloc()) == 0 || (*f1 = filealloc()) == 0)
    800045e6:	c29ff0ef          	jal	8000420e <filealloc>
    800045ea:	e088                	sd	a0,0(s1)
    800045ec:	c549                	beqz	a0,80004676 <pipealloc+0xa8>
    800045ee:	c21ff0ef          	jal	8000420e <filealloc>
    800045f2:	00aa3023          	sd	a0,0(s4)
    800045f6:	cd25                	beqz	a0,8000466e <pipealloc+0xa0>
    800045f8:	e84a                	sd	s2,16(sp)
    goto bad;
  if((pi = (struct pipe*)kalloc()) == 0)
    800045fa:	d4afc0ef          	jal	80000b44 <kalloc>
    800045fe:	892a                	mv	s2,a0
    80004600:	c12d                	beqz	a0,80004662 <pipealloc+0x94>
    80004602:	e44e                	sd	s3,8(sp)
    goto bad;
  pi->readopen = 1;
    80004604:	4985                	li	s3,1
    80004606:	23352023          	sw	s3,544(a0)
  pi->writeopen = 1;
    8000460a:	23352223          	sw	s3,548(a0)
  pi->nwrite = 0;
    8000460e:	20052e23          	sw	zero,540(a0)
  pi->nread = 0;
    80004612:	20052c23          	sw	zero,536(a0)
  initlock(&pi->lock, "pipe");
    80004616:	00003597          	auipc	a1,0x3
    8000461a:	11258593          	addi	a1,a1,274 # 80007728 <etext+0x728>
    8000461e:	d80fc0ef          	jal	80000b9e <initlock>
  (*f0)->type = FD_PIPE;
    80004622:	609c                	ld	a5,0(s1)
    80004624:	0137a023          	sw	s3,0(a5)
  (*f0)->readable = 1;
    80004628:	609c                	ld	a5,0(s1)
    8000462a:	01378423          	sb	s3,8(a5)
  (*f0)->writable = 0;
    8000462e:	609c                	ld	a5,0(s1)
    80004630:	000784a3          	sb	zero,9(a5)
  (*f0)->pipe = pi;
    80004634:	609c                	ld	a5,0(s1)
    80004636:	0127b823          	sd	s2,16(a5)
  (*f1)->type = FD_PIPE;
    8000463a:	000a3783          	ld	a5,0(s4)
    8000463e:	0137a023          	sw	s3,0(a5)
  (*f1)->readable = 0;
    80004642:	000a3783          	ld	a5,0(s4)
    80004646:	00078423          	sb	zero,8(a5)
  (*f1)->writable = 1;
    8000464a:	000a3783          	ld	a5,0(s4)
    8000464e:	013784a3          	sb	s3,9(a5)
  (*f1)->pipe = pi;
    80004652:	000a3783          	ld	a5,0(s4)
    80004656:	0127b823          	sd	s2,16(a5)
  return 0;
    8000465a:	4501                	li	a0,0
    8000465c:	6942                	ld	s2,16(sp)
    8000465e:	69a2                	ld	s3,8(sp)
    80004660:	a01d                	j	80004686 <pipealloc+0xb8>

 bad:
  if(pi)
    kfree((char*)pi);
  if(*f0)
    80004662:	6088                	ld	a0,0(s1)
    80004664:	c119                	beqz	a0,8000466a <pipealloc+0x9c>
    80004666:	6942                	ld	s2,16(sp)
    80004668:	a029                	j	80004672 <pipealloc+0xa4>
    8000466a:	6942                	ld	s2,16(sp)
    8000466c:	a029                	j	80004676 <pipealloc+0xa8>
    8000466e:	6088                	ld	a0,0(s1)
    80004670:	c10d                	beqz	a0,80004692 <pipealloc+0xc4>
    fileclose(*f0);
    80004672:	c41ff0ef          	jal	800042b2 <fileclose>
  if(*f1)
    80004676:	000a3783          	ld	a5,0(s4)
    fileclose(*f1);
  return -1;
    8000467a:	557d                	li	a0,-1
  if(*f1)
    8000467c:	c789                	beqz	a5,80004686 <pipealloc+0xb8>
    fileclose(*f1);
    8000467e:	853e                	mv	a0,a5
    80004680:	c33ff0ef          	jal	800042b2 <fileclose>
  return -1;
    80004684:	557d                	li	a0,-1
}
    80004686:	70a2                	ld	ra,40(sp)
    80004688:	7402                	ld	s0,32(sp)
    8000468a:	64e2                	ld	s1,24(sp)
    8000468c:	6a02                	ld	s4,0(sp)
    8000468e:	6145                	addi	sp,sp,48
    80004690:	8082                	ret
  return -1;
    80004692:	557d                	li	a0,-1
    80004694:	bfcd                	j	80004686 <pipealloc+0xb8>

0000000080004696 <pipeclose>:

void
pipeclose(struct pipe *pi, int writable)
{
    80004696:	1101                	addi	sp,sp,-32
    80004698:	ec06                	sd	ra,24(sp)
    8000469a:	e822                	sd	s0,16(sp)
    8000469c:	e426                	sd	s1,8(sp)
    8000469e:	e04a                	sd	s2,0(sp)
    800046a0:	1000                	addi	s0,sp,32
    800046a2:	84aa                	mv	s1,a0
    800046a4:	892e                	mv	s2,a1
  acquire(&pi->lock);
    800046a6:	d82fc0ef          	jal	80000c28 <acquire>
  if(writable){
    800046aa:	02090763          	beqz	s2,800046d8 <pipeclose+0x42>
    pi->writeopen = 0;
    800046ae:	2204a223          	sw	zero,548(s1)
    wakeup(&pi->nread);
    800046b2:	21848513          	addi	a0,s1,536
    800046b6:	b27fd0ef          	jal	800021dc <wakeup>
  } else {
    pi->readopen = 0;
    wakeup(&pi->nwrite);
  }
  if(pi->readopen == 0 && pi->writeopen == 0){
    800046ba:	2204a783          	lw	a5,544(s1)
    800046be:	e781                	bnez	a5,800046c6 <pipeclose+0x30>
    800046c0:	2244a783          	lw	a5,548(s1)
    800046c4:	c38d                	beqz	a5,800046e6 <pipeclose+0x50>
    release(&pi->lock);
    kfree((char*)pi);
  } else
    release(&pi->lock);
    800046c6:	8526                	mv	a0,s1
    800046c8:	df4fc0ef          	jal	80000cbc <release>
}
    800046cc:	60e2                	ld	ra,24(sp)
    800046ce:	6442                	ld	s0,16(sp)
    800046d0:	64a2                	ld	s1,8(sp)
    800046d2:	6902                	ld	s2,0(sp)
    800046d4:	6105                	addi	sp,sp,32
    800046d6:	8082                	ret
    pi->readopen = 0;
    800046d8:	2204a023          	sw	zero,544(s1)
    wakeup(&pi->nwrite);
    800046dc:	21c48513          	addi	a0,s1,540
    800046e0:	afdfd0ef          	jal	800021dc <wakeup>
    800046e4:	bfd9                	j	800046ba <pipeclose+0x24>
    release(&pi->lock);
    800046e6:	8526                	mv	a0,s1
    800046e8:	dd4fc0ef          	jal	80000cbc <release>
    kfree((char*)pi);
    800046ec:	8526                	mv	a0,s1
    800046ee:	b6efc0ef          	jal	80000a5c <kfree>
    800046f2:	bfe9                	j	800046cc <pipeclose+0x36>

00000000800046f4 <pipewrite>:

int
pipewrite(struct pipe *pi, uint64 addr, int n)
{
    800046f4:	7159                	addi	sp,sp,-112
    800046f6:	f486                	sd	ra,104(sp)
    800046f8:	f0a2                	sd	s0,96(sp)
    800046fa:	eca6                	sd	s1,88(sp)
    800046fc:	e8ca                	sd	s2,80(sp)
    800046fe:	e4ce                	sd	s3,72(sp)
    80004700:	e0d2                	sd	s4,64(sp)
    80004702:	fc56                	sd	s5,56(sp)
    80004704:	1880                	addi	s0,sp,112
    80004706:	84aa                	mv	s1,a0
    80004708:	8aae                	mv	s5,a1
    8000470a:	8a32                	mv	s4,a2
  int i = 0;
  struct proc *pr = myproc();
    8000470c:	c68fd0ef          	jal	80001b74 <myproc>
    80004710:	89aa                	mv	s3,a0

  acquire(&pi->lock);
    80004712:	8526                	mv	a0,s1
    80004714:	d14fc0ef          	jal	80000c28 <acquire>
  while(i < n){
    80004718:	0d405263          	blez	s4,800047dc <pipewrite+0xe8>
    8000471c:	f85a                	sd	s6,48(sp)
    8000471e:	f45e                	sd	s7,40(sp)
    80004720:	f062                	sd	s8,32(sp)
    80004722:	ec66                	sd	s9,24(sp)
    80004724:	e86a                	sd	s10,16(sp)
  int i = 0;
    80004726:	4901                	li	s2,0
    if(pi->nwrite == pi->nread + PIPESIZE){ //DOC: pipewrite-full
      wakeup(&pi->nread);
      sleep(&pi->nwrite, &pi->lock);
    } else {
      char ch;
      if(copyin(pr->pagetable, &ch, addr + i, 1) == -1)
    80004728:	f9f40c13          	addi	s8,s0,-97
    8000472c:	4b85                	li	s7,1
    8000472e:	5b7d                	li	s6,-1
      wakeup(&pi->nread);
    80004730:	21848d13          	addi	s10,s1,536
      sleep(&pi->nwrite, &pi->lock);
    80004734:	21c48c93          	addi	s9,s1,540
    80004738:	a82d                	j	80004772 <pipewrite+0x7e>
      release(&pi->lock);
    8000473a:	8526                	mv	a0,s1
    8000473c:	d80fc0ef          	jal	80000cbc <release>
      return -1;
    80004740:	597d                	li	s2,-1
    80004742:	7b42                	ld	s6,48(sp)
    80004744:	7ba2                	ld	s7,40(sp)
    80004746:	7c02                	ld	s8,32(sp)
    80004748:	6ce2                	ld	s9,24(sp)
    8000474a:	6d42                	ld	s10,16(sp)
  }
  wakeup(&pi->nread);
  release(&pi->lock);

  return i;
}
    8000474c:	854a                	mv	a0,s2
    8000474e:	70a6                	ld	ra,104(sp)
    80004750:	7406                	ld	s0,96(sp)
    80004752:	64e6                	ld	s1,88(sp)
    80004754:	6946                	ld	s2,80(sp)
    80004756:	69a6                	ld	s3,72(sp)
    80004758:	6a06                	ld	s4,64(sp)
    8000475a:	7ae2                	ld	s5,56(sp)
    8000475c:	6165                	addi	sp,sp,112
    8000475e:	8082                	ret
      wakeup(&pi->nread);
    80004760:	856a                	mv	a0,s10
    80004762:	a7bfd0ef          	jal	800021dc <wakeup>
      sleep(&pi->nwrite, &pi->lock);
    80004766:	85a6                	mv	a1,s1
    80004768:	8566                	mv	a0,s9
    8000476a:	a27fd0ef          	jal	80002190 <sleep>
  while(i < n){
    8000476e:	05495a63          	bge	s2,s4,800047c2 <pipewrite+0xce>
    if(pi->readopen == 0 || killed(pr)){
    80004772:	2204a783          	lw	a5,544(s1)
    80004776:	d3f1                	beqz	a5,8000473a <pipewrite+0x46>
    80004778:	854e                	mv	a0,s3
    8000477a:	c6bfd0ef          	jal	800023e4 <killed>
    8000477e:	fd55                	bnez	a0,8000473a <pipewrite+0x46>
    if(pi->nwrite == pi->nread + PIPESIZE){ //DOC: pipewrite-full
    80004780:	2184a783          	lw	a5,536(s1)
    80004784:	21c4a703          	lw	a4,540(s1)
    80004788:	2007879b          	addiw	a5,a5,512
    8000478c:	fcf70ae3          	beq	a4,a5,80004760 <pipewrite+0x6c>
      if(copyin(pr->pagetable, &ch, addr + i, 1) == -1)
    80004790:	86de                	mv	a3,s7
    80004792:	01590633          	add	a2,s2,s5
    80004796:	85e2                	mv	a1,s8
    80004798:	0509b503          	ld	a0,80(s3)
    8000479c:	f77fc0ef          	jal	80001712 <copyin>
    800047a0:	05650063          	beq	a0,s6,800047e0 <pipewrite+0xec>
      pi->data[pi->nwrite++ % PIPESIZE] = ch;
    800047a4:	21c4a783          	lw	a5,540(s1)
    800047a8:	0017871b          	addiw	a4,a5,1
    800047ac:	20e4ae23          	sw	a4,540(s1)
    800047b0:	1ff7f793          	andi	a5,a5,511
    800047b4:	97a6                	add	a5,a5,s1
    800047b6:	f9f44703          	lbu	a4,-97(s0)
    800047ba:	00e78c23          	sb	a4,24(a5)
      i++;
    800047be:	2905                	addiw	s2,s2,1
    800047c0:	b77d                	j	8000476e <pipewrite+0x7a>
    800047c2:	7b42                	ld	s6,48(sp)
    800047c4:	7ba2                	ld	s7,40(sp)
    800047c6:	7c02                	ld	s8,32(sp)
    800047c8:	6ce2                	ld	s9,24(sp)
    800047ca:	6d42                	ld	s10,16(sp)
  wakeup(&pi->nread);
    800047cc:	21848513          	addi	a0,s1,536
    800047d0:	a0dfd0ef          	jal	800021dc <wakeup>
  release(&pi->lock);
    800047d4:	8526                	mv	a0,s1
    800047d6:	ce6fc0ef          	jal	80000cbc <release>
  return i;
    800047da:	bf8d                	j	8000474c <pipewrite+0x58>
  int i = 0;
    800047dc:	4901                	li	s2,0
    800047de:	b7fd                	j	800047cc <pipewrite+0xd8>
    800047e0:	7b42                	ld	s6,48(sp)
    800047e2:	7ba2                	ld	s7,40(sp)
    800047e4:	7c02                	ld	s8,32(sp)
    800047e6:	6ce2                	ld	s9,24(sp)
    800047e8:	6d42                	ld	s10,16(sp)
    800047ea:	b7cd                	j	800047cc <pipewrite+0xd8>

00000000800047ec <piperead>:

int
piperead(struct pipe *pi, uint64 addr, int n)
{
    800047ec:	711d                	addi	sp,sp,-96
    800047ee:	ec86                	sd	ra,88(sp)
    800047f0:	e8a2                	sd	s0,80(sp)
    800047f2:	e4a6                	sd	s1,72(sp)
    800047f4:	e0ca                	sd	s2,64(sp)
    800047f6:	fc4e                	sd	s3,56(sp)
    800047f8:	f852                	sd	s4,48(sp)
    800047fa:	f456                	sd	s5,40(sp)
    800047fc:	1080                	addi	s0,sp,96
    800047fe:	84aa                	mv	s1,a0
    80004800:	892e                	mv	s2,a1
    80004802:	8ab2                	mv	s5,a2
  int i;
  struct proc *pr = myproc();
    80004804:	b70fd0ef          	jal	80001b74 <myproc>
    80004808:	8a2a                	mv	s4,a0
  char ch;

  acquire(&pi->lock);
    8000480a:	8526                	mv	a0,s1
    8000480c:	c1cfc0ef          	jal	80000c28 <acquire>
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    80004810:	2184a703          	lw	a4,536(s1)
    80004814:	21c4a783          	lw	a5,540(s1)
    if(killed(pr)){
      release(&pi->lock);
      return -1;
    }
    sleep(&pi->nread, &pi->lock); //DOC: piperead-sleep
    80004818:	21848993          	addi	s3,s1,536
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    8000481c:	02f71763          	bne	a4,a5,8000484a <piperead+0x5e>
    80004820:	2244a783          	lw	a5,548(s1)
    80004824:	cf85                	beqz	a5,8000485c <piperead+0x70>
    if(killed(pr)){
    80004826:	8552                	mv	a0,s4
    80004828:	bbdfd0ef          	jal	800023e4 <killed>
    8000482c:	e11d                	bnez	a0,80004852 <piperead+0x66>
    sleep(&pi->nread, &pi->lock); //DOC: piperead-sleep
    8000482e:	85a6                	mv	a1,s1
    80004830:	854e                	mv	a0,s3
    80004832:	95ffd0ef          	jal	80002190 <sleep>
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    80004836:	2184a703          	lw	a4,536(s1)
    8000483a:	21c4a783          	lw	a5,540(s1)
    8000483e:	fef701e3          	beq	a4,a5,80004820 <piperead+0x34>
    80004842:	f05a                	sd	s6,32(sp)
    80004844:	ec5e                	sd	s7,24(sp)
    80004846:	e862                	sd	s8,16(sp)
    80004848:	a829                	j	80004862 <piperead+0x76>
    8000484a:	f05a                	sd	s6,32(sp)
    8000484c:	ec5e                	sd	s7,24(sp)
    8000484e:	e862                	sd	s8,16(sp)
    80004850:	a809                	j	80004862 <piperead+0x76>
      release(&pi->lock);
    80004852:	8526                	mv	a0,s1
    80004854:	c68fc0ef          	jal	80000cbc <release>
      return -1;
    80004858:	59fd                	li	s3,-1
    8000485a:	a0a5                	j	800048c2 <piperead+0xd6>
    8000485c:	f05a                	sd	s6,32(sp)
    8000485e:	ec5e                	sd	s7,24(sp)
    80004860:	e862                	sd	s8,16(sp)
  }
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    80004862:	4981                	li	s3,0
    if(pi->nread == pi->nwrite)
      break;
    ch = pi->data[pi->nread % PIPESIZE];
    if(copyout(pr->pagetable, addr + i, &ch, 1) == -1) {
    80004864:	faf40c13          	addi	s8,s0,-81
    80004868:	4b85                	li	s7,1
    8000486a:	5b7d                	li	s6,-1
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    8000486c:	05505163          	blez	s5,800048ae <piperead+0xc2>
    if(pi->nread == pi->nwrite)
    80004870:	2184a783          	lw	a5,536(s1)
    80004874:	21c4a703          	lw	a4,540(s1)
    80004878:	02f70b63          	beq	a4,a5,800048ae <piperead+0xc2>
    ch = pi->data[pi->nread % PIPESIZE];
    8000487c:	1ff7f793          	andi	a5,a5,511
    80004880:	97a6                	add	a5,a5,s1
    80004882:	0187c783          	lbu	a5,24(a5)
    80004886:	faf407a3          	sb	a5,-81(s0)
    if(copyout(pr->pagetable, addr + i, &ch, 1) == -1) {
    8000488a:	86de                	mv	a3,s7
    8000488c:	8662                	mv	a2,s8
    8000488e:	85ca                	mv	a1,s2
    80004890:	050a3503          	ld	a0,80(s4)
    80004894:	dc1fc0ef          	jal	80001654 <copyout>
    80004898:	03650f63          	beq	a0,s6,800048d6 <piperead+0xea>
      if(i == 0)
        i = -1;
      break;
    }
    pi->nread++;
    8000489c:	2184a783          	lw	a5,536(s1)
    800048a0:	2785                	addiw	a5,a5,1
    800048a2:	20f4ac23          	sw	a5,536(s1)
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    800048a6:	2985                	addiw	s3,s3,1
    800048a8:	0905                	addi	s2,s2,1
    800048aa:	fd3a93e3          	bne	s5,s3,80004870 <piperead+0x84>
  }
  wakeup(&pi->nwrite);  //DOC: piperead-wakeup
    800048ae:	21c48513          	addi	a0,s1,540
    800048b2:	92bfd0ef          	jal	800021dc <wakeup>
  release(&pi->lock);
    800048b6:	8526                	mv	a0,s1
    800048b8:	c04fc0ef          	jal	80000cbc <release>
    800048bc:	7b02                	ld	s6,32(sp)
    800048be:	6be2                	ld	s7,24(sp)
    800048c0:	6c42                	ld	s8,16(sp)
  return i;
}
    800048c2:	854e                	mv	a0,s3
    800048c4:	60e6                	ld	ra,88(sp)
    800048c6:	6446                	ld	s0,80(sp)
    800048c8:	64a6                	ld	s1,72(sp)
    800048ca:	6906                	ld	s2,64(sp)
    800048cc:	79e2                	ld	s3,56(sp)
    800048ce:	7a42                	ld	s4,48(sp)
    800048d0:	7aa2                	ld	s5,40(sp)
    800048d2:	6125                	addi	sp,sp,96
    800048d4:	8082                	ret
      if(i == 0)
    800048d6:	fc099ce3          	bnez	s3,800048ae <piperead+0xc2>
        i = -1;
    800048da:	89aa                	mv	s3,a0
    800048dc:	bfc9                	j	800048ae <piperead+0xc2>

00000000800048de <flags2perm>:

// static int loadseg(pde_t *, uint64, struct inode *, uint, uint);

// map ELF permissions to PTE permission bits.
int flags2perm(int flags)
{
    800048de:	1141                	addi	sp,sp,-16
    800048e0:	e406                	sd	ra,8(sp)
    800048e2:	e022                	sd	s0,0(sp)
    800048e4:	0800                	addi	s0,sp,16
    800048e6:	87aa                	mv	a5,a0
  int perm = 0;
  if (flags & 0x1)
    800048e8:	0035151b          	slliw	a0,a0,0x3
    800048ec:	8921                	andi	a0,a0,8
    perm = PTE_X;
  if (flags & 0x2)
    800048ee:	8b89                	andi	a5,a5,2
    800048f0:	c399                	beqz	a5,800048f6 <flags2perm+0x18>
    perm |= PTE_W;
    800048f2:	00456513          	ori	a0,a0,4
  return perm;
}
    800048f6:	60a2                	ld	ra,8(sp)
    800048f8:	6402                	ld	s0,0(sp)
    800048fa:	0141                	addi	sp,sp,16
    800048fc:	8082                	ret

00000000800048fe <kexec>:

//
// the implementation of the exec() system call
//
int kexec(char *path, char **argv)
{
    800048fe:	dc010113          	addi	sp,sp,-576
    80004902:	22113c23          	sd	ra,568(sp)
    80004906:	22813823          	sd	s0,560(sp)
    8000490a:	22913423          	sd	s1,552(sp)
    8000490e:	21313c23          	sd	s3,536(sp)
    80004912:	0480                	addi	s0,sp,576
    80004914:	84aa                	mv	s1,a0
    80004916:	dea43c23          	sd	a0,-520(s0)
    8000491a:	e0b43023          	sd	a1,-512(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
  struct elfhdr elf;
  struct inode *ip;
  struct proghdr ph;
  pagetable_t pagetable = 0, oldpagetable;
  struct proc *p = myproc(); // this is the access to the process information
    8000491e:	a56fd0ef          	jal	80001b74 <myproc>
    80004922:	89aa                	mv	s3,a0
  uint64 text_start = 0, text_end = 0;
  uint64 data_start = 0, data_end = 0;
  uint64 heap_start = 0, stack_top = 0;
  // ############## LLM Generated Code Ends ################

  begin_op();
    80004924:	d6aff0ef          	jal	80003e8e <begin_op>

  // Open the executable file.
  if ((ip = namei(path)) == 0)
    80004928:	8526                	mv	a0,s1
    8000492a:	b86ff0ef          	jal	80003cb0 <namei>
    8000492e:	c931                	beqz	a0,80004982 <kexec+0x84>
    80004930:	84aa                	mv	s1,a0
  {
    end_op();
    return -1;
  }
  ilock(ip);
    80004932:	b51fe0ef          	jal	80003482 <ilock>

  // Read the ELF header.
  if (readi(ip, 0, (uint64)&elf, 0, sizeof(elf)) != sizeof(elf))
    80004936:	04000713          	li	a4,64
    8000493a:	4681                	li	a3,0
    8000493c:	e5040613          	addi	a2,s0,-432
    80004940:	4581                	li	a1,0
    80004942:	8526                	mv	a0,s1
    80004944:	ed1fe0ef          	jal	80003814 <readi>
    80004948:	04000793          	li	a5,64
    8000494c:	00f51a63          	bne	a0,a5,80004960 <kexec+0x62>
    goto bad;

  // Is this really an ELF file?
  if (elf.magic != ELF_MAGIC)
    80004950:	e5042703          	lw	a4,-432(s0)
    80004954:	464c47b7          	lui	a5,0x464c4
    80004958:	57f78793          	addi	a5,a5,1407 # 464c457f <_entry-0x39b3ba81>
    8000495c:	02f70763          	beq	a4,a5,8000498a <kexec+0x8c>
bad:
  if (pagetable)
    proc_freepagetable(pagetable, sz);
  if (ip)
  {
    iunlockput(ip);
    80004960:	8526                	mv	a0,s1
    80004962:	d2dfe0ef          	jal	8000368e <iunlockput>
    end_op();
    80004966:	d98ff0ef          	jal	80003efe <end_op>
  }
  return -1;
    8000496a:	557d                	li	a0,-1
}
    8000496c:	23813083          	ld	ra,568(sp)
    80004970:	23013403          	ld	s0,560(sp)
    80004974:	22813483          	ld	s1,552(sp)
    80004978:	21813983          	ld	s3,536(sp)
    8000497c:	24010113          	addi	sp,sp,576
    80004980:	8082                	ret
    end_op();
    80004982:	d7cff0ef          	jal	80003efe <end_op>
    return -1;
    80004986:	557d                	li	a0,-1
    80004988:	b7d5                	j	8000496c <kexec+0x6e>
  if ((pagetable = proc_pagetable(p)) == 0)
    8000498a:	854e                	mv	a0,s3
    8000498c:	af2fd0ef          	jal	80001c7e <proc_pagetable>
    80004990:	dca43423          	sd	a0,-568(s0)
    80004994:	d571                	beqz	a0,80004960 <kexec+0x62>
    80004996:	23213023          	sd	s2,544(sp)
    8000499a:	21413823          	sd	s4,528(sp)
    8000499e:	21513423          	sd	s5,520(sp)
    800049a2:	21613023          	sd	s6,512(sp)
    800049a6:	ffde                	sd	s7,504(sp)
    800049a8:	fbe2                	sd	s8,496(sp)
    800049aa:	f7e6                	sd	s9,488(sp)
    800049ac:	f3ea                	sd	s10,480(sp)
  p->num_proghdrs = 0;
    800049ae:	679d                	lui	a5,0x7
    800049b0:	97ce                	add	a5,a5,s3
    800049b2:	1607ac23          	sw	zero,376(a5) # 7178 <_entry-0x7fff8e88>
  for (i = 0, off = elf.phoff; i < elf.phnum; i++, off += sizeof(ph))
    800049b6:	e8845783          	lhu	a5,-376(s0)
    800049ba:	18078863          	beqz	a5,80004b4a <kexec+0x24c>
    800049be:	efee                	sd	s11,472(sp)
    800049c0:	e7042683          	lw	a3,-400(s0)
  uint64 data_start = 0, data_end = 0;
    800049c4:	dc043823          	sd	zero,-560(s0)
    800049c8:	de043023          	sd	zero,-544(s0)
  uint64 text_start = 0, text_end = 0;
    800049cc:	dc043c23          	sd	zero,-552(s0)
    800049d0:	de043423          	sd	zero,-536(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    800049d4:	e0043423          	sd	zero,-504(s0)
  for (i = 0, off = elf.phoff; i < elf.phnum; i++, off += sizeof(ph))
    800049d8:	4a01                	li	s4,0
    if (readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
    800049da:	03800c13          	li	s8,56
    if (ph.type != ELF_PROG_LOAD)
    800049de:	4d05                	li	s10,1
    if (ph.vaddr % PGSIZE != 0)
    800049e0:	6785                	lui	a5,0x1
    800049e2:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    800049e4:	def43823          	sd	a5,-528(s0)
      if (p->num_proghdrs >= 512)
    800049e8:	679d                	lui	a5,0x7
    800049ea:	97ce                	add	a5,a5,s3
    800049ec:	8dbe                	mv	s11,a5
    800049ee:	a01d                	j	80004a14 <kexec+0x116>
      if (data_start == 0)
    800049f0:	de043783          	ld	a5,-544(s0)
    800049f4:	c3e5                	beqz	a5,80004ad4 <kexec+0x1d6>
      data_end = ph.vaddr + ph.memsz;
    800049f6:	dd743823          	sd	s7,-560(s0)
    if (ph.vaddr + ph.memsz > sz) // this allocates the total size of the program to allow it to increase to the necessary size and let a handler take care of the rest
    800049fa:	e0843783          	ld	a5,-504(s0)
    800049fe:	0177f463          	bgeu	a5,s7,80004a06 <kexec+0x108>
    80004a02:	e1743423          	sd	s7,-504(s0)
  for (i = 0, off = elf.phoff; i < elf.phnum; i++, off += sizeof(ph))
    80004a06:	2a05                	addiw	s4,s4,1
    80004a08:	038c869b          	addiw	a3,s9,56
    80004a0c:	e8845783          	lhu	a5,-376(s0)
    80004a10:	0cfa5763          	bge	s4,a5,80004ade <kexec+0x1e0>
    if (readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
    80004a14:	8cb6                	mv	s9,a3
    80004a16:	8762                	mv	a4,s8
    80004a18:	e1840613          	addi	a2,s0,-488
    80004a1c:	4581                	li	a1,0
    80004a1e:	8526                	mv	a0,s1
    80004a20:	df5fe0ef          	jal	80003814 <readi>
    80004a24:	2b851763          	bne	a0,s8,80004cd2 <kexec+0x3d4>
    if (ph.type != ELF_PROG_LOAD)
    80004a28:	e1842783          	lw	a5,-488(s0)
    80004a2c:	fda79de3          	bne	a5,s10,80004a06 <kexec+0x108>
    if (ph.memsz < ph.filesz)
    80004a30:	e4043703          	ld	a4,-448(s0)
    80004a34:	e3843683          	ld	a3,-456(s0)
    80004a38:	28d76d63          	bltu	a4,a3,80004cd2 <kexec+0x3d4>
    if (ph.vaddr + ph.memsz < ph.vaddr)
    80004a3c:	e2843b03          	ld	s6,-472(s0)
    80004a40:	01670bb3          	add	s7,a4,s6
    80004a44:	296be763          	bltu	s7,s6,80004cd2 <kexec+0x3d4>
    if (ph.vaddr % PGSIZE != 0)
    80004a48:	df043783          	ld	a5,-528(s0)
    80004a4c:	00fb77b3          	and	a5,s6,a5
    80004a50:	28079163          	bnez	a5,80004cd2 <kexec+0x3d4>
      if (p->num_proghdrs >= 512)
    80004a54:	178da903          	lw	s2,376(s11)
    80004a58:	1ff00793          	li	a5,511
    80004a5c:	2727cb63          	blt	a5,s2,80004cd2 <kexec+0x3d4>
      p->proghdrs[p->num_proghdrs].align = ph.align;
    80004a60:	00391793          	slli	a5,s2,0x3
    80004a64:	412787b3          	sub	a5,a5,s2
    80004a68:	078e                	slli	a5,a5,0x3
    80004a6a:	97ce                	add	a5,a5,s3
    80004a6c:	e4843603          	ld	a2,-440(s0)
    80004a70:	1ac7b423          	sd	a2,424(a5) # 71a8 <_entry-0x7fff8e58>
      p->proghdrs[p->num_proghdrs].vaddr = ph.vaddr;
    80004a74:	1967b423          	sd	s6,392(a5)
      p->proghdrs[p->num_proghdrs].memsz = ph.memsz;
    80004a78:	1ae7b023          	sd	a4,416(a5)
      p->proghdrs[p->num_proghdrs].filesz = ph.filesz;
    80004a7c:	18d7bc23          	sd	a3,408(a5)
      p->proghdrs[p->num_proghdrs].off = ph.off;
    80004a80:	e2043703          	ld	a4,-480(s0)
    80004a84:	18e7b023          	sd	a4,384(a5)
      p->proghdrs[p->num_proghdrs].flags = ph.flags;
    80004a88:	e1c42a83          	lw	s5,-484(s0)
    80004a8c:	1757ae23          	sw	s5,380(a5)
      p->proghdrs[p->num_proghdrs].type = ph.type;
    80004a90:	17a7ac23          	sw	s10,376(a5)
      p->proghdrs[p->num_proghdrs].paddr = ph.paddr;
    80004a94:	e3043703          	ld	a4,-464(s0)
    80004a98:	18e7b823          	sd	a4,400(a5)
      p->perms[p->num_proghdrs] = flags2perm(ph.flags);
    80004a9c:	8556                	mv	a0,s5
    80004a9e:	e41ff0ef          	jal	800048de <flags2perm>
    80004aa2:	6789                	lui	a5,0x2
    80004aa4:	c5c78793          	addi	a5,a5,-932 # 1c5c <_entry-0x7fffe3a4>
    80004aa8:	97ca                	add	a5,a5,s2
    80004aaa:	078a                	slli	a5,a5,0x2
    80004aac:	97ce                	add	a5,a5,s3
    80004aae:	c7c8                	sw	a0,12(a5)
      p->num_proghdrs++;
    80004ab0:	2905                	addiw	s2,s2,1
    80004ab2:	172dac23          	sw	s2,376(s11)
    if (ph.flags & ELF_PROG_FLAG_EXEC)
    80004ab6:	001afa93          	andi	s5,s5,1
    80004aba:	f20a8be3          	beqz	s5,800049f0 <kexec+0xf2>
      if (text_start == 0)
    80004abe:	de843783          	ld	a5,-536(s0)
    80004ac2:	c781                	beqz	a5,80004aca <kexec+0x1cc>
      text_end = ph.vaddr + ph.memsz;
    80004ac4:	dd743c23          	sd	s7,-552(s0)
    80004ac8:	bf0d                	j	800049fa <kexec+0xfc>
    80004aca:	dd743c23          	sd	s7,-552(s0)
        text_start = ph.vaddr;
    80004ace:	df643423          	sd	s6,-536(s0)
    80004ad2:	b725                	j	800049fa <kexec+0xfc>
      data_end = ph.vaddr + ph.memsz;
    80004ad4:	dd743823          	sd	s7,-560(s0)
        data_start = ph.vaddr;
    80004ad8:	df643023          	sd	s6,-544(s0)
    80004adc:	bf39                	j	800049fa <kexec+0xfc>
    80004ade:	6dfe                	ld	s11,472(sp)
  p->exe_inode = idup(ip); // store the metadata for future usage
    80004ae0:	8526                	mv	a0,s1
    80004ae2:	96bfe0ef          	jal	8000344c <idup>
    80004ae6:	16a9b423          	sd	a0,360(s3)
  iunlockput(ip);
    80004aea:	8526                	mv	a0,s1
    80004aec:	ba3fe0ef          	jal	8000368e <iunlockput>
  end_op();
    80004af0:	c0eff0ef          	jal	80003efe <end_op>
  p = myproc();
    80004af4:	880fd0ef          	jal	80001b74 <myproc>
    80004af8:	8c2a                	mv	s8,a0
  uint64 oldsz = p->sz;
    80004afa:	04853c83          	ld	s9,72(a0)
  sz = PGROUNDUP(sz);
    80004afe:	6905                	lui	s2,0x1
    80004b00:	197d                	addi	s2,s2,-1 # fff <_entry-0x7ffff001>
    80004b02:	e0843783          	ld	a5,-504(s0)
    80004b06:	993e                	add	s2,s2,a5
    80004b08:	77fd                	lui	a5,0xfffff
    80004b0a:	00f97933          	and	s2,s2,a5
  if ((sz1 = uvmalloc(pagetable, sz, sz + (USERSTACK + 1) * PGSIZE, PTE_W)) == 0)
    80004b0e:	4691                	li	a3,4
    80004b10:	6609                	lui	a2,0x2
    80004b12:	964a                	add	a2,a2,s2
    80004b14:	85ca                	mv	a1,s2
    80004b16:	dc843483          	ld	s1,-568(s0)
    80004b1a:	8526                	mv	a0,s1
    80004b1c:	fe0fc0ef          	jal	800012fc <uvmalloc>
    80004b20:	8baa                	mv	s7,a0
    80004b22:	ed1d                	bnez	a0,80004b60 <kexec+0x262>
    proc_freepagetable(pagetable, sz);
    80004b24:	85ca                	mv	a1,s2
    80004b26:	dc843503          	ld	a0,-568(s0)
    80004b2a:	9d8fd0ef          	jal	80001d02 <proc_freepagetable>
  return -1;
    80004b2e:	557d                	li	a0,-1
    80004b30:	22013903          	ld	s2,544(sp)
    80004b34:	21013a03          	ld	s4,528(sp)
    80004b38:	20813a83          	ld	s5,520(sp)
    80004b3c:	20013b03          	ld	s6,512(sp)
    80004b40:	7bfe                	ld	s7,504(sp)
    80004b42:	7c5e                	ld	s8,496(sp)
    80004b44:	7cbe                	ld	s9,488(sp)
    80004b46:	7d1e                	ld	s10,480(sp)
    80004b48:	b515                	j	8000496c <kexec+0x6e>
  uint64 data_start = 0, data_end = 0;
    80004b4a:	dc043823          	sd	zero,-560(s0)
    80004b4e:	de043023          	sd	zero,-544(s0)
  uint64 text_start = 0, text_end = 0;
    80004b52:	dc043c23          	sd	zero,-552(s0)
    80004b56:	de043423          	sd	zero,-536(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    80004b5a:	e0043423          	sd	zero,-504(s0)
    80004b5e:	b749                	j	80004ae0 <kexec+0x1e2>
  uvmclear(pagetable, sz - (USERSTACK + 1) * PGSIZE);
    80004b60:	75f9                	lui	a1,0xffffe
    80004b62:	95aa                	add	a1,a1,a0
    80004b64:	8526                	mv	a0,s1
    80004b66:	969fc0ef          	jal	800014ce <uvmclear>
  stackbase = sp - USERSTACK * PGSIZE;
    80004b6a:	800b8a13          	addi	s4,s7,-2048
    80004b6e:	800a0a13          	addi	s4,s4,-2048
  for (argc = 0; argv[argc]; argc++)
    80004b72:	e0043783          	ld	a5,-512(s0)
    80004b76:	6388                	ld	a0,0(a5)
  sp = sz;
    80004b78:	895e                	mv	s2,s7
  for (argc = 0; argv[argc]; argc++)
    80004b7a:	4481                	li	s1,0
    ustack[argc] = sp;
    80004b7c:	e9040a93          	addi	s5,s0,-368
    if (argc >= MAXARG)
    80004b80:	02000b13          	li	s6,32
  for (argc = 0; argv[argc]; argc++)
    80004b84:	cd21                	beqz	a0,80004bdc <kexec+0x2de>
    sp -= strlen(argv[argc]) + 1;
    80004b86:	afcfc0ef          	jal	80000e82 <strlen>
    80004b8a:	2505                	addiw	a0,a0,1
    80004b8c:	40a90533          	sub	a0,s2,a0
    sp -= sp % 16; // riscv sp must be 16-byte aligned
    80004b90:	ff057913          	andi	s2,a0,-16
    if (sp < stackbase)
    80004b94:	17496363          	bltu	s2,s4,80004cfa <kexec+0x3fc>
    if (copyout(pagetable, sp, argv[argc], strlen(argv[argc]) + 1) < 0)
    80004b98:	e0043d03          	ld	s10,-512(s0)
    80004b9c:	000d3983          	ld	s3,0(s10)
    80004ba0:	854e                	mv	a0,s3
    80004ba2:	ae0fc0ef          	jal	80000e82 <strlen>
    80004ba6:	0015069b          	addiw	a3,a0,1
    80004baa:	864e                	mv	a2,s3
    80004bac:	85ca                	mv	a1,s2
    80004bae:	dc843503          	ld	a0,-568(s0)
    80004bb2:	aa3fc0ef          	jal	80001654 <copyout>
    80004bb6:	14054463          	bltz	a0,80004cfe <kexec+0x400>
    ustack[argc] = sp;
    80004bba:	00349793          	slli	a5,s1,0x3
    80004bbe:	97d6                	add	a5,a5,s5
    80004bc0:	0127b023          	sd	s2,0(a5) # fffffffffffff000 <end+0xffffffff7fdfdcc8>
  for (argc = 0; argv[argc]; argc++)
    80004bc4:	0485                	addi	s1,s1,1
    80004bc6:	008d0793          	addi	a5,s10,8
    80004bca:	e0f43023          	sd	a5,-512(s0)
    80004bce:	008d3503          	ld	a0,8(s10)
    80004bd2:	c509                	beqz	a0,80004bdc <kexec+0x2de>
    if (argc >= MAXARG)
    80004bd4:	fb6499e3          	bne	s1,s6,80004b86 <kexec+0x288>
  sz = sz1;
    80004bd8:	895e                	mv	s2,s7
    80004bda:	b7a9                	j	80004b24 <kexec+0x226>
  ustack[argc] = 0;
    80004bdc:	00349793          	slli	a5,s1,0x3
    80004be0:	fa078793          	addi	a5,a5,-96
    80004be4:	ff040713          	addi	a4,s0,-16
    80004be8:	97ba                	add	a5,a5,a4
    80004bea:	f007b023          	sd	zero,-256(a5)
  sp -= (argc + 1) * sizeof(uint64);
    80004bee:	00349693          	slli	a3,s1,0x3
    80004bf2:	06a1                	addi	a3,a3,8
    80004bf4:	40d90933          	sub	s2,s2,a3
  sp -= sp % 16;
    80004bf8:	ff097993          	andi	s3,s2,-16
  sz = sz1;
    80004bfc:	895e                	mv	s2,s7
  if (sp < stackbase)
    80004bfe:	f349e3e3          	bltu	s3,s4,80004b24 <kexec+0x226>
  if (copyout(pagetable, sp, (char *)ustack, (argc + 1) * sizeof(uint64)) < 0)
    80004c02:	e9040613          	addi	a2,s0,-368
    80004c06:	85ce                	mv	a1,s3
    80004c08:	dc843503          	ld	a0,-568(s0)
    80004c0c:	a49fc0ef          	jal	80001654 <copyout>
    80004c10:	f0054ae3          	bltz	a0,80004b24 <kexec+0x226>
  p->trapframe->a1 = sp;
    80004c14:	058c3783          	ld	a5,88(s8)
    80004c18:	0737bc23          	sd	s3,120(a5)
  for (last = s = path; *s; s++)
    80004c1c:	df843783          	ld	a5,-520(s0)
    80004c20:	0007c703          	lbu	a4,0(a5)
    80004c24:	cf11                	beqz	a4,80004c40 <kexec+0x342>
    80004c26:	0785                	addi	a5,a5,1
    if (*s == '/')
    80004c28:	02f00693          	li	a3,47
    80004c2c:	a029                	j	80004c36 <kexec+0x338>
  for (last = s = path; *s; s++)
    80004c2e:	0785                	addi	a5,a5,1
    80004c30:	fff7c703          	lbu	a4,-1(a5)
    80004c34:	c711                	beqz	a4,80004c40 <kexec+0x342>
    if (*s == '/')
    80004c36:	fed71ce3          	bne	a4,a3,80004c2e <kexec+0x330>
      last = s + 1;
    80004c3a:	def43c23          	sd	a5,-520(s0)
    80004c3e:	bfc5                	j	80004c2e <kexec+0x330>
  safestrcpy(p->name, last, sizeof(p->name));
    80004c40:	4641                	li	a2,16
    80004c42:	df843583          	ld	a1,-520(s0)
    80004c46:	158c0513          	addi	a0,s8,344
    80004c4a:	a02fc0ef          	jal	80000e4c <safestrcpy>
  heap_start = PGROUNDUP(data_end > text_end ? data_end : text_end);
    80004c4e:	dd843703          	ld	a4,-552(s0)
    80004c52:	87ba                	mv	a5,a4
    80004c54:	dd043683          	ld	a3,-560(s0)
    80004c58:	00d77363          	bgeu	a4,a3,80004c5e <kexec+0x360>
    80004c5c:	87b6                	mv	a5,a3
    80004c5e:	6705                	lui	a4,0x1
    80004c60:	177d                	addi	a4,a4,-1 # fff <_entry-0x7ffff001>
    80004c62:	97ba                	add	a5,a5,a4
  printf("[pid %d] INIT-LAZYMAP text=[0x%lx,0x%lx) data=[0x%lx,0x%lx) heap_start=0x%lx stack_top=0x%lx\n",
    80004c64:	88de                	mv	a7,s7
    80004c66:	787d                	lui	a6,0xfffff
    80004c68:	0107f833          	and	a6,a5,a6
    80004c6c:	dd043783          	ld	a5,-560(s0)
    80004c70:	de043703          	ld	a4,-544(s0)
    80004c74:	dd843683          	ld	a3,-552(s0)
    80004c78:	de843603          	ld	a2,-536(s0)
    80004c7c:	030c2583          	lw	a1,48(s8)
    80004c80:	00003517          	auipc	a0,0x3
    80004c84:	ab050513          	addi	a0,a0,-1360 # 80007730 <etext+0x730>
    80004c88:	873fb0ef          	jal	800004fa <printf>
  oldpagetable = p->pagetable;
    80004c8c:	050c3503          	ld	a0,80(s8)
  p->pagetable = pagetable;
    80004c90:	dc843783          	ld	a5,-568(s0)
    80004c94:	04fc3823          	sd	a5,80(s8)
  p->sz = sz;
    80004c98:	057c3423          	sd	s7,72(s8)
  p->trapframe->epc = elf.entry; // initial program counter = ulib.c:start()
    80004c9c:	058c3783          	ld	a5,88(s8)
    80004ca0:	e6843703          	ld	a4,-408(s0)
    80004ca4:	ef98                	sd	a4,24(a5)
  p->trapframe->sp = sp;         // initial stack pointer
    80004ca6:	058c3783          	ld	a5,88(s8)
    80004caa:	0337b823          	sd	s3,48(a5)
  proc_freepagetable(oldpagetable, oldsz);
    80004cae:	85e6                	mv	a1,s9
    80004cb0:	852fd0ef          	jal	80001d02 <proc_freepagetable>
  return argc; // this ends up in a0, the first argument to main(argc, argv)
    80004cb4:	0004851b          	sext.w	a0,s1
    80004cb8:	22013903          	ld	s2,544(sp)
    80004cbc:	21013a03          	ld	s4,528(sp)
    80004cc0:	20813a83          	ld	s5,520(sp)
    80004cc4:	20013b03          	ld	s6,512(sp)
    80004cc8:	7bfe                	ld	s7,504(sp)
    80004cca:	7c5e                	ld	s8,496(sp)
    80004ccc:	7cbe                	ld	s9,488(sp)
    80004cce:	7d1e                	ld	s10,480(sp)
    80004cd0:	b971                	j	8000496c <kexec+0x6e>
    proc_freepagetable(pagetable, sz);
    80004cd2:	e0843583          	ld	a1,-504(s0)
    80004cd6:	dc843503          	ld	a0,-568(s0)
    80004cda:	828fd0ef          	jal	80001d02 <proc_freepagetable>
  if (ip)
    80004cde:	22013903          	ld	s2,544(sp)
    80004ce2:	21013a03          	ld	s4,528(sp)
    80004ce6:	20813a83          	ld	s5,520(sp)
    80004cea:	20013b03          	ld	s6,512(sp)
    80004cee:	7bfe                	ld	s7,504(sp)
    80004cf0:	7c5e                	ld	s8,496(sp)
    80004cf2:	7cbe                	ld	s9,488(sp)
    80004cf4:	7d1e                	ld	s10,480(sp)
    80004cf6:	6dfe                	ld	s11,472(sp)
    80004cf8:	b1a5                	j	80004960 <kexec+0x62>
  sz = sz1;
    80004cfa:	895e                	mv	s2,s7
    80004cfc:	b525                	j	80004b24 <kexec+0x226>
    80004cfe:	895e                	mv	s2,s7
    80004d00:	b515                	j	80004b24 <kexec+0x226>

0000000080004d02 <argfd>:

// Fetch the nth word-sized system call argument as a file descriptor
// and return both the descriptor and the corresponding struct file.
static int
argfd(int n, int *pfd, struct file **pf)
{
    80004d02:	7179                	addi	sp,sp,-48
    80004d04:	f406                	sd	ra,40(sp)
    80004d06:	f022                	sd	s0,32(sp)
    80004d08:	ec26                	sd	s1,24(sp)
    80004d0a:	e84a                	sd	s2,16(sp)
    80004d0c:	1800                	addi	s0,sp,48
    80004d0e:	892e                	mv	s2,a1
    80004d10:	84b2                	mv	s1,a2
  int fd;
  struct file *f;

  argint(n, &fd);
    80004d12:	fdc40593          	addi	a1,s0,-36
    80004d16:	db3fd0ef          	jal	80002ac8 <argint>
  if(fd < 0 || fd >= NOFILE || (f=myproc()->ofile[fd]) == 0)
    80004d1a:	fdc42703          	lw	a4,-36(s0)
    80004d1e:	47bd                	li	a5,15
    80004d20:	02e7ea63          	bltu	a5,a4,80004d54 <argfd+0x52>
    80004d24:	e51fc0ef          	jal	80001b74 <myproc>
    80004d28:	fdc42703          	lw	a4,-36(s0)
    80004d2c:	00371793          	slli	a5,a4,0x3
    80004d30:	0d078793          	addi	a5,a5,208
    80004d34:	953e                	add	a0,a0,a5
    80004d36:	611c                	ld	a5,0(a0)
    80004d38:	c385                	beqz	a5,80004d58 <argfd+0x56>
    return -1;
  if(pfd)
    80004d3a:	00090463          	beqz	s2,80004d42 <argfd+0x40>
    *pfd = fd;
    80004d3e:	00e92023          	sw	a4,0(s2)
  if(pf)
    *pf = f;
  return 0;
    80004d42:	4501                	li	a0,0
  if(pf)
    80004d44:	c091                	beqz	s1,80004d48 <argfd+0x46>
    *pf = f;
    80004d46:	e09c                	sd	a5,0(s1)
}
    80004d48:	70a2                	ld	ra,40(sp)
    80004d4a:	7402                	ld	s0,32(sp)
    80004d4c:	64e2                	ld	s1,24(sp)
    80004d4e:	6942                	ld	s2,16(sp)
    80004d50:	6145                	addi	sp,sp,48
    80004d52:	8082                	ret
    return -1;
    80004d54:	557d                	li	a0,-1
    80004d56:	bfcd                	j	80004d48 <argfd+0x46>
    80004d58:	557d                	li	a0,-1
    80004d5a:	b7fd                	j	80004d48 <argfd+0x46>

0000000080004d5c <fdalloc>:

// Allocate a file descriptor for the given file.
// Takes over file reference from caller on success.
static int
fdalloc(struct file *f)
{
    80004d5c:	1101                	addi	sp,sp,-32
    80004d5e:	ec06                	sd	ra,24(sp)
    80004d60:	e822                	sd	s0,16(sp)
    80004d62:	e426                	sd	s1,8(sp)
    80004d64:	1000                	addi	s0,sp,32
    80004d66:	84aa                	mv	s1,a0
  int fd;
  struct proc *p = myproc();
    80004d68:	e0dfc0ef          	jal	80001b74 <myproc>
    80004d6c:	862a                	mv	a2,a0

  for(fd = 0; fd < NOFILE; fd++){
    80004d6e:	0d050793          	addi	a5,a0,208
    80004d72:	4501                	li	a0,0
    80004d74:	46c1                	li	a3,16
    if(p->ofile[fd] == 0){
    80004d76:	6398                	ld	a4,0(a5)
    80004d78:	cb19                	beqz	a4,80004d8e <fdalloc+0x32>
  for(fd = 0; fd < NOFILE; fd++){
    80004d7a:	2505                	addiw	a0,a0,1
    80004d7c:	07a1                	addi	a5,a5,8
    80004d7e:	fed51ce3          	bne	a0,a3,80004d76 <fdalloc+0x1a>
      p->ofile[fd] = f;
      return fd;
    }
  }
  return -1;
    80004d82:	557d                	li	a0,-1
}
    80004d84:	60e2                	ld	ra,24(sp)
    80004d86:	6442                	ld	s0,16(sp)
    80004d88:	64a2                	ld	s1,8(sp)
    80004d8a:	6105                	addi	sp,sp,32
    80004d8c:	8082                	ret
      p->ofile[fd] = f;
    80004d8e:	00351793          	slli	a5,a0,0x3
    80004d92:	0d078793          	addi	a5,a5,208
    80004d96:	963e                	add	a2,a2,a5
    80004d98:	e204                	sd	s1,0(a2)
      return fd;
    80004d9a:	b7ed                	j	80004d84 <fdalloc+0x28>

0000000080004d9c <create>:
  return -1;
}

static struct inode*
create(char *path, short type, short major, short minor)
{
    80004d9c:	715d                	addi	sp,sp,-80
    80004d9e:	e486                	sd	ra,72(sp)
    80004da0:	e0a2                	sd	s0,64(sp)
    80004da2:	fc26                	sd	s1,56(sp)
    80004da4:	f84a                	sd	s2,48(sp)
    80004da6:	f44e                	sd	s3,40(sp)
    80004da8:	f052                	sd	s4,32(sp)
    80004daa:	ec56                	sd	s5,24(sp)
    80004dac:	e85a                	sd	s6,16(sp)
    80004dae:	0880                	addi	s0,sp,80
    80004db0:	892e                	mv	s2,a1
    80004db2:	8a2e                	mv	s4,a1
    80004db4:	8ab2                	mv	s5,a2
    80004db6:	8b36                	mv	s6,a3
  struct inode *ip, *dp;
  char name[DIRSIZ];

  if((dp = nameiparent(path, name)) == 0)
    80004db8:	fb040593          	addi	a1,s0,-80
    80004dbc:	f0ffe0ef          	jal	80003cca <nameiparent>
    80004dc0:	84aa                	mv	s1,a0
    80004dc2:	10050763          	beqz	a0,80004ed0 <create+0x134>
    return 0;

  ilock(dp);
    80004dc6:	ebcfe0ef          	jal	80003482 <ilock>

  if((ip = dirlookup(dp, name, 0)) != 0){
    80004dca:	4601                	li	a2,0
    80004dcc:	fb040593          	addi	a1,s0,-80
    80004dd0:	8526                	mv	a0,s1
    80004dd2:	c4bfe0ef          	jal	80003a1c <dirlookup>
    80004dd6:	89aa                	mv	s3,a0
    80004dd8:	c131                	beqz	a0,80004e1c <create+0x80>
    iunlockput(dp);
    80004dda:	8526                	mv	a0,s1
    80004ddc:	8b3fe0ef          	jal	8000368e <iunlockput>
    ilock(ip);
    80004de0:	854e                	mv	a0,s3
    80004de2:	ea0fe0ef          	jal	80003482 <ilock>
    if(type == T_FILE && (ip->type == T_FILE || ip->type == T_DEVICE))
    80004de6:	4789                	li	a5,2
    80004de8:	02f91563          	bne	s2,a5,80004e12 <create+0x76>
    80004dec:	0449d783          	lhu	a5,68(s3)
    80004df0:	37f9                	addiw	a5,a5,-2
    80004df2:	17c2                	slli	a5,a5,0x30
    80004df4:	93c1                	srli	a5,a5,0x30
    80004df6:	4705                	li	a4,1
    80004df8:	00f76d63          	bltu	a4,a5,80004e12 <create+0x76>
  ip->nlink = 0;
  iupdate(ip);
  iunlockput(ip);
  iunlockput(dp);
  return 0;
}
    80004dfc:	854e                	mv	a0,s3
    80004dfe:	60a6                	ld	ra,72(sp)
    80004e00:	6406                	ld	s0,64(sp)
    80004e02:	74e2                	ld	s1,56(sp)
    80004e04:	7942                	ld	s2,48(sp)
    80004e06:	79a2                	ld	s3,40(sp)
    80004e08:	7a02                	ld	s4,32(sp)
    80004e0a:	6ae2                	ld	s5,24(sp)
    80004e0c:	6b42                	ld	s6,16(sp)
    80004e0e:	6161                	addi	sp,sp,80
    80004e10:	8082                	ret
    iunlockput(ip);
    80004e12:	854e                	mv	a0,s3
    80004e14:	87bfe0ef          	jal	8000368e <iunlockput>
    return 0;
    80004e18:	4981                	li	s3,0
    80004e1a:	b7cd                	j	80004dfc <create+0x60>
  if((ip = ialloc(dp->dev, type)) == 0){
    80004e1c:	85ca                	mv	a1,s2
    80004e1e:	4088                	lw	a0,0(s1)
    80004e20:	cf2fe0ef          	jal	80003312 <ialloc>
    80004e24:	892a                	mv	s2,a0
    80004e26:	cd15                	beqz	a0,80004e62 <create+0xc6>
  ilock(ip);
    80004e28:	e5afe0ef          	jal	80003482 <ilock>
  ip->major = major;
    80004e2c:	05591323          	sh	s5,70(s2)
  ip->minor = minor;
    80004e30:	05691423          	sh	s6,72(s2)
  ip->nlink = 1;
    80004e34:	4785                	li	a5,1
    80004e36:	04f91523          	sh	a5,74(s2)
  iupdate(ip);
    80004e3a:	854a                	mv	a0,s2
    80004e3c:	d92fe0ef          	jal	800033ce <iupdate>
  if(type == T_DIR){  // Create . and .. entries.
    80004e40:	4705                	li	a4,1
    80004e42:	02ea0463          	beq	s4,a4,80004e6a <create+0xce>
  if(dirlink(dp, name, ip->inum) < 0)
    80004e46:	00492603          	lw	a2,4(s2)
    80004e4a:	fb040593          	addi	a1,s0,-80
    80004e4e:	8526                	mv	a0,s1
    80004e50:	db7fe0ef          	jal	80003c06 <dirlink>
    80004e54:	06054263          	bltz	a0,80004eb8 <create+0x11c>
  iunlockput(dp);
    80004e58:	8526                	mv	a0,s1
    80004e5a:	835fe0ef          	jal	8000368e <iunlockput>
  return ip;
    80004e5e:	89ca                	mv	s3,s2
    80004e60:	bf71                	j	80004dfc <create+0x60>
    iunlockput(dp);
    80004e62:	8526                	mv	a0,s1
    80004e64:	82bfe0ef          	jal	8000368e <iunlockput>
    return 0;
    80004e68:	bf51                	j	80004dfc <create+0x60>
    if(dirlink(ip, ".", ip->inum) < 0 || dirlink(ip, "..", dp->inum) < 0)
    80004e6a:	00492603          	lw	a2,4(s2)
    80004e6e:	00003597          	auipc	a1,0x3
    80004e72:	92258593          	addi	a1,a1,-1758 # 80007790 <etext+0x790>
    80004e76:	854a                	mv	a0,s2
    80004e78:	d8ffe0ef          	jal	80003c06 <dirlink>
    80004e7c:	02054e63          	bltz	a0,80004eb8 <create+0x11c>
    80004e80:	40d0                	lw	a2,4(s1)
    80004e82:	00003597          	auipc	a1,0x3
    80004e86:	91658593          	addi	a1,a1,-1770 # 80007798 <etext+0x798>
    80004e8a:	854a                	mv	a0,s2
    80004e8c:	d7bfe0ef          	jal	80003c06 <dirlink>
    80004e90:	02054463          	bltz	a0,80004eb8 <create+0x11c>
  if(dirlink(dp, name, ip->inum) < 0)
    80004e94:	00492603          	lw	a2,4(s2)
    80004e98:	fb040593          	addi	a1,s0,-80
    80004e9c:	8526                	mv	a0,s1
    80004e9e:	d69fe0ef          	jal	80003c06 <dirlink>
    80004ea2:	00054b63          	bltz	a0,80004eb8 <create+0x11c>
    dp->nlink++;  // for ".."
    80004ea6:	04a4d783          	lhu	a5,74(s1)
    80004eaa:	2785                	addiw	a5,a5,1
    80004eac:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    80004eb0:	8526                	mv	a0,s1
    80004eb2:	d1cfe0ef          	jal	800033ce <iupdate>
    80004eb6:	b74d                	j	80004e58 <create+0xbc>
  ip->nlink = 0;
    80004eb8:	04091523          	sh	zero,74(s2)
  iupdate(ip);
    80004ebc:	854a                	mv	a0,s2
    80004ebe:	d10fe0ef          	jal	800033ce <iupdate>
  iunlockput(ip);
    80004ec2:	854a                	mv	a0,s2
    80004ec4:	fcafe0ef          	jal	8000368e <iunlockput>
  iunlockput(dp);
    80004ec8:	8526                	mv	a0,s1
    80004eca:	fc4fe0ef          	jal	8000368e <iunlockput>
  return 0;
    80004ece:	b73d                	j	80004dfc <create+0x60>
    return 0;
    80004ed0:	89aa                	mv	s3,a0
    80004ed2:	b72d                	j	80004dfc <create+0x60>

0000000080004ed4 <sys_dup>:
{
    80004ed4:	7179                	addi	sp,sp,-48
    80004ed6:	f406                	sd	ra,40(sp)
    80004ed8:	f022                	sd	s0,32(sp)
    80004eda:	1800                	addi	s0,sp,48
  if(argfd(0, 0, &f) < 0)
    80004edc:	fd840613          	addi	a2,s0,-40
    80004ee0:	4581                	li	a1,0
    80004ee2:	4501                	li	a0,0
    80004ee4:	e1fff0ef          	jal	80004d02 <argfd>
    return -1;
    80004ee8:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0)
    80004eea:	02054363          	bltz	a0,80004f10 <sys_dup+0x3c>
    80004eee:	ec26                	sd	s1,24(sp)
    80004ef0:	e84a                	sd	s2,16(sp)
  if((fd=fdalloc(f)) < 0)
    80004ef2:	fd843483          	ld	s1,-40(s0)
    80004ef6:	8526                	mv	a0,s1
    80004ef8:	e65ff0ef          	jal	80004d5c <fdalloc>
    80004efc:	892a                	mv	s2,a0
    return -1;
    80004efe:	57fd                	li	a5,-1
  if((fd=fdalloc(f)) < 0)
    80004f00:	00054d63          	bltz	a0,80004f1a <sys_dup+0x46>
  filedup(f);
    80004f04:	8526                	mv	a0,s1
    80004f06:	b66ff0ef          	jal	8000426c <filedup>
  return fd;
    80004f0a:	87ca                	mv	a5,s2
    80004f0c:	64e2                	ld	s1,24(sp)
    80004f0e:	6942                	ld	s2,16(sp)
}
    80004f10:	853e                	mv	a0,a5
    80004f12:	70a2                	ld	ra,40(sp)
    80004f14:	7402                	ld	s0,32(sp)
    80004f16:	6145                	addi	sp,sp,48
    80004f18:	8082                	ret
    80004f1a:	64e2                	ld	s1,24(sp)
    80004f1c:	6942                	ld	s2,16(sp)
    80004f1e:	bfcd                	j	80004f10 <sys_dup+0x3c>

0000000080004f20 <sys_read>:
{
    80004f20:	7179                	addi	sp,sp,-48
    80004f22:	f406                	sd	ra,40(sp)
    80004f24:	f022                	sd	s0,32(sp)
    80004f26:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    80004f28:	fd840593          	addi	a1,s0,-40
    80004f2c:	4505                	li	a0,1
    80004f2e:	bb7fd0ef          	jal	80002ae4 <argaddr>
  argint(2, &n);
    80004f32:	fe440593          	addi	a1,s0,-28
    80004f36:	4509                	li	a0,2
    80004f38:	b91fd0ef          	jal	80002ac8 <argint>
  if(argfd(0, 0, &f) < 0)
    80004f3c:	fe840613          	addi	a2,s0,-24
    80004f40:	4581                	li	a1,0
    80004f42:	4501                	li	a0,0
    80004f44:	dbfff0ef          	jal	80004d02 <argfd>
    80004f48:	87aa                	mv	a5,a0
    return -1;
    80004f4a:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    80004f4c:	0007ca63          	bltz	a5,80004f60 <sys_read+0x40>
  return fileread(f, p, n);
    80004f50:	fe442603          	lw	a2,-28(s0)
    80004f54:	fd843583          	ld	a1,-40(s0)
    80004f58:	fe843503          	ld	a0,-24(s0)
    80004f5c:	c7aff0ef          	jal	800043d6 <fileread>
}
    80004f60:	70a2                	ld	ra,40(sp)
    80004f62:	7402                	ld	s0,32(sp)
    80004f64:	6145                	addi	sp,sp,48
    80004f66:	8082                	ret

0000000080004f68 <sys_write>:
{
    80004f68:	7179                	addi	sp,sp,-48
    80004f6a:	f406                	sd	ra,40(sp)
    80004f6c:	f022                	sd	s0,32(sp)
    80004f6e:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    80004f70:	fd840593          	addi	a1,s0,-40
    80004f74:	4505                	li	a0,1
    80004f76:	b6ffd0ef          	jal	80002ae4 <argaddr>
  argint(2, &n);
    80004f7a:	fe440593          	addi	a1,s0,-28
    80004f7e:	4509                	li	a0,2
    80004f80:	b49fd0ef          	jal	80002ac8 <argint>
  if(argfd(0, 0, &f) < 0)
    80004f84:	fe840613          	addi	a2,s0,-24
    80004f88:	4581                	li	a1,0
    80004f8a:	4501                	li	a0,0
    80004f8c:	d77ff0ef          	jal	80004d02 <argfd>
    80004f90:	87aa                	mv	a5,a0
    return -1;
    80004f92:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    80004f94:	0007ca63          	bltz	a5,80004fa8 <sys_write+0x40>
  return filewrite(f, p, n);
    80004f98:	fe442603          	lw	a2,-28(s0)
    80004f9c:	fd843583          	ld	a1,-40(s0)
    80004fa0:	fe843503          	ld	a0,-24(s0)
    80004fa4:	cf6ff0ef          	jal	8000449a <filewrite>
}
    80004fa8:	70a2                	ld	ra,40(sp)
    80004faa:	7402                	ld	s0,32(sp)
    80004fac:	6145                	addi	sp,sp,48
    80004fae:	8082                	ret

0000000080004fb0 <sys_close>:
{
    80004fb0:	1101                	addi	sp,sp,-32
    80004fb2:	ec06                	sd	ra,24(sp)
    80004fb4:	e822                	sd	s0,16(sp)
    80004fb6:	1000                	addi	s0,sp,32
  if(argfd(0, &fd, &f) < 0)
    80004fb8:	fe040613          	addi	a2,s0,-32
    80004fbc:	fec40593          	addi	a1,s0,-20
    80004fc0:	4501                	li	a0,0
    80004fc2:	d41ff0ef          	jal	80004d02 <argfd>
    return -1;
    80004fc6:	57fd                	li	a5,-1
  if(argfd(0, &fd, &f) < 0)
    80004fc8:	02054163          	bltz	a0,80004fea <sys_close+0x3a>
  myproc()->ofile[fd] = 0;
    80004fcc:	ba9fc0ef          	jal	80001b74 <myproc>
    80004fd0:	fec42783          	lw	a5,-20(s0)
    80004fd4:	078e                	slli	a5,a5,0x3
    80004fd6:	0d078793          	addi	a5,a5,208
    80004fda:	953e                	add	a0,a0,a5
    80004fdc:	00053023          	sd	zero,0(a0)
  fileclose(f);
    80004fe0:	fe043503          	ld	a0,-32(s0)
    80004fe4:	aceff0ef          	jal	800042b2 <fileclose>
  return 0;
    80004fe8:	4781                	li	a5,0
}
    80004fea:	853e                	mv	a0,a5
    80004fec:	60e2                	ld	ra,24(sp)
    80004fee:	6442                	ld	s0,16(sp)
    80004ff0:	6105                	addi	sp,sp,32
    80004ff2:	8082                	ret

0000000080004ff4 <sys_fstat>:
{
    80004ff4:	1101                	addi	sp,sp,-32
    80004ff6:	ec06                	sd	ra,24(sp)
    80004ff8:	e822                	sd	s0,16(sp)
    80004ffa:	1000                	addi	s0,sp,32
  argaddr(1, &st);
    80004ffc:	fe040593          	addi	a1,s0,-32
    80005000:	4505                	li	a0,1
    80005002:	ae3fd0ef          	jal	80002ae4 <argaddr>
  if(argfd(0, 0, &f) < 0)
    80005006:	fe840613          	addi	a2,s0,-24
    8000500a:	4581                	li	a1,0
    8000500c:	4501                	li	a0,0
    8000500e:	cf5ff0ef          	jal	80004d02 <argfd>
    80005012:	87aa                	mv	a5,a0
    return -1;
    80005014:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    80005016:	0007c863          	bltz	a5,80005026 <sys_fstat+0x32>
  return filestat(f, st);
    8000501a:	fe043583          	ld	a1,-32(s0)
    8000501e:	fe843503          	ld	a0,-24(s0)
    80005022:	b52ff0ef          	jal	80004374 <filestat>
}
    80005026:	60e2                	ld	ra,24(sp)
    80005028:	6442                	ld	s0,16(sp)
    8000502a:	6105                	addi	sp,sp,32
    8000502c:	8082                	ret

000000008000502e <sys_link>:
{
    8000502e:	7169                	addi	sp,sp,-304
    80005030:	f606                	sd	ra,296(sp)
    80005032:	f222                	sd	s0,288(sp)
    80005034:	1a00                	addi	s0,sp,304
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80005036:	08000613          	li	a2,128
    8000503a:	ed040593          	addi	a1,s0,-304
    8000503e:	4501                	li	a0,0
    80005040:	ac1fd0ef          	jal	80002b00 <argstr>
    return -1;
    80005044:	57fd                	li	a5,-1
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80005046:	0c054e63          	bltz	a0,80005122 <sys_link+0xf4>
    8000504a:	08000613          	li	a2,128
    8000504e:	f5040593          	addi	a1,s0,-176
    80005052:	4505                	li	a0,1
    80005054:	aadfd0ef          	jal	80002b00 <argstr>
    return -1;
    80005058:	57fd                	li	a5,-1
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    8000505a:	0c054463          	bltz	a0,80005122 <sys_link+0xf4>
    8000505e:	ee26                	sd	s1,280(sp)
  begin_op();
    80005060:	e2ffe0ef          	jal	80003e8e <begin_op>
  if((ip = namei(old)) == 0){
    80005064:	ed040513          	addi	a0,s0,-304
    80005068:	c49fe0ef          	jal	80003cb0 <namei>
    8000506c:	84aa                	mv	s1,a0
    8000506e:	c53d                	beqz	a0,800050dc <sys_link+0xae>
  ilock(ip);
    80005070:	c12fe0ef          	jal	80003482 <ilock>
  if(ip->type == T_DIR){
    80005074:	04449703          	lh	a4,68(s1)
    80005078:	4785                	li	a5,1
    8000507a:	06f70663          	beq	a4,a5,800050e6 <sys_link+0xb8>
    8000507e:	ea4a                	sd	s2,272(sp)
  ip->nlink++;
    80005080:	04a4d783          	lhu	a5,74(s1)
    80005084:	2785                	addiw	a5,a5,1
    80005086:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    8000508a:	8526                	mv	a0,s1
    8000508c:	b42fe0ef          	jal	800033ce <iupdate>
  iunlock(ip);
    80005090:	8526                	mv	a0,s1
    80005092:	c9efe0ef          	jal	80003530 <iunlock>
  if((dp = nameiparent(new, name)) == 0)
    80005096:	fd040593          	addi	a1,s0,-48
    8000509a:	f5040513          	addi	a0,s0,-176
    8000509e:	c2dfe0ef          	jal	80003cca <nameiparent>
    800050a2:	892a                	mv	s2,a0
    800050a4:	cd21                	beqz	a0,800050fc <sys_link+0xce>
  ilock(dp);
    800050a6:	bdcfe0ef          	jal	80003482 <ilock>
  if(dp->dev != ip->dev || dirlink(dp, name, ip->inum) < 0){
    800050aa:	854a                	mv	a0,s2
    800050ac:	00092703          	lw	a4,0(s2)
    800050b0:	409c                	lw	a5,0(s1)
    800050b2:	04f71263          	bne	a4,a5,800050f6 <sys_link+0xc8>
    800050b6:	40d0                	lw	a2,4(s1)
    800050b8:	fd040593          	addi	a1,s0,-48
    800050bc:	b4bfe0ef          	jal	80003c06 <dirlink>
    800050c0:	02054b63          	bltz	a0,800050f6 <sys_link+0xc8>
  iunlockput(dp);
    800050c4:	854a                	mv	a0,s2
    800050c6:	dc8fe0ef          	jal	8000368e <iunlockput>
  iput(ip);
    800050ca:	8526                	mv	a0,s1
    800050cc:	d38fe0ef          	jal	80003604 <iput>
  end_op();
    800050d0:	e2ffe0ef          	jal	80003efe <end_op>
  return 0;
    800050d4:	4781                	li	a5,0
    800050d6:	64f2                	ld	s1,280(sp)
    800050d8:	6952                	ld	s2,272(sp)
    800050da:	a0a1                	j	80005122 <sys_link+0xf4>
    end_op();
    800050dc:	e23fe0ef          	jal	80003efe <end_op>
    return -1;
    800050e0:	57fd                	li	a5,-1
    800050e2:	64f2                	ld	s1,280(sp)
    800050e4:	a83d                	j	80005122 <sys_link+0xf4>
    iunlockput(ip);
    800050e6:	8526                	mv	a0,s1
    800050e8:	da6fe0ef          	jal	8000368e <iunlockput>
    end_op();
    800050ec:	e13fe0ef          	jal	80003efe <end_op>
    return -1;
    800050f0:	57fd                	li	a5,-1
    800050f2:	64f2                	ld	s1,280(sp)
    800050f4:	a03d                	j	80005122 <sys_link+0xf4>
    iunlockput(dp);
    800050f6:	854a                	mv	a0,s2
    800050f8:	d96fe0ef          	jal	8000368e <iunlockput>
  ilock(ip);
    800050fc:	8526                	mv	a0,s1
    800050fe:	b84fe0ef          	jal	80003482 <ilock>
  ip->nlink--;
    80005102:	04a4d783          	lhu	a5,74(s1)
    80005106:	37fd                	addiw	a5,a5,-1
    80005108:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    8000510c:	8526                	mv	a0,s1
    8000510e:	ac0fe0ef          	jal	800033ce <iupdate>
  iunlockput(ip);
    80005112:	8526                	mv	a0,s1
    80005114:	d7afe0ef          	jal	8000368e <iunlockput>
  end_op();
    80005118:	de7fe0ef          	jal	80003efe <end_op>
  return -1;
    8000511c:	57fd                	li	a5,-1
    8000511e:	64f2                	ld	s1,280(sp)
    80005120:	6952                	ld	s2,272(sp)
}
    80005122:	853e                	mv	a0,a5
    80005124:	70b2                	ld	ra,296(sp)
    80005126:	7412                	ld	s0,288(sp)
    80005128:	6155                	addi	sp,sp,304
    8000512a:	8082                	ret

000000008000512c <sys_unlink>:
{
    8000512c:	7151                	addi	sp,sp,-240
    8000512e:	f586                	sd	ra,232(sp)
    80005130:	f1a2                	sd	s0,224(sp)
    80005132:	1980                	addi	s0,sp,240
  if(argstr(0, path, MAXPATH) < 0)
    80005134:	08000613          	li	a2,128
    80005138:	f3040593          	addi	a1,s0,-208
    8000513c:	4501                	li	a0,0
    8000513e:	9c3fd0ef          	jal	80002b00 <argstr>
    80005142:	14054d63          	bltz	a0,8000529c <sys_unlink+0x170>
    80005146:	eda6                	sd	s1,216(sp)
  begin_op();
    80005148:	d47fe0ef          	jal	80003e8e <begin_op>
  if((dp = nameiparent(path, name)) == 0){
    8000514c:	fb040593          	addi	a1,s0,-80
    80005150:	f3040513          	addi	a0,s0,-208
    80005154:	b77fe0ef          	jal	80003cca <nameiparent>
    80005158:	84aa                	mv	s1,a0
    8000515a:	c955                	beqz	a0,8000520e <sys_unlink+0xe2>
  ilock(dp);
    8000515c:	b26fe0ef          	jal	80003482 <ilock>
  if(namecmp(name, ".") == 0 || namecmp(name, "..") == 0)
    80005160:	00002597          	auipc	a1,0x2
    80005164:	63058593          	addi	a1,a1,1584 # 80007790 <etext+0x790>
    80005168:	fb040513          	addi	a0,s0,-80
    8000516c:	89bfe0ef          	jal	80003a06 <namecmp>
    80005170:	10050b63          	beqz	a0,80005286 <sys_unlink+0x15a>
    80005174:	00002597          	auipc	a1,0x2
    80005178:	62458593          	addi	a1,a1,1572 # 80007798 <etext+0x798>
    8000517c:	fb040513          	addi	a0,s0,-80
    80005180:	887fe0ef          	jal	80003a06 <namecmp>
    80005184:	10050163          	beqz	a0,80005286 <sys_unlink+0x15a>
    80005188:	e9ca                	sd	s2,208(sp)
  if((ip = dirlookup(dp, name, &off)) == 0)
    8000518a:	f2c40613          	addi	a2,s0,-212
    8000518e:	fb040593          	addi	a1,s0,-80
    80005192:	8526                	mv	a0,s1
    80005194:	889fe0ef          	jal	80003a1c <dirlookup>
    80005198:	892a                	mv	s2,a0
    8000519a:	0e050563          	beqz	a0,80005284 <sys_unlink+0x158>
    8000519e:	e5ce                	sd	s3,200(sp)
  ilock(ip);
    800051a0:	ae2fe0ef          	jal	80003482 <ilock>
  if(ip->nlink < 1)
    800051a4:	04a91783          	lh	a5,74(s2)
    800051a8:	06f05863          	blez	a5,80005218 <sys_unlink+0xec>
  if(ip->type == T_DIR && !isdirempty(ip)){
    800051ac:	04491703          	lh	a4,68(s2)
    800051b0:	4785                	li	a5,1
    800051b2:	06f70963          	beq	a4,a5,80005224 <sys_unlink+0xf8>
  memset(&de, 0, sizeof(de));
    800051b6:	fc040993          	addi	s3,s0,-64
    800051ba:	4641                	li	a2,16
    800051bc:	4581                	li	a1,0
    800051be:	854e                	mv	a0,s3
    800051c0:	b39fb0ef          	jal	80000cf8 <memset>
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    800051c4:	4741                	li	a4,16
    800051c6:	f2c42683          	lw	a3,-212(s0)
    800051ca:	864e                	mv	a2,s3
    800051cc:	4581                	li	a1,0
    800051ce:	8526                	mv	a0,s1
    800051d0:	f36fe0ef          	jal	80003906 <writei>
    800051d4:	47c1                	li	a5,16
    800051d6:	08f51863          	bne	a0,a5,80005266 <sys_unlink+0x13a>
  if(ip->type == T_DIR){
    800051da:	04491703          	lh	a4,68(s2)
    800051de:	4785                	li	a5,1
    800051e0:	08f70963          	beq	a4,a5,80005272 <sys_unlink+0x146>
  iunlockput(dp);
    800051e4:	8526                	mv	a0,s1
    800051e6:	ca8fe0ef          	jal	8000368e <iunlockput>
  ip->nlink--;
    800051ea:	04a95783          	lhu	a5,74(s2)
    800051ee:	37fd                	addiw	a5,a5,-1
    800051f0:	04f91523          	sh	a5,74(s2)
  iupdate(ip);
    800051f4:	854a                	mv	a0,s2
    800051f6:	9d8fe0ef          	jal	800033ce <iupdate>
  iunlockput(ip);
    800051fa:	854a                	mv	a0,s2
    800051fc:	c92fe0ef          	jal	8000368e <iunlockput>
  end_op();
    80005200:	cfffe0ef          	jal	80003efe <end_op>
  return 0;
    80005204:	4501                	li	a0,0
    80005206:	64ee                	ld	s1,216(sp)
    80005208:	694e                	ld	s2,208(sp)
    8000520a:	69ae                	ld	s3,200(sp)
    8000520c:	a061                	j	80005294 <sys_unlink+0x168>
    end_op();
    8000520e:	cf1fe0ef          	jal	80003efe <end_op>
    return -1;
    80005212:	557d                	li	a0,-1
    80005214:	64ee                	ld	s1,216(sp)
    80005216:	a8bd                	j	80005294 <sys_unlink+0x168>
    panic("unlink: nlink < 1");
    80005218:	00002517          	auipc	a0,0x2
    8000521c:	58850513          	addi	a0,a0,1416 # 800077a0 <etext+0x7a0>
    80005220:	e04fb0ef          	jal	80000824 <panic>
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
    80005224:	04c92703          	lw	a4,76(s2)
    80005228:	02000793          	li	a5,32
    8000522c:	f8e7f5e3          	bgeu	a5,a4,800051b6 <sys_unlink+0x8a>
    80005230:	89be                	mv	s3,a5
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80005232:	4741                	li	a4,16
    80005234:	86ce                	mv	a3,s3
    80005236:	f1840613          	addi	a2,s0,-232
    8000523a:	4581                	li	a1,0
    8000523c:	854a                	mv	a0,s2
    8000523e:	dd6fe0ef          	jal	80003814 <readi>
    80005242:	47c1                	li	a5,16
    80005244:	00f51b63          	bne	a0,a5,8000525a <sys_unlink+0x12e>
    if(de.inum != 0)
    80005248:	f1845783          	lhu	a5,-232(s0)
    8000524c:	ebb1                	bnez	a5,800052a0 <sys_unlink+0x174>
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
    8000524e:	29c1                	addiw	s3,s3,16
    80005250:	04c92783          	lw	a5,76(s2)
    80005254:	fcf9efe3          	bltu	s3,a5,80005232 <sys_unlink+0x106>
    80005258:	bfb9                	j	800051b6 <sys_unlink+0x8a>
      panic("isdirempty: readi");
    8000525a:	00002517          	auipc	a0,0x2
    8000525e:	55e50513          	addi	a0,a0,1374 # 800077b8 <etext+0x7b8>
    80005262:	dc2fb0ef          	jal	80000824 <panic>
    panic("unlink: writei");
    80005266:	00002517          	auipc	a0,0x2
    8000526a:	56a50513          	addi	a0,a0,1386 # 800077d0 <etext+0x7d0>
    8000526e:	db6fb0ef          	jal	80000824 <panic>
    dp->nlink--;
    80005272:	04a4d783          	lhu	a5,74(s1)
    80005276:	37fd                	addiw	a5,a5,-1
    80005278:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    8000527c:	8526                	mv	a0,s1
    8000527e:	950fe0ef          	jal	800033ce <iupdate>
    80005282:	b78d                	j	800051e4 <sys_unlink+0xb8>
    80005284:	694e                	ld	s2,208(sp)
  iunlockput(dp);
    80005286:	8526                	mv	a0,s1
    80005288:	c06fe0ef          	jal	8000368e <iunlockput>
  end_op();
    8000528c:	c73fe0ef          	jal	80003efe <end_op>
  return -1;
    80005290:	557d                	li	a0,-1
    80005292:	64ee                	ld	s1,216(sp)
}
    80005294:	70ae                	ld	ra,232(sp)
    80005296:	740e                	ld	s0,224(sp)
    80005298:	616d                	addi	sp,sp,240
    8000529a:	8082                	ret
    return -1;
    8000529c:	557d                	li	a0,-1
    8000529e:	bfdd                	j	80005294 <sys_unlink+0x168>
    iunlockput(ip);
    800052a0:	854a                	mv	a0,s2
    800052a2:	becfe0ef          	jal	8000368e <iunlockput>
    goto bad;
    800052a6:	694e                	ld	s2,208(sp)
    800052a8:	69ae                	ld	s3,200(sp)
    800052aa:	bff1                	j	80005286 <sys_unlink+0x15a>

00000000800052ac <sys_open>:

uint64
sys_open(void)
{
    800052ac:	7131                	addi	sp,sp,-192
    800052ae:	fd06                	sd	ra,184(sp)
    800052b0:	f922                	sd	s0,176(sp)
    800052b2:	0180                	addi	s0,sp,192
  int fd, omode;
  struct file *f;
  struct inode *ip;
  int n;

  argint(1, &omode);
    800052b4:	f4c40593          	addi	a1,s0,-180
    800052b8:	4505                	li	a0,1
    800052ba:	80ffd0ef          	jal	80002ac8 <argint>
  if((n = argstr(0, path, MAXPATH)) < 0)
    800052be:	08000613          	li	a2,128
    800052c2:	f5040593          	addi	a1,s0,-176
    800052c6:	4501                	li	a0,0
    800052c8:	839fd0ef          	jal	80002b00 <argstr>
    800052cc:	87aa                	mv	a5,a0
    return -1;
    800052ce:	557d                	li	a0,-1
  if((n = argstr(0, path, MAXPATH)) < 0)
    800052d0:	0a07c363          	bltz	a5,80005376 <sys_open+0xca>
    800052d4:	f526                	sd	s1,168(sp)

  begin_op();
    800052d6:	bb9fe0ef          	jal	80003e8e <begin_op>

  if(omode & O_CREATE){
    800052da:	f4c42783          	lw	a5,-180(s0)
    800052de:	2007f793          	andi	a5,a5,512
    800052e2:	c3dd                	beqz	a5,80005388 <sys_open+0xdc>
    ip = create(path, T_FILE, 0, 0);
    800052e4:	4681                	li	a3,0
    800052e6:	4601                	li	a2,0
    800052e8:	4589                	li	a1,2
    800052ea:	f5040513          	addi	a0,s0,-176
    800052ee:	aafff0ef          	jal	80004d9c <create>
    800052f2:	84aa                	mv	s1,a0
    if(ip == 0){
    800052f4:	c549                	beqz	a0,8000537e <sys_open+0xd2>
      end_op();
      return -1;
    }
  }

  if(ip->type == T_DEVICE && (ip->major < 0 || ip->major >= NDEV)){
    800052f6:	04449703          	lh	a4,68(s1)
    800052fa:	478d                	li	a5,3
    800052fc:	00f71763          	bne	a4,a5,8000530a <sys_open+0x5e>
    80005300:	0464d703          	lhu	a4,70(s1)
    80005304:	47a5                	li	a5,9
    80005306:	0ae7ee63          	bltu	a5,a4,800053c2 <sys_open+0x116>
    8000530a:	f14a                	sd	s2,160(sp)
    iunlockput(ip);
    end_op();
    return -1;
  }

  if((f = filealloc()) == 0 || (fd = fdalloc(f)) < 0){
    8000530c:	f03fe0ef          	jal	8000420e <filealloc>
    80005310:	892a                	mv	s2,a0
    80005312:	c561                	beqz	a0,800053da <sys_open+0x12e>
    80005314:	ed4e                	sd	s3,152(sp)
    80005316:	a47ff0ef          	jal	80004d5c <fdalloc>
    8000531a:	89aa                	mv	s3,a0
    8000531c:	0a054b63          	bltz	a0,800053d2 <sys_open+0x126>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if(ip->type == T_DEVICE){
    80005320:	04449703          	lh	a4,68(s1)
    80005324:	478d                	li	a5,3
    80005326:	0cf70363          	beq	a4,a5,800053ec <sys_open+0x140>
    f->type = FD_DEVICE;
    f->major = ip->major;
  } else {
    f->type = FD_INODE;
    8000532a:	4789                	li	a5,2
    8000532c:	00f92023          	sw	a5,0(s2)
    f->off = 0;
    80005330:	02092023          	sw	zero,32(s2)
  }
  f->ip = ip;
    80005334:	00993c23          	sd	s1,24(s2)
  f->readable = !(omode & O_WRONLY);
    80005338:	f4c42783          	lw	a5,-180(s0)
    8000533c:	0017f713          	andi	a4,a5,1
    80005340:	00174713          	xori	a4,a4,1
    80005344:	00e90423          	sb	a4,8(s2)
  f->writable = (omode & O_WRONLY) || (omode & O_RDWR);
    80005348:	0037f713          	andi	a4,a5,3
    8000534c:	00e03733          	snez	a4,a4
    80005350:	00e904a3          	sb	a4,9(s2)

  if((omode & O_TRUNC) && ip->type == T_FILE){
    80005354:	4007f793          	andi	a5,a5,1024
    80005358:	c791                	beqz	a5,80005364 <sys_open+0xb8>
    8000535a:	04449703          	lh	a4,68(s1)
    8000535e:	4789                	li	a5,2
    80005360:	08f70d63          	beq	a4,a5,800053fa <sys_open+0x14e>
    itrunc(ip);
  }

  iunlock(ip);
    80005364:	8526                	mv	a0,s1
    80005366:	9cafe0ef          	jal	80003530 <iunlock>
  end_op();
    8000536a:	b95fe0ef          	jal	80003efe <end_op>

  return fd;
    8000536e:	854e                	mv	a0,s3
    80005370:	74aa                	ld	s1,168(sp)
    80005372:	790a                	ld	s2,160(sp)
    80005374:	69ea                	ld	s3,152(sp)
}
    80005376:	70ea                	ld	ra,184(sp)
    80005378:	744a                	ld	s0,176(sp)
    8000537a:	6129                	addi	sp,sp,192
    8000537c:	8082                	ret
      end_op();
    8000537e:	b81fe0ef          	jal	80003efe <end_op>
      return -1;
    80005382:	557d                	li	a0,-1
    80005384:	74aa                	ld	s1,168(sp)
    80005386:	bfc5                	j	80005376 <sys_open+0xca>
    if((ip = namei(path)) == 0){
    80005388:	f5040513          	addi	a0,s0,-176
    8000538c:	925fe0ef          	jal	80003cb0 <namei>
    80005390:	84aa                	mv	s1,a0
    80005392:	c11d                	beqz	a0,800053b8 <sys_open+0x10c>
    ilock(ip);
    80005394:	8eefe0ef          	jal	80003482 <ilock>
    if(ip->type == T_DIR && omode != O_RDONLY){
    80005398:	04449703          	lh	a4,68(s1)
    8000539c:	4785                	li	a5,1
    8000539e:	f4f71ce3          	bne	a4,a5,800052f6 <sys_open+0x4a>
    800053a2:	f4c42783          	lw	a5,-180(s0)
    800053a6:	d3b5                	beqz	a5,8000530a <sys_open+0x5e>
      iunlockput(ip);
    800053a8:	8526                	mv	a0,s1
    800053aa:	ae4fe0ef          	jal	8000368e <iunlockput>
      end_op();
    800053ae:	b51fe0ef          	jal	80003efe <end_op>
      return -1;
    800053b2:	557d                	li	a0,-1
    800053b4:	74aa                	ld	s1,168(sp)
    800053b6:	b7c1                	j	80005376 <sys_open+0xca>
      end_op();
    800053b8:	b47fe0ef          	jal	80003efe <end_op>
      return -1;
    800053bc:	557d                	li	a0,-1
    800053be:	74aa                	ld	s1,168(sp)
    800053c0:	bf5d                	j	80005376 <sys_open+0xca>
    iunlockput(ip);
    800053c2:	8526                	mv	a0,s1
    800053c4:	acafe0ef          	jal	8000368e <iunlockput>
    end_op();
    800053c8:	b37fe0ef          	jal	80003efe <end_op>
    return -1;
    800053cc:	557d                	li	a0,-1
    800053ce:	74aa                	ld	s1,168(sp)
    800053d0:	b75d                	j	80005376 <sys_open+0xca>
      fileclose(f);
    800053d2:	854a                	mv	a0,s2
    800053d4:	edffe0ef          	jal	800042b2 <fileclose>
    800053d8:	69ea                	ld	s3,152(sp)
    iunlockput(ip);
    800053da:	8526                	mv	a0,s1
    800053dc:	ab2fe0ef          	jal	8000368e <iunlockput>
    end_op();
    800053e0:	b1ffe0ef          	jal	80003efe <end_op>
    return -1;
    800053e4:	557d                	li	a0,-1
    800053e6:	74aa                	ld	s1,168(sp)
    800053e8:	790a                	ld	s2,160(sp)
    800053ea:	b771                	j	80005376 <sys_open+0xca>
    f->type = FD_DEVICE;
    800053ec:	00e92023          	sw	a4,0(s2)
    f->major = ip->major;
    800053f0:	04649783          	lh	a5,70(s1)
    800053f4:	02f91223          	sh	a5,36(s2)
    800053f8:	bf35                	j	80005334 <sys_open+0x88>
    itrunc(ip);
    800053fa:	8526                	mv	a0,s1
    800053fc:	974fe0ef          	jal	80003570 <itrunc>
    80005400:	b795                	j	80005364 <sys_open+0xb8>

0000000080005402 <sys_mkdir>:

uint64
sys_mkdir(void)
{
    80005402:	7175                	addi	sp,sp,-144
    80005404:	e506                	sd	ra,136(sp)
    80005406:	e122                	sd	s0,128(sp)
    80005408:	0900                	addi	s0,sp,144
  char path[MAXPATH];
  struct inode *ip;

  begin_op();
    8000540a:	a85fe0ef          	jal	80003e8e <begin_op>
  if(argstr(0, path, MAXPATH) < 0 || (ip = create(path, T_DIR, 0, 0)) == 0){
    8000540e:	08000613          	li	a2,128
    80005412:	f7040593          	addi	a1,s0,-144
    80005416:	4501                	li	a0,0
    80005418:	ee8fd0ef          	jal	80002b00 <argstr>
    8000541c:	02054363          	bltz	a0,80005442 <sys_mkdir+0x40>
    80005420:	4681                	li	a3,0
    80005422:	4601                	li	a2,0
    80005424:	4585                	li	a1,1
    80005426:	f7040513          	addi	a0,s0,-144
    8000542a:	973ff0ef          	jal	80004d9c <create>
    8000542e:	c911                	beqz	a0,80005442 <sys_mkdir+0x40>
    end_op();
    return -1;
  }
  iunlockput(ip);
    80005430:	a5efe0ef          	jal	8000368e <iunlockput>
  end_op();
    80005434:	acbfe0ef          	jal	80003efe <end_op>
  return 0;
    80005438:	4501                	li	a0,0
}
    8000543a:	60aa                	ld	ra,136(sp)
    8000543c:	640a                	ld	s0,128(sp)
    8000543e:	6149                	addi	sp,sp,144
    80005440:	8082                	ret
    end_op();
    80005442:	abdfe0ef          	jal	80003efe <end_op>
    return -1;
    80005446:	557d                	li	a0,-1
    80005448:	bfcd                	j	8000543a <sys_mkdir+0x38>

000000008000544a <sys_mknod>:

uint64
sys_mknod(void)
{
    8000544a:	7135                	addi	sp,sp,-160
    8000544c:	ed06                	sd	ra,152(sp)
    8000544e:	e922                	sd	s0,144(sp)
    80005450:	1100                	addi	s0,sp,160
  struct inode *ip;
  char path[MAXPATH];
  int major, minor;

  begin_op();
    80005452:	a3dfe0ef          	jal	80003e8e <begin_op>
  argint(1, &major);
    80005456:	f6c40593          	addi	a1,s0,-148
    8000545a:	4505                	li	a0,1
    8000545c:	e6cfd0ef          	jal	80002ac8 <argint>
  argint(2, &minor);
    80005460:	f6840593          	addi	a1,s0,-152
    80005464:	4509                	li	a0,2
    80005466:	e62fd0ef          	jal	80002ac8 <argint>
  if((argstr(0, path, MAXPATH)) < 0 ||
    8000546a:	08000613          	li	a2,128
    8000546e:	f7040593          	addi	a1,s0,-144
    80005472:	4501                	li	a0,0
    80005474:	e8cfd0ef          	jal	80002b00 <argstr>
    80005478:	02054563          	bltz	a0,800054a2 <sys_mknod+0x58>
     (ip = create(path, T_DEVICE, major, minor)) == 0){
    8000547c:	f6841683          	lh	a3,-152(s0)
    80005480:	f6c41603          	lh	a2,-148(s0)
    80005484:	458d                	li	a1,3
    80005486:	f7040513          	addi	a0,s0,-144
    8000548a:	913ff0ef          	jal	80004d9c <create>
  if((argstr(0, path, MAXPATH)) < 0 ||
    8000548e:	c911                	beqz	a0,800054a2 <sys_mknod+0x58>
    end_op();
    return -1;
  }
  iunlockput(ip);
    80005490:	9fefe0ef          	jal	8000368e <iunlockput>
  end_op();
    80005494:	a6bfe0ef          	jal	80003efe <end_op>
  return 0;
    80005498:	4501                	li	a0,0
}
    8000549a:	60ea                	ld	ra,152(sp)
    8000549c:	644a                	ld	s0,144(sp)
    8000549e:	610d                	addi	sp,sp,160
    800054a0:	8082                	ret
    end_op();
    800054a2:	a5dfe0ef          	jal	80003efe <end_op>
    return -1;
    800054a6:	557d                	li	a0,-1
    800054a8:	bfcd                	j	8000549a <sys_mknod+0x50>

00000000800054aa <sys_chdir>:

uint64
sys_chdir(void)
{
    800054aa:	7135                	addi	sp,sp,-160
    800054ac:	ed06                	sd	ra,152(sp)
    800054ae:	e922                	sd	s0,144(sp)
    800054b0:	e14a                	sd	s2,128(sp)
    800054b2:	1100                	addi	s0,sp,160
  char path[MAXPATH];
  struct inode *ip;
  struct proc *p = myproc();
    800054b4:	ec0fc0ef          	jal	80001b74 <myproc>
    800054b8:	892a                	mv	s2,a0
  
  begin_op();
    800054ba:	9d5fe0ef          	jal	80003e8e <begin_op>
  if(argstr(0, path, MAXPATH) < 0 || (ip = namei(path)) == 0){
    800054be:	08000613          	li	a2,128
    800054c2:	f6040593          	addi	a1,s0,-160
    800054c6:	4501                	li	a0,0
    800054c8:	e38fd0ef          	jal	80002b00 <argstr>
    800054cc:	04054363          	bltz	a0,80005512 <sys_chdir+0x68>
    800054d0:	e526                	sd	s1,136(sp)
    800054d2:	f6040513          	addi	a0,s0,-160
    800054d6:	fdafe0ef          	jal	80003cb0 <namei>
    800054da:	84aa                	mv	s1,a0
    800054dc:	c915                	beqz	a0,80005510 <sys_chdir+0x66>
    end_op();
    return -1;
  }
  ilock(ip);
    800054de:	fa5fd0ef          	jal	80003482 <ilock>
  if(ip->type != T_DIR){
    800054e2:	04449703          	lh	a4,68(s1)
    800054e6:	4785                	li	a5,1
    800054e8:	02f71963          	bne	a4,a5,8000551a <sys_chdir+0x70>
    iunlockput(ip);
    end_op();
    return -1;
  }
  iunlock(ip);
    800054ec:	8526                	mv	a0,s1
    800054ee:	842fe0ef          	jal	80003530 <iunlock>
  iput(p->cwd);
    800054f2:	15093503          	ld	a0,336(s2)
    800054f6:	90efe0ef          	jal	80003604 <iput>
  end_op();
    800054fa:	a05fe0ef          	jal	80003efe <end_op>
  p->cwd = ip;
    800054fe:	14993823          	sd	s1,336(s2)
  return 0;
    80005502:	4501                	li	a0,0
    80005504:	64aa                	ld	s1,136(sp)
}
    80005506:	60ea                	ld	ra,152(sp)
    80005508:	644a                	ld	s0,144(sp)
    8000550a:	690a                	ld	s2,128(sp)
    8000550c:	610d                	addi	sp,sp,160
    8000550e:	8082                	ret
    80005510:	64aa                	ld	s1,136(sp)
    end_op();
    80005512:	9edfe0ef          	jal	80003efe <end_op>
    return -1;
    80005516:	557d                	li	a0,-1
    80005518:	b7fd                	j	80005506 <sys_chdir+0x5c>
    iunlockput(ip);
    8000551a:	8526                	mv	a0,s1
    8000551c:	972fe0ef          	jal	8000368e <iunlockput>
    end_op();
    80005520:	9dffe0ef          	jal	80003efe <end_op>
    return -1;
    80005524:	557d                	li	a0,-1
    80005526:	64aa                	ld	s1,136(sp)
    80005528:	bff9                	j	80005506 <sys_chdir+0x5c>

000000008000552a <sys_exec>:

uint64
sys_exec(void)
{
    8000552a:	7105                	addi	sp,sp,-480
    8000552c:	ef86                	sd	ra,472(sp)
    8000552e:	eba2                	sd	s0,464(sp)
    80005530:	1380                	addi	s0,sp,480
  char path[MAXPATH], *argv[MAXARG];
  int i;
  uint64 uargv, uarg;

  argaddr(1, &uargv);
    80005532:	e2840593          	addi	a1,s0,-472
    80005536:	4505                	li	a0,1
    80005538:	dacfd0ef          	jal	80002ae4 <argaddr>
  if(argstr(0, path, MAXPATH) < 0) {
    8000553c:	08000613          	li	a2,128
    80005540:	f3040593          	addi	a1,s0,-208
    80005544:	4501                	li	a0,0
    80005546:	dbafd0ef          	jal	80002b00 <argstr>
    8000554a:	87aa                	mv	a5,a0
    return -1;
    8000554c:	557d                	li	a0,-1
  if(argstr(0, path, MAXPATH) < 0) {
    8000554e:	0e07c063          	bltz	a5,8000562e <sys_exec+0x104>
    80005552:	e7a6                	sd	s1,456(sp)
    80005554:	e3ca                	sd	s2,448(sp)
    80005556:	ff4e                	sd	s3,440(sp)
    80005558:	fb52                	sd	s4,432(sp)
    8000555a:	f756                	sd	s5,424(sp)
    8000555c:	f35a                	sd	s6,416(sp)
    8000555e:	ef5e                	sd	s7,408(sp)
  }
  memset(argv, 0, sizeof(argv));
    80005560:	e3040a13          	addi	s4,s0,-464
    80005564:	10000613          	li	a2,256
    80005568:	4581                	li	a1,0
    8000556a:	8552                	mv	a0,s4
    8000556c:	f8cfb0ef          	jal	80000cf8 <memset>
  for(i=0;; i++){
    if(i >= NELEM(argv)){
    80005570:	84d2                	mv	s1,s4
  memset(argv, 0, sizeof(argv));
    80005572:	89d2                	mv	s3,s4
    80005574:	4901                	li	s2,0
      goto bad;
    }
    if(fetchaddr(uargv+sizeof(uint64)*i, (uint64*)&uarg) < 0){
    80005576:	e2040a93          	addi	s5,s0,-480
      break;
    }
    argv[i] = kalloc();
    if(argv[i] == 0)
      goto bad;
    if(fetchstr(uarg, argv[i], PGSIZE) < 0)
    8000557a:	6b05                	lui	s6,0x1
    if(i >= NELEM(argv)){
    8000557c:	02000b93          	li	s7,32
    if(fetchaddr(uargv+sizeof(uint64)*i, (uint64*)&uarg) < 0){
    80005580:	00391513          	slli	a0,s2,0x3
    80005584:	85d6                	mv	a1,s5
    80005586:	e2843783          	ld	a5,-472(s0)
    8000558a:	953e                	add	a0,a0,a5
    8000558c:	cb2fd0ef          	jal	80002a3e <fetchaddr>
    80005590:	02054663          	bltz	a0,800055bc <sys_exec+0x92>
    if(uarg == 0){
    80005594:	e2043783          	ld	a5,-480(s0)
    80005598:	c7a1                	beqz	a5,800055e0 <sys_exec+0xb6>
    argv[i] = kalloc();
    8000559a:	daafb0ef          	jal	80000b44 <kalloc>
    8000559e:	85aa                	mv	a1,a0
    800055a0:	00a9b023          	sd	a0,0(s3)
    if(argv[i] == 0)
    800055a4:	cd01                	beqz	a0,800055bc <sys_exec+0x92>
    if(fetchstr(uarg, argv[i], PGSIZE) < 0)
    800055a6:	865a                	mv	a2,s6
    800055a8:	e2043503          	ld	a0,-480(s0)
    800055ac:	cdcfd0ef          	jal	80002a88 <fetchstr>
    800055b0:	00054663          	bltz	a0,800055bc <sys_exec+0x92>
    if(i >= NELEM(argv)){
    800055b4:	0905                	addi	s2,s2,1
    800055b6:	09a1                	addi	s3,s3,8
    800055b8:	fd7914e3          	bne	s2,s7,80005580 <sys_exec+0x56>
    kfree(argv[i]);

  return ret;

 bad:
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    800055bc:	100a0a13          	addi	s4,s4,256
    800055c0:	6088                	ld	a0,0(s1)
    800055c2:	cd31                	beqz	a0,8000561e <sys_exec+0xf4>
    kfree(argv[i]);
    800055c4:	c98fb0ef          	jal	80000a5c <kfree>
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    800055c8:	04a1                	addi	s1,s1,8
    800055ca:	ff449be3          	bne	s1,s4,800055c0 <sys_exec+0x96>
  return -1;
    800055ce:	557d                	li	a0,-1
    800055d0:	64be                	ld	s1,456(sp)
    800055d2:	691e                	ld	s2,448(sp)
    800055d4:	79fa                	ld	s3,440(sp)
    800055d6:	7a5a                	ld	s4,432(sp)
    800055d8:	7aba                	ld	s5,424(sp)
    800055da:	7b1a                	ld	s6,416(sp)
    800055dc:	6bfa                	ld	s7,408(sp)
    800055de:	a881                	j	8000562e <sys_exec+0x104>
      argv[i] = 0;
    800055e0:	0009079b          	sext.w	a5,s2
    800055e4:	e3040593          	addi	a1,s0,-464
    800055e8:	078e                	slli	a5,a5,0x3
    800055ea:	97ae                	add	a5,a5,a1
    800055ec:	0007b023          	sd	zero,0(a5)
  int ret = kexec(path, argv);
    800055f0:	f3040513          	addi	a0,s0,-208
    800055f4:	b0aff0ef          	jal	800048fe <kexec>
    800055f8:	892a                	mv	s2,a0
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    800055fa:	100a0a13          	addi	s4,s4,256
    800055fe:	6088                	ld	a0,0(s1)
    80005600:	c511                	beqz	a0,8000560c <sys_exec+0xe2>
    kfree(argv[i]);
    80005602:	c5afb0ef          	jal	80000a5c <kfree>
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005606:	04a1                	addi	s1,s1,8
    80005608:	ff449be3          	bne	s1,s4,800055fe <sys_exec+0xd4>
  return ret;
    8000560c:	854a                	mv	a0,s2
    8000560e:	64be                	ld	s1,456(sp)
    80005610:	691e                	ld	s2,448(sp)
    80005612:	79fa                	ld	s3,440(sp)
    80005614:	7a5a                	ld	s4,432(sp)
    80005616:	7aba                	ld	s5,424(sp)
    80005618:	7b1a                	ld	s6,416(sp)
    8000561a:	6bfa                	ld	s7,408(sp)
    8000561c:	a809                	j	8000562e <sys_exec+0x104>
  return -1;
    8000561e:	557d                	li	a0,-1
    80005620:	64be                	ld	s1,456(sp)
    80005622:	691e                	ld	s2,448(sp)
    80005624:	79fa                	ld	s3,440(sp)
    80005626:	7a5a                	ld	s4,432(sp)
    80005628:	7aba                	ld	s5,424(sp)
    8000562a:	7b1a                	ld	s6,416(sp)
    8000562c:	6bfa                	ld	s7,408(sp)
}
    8000562e:	60fe                	ld	ra,472(sp)
    80005630:	645e                	ld	s0,464(sp)
    80005632:	613d                	addi	sp,sp,480
    80005634:	8082                	ret

0000000080005636 <sys_pipe>:

uint64
sys_pipe(void)
{
    80005636:	7139                	addi	sp,sp,-64
    80005638:	fc06                	sd	ra,56(sp)
    8000563a:	f822                	sd	s0,48(sp)
    8000563c:	f426                	sd	s1,40(sp)
    8000563e:	0080                	addi	s0,sp,64
  uint64 fdarray; // user pointer to array of two integers
  struct file *rf, *wf;
  int fd0, fd1;
  struct proc *p = myproc();
    80005640:	d34fc0ef          	jal	80001b74 <myproc>
    80005644:	84aa                	mv	s1,a0

  argaddr(0, &fdarray);
    80005646:	fd840593          	addi	a1,s0,-40
    8000564a:	4501                	li	a0,0
    8000564c:	c98fd0ef          	jal	80002ae4 <argaddr>
  if(pipealloc(&rf, &wf) < 0)
    80005650:	fc840593          	addi	a1,s0,-56
    80005654:	fd040513          	addi	a0,s0,-48
    80005658:	f77fe0ef          	jal	800045ce <pipealloc>
    return -1;
    8000565c:	57fd                	li	a5,-1
  if(pipealloc(&rf, &wf) < 0)
    8000565e:	0a054763          	bltz	a0,8000570c <sys_pipe+0xd6>
  fd0 = -1;
    80005662:	fcf42223          	sw	a5,-60(s0)
  if((fd0 = fdalloc(rf)) < 0 || (fd1 = fdalloc(wf)) < 0){
    80005666:	fd043503          	ld	a0,-48(s0)
    8000566a:	ef2ff0ef          	jal	80004d5c <fdalloc>
    8000566e:	fca42223          	sw	a0,-60(s0)
    80005672:	08054463          	bltz	a0,800056fa <sys_pipe+0xc4>
    80005676:	fc843503          	ld	a0,-56(s0)
    8000567a:	ee2ff0ef          	jal	80004d5c <fdalloc>
    8000567e:	fca42023          	sw	a0,-64(s0)
    80005682:	06054263          	bltz	a0,800056e6 <sys_pipe+0xb0>
      p->ofile[fd0] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  if(copyout(p->pagetable, fdarray, (char*)&fd0, sizeof(fd0)) < 0 ||
    80005686:	4691                	li	a3,4
    80005688:	fc440613          	addi	a2,s0,-60
    8000568c:	fd843583          	ld	a1,-40(s0)
    80005690:	68a8                	ld	a0,80(s1)
    80005692:	fc3fb0ef          	jal	80001654 <copyout>
    80005696:	00054e63          	bltz	a0,800056b2 <sys_pipe+0x7c>
     copyout(p->pagetable, fdarray+sizeof(fd0), (char *)&fd1, sizeof(fd1)) < 0){
    8000569a:	4691                	li	a3,4
    8000569c:	fc040613          	addi	a2,s0,-64
    800056a0:	fd843583          	ld	a1,-40(s0)
    800056a4:	95b6                	add	a1,a1,a3
    800056a6:	68a8                	ld	a0,80(s1)
    800056a8:	fadfb0ef          	jal	80001654 <copyout>
    p->ofile[fd1] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  return 0;
    800056ac:	4781                	li	a5,0
  if(copyout(p->pagetable, fdarray, (char*)&fd0, sizeof(fd0)) < 0 ||
    800056ae:	04055f63          	bgez	a0,8000570c <sys_pipe+0xd6>
    p->ofile[fd0] = 0;
    800056b2:	fc442783          	lw	a5,-60(s0)
    800056b6:	078e                	slli	a5,a5,0x3
    800056b8:	0d078793          	addi	a5,a5,208
    800056bc:	97a6                	add	a5,a5,s1
    800056be:	0007b023          	sd	zero,0(a5)
    p->ofile[fd1] = 0;
    800056c2:	fc042783          	lw	a5,-64(s0)
    800056c6:	078e                	slli	a5,a5,0x3
    800056c8:	0d078793          	addi	a5,a5,208
    800056cc:	97a6                	add	a5,a5,s1
    800056ce:	0007b023          	sd	zero,0(a5)
    fileclose(rf);
    800056d2:	fd043503          	ld	a0,-48(s0)
    800056d6:	bddfe0ef          	jal	800042b2 <fileclose>
    fileclose(wf);
    800056da:	fc843503          	ld	a0,-56(s0)
    800056de:	bd5fe0ef          	jal	800042b2 <fileclose>
    return -1;
    800056e2:	57fd                	li	a5,-1
    800056e4:	a025                	j	8000570c <sys_pipe+0xd6>
    if(fd0 >= 0)
    800056e6:	fc442783          	lw	a5,-60(s0)
    800056ea:	0007c863          	bltz	a5,800056fa <sys_pipe+0xc4>
      p->ofile[fd0] = 0;
    800056ee:	078e                	slli	a5,a5,0x3
    800056f0:	0d078793          	addi	a5,a5,208
    800056f4:	97a6                	add	a5,a5,s1
    800056f6:	0007b023          	sd	zero,0(a5)
    fileclose(rf);
    800056fa:	fd043503          	ld	a0,-48(s0)
    800056fe:	bb5fe0ef          	jal	800042b2 <fileclose>
    fileclose(wf);
    80005702:	fc843503          	ld	a0,-56(s0)
    80005706:	badfe0ef          	jal	800042b2 <fileclose>
    return -1;
    8000570a:	57fd                	li	a5,-1
}
    8000570c:	853e                	mv	a0,a5
    8000570e:	70e2                	ld	ra,56(sp)
    80005710:	7442                	ld	s0,48(sp)
    80005712:	74a2                	ld	s1,40(sp)
    80005714:	6121                	addi	sp,sp,64
    80005716:	8082                	ret
	...

0000000080005720 <kernelvec>:
.globl kerneltrap
.globl kernelvec
.align 4
kernelvec:
        # make room to save registers.
        addi sp, sp, -256
    80005720:	7111                	addi	sp,sp,-256

        # save caller-saved registers.
        sd ra, 0(sp)
    80005722:	e006                	sd	ra,0(sp)
        # sd sp, 8(sp)
        sd gp, 16(sp)
    80005724:	e80e                	sd	gp,16(sp)
        sd tp, 24(sp)
    80005726:	ec12                	sd	tp,24(sp)
        sd t0, 32(sp)
    80005728:	f016                	sd	t0,32(sp)
        sd t1, 40(sp)
    8000572a:	f41a                	sd	t1,40(sp)
        sd t2, 48(sp)
    8000572c:	f81e                	sd	t2,48(sp)
        sd a0, 72(sp)
    8000572e:	e4aa                	sd	a0,72(sp)
        sd a1, 80(sp)
    80005730:	e8ae                	sd	a1,80(sp)
        sd a2, 88(sp)
    80005732:	ecb2                	sd	a2,88(sp)
        sd a3, 96(sp)
    80005734:	f0b6                	sd	a3,96(sp)
        sd a4, 104(sp)
    80005736:	f4ba                	sd	a4,104(sp)
        sd a5, 112(sp)
    80005738:	f8be                	sd	a5,112(sp)
        sd a6, 120(sp)
    8000573a:	fcc2                	sd	a6,120(sp)
        sd a7, 128(sp)
    8000573c:	e146                	sd	a7,128(sp)
        sd t3, 216(sp)
    8000573e:	edf2                	sd	t3,216(sp)
        sd t4, 224(sp)
    80005740:	f1f6                	sd	t4,224(sp)
        sd t5, 232(sp)
    80005742:	f5fa                	sd	t5,232(sp)
        sd t6, 240(sp)
    80005744:	f9fe                	sd	t6,240(sp)

        # call the C trap handler in trap.c
        call kerneltrap
    80005746:	a06fd0ef          	jal	8000294c <kerneltrap>

        # restore registers.
        ld ra, 0(sp)
    8000574a:	6082                	ld	ra,0(sp)
        # ld sp, 8(sp)
        ld gp, 16(sp)
    8000574c:	61c2                	ld	gp,16(sp)
        # not tp (contains hartid), in case we moved CPUs
        ld t0, 32(sp)
    8000574e:	7282                	ld	t0,32(sp)
        ld t1, 40(sp)
    80005750:	7322                	ld	t1,40(sp)
        ld t2, 48(sp)
    80005752:	73c2                	ld	t2,48(sp)
        ld a0, 72(sp)
    80005754:	6526                	ld	a0,72(sp)
        ld a1, 80(sp)
    80005756:	65c6                	ld	a1,80(sp)
        ld a2, 88(sp)
    80005758:	6666                	ld	a2,88(sp)
        ld a3, 96(sp)
    8000575a:	7686                	ld	a3,96(sp)
        ld a4, 104(sp)
    8000575c:	7726                	ld	a4,104(sp)
        ld a5, 112(sp)
    8000575e:	77c6                	ld	a5,112(sp)
        ld a6, 120(sp)
    80005760:	7866                	ld	a6,120(sp)
        ld a7, 128(sp)
    80005762:	688a                	ld	a7,128(sp)
        ld t3, 216(sp)
    80005764:	6e6e                	ld	t3,216(sp)
        ld t4, 224(sp)
    80005766:	7e8e                	ld	t4,224(sp)
        ld t5, 232(sp)
    80005768:	7f2e                	ld	t5,232(sp)
        ld t6, 240(sp)
    8000576a:	7fce                	ld	t6,240(sp)

        addi sp, sp, 256
    8000576c:	6111                	addi	sp,sp,256

        # return to whatever we were doing in the kernel.
        sret
    8000576e:	10200073          	sret
    80005772:	00000013          	nop
    80005776:	00000013          	nop
    8000577a:	00000013          	nop

000000008000577e <plicinit>:
// the riscv Platform Level Interrupt Controller (PLIC).
//

void
plicinit(void)
{
    8000577e:	1141                	addi	sp,sp,-16
    80005780:	e406                	sd	ra,8(sp)
    80005782:	e022                	sd	s0,0(sp)
    80005784:	0800                	addi	s0,sp,16
  // set desired IRQ priorities non-zero (otherwise disabled).
  *(uint32*)(PLIC + UART0_IRQ*4) = 1;
    80005786:	0c000737          	lui	a4,0xc000
    8000578a:	4785                	li	a5,1
    8000578c:	d71c                	sw	a5,40(a4)
  *(uint32*)(PLIC + VIRTIO0_IRQ*4) = 1;
    8000578e:	c35c                	sw	a5,4(a4)
}
    80005790:	60a2                	ld	ra,8(sp)
    80005792:	6402                	ld	s0,0(sp)
    80005794:	0141                	addi	sp,sp,16
    80005796:	8082                	ret

0000000080005798 <plicinithart>:

void
plicinithart(void)
{
    80005798:	1141                	addi	sp,sp,-16
    8000579a:	e406                	sd	ra,8(sp)
    8000579c:	e022                	sd	s0,0(sp)
    8000579e:	0800                	addi	s0,sp,16
  int hart = cpuid();
    800057a0:	ba0fc0ef          	jal	80001b40 <cpuid>
  
  // set enable bits for this hart's S-mode
  // for the uart and virtio disk.
  *(uint32*)PLIC_SENABLE(hart) = (1 << UART0_IRQ) | (1 << VIRTIO0_IRQ);
    800057a4:	0085171b          	slliw	a4,a0,0x8
    800057a8:	0c0027b7          	lui	a5,0xc002
    800057ac:	97ba                	add	a5,a5,a4
    800057ae:	40200713          	li	a4,1026
    800057b2:	08e7a023          	sw	a4,128(a5) # c002080 <_entry-0x73ffdf80>

  // set this hart's S-mode priority threshold to 0.
  *(uint32*)PLIC_SPRIORITY(hart) = 0;
    800057b6:	00d5151b          	slliw	a0,a0,0xd
    800057ba:	0c2017b7          	lui	a5,0xc201
    800057be:	97aa                	add	a5,a5,a0
    800057c0:	0007a023          	sw	zero,0(a5) # c201000 <_entry-0x73dff000>
}
    800057c4:	60a2                	ld	ra,8(sp)
    800057c6:	6402                	ld	s0,0(sp)
    800057c8:	0141                	addi	sp,sp,16
    800057ca:	8082                	ret

00000000800057cc <plic_claim>:

// ask the PLIC what interrupt we should serve.
int
plic_claim(void)
{
    800057cc:	1141                	addi	sp,sp,-16
    800057ce:	e406                	sd	ra,8(sp)
    800057d0:	e022                	sd	s0,0(sp)
    800057d2:	0800                	addi	s0,sp,16
  int hart = cpuid();
    800057d4:	b6cfc0ef          	jal	80001b40 <cpuid>
  int irq = *(uint32*)PLIC_SCLAIM(hart);
    800057d8:	00d5151b          	slliw	a0,a0,0xd
    800057dc:	0c2017b7          	lui	a5,0xc201
    800057e0:	97aa                	add	a5,a5,a0
  return irq;
}
    800057e2:	43c8                	lw	a0,4(a5)
    800057e4:	60a2                	ld	ra,8(sp)
    800057e6:	6402                	ld	s0,0(sp)
    800057e8:	0141                	addi	sp,sp,16
    800057ea:	8082                	ret

00000000800057ec <plic_complete>:

// tell the PLIC we've served this IRQ.
void
plic_complete(int irq)
{
    800057ec:	1101                	addi	sp,sp,-32
    800057ee:	ec06                	sd	ra,24(sp)
    800057f0:	e822                	sd	s0,16(sp)
    800057f2:	e426                	sd	s1,8(sp)
    800057f4:	1000                	addi	s0,sp,32
    800057f6:	84aa                	mv	s1,a0
  int hart = cpuid();
    800057f8:	b48fc0ef          	jal	80001b40 <cpuid>
  *(uint32*)PLIC_SCLAIM(hart) = irq;
    800057fc:	00d5179b          	slliw	a5,a0,0xd
    80005800:	0c201737          	lui	a4,0xc201
    80005804:	97ba                	add	a5,a5,a4
    80005806:	c3c4                	sw	s1,4(a5)
}
    80005808:	60e2                	ld	ra,24(sp)
    8000580a:	6442                	ld	s0,16(sp)
    8000580c:	64a2                	ld	s1,8(sp)
    8000580e:	6105                	addi	sp,sp,32
    80005810:	8082                	ret

0000000080005812 <free_desc>:
}

// mark a descriptor as free.
static void
free_desc(int i)
{
    80005812:	1141                	addi	sp,sp,-16
    80005814:	e406                	sd	ra,8(sp)
    80005816:	e022                	sd	s0,0(sp)
    80005818:	0800                	addi	s0,sp,16
  if(i >= NUM)
    8000581a:	479d                	li	a5,7
    8000581c:	04a7ca63          	blt	a5,a0,80005870 <free_desc+0x5e>
    panic("free_desc 1");
  if(disk.free[i])
    80005820:	001fc797          	auipc	a5,0x1fc
    80005824:	9d878793          	addi	a5,a5,-1576 # 802011f8 <disk>
    80005828:	97aa                	add	a5,a5,a0
    8000582a:	0187c783          	lbu	a5,24(a5)
    8000582e:	e7b9                	bnez	a5,8000587c <free_desc+0x6a>
    panic("free_desc 2");
  disk.desc[i].addr = 0;
    80005830:	00451693          	slli	a3,a0,0x4
    80005834:	001fc797          	auipc	a5,0x1fc
    80005838:	9c478793          	addi	a5,a5,-1596 # 802011f8 <disk>
    8000583c:	6398                	ld	a4,0(a5)
    8000583e:	9736                	add	a4,a4,a3
    80005840:	00073023          	sd	zero,0(a4) # c201000 <_entry-0x73dff000>
  disk.desc[i].len = 0;
    80005844:	6398                	ld	a4,0(a5)
    80005846:	9736                	add	a4,a4,a3
    80005848:	00072423          	sw	zero,8(a4)
  disk.desc[i].flags = 0;
    8000584c:	00071623          	sh	zero,12(a4)
  disk.desc[i].next = 0;
    80005850:	00071723          	sh	zero,14(a4)
  disk.free[i] = 1;
    80005854:	97aa                	add	a5,a5,a0
    80005856:	4705                	li	a4,1
    80005858:	00e78c23          	sb	a4,24(a5)
  wakeup(&disk.free[0]);
    8000585c:	001fc517          	auipc	a0,0x1fc
    80005860:	9b450513          	addi	a0,a0,-1612 # 80201210 <disk+0x18>
    80005864:	979fc0ef          	jal	800021dc <wakeup>
}
    80005868:	60a2                	ld	ra,8(sp)
    8000586a:	6402                	ld	s0,0(sp)
    8000586c:	0141                	addi	sp,sp,16
    8000586e:	8082                	ret
    panic("free_desc 1");
    80005870:	00002517          	auipc	a0,0x2
    80005874:	f7050513          	addi	a0,a0,-144 # 800077e0 <etext+0x7e0>
    80005878:	fadfa0ef          	jal	80000824 <panic>
    panic("free_desc 2");
    8000587c:	00002517          	auipc	a0,0x2
    80005880:	f7450513          	addi	a0,a0,-140 # 800077f0 <etext+0x7f0>
    80005884:	fa1fa0ef          	jal	80000824 <panic>

0000000080005888 <virtio_disk_init>:
{
    80005888:	1101                	addi	sp,sp,-32
    8000588a:	ec06                	sd	ra,24(sp)
    8000588c:	e822                	sd	s0,16(sp)
    8000588e:	e426                	sd	s1,8(sp)
    80005890:	e04a                	sd	s2,0(sp)
    80005892:	1000                	addi	s0,sp,32
  initlock(&disk.vdisk_lock, "virtio_disk");
    80005894:	00002597          	auipc	a1,0x2
    80005898:	f6c58593          	addi	a1,a1,-148 # 80007800 <etext+0x800>
    8000589c:	001fc517          	auipc	a0,0x1fc
    800058a0:	a8450513          	addi	a0,a0,-1404 # 80201320 <disk+0x128>
    800058a4:	afafb0ef          	jal	80000b9e <initlock>
  if(*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    800058a8:	100017b7          	lui	a5,0x10001
    800058ac:	4398                	lw	a4,0(a5)
    800058ae:	2701                	sext.w	a4,a4
    800058b0:	747277b7          	lui	a5,0x74727
    800058b4:	97678793          	addi	a5,a5,-1674 # 74726976 <_entry-0xb8d968a>
    800058b8:	14f71863          	bne	a4,a5,80005a08 <virtio_disk_init+0x180>
     *R(VIRTIO_MMIO_VERSION) != 2 ||
    800058bc:	100017b7          	lui	a5,0x10001
    800058c0:	43dc                	lw	a5,4(a5)
    800058c2:	2781                	sext.w	a5,a5
  if(*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    800058c4:	4709                	li	a4,2
    800058c6:	14e79163          	bne	a5,a4,80005a08 <virtio_disk_init+0x180>
     *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    800058ca:	100017b7          	lui	a5,0x10001
    800058ce:	479c                	lw	a5,8(a5)
    800058d0:	2781                	sext.w	a5,a5
     *R(VIRTIO_MMIO_VERSION) != 2 ||
    800058d2:	12e79b63          	bne	a5,a4,80005a08 <virtio_disk_init+0x180>
     *R(VIRTIO_MMIO_VENDOR_ID) != 0x554d4551){
    800058d6:	100017b7          	lui	a5,0x10001
    800058da:	47d8                	lw	a4,12(a5)
    800058dc:	2701                	sext.w	a4,a4
     *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    800058de:	554d47b7          	lui	a5,0x554d4
    800058e2:	55178793          	addi	a5,a5,1361 # 554d4551 <_entry-0x2ab2baaf>
    800058e6:	12f71163          	bne	a4,a5,80005a08 <virtio_disk_init+0x180>
  *R(VIRTIO_MMIO_STATUS) = status;
    800058ea:	100017b7          	lui	a5,0x10001
    800058ee:	0607a823          	sw	zero,112(a5) # 10001070 <_entry-0x6fffef90>
  *R(VIRTIO_MMIO_STATUS) = status;
    800058f2:	4705                	li	a4,1
    800058f4:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    800058f6:	470d                	li	a4,3
    800058f8:	dbb8                	sw	a4,112(a5)
  uint64 features = *R(VIRTIO_MMIO_DEVICE_FEATURES);
    800058fa:	10001737          	lui	a4,0x10001
    800058fe:	4b18                	lw	a4,16(a4)
  features &= ~(1 << VIRTIO_RING_F_INDIRECT_DESC);
    80005900:	c7ffe6b7          	lui	a3,0xc7ffe
    80005904:	75f68693          	addi	a3,a3,1887 # ffffffffc7ffe75f <end+0xffffffff47dfd427>
  *R(VIRTIO_MMIO_DRIVER_FEATURES) = features;
    80005908:	8f75                	and	a4,a4,a3
    8000590a:	100016b7          	lui	a3,0x10001
    8000590e:	d298                	sw	a4,32(a3)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005910:	472d                	li	a4,11
    80005912:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005914:	07078793          	addi	a5,a5,112
  status = *R(VIRTIO_MMIO_STATUS);
    80005918:	439c                	lw	a5,0(a5)
    8000591a:	0007891b          	sext.w	s2,a5
  if(!(status & VIRTIO_CONFIG_S_FEATURES_OK))
    8000591e:	8ba1                	andi	a5,a5,8
    80005920:	0e078a63          	beqz	a5,80005a14 <virtio_disk_init+0x18c>
  *R(VIRTIO_MMIO_QUEUE_SEL) = 0;
    80005924:	100017b7          	lui	a5,0x10001
    80005928:	0207a823          	sw	zero,48(a5) # 10001030 <_entry-0x6fffefd0>
  if(*R(VIRTIO_MMIO_QUEUE_READY))
    8000592c:	43fc                	lw	a5,68(a5)
    8000592e:	2781                	sext.w	a5,a5
    80005930:	0e079863          	bnez	a5,80005a20 <virtio_disk_init+0x198>
  uint32 max = *R(VIRTIO_MMIO_QUEUE_NUM_MAX);
    80005934:	100017b7          	lui	a5,0x10001
    80005938:	5bdc                	lw	a5,52(a5)
    8000593a:	2781                	sext.w	a5,a5
  if(max == 0)
    8000593c:	0e078863          	beqz	a5,80005a2c <virtio_disk_init+0x1a4>
  if(max < NUM)
    80005940:	471d                	li	a4,7
    80005942:	0ef77b63          	bgeu	a4,a5,80005a38 <virtio_disk_init+0x1b0>
  disk.desc = kalloc();
    80005946:	9fefb0ef          	jal	80000b44 <kalloc>
    8000594a:	001fc497          	auipc	s1,0x1fc
    8000594e:	8ae48493          	addi	s1,s1,-1874 # 802011f8 <disk>
    80005952:	e088                	sd	a0,0(s1)
  disk.avail = kalloc();
    80005954:	9f0fb0ef          	jal	80000b44 <kalloc>
    80005958:	e488                	sd	a0,8(s1)
  disk.used = kalloc();
    8000595a:	9eafb0ef          	jal	80000b44 <kalloc>
    8000595e:	87aa                	mv	a5,a0
    80005960:	e888                	sd	a0,16(s1)
  if(!disk.desc || !disk.avail || !disk.used)
    80005962:	6088                	ld	a0,0(s1)
    80005964:	0e050063          	beqz	a0,80005a44 <virtio_disk_init+0x1bc>
    80005968:	001fc717          	auipc	a4,0x1fc
    8000596c:	89873703          	ld	a4,-1896(a4) # 80201200 <disk+0x8>
    80005970:	cb71                	beqz	a4,80005a44 <virtio_disk_init+0x1bc>
    80005972:	cbe9                	beqz	a5,80005a44 <virtio_disk_init+0x1bc>
  memset(disk.desc, 0, PGSIZE);
    80005974:	6605                	lui	a2,0x1
    80005976:	4581                	li	a1,0
    80005978:	b80fb0ef          	jal	80000cf8 <memset>
  memset(disk.avail, 0, PGSIZE);
    8000597c:	001fc497          	auipc	s1,0x1fc
    80005980:	87c48493          	addi	s1,s1,-1924 # 802011f8 <disk>
    80005984:	6605                	lui	a2,0x1
    80005986:	4581                	li	a1,0
    80005988:	6488                	ld	a0,8(s1)
    8000598a:	b6efb0ef          	jal	80000cf8 <memset>
  memset(disk.used, 0, PGSIZE);
    8000598e:	6605                	lui	a2,0x1
    80005990:	4581                	li	a1,0
    80005992:	6888                	ld	a0,16(s1)
    80005994:	b64fb0ef          	jal	80000cf8 <memset>
  *R(VIRTIO_MMIO_QUEUE_NUM) = NUM;
    80005998:	100017b7          	lui	a5,0x10001
    8000599c:	4721                	li	a4,8
    8000599e:	df98                	sw	a4,56(a5)
  *R(VIRTIO_MMIO_QUEUE_DESC_LOW) = (uint64)disk.desc;
    800059a0:	4098                	lw	a4,0(s1)
    800059a2:	08e7a023          	sw	a4,128(a5) # 10001080 <_entry-0x6fffef80>
  *R(VIRTIO_MMIO_QUEUE_DESC_HIGH) = (uint64)disk.desc >> 32;
    800059a6:	40d8                	lw	a4,4(s1)
    800059a8:	08e7a223          	sw	a4,132(a5)
  *R(VIRTIO_MMIO_DRIVER_DESC_LOW) = (uint64)disk.avail;
    800059ac:	649c                	ld	a5,8(s1)
    800059ae:	0007869b          	sext.w	a3,a5
    800059b2:	10001737          	lui	a4,0x10001
    800059b6:	08d72823          	sw	a3,144(a4) # 10001090 <_entry-0x6fffef70>
  *R(VIRTIO_MMIO_DRIVER_DESC_HIGH) = (uint64)disk.avail >> 32;
    800059ba:	9781                	srai	a5,a5,0x20
    800059bc:	08f72a23          	sw	a5,148(a4)
  *R(VIRTIO_MMIO_DEVICE_DESC_LOW) = (uint64)disk.used;
    800059c0:	689c                	ld	a5,16(s1)
    800059c2:	0007869b          	sext.w	a3,a5
    800059c6:	0ad72023          	sw	a3,160(a4)
  *R(VIRTIO_MMIO_DEVICE_DESC_HIGH) = (uint64)disk.used >> 32;
    800059ca:	9781                	srai	a5,a5,0x20
    800059cc:	0af72223          	sw	a5,164(a4)
  *R(VIRTIO_MMIO_QUEUE_READY) = 0x1;
    800059d0:	4785                	li	a5,1
    800059d2:	c37c                	sw	a5,68(a4)
    disk.free[i] = 1;
    800059d4:	00f48c23          	sb	a5,24(s1)
    800059d8:	00f48ca3          	sb	a5,25(s1)
    800059dc:	00f48d23          	sb	a5,26(s1)
    800059e0:	00f48da3          	sb	a5,27(s1)
    800059e4:	00f48e23          	sb	a5,28(s1)
    800059e8:	00f48ea3          	sb	a5,29(s1)
    800059ec:	00f48f23          	sb	a5,30(s1)
    800059f0:	00f48fa3          	sb	a5,31(s1)
  status |= VIRTIO_CONFIG_S_DRIVER_OK;
    800059f4:	00496913          	ori	s2,s2,4
  *R(VIRTIO_MMIO_STATUS) = status;
    800059f8:	07272823          	sw	s2,112(a4)
}
    800059fc:	60e2                	ld	ra,24(sp)
    800059fe:	6442                	ld	s0,16(sp)
    80005a00:	64a2                	ld	s1,8(sp)
    80005a02:	6902                	ld	s2,0(sp)
    80005a04:	6105                	addi	sp,sp,32
    80005a06:	8082                	ret
    panic("could not find virtio disk");
    80005a08:	00002517          	auipc	a0,0x2
    80005a0c:	e0850513          	addi	a0,a0,-504 # 80007810 <etext+0x810>
    80005a10:	e15fa0ef          	jal	80000824 <panic>
    panic("virtio disk FEATURES_OK unset");
    80005a14:	00002517          	auipc	a0,0x2
    80005a18:	e1c50513          	addi	a0,a0,-484 # 80007830 <etext+0x830>
    80005a1c:	e09fa0ef          	jal	80000824 <panic>
    panic("virtio disk should not be ready");
    80005a20:	00002517          	auipc	a0,0x2
    80005a24:	e3050513          	addi	a0,a0,-464 # 80007850 <etext+0x850>
    80005a28:	dfdfa0ef          	jal	80000824 <panic>
    panic("virtio disk has no queue 0");
    80005a2c:	00002517          	auipc	a0,0x2
    80005a30:	e4450513          	addi	a0,a0,-444 # 80007870 <etext+0x870>
    80005a34:	df1fa0ef          	jal	80000824 <panic>
    panic("virtio disk max queue too short");
    80005a38:	00002517          	auipc	a0,0x2
    80005a3c:	e5850513          	addi	a0,a0,-424 # 80007890 <etext+0x890>
    80005a40:	de5fa0ef          	jal	80000824 <panic>
    panic("virtio disk kalloc");
    80005a44:	00002517          	auipc	a0,0x2
    80005a48:	e6c50513          	addi	a0,a0,-404 # 800078b0 <etext+0x8b0>
    80005a4c:	dd9fa0ef          	jal	80000824 <panic>

0000000080005a50 <virtio_disk_rw>:
  return 0;
}

void
virtio_disk_rw(struct buf *b, int write)
{
    80005a50:	711d                	addi	sp,sp,-96
    80005a52:	ec86                	sd	ra,88(sp)
    80005a54:	e8a2                	sd	s0,80(sp)
    80005a56:	e4a6                	sd	s1,72(sp)
    80005a58:	e0ca                	sd	s2,64(sp)
    80005a5a:	fc4e                	sd	s3,56(sp)
    80005a5c:	f852                	sd	s4,48(sp)
    80005a5e:	f456                	sd	s5,40(sp)
    80005a60:	f05a                	sd	s6,32(sp)
    80005a62:	ec5e                	sd	s7,24(sp)
    80005a64:	e862                	sd	s8,16(sp)
    80005a66:	1080                	addi	s0,sp,96
    80005a68:	89aa                	mv	s3,a0
    80005a6a:	8b2e                	mv	s6,a1
  uint64 sector = b->blockno * (BSIZE / 512);
    80005a6c:	00c52b83          	lw	s7,12(a0)
    80005a70:	001b9b9b          	slliw	s7,s7,0x1
    80005a74:	1b82                	slli	s7,s7,0x20
    80005a76:	020bdb93          	srli	s7,s7,0x20

  acquire(&disk.vdisk_lock);
    80005a7a:	001fc517          	auipc	a0,0x1fc
    80005a7e:	8a650513          	addi	a0,a0,-1882 # 80201320 <disk+0x128>
    80005a82:	9a6fb0ef          	jal	80000c28 <acquire>
  for(int i = 0; i < NUM; i++){
    80005a86:	44a1                	li	s1,8
      disk.free[i] = 0;
    80005a88:	001fba97          	auipc	s5,0x1fb
    80005a8c:	770a8a93          	addi	s5,s5,1904 # 802011f8 <disk>
  for(int i = 0; i < 3; i++){
    80005a90:	4a0d                	li	s4,3
    idx[i] = alloc_desc();
    80005a92:	5c7d                	li	s8,-1
    80005a94:	a095                	j	80005af8 <virtio_disk_rw+0xa8>
      disk.free[i] = 0;
    80005a96:	00fa8733          	add	a4,s5,a5
    80005a9a:	00070c23          	sb	zero,24(a4)
    idx[i] = alloc_desc();
    80005a9e:	c19c                	sw	a5,0(a1)
    if(idx[i] < 0){
    80005aa0:	0207c563          	bltz	a5,80005aca <virtio_disk_rw+0x7a>
  for(int i = 0; i < 3; i++){
    80005aa4:	2905                	addiw	s2,s2,1
    80005aa6:	0611                	addi	a2,a2,4 # 1004 <_entry-0x7fffeffc>
    80005aa8:	05490c63          	beq	s2,s4,80005b00 <virtio_disk_rw+0xb0>
    idx[i] = alloc_desc();
    80005aac:	85b2                	mv	a1,a2
  for(int i = 0; i < NUM; i++){
    80005aae:	001fb717          	auipc	a4,0x1fb
    80005ab2:	74a70713          	addi	a4,a4,1866 # 802011f8 <disk>
    80005ab6:	4781                	li	a5,0
    if(disk.free[i]){
    80005ab8:	01874683          	lbu	a3,24(a4)
    80005abc:	fee9                	bnez	a3,80005a96 <virtio_disk_rw+0x46>
  for(int i = 0; i < NUM; i++){
    80005abe:	2785                	addiw	a5,a5,1
    80005ac0:	0705                	addi	a4,a4,1
    80005ac2:	fe979be3          	bne	a5,s1,80005ab8 <virtio_disk_rw+0x68>
    idx[i] = alloc_desc();
    80005ac6:	0185a023          	sw	s8,0(a1)
      for(int j = 0; j < i; j++)
    80005aca:	01205d63          	blez	s2,80005ae4 <virtio_disk_rw+0x94>
        free_desc(idx[j]);
    80005ace:	fa042503          	lw	a0,-96(s0)
    80005ad2:	d41ff0ef          	jal	80005812 <free_desc>
      for(int j = 0; j < i; j++)
    80005ad6:	4785                	li	a5,1
    80005ad8:	0127d663          	bge	a5,s2,80005ae4 <virtio_disk_rw+0x94>
        free_desc(idx[j]);
    80005adc:	fa442503          	lw	a0,-92(s0)
    80005ae0:	d33ff0ef          	jal	80005812 <free_desc>
  int idx[3];
  while(1){
    if(alloc3_desc(idx) == 0) {
      break;
    }
    sleep(&disk.free[0], &disk.vdisk_lock);
    80005ae4:	001fc597          	auipc	a1,0x1fc
    80005ae8:	83c58593          	addi	a1,a1,-1988 # 80201320 <disk+0x128>
    80005aec:	001fb517          	auipc	a0,0x1fb
    80005af0:	72450513          	addi	a0,a0,1828 # 80201210 <disk+0x18>
    80005af4:	e9cfc0ef          	jal	80002190 <sleep>
  for(int i = 0; i < 3; i++){
    80005af8:	fa040613          	addi	a2,s0,-96
    80005afc:	4901                	li	s2,0
    80005afe:	b77d                	j	80005aac <virtio_disk_rw+0x5c>
  }

  // format the three descriptors.
  // qemu's virtio-blk.c reads them.

  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    80005b00:	fa042503          	lw	a0,-96(s0)
    80005b04:	00451693          	slli	a3,a0,0x4

  if(write)
    80005b08:	001fb797          	auipc	a5,0x1fb
    80005b0c:	6f078793          	addi	a5,a5,1776 # 802011f8 <disk>
    80005b10:	00451713          	slli	a4,a0,0x4
    80005b14:	0a070713          	addi	a4,a4,160
    80005b18:	973e                	add	a4,a4,a5
    80005b1a:	01603633          	snez	a2,s6
    80005b1e:	c710                	sw	a2,8(a4)
    buf0->type = VIRTIO_BLK_T_OUT; // write the disk
  else
    buf0->type = VIRTIO_BLK_T_IN; // read the disk
  buf0->reserved = 0;
    80005b20:	00072623          	sw	zero,12(a4)
  buf0->sector = sector;
    80005b24:	01773823          	sd	s7,16(a4)

  disk.desc[idx[0]].addr = (uint64) buf0;
    80005b28:	6398                	ld	a4,0(a5)
    80005b2a:	9736                	add	a4,a4,a3
  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    80005b2c:	0a868613          	addi	a2,a3,168 # 100010a8 <_entry-0x6fffef58>
    80005b30:	963e                	add	a2,a2,a5
  disk.desc[idx[0]].addr = (uint64) buf0;
    80005b32:	e310                	sd	a2,0(a4)
  disk.desc[idx[0]].len = sizeof(struct virtio_blk_req);
    80005b34:	6390                	ld	a2,0(a5)
    80005b36:	00d60833          	add	a6,a2,a3
    80005b3a:	4741                	li	a4,16
    80005b3c:	00e82423          	sw	a4,8(a6) # fffffffffffff008 <end+0xffffffff7fdfdcd0>
  disk.desc[idx[0]].flags = VRING_DESC_F_NEXT;
    80005b40:	4585                	li	a1,1
    80005b42:	00b81623          	sh	a1,12(a6)
  disk.desc[idx[0]].next = idx[1];
    80005b46:	fa442703          	lw	a4,-92(s0)
    80005b4a:	00e81723          	sh	a4,14(a6)

  disk.desc[idx[1]].addr = (uint64) b->data;
    80005b4e:	0712                	slli	a4,a4,0x4
    80005b50:	963a                	add	a2,a2,a4
    80005b52:	05898813          	addi	a6,s3,88
    80005b56:	01063023          	sd	a6,0(a2)
  disk.desc[idx[1]].len = BSIZE;
    80005b5a:	0007b883          	ld	a7,0(a5)
    80005b5e:	9746                	add	a4,a4,a7
    80005b60:	40000613          	li	a2,1024
    80005b64:	c710                	sw	a2,8(a4)
  if(write)
    80005b66:	001b3613          	seqz	a2,s6
    80005b6a:	0016161b          	slliw	a2,a2,0x1
    disk.desc[idx[1]].flags = 0; // device reads b->data
  else
    disk.desc[idx[1]].flags = VRING_DESC_F_WRITE; // device writes b->data
  disk.desc[idx[1]].flags |= VRING_DESC_F_NEXT;
    80005b6e:	8e4d                	or	a2,a2,a1
    80005b70:	00c71623          	sh	a2,12(a4)
  disk.desc[idx[1]].next = idx[2];
    80005b74:	fa842603          	lw	a2,-88(s0)
    80005b78:	00c71723          	sh	a2,14(a4)

  disk.info[idx[0]].status = 0xff; // device writes 0 on success
    80005b7c:	00451813          	slli	a6,a0,0x4
    80005b80:	02080813          	addi	a6,a6,32
    80005b84:	983e                	add	a6,a6,a5
    80005b86:	577d                	li	a4,-1
    80005b88:	00e80823          	sb	a4,16(a6)
  disk.desc[idx[2]].addr = (uint64) &disk.info[idx[0]].status;
    80005b8c:	0612                	slli	a2,a2,0x4
    80005b8e:	98b2                	add	a7,a7,a2
    80005b90:	03068713          	addi	a4,a3,48
    80005b94:	973e                	add	a4,a4,a5
    80005b96:	00e8b023          	sd	a4,0(a7)
  disk.desc[idx[2]].len = 1;
    80005b9a:	6398                	ld	a4,0(a5)
    80005b9c:	9732                	add	a4,a4,a2
    80005b9e:	c70c                	sw	a1,8(a4)
  disk.desc[idx[2]].flags = VRING_DESC_F_WRITE; // device writes the status
    80005ba0:	4689                	li	a3,2
    80005ba2:	00d71623          	sh	a3,12(a4)
  disk.desc[idx[2]].next = 0;
    80005ba6:	00071723          	sh	zero,14(a4)

  // record struct buf for virtio_disk_intr().
  b->disk = 1;
    80005baa:	00b9a223          	sw	a1,4(s3)
  disk.info[idx[0]].b = b;
    80005bae:	01383423          	sd	s3,8(a6)

  // tell the device the first index in our chain of descriptors.
  disk.avail->ring[disk.avail->idx % NUM] = idx[0];
    80005bb2:	6794                	ld	a3,8(a5)
    80005bb4:	0026d703          	lhu	a4,2(a3)
    80005bb8:	8b1d                	andi	a4,a4,7
    80005bba:	0706                	slli	a4,a4,0x1
    80005bbc:	96ba                	add	a3,a3,a4
    80005bbe:	00a69223          	sh	a0,4(a3)

  __sync_synchronize();
    80005bc2:	0330000f          	fence	rw,rw

  // tell the device another avail ring entry is available.
  disk.avail->idx += 1; // not % NUM ...
    80005bc6:	6798                	ld	a4,8(a5)
    80005bc8:	00275783          	lhu	a5,2(a4)
    80005bcc:	2785                	addiw	a5,a5,1
    80005bce:	00f71123          	sh	a5,2(a4)

  __sync_synchronize();
    80005bd2:	0330000f          	fence	rw,rw

  *R(VIRTIO_MMIO_QUEUE_NOTIFY) = 0; // value is queue number
    80005bd6:	100017b7          	lui	a5,0x10001
    80005bda:	0407a823          	sw	zero,80(a5) # 10001050 <_entry-0x6fffefb0>

  // Wait for virtio_disk_intr() to say request has finished.
  while(b->disk == 1) {
    80005bde:	0049a783          	lw	a5,4(s3)
    sleep(b, &disk.vdisk_lock);
    80005be2:	001fb917          	auipc	s2,0x1fb
    80005be6:	73e90913          	addi	s2,s2,1854 # 80201320 <disk+0x128>
  while(b->disk == 1) {
    80005bea:	84ae                	mv	s1,a1
    80005bec:	00b79a63          	bne	a5,a1,80005c00 <virtio_disk_rw+0x1b0>
    sleep(b, &disk.vdisk_lock);
    80005bf0:	85ca                	mv	a1,s2
    80005bf2:	854e                	mv	a0,s3
    80005bf4:	d9cfc0ef          	jal	80002190 <sleep>
  while(b->disk == 1) {
    80005bf8:	0049a783          	lw	a5,4(s3)
    80005bfc:	fe978ae3          	beq	a5,s1,80005bf0 <virtio_disk_rw+0x1a0>
  }

  disk.info[idx[0]].b = 0;
    80005c00:	fa042903          	lw	s2,-96(s0)
    80005c04:	00491713          	slli	a4,s2,0x4
    80005c08:	02070713          	addi	a4,a4,32
    80005c0c:	001fb797          	auipc	a5,0x1fb
    80005c10:	5ec78793          	addi	a5,a5,1516 # 802011f8 <disk>
    80005c14:	97ba                	add	a5,a5,a4
    80005c16:	0007b423          	sd	zero,8(a5)
    int flag = disk.desc[i].flags;
    80005c1a:	001fb997          	auipc	s3,0x1fb
    80005c1e:	5de98993          	addi	s3,s3,1502 # 802011f8 <disk>
    80005c22:	00491713          	slli	a4,s2,0x4
    80005c26:	0009b783          	ld	a5,0(s3)
    80005c2a:	97ba                	add	a5,a5,a4
    80005c2c:	00c7d483          	lhu	s1,12(a5)
    int nxt = disk.desc[i].next;
    80005c30:	854a                	mv	a0,s2
    80005c32:	00e7d903          	lhu	s2,14(a5)
    free_desc(i);
    80005c36:	bddff0ef          	jal	80005812 <free_desc>
    if(flag & VRING_DESC_F_NEXT)
    80005c3a:	8885                	andi	s1,s1,1
    80005c3c:	f0fd                	bnez	s1,80005c22 <virtio_disk_rw+0x1d2>
  free_chain(idx[0]);

  release(&disk.vdisk_lock);
    80005c3e:	001fb517          	auipc	a0,0x1fb
    80005c42:	6e250513          	addi	a0,a0,1762 # 80201320 <disk+0x128>
    80005c46:	876fb0ef          	jal	80000cbc <release>
}
    80005c4a:	60e6                	ld	ra,88(sp)
    80005c4c:	6446                	ld	s0,80(sp)
    80005c4e:	64a6                	ld	s1,72(sp)
    80005c50:	6906                	ld	s2,64(sp)
    80005c52:	79e2                	ld	s3,56(sp)
    80005c54:	7a42                	ld	s4,48(sp)
    80005c56:	7aa2                	ld	s5,40(sp)
    80005c58:	7b02                	ld	s6,32(sp)
    80005c5a:	6be2                	ld	s7,24(sp)
    80005c5c:	6c42                	ld	s8,16(sp)
    80005c5e:	6125                	addi	sp,sp,96
    80005c60:	8082                	ret

0000000080005c62 <virtio_disk_intr>:

void
virtio_disk_intr()
{
    80005c62:	1101                	addi	sp,sp,-32
    80005c64:	ec06                	sd	ra,24(sp)
    80005c66:	e822                	sd	s0,16(sp)
    80005c68:	e426                	sd	s1,8(sp)
    80005c6a:	1000                	addi	s0,sp,32
  acquire(&disk.vdisk_lock);
    80005c6c:	001fb497          	auipc	s1,0x1fb
    80005c70:	58c48493          	addi	s1,s1,1420 # 802011f8 <disk>
    80005c74:	001fb517          	auipc	a0,0x1fb
    80005c78:	6ac50513          	addi	a0,a0,1708 # 80201320 <disk+0x128>
    80005c7c:	fadfa0ef          	jal	80000c28 <acquire>
  // we've seen this interrupt, which the following line does.
  // this may race with the device writing new entries to
  // the "used" ring, in which case we may process the new
  // completion entries in this interrupt, and have nothing to do
  // in the next interrupt, which is harmless.
  *R(VIRTIO_MMIO_INTERRUPT_ACK) = *R(VIRTIO_MMIO_INTERRUPT_STATUS) & 0x3;
    80005c80:	100017b7          	lui	a5,0x10001
    80005c84:	53bc                	lw	a5,96(a5)
    80005c86:	8b8d                	andi	a5,a5,3
    80005c88:	10001737          	lui	a4,0x10001
    80005c8c:	d37c                	sw	a5,100(a4)

  __sync_synchronize();
    80005c8e:	0330000f          	fence	rw,rw

  // the device increments disk.used->idx when it
  // adds an entry to the used ring.

  while(disk.used_idx != disk.used->idx){
    80005c92:	689c                	ld	a5,16(s1)
    80005c94:	0204d703          	lhu	a4,32(s1)
    80005c98:	0027d783          	lhu	a5,2(a5) # 10001002 <_entry-0x6fffeffe>
    80005c9c:	04f70863          	beq	a4,a5,80005cec <virtio_disk_intr+0x8a>
    __sync_synchronize();
    80005ca0:	0330000f          	fence	rw,rw
    int id = disk.used->ring[disk.used_idx % NUM].id;
    80005ca4:	6898                	ld	a4,16(s1)
    80005ca6:	0204d783          	lhu	a5,32(s1)
    80005caa:	8b9d                	andi	a5,a5,7
    80005cac:	078e                	slli	a5,a5,0x3
    80005cae:	97ba                	add	a5,a5,a4
    80005cb0:	43dc                	lw	a5,4(a5)

    if(disk.info[id].status != 0)
    80005cb2:	00479713          	slli	a4,a5,0x4
    80005cb6:	02070713          	addi	a4,a4,32 # 10001020 <_entry-0x6fffefe0>
    80005cba:	9726                	add	a4,a4,s1
    80005cbc:	01074703          	lbu	a4,16(a4)
    80005cc0:	e329                	bnez	a4,80005d02 <virtio_disk_intr+0xa0>
      panic("virtio_disk_intr status");

    struct buf *b = disk.info[id].b;
    80005cc2:	0792                	slli	a5,a5,0x4
    80005cc4:	02078793          	addi	a5,a5,32
    80005cc8:	97a6                	add	a5,a5,s1
    80005cca:	6788                	ld	a0,8(a5)
    b->disk = 0;   // disk is done with buf
    80005ccc:	00052223          	sw	zero,4(a0)
    wakeup(b);
    80005cd0:	d0cfc0ef          	jal	800021dc <wakeup>

    disk.used_idx += 1;
    80005cd4:	0204d783          	lhu	a5,32(s1)
    80005cd8:	2785                	addiw	a5,a5,1
    80005cda:	17c2                	slli	a5,a5,0x30
    80005cdc:	93c1                	srli	a5,a5,0x30
    80005cde:	02f49023          	sh	a5,32(s1)
  while(disk.used_idx != disk.used->idx){
    80005ce2:	6898                	ld	a4,16(s1)
    80005ce4:	00275703          	lhu	a4,2(a4)
    80005ce8:	faf71ce3          	bne	a4,a5,80005ca0 <virtio_disk_intr+0x3e>
  }

  release(&disk.vdisk_lock);
    80005cec:	001fb517          	auipc	a0,0x1fb
    80005cf0:	63450513          	addi	a0,a0,1588 # 80201320 <disk+0x128>
    80005cf4:	fc9fa0ef          	jal	80000cbc <release>
}
    80005cf8:	60e2                	ld	ra,24(sp)
    80005cfa:	6442                	ld	s0,16(sp)
    80005cfc:	64a2                	ld	s1,8(sp)
    80005cfe:	6105                	addi	sp,sp,32
    80005d00:	8082                	ret
      panic("virtio_disk_intr status");
    80005d02:	00002517          	auipc	a0,0x2
    80005d06:	bc650513          	addi	a0,a0,-1082 # 800078c8 <etext+0x8c8>
    80005d0a:	b1bfa0ef          	jal	80000824 <panic>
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
