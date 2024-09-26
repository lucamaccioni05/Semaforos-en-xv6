
kernel/kernel:     file format elf64-littleriscv


Disassembly of section .text:

0000000080000000 <_entry>:
    80000000:	00009117          	auipc	sp,0x9
    80000004:	aa010113          	addi	sp,sp,-1376 # 80008aa0 <stack0>
    80000008:	6505                	lui	a0,0x1
    8000000a:	f14025f3          	csrr	a1,mhartid
    8000000e:	0585                	addi	a1,a1,1
    80000010:	02b50533          	mul	a0,a0,a1
    80000014:	912a                	add	sp,sp,a0
    80000016:	076000ef          	jal	8000008c <start>

000000008000001a <spin>:
    8000001a:	a001                	j	8000001a <spin>

000000008000001c <timerinit>:
// at timervec in kernelvec.S,
// which turns them into software interrupts for
// devintr() in trap.c.
void
timerinit()
{
    8000001c:	1141                	addi	sp,sp,-16
    8000001e:	e422                	sd	s0,8(sp)
    80000020:	0800                	addi	s0,sp,16
// which hart (core) is this?
static inline uint64
r_mhartid()
{
  uint64 x;
  asm volatile("csrr %0, mhartid" : "=r" (x) );
    80000022:	f14027f3          	csrr	a5,mhartid
  // each CPU has a separate source of timer interrupts.
  int id = r_mhartid();
    80000026:	0007859b          	sext.w	a1,a5

  // ask the CLINT for a timer interrupt.
  int interval = 1000000; // cycles; about 1/10th second in qemu.
  *(uint64*)CLINT_MTIMECMP(id) = *(uint64*)CLINT_MTIME + interval;
    8000002a:	0037979b          	slliw	a5,a5,0x3
    8000002e:	02004737          	lui	a4,0x2004
    80000032:	97ba                	add	a5,a5,a4
    80000034:	0200c737          	lui	a4,0x200c
    80000038:	1761                	addi	a4,a4,-8 # 200bff8 <_entry-0x7dff4008>
    8000003a:	6318                	ld	a4,0(a4)
    8000003c:	000f4637          	lui	a2,0xf4
    80000040:	24060613          	addi	a2,a2,576 # f4240 <_entry-0x7ff0bdc0>
    80000044:	9732                	add	a4,a4,a2
    80000046:	e398                	sd	a4,0(a5)

  // prepare information in scratch[] for timervec.
  // scratch[0..2] : space for timervec to save registers.
  // scratch[3] : address of CLINT MTIMECMP register.
  // scratch[4] : desired interval (in cycles) between timer interrupts.
  uint64 *scratch = &timer_scratch[id][0];
    80000048:	00259693          	slli	a3,a1,0x2
    8000004c:	96ae                	add	a3,a3,a1
    8000004e:	068e                	slli	a3,a3,0x3
    80000050:	00009717          	auipc	a4,0x9
    80000054:	91070713          	addi	a4,a4,-1776 # 80008960 <timer_scratch>
    80000058:	9736                	add	a4,a4,a3
  scratch[3] = CLINT_MTIMECMP(id);
    8000005a:	ef1c                	sd	a5,24(a4)
  scratch[4] = interval;
    8000005c:	f310                	sd	a2,32(a4)
}

static inline void 
w_mscratch(uint64 x)
{
  asm volatile("csrw mscratch, %0" : : "r" (x));
    8000005e:	34071073          	csrw	mscratch,a4
  asm volatile("csrw mtvec, %0" : : "r" (x));
    80000062:	00006797          	auipc	a5,0x6
    80000066:	d7e78793          	addi	a5,a5,-642 # 80005de0 <timervec>
    8000006a:	30579073          	csrw	mtvec,a5
  asm volatile("csrr %0, mstatus" : "=r" (x) );
    8000006e:	300027f3          	csrr	a5,mstatus

  // set the machine-mode trap handler.
  w_mtvec((uint64)timervec);

  // enable machine-mode interrupts.
  w_mstatus(r_mstatus() | MSTATUS_MIE);
    80000072:	0087e793          	ori	a5,a5,8
  asm volatile("csrw mstatus, %0" : : "r" (x));
    80000076:	30079073          	csrw	mstatus,a5
  asm volatile("csrr %0, mie" : "=r" (x) );
    8000007a:	304027f3          	csrr	a5,mie

  // enable machine-mode timer interrupts.
  w_mie(r_mie() | MIE_MTIE);
    8000007e:	0807e793          	ori	a5,a5,128
  asm volatile("csrw mie, %0" : : "r" (x));
    80000082:	30479073          	csrw	mie,a5
}
    80000086:	6422                	ld	s0,8(sp)
    80000088:	0141                	addi	sp,sp,16
    8000008a:	8082                	ret

000000008000008c <start>:
{
    8000008c:	1141                	addi	sp,sp,-16
    8000008e:	e406                	sd	ra,8(sp)
    80000090:	e022                	sd	s0,0(sp)
    80000092:	0800                	addi	s0,sp,16
  asm volatile("csrr %0, mstatus" : "=r" (x) );
    80000094:	300027f3          	csrr	a5,mstatus
  x &= ~MSTATUS_MPP_MASK;
    80000098:	7779                	lui	a4,0xffffe
    8000009a:	7ff70713          	addi	a4,a4,2047 # ffffffffffffe7ff <end+0xffffffff7ffdc22f>
    8000009e:	8ff9                	and	a5,a5,a4
  x |= MSTATUS_MPP_S;
    800000a0:	6705                	lui	a4,0x1
    800000a2:	80070713          	addi	a4,a4,-2048 # 800 <_entry-0x7ffff800>
    800000a6:	8fd9                	or	a5,a5,a4
  asm volatile("csrw mstatus, %0" : : "r" (x));
    800000a8:	30079073          	csrw	mstatus,a5
  asm volatile("csrw mepc, %0" : : "r" (x));
    800000ac:	00001797          	auipc	a5,0x1
    800000b0:	e2678793          	addi	a5,a5,-474 # 80000ed2 <main>
    800000b4:	34179073          	csrw	mepc,a5
  asm volatile("csrw satp, %0" : : "r" (x));
    800000b8:	4781                	li	a5,0
    800000ba:	18079073          	csrw	satp,a5
  asm volatile("csrw medeleg, %0" : : "r" (x));
    800000be:	67c1                	lui	a5,0x10
    800000c0:	17fd                	addi	a5,a5,-1 # ffff <_entry-0x7fff0001>
    800000c2:	30279073          	csrw	medeleg,a5
  asm volatile("csrw mideleg, %0" : : "r" (x));
    800000c6:	30379073          	csrw	mideleg,a5
  asm volatile("csrr %0, sie" : "=r" (x) );
    800000ca:	104027f3          	csrr	a5,sie
  w_sie(r_sie() | SIE_SEIE | SIE_STIE | SIE_SSIE);
    800000ce:	2227e793          	ori	a5,a5,546
  asm volatile("csrw sie, %0" : : "r" (x));
    800000d2:	10479073          	csrw	sie,a5
  asm volatile("csrw pmpaddr0, %0" : : "r" (x));
    800000d6:	57fd                	li	a5,-1
    800000d8:	83a9                	srli	a5,a5,0xa
    800000da:	3b079073          	csrw	pmpaddr0,a5
  asm volatile("csrw pmpcfg0, %0" : : "r" (x));
    800000de:	47bd                	li	a5,15
    800000e0:	3a079073          	csrw	pmpcfg0,a5
  timerinit();
    800000e4:	00000097          	auipc	ra,0x0
    800000e8:	f38080e7          	jalr	-200(ra) # 8000001c <timerinit>
  asm volatile("csrr %0, mhartid" : "=r" (x) );
    800000ec:	f14027f3          	csrr	a5,mhartid
  w_tp(id);
    800000f0:	2781                	sext.w	a5,a5
}

static inline void 
w_tp(uint64 x)
{
  asm volatile("mv tp, %0" : : "r" (x));
    800000f2:	823e                	mv	tp,a5
  asm volatile("mret");
    800000f4:	30200073          	mret
}
    800000f8:	60a2                	ld	ra,8(sp)
    800000fa:	6402                	ld	s0,0(sp)
    800000fc:	0141                	addi	sp,sp,16
    800000fe:	8082                	ret

0000000080000100 <consolewrite>:
//
// user write()s to the console go here.
//
int
consolewrite(int user_src, uint64 src, int n)
{
    80000100:	715d                	addi	sp,sp,-80
    80000102:	e486                	sd	ra,72(sp)
    80000104:	e0a2                	sd	s0,64(sp)
    80000106:	f84a                	sd	s2,48(sp)
    80000108:	0880                	addi	s0,sp,80
  int i;

  for(i = 0; i < n; i++){
    8000010a:	04c05663          	blez	a2,80000156 <consolewrite+0x56>
    8000010e:	fc26                	sd	s1,56(sp)
    80000110:	f44e                	sd	s3,40(sp)
    80000112:	f052                	sd	s4,32(sp)
    80000114:	ec56                	sd	s5,24(sp)
    80000116:	8a2a                	mv	s4,a0
    80000118:	84ae                	mv	s1,a1
    8000011a:	89b2                	mv	s3,a2
    8000011c:	4901                	li	s2,0
    char c;
    if(either_copyin(&c, user_src, src+i, 1) == -1)
    8000011e:	5afd                	li	s5,-1
    80000120:	4685                	li	a3,1
    80000122:	8626                	mv	a2,s1
    80000124:	85d2                	mv	a1,s4
    80000126:	fbf40513          	addi	a0,s0,-65
    8000012a:	00002097          	auipc	ra,0x2
    8000012e:	428080e7          	jalr	1064(ra) # 80002552 <either_copyin>
    80000132:	03550463          	beq	a0,s5,8000015a <consolewrite+0x5a>
      break;
    uartputc(c);
    80000136:	fbf44503          	lbu	a0,-65(s0)
    8000013a:	00000097          	auipc	ra,0x0
    8000013e:	7e4080e7          	jalr	2020(ra) # 8000091e <uartputc>
  for(i = 0; i < n; i++){
    80000142:	2905                	addiw	s2,s2,1
    80000144:	0485                	addi	s1,s1,1
    80000146:	fd299de3          	bne	s3,s2,80000120 <consolewrite+0x20>
    8000014a:	894e                	mv	s2,s3
    8000014c:	74e2                	ld	s1,56(sp)
    8000014e:	79a2                	ld	s3,40(sp)
    80000150:	7a02                	ld	s4,32(sp)
    80000152:	6ae2                	ld	s5,24(sp)
    80000154:	a039                	j	80000162 <consolewrite+0x62>
    80000156:	4901                	li	s2,0
    80000158:	a029                	j	80000162 <consolewrite+0x62>
    8000015a:	74e2                	ld	s1,56(sp)
    8000015c:	79a2                	ld	s3,40(sp)
    8000015e:	7a02                	ld	s4,32(sp)
    80000160:	6ae2                	ld	s5,24(sp)
  }

  return i;
}
    80000162:	854a                	mv	a0,s2
    80000164:	60a6                	ld	ra,72(sp)
    80000166:	6406                	ld	s0,64(sp)
    80000168:	7942                	ld	s2,48(sp)
    8000016a:	6161                	addi	sp,sp,80
    8000016c:	8082                	ret

000000008000016e <consoleread>:
// user_dist indicates whether dst is a user
// or kernel address.
//
int
consoleread(int user_dst, uint64 dst, int n)
{
    8000016e:	711d                	addi	sp,sp,-96
    80000170:	ec86                	sd	ra,88(sp)
    80000172:	e8a2                	sd	s0,80(sp)
    80000174:	e4a6                	sd	s1,72(sp)
    80000176:	e0ca                	sd	s2,64(sp)
    80000178:	fc4e                	sd	s3,56(sp)
    8000017a:	f852                	sd	s4,48(sp)
    8000017c:	f456                	sd	s5,40(sp)
    8000017e:	f05a                	sd	s6,32(sp)
    80000180:	1080                	addi	s0,sp,96
    80000182:	8aaa                	mv	s5,a0
    80000184:	8a2e                	mv	s4,a1
    80000186:	89b2                	mv	s3,a2
  uint target;
  int c;
  char cbuf;

  target = n;
    80000188:	00060b1b          	sext.w	s6,a2
  acquire(&cons.lock);
    8000018c:	00011517          	auipc	a0,0x11
    80000190:	91450513          	addi	a0,a0,-1772 # 80010aa0 <cons>
    80000194:	00001097          	auipc	ra,0x1
    80000198:	aa4080e7          	jalr	-1372(ra) # 80000c38 <acquire>
  while(n > 0){
    // wait until interrupt handler has put some
    // input into cons.buffer.
    while(cons.r == cons.w){
    8000019c:	00011497          	auipc	s1,0x11
    800001a0:	90448493          	addi	s1,s1,-1788 # 80010aa0 <cons>
      if(killed(myproc())){
        release(&cons.lock);
        return -1;
      }
      sleep(&cons.r, &cons.lock);
    800001a4:	00011917          	auipc	s2,0x11
    800001a8:	99490913          	addi	s2,s2,-1644 # 80010b38 <cons+0x98>
  while(n > 0){
    800001ac:	0d305763          	blez	s3,8000027a <consoleread+0x10c>
    while(cons.r == cons.w){
    800001b0:	0984a783          	lw	a5,152(s1)
    800001b4:	09c4a703          	lw	a4,156(s1)
    800001b8:	0af71c63          	bne	a4,a5,80000270 <consoleread+0x102>
      if(killed(myproc())){
    800001bc:	00002097          	auipc	ra,0x2
    800001c0:	88e080e7          	jalr	-1906(ra) # 80001a4a <myproc>
    800001c4:	00002097          	auipc	ra,0x2
    800001c8:	1d8080e7          	jalr	472(ra) # 8000239c <killed>
    800001cc:	e52d                	bnez	a0,80000236 <consoleread+0xc8>
      sleep(&cons.r, &cons.lock);
    800001ce:	85a6                	mv	a1,s1
    800001d0:	854a                	mv	a0,s2
    800001d2:	00002097          	auipc	ra,0x2
    800001d6:	f22080e7          	jalr	-222(ra) # 800020f4 <sleep>
    while(cons.r == cons.w){
    800001da:	0984a783          	lw	a5,152(s1)
    800001de:	09c4a703          	lw	a4,156(s1)
    800001e2:	fcf70de3          	beq	a4,a5,800001bc <consoleread+0x4e>
    800001e6:	ec5e                	sd	s7,24(sp)
    }

    c = cons.buf[cons.r++ % INPUT_BUF_SIZE];
    800001e8:	00011717          	auipc	a4,0x11
    800001ec:	8b870713          	addi	a4,a4,-1864 # 80010aa0 <cons>
    800001f0:	0017869b          	addiw	a3,a5,1
    800001f4:	08d72c23          	sw	a3,152(a4)
    800001f8:	07f7f693          	andi	a3,a5,127
    800001fc:	9736                	add	a4,a4,a3
    800001fe:	01874703          	lbu	a4,24(a4)
    80000202:	00070b9b          	sext.w	s7,a4

    if(c == C('D')){  // end-of-file
    80000206:	4691                	li	a3,4
    80000208:	04db8a63          	beq	s7,a3,8000025c <consoleread+0xee>
      }
      break;
    }

    // copy the input byte to the user-space buffer.
    cbuf = c;
    8000020c:	fae407a3          	sb	a4,-81(s0)
    if(either_copyout(user_dst, dst, &cbuf, 1) == -1)
    80000210:	4685                	li	a3,1
    80000212:	faf40613          	addi	a2,s0,-81
    80000216:	85d2                	mv	a1,s4
    80000218:	8556                	mv	a0,s5
    8000021a:	00002097          	auipc	ra,0x2
    8000021e:	2e2080e7          	jalr	738(ra) # 800024fc <either_copyout>
    80000222:	57fd                	li	a5,-1
    80000224:	04f50a63          	beq	a0,a5,80000278 <consoleread+0x10a>
      break;

    dst++;
    80000228:	0a05                	addi	s4,s4,1
    --n;
    8000022a:	39fd                	addiw	s3,s3,-1

    if(c == '\n'){
    8000022c:	47a9                	li	a5,10
    8000022e:	06fb8163          	beq	s7,a5,80000290 <consoleread+0x122>
    80000232:	6be2                	ld	s7,24(sp)
    80000234:	bfa5                	j	800001ac <consoleread+0x3e>
        release(&cons.lock);
    80000236:	00011517          	auipc	a0,0x11
    8000023a:	86a50513          	addi	a0,a0,-1942 # 80010aa0 <cons>
    8000023e:	00001097          	auipc	ra,0x1
    80000242:	aae080e7          	jalr	-1362(ra) # 80000cec <release>
        return -1;
    80000246:	557d                	li	a0,-1
    }
  }
  release(&cons.lock);

  return target - n;
}
    80000248:	60e6                	ld	ra,88(sp)
    8000024a:	6446                	ld	s0,80(sp)
    8000024c:	64a6                	ld	s1,72(sp)
    8000024e:	6906                	ld	s2,64(sp)
    80000250:	79e2                	ld	s3,56(sp)
    80000252:	7a42                	ld	s4,48(sp)
    80000254:	7aa2                	ld	s5,40(sp)
    80000256:	7b02                	ld	s6,32(sp)
    80000258:	6125                	addi	sp,sp,96
    8000025a:	8082                	ret
      if(n < target){
    8000025c:	0009871b          	sext.w	a4,s3
    80000260:	01677a63          	bgeu	a4,s6,80000274 <consoleread+0x106>
        cons.r--;
    80000264:	00011717          	auipc	a4,0x11
    80000268:	8cf72a23          	sw	a5,-1836(a4) # 80010b38 <cons+0x98>
    8000026c:	6be2                	ld	s7,24(sp)
    8000026e:	a031                	j	8000027a <consoleread+0x10c>
    80000270:	ec5e                	sd	s7,24(sp)
    80000272:	bf9d                	j	800001e8 <consoleread+0x7a>
    80000274:	6be2                	ld	s7,24(sp)
    80000276:	a011                	j	8000027a <consoleread+0x10c>
    80000278:	6be2                	ld	s7,24(sp)
  release(&cons.lock);
    8000027a:	00011517          	auipc	a0,0x11
    8000027e:	82650513          	addi	a0,a0,-2010 # 80010aa0 <cons>
    80000282:	00001097          	auipc	ra,0x1
    80000286:	a6a080e7          	jalr	-1430(ra) # 80000cec <release>
  return target - n;
    8000028a:	413b053b          	subw	a0,s6,s3
    8000028e:	bf6d                	j	80000248 <consoleread+0xda>
    80000290:	6be2                	ld	s7,24(sp)
    80000292:	b7e5                	j	8000027a <consoleread+0x10c>

0000000080000294 <consputc>:
{
    80000294:	1141                	addi	sp,sp,-16
    80000296:	e406                	sd	ra,8(sp)
    80000298:	e022                	sd	s0,0(sp)
    8000029a:	0800                	addi	s0,sp,16
  if(c == BACKSPACE){
    8000029c:	10000793          	li	a5,256
    800002a0:	00f50a63          	beq	a0,a5,800002b4 <consputc+0x20>
    uartputc_sync(c);
    800002a4:	00000097          	auipc	ra,0x0
    800002a8:	59c080e7          	jalr	1436(ra) # 80000840 <uartputc_sync>
}
    800002ac:	60a2                	ld	ra,8(sp)
    800002ae:	6402                	ld	s0,0(sp)
    800002b0:	0141                	addi	sp,sp,16
    800002b2:	8082                	ret
    uartputc_sync('\b'); uartputc_sync(' '); uartputc_sync('\b');
    800002b4:	4521                	li	a0,8
    800002b6:	00000097          	auipc	ra,0x0
    800002ba:	58a080e7          	jalr	1418(ra) # 80000840 <uartputc_sync>
    800002be:	02000513          	li	a0,32
    800002c2:	00000097          	auipc	ra,0x0
    800002c6:	57e080e7          	jalr	1406(ra) # 80000840 <uartputc_sync>
    800002ca:	4521                	li	a0,8
    800002cc:	00000097          	auipc	ra,0x0
    800002d0:	574080e7          	jalr	1396(ra) # 80000840 <uartputc_sync>
    800002d4:	bfe1                	j	800002ac <consputc+0x18>

00000000800002d6 <consoleintr>:
// do erase/kill processing, append to cons.buf,
// wake up consoleread() if a whole line has arrived.
//
void
consoleintr(int c)
{
    800002d6:	1101                	addi	sp,sp,-32
    800002d8:	ec06                	sd	ra,24(sp)
    800002da:	e822                	sd	s0,16(sp)
    800002dc:	e426                	sd	s1,8(sp)
    800002de:	1000                	addi	s0,sp,32
    800002e0:	84aa                	mv	s1,a0
  acquire(&cons.lock);
    800002e2:	00010517          	auipc	a0,0x10
    800002e6:	7be50513          	addi	a0,a0,1982 # 80010aa0 <cons>
    800002ea:	00001097          	auipc	ra,0x1
    800002ee:	94e080e7          	jalr	-1714(ra) # 80000c38 <acquire>

  switch(c){
    800002f2:	47d5                	li	a5,21
    800002f4:	0af48563          	beq	s1,a5,8000039e <consoleintr+0xc8>
    800002f8:	0297c963          	blt	a5,s1,8000032a <consoleintr+0x54>
    800002fc:	47a1                	li	a5,8
    800002fe:	0ef48c63          	beq	s1,a5,800003f6 <consoleintr+0x120>
    80000302:	47c1                	li	a5,16
    80000304:	10f49f63          	bne	s1,a5,80000422 <consoleintr+0x14c>
  case C('P'):  // Print process list.
    procdump();
    80000308:	00002097          	auipc	ra,0x2
    8000030c:	2a0080e7          	jalr	672(ra) # 800025a8 <procdump>
      }
    }
    break;
  }
  
  release(&cons.lock);
    80000310:	00010517          	auipc	a0,0x10
    80000314:	79050513          	addi	a0,a0,1936 # 80010aa0 <cons>
    80000318:	00001097          	auipc	ra,0x1
    8000031c:	9d4080e7          	jalr	-1580(ra) # 80000cec <release>
}
    80000320:	60e2                	ld	ra,24(sp)
    80000322:	6442                	ld	s0,16(sp)
    80000324:	64a2                	ld	s1,8(sp)
    80000326:	6105                	addi	sp,sp,32
    80000328:	8082                	ret
  switch(c){
    8000032a:	07f00793          	li	a5,127
    8000032e:	0cf48463          	beq	s1,a5,800003f6 <consoleintr+0x120>
    if(c != 0 && cons.e-cons.r < INPUT_BUF_SIZE){
    80000332:	00010717          	auipc	a4,0x10
    80000336:	76e70713          	addi	a4,a4,1902 # 80010aa0 <cons>
    8000033a:	0a072783          	lw	a5,160(a4)
    8000033e:	09872703          	lw	a4,152(a4)
    80000342:	9f99                	subw	a5,a5,a4
    80000344:	07f00713          	li	a4,127
    80000348:	fcf764e3          	bltu	a4,a5,80000310 <consoleintr+0x3a>
      c = (c == '\r') ? '\n' : c;
    8000034c:	47b5                	li	a5,13
    8000034e:	0cf48d63          	beq	s1,a5,80000428 <consoleintr+0x152>
      consputc(c);
    80000352:	8526                	mv	a0,s1
    80000354:	00000097          	auipc	ra,0x0
    80000358:	f40080e7          	jalr	-192(ra) # 80000294 <consputc>
      cons.buf[cons.e++ % INPUT_BUF_SIZE] = c;
    8000035c:	00010797          	auipc	a5,0x10
    80000360:	74478793          	addi	a5,a5,1860 # 80010aa0 <cons>
    80000364:	0a07a683          	lw	a3,160(a5)
    80000368:	0016871b          	addiw	a4,a3,1
    8000036c:	0007061b          	sext.w	a2,a4
    80000370:	0ae7a023          	sw	a4,160(a5)
    80000374:	07f6f693          	andi	a3,a3,127
    80000378:	97b6                	add	a5,a5,a3
    8000037a:	00978c23          	sb	s1,24(a5)
      if(c == '\n' || c == C('D') || cons.e-cons.r == INPUT_BUF_SIZE){
    8000037e:	47a9                	li	a5,10
    80000380:	0cf48b63          	beq	s1,a5,80000456 <consoleintr+0x180>
    80000384:	4791                	li	a5,4
    80000386:	0cf48863          	beq	s1,a5,80000456 <consoleintr+0x180>
    8000038a:	00010797          	auipc	a5,0x10
    8000038e:	7ae7a783          	lw	a5,1966(a5) # 80010b38 <cons+0x98>
    80000392:	9f1d                	subw	a4,a4,a5
    80000394:	08000793          	li	a5,128
    80000398:	f6f71ce3          	bne	a4,a5,80000310 <consoleintr+0x3a>
    8000039c:	a86d                	j	80000456 <consoleintr+0x180>
    8000039e:	e04a                	sd	s2,0(sp)
    while(cons.e != cons.w &&
    800003a0:	00010717          	auipc	a4,0x10
    800003a4:	70070713          	addi	a4,a4,1792 # 80010aa0 <cons>
    800003a8:	0a072783          	lw	a5,160(a4)
    800003ac:	09c72703          	lw	a4,156(a4)
          cons.buf[(cons.e-1) % INPUT_BUF_SIZE] != '\n'){
    800003b0:	00010497          	auipc	s1,0x10
    800003b4:	6f048493          	addi	s1,s1,1776 # 80010aa0 <cons>
    while(cons.e != cons.w &&
    800003b8:	4929                	li	s2,10
    800003ba:	02f70a63          	beq	a4,a5,800003ee <consoleintr+0x118>
          cons.buf[(cons.e-1) % INPUT_BUF_SIZE] != '\n'){
    800003be:	37fd                	addiw	a5,a5,-1
    800003c0:	07f7f713          	andi	a4,a5,127
    800003c4:	9726                	add	a4,a4,s1
    while(cons.e != cons.w &&
    800003c6:	01874703          	lbu	a4,24(a4)
    800003ca:	03270463          	beq	a4,s2,800003f2 <consoleintr+0x11c>
      cons.e--;
    800003ce:	0af4a023          	sw	a5,160(s1)
      consputc(BACKSPACE);
    800003d2:	10000513          	li	a0,256
    800003d6:	00000097          	auipc	ra,0x0
    800003da:	ebe080e7          	jalr	-322(ra) # 80000294 <consputc>
    while(cons.e != cons.w &&
    800003de:	0a04a783          	lw	a5,160(s1)
    800003e2:	09c4a703          	lw	a4,156(s1)
    800003e6:	fcf71ce3          	bne	a4,a5,800003be <consoleintr+0xe8>
    800003ea:	6902                	ld	s2,0(sp)
    800003ec:	b715                	j	80000310 <consoleintr+0x3a>
    800003ee:	6902                	ld	s2,0(sp)
    800003f0:	b705                	j	80000310 <consoleintr+0x3a>
    800003f2:	6902                	ld	s2,0(sp)
    800003f4:	bf31                	j	80000310 <consoleintr+0x3a>
    if(cons.e != cons.w){
    800003f6:	00010717          	auipc	a4,0x10
    800003fa:	6aa70713          	addi	a4,a4,1706 # 80010aa0 <cons>
    800003fe:	0a072783          	lw	a5,160(a4)
    80000402:	09c72703          	lw	a4,156(a4)
    80000406:	f0f705e3          	beq	a4,a5,80000310 <consoleintr+0x3a>
      cons.e--;
    8000040a:	37fd                	addiw	a5,a5,-1
    8000040c:	00010717          	auipc	a4,0x10
    80000410:	72f72a23          	sw	a5,1844(a4) # 80010b40 <cons+0xa0>
      consputc(BACKSPACE);
    80000414:	10000513          	li	a0,256
    80000418:	00000097          	auipc	ra,0x0
    8000041c:	e7c080e7          	jalr	-388(ra) # 80000294 <consputc>
    80000420:	bdc5                	j	80000310 <consoleintr+0x3a>
    if(c != 0 && cons.e-cons.r < INPUT_BUF_SIZE){
    80000422:	ee0487e3          	beqz	s1,80000310 <consoleintr+0x3a>
    80000426:	b731                	j	80000332 <consoleintr+0x5c>
      consputc(c);
    80000428:	4529                	li	a0,10
    8000042a:	00000097          	auipc	ra,0x0
    8000042e:	e6a080e7          	jalr	-406(ra) # 80000294 <consputc>
      cons.buf[cons.e++ % INPUT_BUF_SIZE] = c;
    80000432:	00010797          	auipc	a5,0x10
    80000436:	66e78793          	addi	a5,a5,1646 # 80010aa0 <cons>
    8000043a:	0a07a703          	lw	a4,160(a5)
    8000043e:	0017069b          	addiw	a3,a4,1
    80000442:	0006861b          	sext.w	a2,a3
    80000446:	0ad7a023          	sw	a3,160(a5)
    8000044a:	07f77713          	andi	a4,a4,127
    8000044e:	97ba                	add	a5,a5,a4
    80000450:	4729                	li	a4,10
    80000452:	00e78c23          	sb	a4,24(a5)
        cons.w = cons.e;
    80000456:	00010797          	auipc	a5,0x10
    8000045a:	6ec7a323          	sw	a2,1766(a5) # 80010b3c <cons+0x9c>
        wakeup(&cons.r);
    8000045e:	00010517          	auipc	a0,0x10
    80000462:	6da50513          	addi	a0,a0,1754 # 80010b38 <cons+0x98>
    80000466:	00002097          	auipc	ra,0x2
    8000046a:	cf2080e7          	jalr	-782(ra) # 80002158 <wakeup>
    8000046e:	b54d                	j	80000310 <consoleintr+0x3a>

0000000080000470 <consoleinit>:

void
consoleinit(void)
{
    80000470:	1141                	addi	sp,sp,-16
    80000472:	e406                	sd	ra,8(sp)
    80000474:	e022                	sd	s0,0(sp)
    80000476:	0800                	addi	s0,sp,16
  initlock(&cons.lock, "cons");
    80000478:	00008597          	auipc	a1,0x8
    8000047c:	b8858593          	addi	a1,a1,-1144 # 80008000 <etext>
    80000480:	00010517          	auipc	a0,0x10
    80000484:	62050513          	addi	a0,a0,1568 # 80010aa0 <cons>
    80000488:	00000097          	auipc	ra,0x0
    8000048c:	720080e7          	jalr	1824(ra) # 80000ba8 <initlock>

  uartinit();
    80000490:	00000097          	auipc	ra,0x0
    80000494:	354080e7          	jalr	852(ra) # 800007e4 <uartinit>

  // connect read and write system calls
  // to consoleread and consolewrite.
  devsw[CONSOLE].read = consoleread;
    80000498:	00020797          	auipc	a5,0x20
    8000049c:	7a078793          	addi	a5,a5,1952 # 80020c38 <devsw>
    800004a0:	00000717          	auipc	a4,0x0
    800004a4:	cce70713          	addi	a4,a4,-818 # 8000016e <consoleread>
    800004a8:	eb98                	sd	a4,16(a5)
  devsw[CONSOLE].write = consolewrite;
    800004aa:	00000717          	auipc	a4,0x0
    800004ae:	c5670713          	addi	a4,a4,-938 # 80000100 <consolewrite>
    800004b2:	ef98                	sd	a4,24(a5)
}
    800004b4:	60a2                	ld	ra,8(sp)
    800004b6:	6402                	ld	s0,0(sp)
    800004b8:	0141                	addi	sp,sp,16
    800004ba:	8082                	ret

00000000800004bc <printint>:

static char digits[] = "0123456789abcdef";

static void
printint(int xx, int base, int sign)
{
    800004bc:	7179                	addi	sp,sp,-48
    800004be:	f406                	sd	ra,40(sp)
    800004c0:	f022                	sd	s0,32(sp)
    800004c2:	1800                	addi	s0,sp,48
  char buf[16];
  int i;
  uint x;

  if(sign && (sign = xx < 0))
    800004c4:	c219                	beqz	a2,800004ca <printint+0xe>
    800004c6:	08054963          	bltz	a0,80000558 <printint+0x9c>
    x = -xx;
  else
    x = xx;
    800004ca:	2501                	sext.w	a0,a0
    800004cc:	4881                	li	a7,0
    800004ce:	fd040693          	addi	a3,s0,-48

  i = 0;
    800004d2:	4701                	li	a4,0
  do {
    buf[i++] = digits[x % base];
    800004d4:	2581                	sext.w	a1,a1
    800004d6:	00008617          	auipc	a2,0x8
    800004da:	2c260613          	addi	a2,a2,706 # 80008798 <digits>
    800004de:	883a                	mv	a6,a4
    800004e0:	2705                	addiw	a4,a4,1
    800004e2:	02b577bb          	remuw	a5,a0,a1
    800004e6:	1782                	slli	a5,a5,0x20
    800004e8:	9381                	srli	a5,a5,0x20
    800004ea:	97b2                	add	a5,a5,a2
    800004ec:	0007c783          	lbu	a5,0(a5)
    800004f0:	00f68023          	sb	a5,0(a3)
  } while((x /= base) != 0);
    800004f4:	0005079b          	sext.w	a5,a0
    800004f8:	02b5553b          	divuw	a0,a0,a1
    800004fc:	0685                	addi	a3,a3,1
    800004fe:	feb7f0e3          	bgeu	a5,a1,800004de <printint+0x22>

  if(sign)
    80000502:	00088c63          	beqz	a7,8000051a <printint+0x5e>
    buf[i++] = '-';
    80000506:	fe070793          	addi	a5,a4,-32
    8000050a:	00878733          	add	a4,a5,s0
    8000050e:	02d00793          	li	a5,45
    80000512:	fef70823          	sb	a5,-16(a4)
    80000516:	0028071b          	addiw	a4,a6,2

  while(--i >= 0)
    8000051a:	02e05b63          	blez	a4,80000550 <printint+0x94>
    8000051e:	ec26                	sd	s1,24(sp)
    80000520:	e84a                	sd	s2,16(sp)
    80000522:	fd040793          	addi	a5,s0,-48
    80000526:	00e784b3          	add	s1,a5,a4
    8000052a:	fff78913          	addi	s2,a5,-1
    8000052e:	993a                	add	s2,s2,a4
    80000530:	377d                	addiw	a4,a4,-1
    80000532:	1702                	slli	a4,a4,0x20
    80000534:	9301                	srli	a4,a4,0x20
    80000536:	40e90933          	sub	s2,s2,a4
    consputc(buf[i]);
    8000053a:	fff4c503          	lbu	a0,-1(s1)
    8000053e:	00000097          	auipc	ra,0x0
    80000542:	d56080e7          	jalr	-682(ra) # 80000294 <consputc>
  while(--i >= 0)
    80000546:	14fd                	addi	s1,s1,-1
    80000548:	ff2499e3          	bne	s1,s2,8000053a <printint+0x7e>
    8000054c:	64e2                	ld	s1,24(sp)
    8000054e:	6942                	ld	s2,16(sp)
}
    80000550:	70a2                	ld	ra,40(sp)
    80000552:	7402                	ld	s0,32(sp)
    80000554:	6145                	addi	sp,sp,48
    80000556:	8082                	ret
    x = -xx;
    80000558:	40a0053b          	negw	a0,a0
  if(sign && (sign = xx < 0))
    8000055c:	4885                	li	a7,1
    x = -xx;
    8000055e:	bf85                	j	800004ce <printint+0x12>

0000000080000560 <panic>:
    release(&pr.lock);
}

void
panic(char *s)
{
    80000560:	1101                	addi	sp,sp,-32
    80000562:	ec06                	sd	ra,24(sp)
    80000564:	e822                	sd	s0,16(sp)
    80000566:	e426                	sd	s1,8(sp)
    80000568:	1000                	addi	s0,sp,32
    8000056a:	84aa                	mv	s1,a0
  pr.locking = 0;
    8000056c:	00010797          	auipc	a5,0x10
    80000570:	5e07aa23          	sw	zero,1524(a5) # 80010b60 <pr+0x18>
  printf("panic: ");
    80000574:	00008517          	auipc	a0,0x8
    80000578:	a9450513          	addi	a0,a0,-1388 # 80008008 <etext+0x8>
    8000057c:	00000097          	auipc	ra,0x0
    80000580:	02e080e7          	jalr	46(ra) # 800005aa <printf>
  printf(s);
    80000584:	8526                	mv	a0,s1
    80000586:	00000097          	auipc	ra,0x0
    8000058a:	024080e7          	jalr	36(ra) # 800005aa <printf>
  printf("\n");
    8000058e:	00008517          	auipc	a0,0x8
    80000592:	a8250513          	addi	a0,a0,-1406 # 80008010 <etext+0x10>
    80000596:	00000097          	auipc	ra,0x0
    8000059a:	014080e7          	jalr	20(ra) # 800005aa <printf>
  panicked = 1; // freeze uart output from other CPUs
    8000059e:	4785                	li	a5,1
    800005a0:	00008717          	auipc	a4,0x8
    800005a4:	38f72023          	sw	a5,896(a4) # 80008920 <panicked>
  for(;;)
    800005a8:	a001                	j	800005a8 <panic+0x48>

00000000800005aa <printf>:
{
    800005aa:	7131                	addi	sp,sp,-192
    800005ac:	fc86                	sd	ra,120(sp)
    800005ae:	f8a2                	sd	s0,112(sp)
    800005b0:	e8d2                	sd	s4,80(sp)
    800005b2:	f06a                	sd	s10,32(sp)
    800005b4:	0100                	addi	s0,sp,128
    800005b6:	8a2a                	mv	s4,a0
    800005b8:	e40c                	sd	a1,8(s0)
    800005ba:	e810                	sd	a2,16(s0)
    800005bc:	ec14                	sd	a3,24(s0)
    800005be:	f018                	sd	a4,32(s0)
    800005c0:	f41c                	sd	a5,40(s0)
    800005c2:	03043823          	sd	a6,48(s0)
    800005c6:	03143c23          	sd	a7,56(s0)
  locking = pr.locking;
    800005ca:	00010d17          	auipc	s10,0x10
    800005ce:	596d2d03          	lw	s10,1430(s10) # 80010b60 <pr+0x18>
  if(locking)
    800005d2:	040d1463          	bnez	s10,8000061a <printf+0x70>
  if (fmt == 0)
    800005d6:	040a0b63          	beqz	s4,8000062c <printf+0x82>
  va_start(ap, fmt);
    800005da:	00840793          	addi	a5,s0,8
    800005de:	f8f43423          	sd	a5,-120(s0)
  for(i = 0; (c = fmt[i] & 0xff) != 0; i++){
    800005e2:	000a4503          	lbu	a0,0(s4)
    800005e6:	18050b63          	beqz	a0,8000077c <printf+0x1d2>
    800005ea:	f4a6                	sd	s1,104(sp)
    800005ec:	f0ca                	sd	s2,96(sp)
    800005ee:	ecce                	sd	s3,88(sp)
    800005f0:	e4d6                	sd	s5,72(sp)
    800005f2:	e0da                	sd	s6,64(sp)
    800005f4:	fc5e                	sd	s7,56(sp)
    800005f6:	f862                	sd	s8,48(sp)
    800005f8:	f466                	sd	s9,40(sp)
    800005fa:	ec6e                	sd	s11,24(sp)
    800005fc:	4981                	li	s3,0
    if(c != '%'){
    800005fe:	02500b13          	li	s6,37
    switch(c){
    80000602:	07000b93          	li	s7,112
  consputc('x');
    80000606:	4cc1                	li	s9,16
    consputc(digits[x >> (sizeof(uint64) * 8 - 4)]);
    80000608:	00008a97          	auipc	s5,0x8
    8000060c:	190a8a93          	addi	s5,s5,400 # 80008798 <digits>
    switch(c){
    80000610:	07300c13          	li	s8,115
    80000614:	06400d93          	li	s11,100
    80000618:	a0b1                	j	80000664 <printf+0xba>
    acquire(&pr.lock);
    8000061a:	00010517          	auipc	a0,0x10
    8000061e:	52e50513          	addi	a0,a0,1326 # 80010b48 <pr>
    80000622:	00000097          	auipc	ra,0x0
    80000626:	616080e7          	jalr	1558(ra) # 80000c38 <acquire>
    8000062a:	b775                	j	800005d6 <printf+0x2c>
    8000062c:	f4a6                	sd	s1,104(sp)
    8000062e:	f0ca                	sd	s2,96(sp)
    80000630:	ecce                	sd	s3,88(sp)
    80000632:	e4d6                	sd	s5,72(sp)
    80000634:	e0da                	sd	s6,64(sp)
    80000636:	fc5e                	sd	s7,56(sp)
    80000638:	f862                	sd	s8,48(sp)
    8000063a:	f466                	sd	s9,40(sp)
    8000063c:	ec6e                	sd	s11,24(sp)
    panic("null fmt");
    8000063e:	00008517          	auipc	a0,0x8
    80000642:	9e250513          	addi	a0,a0,-1566 # 80008020 <etext+0x20>
    80000646:	00000097          	auipc	ra,0x0
    8000064a:	f1a080e7          	jalr	-230(ra) # 80000560 <panic>
      consputc(c);
    8000064e:	00000097          	auipc	ra,0x0
    80000652:	c46080e7          	jalr	-954(ra) # 80000294 <consputc>
  for(i = 0; (c = fmt[i] & 0xff) != 0; i++){
    80000656:	2985                	addiw	s3,s3,1
    80000658:	013a07b3          	add	a5,s4,s3
    8000065c:	0007c503          	lbu	a0,0(a5)
    80000660:	10050563          	beqz	a0,8000076a <printf+0x1c0>
    if(c != '%'){
    80000664:	ff6515e3          	bne	a0,s6,8000064e <printf+0xa4>
    c = fmt[++i] & 0xff;
    80000668:	2985                	addiw	s3,s3,1
    8000066a:	013a07b3          	add	a5,s4,s3
    8000066e:	0007c783          	lbu	a5,0(a5)
    80000672:	0007849b          	sext.w	s1,a5
    if(c == 0)
    80000676:	10078b63          	beqz	a5,8000078c <printf+0x1e2>
    switch(c){
    8000067a:	05778a63          	beq	a5,s7,800006ce <printf+0x124>
    8000067e:	02fbf663          	bgeu	s7,a5,800006aa <printf+0x100>
    80000682:	09878863          	beq	a5,s8,80000712 <printf+0x168>
    80000686:	07800713          	li	a4,120
    8000068a:	0ce79563          	bne	a5,a4,80000754 <printf+0x1aa>
      printint(va_arg(ap, int), 16, 1);
    8000068e:	f8843783          	ld	a5,-120(s0)
    80000692:	00878713          	addi	a4,a5,8
    80000696:	f8e43423          	sd	a4,-120(s0)
    8000069a:	4605                	li	a2,1
    8000069c:	85e6                	mv	a1,s9
    8000069e:	4388                	lw	a0,0(a5)
    800006a0:	00000097          	auipc	ra,0x0
    800006a4:	e1c080e7          	jalr	-484(ra) # 800004bc <printint>
      break;
    800006a8:	b77d                	j	80000656 <printf+0xac>
    switch(c){
    800006aa:	09678f63          	beq	a5,s6,80000748 <printf+0x19e>
    800006ae:	0bb79363          	bne	a5,s11,80000754 <printf+0x1aa>
      printint(va_arg(ap, int), 10, 1);
    800006b2:	f8843783          	ld	a5,-120(s0)
    800006b6:	00878713          	addi	a4,a5,8
    800006ba:	f8e43423          	sd	a4,-120(s0)
    800006be:	4605                	li	a2,1
    800006c0:	45a9                	li	a1,10
    800006c2:	4388                	lw	a0,0(a5)
    800006c4:	00000097          	auipc	ra,0x0
    800006c8:	df8080e7          	jalr	-520(ra) # 800004bc <printint>
      break;
    800006cc:	b769                	j	80000656 <printf+0xac>
      printptr(va_arg(ap, uint64));
    800006ce:	f8843783          	ld	a5,-120(s0)
    800006d2:	00878713          	addi	a4,a5,8
    800006d6:	f8e43423          	sd	a4,-120(s0)
    800006da:	0007b903          	ld	s2,0(a5)
  consputc('0');
    800006de:	03000513          	li	a0,48
    800006e2:	00000097          	auipc	ra,0x0
    800006e6:	bb2080e7          	jalr	-1102(ra) # 80000294 <consputc>
  consputc('x');
    800006ea:	07800513          	li	a0,120
    800006ee:	00000097          	auipc	ra,0x0
    800006f2:	ba6080e7          	jalr	-1114(ra) # 80000294 <consputc>
    800006f6:	84e6                	mv	s1,s9
    consputc(digits[x >> (sizeof(uint64) * 8 - 4)]);
    800006f8:	03c95793          	srli	a5,s2,0x3c
    800006fc:	97d6                	add	a5,a5,s5
    800006fe:	0007c503          	lbu	a0,0(a5)
    80000702:	00000097          	auipc	ra,0x0
    80000706:	b92080e7          	jalr	-1134(ra) # 80000294 <consputc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
    8000070a:	0912                	slli	s2,s2,0x4
    8000070c:	34fd                	addiw	s1,s1,-1
    8000070e:	f4ed                	bnez	s1,800006f8 <printf+0x14e>
    80000710:	b799                	j	80000656 <printf+0xac>
      if((s = va_arg(ap, char*)) == 0)
    80000712:	f8843783          	ld	a5,-120(s0)
    80000716:	00878713          	addi	a4,a5,8
    8000071a:	f8e43423          	sd	a4,-120(s0)
    8000071e:	6384                	ld	s1,0(a5)
    80000720:	cc89                	beqz	s1,8000073a <printf+0x190>
      for(; *s; s++)
    80000722:	0004c503          	lbu	a0,0(s1)
    80000726:	d905                	beqz	a0,80000656 <printf+0xac>
        consputc(*s);
    80000728:	00000097          	auipc	ra,0x0
    8000072c:	b6c080e7          	jalr	-1172(ra) # 80000294 <consputc>
      for(; *s; s++)
    80000730:	0485                	addi	s1,s1,1
    80000732:	0004c503          	lbu	a0,0(s1)
    80000736:	f96d                	bnez	a0,80000728 <printf+0x17e>
    80000738:	bf39                	j	80000656 <printf+0xac>
        s = "(null)";
    8000073a:	00008497          	auipc	s1,0x8
    8000073e:	8de48493          	addi	s1,s1,-1826 # 80008018 <etext+0x18>
      for(; *s; s++)
    80000742:	02800513          	li	a0,40
    80000746:	b7cd                	j	80000728 <printf+0x17e>
      consputc('%');
    80000748:	855a                	mv	a0,s6
    8000074a:	00000097          	auipc	ra,0x0
    8000074e:	b4a080e7          	jalr	-1206(ra) # 80000294 <consputc>
      break;
    80000752:	b711                	j	80000656 <printf+0xac>
      consputc('%');
    80000754:	855a                	mv	a0,s6
    80000756:	00000097          	auipc	ra,0x0
    8000075a:	b3e080e7          	jalr	-1218(ra) # 80000294 <consputc>
      consputc(c);
    8000075e:	8526                	mv	a0,s1
    80000760:	00000097          	auipc	ra,0x0
    80000764:	b34080e7          	jalr	-1228(ra) # 80000294 <consputc>
      break;
    80000768:	b5fd                	j	80000656 <printf+0xac>
    8000076a:	74a6                	ld	s1,104(sp)
    8000076c:	7906                	ld	s2,96(sp)
    8000076e:	69e6                	ld	s3,88(sp)
    80000770:	6aa6                	ld	s5,72(sp)
    80000772:	6b06                	ld	s6,64(sp)
    80000774:	7be2                	ld	s7,56(sp)
    80000776:	7c42                	ld	s8,48(sp)
    80000778:	7ca2                	ld	s9,40(sp)
    8000077a:	6de2                	ld	s11,24(sp)
  if(locking)
    8000077c:	020d1263          	bnez	s10,800007a0 <printf+0x1f6>
}
    80000780:	70e6                	ld	ra,120(sp)
    80000782:	7446                	ld	s0,112(sp)
    80000784:	6a46                	ld	s4,80(sp)
    80000786:	7d02                	ld	s10,32(sp)
    80000788:	6129                	addi	sp,sp,192
    8000078a:	8082                	ret
    8000078c:	74a6                	ld	s1,104(sp)
    8000078e:	7906                	ld	s2,96(sp)
    80000790:	69e6                	ld	s3,88(sp)
    80000792:	6aa6                	ld	s5,72(sp)
    80000794:	6b06                	ld	s6,64(sp)
    80000796:	7be2                	ld	s7,56(sp)
    80000798:	7c42                	ld	s8,48(sp)
    8000079a:	7ca2                	ld	s9,40(sp)
    8000079c:	6de2                	ld	s11,24(sp)
    8000079e:	bff9                	j	8000077c <printf+0x1d2>
    release(&pr.lock);
    800007a0:	00010517          	auipc	a0,0x10
    800007a4:	3a850513          	addi	a0,a0,936 # 80010b48 <pr>
    800007a8:	00000097          	auipc	ra,0x0
    800007ac:	544080e7          	jalr	1348(ra) # 80000cec <release>
}
    800007b0:	bfc1                	j	80000780 <printf+0x1d6>

00000000800007b2 <printfinit>:
    ;
}

void
printfinit(void)
{
    800007b2:	1101                	addi	sp,sp,-32
    800007b4:	ec06                	sd	ra,24(sp)
    800007b6:	e822                	sd	s0,16(sp)
    800007b8:	e426                	sd	s1,8(sp)
    800007ba:	1000                	addi	s0,sp,32
  initlock(&pr.lock, "pr");
    800007bc:	00010497          	auipc	s1,0x10
    800007c0:	38c48493          	addi	s1,s1,908 # 80010b48 <pr>
    800007c4:	00008597          	auipc	a1,0x8
    800007c8:	86c58593          	addi	a1,a1,-1940 # 80008030 <etext+0x30>
    800007cc:	8526                	mv	a0,s1
    800007ce:	00000097          	auipc	ra,0x0
    800007d2:	3da080e7          	jalr	986(ra) # 80000ba8 <initlock>
  pr.locking = 1;
    800007d6:	4785                	li	a5,1
    800007d8:	cc9c                	sw	a5,24(s1)
}
    800007da:	60e2                	ld	ra,24(sp)
    800007dc:	6442                	ld	s0,16(sp)
    800007de:	64a2                	ld	s1,8(sp)
    800007e0:	6105                	addi	sp,sp,32
    800007e2:	8082                	ret

00000000800007e4 <uartinit>:

void uartstart();

void
uartinit(void)
{
    800007e4:	1141                	addi	sp,sp,-16
    800007e6:	e406                	sd	ra,8(sp)
    800007e8:	e022                	sd	s0,0(sp)
    800007ea:	0800                	addi	s0,sp,16
  // disable interrupts.
  WriteReg(IER, 0x00);
    800007ec:	100007b7          	lui	a5,0x10000
    800007f0:	000780a3          	sb	zero,1(a5) # 10000001 <_entry-0x6fffffff>

  // special mode to set baud rate.
  WriteReg(LCR, LCR_BAUD_LATCH);
    800007f4:	10000737          	lui	a4,0x10000
    800007f8:	f8000693          	li	a3,-128
    800007fc:	00d701a3          	sb	a3,3(a4) # 10000003 <_entry-0x6ffffffd>

  // LSB for baud rate of 38.4K.
  WriteReg(0, 0x03);
    80000800:	468d                	li	a3,3
    80000802:	10000637          	lui	a2,0x10000
    80000806:	00d60023          	sb	a3,0(a2) # 10000000 <_entry-0x70000000>

  // MSB for baud rate of 38.4K.
  WriteReg(1, 0x00);
    8000080a:	000780a3          	sb	zero,1(a5)

  // leave set-baud mode,
  // and set word length to 8 bits, no parity.
  WriteReg(LCR, LCR_EIGHT_BITS);
    8000080e:	00d701a3          	sb	a3,3(a4)

  // reset and enable FIFOs.
  WriteReg(FCR, FCR_FIFO_ENABLE | FCR_FIFO_CLEAR);
    80000812:	10000737          	lui	a4,0x10000
    80000816:	461d                	li	a2,7
    80000818:	00c70123          	sb	a2,2(a4) # 10000002 <_entry-0x6ffffffe>

  // enable transmit and receive interrupts.
  WriteReg(IER, IER_TX_ENABLE | IER_RX_ENABLE);
    8000081c:	00d780a3          	sb	a3,1(a5)

  initlock(&uart_tx_lock, "uart");
    80000820:	00008597          	auipc	a1,0x8
    80000824:	81858593          	addi	a1,a1,-2024 # 80008038 <etext+0x38>
    80000828:	00010517          	auipc	a0,0x10
    8000082c:	34050513          	addi	a0,a0,832 # 80010b68 <uart_tx_lock>
    80000830:	00000097          	auipc	ra,0x0
    80000834:	378080e7          	jalr	888(ra) # 80000ba8 <initlock>
}
    80000838:	60a2                	ld	ra,8(sp)
    8000083a:	6402                	ld	s0,0(sp)
    8000083c:	0141                	addi	sp,sp,16
    8000083e:	8082                	ret

0000000080000840 <uartputc_sync>:
// use interrupts, for use by kernel printf() and
// to echo characters. it spins waiting for the uart's
// output register to be empty.
void
uartputc_sync(int c)
{
    80000840:	1101                	addi	sp,sp,-32
    80000842:	ec06                	sd	ra,24(sp)
    80000844:	e822                	sd	s0,16(sp)
    80000846:	e426                	sd	s1,8(sp)
    80000848:	1000                	addi	s0,sp,32
    8000084a:	84aa                	mv	s1,a0
  push_off();
    8000084c:	00000097          	auipc	ra,0x0
    80000850:	3a0080e7          	jalr	928(ra) # 80000bec <push_off>

  if(panicked){
    80000854:	00008797          	auipc	a5,0x8
    80000858:	0cc7a783          	lw	a5,204(a5) # 80008920 <panicked>
    8000085c:	eb85                	bnez	a5,8000088c <uartputc_sync+0x4c>
    for(;;)
      ;
  }

  // wait for Transmit Holding Empty to be set in LSR.
  while((ReadReg(LSR) & LSR_TX_IDLE) == 0)
    8000085e:	10000737          	lui	a4,0x10000
    80000862:	0715                	addi	a4,a4,5 # 10000005 <_entry-0x6ffffffb>
    80000864:	00074783          	lbu	a5,0(a4)
    80000868:	0207f793          	andi	a5,a5,32
    8000086c:	dfe5                	beqz	a5,80000864 <uartputc_sync+0x24>
    ;
  WriteReg(THR, c);
    8000086e:	0ff4f513          	zext.b	a0,s1
    80000872:	100007b7          	lui	a5,0x10000
    80000876:	00a78023          	sb	a0,0(a5) # 10000000 <_entry-0x70000000>

  pop_off();
    8000087a:	00000097          	auipc	ra,0x0
    8000087e:	412080e7          	jalr	1042(ra) # 80000c8c <pop_off>
}
    80000882:	60e2                	ld	ra,24(sp)
    80000884:	6442                	ld	s0,16(sp)
    80000886:	64a2                	ld	s1,8(sp)
    80000888:	6105                	addi	sp,sp,32
    8000088a:	8082                	ret
    for(;;)
    8000088c:	a001                	j	8000088c <uartputc_sync+0x4c>

000000008000088e <uartstart>:
// called from both the top- and bottom-half.
void
uartstart()
{
  while(1){
    if(uart_tx_w == uart_tx_r){
    8000088e:	00008797          	auipc	a5,0x8
    80000892:	09a7b783          	ld	a5,154(a5) # 80008928 <uart_tx_r>
    80000896:	00008717          	auipc	a4,0x8
    8000089a:	09a73703          	ld	a4,154(a4) # 80008930 <uart_tx_w>
    8000089e:	06f70f63          	beq	a4,a5,8000091c <uartstart+0x8e>
{
    800008a2:	7139                	addi	sp,sp,-64
    800008a4:	fc06                	sd	ra,56(sp)
    800008a6:	f822                	sd	s0,48(sp)
    800008a8:	f426                	sd	s1,40(sp)
    800008aa:	f04a                	sd	s2,32(sp)
    800008ac:	ec4e                	sd	s3,24(sp)
    800008ae:	e852                	sd	s4,16(sp)
    800008b0:	e456                	sd	s5,8(sp)
    800008b2:	e05a                	sd	s6,0(sp)
    800008b4:	0080                	addi	s0,sp,64
      // transmit buffer is empty.
      return;
    }
    
    if((ReadReg(LSR) & LSR_TX_IDLE) == 0){
    800008b6:	10000937          	lui	s2,0x10000
    800008ba:	0915                	addi	s2,s2,5 # 10000005 <_entry-0x6ffffffb>
      // so we cannot give it another byte.
      // it will interrupt when it's ready for a new byte.
      return;
    }
    
    int c = uart_tx_buf[uart_tx_r % UART_TX_BUF_SIZE];
    800008bc:	00010a97          	auipc	s5,0x10
    800008c0:	2aca8a93          	addi	s5,s5,684 # 80010b68 <uart_tx_lock>
    uart_tx_r += 1;
    800008c4:	00008497          	auipc	s1,0x8
    800008c8:	06448493          	addi	s1,s1,100 # 80008928 <uart_tx_r>
    
    // maybe uartputc() is waiting for space in the buffer.
    wakeup(&uart_tx_r);
    
    WriteReg(THR, c);
    800008cc:	10000a37          	lui	s4,0x10000
    if(uart_tx_w == uart_tx_r){
    800008d0:	00008997          	auipc	s3,0x8
    800008d4:	06098993          	addi	s3,s3,96 # 80008930 <uart_tx_w>
    if((ReadReg(LSR) & LSR_TX_IDLE) == 0){
    800008d8:	00094703          	lbu	a4,0(s2)
    800008dc:	02077713          	andi	a4,a4,32
    800008e0:	c705                	beqz	a4,80000908 <uartstart+0x7a>
    int c = uart_tx_buf[uart_tx_r % UART_TX_BUF_SIZE];
    800008e2:	01f7f713          	andi	a4,a5,31
    800008e6:	9756                	add	a4,a4,s5
    800008e8:	01874b03          	lbu	s6,24(a4)
    uart_tx_r += 1;
    800008ec:	0785                	addi	a5,a5,1
    800008ee:	e09c                	sd	a5,0(s1)
    wakeup(&uart_tx_r);
    800008f0:	8526                	mv	a0,s1
    800008f2:	00002097          	auipc	ra,0x2
    800008f6:	866080e7          	jalr	-1946(ra) # 80002158 <wakeup>
    WriteReg(THR, c);
    800008fa:	016a0023          	sb	s6,0(s4) # 10000000 <_entry-0x70000000>
    if(uart_tx_w == uart_tx_r){
    800008fe:	609c                	ld	a5,0(s1)
    80000900:	0009b703          	ld	a4,0(s3)
    80000904:	fcf71ae3          	bne	a4,a5,800008d8 <uartstart+0x4a>
  }
}
    80000908:	70e2                	ld	ra,56(sp)
    8000090a:	7442                	ld	s0,48(sp)
    8000090c:	74a2                	ld	s1,40(sp)
    8000090e:	7902                	ld	s2,32(sp)
    80000910:	69e2                	ld	s3,24(sp)
    80000912:	6a42                	ld	s4,16(sp)
    80000914:	6aa2                	ld	s5,8(sp)
    80000916:	6b02                	ld	s6,0(sp)
    80000918:	6121                	addi	sp,sp,64
    8000091a:	8082                	ret
    8000091c:	8082                	ret

000000008000091e <uartputc>:
{
    8000091e:	7179                	addi	sp,sp,-48
    80000920:	f406                	sd	ra,40(sp)
    80000922:	f022                	sd	s0,32(sp)
    80000924:	ec26                	sd	s1,24(sp)
    80000926:	e84a                	sd	s2,16(sp)
    80000928:	e44e                	sd	s3,8(sp)
    8000092a:	e052                	sd	s4,0(sp)
    8000092c:	1800                	addi	s0,sp,48
    8000092e:	8a2a                	mv	s4,a0
  acquire(&uart_tx_lock);
    80000930:	00010517          	auipc	a0,0x10
    80000934:	23850513          	addi	a0,a0,568 # 80010b68 <uart_tx_lock>
    80000938:	00000097          	auipc	ra,0x0
    8000093c:	300080e7          	jalr	768(ra) # 80000c38 <acquire>
  if(panicked){
    80000940:	00008797          	auipc	a5,0x8
    80000944:	fe07a783          	lw	a5,-32(a5) # 80008920 <panicked>
    80000948:	e7c9                	bnez	a5,800009d2 <uartputc+0xb4>
  while(uart_tx_w == uart_tx_r + UART_TX_BUF_SIZE){
    8000094a:	00008717          	auipc	a4,0x8
    8000094e:	fe673703          	ld	a4,-26(a4) # 80008930 <uart_tx_w>
    80000952:	00008797          	auipc	a5,0x8
    80000956:	fd67b783          	ld	a5,-42(a5) # 80008928 <uart_tx_r>
    8000095a:	02078793          	addi	a5,a5,32
    sleep(&uart_tx_r, &uart_tx_lock);
    8000095e:	00010997          	auipc	s3,0x10
    80000962:	20a98993          	addi	s3,s3,522 # 80010b68 <uart_tx_lock>
    80000966:	00008497          	auipc	s1,0x8
    8000096a:	fc248493          	addi	s1,s1,-62 # 80008928 <uart_tx_r>
  while(uart_tx_w == uart_tx_r + UART_TX_BUF_SIZE){
    8000096e:	00008917          	auipc	s2,0x8
    80000972:	fc290913          	addi	s2,s2,-62 # 80008930 <uart_tx_w>
    80000976:	00e79f63          	bne	a5,a4,80000994 <uartputc+0x76>
    sleep(&uart_tx_r, &uart_tx_lock);
    8000097a:	85ce                	mv	a1,s3
    8000097c:	8526                	mv	a0,s1
    8000097e:	00001097          	auipc	ra,0x1
    80000982:	776080e7          	jalr	1910(ra) # 800020f4 <sleep>
  while(uart_tx_w == uart_tx_r + UART_TX_BUF_SIZE){
    80000986:	00093703          	ld	a4,0(s2)
    8000098a:	609c                	ld	a5,0(s1)
    8000098c:	02078793          	addi	a5,a5,32
    80000990:	fee785e3          	beq	a5,a4,8000097a <uartputc+0x5c>
  uart_tx_buf[uart_tx_w % UART_TX_BUF_SIZE] = c;
    80000994:	00010497          	auipc	s1,0x10
    80000998:	1d448493          	addi	s1,s1,468 # 80010b68 <uart_tx_lock>
    8000099c:	01f77793          	andi	a5,a4,31
    800009a0:	97a6                	add	a5,a5,s1
    800009a2:	01478c23          	sb	s4,24(a5)
  uart_tx_w += 1;
    800009a6:	0705                	addi	a4,a4,1
    800009a8:	00008797          	auipc	a5,0x8
    800009ac:	f8e7b423          	sd	a4,-120(a5) # 80008930 <uart_tx_w>
  uartstart();
    800009b0:	00000097          	auipc	ra,0x0
    800009b4:	ede080e7          	jalr	-290(ra) # 8000088e <uartstart>
  release(&uart_tx_lock);
    800009b8:	8526                	mv	a0,s1
    800009ba:	00000097          	auipc	ra,0x0
    800009be:	332080e7          	jalr	818(ra) # 80000cec <release>
}
    800009c2:	70a2                	ld	ra,40(sp)
    800009c4:	7402                	ld	s0,32(sp)
    800009c6:	64e2                	ld	s1,24(sp)
    800009c8:	6942                	ld	s2,16(sp)
    800009ca:	69a2                	ld	s3,8(sp)
    800009cc:	6a02                	ld	s4,0(sp)
    800009ce:	6145                	addi	sp,sp,48
    800009d0:	8082                	ret
    for(;;)
    800009d2:	a001                	j	800009d2 <uartputc+0xb4>

00000000800009d4 <uartgetc>:

// read one input character from the UART.
// return -1 if none is waiting.
int
uartgetc(void)
{
    800009d4:	1141                	addi	sp,sp,-16
    800009d6:	e422                	sd	s0,8(sp)
    800009d8:	0800                	addi	s0,sp,16
  if(ReadReg(LSR) & 0x01){
    800009da:	100007b7          	lui	a5,0x10000
    800009de:	0795                	addi	a5,a5,5 # 10000005 <_entry-0x6ffffffb>
    800009e0:	0007c783          	lbu	a5,0(a5)
    800009e4:	8b85                	andi	a5,a5,1
    800009e6:	cb81                	beqz	a5,800009f6 <uartgetc+0x22>
    // input data is ready.
    return ReadReg(RHR);
    800009e8:	100007b7          	lui	a5,0x10000
    800009ec:	0007c503          	lbu	a0,0(a5) # 10000000 <_entry-0x70000000>
  } else {
    return -1;
  }
}
    800009f0:	6422                	ld	s0,8(sp)
    800009f2:	0141                	addi	sp,sp,16
    800009f4:	8082                	ret
    return -1;
    800009f6:	557d                	li	a0,-1
    800009f8:	bfe5                	j	800009f0 <uartgetc+0x1c>

00000000800009fa <uartintr>:
// handle a uart interrupt, raised because input has
// arrived, or the uart is ready for more output, or
// both. called from devintr().
void
uartintr(void)
{
    800009fa:	1101                	addi	sp,sp,-32
    800009fc:	ec06                	sd	ra,24(sp)
    800009fe:	e822                	sd	s0,16(sp)
    80000a00:	e426                	sd	s1,8(sp)
    80000a02:	1000                	addi	s0,sp,32
  // read and process incoming characters.
  while(1){
    int c = uartgetc();
    if(c == -1)
    80000a04:	54fd                	li	s1,-1
    80000a06:	a029                	j	80000a10 <uartintr+0x16>
      break;
    consoleintr(c);
    80000a08:	00000097          	auipc	ra,0x0
    80000a0c:	8ce080e7          	jalr	-1842(ra) # 800002d6 <consoleintr>
    int c = uartgetc();
    80000a10:	00000097          	auipc	ra,0x0
    80000a14:	fc4080e7          	jalr	-60(ra) # 800009d4 <uartgetc>
    if(c == -1)
    80000a18:	fe9518e3          	bne	a0,s1,80000a08 <uartintr+0xe>
  }

  // send buffered characters.
  acquire(&uart_tx_lock);
    80000a1c:	00010497          	auipc	s1,0x10
    80000a20:	14c48493          	addi	s1,s1,332 # 80010b68 <uart_tx_lock>
    80000a24:	8526                	mv	a0,s1
    80000a26:	00000097          	auipc	ra,0x0
    80000a2a:	212080e7          	jalr	530(ra) # 80000c38 <acquire>
  uartstart();
    80000a2e:	00000097          	auipc	ra,0x0
    80000a32:	e60080e7          	jalr	-416(ra) # 8000088e <uartstart>
  release(&uart_tx_lock);
    80000a36:	8526                	mv	a0,s1
    80000a38:	00000097          	auipc	ra,0x0
    80000a3c:	2b4080e7          	jalr	692(ra) # 80000cec <release>
}
    80000a40:	60e2                	ld	ra,24(sp)
    80000a42:	6442                	ld	s0,16(sp)
    80000a44:	64a2                	ld	s1,8(sp)
    80000a46:	6105                	addi	sp,sp,32
    80000a48:	8082                	ret

0000000080000a4a <kfree>:
// which normally should have been returned by a
// call to kalloc().  (The exception is when
// initializing the allocator; see kinit above.)
void
kfree(void *pa)
{
    80000a4a:	1101                	addi	sp,sp,-32
    80000a4c:	ec06                	sd	ra,24(sp)
    80000a4e:	e822                	sd	s0,16(sp)
    80000a50:	e426                	sd	s1,8(sp)
    80000a52:	e04a                	sd	s2,0(sp)
    80000a54:	1000                	addi	s0,sp,32
  struct run *r;

  if(((uint64)pa % PGSIZE) != 0 || (char*)pa < end || (uint64)pa >= PHYSTOP)
    80000a56:	03451793          	slli	a5,a0,0x34
    80000a5a:	ebb9                	bnez	a5,80000ab0 <kfree+0x66>
    80000a5c:	84aa                	mv	s1,a0
    80000a5e:	00022797          	auipc	a5,0x22
    80000a62:	b7278793          	addi	a5,a5,-1166 # 800225d0 <end>
    80000a66:	04f56563          	bltu	a0,a5,80000ab0 <kfree+0x66>
    80000a6a:	47c5                	li	a5,17
    80000a6c:	07ee                	slli	a5,a5,0x1b
    80000a6e:	04f57163          	bgeu	a0,a5,80000ab0 <kfree+0x66>
    panic("kfree");

  // Fill with junk to catch dangling refs.
  memset(pa, 1, PGSIZE);
    80000a72:	6605                	lui	a2,0x1
    80000a74:	4585                	li	a1,1
    80000a76:	00000097          	auipc	ra,0x0
    80000a7a:	2be080e7          	jalr	702(ra) # 80000d34 <memset>

  r = (struct run*)pa;

  acquire(&kmem.lock);
    80000a7e:	00010917          	auipc	s2,0x10
    80000a82:	12290913          	addi	s2,s2,290 # 80010ba0 <kmem>
    80000a86:	854a                	mv	a0,s2
    80000a88:	00000097          	auipc	ra,0x0
    80000a8c:	1b0080e7          	jalr	432(ra) # 80000c38 <acquire>
  r->next = kmem.freelist;
    80000a90:	01893783          	ld	a5,24(s2)
    80000a94:	e09c                	sd	a5,0(s1)
  kmem.freelist = r;
    80000a96:	00993c23          	sd	s1,24(s2)
  release(&kmem.lock);
    80000a9a:	854a                	mv	a0,s2
    80000a9c:	00000097          	auipc	ra,0x0
    80000aa0:	250080e7          	jalr	592(ra) # 80000cec <release>
}
    80000aa4:	60e2                	ld	ra,24(sp)
    80000aa6:	6442                	ld	s0,16(sp)
    80000aa8:	64a2                	ld	s1,8(sp)
    80000aaa:	6902                	ld	s2,0(sp)
    80000aac:	6105                	addi	sp,sp,32
    80000aae:	8082                	ret
    panic("kfree");
    80000ab0:	00007517          	auipc	a0,0x7
    80000ab4:	59050513          	addi	a0,a0,1424 # 80008040 <etext+0x40>
    80000ab8:	00000097          	auipc	ra,0x0
    80000abc:	aa8080e7          	jalr	-1368(ra) # 80000560 <panic>

0000000080000ac0 <freerange>:
{
    80000ac0:	7179                	addi	sp,sp,-48
    80000ac2:	f406                	sd	ra,40(sp)
    80000ac4:	f022                	sd	s0,32(sp)
    80000ac6:	ec26                	sd	s1,24(sp)
    80000ac8:	1800                	addi	s0,sp,48
  p = (char*)PGROUNDUP((uint64)pa_start);
    80000aca:	6785                	lui	a5,0x1
    80000acc:	fff78713          	addi	a4,a5,-1 # fff <_entry-0x7ffff001>
    80000ad0:	00e504b3          	add	s1,a0,a4
    80000ad4:	777d                	lui	a4,0xfffff
    80000ad6:	8cf9                	and	s1,s1,a4
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000ad8:	94be                	add	s1,s1,a5
    80000ada:	0295e463          	bltu	a1,s1,80000b02 <freerange+0x42>
    80000ade:	e84a                	sd	s2,16(sp)
    80000ae0:	e44e                	sd	s3,8(sp)
    80000ae2:	e052                	sd	s4,0(sp)
    80000ae4:	892e                	mv	s2,a1
    kfree(p);
    80000ae6:	7a7d                	lui	s4,0xfffff
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000ae8:	6985                	lui	s3,0x1
    kfree(p);
    80000aea:	01448533          	add	a0,s1,s4
    80000aee:	00000097          	auipc	ra,0x0
    80000af2:	f5c080e7          	jalr	-164(ra) # 80000a4a <kfree>
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000af6:	94ce                	add	s1,s1,s3
    80000af8:	fe9979e3          	bgeu	s2,s1,80000aea <freerange+0x2a>
    80000afc:	6942                	ld	s2,16(sp)
    80000afe:	69a2                	ld	s3,8(sp)
    80000b00:	6a02                	ld	s4,0(sp)
}
    80000b02:	70a2                	ld	ra,40(sp)
    80000b04:	7402                	ld	s0,32(sp)
    80000b06:	64e2                	ld	s1,24(sp)
    80000b08:	6145                	addi	sp,sp,48
    80000b0a:	8082                	ret

0000000080000b0c <kinit>:
{
    80000b0c:	1141                	addi	sp,sp,-16
    80000b0e:	e406                	sd	ra,8(sp)
    80000b10:	e022                	sd	s0,0(sp)
    80000b12:	0800                	addi	s0,sp,16
  initlock(&kmem.lock, "kmem");
    80000b14:	00007597          	auipc	a1,0x7
    80000b18:	53458593          	addi	a1,a1,1332 # 80008048 <etext+0x48>
    80000b1c:	00010517          	auipc	a0,0x10
    80000b20:	08450513          	addi	a0,a0,132 # 80010ba0 <kmem>
    80000b24:	00000097          	auipc	ra,0x0
    80000b28:	084080e7          	jalr	132(ra) # 80000ba8 <initlock>
  freerange(end, (void*)PHYSTOP);
    80000b2c:	45c5                	li	a1,17
    80000b2e:	05ee                	slli	a1,a1,0x1b
    80000b30:	00022517          	auipc	a0,0x22
    80000b34:	aa050513          	addi	a0,a0,-1376 # 800225d0 <end>
    80000b38:	00000097          	auipc	ra,0x0
    80000b3c:	f88080e7          	jalr	-120(ra) # 80000ac0 <freerange>
}
    80000b40:	60a2                	ld	ra,8(sp)
    80000b42:	6402                	ld	s0,0(sp)
    80000b44:	0141                	addi	sp,sp,16
    80000b46:	8082                	ret

0000000080000b48 <kalloc>:
// Allocate one 4096-byte page of physical memory.
// Returns a pointer that the kernel can use.
// Returns 0 if the memory cannot be allocated.
void *
kalloc(void)
{
    80000b48:	1101                	addi	sp,sp,-32
    80000b4a:	ec06                	sd	ra,24(sp)
    80000b4c:	e822                	sd	s0,16(sp)
    80000b4e:	e426                	sd	s1,8(sp)
    80000b50:	1000                	addi	s0,sp,32
  struct run *r;

  acquire(&kmem.lock);
    80000b52:	00010497          	auipc	s1,0x10
    80000b56:	04e48493          	addi	s1,s1,78 # 80010ba0 <kmem>
    80000b5a:	8526                	mv	a0,s1
    80000b5c:	00000097          	auipc	ra,0x0
    80000b60:	0dc080e7          	jalr	220(ra) # 80000c38 <acquire>
  r = kmem.freelist;
    80000b64:	6c84                	ld	s1,24(s1)
  if(r)
    80000b66:	c885                	beqz	s1,80000b96 <kalloc+0x4e>
    kmem.freelist = r->next;
    80000b68:	609c                	ld	a5,0(s1)
    80000b6a:	00010517          	auipc	a0,0x10
    80000b6e:	03650513          	addi	a0,a0,54 # 80010ba0 <kmem>
    80000b72:	ed1c                	sd	a5,24(a0)
  release(&kmem.lock);
    80000b74:	00000097          	auipc	ra,0x0
    80000b78:	178080e7          	jalr	376(ra) # 80000cec <release>

  if(r)
    memset((char*)r, 5, PGSIZE); // fill with junk
    80000b7c:	6605                	lui	a2,0x1
    80000b7e:	4595                	li	a1,5
    80000b80:	8526                	mv	a0,s1
    80000b82:	00000097          	auipc	ra,0x0
    80000b86:	1b2080e7          	jalr	434(ra) # 80000d34 <memset>
  return (void*)r;
}
    80000b8a:	8526                	mv	a0,s1
    80000b8c:	60e2                	ld	ra,24(sp)
    80000b8e:	6442                	ld	s0,16(sp)
    80000b90:	64a2                	ld	s1,8(sp)
    80000b92:	6105                	addi	sp,sp,32
    80000b94:	8082                	ret
  release(&kmem.lock);
    80000b96:	00010517          	auipc	a0,0x10
    80000b9a:	00a50513          	addi	a0,a0,10 # 80010ba0 <kmem>
    80000b9e:	00000097          	auipc	ra,0x0
    80000ba2:	14e080e7          	jalr	334(ra) # 80000cec <release>
  if(r)
    80000ba6:	b7d5                	j	80000b8a <kalloc+0x42>

0000000080000ba8 <initlock>:
#include "proc.h"
#include "defs.h"

void
initlock(struct spinlock *lk, char *name)
{
    80000ba8:	1141                	addi	sp,sp,-16
    80000baa:	e422                	sd	s0,8(sp)
    80000bac:	0800                	addi	s0,sp,16
  lk->name = name;
    80000bae:	e50c                	sd	a1,8(a0)
  lk->locked = 0;
    80000bb0:	00052023          	sw	zero,0(a0)
  lk->cpu = 0;
    80000bb4:	00053823          	sd	zero,16(a0)
}
    80000bb8:	6422                	ld	s0,8(sp)
    80000bba:	0141                	addi	sp,sp,16
    80000bbc:	8082                	ret

0000000080000bbe <holding>:
// Interrupts must be off.
int
holding(struct spinlock *lk)
{
  int r;
  r = (lk->locked && lk->cpu == mycpu());
    80000bbe:	411c                	lw	a5,0(a0)
    80000bc0:	e399                	bnez	a5,80000bc6 <holding+0x8>
    80000bc2:	4501                	li	a0,0
  return r;
}
    80000bc4:	8082                	ret
{
    80000bc6:	1101                	addi	sp,sp,-32
    80000bc8:	ec06                	sd	ra,24(sp)
    80000bca:	e822                	sd	s0,16(sp)
    80000bcc:	e426                	sd	s1,8(sp)
    80000bce:	1000                	addi	s0,sp,32
  r = (lk->locked && lk->cpu == mycpu());
    80000bd0:	6904                	ld	s1,16(a0)
    80000bd2:	00001097          	auipc	ra,0x1
    80000bd6:	e5c080e7          	jalr	-420(ra) # 80001a2e <mycpu>
    80000bda:	40a48533          	sub	a0,s1,a0
    80000bde:	00153513          	seqz	a0,a0
}
    80000be2:	60e2                	ld	ra,24(sp)
    80000be4:	6442                	ld	s0,16(sp)
    80000be6:	64a2                	ld	s1,8(sp)
    80000be8:	6105                	addi	sp,sp,32
    80000bea:	8082                	ret

0000000080000bec <push_off>:
// it takes two pop_off()s to undo two push_off()s.  Also, if interrupts
// are initially off, then push_off, pop_off leaves them off.

void
push_off(void)
{
    80000bec:	1101                	addi	sp,sp,-32
    80000bee:	ec06                	sd	ra,24(sp)
    80000bf0:	e822                	sd	s0,16(sp)
    80000bf2:	e426                	sd	s1,8(sp)
    80000bf4:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80000bf6:	100024f3          	csrr	s1,sstatus
    80000bfa:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    80000bfe:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80000c00:	10079073          	csrw	sstatus,a5
  int old = intr_get();

  intr_off();
  if(mycpu()->noff == 0)
    80000c04:	00001097          	auipc	ra,0x1
    80000c08:	e2a080e7          	jalr	-470(ra) # 80001a2e <mycpu>
    80000c0c:	5d3c                	lw	a5,120(a0)
    80000c0e:	cf89                	beqz	a5,80000c28 <push_off+0x3c>
    mycpu()->intena = old;
  mycpu()->noff += 1;
    80000c10:	00001097          	auipc	ra,0x1
    80000c14:	e1e080e7          	jalr	-482(ra) # 80001a2e <mycpu>
    80000c18:	5d3c                	lw	a5,120(a0)
    80000c1a:	2785                	addiw	a5,a5,1
    80000c1c:	dd3c                	sw	a5,120(a0)
}
    80000c1e:	60e2                	ld	ra,24(sp)
    80000c20:	6442                	ld	s0,16(sp)
    80000c22:	64a2                	ld	s1,8(sp)
    80000c24:	6105                	addi	sp,sp,32
    80000c26:	8082                	ret
    mycpu()->intena = old;
    80000c28:	00001097          	auipc	ra,0x1
    80000c2c:	e06080e7          	jalr	-506(ra) # 80001a2e <mycpu>
  return (x & SSTATUS_SIE) != 0;
    80000c30:	8085                	srli	s1,s1,0x1
    80000c32:	8885                	andi	s1,s1,1
    80000c34:	dd64                	sw	s1,124(a0)
    80000c36:	bfe9                	j	80000c10 <push_off+0x24>

0000000080000c38 <acquire>:
{
    80000c38:	1101                	addi	sp,sp,-32
    80000c3a:	ec06                	sd	ra,24(sp)
    80000c3c:	e822                	sd	s0,16(sp)
    80000c3e:	e426                	sd	s1,8(sp)
    80000c40:	1000                	addi	s0,sp,32
    80000c42:	84aa                	mv	s1,a0
  push_off(); // disable interrupts to avoid deadlock.
    80000c44:	00000097          	auipc	ra,0x0
    80000c48:	fa8080e7          	jalr	-88(ra) # 80000bec <push_off>
  if(holding(lk))
    80000c4c:	8526                	mv	a0,s1
    80000c4e:	00000097          	auipc	ra,0x0
    80000c52:	f70080e7          	jalr	-144(ra) # 80000bbe <holding>
  while(__sync_lock_test_and_set(&lk->locked, 1) != 0)
    80000c56:	4705                	li	a4,1
  if(holding(lk))
    80000c58:	e115                	bnez	a0,80000c7c <acquire+0x44>
  while(__sync_lock_test_and_set(&lk->locked, 1) != 0)
    80000c5a:	87ba                	mv	a5,a4
    80000c5c:	0cf4a7af          	amoswap.w.aq	a5,a5,(s1)
    80000c60:	2781                	sext.w	a5,a5
    80000c62:	ffe5                	bnez	a5,80000c5a <acquire+0x22>
  __sync_synchronize();
    80000c64:	0ff0000f          	fence
  lk->cpu = mycpu();
    80000c68:	00001097          	auipc	ra,0x1
    80000c6c:	dc6080e7          	jalr	-570(ra) # 80001a2e <mycpu>
    80000c70:	e888                	sd	a0,16(s1)
}
    80000c72:	60e2                	ld	ra,24(sp)
    80000c74:	6442                	ld	s0,16(sp)
    80000c76:	64a2                	ld	s1,8(sp)
    80000c78:	6105                	addi	sp,sp,32
    80000c7a:	8082                	ret
    panic("acquire");
    80000c7c:	00007517          	auipc	a0,0x7
    80000c80:	3d450513          	addi	a0,a0,980 # 80008050 <etext+0x50>
    80000c84:	00000097          	auipc	ra,0x0
    80000c88:	8dc080e7          	jalr	-1828(ra) # 80000560 <panic>

0000000080000c8c <pop_off>:

void
pop_off(void)
{
    80000c8c:	1141                	addi	sp,sp,-16
    80000c8e:	e406                	sd	ra,8(sp)
    80000c90:	e022                	sd	s0,0(sp)
    80000c92:	0800                	addi	s0,sp,16
  struct cpu *c = mycpu();
    80000c94:	00001097          	auipc	ra,0x1
    80000c98:	d9a080e7          	jalr	-614(ra) # 80001a2e <mycpu>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80000c9c:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80000ca0:	8b89                	andi	a5,a5,2
  if(intr_get())
    80000ca2:	e78d                	bnez	a5,80000ccc <pop_off+0x40>
    panic("pop_off - interruptible");
  if(c->noff < 1)
    80000ca4:	5d3c                	lw	a5,120(a0)
    80000ca6:	02f05b63          	blez	a5,80000cdc <pop_off+0x50>
    panic("pop_off");
  c->noff -= 1;
    80000caa:	37fd                	addiw	a5,a5,-1
    80000cac:	0007871b          	sext.w	a4,a5
    80000cb0:	dd3c                	sw	a5,120(a0)
  if(c->noff == 0 && c->intena)
    80000cb2:	eb09                	bnez	a4,80000cc4 <pop_off+0x38>
    80000cb4:	5d7c                	lw	a5,124(a0)
    80000cb6:	c799                	beqz	a5,80000cc4 <pop_off+0x38>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80000cb8:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80000cbc:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80000cc0:	10079073          	csrw	sstatus,a5
    intr_on();
}
    80000cc4:	60a2                	ld	ra,8(sp)
    80000cc6:	6402                	ld	s0,0(sp)
    80000cc8:	0141                	addi	sp,sp,16
    80000cca:	8082                	ret
    panic("pop_off - interruptible");
    80000ccc:	00007517          	auipc	a0,0x7
    80000cd0:	38c50513          	addi	a0,a0,908 # 80008058 <etext+0x58>
    80000cd4:	00000097          	auipc	ra,0x0
    80000cd8:	88c080e7          	jalr	-1908(ra) # 80000560 <panic>
    panic("pop_off");
    80000cdc:	00007517          	auipc	a0,0x7
    80000ce0:	39450513          	addi	a0,a0,916 # 80008070 <etext+0x70>
    80000ce4:	00000097          	auipc	ra,0x0
    80000ce8:	87c080e7          	jalr	-1924(ra) # 80000560 <panic>

0000000080000cec <release>:
{
    80000cec:	1101                	addi	sp,sp,-32
    80000cee:	ec06                	sd	ra,24(sp)
    80000cf0:	e822                	sd	s0,16(sp)
    80000cf2:	e426                	sd	s1,8(sp)
    80000cf4:	1000                	addi	s0,sp,32
    80000cf6:	84aa                	mv	s1,a0
  if(!holding(lk))
    80000cf8:	00000097          	auipc	ra,0x0
    80000cfc:	ec6080e7          	jalr	-314(ra) # 80000bbe <holding>
    80000d00:	c115                	beqz	a0,80000d24 <release+0x38>
  lk->cpu = 0;
    80000d02:	0004b823          	sd	zero,16(s1)
  __sync_synchronize();
    80000d06:	0ff0000f          	fence
  __sync_lock_release(&lk->locked);
    80000d0a:	0f50000f          	fence	iorw,ow
    80000d0e:	0804a02f          	amoswap.w	zero,zero,(s1)
  pop_off();
    80000d12:	00000097          	auipc	ra,0x0
    80000d16:	f7a080e7          	jalr	-134(ra) # 80000c8c <pop_off>
}
    80000d1a:	60e2                	ld	ra,24(sp)
    80000d1c:	6442                	ld	s0,16(sp)
    80000d1e:	64a2                	ld	s1,8(sp)
    80000d20:	6105                	addi	sp,sp,32
    80000d22:	8082                	ret
    panic("release");
    80000d24:	00007517          	auipc	a0,0x7
    80000d28:	35450513          	addi	a0,a0,852 # 80008078 <etext+0x78>
    80000d2c:	00000097          	auipc	ra,0x0
    80000d30:	834080e7          	jalr	-1996(ra) # 80000560 <panic>

0000000080000d34 <memset>:
#include "types.h"

void*
memset(void *dst, int c, uint n)
{
    80000d34:	1141                	addi	sp,sp,-16
    80000d36:	e422                	sd	s0,8(sp)
    80000d38:	0800                	addi	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
    80000d3a:	ca19                	beqz	a2,80000d50 <memset+0x1c>
    80000d3c:	87aa                	mv	a5,a0
    80000d3e:	1602                	slli	a2,a2,0x20
    80000d40:	9201                	srli	a2,a2,0x20
    80000d42:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
    80000d46:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
    80000d4a:	0785                	addi	a5,a5,1
    80000d4c:	fee79de3          	bne	a5,a4,80000d46 <memset+0x12>
  }
  return dst;
}
    80000d50:	6422                	ld	s0,8(sp)
    80000d52:	0141                	addi	sp,sp,16
    80000d54:	8082                	ret

0000000080000d56 <memcmp>:

int
memcmp(const void *v1, const void *v2, uint n)
{
    80000d56:	1141                	addi	sp,sp,-16
    80000d58:	e422                	sd	s0,8(sp)
    80000d5a:	0800                	addi	s0,sp,16
  const uchar *s1, *s2;

  s1 = v1;
  s2 = v2;
  while(n-- > 0){
    80000d5c:	ca05                	beqz	a2,80000d8c <memcmp+0x36>
    80000d5e:	fff6069b          	addiw	a3,a2,-1 # fff <_entry-0x7ffff001>
    80000d62:	1682                	slli	a3,a3,0x20
    80000d64:	9281                	srli	a3,a3,0x20
    80000d66:	0685                	addi	a3,a3,1
    80000d68:	96aa                	add	a3,a3,a0
    if(*s1 != *s2)
    80000d6a:	00054783          	lbu	a5,0(a0)
    80000d6e:	0005c703          	lbu	a4,0(a1)
    80000d72:	00e79863          	bne	a5,a4,80000d82 <memcmp+0x2c>
      return *s1 - *s2;
    s1++, s2++;
    80000d76:	0505                	addi	a0,a0,1
    80000d78:	0585                	addi	a1,a1,1
  while(n-- > 0){
    80000d7a:	fed518e3          	bne	a0,a3,80000d6a <memcmp+0x14>
  }

  return 0;
    80000d7e:	4501                	li	a0,0
    80000d80:	a019                	j	80000d86 <memcmp+0x30>
      return *s1 - *s2;
    80000d82:	40e7853b          	subw	a0,a5,a4
}
    80000d86:	6422                	ld	s0,8(sp)
    80000d88:	0141                	addi	sp,sp,16
    80000d8a:	8082                	ret
  return 0;
    80000d8c:	4501                	li	a0,0
    80000d8e:	bfe5                	j	80000d86 <memcmp+0x30>

0000000080000d90 <memmove>:

void*
memmove(void *dst, const void *src, uint n)
{
    80000d90:	1141                	addi	sp,sp,-16
    80000d92:	e422                	sd	s0,8(sp)
    80000d94:	0800                	addi	s0,sp,16
  const char *s;
  char *d;

  if(n == 0)
    80000d96:	c205                	beqz	a2,80000db6 <memmove+0x26>
    return dst;
  
  s = src;
  d = dst;
  if(s < d && s + n > d){
    80000d98:	02a5e263          	bltu	a1,a0,80000dbc <memmove+0x2c>
    s += n;
    d += n;
    while(n-- > 0)
      *--d = *--s;
  } else
    while(n-- > 0)
    80000d9c:	1602                	slli	a2,a2,0x20
    80000d9e:	9201                	srli	a2,a2,0x20
    80000da0:	00c587b3          	add	a5,a1,a2
{
    80000da4:	872a                	mv	a4,a0
      *d++ = *s++;
    80000da6:	0585                	addi	a1,a1,1
    80000da8:	0705                	addi	a4,a4,1 # fffffffffffff001 <end+0xffffffff7ffdca31>
    80000daa:	fff5c683          	lbu	a3,-1(a1)
    80000dae:	fed70fa3          	sb	a3,-1(a4)
    while(n-- > 0)
    80000db2:	feb79ae3          	bne	a5,a1,80000da6 <memmove+0x16>

  return dst;
}
    80000db6:	6422                	ld	s0,8(sp)
    80000db8:	0141                	addi	sp,sp,16
    80000dba:	8082                	ret
  if(s < d && s + n > d){
    80000dbc:	02061693          	slli	a3,a2,0x20
    80000dc0:	9281                	srli	a3,a3,0x20
    80000dc2:	00d58733          	add	a4,a1,a3
    80000dc6:	fce57be3          	bgeu	a0,a4,80000d9c <memmove+0xc>
    d += n;
    80000dca:	96aa                	add	a3,a3,a0
    while(n-- > 0)
    80000dcc:	fff6079b          	addiw	a5,a2,-1
    80000dd0:	1782                	slli	a5,a5,0x20
    80000dd2:	9381                	srli	a5,a5,0x20
    80000dd4:	fff7c793          	not	a5,a5
    80000dd8:	97ba                	add	a5,a5,a4
      *--d = *--s;
    80000dda:	177d                	addi	a4,a4,-1
    80000ddc:	16fd                	addi	a3,a3,-1
    80000dde:	00074603          	lbu	a2,0(a4)
    80000de2:	00c68023          	sb	a2,0(a3)
    while(n-- > 0)
    80000de6:	fef71ae3          	bne	a4,a5,80000dda <memmove+0x4a>
    80000dea:	b7f1                	j	80000db6 <memmove+0x26>

0000000080000dec <memcpy>:

// memcpy exists to placate GCC.  Use memmove.
void*
memcpy(void *dst, const void *src, uint n)
{
    80000dec:	1141                	addi	sp,sp,-16
    80000dee:	e406                	sd	ra,8(sp)
    80000df0:	e022                	sd	s0,0(sp)
    80000df2:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
    80000df4:	00000097          	auipc	ra,0x0
    80000df8:	f9c080e7          	jalr	-100(ra) # 80000d90 <memmove>
}
    80000dfc:	60a2                	ld	ra,8(sp)
    80000dfe:	6402                	ld	s0,0(sp)
    80000e00:	0141                	addi	sp,sp,16
    80000e02:	8082                	ret

0000000080000e04 <strncmp>:

int
strncmp(const char *p, const char *q, uint n)
{
    80000e04:	1141                	addi	sp,sp,-16
    80000e06:	e422                	sd	s0,8(sp)
    80000e08:	0800                	addi	s0,sp,16
  while(n > 0 && *p && *p == *q)
    80000e0a:	ce11                	beqz	a2,80000e26 <strncmp+0x22>
    80000e0c:	00054783          	lbu	a5,0(a0)
    80000e10:	cf89                	beqz	a5,80000e2a <strncmp+0x26>
    80000e12:	0005c703          	lbu	a4,0(a1)
    80000e16:	00f71a63          	bne	a4,a5,80000e2a <strncmp+0x26>
    n--, p++, q++;
    80000e1a:	367d                	addiw	a2,a2,-1
    80000e1c:	0505                	addi	a0,a0,1
    80000e1e:	0585                	addi	a1,a1,1
  while(n > 0 && *p && *p == *q)
    80000e20:	f675                	bnez	a2,80000e0c <strncmp+0x8>
  if(n == 0)
    return 0;
    80000e22:	4501                	li	a0,0
    80000e24:	a801                	j	80000e34 <strncmp+0x30>
    80000e26:	4501                	li	a0,0
    80000e28:	a031                	j	80000e34 <strncmp+0x30>
  return (uchar)*p - (uchar)*q;
    80000e2a:	00054503          	lbu	a0,0(a0)
    80000e2e:	0005c783          	lbu	a5,0(a1)
    80000e32:	9d1d                	subw	a0,a0,a5
}
    80000e34:	6422                	ld	s0,8(sp)
    80000e36:	0141                	addi	sp,sp,16
    80000e38:	8082                	ret

0000000080000e3a <strncpy>:

char*
strncpy(char *s, const char *t, int n)
{
    80000e3a:	1141                	addi	sp,sp,-16
    80000e3c:	e422                	sd	s0,8(sp)
    80000e3e:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while(n-- > 0 && (*s++ = *t++) != 0)
    80000e40:	87aa                	mv	a5,a0
    80000e42:	86b2                	mv	a3,a2
    80000e44:	367d                	addiw	a2,a2,-1
    80000e46:	02d05563          	blez	a3,80000e70 <strncpy+0x36>
    80000e4a:	0785                	addi	a5,a5,1
    80000e4c:	0005c703          	lbu	a4,0(a1)
    80000e50:	fee78fa3          	sb	a4,-1(a5)
    80000e54:	0585                	addi	a1,a1,1
    80000e56:	f775                	bnez	a4,80000e42 <strncpy+0x8>
    ;
  while(n-- > 0)
    80000e58:	873e                	mv	a4,a5
    80000e5a:	9fb5                	addw	a5,a5,a3
    80000e5c:	37fd                	addiw	a5,a5,-1
    80000e5e:	00c05963          	blez	a2,80000e70 <strncpy+0x36>
    *s++ = 0;
    80000e62:	0705                	addi	a4,a4,1
    80000e64:	fe070fa3          	sb	zero,-1(a4)
  while(n-- > 0)
    80000e68:	40e786bb          	subw	a3,a5,a4
    80000e6c:	fed04be3          	bgtz	a3,80000e62 <strncpy+0x28>
  return os;
}
    80000e70:	6422                	ld	s0,8(sp)
    80000e72:	0141                	addi	sp,sp,16
    80000e74:	8082                	ret

0000000080000e76 <safestrcpy>:

// Like strncpy but guaranteed to NUL-terminate.
char*
safestrcpy(char *s, const char *t, int n)
{
    80000e76:	1141                	addi	sp,sp,-16
    80000e78:	e422                	sd	s0,8(sp)
    80000e7a:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  if(n <= 0)
    80000e7c:	02c05363          	blez	a2,80000ea2 <safestrcpy+0x2c>
    80000e80:	fff6069b          	addiw	a3,a2,-1
    80000e84:	1682                	slli	a3,a3,0x20
    80000e86:	9281                	srli	a3,a3,0x20
    80000e88:	96ae                	add	a3,a3,a1
    80000e8a:	87aa                	mv	a5,a0
    return os;
  while(--n > 0 && (*s++ = *t++) != 0)
    80000e8c:	00d58963          	beq	a1,a3,80000e9e <safestrcpy+0x28>
    80000e90:	0585                	addi	a1,a1,1
    80000e92:	0785                	addi	a5,a5,1
    80000e94:	fff5c703          	lbu	a4,-1(a1)
    80000e98:	fee78fa3          	sb	a4,-1(a5)
    80000e9c:	fb65                	bnez	a4,80000e8c <safestrcpy+0x16>
    ;
  *s = 0;
    80000e9e:	00078023          	sb	zero,0(a5)
  return os;
}
    80000ea2:	6422                	ld	s0,8(sp)
    80000ea4:	0141                	addi	sp,sp,16
    80000ea6:	8082                	ret

0000000080000ea8 <strlen>:

int
strlen(const char *s)
{
    80000ea8:	1141                	addi	sp,sp,-16
    80000eaa:	e422                	sd	s0,8(sp)
    80000eac:	0800                	addi	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
    80000eae:	00054783          	lbu	a5,0(a0)
    80000eb2:	cf91                	beqz	a5,80000ece <strlen+0x26>
    80000eb4:	0505                	addi	a0,a0,1
    80000eb6:	87aa                	mv	a5,a0
    80000eb8:	86be                	mv	a3,a5
    80000eba:	0785                	addi	a5,a5,1
    80000ebc:	fff7c703          	lbu	a4,-1(a5)
    80000ec0:	ff65                	bnez	a4,80000eb8 <strlen+0x10>
    80000ec2:	40a6853b          	subw	a0,a3,a0
    80000ec6:	2505                	addiw	a0,a0,1
    ;
  return n;
}
    80000ec8:	6422                	ld	s0,8(sp)
    80000eca:	0141                	addi	sp,sp,16
    80000ecc:	8082                	ret
  for(n = 0; s[n]; n++)
    80000ece:	4501                	li	a0,0
    80000ed0:	bfe5                	j	80000ec8 <strlen+0x20>

0000000080000ed2 <main>:
volatile static int started = 0;

// start() jumps here in supervisor mode on all CPUs.
void
main()
{
    80000ed2:	1141                	addi	sp,sp,-16
    80000ed4:	e406                	sd	ra,8(sp)
    80000ed6:	e022                	sd	s0,0(sp)
    80000ed8:	0800                	addi	s0,sp,16
  if(cpuid() == 0){
    80000eda:	00001097          	auipc	ra,0x1
    80000ede:	b44080e7          	jalr	-1212(ra) # 80001a1e <cpuid>
    virtio_disk_init(); // emulated hard disk
    userinit();      // first user process
    __sync_synchronize();
    started = 1;
  } else {
    while(started == 0)
    80000ee2:	00008717          	auipc	a4,0x8
    80000ee6:	a5670713          	addi	a4,a4,-1450 # 80008938 <started>
  if(cpuid() == 0){
    80000eea:	c139                	beqz	a0,80000f30 <main+0x5e>
    while(started == 0)
    80000eec:	431c                	lw	a5,0(a4)
    80000eee:	2781                	sext.w	a5,a5
    80000ef0:	dff5                	beqz	a5,80000eec <main+0x1a>
      ;
    __sync_synchronize();
    80000ef2:	0ff0000f          	fence
    printf("hart %d starting\n", cpuid());
    80000ef6:	00001097          	auipc	ra,0x1
    80000efa:	b28080e7          	jalr	-1240(ra) # 80001a1e <cpuid>
    80000efe:	85aa                	mv	a1,a0
    80000f00:	00007517          	auipc	a0,0x7
    80000f04:	19850513          	addi	a0,a0,408 # 80008098 <etext+0x98>
    80000f08:	fffff097          	auipc	ra,0xfffff
    80000f0c:	6a2080e7          	jalr	1698(ra) # 800005aa <printf>
    kvminithart();    // turn on paging
    80000f10:	00000097          	auipc	ra,0x0
    80000f14:	0d8080e7          	jalr	216(ra) # 80000fe8 <kvminithart>
    trapinithart();   // install kernel trap vector
    80000f18:	00001097          	auipc	ra,0x1
    80000f1c:	7d2080e7          	jalr	2002(ra) # 800026ea <trapinithart>
    plicinithart();   // ask PLIC for device interrupts
    80000f20:	00005097          	auipc	ra,0x5
    80000f24:	f04080e7          	jalr	-252(ra) # 80005e24 <plicinithart>
  }

  scheduler();        
    80000f28:	00001097          	auipc	ra,0x1
    80000f2c:	01a080e7          	jalr	26(ra) # 80001f42 <scheduler>
    consoleinit();
    80000f30:	fffff097          	auipc	ra,0xfffff
    80000f34:	540080e7          	jalr	1344(ra) # 80000470 <consoleinit>
    printfinit();
    80000f38:	00000097          	auipc	ra,0x0
    80000f3c:	87a080e7          	jalr	-1926(ra) # 800007b2 <printfinit>
    printf("\n");
    80000f40:	00007517          	auipc	a0,0x7
    80000f44:	0d050513          	addi	a0,a0,208 # 80008010 <etext+0x10>
    80000f48:	fffff097          	auipc	ra,0xfffff
    80000f4c:	662080e7          	jalr	1634(ra) # 800005aa <printf>
    printf("xv6 kernel is booting\n");
    80000f50:	00007517          	auipc	a0,0x7
    80000f54:	13050513          	addi	a0,a0,304 # 80008080 <etext+0x80>
    80000f58:	fffff097          	auipc	ra,0xfffff
    80000f5c:	652080e7          	jalr	1618(ra) # 800005aa <printf>
    printf("\n");
    80000f60:	00007517          	auipc	a0,0x7
    80000f64:	0b050513          	addi	a0,a0,176 # 80008010 <etext+0x10>
    80000f68:	fffff097          	auipc	ra,0xfffff
    80000f6c:	642080e7          	jalr	1602(ra) # 800005aa <printf>
    kinit();         // physical page allocator
    80000f70:	00000097          	auipc	ra,0x0
    80000f74:	b9c080e7          	jalr	-1124(ra) # 80000b0c <kinit>
    kvminit();       // create kernel page table
    80000f78:	00000097          	auipc	ra,0x0
    80000f7c:	326080e7          	jalr	806(ra) # 8000129e <kvminit>
    kvminithart();   // turn on paging
    80000f80:	00000097          	auipc	ra,0x0
    80000f84:	068080e7          	jalr	104(ra) # 80000fe8 <kvminithart>
    procinit();      // process table
    80000f88:	00001097          	auipc	ra,0x1
    80000f8c:	9d4080e7          	jalr	-1580(ra) # 8000195c <procinit>
    trapinit();      // trap vectors
    80000f90:	00001097          	auipc	ra,0x1
    80000f94:	732080e7          	jalr	1842(ra) # 800026c2 <trapinit>
    trapinithart();  // install kernel trap vector
    80000f98:	00001097          	auipc	ra,0x1
    80000f9c:	752080e7          	jalr	1874(ra) # 800026ea <trapinithart>
    plicinit();      // set up interrupt controller
    80000fa0:	00005097          	auipc	ra,0x5
    80000fa4:	e6a080e7          	jalr	-406(ra) # 80005e0a <plicinit>
    plicinithart();  // ask PLIC for device interrupts
    80000fa8:	00005097          	auipc	ra,0x5
    80000fac:	e7c080e7          	jalr	-388(ra) # 80005e24 <plicinithart>
    binit();         // buffer cache
    80000fb0:	00002097          	auipc	ra,0x2
    80000fb4:	f3c080e7          	jalr	-196(ra) # 80002eec <binit>
    iinit();         // inode table
    80000fb8:	00002097          	auipc	ra,0x2
    80000fbc:	5f2080e7          	jalr	1522(ra) # 800035aa <iinit>
    fileinit();      // file table
    80000fc0:	00003097          	auipc	ra,0x3
    80000fc4:	5a2080e7          	jalr	1442(ra) # 80004562 <fileinit>
    virtio_disk_init(); // emulated hard disk
    80000fc8:	00005097          	auipc	ra,0x5
    80000fcc:	f64080e7          	jalr	-156(ra) # 80005f2c <virtio_disk_init>
    userinit();      // first user process
    80000fd0:	00001097          	auipc	ra,0x1
    80000fd4:	d52080e7          	jalr	-686(ra) # 80001d22 <userinit>
    __sync_synchronize();
    80000fd8:	0ff0000f          	fence
    started = 1;
    80000fdc:	4785                	li	a5,1
    80000fde:	00008717          	auipc	a4,0x8
    80000fe2:	94f72d23          	sw	a5,-1702(a4) # 80008938 <started>
    80000fe6:	b789                	j	80000f28 <main+0x56>

0000000080000fe8 <kvminithart>:

// Switch h/w page table register to the kernel's page table,
// and enable paging.
void
kvminithart()
{
    80000fe8:	1141                	addi	sp,sp,-16
    80000fea:	e422                	sd	s0,8(sp)
    80000fec:	0800                	addi	s0,sp,16
// flush the TLB.
static inline void
sfence_vma()
{
  // the zero, zero means flush all TLB entries.
  asm volatile("sfence.vma zero, zero");
    80000fee:	12000073          	sfence.vma
  // wait for any previous writes to the page table memory to finish.
  sfence_vma();

  w_satp(MAKE_SATP(kernel_pagetable));
    80000ff2:	00008797          	auipc	a5,0x8
    80000ff6:	94e7b783          	ld	a5,-1714(a5) # 80008940 <kernel_pagetable>
    80000ffa:	83b1                	srli	a5,a5,0xc
    80000ffc:	577d                	li	a4,-1
    80000ffe:	177e                	slli	a4,a4,0x3f
    80001000:	8fd9                	or	a5,a5,a4
  asm volatile("csrw satp, %0" : : "r" (x));
    80001002:	18079073          	csrw	satp,a5
  asm volatile("sfence.vma zero, zero");
    80001006:	12000073          	sfence.vma

  // flush stale entries from the TLB.
  sfence_vma();
}
    8000100a:	6422                	ld	s0,8(sp)
    8000100c:	0141                	addi	sp,sp,16
    8000100e:	8082                	ret

0000000080001010 <walk>:
//   21..29 -- 9 bits of level-1 index.
//   12..20 -- 9 bits of level-0 index.
//    0..11 -- 12 bits of byte offset within the page.
pte_t *
walk(pagetable_t pagetable, uint64 va, int alloc)
{
    80001010:	7139                	addi	sp,sp,-64
    80001012:	fc06                	sd	ra,56(sp)
    80001014:	f822                	sd	s0,48(sp)
    80001016:	f426                	sd	s1,40(sp)
    80001018:	f04a                	sd	s2,32(sp)
    8000101a:	ec4e                	sd	s3,24(sp)
    8000101c:	e852                	sd	s4,16(sp)
    8000101e:	e456                	sd	s5,8(sp)
    80001020:	e05a                	sd	s6,0(sp)
    80001022:	0080                	addi	s0,sp,64
    80001024:	84aa                	mv	s1,a0
    80001026:	89ae                	mv	s3,a1
    80001028:	8ab2                	mv	s5,a2
  if(va >= MAXVA)
    8000102a:	57fd                	li	a5,-1
    8000102c:	83e9                	srli	a5,a5,0x1a
    8000102e:	4a79                	li	s4,30
    panic("walk");

  for(int level = 2; level > 0; level--) {
    80001030:	4b31                	li	s6,12
  if(va >= MAXVA)
    80001032:	04b7f263          	bgeu	a5,a1,80001076 <walk+0x66>
    panic("walk");
    80001036:	00007517          	auipc	a0,0x7
    8000103a:	07a50513          	addi	a0,a0,122 # 800080b0 <etext+0xb0>
    8000103e:	fffff097          	auipc	ra,0xfffff
    80001042:	522080e7          	jalr	1314(ra) # 80000560 <panic>
    pte_t *pte = &pagetable[PX(level, va)];
    if(*pte & PTE_V) {
      pagetable = (pagetable_t)PTE2PA(*pte);
    } else {
      if(!alloc || (pagetable = (pde_t*)kalloc()) == 0)
    80001046:	060a8663          	beqz	s5,800010b2 <walk+0xa2>
    8000104a:	00000097          	auipc	ra,0x0
    8000104e:	afe080e7          	jalr	-1282(ra) # 80000b48 <kalloc>
    80001052:	84aa                	mv	s1,a0
    80001054:	c529                	beqz	a0,8000109e <walk+0x8e>
        return 0;
      memset(pagetable, 0, PGSIZE);
    80001056:	6605                	lui	a2,0x1
    80001058:	4581                	li	a1,0
    8000105a:	00000097          	auipc	ra,0x0
    8000105e:	cda080e7          	jalr	-806(ra) # 80000d34 <memset>
      *pte = PA2PTE(pagetable) | PTE_V;
    80001062:	00c4d793          	srli	a5,s1,0xc
    80001066:	07aa                	slli	a5,a5,0xa
    80001068:	0017e793          	ori	a5,a5,1
    8000106c:	00f93023          	sd	a5,0(s2)
  for(int level = 2; level > 0; level--) {
    80001070:	3a5d                	addiw	s4,s4,-9 # ffffffffffffeff7 <end+0xffffffff7ffdca27>
    80001072:	036a0063          	beq	s4,s6,80001092 <walk+0x82>
    pte_t *pte = &pagetable[PX(level, va)];
    80001076:	0149d933          	srl	s2,s3,s4
    8000107a:	1ff97913          	andi	s2,s2,511
    8000107e:	090e                	slli	s2,s2,0x3
    80001080:	9926                	add	s2,s2,s1
    if(*pte & PTE_V) {
    80001082:	00093483          	ld	s1,0(s2)
    80001086:	0014f793          	andi	a5,s1,1
    8000108a:	dfd5                	beqz	a5,80001046 <walk+0x36>
      pagetable = (pagetable_t)PTE2PA(*pte);
    8000108c:	80a9                	srli	s1,s1,0xa
    8000108e:	04b2                	slli	s1,s1,0xc
    80001090:	b7c5                	j	80001070 <walk+0x60>
    }
  }
  return &pagetable[PX(0, va)];
    80001092:	00c9d513          	srli	a0,s3,0xc
    80001096:	1ff57513          	andi	a0,a0,511
    8000109a:	050e                	slli	a0,a0,0x3
    8000109c:	9526                	add	a0,a0,s1
}
    8000109e:	70e2                	ld	ra,56(sp)
    800010a0:	7442                	ld	s0,48(sp)
    800010a2:	74a2                	ld	s1,40(sp)
    800010a4:	7902                	ld	s2,32(sp)
    800010a6:	69e2                	ld	s3,24(sp)
    800010a8:	6a42                	ld	s4,16(sp)
    800010aa:	6aa2                	ld	s5,8(sp)
    800010ac:	6b02                	ld	s6,0(sp)
    800010ae:	6121                	addi	sp,sp,64
    800010b0:	8082                	ret
        return 0;
    800010b2:	4501                	li	a0,0
    800010b4:	b7ed                	j	8000109e <walk+0x8e>

00000000800010b6 <walkaddr>:
walkaddr(pagetable_t pagetable, uint64 va)
{
  pte_t *pte;
  uint64 pa;

  if(va >= MAXVA)
    800010b6:	57fd                	li	a5,-1
    800010b8:	83e9                	srli	a5,a5,0x1a
    800010ba:	00b7f463          	bgeu	a5,a1,800010c2 <walkaddr+0xc>
    return 0;
    800010be:	4501                	li	a0,0
    return 0;
  if((*pte & PTE_U) == 0)
    return 0;
  pa = PTE2PA(*pte);
  return pa;
}
    800010c0:	8082                	ret
{
    800010c2:	1141                	addi	sp,sp,-16
    800010c4:	e406                	sd	ra,8(sp)
    800010c6:	e022                	sd	s0,0(sp)
    800010c8:	0800                	addi	s0,sp,16
  pte = walk(pagetable, va, 0);
    800010ca:	4601                	li	a2,0
    800010cc:	00000097          	auipc	ra,0x0
    800010d0:	f44080e7          	jalr	-188(ra) # 80001010 <walk>
  if(pte == 0)
    800010d4:	c105                	beqz	a0,800010f4 <walkaddr+0x3e>
  if((*pte & PTE_V) == 0)
    800010d6:	611c                	ld	a5,0(a0)
  if((*pte & PTE_U) == 0)
    800010d8:	0117f693          	andi	a3,a5,17
    800010dc:	4745                	li	a4,17
    return 0;
    800010de:	4501                	li	a0,0
  if((*pte & PTE_U) == 0)
    800010e0:	00e68663          	beq	a3,a4,800010ec <walkaddr+0x36>
}
    800010e4:	60a2                	ld	ra,8(sp)
    800010e6:	6402                	ld	s0,0(sp)
    800010e8:	0141                	addi	sp,sp,16
    800010ea:	8082                	ret
  pa = PTE2PA(*pte);
    800010ec:	83a9                	srli	a5,a5,0xa
    800010ee:	00c79513          	slli	a0,a5,0xc
  return pa;
    800010f2:	bfcd                	j	800010e4 <walkaddr+0x2e>
    return 0;
    800010f4:	4501                	li	a0,0
    800010f6:	b7fd                	j	800010e4 <walkaddr+0x2e>

00000000800010f8 <mappages>:
// physical addresses starting at pa. va and size might not
// be page-aligned. Returns 0 on success, -1 if walk() couldn't
// allocate a needed page-table page.
int
mappages(pagetable_t pagetable, uint64 va, uint64 size, uint64 pa, int perm)
{
    800010f8:	715d                	addi	sp,sp,-80
    800010fa:	e486                	sd	ra,72(sp)
    800010fc:	e0a2                	sd	s0,64(sp)
    800010fe:	fc26                	sd	s1,56(sp)
    80001100:	f84a                	sd	s2,48(sp)
    80001102:	f44e                	sd	s3,40(sp)
    80001104:	f052                	sd	s4,32(sp)
    80001106:	ec56                	sd	s5,24(sp)
    80001108:	e85a                	sd	s6,16(sp)
    8000110a:	e45e                	sd	s7,8(sp)
    8000110c:	0880                	addi	s0,sp,80
  uint64 a, last;
  pte_t *pte;

  if(size == 0)
    8000110e:	c639                	beqz	a2,8000115c <mappages+0x64>
    80001110:	8aaa                	mv	s5,a0
    80001112:	8b3a                	mv	s6,a4
    panic("mappages: size");
  
  a = PGROUNDDOWN(va);
    80001114:	777d                	lui	a4,0xfffff
    80001116:	00e5f7b3          	and	a5,a1,a4
  last = PGROUNDDOWN(va + size - 1);
    8000111a:	fff58993          	addi	s3,a1,-1
    8000111e:	99b2                	add	s3,s3,a2
    80001120:	00e9f9b3          	and	s3,s3,a4
  a = PGROUNDDOWN(va);
    80001124:	893e                	mv	s2,a5
    80001126:	40f68a33          	sub	s4,a3,a5
    if(*pte & PTE_V)
      panic("mappages: remap");
    *pte = PA2PTE(pa) | perm | PTE_V;
    if(a == last)
      break;
    a += PGSIZE;
    8000112a:	6b85                	lui	s7,0x1
    8000112c:	014904b3          	add	s1,s2,s4
    if((pte = walk(pagetable, a, 1)) == 0)
    80001130:	4605                	li	a2,1
    80001132:	85ca                	mv	a1,s2
    80001134:	8556                	mv	a0,s5
    80001136:	00000097          	auipc	ra,0x0
    8000113a:	eda080e7          	jalr	-294(ra) # 80001010 <walk>
    8000113e:	cd1d                	beqz	a0,8000117c <mappages+0x84>
    if(*pte & PTE_V)
    80001140:	611c                	ld	a5,0(a0)
    80001142:	8b85                	andi	a5,a5,1
    80001144:	e785                	bnez	a5,8000116c <mappages+0x74>
    *pte = PA2PTE(pa) | perm | PTE_V;
    80001146:	80b1                	srli	s1,s1,0xc
    80001148:	04aa                	slli	s1,s1,0xa
    8000114a:	0164e4b3          	or	s1,s1,s6
    8000114e:	0014e493          	ori	s1,s1,1
    80001152:	e104                	sd	s1,0(a0)
    if(a == last)
    80001154:	05390063          	beq	s2,s3,80001194 <mappages+0x9c>
    a += PGSIZE;
    80001158:	995e                	add	s2,s2,s7
    if((pte = walk(pagetable, a, 1)) == 0)
    8000115a:	bfc9                	j	8000112c <mappages+0x34>
    panic("mappages: size");
    8000115c:	00007517          	auipc	a0,0x7
    80001160:	f5c50513          	addi	a0,a0,-164 # 800080b8 <etext+0xb8>
    80001164:	fffff097          	auipc	ra,0xfffff
    80001168:	3fc080e7          	jalr	1020(ra) # 80000560 <panic>
      panic("mappages: remap");
    8000116c:	00007517          	auipc	a0,0x7
    80001170:	f5c50513          	addi	a0,a0,-164 # 800080c8 <etext+0xc8>
    80001174:	fffff097          	auipc	ra,0xfffff
    80001178:	3ec080e7          	jalr	1004(ra) # 80000560 <panic>
      return -1;
    8000117c:	557d                	li	a0,-1
    pa += PGSIZE;
  }
  return 0;
}
    8000117e:	60a6                	ld	ra,72(sp)
    80001180:	6406                	ld	s0,64(sp)
    80001182:	74e2                	ld	s1,56(sp)
    80001184:	7942                	ld	s2,48(sp)
    80001186:	79a2                	ld	s3,40(sp)
    80001188:	7a02                	ld	s4,32(sp)
    8000118a:	6ae2                	ld	s5,24(sp)
    8000118c:	6b42                	ld	s6,16(sp)
    8000118e:	6ba2                	ld	s7,8(sp)
    80001190:	6161                	addi	sp,sp,80
    80001192:	8082                	ret
  return 0;
    80001194:	4501                	li	a0,0
    80001196:	b7e5                	j	8000117e <mappages+0x86>

0000000080001198 <kvmmap>:
{
    80001198:	1141                	addi	sp,sp,-16
    8000119a:	e406                	sd	ra,8(sp)
    8000119c:	e022                	sd	s0,0(sp)
    8000119e:	0800                	addi	s0,sp,16
    800011a0:	87b6                	mv	a5,a3
  if(mappages(kpgtbl, va, sz, pa, perm) != 0)
    800011a2:	86b2                	mv	a3,a2
    800011a4:	863e                	mv	a2,a5
    800011a6:	00000097          	auipc	ra,0x0
    800011aa:	f52080e7          	jalr	-174(ra) # 800010f8 <mappages>
    800011ae:	e509                	bnez	a0,800011b8 <kvmmap+0x20>
}
    800011b0:	60a2                	ld	ra,8(sp)
    800011b2:	6402                	ld	s0,0(sp)
    800011b4:	0141                	addi	sp,sp,16
    800011b6:	8082                	ret
    panic("kvmmap");
    800011b8:	00007517          	auipc	a0,0x7
    800011bc:	f2050513          	addi	a0,a0,-224 # 800080d8 <etext+0xd8>
    800011c0:	fffff097          	auipc	ra,0xfffff
    800011c4:	3a0080e7          	jalr	928(ra) # 80000560 <panic>

00000000800011c8 <kvmmake>:
{
    800011c8:	1101                	addi	sp,sp,-32
    800011ca:	ec06                	sd	ra,24(sp)
    800011cc:	e822                	sd	s0,16(sp)
    800011ce:	e426                	sd	s1,8(sp)
    800011d0:	e04a                	sd	s2,0(sp)
    800011d2:	1000                	addi	s0,sp,32
  kpgtbl = (pagetable_t) kalloc();
    800011d4:	00000097          	auipc	ra,0x0
    800011d8:	974080e7          	jalr	-1676(ra) # 80000b48 <kalloc>
    800011dc:	84aa                	mv	s1,a0
  memset(kpgtbl, 0, PGSIZE);
    800011de:	6605                	lui	a2,0x1
    800011e0:	4581                	li	a1,0
    800011e2:	00000097          	auipc	ra,0x0
    800011e6:	b52080e7          	jalr	-1198(ra) # 80000d34 <memset>
  kvmmap(kpgtbl, UART0, UART0, PGSIZE, PTE_R | PTE_W);
    800011ea:	4719                	li	a4,6
    800011ec:	6685                	lui	a3,0x1
    800011ee:	10000637          	lui	a2,0x10000
    800011f2:	100005b7          	lui	a1,0x10000
    800011f6:	8526                	mv	a0,s1
    800011f8:	00000097          	auipc	ra,0x0
    800011fc:	fa0080e7          	jalr	-96(ra) # 80001198 <kvmmap>
  kvmmap(kpgtbl, VIRTIO0, VIRTIO0, PGSIZE, PTE_R | PTE_W);
    80001200:	4719                	li	a4,6
    80001202:	6685                	lui	a3,0x1
    80001204:	10001637          	lui	a2,0x10001
    80001208:	100015b7          	lui	a1,0x10001
    8000120c:	8526                	mv	a0,s1
    8000120e:	00000097          	auipc	ra,0x0
    80001212:	f8a080e7          	jalr	-118(ra) # 80001198 <kvmmap>
  kvmmap(kpgtbl, PLIC, PLIC, 0x400000, PTE_R | PTE_W);
    80001216:	4719                	li	a4,6
    80001218:	004006b7          	lui	a3,0x400
    8000121c:	0c000637          	lui	a2,0xc000
    80001220:	0c0005b7          	lui	a1,0xc000
    80001224:	8526                	mv	a0,s1
    80001226:	00000097          	auipc	ra,0x0
    8000122a:	f72080e7          	jalr	-142(ra) # 80001198 <kvmmap>
  kvmmap(kpgtbl, KERNBASE, KERNBASE, (uint64)etext-KERNBASE, PTE_R | PTE_X);
    8000122e:	00007917          	auipc	s2,0x7
    80001232:	dd290913          	addi	s2,s2,-558 # 80008000 <etext>
    80001236:	4729                	li	a4,10
    80001238:	80007697          	auipc	a3,0x80007
    8000123c:	dc868693          	addi	a3,a3,-568 # 8000 <_entry-0x7fff8000>
    80001240:	4605                	li	a2,1
    80001242:	067e                	slli	a2,a2,0x1f
    80001244:	85b2                	mv	a1,a2
    80001246:	8526                	mv	a0,s1
    80001248:	00000097          	auipc	ra,0x0
    8000124c:	f50080e7          	jalr	-176(ra) # 80001198 <kvmmap>
  kvmmap(kpgtbl, (uint64)etext, (uint64)etext, PHYSTOP-(uint64)etext, PTE_R | PTE_W);
    80001250:	46c5                	li	a3,17
    80001252:	06ee                	slli	a3,a3,0x1b
    80001254:	4719                	li	a4,6
    80001256:	412686b3          	sub	a3,a3,s2
    8000125a:	864a                	mv	a2,s2
    8000125c:	85ca                	mv	a1,s2
    8000125e:	8526                	mv	a0,s1
    80001260:	00000097          	auipc	ra,0x0
    80001264:	f38080e7          	jalr	-200(ra) # 80001198 <kvmmap>
  kvmmap(kpgtbl, TRAMPOLINE, (uint64)trampoline, PGSIZE, PTE_R | PTE_X);
    80001268:	4729                	li	a4,10
    8000126a:	6685                	lui	a3,0x1
    8000126c:	00006617          	auipc	a2,0x6
    80001270:	d9460613          	addi	a2,a2,-620 # 80007000 <_trampoline>
    80001274:	040005b7          	lui	a1,0x4000
    80001278:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    8000127a:	05b2                	slli	a1,a1,0xc
    8000127c:	8526                	mv	a0,s1
    8000127e:	00000097          	auipc	ra,0x0
    80001282:	f1a080e7          	jalr	-230(ra) # 80001198 <kvmmap>
  proc_mapstacks(kpgtbl);
    80001286:	8526                	mv	a0,s1
    80001288:	00000097          	auipc	ra,0x0
    8000128c:	630080e7          	jalr	1584(ra) # 800018b8 <proc_mapstacks>
}
    80001290:	8526                	mv	a0,s1
    80001292:	60e2                	ld	ra,24(sp)
    80001294:	6442                	ld	s0,16(sp)
    80001296:	64a2                	ld	s1,8(sp)
    80001298:	6902                	ld	s2,0(sp)
    8000129a:	6105                	addi	sp,sp,32
    8000129c:	8082                	ret

000000008000129e <kvminit>:
{
    8000129e:	1141                	addi	sp,sp,-16
    800012a0:	e406                	sd	ra,8(sp)
    800012a2:	e022                	sd	s0,0(sp)
    800012a4:	0800                	addi	s0,sp,16
  kernel_pagetable = kvmmake();
    800012a6:	00000097          	auipc	ra,0x0
    800012aa:	f22080e7          	jalr	-222(ra) # 800011c8 <kvmmake>
    800012ae:	00007797          	auipc	a5,0x7
    800012b2:	68a7b923          	sd	a0,1682(a5) # 80008940 <kernel_pagetable>
}
    800012b6:	60a2                	ld	ra,8(sp)
    800012b8:	6402                	ld	s0,0(sp)
    800012ba:	0141                	addi	sp,sp,16
    800012bc:	8082                	ret

00000000800012be <uvmunmap>:
// Remove npages of mappings starting from va. va must be
// page-aligned. The mappings must exist.
// Optionally free the physical memory.
void
uvmunmap(pagetable_t pagetable, uint64 va, uint64 npages, int do_free)
{
    800012be:	715d                	addi	sp,sp,-80
    800012c0:	e486                	sd	ra,72(sp)
    800012c2:	e0a2                	sd	s0,64(sp)
    800012c4:	0880                	addi	s0,sp,80
  uint64 a;
  pte_t *pte;

  if((va % PGSIZE) != 0)
    800012c6:	03459793          	slli	a5,a1,0x34
    800012ca:	e39d                	bnez	a5,800012f0 <uvmunmap+0x32>
    800012cc:	f84a                	sd	s2,48(sp)
    800012ce:	f44e                	sd	s3,40(sp)
    800012d0:	f052                	sd	s4,32(sp)
    800012d2:	ec56                	sd	s5,24(sp)
    800012d4:	e85a                	sd	s6,16(sp)
    800012d6:	e45e                	sd	s7,8(sp)
    800012d8:	8a2a                	mv	s4,a0
    800012da:	892e                	mv	s2,a1
    800012dc:	8ab6                	mv	s5,a3
    panic("uvmunmap: not aligned");

  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    800012de:	0632                	slli	a2,a2,0xc
    800012e0:	00b609b3          	add	s3,a2,a1
    if((pte = walk(pagetable, a, 0)) == 0)
      panic("uvmunmap: walk");
    if((*pte & PTE_V) == 0)
      panic("uvmunmap: not mapped");
    if(PTE_FLAGS(*pte) == PTE_V)
    800012e4:	4b85                	li	s7,1
  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    800012e6:	6b05                	lui	s6,0x1
    800012e8:	0935fb63          	bgeu	a1,s3,8000137e <uvmunmap+0xc0>
    800012ec:	fc26                	sd	s1,56(sp)
    800012ee:	a8a9                	j	80001348 <uvmunmap+0x8a>
    800012f0:	fc26                	sd	s1,56(sp)
    800012f2:	f84a                	sd	s2,48(sp)
    800012f4:	f44e                	sd	s3,40(sp)
    800012f6:	f052                	sd	s4,32(sp)
    800012f8:	ec56                	sd	s5,24(sp)
    800012fa:	e85a                	sd	s6,16(sp)
    800012fc:	e45e                	sd	s7,8(sp)
    panic("uvmunmap: not aligned");
    800012fe:	00007517          	auipc	a0,0x7
    80001302:	de250513          	addi	a0,a0,-542 # 800080e0 <etext+0xe0>
    80001306:	fffff097          	auipc	ra,0xfffff
    8000130a:	25a080e7          	jalr	602(ra) # 80000560 <panic>
      panic("uvmunmap: walk");
    8000130e:	00007517          	auipc	a0,0x7
    80001312:	dea50513          	addi	a0,a0,-534 # 800080f8 <etext+0xf8>
    80001316:	fffff097          	auipc	ra,0xfffff
    8000131a:	24a080e7          	jalr	586(ra) # 80000560 <panic>
      panic("uvmunmap: not mapped");
    8000131e:	00007517          	auipc	a0,0x7
    80001322:	dea50513          	addi	a0,a0,-534 # 80008108 <etext+0x108>
    80001326:	fffff097          	auipc	ra,0xfffff
    8000132a:	23a080e7          	jalr	570(ra) # 80000560 <panic>
      panic("uvmunmap: not a leaf");
    8000132e:	00007517          	auipc	a0,0x7
    80001332:	df250513          	addi	a0,a0,-526 # 80008120 <etext+0x120>
    80001336:	fffff097          	auipc	ra,0xfffff
    8000133a:	22a080e7          	jalr	554(ra) # 80000560 <panic>
    if(do_free){
      uint64 pa = PTE2PA(*pte);
      kfree((void*)pa);
    }
    *pte = 0;
    8000133e:	0004b023          	sd	zero,0(s1)
  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    80001342:	995a                	add	s2,s2,s6
    80001344:	03397c63          	bgeu	s2,s3,8000137c <uvmunmap+0xbe>
    if((pte = walk(pagetable, a, 0)) == 0)
    80001348:	4601                	li	a2,0
    8000134a:	85ca                	mv	a1,s2
    8000134c:	8552                	mv	a0,s4
    8000134e:	00000097          	auipc	ra,0x0
    80001352:	cc2080e7          	jalr	-830(ra) # 80001010 <walk>
    80001356:	84aa                	mv	s1,a0
    80001358:	d95d                	beqz	a0,8000130e <uvmunmap+0x50>
    if((*pte & PTE_V) == 0)
    8000135a:	6108                	ld	a0,0(a0)
    8000135c:	00157793          	andi	a5,a0,1
    80001360:	dfdd                	beqz	a5,8000131e <uvmunmap+0x60>
    if(PTE_FLAGS(*pte) == PTE_V)
    80001362:	3ff57793          	andi	a5,a0,1023
    80001366:	fd7784e3          	beq	a5,s7,8000132e <uvmunmap+0x70>
    if(do_free){
    8000136a:	fc0a8ae3          	beqz	s5,8000133e <uvmunmap+0x80>
      uint64 pa = PTE2PA(*pte);
    8000136e:	8129                	srli	a0,a0,0xa
      kfree((void*)pa);
    80001370:	0532                	slli	a0,a0,0xc
    80001372:	fffff097          	auipc	ra,0xfffff
    80001376:	6d8080e7          	jalr	1752(ra) # 80000a4a <kfree>
    8000137a:	b7d1                	j	8000133e <uvmunmap+0x80>
    8000137c:	74e2                	ld	s1,56(sp)
    8000137e:	7942                	ld	s2,48(sp)
    80001380:	79a2                	ld	s3,40(sp)
    80001382:	7a02                	ld	s4,32(sp)
    80001384:	6ae2                	ld	s5,24(sp)
    80001386:	6b42                	ld	s6,16(sp)
    80001388:	6ba2                	ld	s7,8(sp)
  }
}
    8000138a:	60a6                	ld	ra,72(sp)
    8000138c:	6406                	ld	s0,64(sp)
    8000138e:	6161                	addi	sp,sp,80
    80001390:	8082                	ret

0000000080001392 <uvmcreate>:

// create an empty user page table.
// returns 0 if out of memory.
pagetable_t
uvmcreate()
{
    80001392:	1101                	addi	sp,sp,-32
    80001394:	ec06                	sd	ra,24(sp)
    80001396:	e822                	sd	s0,16(sp)
    80001398:	e426                	sd	s1,8(sp)
    8000139a:	1000                	addi	s0,sp,32
  pagetable_t pagetable;
  pagetable = (pagetable_t) kalloc();
    8000139c:	fffff097          	auipc	ra,0xfffff
    800013a0:	7ac080e7          	jalr	1964(ra) # 80000b48 <kalloc>
    800013a4:	84aa                	mv	s1,a0
  if(pagetable == 0)
    800013a6:	c519                	beqz	a0,800013b4 <uvmcreate+0x22>
    return 0;
  memset(pagetable, 0, PGSIZE);
    800013a8:	6605                	lui	a2,0x1
    800013aa:	4581                	li	a1,0
    800013ac:	00000097          	auipc	ra,0x0
    800013b0:	988080e7          	jalr	-1656(ra) # 80000d34 <memset>
  return pagetable;
}
    800013b4:	8526                	mv	a0,s1
    800013b6:	60e2                	ld	ra,24(sp)
    800013b8:	6442                	ld	s0,16(sp)
    800013ba:	64a2                	ld	s1,8(sp)
    800013bc:	6105                	addi	sp,sp,32
    800013be:	8082                	ret

00000000800013c0 <uvmfirst>:
// Load the user initcode into address 0 of pagetable,
// for the very first process.
// sz must be less than a page.
void
uvmfirst(pagetable_t pagetable, uchar *src, uint sz)
{
    800013c0:	7179                	addi	sp,sp,-48
    800013c2:	f406                	sd	ra,40(sp)
    800013c4:	f022                	sd	s0,32(sp)
    800013c6:	ec26                	sd	s1,24(sp)
    800013c8:	e84a                	sd	s2,16(sp)
    800013ca:	e44e                	sd	s3,8(sp)
    800013cc:	e052                	sd	s4,0(sp)
    800013ce:	1800                	addi	s0,sp,48
  char *mem;

  if(sz >= PGSIZE)
    800013d0:	6785                	lui	a5,0x1
    800013d2:	04f67863          	bgeu	a2,a5,80001422 <uvmfirst+0x62>
    800013d6:	8a2a                	mv	s4,a0
    800013d8:	89ae                	mv	s3,a1
    800013da:	84b2                	mv	s1,a2
    panic("uvmfirst: more than a page");
  mem = kalloc();
    800013dc:	fffff097          	auipc	ra,0xfffff
    800013e0:	76c080e7          	jalr	1900(ra) # 80000b48 <kalloc>
    800013e4:	892a                	mv	s2,a0
  memset(mem, 0, PGSIZE);
    800013e6:	6605                	lui	a2,0x1
    800013e8:	4581                	li	a1,0
    800013ea:	00000097          	auipc	ra,0x0
    800013ee:	94a080e7          	jalr	-1718(ra) # 80000d34 <memset>
  mappages(pagetable, 0, PGSIZE, (uint64)mem, PTE_W|PTE_R|PTE_X|PTE_U);
    800013f2:	4779                	li	a4,30
    800013f4:	86ca                	mv	a3,s2
    800013f6:	6605                	lui	a2,0x1
    800013f8:	4581                	li	a1,0
    800013fa:	8552                	mv	a0,s4
    800013fc:	00000097          	auipc	ra,0x0
    80001400:	cfc080e7          	jalr	-772(ra) # 800010f8 <mappages>
  memmove(mem, src, sz);
    80001404:	8626                	mv	a2,s1
    80001406:	85ce                	mv	a1,s3
    80001408:	854a                	mv	a0,s2
    8000140a:	00000097          	auipc	ra,0x0
    8000140e:	986080e7          	jalr	-1658(ra) # 80000d90 <memmove>
}
    80001412:	70a2                	ld	ra,40(sp)
    80001414:	7402                	ld	s0,32(sp)
    80001416:	64e2                	ld	s1,24(sp)
    80001418:	6942                	ld	s2,16(sp)
    8000141a:	69a2                	ld	s3,8(sp)
    8000141c:	6a02                	ld	s4,0(sp)
    8000141e:	6145                	addi	sp,sp,48
    80001420:	8082                	ret
    panic("uvmfirst: more than a page");
    80001422:	00007517          	auipc	a0,0x7
    80001426:	d1650513          	addi	a0,a0,-746 # 80008138 <etext+0x138>
    8000142a:	fffff097          	auipc	ra,0xfffff
    8000142e:	136080e7          	jalr	310(ra) # 80000560 <panic>

0000000080001432 <uvmdealloc>:
// newsz.  oldsz and newsz need not be page-aligned, nor does newsz
// need to be less than oldsz.  oldsz can be larger than the actual
// process size.  Returns the new process size.
uint64
uvmdealloc(pagetable_t pagetable, uint64 oldsz, uint64 newsz)
{
    80001432:	1101                	addi	sp,sp,-32
    80001434:	ec06                	sd	ra,24(sp)
    80001436:	e822                	sd	s0,16(sp)
    80001438:	e426                	sd	s1,8(sp)
    8000143a:	1000                	addi	s0,sp,32
  if(newsz >= oldsz)
    return oldsz;
    8000143c:	84ae                	mv	s1,a1
  if(newsz >= oldsz)
    8000143e:	00b67d63          	bgeu	a2,a1,80001458 <uvmdealloc+0x26>
    80001442:	84b2                	mv	s1,a2

  if(PGROUNDUP(newsz) < PGROUNDUP(oldsz)){
    80001444:	6785                	lui	a5,0x1
    80001446:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    80001448:	00f60733          	add	a4,a2,a5
    8000144c:	76fd                	lui	a3,0xfffff
    8000144e:	8f75                	and	a4,a4,a3
    80001450:	97ae                	add	a5,a5,a1
    80001452:	8ff5                	and	a5,a5,a3
    80001454:	00f76863          	bltu	a4,a5,80001464 <uvmdealloc+0x32>
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
  }

  return newsz;
}
    80001458:	8526                	mv	a0,s1
    8000145a:	60e2                	ld	ra,24(sp)
    8000145c:	6442                	ld	s0,16(sp)
    8000145e:	64a2                	ld	s1,8(sp)
    80001460:	6105                	addi	sp,sp,32
    80001462:	8082                	ret
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    80001464:	8f99                	sub	a5,a5,a4
    80001466:	83b1                	srli	a5,a5,0xc
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
    80001468:	4685                	li	a3,1
    8000146a:	0007861b          	sext.w	a2,a5
    8000146e:	85ba                	mv	a1,a4
    80001470:	00000097          	auipc	ra,0x0
    80001474:	e4e080e7          	jalr	-434(ra) # 800012be <uvmunmap>
    80001478:	b7c5                	j	80001458 <uvmdealloc+0x26>

000000008000147a <uvmalloc>:
  if(newsz < oldsz)
    8000147a:	0ab66b63          	bltu	a2,a1,80001530 <uvmalloc+0xb6>
{
    8000147e:	7139                	addi	sp,sp,-64
    80001480:	fc06                	sd	ra,56(sp)
    80001482:	f822                	sd	s0,48(sp)
    80001484:	ec4e                	sd	s3,24(sp)
    80001486:	e852                	sd	s4,16(sp)
    80001488:	e456                	sd	s5,8(sp)
    8000148a:	0080                	addi	s0,sp,64
    8000148c:	8aaa                	mv	s5,a0
    8000148e:	8a32                	mv	s4,a2
  oldsz = PGROUNDUP(oldsz);
    80001490:	6785                	lui	a5,0x1
    80001492:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    80001494:	95be                	add	a1,a1,a5
    80001496:	77fd                	lui	a5,0xfffff
    80001498:	00f5f9b3          	and	s3,a1,a5
  for(a = oldsz; a < newsz; a += PGSIZE){
    8000149c:	08c9fc63          	bgeu	s3,a2,80001534 <uvmalloc+0xba>
    800014a0:	f426                	sd	s1,40(sp)
    800014a2:	f04a                	sd	s2,32(sp)
    800014a4:	e05a                	sd	s6,0(sp)
    800014a6:	894e                	mv	s2,s3
    if(mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R|PTE_U|xperm) != 0){
    800014a8:	0126eb13          	ori	s6,a3,18
    mem = kalloc();
    800014ac:	fffff097          	auipc	ra,0xfffff
    800014b0:	69c080e7          	jalr	1692(ra) # 80000b48 <kalloc>
    800014b4:	84aa                	mv	s1,a0
    if(mem == 0){
    800014b6:	c915                	beqz	a0,800014ea <uvmalloc+0x70>
    memset(mem, 0, PGSIZE);
    800014b8:	6605                	lui	a2,0x1
    800014ba:	4581                	li	a1,0
    800014bc:	00000097          	auipc	ra,0x0
    800014c0:	878080e7          	jalr	-1928(ra) # 80000d34 <memset>
    if(mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R|PTE_U|xperm) != 0){
    800014c4:	875a                	mv	a4,s6
    800014c6:	86a6                	mv	a3,s1
    800014c8:	6605                	lui	a2,0x1
    800014ca:	85ca                	mv	a1,s2
    800014cc:	8556                	mv	a0,s5
    800014ce:	00000097          	auipc	ra,0x0
    800014d2:	c2a080e7          	jalr	-982(ra) # 800010f8 <mappages>
    800014d6:	ed05                	bnez	a0,8000150e <uvmalloc+0x94>
  for(a = oldsz; a < newsz; a += PGSIZE){
    800014d8:	6785                	lui	a5,0x1
    800014da:	993e                	add	s2,s2,a5
    800014dc:	fd4968e3          	bltu	s2,s4,800014ac <uvmalloc+0x32>
  return newsz;
    800014e0:	8552                	mv	a0,s4
    800014e2:	74a2                	ld	s1,40(sp)
    800014e4:	7902                	ld	s2,32(sp)
    800014e6:	6b02                	ld	s6,0(sp)
    800014e8:	a821                	j	80001500 <uvmalloc+0x86>
      uvmdealloc(pagetable, a, oldsz);
    800014ea:	864e                	mv	a2,s3
    800014ec:	85ca                	mv	a1,s2
    800014ee:	8556                	mv	a0,s5
    800014f0:	00000097          	auipc	ra,0x0
    800014f4:	f42080e7          	jalr	-190(ra) # 80001432 <uvmdealloc>
      return 0;
    800014f8:	4501                	li	a0,0
    800014fa:	74a2                	ld	s1,40(sp)
    800014fc:	7902                	ld	s2,32(sp)
    800014fe:	6b02                	ld	s6,0(sp)
}
    80001500:	70e2                	ld	ra,56(sp)
    80001502:	7442                	ld	s0,48(sp)
    80001504:	69e2                	ld	s3,24(sp)
    80001506:	6a42                	ld	s4,16(sp)
    80001508:	6aa2                	ld	s5,8(sp)
    8000150a:	6121                	addi	sp,sp,64
    8000150c:	8082                	ret
      kfree(mem);
    8000150e:	8526                	mv	a0,s1
    80001510:	fffff097          	auipc	ra,0xfffff
    80001514:	53a080e7          	jalr	1338(ra) # 80000a4a <kfree>
      uvmdealloc(pagetable, a, oldsz);
    80001518:	864e                	mv	a2,s3
    8000151a:	85ca                	mv	a1,s2
    8000151c:	8556                	mv	a0,s5
    8000151e:	00000097          	auipc	ra,0x0
    80001522:	f14080e7          	jalr	-236(ra) # 80001432 <uvmdealloc>
      return 0;
    80001526:	4501                	li	a0,0
    80001528:	74a2                	ld	s1,40(sp)
    8000152a:	7902                	ld	s2,32(sp)
    8000152c:	6b02                	ld	s6,0(sp)
    8000152e:	bfc9                	j	80001500 <uvmalloc+0x86>
    return oldsz;
    80001530:	852e                	mv	a0,a1
}
    80001532:	8082                	ret
  return newsz;
    80001534:	8532                	mv	a0,a2
    80001536:	b7e9                	j	80001500 <uvmalloc+0x86>

0000000080001538 <freewalk>:

// Recursively free page-table pages.
// All leaf mappings must already have been removed.
void
freewalk(pagetable_t pagetable)
{
    80001538:	7179                	addi	sp,sp,-48
    8000153a:	f406                	sd	ra,40(sp)
    8000153c:	f022                	sd	s0,32(sp)
    8000153e:	ec26                	sd	s1,24(sp)
    80001540:	e84a                	sd	s2,16(sp)
    80001542:	e44e                	sd	s3,8(sp)
    80001544:	e052                	sd	s4,0(sp)
    80001546:	1800                	addi	s0,sp,48
    80001548:	8a2a                	mv	s4,a0
  // there are 2^9 = 512 PTEs in a page table.
  for(int i = 0; i < 512; i++){
    8000154a:	84aa                	mv	s1,a0
    8000154c:	6905                	lui	s2,0x1
    8000154e:	992a                	add	s2,s2,a0
    pte_t pte = pagetable[i];
    if((pte & PTE_V) && (pte & (PTE_R|PTE_W|PTE_X)) == 0){
    80001550:	4985                	li	s3,1
    80001552:	a829                	j	8000156c <freewalk+0x34>
      // this PTE points to a lower-level page table.
      uint64 child = PTE2PA(pte);
    80001554:	83a9                	srli	a5,a5,0xa
      freewalk((pagetable_t)child);
    80001556:	00c79513          	slli	a0,a5,0xc
    8000155a:	00000097          	auipc	ra,0x0
    8000155e:	fde080e7          	jalr	-34(ra) # 80001538 <freewalk>
      pagetable[i] = 0;
    80001562:	0004b023          	sd	zero,0(s1)
  for(int i = 0; i < 512; i++){
    80001566:	04a1                	addi	s1,s1,8
    80001568:	03248163          	beq	s1,s2,8000158a <freewalk+0x52>
    pte_t pte = pagetable[i];
    8000156c:	609c                	ld	a5,0(s1)
    if((pte & PTE_V) && (pte & (PTE_R|PTE_W|PTE_X)) == 0){
    8000156e:	00f7f713          	andi	a4,a5,15
    80001572:	ff3701e3          	beq	a4,s3,80001554 <freewalk+0x1c>
    } else if(pte & PTE_V){
    80001576:	8b85                	andi	a5,a5,1
    80001578:	d7fd                	beqz	a5,80001566 <freewalk+0x2e>
      panic("freewalk: leaf");
    8000157a:	00007517          	auipc	a0,0x7
    8000157e:	bde50513          	addi	a0,a0,-1058 # 80008158 <etext+0x158>
    80001582:	fffff097          	auipc	ra,0xfffff
    80001586:	fde080e7          	jalr	-34(ra) # 80000560 <panic>
    }
  }
  kfree((void*)pagetable);
    8000158a:	8552                	mv	a0,s4
    8000158c:	fffff097          	auipc	ra,0xfffff
    80001590:	4be080e7          	jalr	1214(ra) # 80000a4a <kfree>
}
    80001594:	70a2                	ld	ra,40(sp)
    80001596:	7402                	ld	s0,32(sp)
    80001598:	64e2                	ld	s1,24(sp)
    8000159a:	6942                	ld	s2,16(sp)
    8000159c:	69a2                	ld	s3,8(sp)
    8000159e:	6a02                	ld	s4,0(sp)
    800015a0:	6145                	addi	sp,sp,48
    800015a2:	8082                	ret

00000000800015a4 <uvmfree>:

// Free user memory pages,
// then free page-table pages.
void
uvmfree(pagetable_t pagetable, uint64 sz)
{
    800015a4:	1101                	addi	sp,sp,-32
    800015a6:	ec06                	sd	ra,24(sp)
    800015a8:	e822                	sd	s0,16(sp)
    800015aa:	e426                	sd	s1,8(sp)
    800015ac:	1000                	addi	s0,sp,32
    800015ae:	84aa                	mv	s1,a0
  if(sz > 0)
    800015b0:	e999                	bnez	a1,800015c6 <uvmfree+0x22>
    uvmunmap(pagetable, 0, PGROUNDUP(sz)/PGSIZE, 1);
  freewalk(pagetable);
    800015b2:	8526                	mv	a0,s1
    800015b4:	00000097          	auipc	ra,0x0
    800015b8:	f84080e7          	jalr	-124(ra) # 80001538 <freewalk>
}
    800015bc:	60e2                	ld	ra,24(sp)
    800015be:	6442                	ld	s0,16(sp)
    800015c0:	64a2                	ld	s1,8(sp)
    800015c2:	6105                	addi	sp,sp,32
    800015c4:	8082                	ret
    uvmunmap(pagetable, 0, PGROUNDUP(sz)/PGSIZE, 1);
    800015c6:	6785                	lui	a5,0x1
    800015c8:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    800015ca:	95be                	add	a1,a1,a5
    800015cc:	4685                	li	a3,1
    800015ce:	00c5d613          	srli	a2,a1,0xc
    800015d2:	4581                	li	a1,0
    800015d4:	00000097          	auipc	ra,0x0
    800015d8:	cea080e7          	jalr	-790(ra) # 800012be <uvmunmap>
    800015dc:	bfd9                	j	800015b2 <uvmfree+0xe>

00000000800015de <uvmcopy>:
  pte_t *pte;
  uint64 pa, i;
  uint flags;
  char *mem;

  for(i = 0; i < sz; i += PGSIZE){
    800015de:	c679                	beqz	a2,800016ac <uvmcopy+0xce>
{
    800015e0:	715d                	addi	sp,sp,-80
    800015e2:	e486                	sd	ra,72(sp)
    800015e4:	e0a2                	sd	s0,64(sp)
    800015e6:	fc26                	sd	s1,56(sp)
    800015e8:	f84a                	sd	s2,48(sp)
    800015ea:	f44e                	sd	s3,40(sp)
    800015ec:	f052                	sd	s4,32(sp)
    800015ee:	ec56                	sd	s5,24(sp)
    800015f0:	e85a                	sd	s6,16(sp)
    800015f2:	e45e                	sd	s7,8(sp)
    800015f4:	0880                	addi	s0,sp,80
    800015f6:	8b2a                	mv	s6,a0
    800015f8:	8aae                	mv	s5,a1
    800015fa:	8a32                	mv	s4,a2
  for(i = 0; i < sz; i += PGSIZE){
    800015fc:	4981                	li	s3,0
    if((pte = walk(old, i, 0)) == 0)
    800015fe:	4601                	li	a2,0
    80001600:	85ce                	mv	a1,s3
    80001602:	855a                	mv	a0,s6
    80001604:	00000097          	auipc	ra,0x0
    80001608:	a0c080e7          	jalr	-1524(ra) # 80001010 <walk>
    8000160c:	c531                	beqz	a0,80001658 <uvmcopy+0x7a>
      panic("uvmcopy: pte should exist");
    if((*pte & PTE_V) == 0)
    8000160e:	6118                	ld	a4,0(a0)
    80001610:	00177793          	andi	a5,a4,1
    80001614:	cbb1                	beqz	a5,80001668 <uvmcopy+0x8a>
      panic("uvmcopy: page not present");
    pa = PTE2PA(*pte);
    80001616:	00a75593          	srli	a1,a4,0xa
    8000161a:	00c59b93          	slli	s7,a1,0xc
    flags = PTE_FLAGS(*pte);
    8000161e:	3ff77493          	andi	s1,a4,1023
    if((mem = kalloc()) == 0)
    80001622:	fffff097          	auipc	ra,0xfffff
    80001626:	526080e7          	jalr	1318(ra) # 80000b48 <kalloc>
    8000162a:	892a                	mv	s2,a0
    8000162c:	c939                	beqz	a0,80001682 <uvmcopy+0xa4>
      goto err;
    memmove(mem, (char*)pa, PGSIZE);
    8000162e:	6605                	lui	a2,0x1
    80001630:	85de                	mv	a1,s7
    80001632:	fffff097          	auipc	ra,0xfffff
    80001636:	75e080e7          	jalr	1886(ra) # 80000d90 <memmove>
    if(mappages(new, i, PGSIZE, (uint64)mem, flags) != 0){
    8000163a:	8726                	mv	a4,s1
    8000163c:	86ca                	mv	a3,s2
    8000163e:	6605                	lui	a2,0x1
    80001640:	85ce                	mv	a1,s3
    80001642:	8556                	mv	a0,s5
    80001644:	00000097          	auipc	ra,0x0
    80001648:	ab4080e7          	jalr	-1356(ra) # 800010f8 <mappages>
    8000164c:	e515                	bnez	a0,80001678 <uvmcopy+0x9a>
  for(i = 0; i < sz; i += PGSIZE){
    8000164e:	6785                	lui	a5,0x1
    80001650:	99be                	add	s3,s3,a5
    80001652:	fb49e6e3          	bltu	s3,s4,800015fe <uvmcopy+0x20>
    80001656:	a081                	j	80001696 <uvmcopy+0xb8>
      panic("uvmcopy: pte should exist");
    80001658:	00007517          	auipc	a0,0x7
    8000165c:	b1050513          	addi	a0,a0,-1264 # 80008168 <etext+0x168>
    80001660:	fffff097          	auipc	ra,0xfffff
    80001664:	f00080e7          	jalr	-256(ra) # 80000560 <panic>
      panic("uvmcopy: page not present");
    80001668:	00007517          	auipc	a0,0x7
    8000166c:	b2050513          	addi	a0,a0,-1248 # 80008188 <etext+0x188>
    80001670:	fffff097          	auipc	ra,0xfffff
    80001674:	ef0080e7          	jalr	-272(ra) # 80000560 <panic>
      kfree(mem);
    80001678:	854a                	mv	a0,s2
    8000167a:	fffff097          	auipc	ra,0xfffff
    8000167e:	3d0080e7          	jalr	976(ra) # 80000a4a <kfree>
    }
  }
  return 0;

 err:
  uvmunmap(new, 0, i / PGSIZE, 1);
    80001682:	4685                	li	a3,1
    80001684:	00c9d613          	srli	a2,s3,0xc
    80001688:	4581                	li	a1,0
    8000168a:	8556                	mv	a0,s5
    8000168c:	00000097          	auipc	ra,0x0
    80001690:	c32080e7          	jalr	-974(ra) # 800012be <uvmunmap>
  return -1;
    80001694:	557d                	li	a0,-1
}
    80001696:	60a6                	ld	ra,72(sp)
    80001698:	6406                	ld	s0,64(sp)
    8000169a:	74e2                	ld	s1,56(sp)
    8000169c:	7942                	ld	s2,48(sp)
    8000169e:	79a2                	ld	s3,40(sp)
    800016a0:	7a02                	ld	s4,32(sp)
    800016a2:	6ae2                	ld	s5,24(sp)
    800016a4:	6b42                	ld	s6,16(sp)
    800016a6:	6ba2                	ld	s7,8(sp)
    800016a8:	6161                	addi	sp,sp,80
    800016aa:	8082                	ret
  return 0;
    800016ac:	4501                	li	a0,0
}
    800016ae:	8082                	ret

00000000800016b0 <uvmclear>:

// mark a PTE invalid for user access.
// used by exec for the user stack guard page.
void
uvmclear(pagetable_t pagetable, uint64 va)
{
    800016b0:	1141                	addi	sp,sp,-16
    800016b2:	e406                	sd	ra,8(sp)
    800016b4:	e022                	sd	s0,0(sp)
    800016b6:	0800                	addi	s0,sp,16
  pte_t *pte;
  
  pte = walk(pagetable, va, 0);
    800016b8:	4601                	li	a2,0
    800016ba:	00000097          	auipc	ra,0x0
    800016be:	956080e7          	jalr	-1706(ra) # 80001010 <walk>
  if(pte == 0)
    800016c2:	c901                	beqz	a0,800016d2 <uvmclear+0x22>
    panic("uvmclear");
  *pte &= ~PTE_U;
    800016c4:	611c                	ld	a5,0(a0)
    800016c6:	9bbd                	andi	a5,a5,-17
    800016c8:	e11c                	sd	a5,0(a0)
}
    800016ca:	60a2                	ld	ra,8(sp)
    800016cc:	6402                	ld	s0,0(sp)
    800016ce:	0141                	addi	sp,sp,16
    800016d0:	8082                	ret
    panic("uvmclear");
    800016d2:	00007517          	auipc	a0,0x7
    800016d6:	ad650513          	addi	a0,a0,-1322 # 800081a8 <etext+0x1a8>
    800016da:	fffff097          	auipc	ra,0xfffff
    800016de:	e86080e7          	jalr	-378(ra) # 80000560 <panic>

00000000800016e2 <copyout>:
int
copyout(pagetable_t pagetable, uint64 dstva, char *src, uint64 len)
{
  uint64 n, va0, pa0;

  while(len > 0){
    800016e2:	c6bd                	beqz	a3,80001750 <copyout+0x6e>
{
    800016e4:	715d                	addi	sp,sp,-80
    800016e6:	e486                	sd	ra,72(sp)
    800016e8:	e0a2                	sd	s0,64(sp)
    800016ea:	fc26                	sd	s1,56(sp)
    800016ec:	f84a                	sd	s2,48(sp)
    800016ee:	f44e                	sd	s3,40(sp)
    800016f0:	f052                	sd	s4,32(sp)
    800016f2:	ec56                	sd	s5,24(sp)
    800016f4:	e85a                	sd	s6,16(sp)
    800016f6:	e45e                	sd	s7,8(sp)
    800016f8:	e062                	sd	s8,0(sp)
    800016fa:	0880                	addi	s0,sp,80
    800016fc:	8b2a                	mv	s6,a0
    800016fe:	8c2e                	mv	s8,a1
    80001700:	8a32                	mv	s4,a2
    80001702:	89b6                	mv	s3,a3
    va0 = PGROUNDDOWN(dstva);
    80001704:	7bfd                	lui	s7,0xfffff
    pa0 = walkaddr(pagetable, va0);
    if(pa0 == 0)
      return -1;
    n = PGSIZE - (dstva - va0);
    80001706:	6a85                	lui	s5,0x1
    80001708:	a015                	j	8000172c <copyout+0x4a>
    if(n > len)
      n = len;
    memmove((void *)(pa0 + (dstva - va0)), src, n);
    8000170a:	9562                	add	a0,a0,s8
    8000170c:	0004861b          	sext.w	a2,s1
    80001710:	85d2                	mv	a1,s4
    80001712:	41250533          	sub	a0,a0,s2
    80001716:	fffff097          	auipc	ra,0xfffff
    8000171a:	67a080e7          	jalr	1658(ra) # 80000d90 <memmove>

    len -= n;
    8000171e:	409989b3          	sub	s3,s3,s1
    src += n;
    80001722:	9a26                	add	s4,s4,s1
    dstva = va0 + PGSIZE;
    80001724:	01590c33          	add	s8,s2,s5
  while(len > 0){
    80001728:	02098263          	beqz	s3,8000174c <copyout+0x6a>
    va0 = PGROUNDDOWN(dstva);
    8000172c:	017c7933          	and	s2,s8,s7
    pa0 = walkaddr(pagetable, va0);
    80001730:	85ca                	mv	a1,s2
    80001732:	855a                	mv	a0,s6
    80001734:	00000097          	auipc	ra,0x0
    80001738:	982080e7          	jalr	-1662(ra) # 800010b6 <walkaddr>
    if(pa0 == 0)
    8000173c:	cd01                	beqz	a0,80001754 <copyout+0x72>
    n = PGSIZE - (dstva - va0);
    8000173e:	418904b3          	sub	s1,s2,s8
    80001742:	94d6                	add	s1,s1,s5
    if(n > len)
    80001744:	fc99f3e3          	bgeu	s3,s1,8000170a <copyout+0x28>
    80001748:	84ce                	mv	s1,s3
    8000174a:	b7c1                	j	8000170a <copyout+0x28>
  }
  return 0;
    8000174c:	4501                	li	a0,0
    8000174e:	a021                	j	80001756 <copyout+0x74>
    80001750:	4501                	li	a0,0
}
    80001752:	8082                	ret
      return -1;
    80001754:	557d                	li	a0,-1
}
    80001756:	60a6                	ld	ra,72(sp)
    80001758:	6406                	ld	s0,64(sp)
    8000175a:	74e2                	ld	s1,56(sp)
    8000175c:	7942                	ld	s2,48(sp)
    8000175e:	79a2                	ld	s3,40(sp)
    80001760:	7a02                	ld	s4,32(sp)
    80001762:	6ae2                	ld	s5,24(sp)
    80001764:	6b42                	ld	s6,16(sp)
    80001766:	6ba2                	ld	s7,8(sp)
    80001768:	6c02                	ld	s8,0(sp)
    8000176a:	6161                	addi	sp,sp,80
    8000176c:	8082                	ret

000000008000176e <copyin>:
int
copyin(pagetable_t pagetable, char *dst, uint64 srcva, uint64 len)
{
  uint64 n, va0, pa0;

  while(len > 0){
    8000176e:	caa5                	beqz	a3,800017de <copyin+0x70>
{
    80001770:	715d                	addi	sp,sp,-80
    80001772:	e486                	sd	ra,72(sp)
    80001774:	e0a2                	sd	s0,64(sp)
    80001776:	fc26                	sd	s1,56(sp)
    80001778:	f84a                	sd	s2,48(sp)
    8000177a:	f44e                	sd	s3,40(sp)
    8000177c:	f052                	sd	s4,32(sp)
    8000177e:	ec56                	sd	s5,24(sp)
    80001780:	e85a                	sd	s6,16(sp)
    80001782:	e45e                	sd	s7,8(sp)
    80001784:	e062                	sd	s8,0(sp)
    80001786:	0880                	addi	s0,sp,80
    80001788:	8b2a                	mv	s6,a0
    8000178a:	8a2e                	mv	s4,a1
    8000178c:	8c32                	mv	s8,a2
    8000178e:	89b6                	mv	s3,a3
    va0 = PGROUNDDOWN(srcva);
    80001790:	7bfd                	lui	s7,0xfffff
    pa0 = walkaddr(pagetable, va0);
    if(pa0 == 0)
      return -1;
    n = PGSIZE - (srcva - va0);
    80001792:	6a85                	lui	s5,0x1
    80001794:	a01d                	j	800017ba <copyin+0x4c>
    if(n > len)
      n = len;
    memmove(dst, (void *)(pa0 + (srcva - va0)), n);
    80001796:	018505b3          	add	a1,a0,s8
    8000179a:	0004861b          	sext.w	a2,s1
    8000179e:	412585b3          	sub	a1,a1,s2
    800017a2:	8552                	mv	a0,s4
    800017a4:	fffff097          	auipc	ra,0xfffff
    800017a8:	5ec080e7          	jalr	1516(ra) # 80000d90 <memmove>

    len -= n;
    800017ac:	409989b3          	sub	s3,s3,s1
    dst += n;
    800017b0:	9a26                	add	s4,s4,s1
    srcva = va0 + PGSIZE;
    800017b2:	01590c33          	add	s8,s2,s5
  while(len > 0){
    800017b6:	02098263          	beqz	s3,800017da <copyin+0x6c>
    va0 = PGROUNDDOWN(srcva);
    800017ba:	017c7933          	and	s2,s8,s7
    pa0 = walkaddr(pagetable, va0);
    800017be:	85ca                	mv	a1,s2
    800017c0:	855a                	mv	a0,s6
    800017c2:	00000097          	auipc	ra,0x0
    800017c6:	8f4080e7          	jalr	-1804(ra) # 800010b6 <walkaddr>
    if(pa0 == 0)
    800017ca:	cd01                	beqz	a0,800017e2 <copyin+0x74>
    n = PGSIZE - (srcva - va0);
    800017cc:	418904b3          	sub	s1,s2,s8
    800017d0:	94d6                	add	s1,s1,s5
    if(n > len)
    800017d2:	fc99f2e3          	bgeu	s3,s1,80001796 <copyin+0x28>
    800017d6:	84ce                	mv	s1,s3
    800017d8:	bf7d                	j	80001796 <copyin+0x28>
  }
  return 0;
    800017da:	4501                	li	a0,0
    800017dc:	a021                	j	800017e4 <copyin+0x76>
    800017de:	4501                	li	a0,0
}
    800017e0:	8082                	ret
      return -1;
    800017e2:	557d                	li	a0,-1
}
    800017e4:	60a6                	ld	ra,72(sp)
    800017e6:	6406                	ld	s0,64(sp)
    800017e8:	74e2                	ld	s1,56(sp)
    800017ea:	7942                	ld	s2,48(sp)
    800017ec:	79a2                	ld	s3,40(sp)
    800017ee:	7a02                	ld	s4,32(sp)
    800017f0:	6ae2                	ld	s5,24(sp)
    800017f2:	6b42                	ld	s6,16(sp)
    800017f4:	6ba2                	ld	s7,8(sp)
    800017f6:	6c02                	ld	s8,0(sp)
    800017f8:	6161                	addi	sp,sp,80
    800017fa:	8082                	ret

00000000800017fc <copyinstr>:
copyinstr(pagetable_t pagetable, char *dst, uint64 srcva, uint64 max)
{
  uint64 n, va0, pa0;
  int got_null = 0;

  while(got_null == 0 && max > 0){
    800017fc:	cacd                	beqz	a3,800018ae <copyinstr+0xb2>
{
    800017fe:	715d                	addi	sp,sp,-80
    80001800:	e486                	sd	ra,72(sp)
    80001802:	e0a2                	sd	s0,64(sp)
    80001804:	fc26                	sd	s1,56(sp)
    80001806:	f84a                	sd	s2,48(sp)
    80001808:	f44e                	sd	s3,40(sp)
    8000180a:	f052                	sd	s4,32(sp)
    8000180c:	ec56                	sd	s5,24(sp)
    8000180e:	e85a                	sd	s6,16(sp)
    80001810:	e45e                	sd	s7,8(sp)
    80001812:	0880                	addi	s0,sp,80
    80001814:	8a2a                	mv	s4,a0
    80001816:	8b2e                	mv	s6,a1
    80001818:	8bb2                	mv	s7,a2
    8000181a:	8936                	mv	s2,a3
    va0 = PGROUNDDOWN(srcva);
    8000181c:	7afd                	lui	s5,0xfffff
    pa0 = walkaddr(pagetable, va0);
    if(pa0 == 0)
      return -1;
    n = PGSIZE - (srcva - va0);
    8000181e:	6985                	lui	s3,0x1
    80001820:	a825                	j	80001858 <copyinstr+0x5c>
      n = max;

    char *p = (char *) (pa0 + (srcva - va0));
    while(n > 0){
      if(*p == '\0'){
        *dst = '\0';
    80001822:	00078023          	sb	zero,0(a5) # 1000 <_entry-0x7ffff000>
    80001826:	4785                	li	a5,1
      dst++;
    }

    srcva = va0 + PGSIZE;
  }
  if(got_null){
    80001828:	37fd                	addiw	a5,a5,-1
    8000182a:	0007851b          	sext.w	a0,a5
    return 0;
  } else {
    return -1;
  }
}
    8000182e:	60a6                	ld	ra,72(sp)
    80001830:	6406                	ld	s0,64(sp)
    80001832:	74e2                	ld	s1,56(sp)
    80001834:	7942                	ld	s2,48(sp)
    80001836:	79a2                	ld	s3,40(sp)
    80001838:	7a02                	ld	s4,32(sp)
    8000183a:	6ae2                	ld	s5,24(sp)
    8000183c:	6b42                	ld	s6,16(sp)
    8000183e:	6ba2                	ld	s7,8(sp)
    80001840:	6161                	addi	sp,sp,80
    80001842:	8082                	ret
    80001844:	fff90713          	addi	a4,s2,-1 # fff <_entry-0x7ffff001>
    80001848:	9742                	add	a4,a4,a6
      --max;
    8000184a:	40b70933          	sub	s2,a4,a1
    srcva = va0 + PGSIZE;
    8000184e:	01348bb3          	add	s7,s1,s3
  while(got_null == 0 && max > 0){
    80001852:	04e58663          	beq	a1,a4,8000189e <copyinstr+0xa2>
{
    80001856:	8b3e                	mv	s6,a5
    va0 = PGROUNDDOWN(srcva);
    80001858:	015bf4b3          	and	s1,s7,s5
    pa0 = walkaddr(pagetable, va0);
    8000185c:	85a6                	mv	a1,s1
    8000185e:	8552                	mv	a0,s4
    80001860:	00000097          	auipc	ra,0x0
    80001864:	856080e7          	jalr	-1962(ra) # 800010b6 <walkaddr>
    if(pa0 == 0)
    80001868:	cd0d                	beqz	a0,800018a2 <copyinstr+0xa6>
    n = PGSIZE - (srcva - va0);
    8000186a:	417486b3          	sub	a3,s1,s7
    8000186e:	96ce                	add	a3,a3,s3
    if(n > max)
    80001870:	00d97363          	bgeu	s2,a3,80001876 <copyinstr+0x7a>
    80001874:	86ca                	mv	a3,s2
    char *p = (char *) (pa0 + (srcva - va0));
    80001876:	955e                	add	a0,a0,s7
    80001878:	8d05                	sub	a0,a0,s1
    while(n > 0){
    8000187a:	c695                	beqz	a3,800018a6 <copyinstr+0xaa>
    8000187c:	87da                	mv	a5,s6
    8000187e:	885a                	mv	a6,s6
      if(*p == '\0'){
    80001880:	41650633          	sub	a2,a0,s6
    while(n > 0){
    80001884:	96da                	add	a3,a3,s6
    80001886:	85be                	mv	a1,a5
      if(*p == '\0'){
    80001888:	00f60733          	add	a4,a2,a5
    8000188c:	00074703          	lbu	a4,0(a4) # fffffffffffff000 <end+0xffffffff7ffdca30>
    80001890:	db49                	beqz	a4,80001822 <copyinstr+0x26>
        *dst = *p;
    80001892:	00e78023          	sb	a4,0(a5)
      dst++;
    80001896:	0785                	addi	a5,a5,1
    while(n > 0){
    80001898:	fed797e3          	bne	a5,a3,80001886 <copyinstr+0x8a>
    8000189c:	b765                	j	80001844 <copyinstr+0x48>
    8000189e:	4781                	li	a5,0
    800018a0:	b761                	j	80001828 <copyinstr+0x2c>
      return -1;
    800018a2:	557d                	li	a0,-1
    800018a4:	b769                	j	8000182e <copyinstr+0x32>
    srcva = va0 + PGSIZE;
    800018a6:	6b85                	lui	s7,0x1
    800018a8:	9ba6                	add	s7,s7,s1
    800018aa:	87da                	mv	a5,s6
    800018ac:	b76d                	j	80001856 <copyinstr+0x5a>
  int got_null = 0;
    800018ae:	4781                	li	a5,0
  if(got_null){
    800018b0:	37fd                	addiw	a5,a5,-1
    800018b2:	0007851b          	sext.w	a0,a5
}
    800018b6:	8082                	ret

00000000800018b8 <proc_mapstacks>:
// Allocate a page for each process's kernel stack.
// Map it high in memory, followed by an invalid
// guard page.
void
proc_mapstacks(pagetable_t kpgtbl)
{
    800018b8:	7139                	addi	sp,sp,-64
    800018ba:	fc06                	sd	ra,56(sp)
    800018bc:	f822                	sd	s0,48(sp)
    800018be:	f426                	sd	s1,40(sp)
    800018c0:	f04a                	sd	s2,32(sp)
    800018c2:	ec4e                	sd	s3,24(sp)
    800018c4:	e852                	sd	s4,16(sp)
    800018c6:	e456                	sd	s5,8(sp)
    800018c8:	e05a                	sd	s6,0(sp)
    800018ca:	0080                	addi	s0,sp,64
    800018cc:	8a2a                	mv	s4,a0
  struct proc *p;
  
  for(p = proc; p < &proc[NPROC]; p++) {
    800018ce:	0000f497          	auipc	s1,0xf
    800018d2:	72248493          	addi	s1,s1,1826 # 80010ff0 <proc>
    char *pa = kalloc();
    if(pa == 0)
      panic("kalloc");
    uint64 va = KSTACK((int) (p - proc));
    800018d6:	8b26                	mv	s6,s1
    800018d8:	04fa5937          	lui	s2,0x4fa5
    800018dc:	fa590913          	addi	s2,s2,-91 # 4fa4fa5 <_entry-0x7b05b05b>
    800018e0:	0932                	slli	s2,s2,0xc
    800018e2:	fa590913          	addi	s2,s2,-91
    800018e6:	0932                	slli	s2,s2,0xc
    800018e8:	fa590913          	addi	s2,s2,-91
    800018ec:	0932                	slli	s2,s2,0xc
    800018ee:	fa590913          	addi	s2,s2,-91
    800018f2:	040009b7          	lui	s3,0x4000
    800018f6:	19fd                	addi	s3,s3,-1 # 3ffffff <_entry-0x7c000001>
    800018f8:	09b2                	slli	s3,s3,0xc
  for(p = proc; p < &proc[NPROC]; p++) {
    800018fa:	00015a97          	auipc	s5,0x15
    800018fe:	0f6a8a93          	addi	s5,s5,246 # 800169f0 <tickslock>
    char *pa = kalloc();
    80001902:	fffff097          	auipc	ra,0xfffff
    80001906:	246080e7          	jalr	582(ra) # 80000b48 <kalloc>
    8000190a:	862a                	mv	a2,a0
    if(pa == 0)
    8000190c:	c121                	beqz	a0,8000194c <proc_mapstacks+0x94>
    uint64 va = KSTACK((int) (p - proc));
    8000190e:	416485b3          	sub	a1,s1,s6
    80001912:	858d                	srai	a1,a1,0x3
    80001914:	032585b3          	mul	a1,a1,s2
    80001918:	2585                	addiw	a1,a1,1
    8000191a:	00d5959b          	slliw	a1,a1,0xd
    kvmmap(kpgtbl, va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    8000191e:	4719                	li	a4,6
    80001920:	6685                	lui	a3,0x1
    80001922:	40b985b3          	sub	a1,s3,a1
    80001926:	8552                	mv	a0,s4
    80001928:	00000097          	auipc	ra,0x0
    8000192c:	870080e7          	jalr	-1936(ra) # 80001198 <kvmmap>
  for(p = proc; p < &proc[NPROC]; p++) {
    80001930:	16848493          	addi	s1,s1,360
    80001934:	fd5497e3          	bne	s1,s5,80001902 <proc_mapstacks+0x4a>
  }
}
    80001938:	70e2                	ld	ra,56(sp)
    8000193a:	7442                	ld	s0,48(sp)
    8000193c:	74a2                	ld	s1,40(sp)
    8000193e:	7902                	ld	s2,32(sp)
    80001940:	69e2                	ld	s3,24(sp)
    80001942:	6a42                	ld	s4,16(sp)
    80001944:	6aa2                	ld	s5,8(sp)
    80001946:	6b02                	ld	s6,0(sp)
    80001948:	6121                	addi	sp,sp,64
    8000194a:	8082                	ret
      panic("kalloc");
    8000194c:	00007517          	auipc	a0,0x7
    80001950:	86c50513          	addi	a0,a0,-1940 # 800081b8 <etext+0x1b8>
    80001954:	fffff097          	auipc	ra,0xfffff
    80001958:	c0c080e7          	jalr	-1012(ra) # 80000560 <panic>

000000008000195c <procinit>:

// initialize the proc table.
void
procinit(void)
{
    8000195c:	7139                	addi	sp,sp,-64
    8000195e:	fc06                	sd	ra,56(sp)
    80001960:	f822                	sd	s0,48(sp)
    80001962:	f426                	sd	s1,40(sp)
    80001964:	f04a                	sd	s2,32(sp)
    80001966:	ec4e                	sd	s3,24(sp)
    80001968:	e852                	sd	s4,16(sp)
    8000196a:	e456                	sd	s5,8(sp)
    8000196c:	e05a                	sd	s6,0(sp)
    8000196e:	0080                	addi	s0,sp,64
  struct proc *p;
  
  initlock(&pid_lock, "nextpid");
    80001970:	00007597          	auipc	a1,0x7
    80001974:	85058593          	addi	a1,a1,-1968 # 800081c0 <etext+0x1c0>
    80001978:	0000f517          	auipc	a0,0xf
    8000197c:	24850513          	addi	a0,a0,584 # 80010bc0 <pid_lock>
    80001980:	fffff097          	auipc	ra,0xfffff
    80001984:	228080e7          	jalr	552(ra) # 80000ba8 <initlock>
  initlock(&wait_lock, "wait_lock");
    80001988:	00007597          	auipc	a1,0x7
    8000198c:	84058593          	addi	a1,a1,-1984 # 800081c8 <etext+0x1c8>
    80001990:	0000f517          	auipc	a0,0xf
    80001994:	24850513          	addi	a0,a0,584 # 80010bd8 <wait_lock>
    80001998:	fffff097          	auipc	ra,0xfffff
    8000199c:	210080e7          	jalr	528(ra) # 80000ba8 <initlock>
  for(p = proc; p < &proc[NPROC]; p++) {
    800019a0:	0000f497          	auipc	s1,0xf
    800019a4:	65048493          	addi	s1,s1,1616 # 80010ff0 <proc>
      initlock(&p->lock, "proc");
    800019a8:	00007b17          	auipc	s6,0x7
    800019ac:	830b0b13          	addi	s6,s6,-2000 # 800081d8 <etext+0x1d8>
      p->state = UNUSED;
      p->kstack = KSTACK((int) (p - proc));
    800019b0:	8aa6                	mv	s5,s1
    800019b2:	04fa5937          	lui	s2,0x4fa5
    800019b6:	fa590913          	addi	s2,s2,-91 # 4fa4fa5 <_entry-0x7b05b05b>
    800019ba:	0932                	slli	s2,s2,0xc
    800019bc:	fa590913          	addi	s2,s2,-91
    800019c0:	0932                	slli	s2,s2,0xc
    800019c2:	fa590913          	addi	s2,s2,-91
    800019c6:	0932                	slli	s2,s2,0xc
    800019c8:	fa590913          	addi	s2,s2,-91
    800019cc:	040009b7          	lui	s3,0x4000
    800019d0:	19fd                	addi	s3,s3,-1 # 3ffffff <_entry-0x7c000001>
    800019d2:	09b2                	slli	s3,s3,0xc
  for(p = proc; p < &proc[NPROC]; p++) {
    800019d4:	00015a17          	auipc	s4,0x15
    800019d8:	01ca0a13          	addi	s4,s4,28 # 800169f0 <tickslock>
      initlock(&p->lock, "proc");
    800019dc:	85da                	mv	a1,s6
    800019de:	8526                	mv	a0,s1
    800019e0:	fffff097          	auipc	ra,0xfffff
    800019e4:	1c8080e7          	jalr	456(ra) # 80000ba8 <initlock>
      p->state = UNUSED;
    800019e8:	0004ac23          	sw	zero,24(s1)
      p->kstack = KSTACK((int) (p - proc));
    800019ec:	415487b3          	sub	a5,s1,s5
    800019f0:	878d                	srai	a5,a5,0x3
    800019f2:	032787b3          	mul	a5,a5,s2
    800019f6:	2785                	addiw	a5,a5,1
    800019f8:	00d7979b          	slliw	a5,a5,0xd
    800019fc:	40f987b3          	sub	a5,s3,a5
    80001a00:	e0bc                	sd	a5,64(s1)
  for(p = proc; p < &proc[NPROC]; p++) {
    80001a02:	16848493          	addi	s1,s1,360
    80001a06:	fd449be3          	bne	s1,s4,800019dc <procinit+0x80>
  }
}
    80001a0a:	70e2                	ld	ra,56(sp)
    80001a0c:	7442                	ld	s0,48(sp)
    80001a0e:	74a2                	ld	s1,40(sp)
    80001a10:	7902                	ld	s2,32(sp)
    80001a12:	69e2                	ld	s3,24(sp)
    80001a14:	6a42                	ld	s4,16(sp)
    80001a16:	6aa2                	ld	s5,8(sp)
    80001a18:	6b02                	ld	s6,0(sp)
    80001a1a:	6121                	addi	sp,sp,64
    80001a1c:	8082                	ret

0000000080001a1e <cpuid>:
// Must be called with interrupts disabled,
// to prevent race with process being moved
// to a different CPU.
int
cpuid()
{
    80001a1e:	1141                	addi	sp,sp,-16
    80001a20:	e422                	sd	s0,8(sp)
    80001a22:	0800                	addi	s0,sp,16
  asm volatile("mv %0, tp" : "=r" (x) );
    80001a24:	8512                	mv	a0,tp
  int id = r_tp();
  return id;
}
    80001a26:	2501                	sext.w	a0,a0
    80001a28:	6422                	ld	s0,8(sp)
    80001a2a:	0141                	addi	sp,sp,16
    80001a2c:	8082                	ret

0000000080001a2e <mycpu>:

// Return this CPU's cpu struct.
// Interrupts must be disabled.
struct cpu*
mycpu(void)
{
    80001a2e:	1141                	addi	sp,sp,-16
    80001a30:	e422                	sd	s0,8(sp)
    80001a32:	0800                	addi	s0,sp,16
    80001a34:	8792                	mv	a5,tp
  int id = cpuid();
  struct cpu *c = &cpus[id];
    80001a36:	2781                	sext.w	a5,a5
    80001a38:	079e                	slli	a5,a5,0x7
  return c;
}
    80001a3a:	0000f517          	auipc	a0,0xf
    80001a3e:	1b650513          	addi	a0,a0,438 # 80010bf0 <cpus>
    80001a42:	953e                	add	a0,a0,a5
    80001a44:	6422                	ld	s0,8(sp)
    80001a46:	0141                	addi	sp,sp,16
    80001a48:	8082                	ret

0000000080001a4a <myproc>:

// Return the current struct proc *, or zero if none.
struct proc*
myproc(void)
{
    80001a4a:	1101                	addi	sp,sp,-32
    80001a4c:	ec06                	sd	ra,24(sp)
    80001a4e:	e822                	sd	s0,16(sp)
    80001a50:	e426                	sd	s1,8(sp)
    80001a52:	1000                	addi	s0,sp,32
  push_off();
    80001a54:	fffff097          	auipc	ra,0xfffff
    80001a58:	198080e7          	jalr	408(ra) # 80000bec <push_off>
    80001a5c:	8792                	mv	a5,tp
  struct cpu *c = mycpu();
  struct proc *p = c->proc;
    80001a5e:	2781                	sext.w	a5,a5
    80001a60:	079e                	slli	a5,a5,0x7
    80001a62:	0000f717          	auipc	a4,0xf
    80001a66:	15e70713          	addi	a4,a4,350 # 80010bc0 <pid_lock>
    80001a6a:	97ba                	add	a5,a5,a4
    80001a6c:	7b84                	ld	s1,48(a5)
  pop_off();
    80001a6e:	fffff097          	auipc	ra,0xfffff
    80001a72:	21e080e7          	jalr	542(ra) # 80000c8c <pop_off>
  return p;
}
    80001a76:	8526                	mv	a0,s1
    80001a78:	60e2                	ld	ra,24(sp)
    80001a7a:	6442                	ld	s0,16(sp)
    80001a7c:	64a2                	ld	s1,8(sp)
    80001a7e:	6105                	addi	sp,sp,32
    80001a80:	8082                	ret

0000000080001a82 <forkret>:

// A fork child's very first scheduling by scheduler()
// will swtch to forkret.
void
forkret(void)
{
    80001a82:	1141                	addi	sp,sp,-16
    80001a84:	e406                	sd	ra,8(sp)
    80001a86:	e022                	sd	s0,0(sp)
    80001a88:	0800                	addi	s0,sp,16
  static int first = 1;

  // Still holding p->lock from scheduler.
  release(&myproc()->lock);
    80001a8a:	00000097          	auipc	ra,0x0
    80001a8e:	fc0080e7          	jalr	-64(ra) # 80001a4a <myproc>
    80001a92:	fffff097          	auipc	ra,0xfffff
    80001a96:	25a080e7          	jalr	602(ra) # 80000cec <release>

  if (first) {
    80001a9a:	00007797          	auipc	a5,0x7
    80001a9e:	e367a783          	lw	a5,-458(a5) # 800088d0 <first.1>
    80001aa2:	eb89                	bnez	a5,80001ab4 <forkret+0x32>
    // be run from main().
    first = 0;
    fsinit(ROOTDEV);
  }

  usertrapret();
    80001aa4:	00001097          	auipc	ra,0x1
    80001aa8:	c5e080e7          	jalr	-930(ra) # 80002702 <usertrapret>
}
    80001aac:	60a2                	ld	ra,8(sp)
    80001aae:	6402                	ld	s0,0(sp)
    80001ab0:	0141                	addi	sp,sp,16
    80001ab2:	8082                	ret
    first = 0;
    80001ab4:	00007797          	auipc	a5,0x7
    80001ab8:	e007ae23          	sw	zero,-484(a5) # 800088d0 <first.1>
    fsinit(ROOTDEV);
    80001abc:	4505                	li	a0,1
    80001abe:	00002097          	auipc	ra,0x2
    80001ac2:	a6c080e7          	jalr	-1428(ra) # 8000352a <fsinit>
    80001ac6:	bff9                	j	80001aa4 <forkret+0x22>

0000000080001ac8 <allocpid>:
{
    80001ac8:	1101                	addi	sp,sp,-32
    80001aca:	ec06                	sd	ra,24(sp)
    80001acc:	e822                	sd	s0,16(sp)
    80001ace:	e426                	sd	s1,8(sp)
    80001ad0:	e04a                	sd	s2,0(sp)
    80001ad2:	1000                	addi	s0,sp,32
  acquire(&pid_lock);
    80001ad4:	0000f917          	auipc	s2,0xf
    80001ad8:	0ec90913          	addi	s2,s2,236 # 80010bc0 <pid_lock>
    80001adc:	854a                	mv	a0,s2
    80001ade:	fffff097          	auipc	ra,0xfffff
    80001ae2:	15a080e7          	jalr	346(ra) # 80000c38 <acquire>
  pid = nextpid;
    80001ae6:	00007797          	auipc	a5,0x7
    80001aea:	dee78793          	addi	a5,a5,-530 # 800088d4 <nextpid>
    80001aee:	4384                	lw	s1,0(a5)
  nextpid = nextpid + 1;
    80001af0:	0014871b          	addiw	a4,s1,1
    80001af4:	c398                	sw	a4,0(a5)
  release(&pid_lock);
    80001af6:	854a                	mv	a0,s2
    80001af8:	fffff097          	auipc	ra,0xfffff
    80001afc:	1f4080e7          	jalr	500(ra) # 80000cec <release>
}
    80001b00:	8526                	mv	a0,s1
    80001b02:	60e2                	ld	ra,24(sp)
    80001b04:	6442                	ld	s0,16(sp)
    80001b06:	64a2                	ld	s1,8(sp)
    80001b08:	6902                	ld	s2,0(sp)
    80001b0a:	6105                	addi	sp,sp,32
    80001b0c:	8082                	ret

0000000080001b0e <proc_pagetable>:
{
    80001b0e:	1101                	addi	sp,sp,-32
    80001b10:	ec06                	sd	ra,24(sp)
    80001b12:	e822                	sd	s0,16(sp)
    80001b14:	e426                	sd	s1,8(sp)
    80001b16:	e04a                	sd	s2,0(sp)
    80001b18:	1000                	addi	s0,sp,32
    80001b1a:	892a                	mv	s2,a0
  pagetable = uvmcreate();
    80001b1c:	00000097          	auipc	ra,0x0
    80001b20:	876080e7          	jalr	-1930(ra) # 80001392 <uvmcreate>
    80001b24:	84aa                	mv	s1,a0
  if(pagetable == 0)
    80001b26:	c121                	beqz	a0,80001b66 <proc_pagetable+0x58>
  if(mappages(pagetable, TRAMPOLINE, PGSIZE,
    80001b28:	4729                	li	a4,10
    80001b2a:	00005697          	auipc	a3,0x5
    80001b2e:	4d668693          	addi	a3,a3,1238 # 80007000 <_trampoline>
    80001b32:	6605                	lui	a2,0x1
    80001b34:	040005b7          	lui	a1,0x4000
    80001b38:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001b3a:	05b2                	slli	a1,a1,0xc
    80001b3c:	fffff097          	auipc	ra,0xfffff
    80001b40:	5bc080e7          	jalr	1468(ra) # 800010f8 <mappages>
    80001b44:	02054863          	bltz	a0,80001b74 <proc_pagetable+0x66>
  if(mappages(pagetable, TRAPFRAME, PGSIZE,
    80001b48:	4719                	li	a4,6
    80001b4a:	05893683          	ld	a3,88(s2)
    80001b4e:	6605                	lui	a2,0x1
    80001b50:	020005b7          	lui	a1,0x2000
    80001b54:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001b56:	05b6                	slli	a1,a1,0xd
    80001b58:	8526                	mv	a0,s1
    80001b5a:	fffff097          	auipc	ra,0xfffff
    80001b5e:	59e080e7          	jalr	1438(ra) # 800010f8 <mappages>
    80001b62:	02054163          	bltz	a0,80001b84 <proc_pagetable+0x76>
}
    80001b66:	8526                	mv	a0,s1
    80001b68:	60e2                	ld	ra,24(sp)
    80001b6a:	6442                	ld	s0,16(sp)
    80001b6c:	64a2                	ld	s1,8(sp)
    80001b6e:	6902                	ld	s2,0(sp)
    80001b70:	6105                	addi	sp,sp,32
    80001b72:	8082                	ret
    uvmfree(pagetable, 0);
    80001b74:	4581                	li	a1,0
    80001b76:	8526                	mv	a0,s1
    80001b78:	00000097          	auipc	ra,0x0
    80001b7c:	a2c080e7          	jalr	-1492(ra) # 800015a4 <uvmfree>
    return 0;
    80001b80:	4481                	li	s1,0
    80001b82:	b7d5                	j	80001b66 <proc_pagetable+0x58>
    uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001b84:	4681                	li	a3,0
    80001b86:	4605                	li	a2,1
    80001b88:	040005b7          	lui	a1,0x4000
    80001b8c:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001b8e:	05b2                	slli	a1,a1,0xc
    80001b90:	8526                	mv	a0,s1
    80001b92:	fffff097          	auipc	ra,0xfffff
    80001b96:	72c080e7          	jalr	1836(ra) # 800012be <uvmunmap>
    uvmfree(pagetable, 0);
    80001b9a:	4581                	li	a1,0
    80001b9c:	8526                	mv	a0,s1
    80001b9e:	00000097          	auipc	ra,0x0
    80001ba2:	a06080e7          	jalr	-1530(ra) # 800015a4 <uvmfree>
    return 0;
    80001ba6:	4481                	li	s1,0
    80001ba8:	bf7d                	j	80001b66 <proc_pagetable+0x58>

0000000080001baa <proc_freepagetable>:
{
    80001baa:	1101                	addi	sp,sp,-32
    80001bac:	ec06                	sd	ra,24(sp)
    80001bae:	e822                	sd	s0,16(sp)
    80001bb0:	e426                	sd	s1,8(sp)
    80001bb2:	e04a                	sd	s2,0(sp)
    80001bb4:	1000                	addi	s0,sp,32
    80001bb6:	84aa                	mv	s1,a0
    80001bb8:	892e                	mv	s2,a1
  uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001bba:	4681                	li	a3,0
    80001bbc:	4605                	li	a2,1
    80001bbe:	040005b7          	lui	a1,0x4000
    80001bc2:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001bc4:	05b2                	slli	a1,a1,0xc
    80001bc6:	fffff097          	auipc	ra,0xfffff
    80001bca:	6f8080e7          	jalr	1784(ra) # 800012be <uvmunmap>
  uvmunmap(pagetable, TRAPFRAME, 1, 0);
    80001bce:	4681                	li	a3,0
    80001bd0:	4605                	li	a2,1
    80001bd2:	020005b7          	lui	a1,0x2000
    80001bd6:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001bd8:	05b6                	slli	a1,a1,0xd
    80001bda:	8526                	mv	a0,s1
    80001bdc:	fffff097          	auipc	ra,0xfffff
    80001be0:	6e2080e7          	jalr	1762(ra) # 800012be <uvmunmap>
  uvmfree(pagetable, sz);
    80001be4:	85ca                	mv	a1,s2
    80001be6:	8526                	mv	a0,s1
    80001be8:	00000097          	auipc	ra,0x0
    80001bec:	9bc080e7          	jalr	-1604(ra) # 800015a4 <uvmfree>
}
    80001bf0:	60e2                	ld	ra,24(sp)
    80001bf2:	6442                	ld	s0,16(sp)
    80001bf4:	64a2                	ld	s1,8(sp)
    80001bf6:	6902                	ld	s2,0(sp)
    80001bf8:	6105                	addi	sp,sp,32
    80001bfa:	8082                	ret

0000000080001bfc <freeproc>:
{
    80001bfc:	1101                	addi	sp,sp,-32
    80001bfe:	ec06                	sd	ra,24(sp)
    80001c00:	e822                	sd	s0,16(sp)
    80001c02:	e426                	sd	s1,8(sp)
    80001c04:	1000                	addi	s0,sp,32
    80001c06:	84aa                	mv	s1,a0
  if(p->trapframe)
    80001c08:	6d28                	ld	a0,88(a0)
    80001c0a:	c509                	beqz	a0,80001c14 <freeproc+0x18>
    kfree((void*)p->trapframe);
    80001c0c:	fffff097          	auipc	ra,0xfffff
    80001c10:	e3e080e7          	jalr	-450(ra) # 80000a4a <kfree>
  p->trapframe = 0;
    80001c14:	0404bc23          	sd	zero,88(s1)
  if(p->pagetable)
    80001c18:	68a8                	ld	a0,80(s1)
    80001c1a:	c511                	beqz	a0,80001c26 <freeproc+0x2a>
    proc_freepagetable(p->pagetable, p->sz);
    80001c1c:	64ac                	ld	a1,72(s1)
    80001c1e:	00000097          	auipc	ra,0x0
    80001c22:	f8c080e7          	jalr	-116(ra) # 80001baa <proc_freepagetable>
  p->pagetable = 0;
    80001c26:	0404b823          	sd	zero,80(s1)
  p->sz = 0;
    80001c2a:	0404b423          	sd	zero,72(s1)
  p->pid = 0;
    80001c2e:	0204a823          	sw	zero,48(s1)
  p->parent = 0;
    80001c32:	0204bc23          	sd	zero,56(s1)
  p->name[0] = 0;
    80001c36:	14048c23          	sb	zero,344(s1)
  p->chan = 0;
    80001c3a:	0204b023          	sd	zero,32(s1)
  p->killed = 0;
    80001c3e:	0204a423          	sw	zero,40(s1)
  p->xstate = 0;
    80001c42:	0204a623          	sw	zero,44(s1)
  p->state = UNUSED;
    80001c46:	0004ac23          	sw	zero,24(s1)
}
    80001c4a:	60e2                	ld	ra,24(sp)
    80001c4c:	6442                	ld	s0,16(sp)
    80001c4e:	64a2                	ld	s1,8(sp)
    80001c50:	6105                	addi	sp,sp,32
    80001c52:	8082                	ret

0000000080001c54 <allocproc>:
{
    80001c54:	1101                	addi	sp,sp,-32
    80001c56:	ec06                	sd	ra,24(sp)
    80001c58:	e822                	sd	s0,16(sp)
    80001c5a:	e426                	sd	s1,8(sp)
    80001c5c:	e04a                	sd	s2,0(sp)
    80001c5e:	1000                	addi	s0,sp,32
  for(p = proc; p < &proc[NPROC]; p++) {
    80001c60:	0000f497          	auipc	s1,0xf
    80001c64:	39048493          	addi	s1,s1,912 # 80010ff0 <proc>
    80001c68:	00015917          	auipc	s2,0x15
    80001c6c:	d8890913          	addi	s2,s2,-632 # 800169f0 <tickslock>
    acquire(&p->lock);
    80001c70:	8526                	mv	a0,s1
    80001c72:	fffff097          	auipc	ra,0xfffff
    80001c76:	fc6080e7          	jalr	-58(ra) # 80000c38 <acquire>
    if(p->state == UNUSED) {
    80001c7a:	4c9c                	lw	a5,24(s1)
    80001c7c:	cf81                	beqz	a5,80001c94 <allocproc+0x40>
      release(&p->lock);
    80001c7e:	8526                	mv	a0,s1
    80001c80:	fffff097          	auipc	ra,0xfffff
    80001c84:	06c080e7          	jalr	108(ra) # 80000cec <release>
  for(p = proc; p < &proc[NPROC]; p++) {
    80001c88:	16848493          	addi	s1,s1,360
    80001c8c:	ff2492e3          	bne	s1,s2,80001c70 <allocproc+0x1c>
  return 0;
    80001c90:	4481                	li	s1,0
    80001c92:	a889                	j	80001ce4 <allocproc+0x90>
  p->pid = allocpid();
    80001c94:	00000097          	auipc	ra,0x0
    80001c98:	e34080e7          	jalr	-460(ra) # 80001ac8 <allocpid>
    80001c9c:	d888                	sw	a0,48(s1)
  p->state = USED;
    80001c9e:	4785                	li	a5,1
    80001ca0:	cc9c                	sw	a5,24(s1)
  if((p->trapframe = (struct trapframe *)kalloc()) == 0){
    80001ca2:	fffff097          	auipc	ra,0xfffff
    80001ca6:	ea6080e7          	jalr	-346(ra) # 80000b48 <kalloc>
    80001caa:	892a                	mv	s2,a0
    80001cac:	eca8                	sd	a0,88(s1)
    80001cae:	c131                	beqz	a0,80001cf2 <allocproc+0x9e>
  p->pagetable = proc_pagetable(p);
    80001cb0:	8526                	mv	a0,s1
    80001cb2:	00000097          	auipc	ra,0x0
    80001cb6:	e5c080e7          	jalr	-420(ra) # 80001b0e <proc_pagetable>
    80001cba:	892a                	mv	s2,a0
    80001cbc:	e8a8                	sd	a0,80(s1)
  if(p->pagetable == 0){
    80001cbe:	c531                	beqz	a0,80001d0a <allocproc+0xb6>
  memset(&p->context, 0, sizeof(p->context));
    80001cc0:	07000613          	li	a2,112
    80001cc4:	4581                	li	a1,0
    80001cc6:	06048513          	addi	a0,s1,96
    80001cca:	fffff097          	auipc	ra,0xfffff
    80001cce:	06a080e7          	jalr	106(ra) # 80000d34 <memset>
  p->context.ra = (uint64)forkret;
    80001cd2:	00000797          	auipc	a5,0x0
    80001cd6:	db078793          	addi	a5,a5,-592 # 80001a82 <forkret>
    80001cda:	f0bc                	sd	a5,96(s1)
  p->context.sp = p->kstack + PGSIZE;
    80001cdc:	60bc                	ld	a5,64(s1)
    80001cde:	6705                	lui	a4,0x1
    80001ce0:	97ba                	add	a5,a5,a4
    80001ce2:	f4bc                	sd	a5,104(s1)
}
    80001ce4:	8526                	mv	a0,s1
    80001ce6:	60e2                	ld	ra,24(sp)
    80001ce8:	6442                	ld	s0,16(sp)
    80001cea:	64a2                	ld	s1,8(sp)
    80001cec:	6902                	ld	s2,0(sp)
    80001cee:	6105                	addi	sp,sp,32
    80001cf0:	8082                	ret
    freeproc(p);
    80001cf2:	8526                	mv	a0,s1
    80001cf4:	00000097          	auipc	ra,0x0
    80001cf8:	f08080e7          	jalr	-248(ra) # 80001bfc <freeproc>
    release(&p->lock);
    80001cfc:	8526                	mv	a0,s1
    80001cfe:	fffff097          	auipc	ra,0xfffff
    80001d02:	fee080e7          	jalr	-18(ra) # 80000cec <release>
    return 0;
    80001d06:	84ca                	mv	s1,s2
    80001d08:	bff1                	j	80001ce4 <allocproc+0x90>
    freeproc(p);
    80001d0a:	8526                	mv	a0,s1
    80001d0c:	00000097          	auipc	ra,0x0
    80001d10:	ef0080e7          	jalr	-272(ra) # 80001bfc <freeproc>
    release(&p->lock);
    80001d14:	8526                	mv	a0,s1
    80001d16:	fffff097          	auipc	ra,0xfffff
    80001d1a:	fd6080e7          	jalr	-42(ra) # 80000cec <release>
    return 0;
    80001d1e:	84ca                	mv	s1,s2
    80001d20:	b7d1                	j	80001ce4 <allocproc+0x90>

0000000080001d22 <userinit>:
{
    80001d22:	1101                	addi	sp,sp,-32
    80001d24:	ec06                	sd	ra,24(sp)
    80001d26:	e822                	sd	s0,16(sp)
    80001d28:	e426                	sd	s1,8(sp)
    80001d2a:	1000                	addi	s0,sp,32
  p = allocproc();
    80001d2c:	00000097          	auipc	ra,0x0
    80001d30:	f28080e7          	jalr	-216(ra) # 80001c54 <allocproc>
    80001d34:	84aa                	mv	s1,a0
  initproc = p;
    80001d36:	00007797          	auipc	a5,0x7
    80001d3a:	c0a7b923          	sd	a0,-1006(a5) # 80008948 <initproc>
  uvmfirst(p->pagetable, initcode, sizeof(initcode));
    80001d3e:	03400613          	li	a2,52
    80001d42:	00007597          	auipc	a1,0x7
    80001d46:	b9e58593          	addi	a1,a1,-1122 # 800088e0 <initcode>
    80001d4a:	6928                	ld	a0,80(a0)
    80001d4c:	fffff097          	auipc	ra,0xfffff
    80001d50:	674080e7          	jalr	1652(ra) # 800013c0 <uvmfirst>
  p->sz = PGSIZE;
    80001d54:	6785                	lui	a5,0x1
    80001d56:	e4bc                	sd	a5,72(s1)
  p->trapframe->epc = 0;      // user program counter
    80001d58:	6cb8                	ld	a4,88(s1)
    80001d5a:	00073c23          	sd	zero,24(a4) # 1018 <_entry-0x7fffefe8>
  p->trapframe->sp = PGSIZE;  // user stack pointer
    80001d5e:	6cb8                	ld	a4,88(s1)
    80001d60:	fb1c                	sd	a5,48(a4)
  safestrcpy(p->name, "initcode", sizeof(p->name));
    80001d62:	4641                	li	a2,16
    80001d64:	00006597          	auipc	a1,0x6
    80001d68:	47c58593          	addi	a1,a1,1148 # 800081e0 <etext+0x1e0>
    80001d6c:	15848513          	addi	a0,s1,344
    80001d70:	fffff097          	auipc	ra,0xfffff
    80001d74:	106080e7          	jalr	262(ra) # 80000e76 <safestrcpy>
  p->cwd = namei("/");
    80001d78:	00006517          	auipc	a0,0x6
    80001d7c:	47850513          	addi	a0,a0,1144 # 800081f0 <etext+0x1f0>
    80001d80:	00002097          	auipc	ra,0x2
    80001d84:	1fc080e7          	jalr	508(ra) # 80003f7c <namei>
    80001d88:	14a4b823          	sd	a0,336(s1)
  p->state = RUNNABLE;
    80001d8c:	478d                	li	a5,3
    80001d8e:	cc9c                	sw	a5,24(s1)
  release(&p->lock);
    80001d90:	8526                	mv	a0,s1
    80001d92:	fffff097          	auipc	ra,0xfffff
    80001d96:	f5a080e7          	jalr	-166(ra) # 80000cec <release>
}
    80001d9a:	60e2                	ld	ra,24(sp)
    80001d9c:	6442                	ld	s0,16(sp)
    80001d9e:	64a2                	ld	s1,8(sp)
    80001da0:	6105                	addi	sp,sp,32
    80001da2:	8082                	ret

0000000080001da4 <growproc>:
{
    80001da4:	1101                	addi	sp,sp,-32
    80001da6:	ec06                	sd	ra,24(sp)
    80001da8:	e822                	sd	s0,16(sp)
    80001daa:	e426                	sd	s1,8(sp)
    80001dac:	e04a                	sd	s2,0(sp)
    80001dae:	1000                	addi	s0,sp,32
    80001db0:	892a                	mv	s2,a0
  struct proc *p = myproc();
    80001db2:	00000097          	auipc	ra,0x0
    80001db6:	c98080e7          	jalr	-872(ra) # 80001a4a <myproc>
    80001dba:	84aa                	mv	s1,a0
  sz = p->sz;
    80001dbc:	652c                	ld	a1,72(a0)
  if(n > 0){
    80001dbe:	01204c63          	bgtz	s2,80001dd6 <growproc+0x32>
  } else if(n < 0){
    80001dc2:	02094663          	bltz	s2,80001dee <growproc+0x4a>
  p->sz = sz;
    80001dc6:	e4ac                	sd	a1,72(s1)
  return 0;
    80001dc8:	4501                	li	a0,0
}
    80001dca:	60e2                	ld	ra,24(sp)
    80001dcc:	6442                	ld	s0,16(sp)
    80001dce:	64a2                	ld	s1,8(sp)
    80001dd0:	6902                	ld	s2,0(sp)
    80001dd2:	6105                	addi	sp,sp,32
    80001dd4:	8082                	ret
    if((sz = uvmalloc(p->pagetable, sz, sz + n, PTE_W)) == 0) {
    80001dd6:	4691                	li	a3,4
    80001dd8:	00b90633          	add	a2,s2,a1
    80001ddc:	6928                	ld	a0,80(a0)
    80001dde:	fffff097          	auipc	ra,0xfffff
    80001de2:	69c080e7          	jalr	1692(ra) # 8000147a <uvmalloc>
    80001de6:	85aa                	mv	a1,a0
    80001de8:	fd79                	bnez	a0,80001dc6 <growproc+0x22>
      return -1;
    80001dea:	557d                	li	a0,-1
    80001dec:	bff9                	j	80001dca <growproc+0x26>
    sz = uvmdealloc(p->pagetable, sz, sz + n);
    80001dee:	00b90633          	add	a2,s2,a1
    80001df2:	6928                	ld	a0,80(a0)
    80001df4:	fffff097          	auipc	ra,0xfffff
    80001df8:	63e080e7          	jalr	1598(ra) # 80001432 <uvmdealloc>
    80001dfc:	85aa                	mv	a1,a0
    80001dfe:	b7e1                	j	80001dc6 <growproc+0x22>

0000000080001e00 <fork>:
{
    80001e00:	7139                	addi	sp,sp,-64
    80001e02:	fc06                	sd	ra,56(sp)
    80001e04:	f822                	sd	s0,48(sp)
    80001e06:	f04a                	sd	s2,32(sp)
    80001e08:	e456                	sd	s5,8(sp)
    80001e0a:	0080                	addi	s0,sp,64
  struct proc *p = myproc();
    80001e0c:	00000097          	auipc	ra,0x0
    80001e10:	c3e080e7          	jalr	-962(ra) # 80001a4a <myproc>
    80001e14:	8aaa                	mv	s5,a0
  if((np = allocproc()) == 0){
    80001e16:	00000097          	auipc	ra,0x0
    80001e1a:	e3e080e7          	jalr	-450(ra) # 80001c54 <allocproc>
    80001e1e:	12050063          	beqz	a0,80001f3e <fork+0x13e>
    80001e22:	e852                	sd	s4,16(sp)
    80001e24:	8a2a                	mv	s4,a0
  if(uvmcopy(p->pagetable, np->pagetable, p->sz) < 0){
    80001e26:	048ab603          	ld	a2,72(s5)
    80001e2a:	692c                	ld	a1,80(a0)
    80001e2c:	050ab503          	ld	a0,80(s5)
    80001e30:	fffff097          	auipc	ra,0xfffff
    80001e34:	7ae080e7          	jalr	1966(ra) # 800015de <uvmcopy>
    80001e38:	04054a63          	bltz	a0,80001e8c <fork+0x8c>
    80001e3c:	f426                	sd	s1,40(sp)
    80001e3e:	ec4e                	sd	s3,24(sp)
  np->sz = p->sz;
    80001e40:	048ab783          	ld	a5,72(s5)
    80001e44:	04fa3423          	sd	a5,72(s4)
  *(np->trapframe) = *(p->trapframe);
    80001e48:	058ab683          	ld	a3,88(s5)
    80001e4c:	87b6                	mv	a5,a3
    80001e4e:	058a3703          	ld	a4,88(s4)
    80001e52:	12068693          	addi	a3,a3,288
    80001e56:	0007b803          	ld	a6,0(a5) # 1000 <_entry-0x7ffff000>
    80001e5a:	6788                	ld	a0,8(a5)
    80001e5c:	6b8c                	ld	a1,16(a5)
    80001e5e:	6f90                	ld	a2,24(a5)
    80001e60:	01073023          	sd	a6,0(a4)
    80001e64:	e708                	sd	a0,8(a4)
    80001e66:	eb0c                	sd	a1,16(a4)
    80001e68:	ef10                	sd	a2,24(a4)
    80001e6a:	02078793          	addi	a5,a5,32
    80001e6e:	02070713          	addi	a4,a4,32
    80001e72:	fed792e3          	bne	a5,a3,80001e56 <fork+0x56>
  np->trapframe->a0 = 0;
    80001e76:	058a3783          	ld	a5,88(s4)
    80001e7a:	0607b823          	sd	zero,112(a5)
  for(i = 0; i < NOFILE; i++)
    80001e7e:	0d0a8493          	addi	s1,s5,208
    80001e82:	0d0a0913          	addi	s2,s4,208
    80001e86:	150a8993          	addi	s3,s5,336
    80001e8a:	a015                	j	80001eae <fork+0xae>
    freeproc(np);
    80001e8c:	8552                	mv	a0,s4
    80001e8e:	00000097          	auipc	ra,0x0
    80001e92:	d6e080e7          	jalr	-658(ra) # 80001bfc <freeproc>
    release(&np->lock);
    80001e96:	8552                	mv	a0,s4
    80001e98:	fffff097          	auipc	ra,0xfffff
    80001e9c:	e54080e7          	jalr	-428(ra) # 80000cec <release>
    return -1;
    80001ea0:	597d                	li	s2,-1
    80001ea2:	6a42                	ld	s4,16(sp)
    80001ea4:	a071                	j	80001f30 <fork+0x130>
  for(i = 0; i < NOFILE; i++)
    80001ea6:	04a1                	addi	s1,s1,8
    80001ea8:	0921                	addi	s2,s2,8
    80001eaa:	01348b63          	beq	s1,s3,80001ec0 <fork+0xc0>
    if(p->ofile[i])
    80001eae:	6088                	ld	a0,0(s1)
    80001eb0:	d97d                	beqz	a0,80001ea6 <fork+0xa6>
      np->ofile[i] = filedup(p->ofile[i]);
    80001eb2:	00002097          	auipc	ra,0x2
    80001eb6:	742080e7          	jalr	1858(ra) # 800045f4 <filedup>
    80001eba:	00a93023          	sd	a0,0(s2)
    80001ebe:	b7e5                	j	80001ea6 <fork+0xa6>
  np->cwd = idup(p->cwd);
    80001ec0:	150ab503          	ld	a0,336(s5)
    80001ec4:	00002097          	auipc	ra,0x2
    80001ec8:	8ac080e7          	jalr	-1876(ra) # 80003770 <idup>
    80001ecc:	14aa3823          	sd	a0,336(s4)
  safestrcpy(np->name, p->name, sizeof(p->name));
    80001ed0:	4641                	li	a2,16
    80001ed2:	158a8593          	addi	a1,s5,344
    80001ed6:	158a0513          	addi	a0,s4,344
    80001eda:	fffff097          	auipc	ra,0xfffff
    80001ede:	f9c080e7          	jalr	-100(ra) # 80000e76 <safestrcpy>
  pid = np->pid;
    80001ee2:	030a2903          	lw	s2,48(s4)
  release(&np->lock);
    80001ee6:	8552                	mv	a0,s4
    80001ee8:	fffff097          	auipc	ra,0xfffff
    80001eec:	e04080e7          	jalr	-508(ra) # 80000cec <release>
  acquire(&wait_lock);
    80001ef0:	0000f497          	auipc	s1,0xf
    80001ef4:	ce848493          	addi	s1,s1,-792 # 80010bd8 <wait_lock>
    80001ef8:	8526                	mv	a0,s1
    80001efa:	fffff097          	auipc	ra,0xfffff
    80001efe:	d3e080e7          	jalr	-706(ra) # 80000c38 <acquire>
  np->parent = p;
    80001f02:	035a3c23          	sd	s5,56(s4)
  release(&wait_lock);
    80001f06:	8526                	mv	a0,s1
    80001f08:	fffff097          	auipc	ra,0xfffff
    80001f0c:	de4080e7          	jalr	-540(ra) # 80000cec <release>
  acquire(&np->lock);
    80001f10:	8552                	mv	a0,s4
    80001f12:	fffff097          	auipc	ra,0xfffff
    80001f16:	d26080e7          	jalr	-730(ra) # 80000c38 <acquire>
  np->state = RUNNABLE;
    80001f1a:	478d                	li	a5,3
    80001f1c:	00fa2c23          	sw	a5,24(s4)
  release(&np->lock);
    80001f20:	8552                	mv	a0,s4
    80001f22:	fffff097          	auipc	ra,0xfffff
    80001f26:	dca080e7          	jalr	-566(ra) # 80000cec <release>
  return pid;
    80001f2a:	74a2                	ld	s1,40(sp)
    80001f2c:	69e2                	ld	s3,24(sp)
    80001f2e:	6a42                	ld	s4,16(sp)
}
    80001f30:	854a                	mv	a0,s2
    80001f32:	70e2                	ld	ra,56(sp)
    80001f34:	7442                	ld	s0,48(sp)
    80001f36:	7902                	ld	s2,32(sp)
    80001f38:	6aa2                	ld	s5,8(sp)
    80001f3a:	6121                	addi	sp,sp,64
    80001f3c:	8082                	ret
    return -1;
    80001f3e:	597d                	li	s2,-1
    80001f40:	bfc5                	j	80001f30 <fork+0x130>

0000000080001f42 <scheduler>:
{
    80001f42:	7139                	addi	sp,sp,-64
    80001f44:	fc06                	sd	ra,56(sp)
    80001f46:	f822                	sd	s0,48(sp)
    80001f48:	f426                	sd	s1,40(sp)
    80001f4a:	f04a                	sd	s2,32(sp)
    80001f4c:	ec4e                	sd	s3,24(sp)
    80001f4e:	e852                	sd	s4,16(sp)
    80001f50:	e456                	sd	s5,8(sp)
    80001f52:	e05a                	sd	s6,0(sp)
    80001f54:	0080                	addi	s0,sp,64
    80001f56:	8792                	mv	a5,tp
  int id = r_tp();
    80001f58:	2781                	sext.w	a5,a5
  c->proc = 0;
    80001f5a:	00779a93          	slli	s5,a5,0x7
    80001f5e:	0000f717          	auipc	a4,0xf
    80001f62:	c6270713          	addi	a4,a4,-926 # 80010bc0 <pid_lock>
    80001f66:	9756                	add	a4,a4,s5
    80001f68:	02073823          	sd	zero,48(a4)
        swtch(&c->context, &p->context);
    80001f6c:	0000f717          	auipc	a4,0xf
    80001f70:	c8c70713          	addi	a4,a4,-884 # 80010bf8 <cpus+0x8>
    80001f74:	9aba                	add	s5,s5,a4
      if(p->state == RUNNABLE) {
    80001f76:	498d                	li	s3,3
        p->state = RUNNING;
    80001f78:	4b11                	li	s6,4
        c->proc = p;
    80001f7a:	079e                	slli	a5,a5,0x7
    80001f7c:	0000fa17          	auipc	s4,0xf
    80001f80:	c44a0a13          	addi	s4,s4,-956 # 80010bc0 <pid_lock>
    80001f84:	9a3e                	add	s4,s4,a5
    for(p = proc; p < &proc[NPROC]; p++) {
    80001f86:	00015917          	auipc	s2,0x15
    80001f8a:	a6a90913          	addi	s2,s2,-1430 # 800169f0 <tickslock>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80001f8e:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80001f92:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80001f96:	10079073          	csrw	sstatus,a5
    80001f9a:	0000f497          	auipc	s1,0xf
    80001f9e:	05648493          	addi	s1,s1,86 # 80010ff0 <proc>
    80001fa2:	a811                	j	80001fb6 <scheduler+0x74>
      release(&p->lock);
    80001fa4:	8526                	mv	a0,s1
    80001fa6:	fffff097          	auipc	ra,0xfffff
    80001faa:	d46080e7          	jalr	-698(ra) # 80000cec <release>
    for(p = proc; p < &proc[NPROC]; p++) {
    80001fae:	16848493          	addi	s1,s1,360
    80001fb2:	fd248ee3          	beq	s1,s2,80001f8e <scheduler+0x4c>
      acquire(&p->lock);
    80001fb6:	8526                	mv	a0,s1
    80001fb8:	fffff097          	auipc	ra,0xfffff
    80001fbc:	c80080e7          	jalr	-896(ra) # 80000c38 <acquire>
      if(p->state == RUNNABLE) {
    80001fc0:	4c9c                	lw	a5,24(s1)
    80001fc2:	ff3791e3          	bne	a5,s3,80001fa4 <scheduler+0x62>
        p->state = RUNNING;
    80001fc6:	0164ac23          	sw	s6,24(s1)
        c->proc = p;
    80001fca:	029a3823          	sd	s1,48(s4)
        swtch(&c->context, &p->context);
    80001fce:	06048593          	addi	a1,s1,96
    80001fd2:	8556                	mv	a0,s5
    80001fd4:	00000097          	auipc	ra,0x0
    80001fd8:	684080e7          	jalr	1668(ra) # 80002658 <swtch>
        c->proc = 0;
    80001fdc:	020a3823          	sd	zero,48(s4)
    80001fe0:	b7d1                	j	80001fa4 <scheduler+0x62>

0000000080001fe2 <sched>:
{
    80001fe2:	7179                	addi	sp,sp,-48
    80001fe4:	f406                	sd	ra,40(sp)
    80001fe6:	f022                	sd	s0,32(sp)
    80001fe8:	ec26                	sd	s1,24(sp)
    80001fea:	e84a                	sd	s2,16(sp)
    80001fec:	e44e                	sd	s3,8(sp)
    80001fee:	1800                	addi	s0,sp,48
  struct proc *p = myproc();
    80001ff0:	00000097          	auipc	ra,0x0
    80001ff4:	a5a080e7          	jalr	-1446(ra) # 80001a4a <myproc>
    80001ff8:	84aa                	mv	s1,a0
  if(!holding(&p->lock))
    80001ffa:	fffff097          	auipc	ra,0xfffff
    80001ffe:	bc4080e7          	jalr	-1084(ra) # 80000bbe <holding>
    80002002:	c93d                	beqz	a0,80002078 <sched+0x96>
  asm volatile("mv %0, tp" : "=r" (x) );
    80002004:	8792                	mv	a5,tp
  if(mycpu()->noff != 1)
    80002006:	2781                	sext.w	a5,a5
    80002008:	079e                	slli	a5,a5,0x7
    8000200a:	0000f717          	auipc	a4,0xf
    8000200e:	bb670713          	addi	a4,a4,-1098 # 80010bc0 <pid_lock>
    80002012:	97ba                	add	a5,a5,a4
    80002014:	0a87a703          	lw	a4,168(a5)
    80002018:	4785                	li	a5,1
    8000201a:	06f71763          	bne	a4,a5,80002088 <sched+0xa6>
  if(p->state == RUNNING)
    8000201e:	4c98                	lw	a4,24(s1)
    80002020:	4791                	li	a5,4
    80002022:	06f70b63          	beq	a4,a5,80002098 <sched+0xb6>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002026:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    8000202a:	8b89                	andi	a5,a5,2
  if(intr_get())
    8000202c:	efb5                	bnez	a5,800020a8 <sched+0xc6>
  asm volatile("mv %0, tp" : "=r" (x) );
    8000202e:	8792                	mv	a5,tp
  intena = mycpu()->intena;
    80002030:	0000f917          	auipc	s2,0xf
    80002034:	b9090913          	addi	s2,s2,-1136 # 80010bc0 <pid_lock>
    80002038:	2781                	sext.w	a5,a5
    8000203a:	079e                	slli	a5,a5,0x7
    8000203c:	97ca                	add	a5,a5,s2
    8000203e:	0ac7a983          	lw	s3,172(a5)
    80002042:	8792                	mv	a5,tp
  swtch(&p->context, &mycpu()->context);
    80002044:	2781                	sext.w	a5,a5
    80002046:	079e                	slli	a5,a5,0x7
    80002048:	0000f597          	auipc	a1,0xf
    8000204c:	bb058593          	addi	a1,a1,-1104 # 80010bf8 <cpus+0x8>
    80002050:	95be                	add	a1,a1,a5
    80002052:	06048513          	addi	a0,s1,96
    80002056:	00000097          	auipc	ra,0x0
    8000205a:	602080e7          	jalr	1538(ra) # 80002658 <swtch>
    8000205e:	8792                	mv	a5,tp
  mycpu()->intena = intena;
    80002060:	2781                	sext.w	a5,a5
    80002062:	079e                	slli	a5,a5,0x7
    80002064:	993e                	add	s2,s2,a5
    80002066:	0b392623          	sw	s3,172(s2)
}
    8000206a:	70a2                	ld	ra,40(sp)
    8000206c:	7402                	ld	s0,32(sp)
    8000206e:	64e2                	ld	s1,24(sp)
    80002070:	6942                	ld	s2,16(sp)
    80002072:	69a2                	ld	s3,8(sp)
    80002074:	6145                	addi	sp,sp,48
    80002076:	8082                	ret
    panic("sched p->lock");
    80002078:	00006517          	auipc	a0,0x6
    8000207c:	18050513          	addi	a0,a0,384 # 800081f8 <etext+0x1f8>
    80002080:	ffffe097          	auipc	ra,0xffffe
    80002084:	4e0080e7          	jalr	1248(ra) # 80000560 <panic>
    panic("sched locks");
    80002088:	00006517          	auipc	a0,0x6
    8000208c:	18050513          	addi	a0,a0,384 # 80008208 <etext+0x208>
    80002090:	ffffe097          	auipc	ra,0xffffe
    80002094:	4d0080e7          	jalr	1232(ra) # 80000560 <panic>
    panic("sched running");
    80002098:	00006517          	auipc	a0,0x6
    8000209c:	18050513          	addi	a0,a0,384 # 80008218 <etext+0x218>
    800020a0:	ffffe097          	auipc	ra,0xffffe
    800020a4:	4c0080e7          	jalr	1216(ra) # 80000560 <panic>
    panic("sched interruptible");
    800020a8:	00006517          	auipc	a0,0x6
    800020ac:	18050513          	addi	a0,a0,384 # 80008228 <etext+0x228>
    800020b0:	ffffe097          	auipc	ra,0xffffe
    800020b4:	4b0080e7          	jalr	1200(ra) # 80000560 <panic>

00000000800020b8 <yield>:
{
    800020b8:	1101                	addi	sp,sp,-32
    800020ba:	ec06                	sd	ra,24(sp)
    800020bc:	e822                	sd	s0,16(sp)
    800020be:	e426                	sd	s1,8(sp)
    800020c0:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    800020c2:	00000097          	auipc	ra,0x0
    800020c6:	988080e7          	jalr	-1656(ra) # 80001a4a <myproc>
    800020ca:	84aa                	mv	s1,a0
  acquire(&p->lock);
    800020cc:	fffff097          	auipc	ra,0xfffff
    800020d0:	b6c080e7          	jalr	-1172(ra) # 80000c38 <acquire>
  p->state = RUNNABLE;
    800020d4:	478d                	li	a5,3
    800020d6:	cc9c                	sw	a5,24(s1)
  sched();
    800020d8:	00000097          	auipc	ra,0x0
    800020dc:	f0a080e7          	jalr	-246(ra) # 80001fe2 <sched>
  release(&p->lock);
    800020e0:	8526                	mv	a0,s1
    800020e2:	fffff097          	auipc	ra,0xfffff
    800020e6:	c0a080e7          	jalr	-1014(ra) # 80000cec <release>
}
    800020ea:	60e2                	ld	ra,24(sp)
    800020ec:	6442                	ld	s0,16(sp)
    800020ee:	64a2                	ld	s1,8(sp)
    800020f0:	6105                	addi	sp,sp,32
    800020f2:	8082                	ret

00000000800020f4 <sleep>:

// Atomically release lock and sleep on chan.
// Reacquires lock when awakened.
void
sleep(void *chan, struct spinlock *lk)
{
    800020f4:	7179                	addi	sp,sp,-48
    800020f6:	f406                	sd	ra,40(sp)
    800020f8:	f022                	sd	s0,32(sp)
    800020fa:	ec26                	sd	s1,24(sp)
    800020fc:	e84a                	sd	s2,16(sp)
    800020fe:	e44e                	sd	s3,8(sp)
    80002100:	1800                	addi	s0,sp,48
    80002102:	89aa                	mv	s3,a0
    80002104:	892e                	mv	s2,a1
  struct proc *p = myproc();
    80002106:	00000097          	auipc	ra,0x0
    8000210a:	944080e7          	jalr	-1724(ra) # 80001a4a <myproc>
    8000210e:	84aa                	mv	s1,a0
  // Once we hold p->lock, we can be
  // guaranteed that we won't miss any wakeup
  // (wakeup locks p->lock),
  // so it's okay to release lk.

  acquire(&p->lock);  //DOC: sleeplock1
    80002110:	fffff097          	auipc	ra,0xfffff
    80002114:	b28080e7          	jalr	-1240(ra) # 80000c38 <acquire>
  release(lk);
    80002118:	854a                	mv	a0,s2
    8000211a:	fffff097          	auipc	ra,0xfffff
    8000211e:	bd2080e7          	jalr	-1070(ra) # 80000cec <release>

  // Go to sleep.
  p->chan = chan;
    80002122:	0334b023          	sd	s3,32(s1)
  p->state = SLEEPING;
    80002126:	4789                	li	a5,2
    80002128:	cc9c                	sw	a5,24(s1)

  sched();
    8000212a:	00000097          	auipc	ra,0x0
    8000212e:	eb8080e7          	jalr	-328(ra) # 80001fe2 <sched>

  // Tidy up.
  p->chan = 0;
    80002132:	0204b023          	sd	zero,32(s1)

  // Reacquire original lock.
  release(&p->lock);
    80002136:	8526                	mv	a0,s1
    80002138:	fffff097          	auipc	ra,0xfffff
    8000213c:	bb4080e7          	jalr	-1100(ra) # 80000cec <release>
  acquire(lk);
    80002140:	854a                	mv	a0,s2
    80002142:	fffff097          	auipc	ra,0xfffff
    80002146:	af6080e7          	jalr	-1290(ra) # 80000c38 <acquire>
}
    8000214a:	70a2                	ld	ra,40(sp)
    8000214c:	7402                	ld	s0,32(sp)
    8000214e:	64e2                	ld	s1,24(sp)
    80002150:	6942                	ld	s2,16(sp)
    80002152:	69a2                	ld	s3,8(sp)
    80002154:	6145                	addi	sp,sp,48
    80002156:	8082                	ret

0000000080002158 <wakeup>:

// Wake up all processes sleeping on chan.
// Must be called without any p->lock.
void
wakeup(void *chan)
{
    80002158:	7139                	addi	sp,sp,-64
    8000215a:	fc06                	sd	ra,56(sp)
    8000215c:	f822                	sd	s0,48(sp)
    8000215e:	f426                	sd	s1,40(sp)
    80002160:	f04a                	sd	s2,32(sp)
    80002162:	ec4e                	sd	s3,24(sp)
    80002164:	e852                	sd	s4,16(sp)
    80002166:	e456                	sd	s5,8(sp)
    80002168:	0080                	addi	s0,sp,64
    8000216a:	8a2a                	mv	s4,a0
  struct proc *p;

  for(p = proc; p < &proc[NPROC]; p++) {
    8000216c:	0000f497          	auipc	s1,0xf
    80002170:	e8448493          	addi	s1,s1,-380 # 80010ff0 <proc>
    if(p != myproc()){
      acquire(&p->lock);
      if(p->state == SLEEPING && p->chan == chan) {
    80002174:	4989                	li	s3,2
        p->state = RUNNABLE;
    80002176:	4a8d                	li	s5,3
  for(p = proc; p < &proc[NPROC]; p++) {
    80002178:	00015917          	auipc	s2,0x15
    8000217c:	87890913          	addi	s2,s2,-1928 # 800169f0 <tickslock>
    80002180:	a811                	j	80002194 <wakeup+0x3c>
      }
      release(&p->lock);
    80002182:	8526                	mv	a0,s1
    80002184:	fffff097          	auipc	ra,0xfffff
    80002188:	b68080e7          	jalr	-1176(ra) # 80000cec <release>
  for(p = proc; p < &proc[NPROC]; p++) {
    8000218c:	16848493          	addi	s1,s1,360
    80002190:	03248663          	beq	s1,s2,800021bc <wakeup+0x64>
    if(p != myproc()){
    80002194:	00000097          	auipc	ra,0x0
    80002198:	8b6080e7          	jalr	-1866(ra) # 80001a4a <myproc>
    8000219c:	fea488e3          	beq	s1,a0,8000218c <wakeup+0x34>
      acquire(&p->lock);
    800021a0:	8526                	mv	a0,s1
    800021a2:	fffff097          	auipc	ra,0xfffff
    800021a6:	a96080e7          	jalr	-1386(ra) # 80000c38 <acquire>
      if(p->state == SLEEPING && p->chan == chan) {
    800021aa:	4c9c                	lw	a5,24(s1)
    800021ac:	fd379be3          	bne	a5,s3,80002182 <wakeup+0x2a>
    800021b0:	709c                	ld	a5,32(s1)
    800021b2:	fd4798e3          	bne	a5,s4,80002182 <wakeup+0x2a>
        p->state = RUNNABLE;
    800021b6:	0154ac23          	sw	s5,24(s1)
    800021ba:	b7e1                	j	80002182 <wakeup+0x2a>
    }
  }
}
    800021bc:	70e2                	ld	ra,56(sp)
    800021be:	7442                	ld	s0,48(sp)
    800021c0:	74a2                	ld	s1,40(sp)
    800021c2:	7902                	ld	s2,32(sp)
    800021c4:	69e2                	ld	s3,24(sp)
    800021c6:	6a42                	ld	s4,16(sp)
    800021c8:	6aa2                	ld	s5,8(sp)
    800021ca:	6121                	addi	sp,sp,64
    800021cc:	8082                	ret

00000000800021ce <reparent>:
{
    800021ce:	7179                	addi	sp,sp,-48
    800021d0:	f406                	sd	ra,40(sp)
    800021d2:	f022                	sd	s0,32(sp)
    800021d4:	ec26                	sd	s1,24(sp)
    800021d6:	e84a                	sd	s2,16(sp)
    800021d8:	e44e                	sd	s3,8(sp)
    800021da:	e052                	sd	s4,0(sp)
    800021dc:	1800                	addi	s0,sp,48
    800021de:	892a                	mv	s2,a0
  for(pp = proc; pp < &proc[NPROC]; pp++){
    800021e0:	0000f497          	auipc	s1,0xf
    800021e4:	e1048493          	addi	s1,s1,-496 # 80010ff0 <proc>
      pp->parent = initproc;
    800021e8:	00006a17          	auipc	s4,0x6
    800021ec:	760a0a13          	addi	s4,s4,1888 # 80008948 <initproc>
  for(pp = proc; pp < &proc[NPROC]; pp++){
    800021f0:	00015997          	auipc	s3,0x15
    800021f4:	80098993          	addi	s3,s3,-2048 # 800169f0 <tickslock>
    800021f8:	a029                	j	80002202 <reparent+0x34>
    800021fa:	16848493          	addi	s1,s1,360
    800021fe:	01348d63          	beq	s1,s3,80002218 <reparent+0x4a>
    if(pp->parent == p){
    80002202:	7c9c                	ld	a5,56(s1)
    80002204:	ff279be3          	bne	a5,s2,800021fa <reparent+0x2c>
      pp->parent = initproc;
    80002208:	000a3503          	ld	a0,0(s4)
    8000220c:	fc88                	sd	a0,56(s1)
      wakeup(initproc);
    8000220e:	00000097          	auipc	ra,0x0
    80002212:	f4a080e7          	jalr	-182(ra) # 80002158 <wakeup>
    80002216:	b7d5                	j	800021fa <reparent+0x2c>
}
    80002218:	70a2                	ld	ra,40(sp)
    8000221a:	7402                	ld	s0,32(sp)
    8000221c:	64e2                	ld	s1,24(sp)
    8000221e:	6942                	ld	s2,16(sp)
    80002220:	69a2                	ld	s3,8(sp)
    80002222:	6a02                	ld	s4,0(sp)
    80002224:	6145                	addi	sp,sp,48
    80002226:	8082                	ret

0000000080002228 <exit>:
{
    80002228:	7179                	addi	sp,sp,-48
    8000222a:	f406                	sd	ra,40(sp)
    8000222c:	f022                	sd	s0,32(sp)
    8000222e:	ec26                	sd	s1,24(sp)
    80002230:	e84a                	sd	s2,16(sp)
    80002232:	e44e                	sd	s3,8(sp)
    80002234:	e052                	sd	s4,0(sp)
    80002236:	1800                	addi	s0,sp,48
    80002238:	8a2a                	mv	s4,a0
  struct proc *p = myproc();
    8000223a:	00000097          	auipc	ra,0x0
    8000223e:	810080e7          	jalr	-2032(ra) # 80001a4a <myproc>
    80002242:	89aa                	mv	s3,a0
  if(p == initproc)
    80002244:	00006797          	auipc	a5,0x6
    80002248:	7047b783          	ld	a5,1796(a5) # 80008948 <initproc>
    8000224c:	0d050493          	addi	s1,a0,208
    80002250:	15050913          	addi	s2,a0,336
    80002254:	02a79363          	bne	a5,a0,8000227a <exit+0x52>
    panic("init exiting");
    80002258:	00006517          	auipc	a0,0x6
    8000225c:	fe850513          	addi	a0,a0,-24 # 80008240 <etext+0x240>
    80002260:	ffffe097          	auipc	ra,0xffffe
    80002264:	300080e7          	jalr	768(ra) # 80000560 <panic>
      fileclose(f);
    80002268:	00002097          	auipc	ra,0x2
    8000226c:	3de080e7          	jalr	990(ra) # 80004646 <fileclose>
      p->ofile[fd] = 0;
    80002270:	0004b023          	sd	zero,0(s1)
  for(int fd = 0; fd < NOFILE; fd++){
    80002274:	04a1                	addi	s1,s1,8
    80002276:	01248563          	beq	s1,s2,80002280 <exit+0x58>
    if(p->ofile[fd]){
    8000227a:	6088                	ld	a0,0(s1)
    8000227c:	f575                	bnez	a0,80002268 <exit+0x40>
    8000227e:	bfdd                	j	80002274 <exit+0x4c>
  begin_op();
    80002280:	00002097          	auipc	ra,0x2
    80002284:	efc080e7          	jalr	-260(ra) # 8000417c <begin_op>
  iput(p->cwd);
    80002288:	1509b503          	ld	a0,336(s3)
    8000228c:	00001097          	auipc	ra,0x1
    80002290:	6e0080e7          	jalr	1760(ra) # 8000396c <iput>
  end_op();
    80002294:	00002097          	auipc	ra,0x2
    80002298:	f62080e7          	jalr	-158(ra) # 800041f6 <end_op>
  p->cwd = 0;
    8000229c:	1409b823          	sd	zero,336(s3)
  acquire(&wait_lock);
    800022a0:	0000f497          	auipc	s1,0xf
    800022a4:	93848493          	addi	s1,s1,-1736 # 80010bd8 <wait_lock>
    800022a8:	8526                	mv	a0,s1
    800022aa:	fffff097          	auipc	ra,0xfffff
    800022ae:	98e080e7          	jalr	-1650(ra) # 80000c38 <acquire>
  reparent(p);
    800022b2:	854e                	mv	a0,s3
    800022b4:	00000097          	auipc	ra,0x0
    800022b8:	f1a080e7          	jalr	-230(ra) # 800021ce <reparent>
  wakeup(p->parent);
    800022bc:	0389b503          	ld	a0,56(s3)
    800022c0:	00000097          	auipc	ra,0x0
    800022c4:	e98080e7          	jalr	-360(ra) # 80002158 <wakeup>
  acquire(&p->lock);
    800022c8:	854e                	mv	a0,s3
    800022ca:	fffff097          	auipc	ra,0xfffff
    800022ce:	96e080e7          	jalr	-1682(ra) # 80000c38 <acquire>
  p->xstate = status;
    800022d2:	0349a623          	sw	s4,44(s3)
  p->state = ZOMBIE;
    800022d6:	4795                	li	a5,5
    800022d8:	00f9ac23          	sw	a5,24(s3)
  release(&wait_lock);
    800022dc:	8526                	mv	a0,s1
    800022de:	fffff097          	auipc	ra,0xfffff
    800022e2:	a0e080e7          	jalr	-1522(ra) # 80000cec <release>
  sched();
    800022e6:	00000097          	auipc	ra,0x0
    800022ea:	cfc080e7          	jalr	-772(ra) # 80001fe2 <sched>
  panic("zombie exit");
    800022ee:	00006517          	auipc	a0,0x6
    800022f2:	f6250513          	addi	a0,a0,-158 # 80008250 <etext+0x250>
    800022f6:	ffffe097          	auipc	ra,0xffffe
    800022fa:	26a080e7          	jalr	618(ra) # 80000560 <panic>

00000000800022fe <kill>:
// Kill the process with the given pid.
// The victim won't exit until it tries to return
// to user space (see usertrap() in trap.c).
int
kill(int pid)
{
    800022fe:	7179                	addi	sp,sp,-48
    80002300:	f406                	sd	ra,40(sp)
    80002302:	f022                	sd	s0,32(sp)
    80002304:	ec26                	sd	s1,24(sp)
    80002306:	e84a                	sd	s2,16(sp)
    80002308:	e44e                	sd	s3,8(sp)
    8000230a:	1800                	addi	s0,sp,48
    8000230c:	892a                	mv	s2,a0
  struct proc *p;

  for(p = proc; p < &proc[NPROC]; p++){
    8000230e:	0000f497          	auipc	s1,0xf
    80002312:	ce248493          	addi	s1,s1,-798 # 80010ff0 <proc>
    80002316:	00014997          	auipc	s3,0x14
    8000231a:	6da98993          	addi	s3,s3,1754 # 800169f0 <tickslock>
    acquire(&p->lock);
    8000231e:	8526                	mv	a0,s1
    80002320:	fffff097          	auipc	ra,0xfffff
    80002324:	918080e7          	jalr	-1768(ra) # 80000c38 <acquire>
    if(p->pid == pid){
    80002328:	589c                	lw	a5,48(s1)
    8000232a:	01278d63          	beq	a5,s2,80002344 <kill+0x46>
        p->state = RUNNABLE;
      }
      release(&p->lock);
      return 0;
    }
    release(&p->lock);
    8000232e:	8526                	mv	a0,s1
    80002330:	fffff097          	auipc	ra,0xfffff
    80002334:	9bc080e7          	jalr	-1604(ra) # 80000cec <release>
  for(p = proc; p < &proc[NPROC]; p++){
    80002338:	16848493          	addi	s1,s1,360
    8000233c:	ff3491e3          	bne	s1,s3,8000231e <kill+0x20>
  }
  return -1;
    80002340:	557d                	li	a0,-1
    80002342:	a829                	j	8000235c <kill+0x5e>
      p->killed = 1;
    80002344:	4785                	li	a5,1
    80002346:	d49c                	sw	a5,40(s1)
      if(p->state == SLEEPING){
    80002348:	4c98                	lw	a4,24(s1)
    8000234a:	4789                	li	a5,2
    8000234c:	00f70f63          	beq	a4,a5,8000236a <kill+0x6c>
      release(&p->lock);
    80002350:	8526                	mv	a0,s1
    80002352:	fffff097          	auipc	ra,0xfffff
    80002356:	99a080e7          	jalr	-1638(ra) # 80000cec <release>
      return 0;
    8000235a:	4501                	li	a0,0
}
    8000235c:	70a2                	ld	ra,40(sp)
    8000235e:	7402                	ld	s0,32(sp)
    80002360:	64e2                	ld	s1,24(sp)
    80002362:	6942                	ld	s2,16(sp)
    80002364:	69a2                	ld	s3,8(sp)
    80002366:	6145                	addi	sp,sp,48
    80002368:	8082                	ret
        p->state = RUNNABLE;
    8000236a:	478d                	li	a5,3
    8000236c:	cc9c                	sw	a5,24(s1)
    8000236e:	b7cd                	j	80002350 <kill+0x52>

0000000080002370 <setkilled>:

void
setkilled(struct proc *p)
{
    80002370:	1101                	addi	sp,sp,-32
    80002372:	ec06                	sd	ra,24(sp)
    80002374:	e822                	sd	s0,16(sp)
    80002376:	e426                	sd	s1,8(sp)
    80002378:	1000                	addi	s0,sp,32
    8000237a:	84aa                	mv	s1,a0
  acquire(&p->lock);
    8000237c:	fffff097          	auipc	ra,0xfffff
    80002380:	8bc080e7          	jalr	-1860(ra) # 80000c38 <acquire>
  p->killed = 1;
    80002384:	4785                	li	a5,1
    80002386:	d49c                	sw	a5,40(s1)
  release(&p->lock);
    80002388:	8526                	mv	a0,s1
    8000238a:	fffff097          	auipc	ra,0xfffff
    8000238e:	962080e7          	jalr	-1694(ra) # 80000cec <release>
}
    80002392:	60e2                	ld	ra,24(sp)
    80002394:	6442                	ld	s0,16(sp)
    80002396:	64a2                	ld	s1,8(sp)
    80002398:	6105                	addi	sp,sp,32
    8000239a:	8082                	ret

000000008000239c <killed>:

int
killed(struct proc *p)
{
    8000239c:	1101                	addi	sp,sp,-32
    8000239e:	ec06                	sd	ra,24(sp)
    800023a0:	e822                	sd	s0,16(sp)
    800023a2:	e426                	sd	s1,8(sp)
    800023a4:	e04a                	sd	s2,0(sp)
    800023a6:	1000                	addi	s0,sp,32
    800023a8:	84aa                	mv	s1,a0
  int k;
  
  acquire(&p->lock);
    800023aa:	fffff097          	auipc	ra,0xfffff
    800023ae:	88e080e7          	jalr	-1906(ra) # 80000c38 <acquire>
  k = p->killed;
    800023b2:	0284a903          	lw	s2,40(s1)
  release(&p->lock);
    800023b6:	8526                	mv	a0,s1
    800023b8:	fffff097          	auipc	ra,0xfffff
    800023bc:	934080e7          	jalr	-1740(ra) # 80000cec <release>
  return k;
}
    800023c0:	854a                	mv	a0,s2
    800023c2:	60e2                	ld	ra,24(sp)
    800023c4:	6442                	ld	s0,16(sp)
    800023c6:	64a2                	ld	s1,8(sp)
    800023c8:	6902                	ld	s2,0(sp)
    800023ca:	6105                	addi	sp,sp,32
    800023cc:	8082                	ret

00000000800023ce <wait>:
{
    800023ce:	715d                	addi	sp,sp,-80
    800023d0:	e486                	sd	ra,72(sp)
    800023d2:	e0a2                	sd	s0,64(sp)
    800023d4:	fc26                	sd	s1,56(sp)
    800023d6:	f84a                	sd	s2,48(sp)
    800023d8:	f44e                	sd	s3,40(sp)
    800023da:	f052                	sd	s4,32(sp)
    800023dc:	ec56                	sd	s5,24(sp)
    800023de:	e85a                	sd	s6,16(sp)
    800023e0:	e45e                	sd	s7,8(sp)
    800023e2:	e062                	sd	s8,0(sp)
    800023e4:	0880                	addi	s0,sp,80
    800023e6:	8b2a                	mv	s6,a0
  struct proc *p = myproc();
    800023e8:	fffff097          	auipc	ra,0xfffff
    800023ec:	662080e7          	jalr	1634(ra) # 80001a4a <myproc>
    800023f0:	892a                	mv	s2,a0
  acquire(&wait_lock);
    800023f2:	0000e517          	auipc	a0,0xe
    800023f6:	7e650513          	addi	a0,a0,2022 # 80010bd8 <wait_lock>
    800023fa:	fffff097          	auipc	ra,0xfffff
    800023fe:	83e080e7          	jalr	-1986(ra) # 80000c38 <acquire>
    havekids = 0;
    80002402:	4b81                	li	s7,0
        if(pp->state == ZOMBIE){
    80002404:	4a15                	li	s4,5
        havekids = 1;
    80002406:	4a85                	li	s5,1
    for(pp = proc; pp < &proc[NPROC]; pp++){
    80002408:	00014997          	auipc	s3,0x14
    8000240c:	5e898993          	addi	s3,s3,1512 # 800169f0 <tickslock>
    sleep(p, &wait_lock);  //DOC: wait-sleep
    80002410:	0000ec17          	auipc	s8,0xe
    80002414:	7c8c0c13          	addi	s8,s8,1992 # 80010bd8 <wait_lock>
    80002418:	a0d1                	j	800024dc <wait+0x10e>
          pid = pp->pid;
    8000241a:	0304a983          	lw	s3,48(s1)
          if(addr != 0 && copyout(p->pagetable, addr, (char *)&pp->xstate,
    8000241e:	000b0e63          	beqz	s6,8000243a <wait+0x6c>
    80002422:	4691                	li	a3,4
    80002424:	02c48613          	addi	a2,s1,44
    80002428:	85da                	mv	a1,s6
    8000242a:	05093503          	ld	a0,80(s2)
    8000242e:	fffff097          	auipc	ra,0xfffff
    80002432:	2b4080e7          	jalr	692(ra) # 800016e2 <copyout>
    80002436:	04054163          	bltz	a0,80002478 <wait+0xaa>
          freeproc(pp);
    8000243a:	8526                	mv	a0,s1
    8000243c:	fffff097          	auipc	ra,0xfffff
    80002440:	7c0080e7          	jalr	1984(ra) # 80001bfc <freeproc>
          release(&pp->lock);
    80002444:	8526                	mv	a0,s1
    80002446:	fffff097          	auipc	ra,0xfffff
    8000244a:	8a6080e7          	jalr	-1882(ra) # 80000cec <release>
          release(&wait_lock);
    8000244e:	0000e517          	auipc	a0,0xe
    80002452:	78a50513          	addi	a0,a0,1930 # 80010bd8 <wait_lock>
    80002456:	fffff097          	auipc	ra,0xfffff
    8000245a:	896080e7          	jalr	-1898(ra) # 80000cec <release>
}
    8000245e:	854e                	mv	a0,s3
    80002460:	60a6                	ld	ra,72(sp)
    80002462:	6406                	ld	s0,64(sp)
    80002464:	74e2                	ld	s1,56(sp)
    80002466:	7942                	ld	s2,48(sp)
    80002468:	79a2                	ld	s3,40(sp)
    8000246a:	7a02                	ld	s4,32(sp)
    8000246c:	6ae2                	ld	s5,24(sp)
    8000246e:	6b42                	ld	s6,16(sp)
    80002470:	6ba2                	ld	s7,8(sp)
    80002472:	6c02                	ld	s8,0(sp)
    80002474:	6161                	addi	sp,sp,80
    80002476:	8082                	ret
            release(&pp->lock);
    80002478:	8526                	mv	a0,s1
    8000247a:	fffff097          	auipc	ra,0xfffff
    8000247e:	872080e7          	jalr	-1934(ra) # 80000cec <release>
            release(&wait_lock);
    80002482:	0000e517          	auipc	a0,0xe
    80002486:	75650513          	addi	a0,a0,1878 # 80010bd8 <wait_lock>
    8000248a:	fffff097          	auipc	ra,0xfffff
    8000248e:	862080e7          	jalr	-1950(ra) # 80000cec <release>
            return -1;
    80002492:	59fd                	li	s3,-1
    80002494:	b7e9                	j	8000245e <wait+0x90>
    for(pp = proc; pp < &proc[NPROC]; pp++){
    80002496:	16848493          	addi	s1,s1,360
    8000249a:	03348463          	beq	s1,s3,800024c2 <wait+0xf4>
      if(pp->parent == p){
    8000249e:	7c9c                	ld	a5,56(s1)
    800024a0:	ff279be3          	bne	a5,s2,80002496 <wait+0xc8>
        acquire(&pp->lock);
    800024a4:	8526                	mv	a0,s1
    800024a6:	ffffe097          	auipc	ra,0xffffe
    800024aa:	792080e7          	jalr	1938(ra) # 80000c38 <acquire>
        if(pp->state == ZOMBIE){
    800024ae:	4c9c                	lw	a5,24(s1)
    800024b0:	f74785e3          	beq	a5,s4,8000241a <wait+0x4c>
        release(&pp->lock);
    800024b4:	8526                	mv	a0,s1
    800024b6:	fffff097          	auipc	ra,0xfffff
    800024ba:	836080e7          	jalr	-1994(ra) # 80000cec <release>
        havekids = 1;
    800024be:	8756                	mv	a4,s5
    800024c0:	bfd9                	j	80002496 <wait+0xc8>
    if(!havekids || killed(p)){
    800024c2:	c31d                	beqz	a4,800024e8 <wait+0x11a>
    800024c4:	854a                	mv	a0,s2
    800024c6:	00000097          	auipc	ra,0x0
    800024ca:	ed6080e7          	jalr	-298(ra) # 8000239c <killed>
    800024ce:	ed09                	bnez	a0,800024e8 <wait+0x11a>
    sleep(p, &wait_lock);  //DOC: wait-sleep
    800024d0:	85e2                	mv	a1,s8
    800024d2:	854a                	mv	a0,s2
    800024d4:	00000097          	auipc	ra,0x0
    800024d8:	c20080e7          	jalr	-992(ra) # 800020f4 <sleep>
    havekids = 0;
    800024dc:	875e                	mv	a4,s7
    for(pp = proc; pp < &proc[NPROC]; pp++){
    800024de:	0000f497          	auipc	s1,0xf
    800024e2:	b1248493          	addi	s1,s1,-1262 # 80010ff0 <proc>
    800024e6:	bf65                	j	8000249e <wait+0xd0>
      release(&wait_lock);
    800024e8:	0000e517          	auipc	a0,0xe
    800024ec:	6f050513          	addi	a0,a0,1776 # 80010bd8 <wait_lock>
    800024f0:	ffffe097          	auipc	ra,0xffffe
    800024f4:	7fc080e7          	jalr	2044(ra) # 80000cec <release>
      return -1;
    800024f8:	59fd                	li	s3,-1
    800024fa:	b795                	j	8000245e <wait+0x90>

00000000800024fc <either_copyout>:
// Copy to either a user address, or kernel address,
// depending on usr_dst.
// Returns 0 on success, -1 on error.
int
either_copyout(int user_dst, uint64 dst, void *src, uint64 len)
{
    800024fc:	7179                	addi	sp,sp,-48
    800024fe:	f406                	sd	ra,40(sp)
    80002500:	f022                	sd	s0,32(sp)
    80002502:	ec26                	sd	s1,24(sp)
    80002504:	e84a                	sd	s2,16(sp)
    80002506:	e44e                	sd	s3,8(sp)
    80002508:	e052                	sd	s4,0(sp)
    8000250a:	1800                	addi	s0,sp,48
    8000250c:	84aa                	mv	s1,a0
    8000250e:	892e                	mv	s2,a1
    80002510:	89b2                	mv	s3,a2
    80002512:	8a36                	mv	s4,a3
  struct proc *p = myproc();
    80002514:	fffff097          	auipc	ra,0xfffff
    80002518:	536080e7          	jalr	1334(ra) # 80001a4a <myproc>
  if(user_dst){
    8000251c:	c08d                	beqz	s1,8000253e <either_copyout+0x42>
    return copyout(p->pagetable, dst, src, len);
    8000251e:	86d2                	mv	a3,s4
    80002520:	864e                	mv	a2,s3
    80002522:	85ca                	mv	a1,s2
    80002524:	6928                	ld	a0,80(a0)
    80002526:	fffff097          	auipc	ra,0xfffff
    8000252a:	1bc080e7          	jalr	444(ra) # 800016e2 <copyout>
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
    8000253e:	000a061b          	sext.w	a2,s4
    80002542:	85ce                	mv	a1,s3
    80002544:	854a                	mv	a0,s2
    80002546:	fffff097          	auipc	ra,0xfffff
    8000254a:	84a080e7          	jalr	-1974(ra) # 80000d90 <memmove>
    return 0;
    8000254e:	8526                	mv	a0,s1
    80002550:	bff9                	j	8000252e <either_copyout+0x32>

0000000080002552 <either_copyin>:
// Copy from either a user address, or kernel address,
// depending on usr_src.
// Returns 0 on success, -1 on error.
int
either_copyin(void *dst, int user_src, uint64 src, uint64 len)
{
    80002552:	7179                	addi	sp,sp,-48
    80002554:	f406                	sd	ra,40(sp)
    80002556:	f022                	sd	s0,32(sp)
    80002558:	ec26                	sd	s1,24(sp)
    8000255a:	e84a                	sd	s2,16(sp)
    8000255c:	e44e                	sd	s3,8(sp)
    8000255e:	e052                	sd	s4,0(sp)
    80002560:	1800                	addi	s0,sp,48
    80002562:	892a                	mv	s2,a0
    80002564:	84ae                	mv	s1,a1
    80002566:	89b2                	mv	s3,a2
    80002568:	8a36                	mv	s4,a3
  struct proc *p = myproc();
    8000256a:	fffff097          	auipc	ra,0xfffff
    8000256e:	4e0080e7          	jalr	1248(ra) # 80001a4a <myproc>
  if(user_src){
    80002572:	c08d                	beqz	s1,80002594 <either_copyin+0x42>
    return copyin(p->pagetable, dst, src, len);
    80002574:	86d2                	mv	a3,s4
    80002576:	864e                	mv	a2,s3
    80002578:	85ca                	mv	a1,s2
    8000257a:	6928                	ld	a0,80(a0)
    8000257c:	fffff097          	auipc	ra,0xfffff
    80002580:	1f2080e7          	jalr	498(ra) # 8000176e <copyin>
  } else {
    memmove(dst, (char*)src, len);
    return 0;
  }
}
    80002584:	70a2                	ld	ra,40(sp)
    80002586:	7402                	ld	s0,32(sp)
    80002588:	64e2                	ld	s1,24(sp)
    8000258a:	6942                	ld	s2,16(sp)
    8000258c:	69a2                	ld	s3,8(sp)
    8000258e:	6a02                	ld	s4,0(sp)
    80002590:	6145                	addi	sp,sp,48
    80002592:	8082                	ret
    memmove(dst, (char*)src, len);
    80002594:	000a061b          	sext.w	a2,s4
    80002598:	85ce                	mv	a1,s3
    8000259a:	854a                	mv	a0,s2
    8000259c:	ffffe097          	auipc	ra,0xffffe
    800025a0:	7f4080e7          	jalr	2036(ra) # 80000d90 <memmove>
    return 0;
    800025a4:	8526                	mv	a0,s1
    800025a6:	bff9                	j	80002584 <either_copyin+0x32>

00000000800025a8 <procdump>:
// Print a process listing to console.  For debugging.
// Runs when user types ^P on console.
// No lock to avoid wedging a stuck machine further.
void
procdump(void)
{
    800025a8:	715d                	addi	sp,sp,-80
    800025aa:	e486                	sd	ra,72(sp)
    800025ac:	e0a2                	sd	s0,64(sp)
    800025ae:	fc26                	sd	s1,56(sp)
    800025b0:	f84a                	sd	s2,48(sp)
    800025b2:	f44e                	sd	s3,40(sp)
    800025b4:	f052                	sd	s4,32(sp)
    800025b6:	ec56                	sd	s5,24(sp)
    800025b8:	e85a                	sd	s6,16(sp)
    800025ba:	e45e                	sd	s7,8(sp)
    800025bc:	0880                	addi	s0,sp,80
  [ZOMBIE]    "zombie"
  };
  struct proc *p;
  char *state;

  printf("\n");
    800025be:	00006517          	auipc	a0,0x6
    800025c2:	a5250513          	addi	a0,a0,-1454 # 80008010 <etext+0x10>
    800025c6:	ffffe097          	auipc	ra,0xffffe
    800025ca:	fe4080e7          	jalr	-28(ra) # 800005aa <printf>
  for(p = proc; p < &proc[NPROC]; p++){
    800025ce:	0000f497          	auipc	s1,0xf
    800025d2:	b7a48493          	addi	s1,s1,-1158 # 80011148 <proc+0x158>
    800025d6:	00014917          	auipc	s2,0x14
    800025da:	57290913          	addi	s2,s2,1394 # 80016b48 <bcache+0x140>
    if(p->state == UNUSED)
      continue;
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    800025de:	4b15                	li	s6,5
      state = states[p->state];
    else
      state = "???";
    800025e0:	00006997          	auipc	s3,0x6
    800025e4:	c8098993          	addi	s3,s3,-896 # 80008260 <etext+0x260>
    printf("%d %s %s", p->pid, state, p->name);
    800025e8:	00006a97          	auipc	s5,0x6
    800025ec:	c80a8a93          	addi	s5,s5,-896 # 80008268 <etext+0x268>
    printf("\n");
    800025f0:	00006a17          	auipc	s4,0x6
    800025f4:	a20a0a13          	addi	s4,s4,-1504 # 80008010 <etext+0x10>
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    800025f8:	00006b97          	auipc	s7,0x6
    800025fc:	1b8b8b93          	addi	s7,s7,440 # 800087b0 <states.0>
    80002600:	a00d                	j	80002622 <procdump+0x7a>
    printf("%d %s %s", p->pid, state, p->name);
    80002602:	ed86a583          	lw	a1,-296(a3)
    80002606:	8556                	mv	a0,s5
    80002608:	ffffe097          	auipc	ra,0xffffe
    8000260c:	fa2080e7          	jalr	-94(ra) # 800005aa <printf>
    printf("\n");
    80002610:	8552                	mv	a0,s4
    80002612:	ffffe097          	auipc	ra,0xffffe
    80002616:	f98080e7          	jalr	-104(ra) # 800005aa <printf>
  for(p = proc; p < &proc[NPROC]; p++){
    8000261a:	16848493          	addi	s1,s1,360
    8000261e:	03248263          	beq	s1,s2,80002642 <procdump+0x9a>
    if(p->state == UNUSED)
    80002622:	86a6                	mv	a3,s1
    80002624:	ec04a783          	lw	a5,-320(s1)
    80002628:	dbed                	beqz	a5,8000261a <procdump+0x72>
      state = "???";
    8000262a:	864e                	mv	a2,s3
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    8000262c:	fcfb6be3          	bltu	s6,a5,80002602 <procdump+0x5a>
    80002630:	02079713          	slli	a4,a5,0x20
    80002634:	01d75793          	srli	a5,a4,0x1d
    80002638:	97de                	add	a5,a5,s7
    8000263a:	6390                	ld	a2,0(a5)
    8000263c:	f279                	bnez	a2,80002602 <procdump+0x5a>
      state = "???";
    8000263e:	864e                	mv	a2,s3
    80002640:	b7c9                	j	80002602 <procdump+0x5a>
  }
}
    80002642:	60a6                	ld	ra,72(sp)
    80002644:	6406                	ld	s0,64(sp)
    80002646:	74e2                	ld	s1,56(sp)
    80002648:	7942                	ld	s2,48(sp)
    8000264a:	79a2                	ld	s3,40(sp)
    8000264c:	7a02                	ld	s4,32(sp)
    8000264e:	6ae2                	ld	s5,24(sp)
    80002650:	6b42                	ld	s6,16(sp)
    80002652:	6ba2                	ld	s7,8(sp)
    80002654:	6161                	addi	sp,sp,80
    80002656:	8082                	ret

0000000080002658 <swtch>:
    80002658:	00153023          	sd	ra,0(a0)
    8000265c:	00253423          	sd	sp,8(a0)
    80002660:	e900                	sd	s0,16(a0)
    80002662:	ed04                	sd	s1,24(a0)
    80002664:	03253023          	sd	s2,32(a0)
    80002668:	03353423          	sd	s3,40(a0)
    8000266c:	03453823          	sd	s4,48(a0)
    80002670:	03553c23          	sd	s5,56(a0)
    80002674:	05653023          	sd	s6,64(a0)
    80002678:	05753423          	sd	s7,72(a0)
    8000267c:	05853823          	sd	s8,80(a0)
    80002680:	05953c23          	sd	s9,88(a0)
    80002684:	07a53023          	sd	s10,96(a0)
    80002688:	07b53423          	sd	s11,104(a0)
    8000268c:	0005b083          	ld	ra,0(a1)
    80002690:	0085b103          	ld	sp,8(a1)
    80002694:	6980                	ld	s0,16(a1)
    80002696:	6d84                	ld	s1,24(a1)
    80002698:	0205b903          	ld	s2,32(a1)
    8000269c:	0285b983          	ld	s3,40(a1)
    800026a0:	0305ba03          	ld	s4,48(a1)
    800026a4:	0385ba83          	ld	s5,56(a1)
    800026a8:	0405bb03          	ld	s6,64(a1)
    800026ac:	0485bb83          	ld	s7,72(a1)
    800026b0:	0505bc03          	ld	s8,80(a1)
    800026b4:	0585bc83          	ld	s9,88(a1)
    800026b8:	0605bd03          	ld	s10,96(a1)
    800026bc:	0685bd83          	ld	s11,104(a1)
    800026c0:	8082                	ret

00000000800026c2 <trapinit>:

extern int devintr();

void
trapinit(void)
{
    800026c2:	1141                	addi	sp,sp,-16
    800026c4:	e406                	sd	ra,8(sp)
    800026c6:	e022                	sd	s0,0(sp)
    800026c8:	0800                	addi	s0,sp,16
  initlock(&tickslock, "time");
    800026ca:	00006597          	auipc	a1,0x6
    800026ce:	bde58593          	addi	a1,a1,-1058 # 800082a8 <etext+0x2a8>
    800026d2:	00014517          	auipc	a0,0x14
    800026d6:	31e50513          	addi	a0,a0,798 # 800169f0 <tickslock>
    800026da:	ffffe097          	auipc	ra,0xffffe
    800026de:	4ce080e7          	jalr	1230(ra) # 80000ba8 <initlock>
}
    800026e2:	60a2                	ld	ra,8(sp)
    800026e4:	6402                	ld	s0,0(sp)
    800026e6:	0141                	addi	sp,sp,16
    800026e8:	8082                	ret

00000000800026ea <trapinithart>:

// set up to take exceptions and traps while in the kernel.
void
trapinithart(void)
{
    800026ea:	1141                	addi	sp,sp,-16
    800026ec:	e422                	sd	s0,8(sp)
    800026ee:	0800                	addi	s0,sp,16
  asm volatile("csrw stvec, %0" : : "r" (x));
    800026f0:	00003797          	auipc	a5,0x3
    800026f4:	66078793          	addi	a5,a5,1632 # 80005d50 <kernelvec>
    800026f8:	10579073          	csrw	stvec,a5
  w_stvec((uint64)kernelvec);
}
    800026fc:	6422                	ld	s0,8(sp)
    800026fe:	0141                	addi	sp,sp,16
    80002700:	8082                	ret

0000000080002702 <usertrapret>:
//
// return to user space
//
void
usertrapret(void)
{
    80002702:	1141                	addi	sp,sp,-16
    80002704:	e406                	sd	ra,8(sp)
    80002706:	e022                	sd	s0,0(sp)
    80002708:	0800                	addi	s0,sp,16
  struct proc *p = myproc();
    8000270a:	fffff097          	auipc	ra,0xfffff
    8000270e:	340080e7          	jalr	832(ra) # 80001a4a <myproc>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002712:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    80002716:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80002718:	10079073          	csrw	sstatus,a5
  // kerneltrap() to usertrap(), so turn off interrupts until
  // we're back in user space, where usertrap() is correct.
  intr_off();

  // send syscalls, interrupts, and exceptions to uservec in trampoline.S
  uint64 trampoline_uservec = TRAMPOLINE + (uservec - trampoline);
    8000271c:	00005697          	auipc	a3,0x5
    80002720:	8e468693          	addi	a3,a3,-1820 # 80007000 <_trampoline>
    80002724:	00005717          	auipc	a4,0x5
    80002728:	8dc70713          	addi	a4,a4,-1828 # 80007000 <_trampoline>
    8000272c:	8f15                	sub	a4,a4,a3
    8000272e:	040007b7          	lui	a5,0x4000
    80002732:	17fd                	addi	a5,a5,-1 # 3ffffff <_entry-0x7c000001>
    80002734:	07b2                	slli	a5,a5,0xc
    80002736:	973e                	add	a4,a4,a5
  asm volatile("csrw stvec, %0" : : "r" (x));
    80002738:	10571073          	csrw	stvec,a4
  w_stvec(trampoline_uservec);

  // set up trapframe values that uservec will need when
  // the process next traps into the kernel.
  p->trapframe->kernel_satp = r_satp();         // kernel page table
    8000273c:	6d38                	ld	a4,88(a0)
  asm volatile("csrr %0, satp" : "=r" (x) );
    8000273e:	18002673          	csrr	a2,satp
    80002742:	e310                	sd	a2,0(a4)
  p->trapframe->kernel_sp = p->kstack + PGSIZE; // process's kernel stack
    80002744:	6d30                	ld	a2,88(a0)
    80002746:	6138                	ld	a4,64(a0)
    80002748:	6585                	lui	a1,0x1
    8000274a:	972e                	add	a4,a4,a1
    8000274c:	e618                	sd	a4,8(a2)
  p->trapframe->kernel_trap = (uint64)usertrap;
    8000274e:	6d38                	ld	a4,88(a0)
    80002750:	00000617          	auipc	a2,0x0
    80002754:	13860613          	addi	a2,a2,312 # 80002888 <usertrap>
    80002758:	eb10                	sd	a2,16(a4)
  p->trapframe->kernel_hartid = r_tp();         // hartid for cpuid()
    8000275a:	6d38                	ld	a4,88(a0)
  asm volatile("mv %0, tp" : "=r" (x) );
    8000275c:	8612                	mv	a2,tp
    8000275e:	f310                	sd	a2,32(a4)
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002760:	10002773          	csrr	a4,sstatus
  // set up the registers that trampoline.S's sret will use
  // to get to user space.
  
  // set S Previous Privilege mode to User.
  unsigned long x = r_sstatus();
  x &= ~SSTATUS_SPP; // clear SPP to 0 for user mode
    80002764:	eff77713          	andi	a4,a4,-257
  x |= SSTATUS_SPIE; // enable interrupts in user mode
    80002768:	02076713          	ori	a4,a4,32
  asm volatile("csrw sstatus, %0" : : "r" (x));
    8000276c:	10071073          	csrw	sstatus,a4
  w_sstatus(x);

  // set S Exception Program Counter to the saved user pc.
  w_sepc(p->trapframe->epc);
    80002770:	6d38                	ld	a4,88(a0)
  asm volatile("csrw sepc, %0" : : "r" (x));
    80002772:	6f18                	ld	a4,24(a4)
    80002774:	14171073          	csrw	sepc,a4

  // tell trampoline.S the user page table to switch to.
  uint64 satp = MAKE_SATP(p->pagetable);
    80002778:	6928                	ld	a0,80(a0)
    8000277a:	8131                	srli	a0,a0,0xc

  // jump to userret in trampoline.S at the top of memory, which 
  // switches to the user page table, restores user registers,
  // and switches to user mode with sret.
  uint64 trampoline_userret = TRAMPOLINE + (userret - trampoline);
    8000277c:	00005717          	auipc	a4,0x5
    80002780:	92070713          	addi	a4,a4,-1760 # 8000709c <userret>
    80002784:	8f15                	sub	a4,a4,a3
    80002786:	97ba                	add	a5,a5,a4
  ((void (*)(uint64))trampoline_userret)(satp);
    80002788:	577d                	li	a4,-1
    8000278a:	177e                	slli	a4,a4,0x3f
    8000278c:	8d59                	or	a0,a0,a4
    8000278e:	9782                	jalr	a5
}
    80002790:	60a2                	ld	ra,8(sp)
    80002792:	6402                	ld	s0,0(sp)
    80002794:	0141                	addi	sp,sp,16
    80002796:	8082                	ret

0000000080002798 <clockintr>:
  w_sstatus(sstatus);
}

void
clockintr()
{
    80002798:	1101                	addi	sp,sp,-32
    8000279a:	ec06                	sd	ra,24(sp)
    8000279c:	e822                	sd	s0,16(sp)
    8000279e:	e426                	sd	s1,8(sp)
    800027a0:	1000                	addi	s0,sp,32
  acquire(&tickslock);
    800027a2:	00014497          	auipc	s1,0x14
    800027a6:	24e48493          	addi	s1,s1,590 # 800169f0 <tickslock>
    800027aa:	8526                	mv	a0,s1
    800027ac:	ffffe097          	auipc	ra,0xffffe
    800027b0:	48c080e7          	jalr	1164(ra) # 80000c38 <acquire>
  ticks++;
    800027b4:	00006517          	auipc	a0,0x6
    800027b8:	19c50513          	addi	a0,a0,412 # 80008950 <ticks>
    800027bc:	411c                	lw	a5,0(a0)
    800027be:	2785                	addiw	a5,a5,1
    800027c0:	c11c                	sw	a5,0(a0)
  wakeup(&ticks);
    800027c2:	00000097          	auipc	ra,0x0
    800027c6:	996080e7          	jalr	-1642(ra) # 80002158 <wakeup>
  release(&tickslock);
    800027ca:	8526                	mv	a0,s1
    800027cc:	ffffe097          	auipc	ra,0xffffe
    800027d0:	520080e7          	jalr	1312(ra) # 80000cec <release>
}
    800027d4:	60e2                	ld	ra,24(sp)
    800027d6:	6442                	ld	s0,16(sp)
    800027d8:	64a2                	ld	s1,8(sp)
    800027da:	6105                	addi	sp,sp,32
    800027dc:	8082                	ret

00000000800027de <devintr>:
  asm volatile("csrr %0, scause" : "=r" (x) );
    800027de:	142027f3          	csrr	a5,scause
    // the SSIP bit in sip.
    w_sip(r_sip() & ~2);

    return 2;
  } else {
    return 0;
    800027e2:	4501                	li	a0,0
  if((scause & 0x8000000000000000L) &&
    800027e4:	0a07d163          	bgez	a5,80002886 <devintr+0xa8>
{
    800027e8:	1101                	addi	sp,sp,-32
    800027ea:	ec06                	sd	ra,24(sp)
    800027ec:	e822                	sd	s0,16(sp)
    800027ee:	1000                	addi	s0,sp,32
     (scause & 0xff) == 9){
    800027f0:	0ff7f713          	zext.b	a4,a5
  if((scause & 0x8000000000000000L) &&
    800027f4:	46a5                	li	a3,9
    800027f6:	00d70c63          	beq	a4,a3,8000280e <devintr+0x30>
  } else if(scause == 0x8000000000000001L){
    800027fa:	577d                	li	a4,-1
    800027fc:	177e                	slli	a4,a4,0x3f
    800027fe:	0705                	addi	a4,a4,1
    return 0;
    80002800:	4501                	li	a0,0
  } else if(scause == 0x8000000000000001L){
    80002802:	06e78163          	beq	a5,a4,80002864 <devintr+0x86>
  }
}
    80002806:	60e2                	ld	ra,24(sp)
    80002808:	6442                	ld	s0,16(sp)
    8000280a:	6105                	addi	sp,sp,32
    8000280c:	8082                	ret
    8000280e:	e426                	sd	s1,8(sp)
    int irq = plic_claim();
    80002810:	00003097          	auipc	ra,0x3
    80002814:	64c080e7          	jalr	1612(ra) # 80005e5c <plic_claim>
    80002818:	84aa                	mv	s1,a0
    if(irq == UART0_IRQ){
    8000281a:	47a9                	li	a5,10
    8000281c:	00f50963          	beq	a0,a5,8000282e <devintr+0x50>
    } else if(irq == VIRTIO0_IRQ){
    80002820:	4785                	li	a5,1
    80002822:	00f50b63          	beq	a0,a5,80002838 <devintr+0x5a>
    return 1;
    80002826:	4505                	li	a0,1
    } else if(irq){
    80002828:	ec89                	bnez	s1,80002842 <devintr+0x64>
    8000282a:	64a2                	ld	s1,8(sp)
    8000282c:	bfe9                	j	80002806 <devintr+0x28>
      uartintr();
    8000282e:	ffffe097          	auipc	ra,0xffffe
    80002832:	1cc080e7          	jalr	460(ra) # 800009fa <uartintr>
    if(irq)
    80002836:	a839                	j	80002854 <devintr+0x76>
      virtio_disk_intr();
    80002838:	00004097          	auipc	ra,0x4
    8000283c:	b4e080e7          	jalr	-1202(ra) # 80006386 <virtio_disk_intr>
    if(irq)
    80002840:	a811                	j	80002854 <devintr+0x76>
      printf("unexpected interrupt irq=%d\n", irq);
    80002842:	85a6                	mv	a1,s1
    80002844:	00006517          	auipc	a0,0x6
    80002848:	a6c50513          	addi	a0,a0,-1428 # 800082b0 <etext+0x2b0>
    8000284c:	ffffe097          	auipc	ra,0xffffe
    80002850:	d5e080e7          	jalr	-674(ra) # 800005aa <printf>
      plic_complete(irq);
    80002854:	8526                	mv	a0,s1
    80002856:	00003097          	auipc	ra,0x3
    8000285a:	62a080e7          	jalr	1578(ra) # 80005e80 <plic_complete>
    return 1;
    8000285e:	4505                	li	a0,1
    80002860:	64a2                	ld	s1,8(sp)
    80002862:	b755                	j	80002806 <devintr+0x28>
    if(cpuid() == 0){
    80002864:	fffff097          	auipc	ra,0xfffff
    80002868:	1ba080e7          	jalr	442(ra) # 80001a1e <cpuid>
    8000286c:	c901                	beqz	a0,8000287c <devintr+0x9e>
  asm volatile("csrr %0, sip" : "=r" (x) );
    8000286e:	144027f3          	csrr	a5,sip
    w_sip(r_sip() & ~2);
    80002872:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sip, %0" : : "r" (x));
    80002874:	14479073          	csrw	sip,a5
    return 2;
    80002878:	4509                	li	a0,2
    8000287a:	b771                	j	80002806 <devintr+0x28>
      clockintr();
    8000287c:	00000097          	auipc	ra,0x0
    80002880:	f1c080e7          	jalr	-228(ra) # 80002798 <clockintr>
    80002884:	b7ed                	j	8000286e <devintr+0x90>
}
    80002886:	8082                	ret

0000000080002888 <usertrap>:
{
    80002888:	1101                	addi	sp,sp,-32
    8000288a:	ec06                	sd	ra,24(sp)
    8000288c:	e822                	sd	s0,16(sp)
    8000288e:	e426                	sd	s1,8(sp)
    80002890:	e04a                	sd	s2,0(sp)
    80002892:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002894:	100027f3          	csrr	a5,sstatus
  if((r_sstatus() & SSTATUS_SPP) != 0)
    80002898:	1007f793          	andi	a5,a5,256
    8000289c:	e3b1                	bnez	a5,800028e0 <usertrap+0x58>
  asm volatile("csrw stvec, %0" : : "r" (x));
    8000289e:	00003797          	auipc	a5,0x3
    800028a2:	4b278793          	addi	a5,a5,1202 # 80005d50 <kernelvec>
    800028a6:	10579073          	csrw	stvec,a5
  struct proc *p = myproc();
    800028aa:	fffff097          	auipc	ra,0xfffff
    800028ae:	1a0080e7          	jalr	416(ra) # 80001a4a <myproc>
    800028b2:	84aa                	mv	s1,a0
  p->trapframe->epc = r_sepc();
    800028b4:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, sepc" : "=r" (x) );
    800028b6:	14102773          	csrr	a4,sepc
    800028ba:	ef98                	sd	a4,24(a5)
  asm volatile("csrr %0, scause" : "=r" (x) );
    800028bc:	14202773          	csrr	a4,scause
  if(r_scause() == 8){
    800028c0:	47a1                	li	a5,8
    800028c2:	02f70763          	beq	a4,a5,800028f0 <usertrap+0x68>
  } else if((which_dev = devintr()) != 0){
    800028c6:	00000097          	auipc	ra,0x0
    800028ca:	f18080e7          	jalr	-232(ra) # 800027de <devintr>
    800028ce:	892a                	mv	s2,a0
    800028d0:	c151                	beqz	a0,80002954 <usertrap+0xcc>
  if(killed(p))
    800028d2:	8526                	mv	a0,s1
    800028d4:	00000097          	auipc	ra,0x0
    800028d8:	ac8080e7          	jalr	-1336(ra) # 8000239c <killed>
    800028dc:	c929                	beqz	a0,8000292e <usertrap+0xa6>
    800028de:	a099                	j	80002924 <usertrap+0x9c>
    panic("usertrap: not from user mode");
    800028e0:	00006517          	auipc	a0,0x6
    800028e4:	9f050513          	addi	a0,a0,-1552 # 800082d0 <etext+0x2d0>
    800028e8:	ffffe097          	auipc	ra,0xffffe
    800028ec:	c78080e7          	jalr	-904(ra) # 80000560 <panic>
    if(killed(p))
    800028f0:	00000097          	auipc	ra,0x0
    800028f4:	aac080e7          	jalr	-1364(ra) # 8000239c <killed>
    800028f8:	e921                	bnez	a0,80002948 <usertrap+0xc0>
    p->trapframe->epc += 4;
    800028fa:	6cb8                	ld	a4,88(s1)
    800028fc:	6f1c                	ld	a5,24(a4)
    800028fe:	0791                	addi	a5,a5,4
    80002900:	ef1c                	sd	a5,24(a4)
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002902:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80002906:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    8000290a:	10079073          	csrw	sstatus,a5
    syscall();
    8000290e:	00000097          	auipc	ra,0x0
    80002912:	2d4080e7          	jalr	724(ra) # 80002be2 <syscall>
  if(killed(p))
    80002916:	8526                	mv	a0,s1
    80002918:	00000097          	auipc	ra,0x0
    8000291c:	a84080e7          	jalr	-1404(ra) # 8000239c <killed>
    80002920:	c911                	beqz	a0,80002934 <usertrap+0xac>
    80002922:	4901                	li	s2,0
    exit(-1);
    80002924:	557d                	li	a0,-1
    80002926:	00000097          	auipc	ra,0x0
    8000292a:	902080e7          	jalr	-1790(ra) # 80002228 <exit>
  if(which_dev == 2)
    8000292e:	4789                	li	a5,2
    80002930:	04f90f63          	beq	s2,a5,8000298e <usertrap+0x106>
  usertrapret();
    80002934:	00000097          	auipc	ra,0x0
    80002938:	dce080e7          	jalr	-562(ra) # 80002702 <usertrapret>
}
    8000293c:	60e2                	ld	ra,24(sp)
    8000293e:	6442                	ld	s0,16(sp)
    80002940:	64a2                	ld	s1,8(sp)
    80002942:	6902                	ld	s2,0(sp)
    80002944:	6105                	addi	sp,sp,32
    80002946:	8082                	ret
      exit(-1);
    80002948:	557d                	li	a0,-1
    8000294a:	00000097          	auipc	ra,0x0
    8000294e:	8de080e7          	jalr	-1826(ra) # 80002228 <exit>
    80002952:	b765                	j	800028fa <usertrap+0x72>
  asm volatile("csrr %0, scause" : "=r" (x) );
    80002954:	142025f3          	csrr	a1,scause
    printf("usertrap(): unexpected scause %p pid=%d\n", r_scause(), p->pid);
    80002958:	5890                	lw	a2,48(s1)
    8000295a:	00006517          	auipc	a0,0x6
    8000295e:	99650513          	addi	a0,a0,-1642 # 800082f0 <etext+0x2f0>
    80002962:	ffffe097          	auipc	ra,0xffffe
    80002966:	c48080e7          	jalr	-952(ra) # 800005aa <printf>
  asm volatile("csrr %0, sepc" : "=r" (x) );
    8000296a:	141025f3          	csrr	a1,sepc
  asm volatile("csrr %0, stval" : "=r" (x) );
    8000296e:	14302673          	csrr	a2,stval
    printf("            sepc=%p stval=%p\n", r_sepc(), r_stval());
    80002972:	00006517          	auipc	a0,0x6
    80002976:	9ae50513          	addi	a0,a0,-1618 # 80008320 <etext+0x320>
    8000297a:	ffffe097          	auipc	ra,0xffffe
    8000297e:	c30080e7          	jalr	-976(ra) # 800005aa <printf>
    setkilled(p);
    80002982:	8526                	mv	a0,s1
    80002984:	00000097          	auipc	ra,0x0
    80002988:	9ec080e7          	jalr	-1556(ra) # 80002370 <setkilled>
    8000298c:	b769                	j	80002916 <usertrap+0x8e>
    yield();
    8000298e:	fffff097          	auipc	ra,0xfffff
    80002992:	72a080e7          	jalr	1834(ra) # 800020b8 <yield>
    80002996:	bf79                	j	80002934 <usertrap+0xac>

0000000080002998 <kerneltrap>:
{
    80002998:	7179                	addi	sp,sp,-48
    8000299a:	f406                	sd	ra,40(sp)
    8000299c:	f022                	sd	s0,32(sp)
    8000299e:	ec26                	sd	s1,24(sp)
    800029a0:	e84a                	sd	s2,16(sp)
    800029a2:	e44e                	sd	s3,8(sp)
    800029a4:	1800                	addi	s0,sp,48
  asm volatile("csrr %0, sepc" : "=r" (x) );
    800029a6:	14102973          	csrr	s2,sepc
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800029aa:	100024f3          	csrr	s1,sstatus
  asm volatile("csrr %0, scause" : "=r" (x) );
    800029ae:	142029f3          	csrr	s3,scause
  if((sstatus & SSTATUS_SPP) == 0)
    800029b2:	1004f793          	andi	a5,s1,256
    800029b6:	cb85                	beqz	a5,800029e6 <kerneltrap+0x4e>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800029b8:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    800029bc:	8b89                	andi	a5,a5,2
  if(intr_get() != 0)
    800029be:	ef85                	bnez	a5,800029f6 <kerneltrap+0x5e>
  if((which_dev = devintr()) == 0){
    800029c0:	00000097          	auipc	ra,0x0
    800029c4:	e1e080e7          	jalr	-482(ra) # 800027de <devintr>
    800029c8:	cd1d                	beqz	a0,80002a06 <kerneltrap+0x6e>
  if(which_dev == 2 && myproc() != 0 && myproc()->state == RUNNING)
    800029ca:	4789                	li	a5,2
    800029cc:	06f50a63          	beq	a0,a5,80002a40 <kerneltrap+0xa8>
  asm volatile("csrw sepc, %0" : : "r" (x));
    800029d0:	14191073          	csrw	sepc,s2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    800029d4:	10049073          	csrw	sstatus,s1
}
    800029d8:	70a2                	ld	ra,40(sp)
    800029da:	7402                	ld	s0,32(sp)
    800029dc:	64e2                	ld	s1,24(sp)
    800029de:	6942                	ld	s2,16(sp)
    800029e0:	69a2                	ld	s3,8(sp)
    800029e2:	6145                	addi	sp,sp,48
    800029e4:	8082                	ret
    panic("kerneltrap: not from supervisor mode");
    800029e6:	00006517          	auipc	a0,0x6
    800029ea:	95a50513          	addi	a0,a0,-1702 # 80008340 <etext+0x340>
    800029ee:	ffffe097          	auipc	ra,0xffffe
    800029f2:	b72080e7          	jalr	-1166(ra) # 80000560 <panic>
    panic("kerneltrap: interrupts enabled");
    800029f6:	00006517          	auipc	a0,0x6
    800029fa:	97250513          	addi	a0,a0,-1678 # 80008368 <etext+0x368>
    800029fe:	ffffe097          	auipc	ra,0xffffe
    80002a02:	b62080e7          	jalr	-1182(ra) # 80000560 <panic>
    printf("scause %p\n", scause);
    80002a06:	85ce                	mv	a1,s3
    80002a08:	00006517          	auipc	a0,0x6
    80002a0c:	98050513          	addi	a0,a0,-1664 # 80008388 <etext+0x388>
    80002a10:	ffffe097          	auipc	ra,0xffffe
    80002a14:	b9a080e7          	jalr	-1126(ra) # 800005aa <printf>
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80002a18:	141025f3          	csrr	a1,sepc
  asm volatile("csrr %0, stval" : "=r" (x) );
    80002a1c:	14302673          	csrr	a2,stval
    printf("sepc=%p stval=%p\n", r_sepc(), r_stval());
    80002a20:	00006517          	auipc	a0,0x6
    80002a24:	97850513          	addi	a0,a0,-1672 # 80008398 <etext+0x398>
    80002a28:	ffffe097          	auipc	ra,0xffffe
    80002a2c:	b82080e7          	jalr	-1150(ra) # 800005aa <printf>
    panic("kerneltrap");
    80002a30:	00006517          	auipc	a0,0x6
    80002a34:	98050513          	addi	a0,a0,-1664 # 800083b0 <etext+0x3b0>
    80002a38:	ffffe097          	auipc	ra,0xffffe
    80002a3c:	b28080e7          	jalr	-1240(ra) # 80000560 <panic>
  if(which_dev == 2 && myproc() != 0 && myproc()->state == RUNNING)
    80002a40:	fffff097          	auipc	ra,0xfffff
    80002a44:	00a080e7          	jalr	10(ra) # 80001a4a <myproc>
    80002a48:	d541                	beqz	a0,800029d0 <kerneltrap+0x38>
    80002a4a:	fffff097          	auipc	ra,0xfffff
    80002a4e:	000080e7          	jalr	ra # 80001a4a <myproc>
    80002a52:	4d18                	lw	a4,24(a0)
    80002a54:	4791                	li	a5,4
    80002a56:	f6f71de3          	bne	a4,a5,800029d0 <kerneltrap+0x38>
    yield();
    80002a5a:	fffff097          	auipc	ra,0xfffff
    80002a5e:	65e080e7          	jalr	1630(ra) # 800020b8 <yield>
    80002a62:	b7bd                	j	800029d0 <kerneltrap+0x38>

0000000080002a64 <argraw>:
  return strlen(buf);
}

static uint64
argraw(int n)
{
    80002a64:	1101                	addi	sp,sp,-32
    80002a66:	ec06                	sd	ra,24(sp)
    80002a68:	e822                	sd	s0,16(sp)
    80002a6a:	e426                	sd	s1,8(sp)
    80002a6c:	1000                	addi	s0,sp,32
    80002a6e:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80002a70:	fffff097          	auipc	ra,0xfffff
    80002a74:	fda080e7          	jalr	-38(ra) # 80001a4a <myproc>
  switch (n) {
    80002a78:	4795                	li	a5,5
    80002a7a:	0497e163          	bltu	a5,s1,80002abc <argraw+0x58>
    80002a7e:	048a                	slli	s1,s1,0x2
    80002a80:	00006717          	auipc	a4,0x6
    80002a84:	d6070713          	addi	a4,a4,-672 # 800087e0 <states.0+0x30>
    80002a88:	94ba                	add	s1,s1,a4
    80002a8a:	409c                	lw	a5,0(s1)
    80002a8c:	97ba                	add	a5,a5,a4
    80002a8e:	8782                	jr	a5
  case 0:
    return p->trapframe->a0;
    80002a90:	6d3c                	ld	a5,88(a0)
    80002a92:	7ba8                	ld	a0,112(a5)
  case 5:
    return p->trapframe->a5;
  }
  panic("argraw");
  return -1;
}
    80002a94:	60e2                	ld	ra,24(sp)
    80002a96:	6442                	ld	s0,16(sp)
    80002a98:	64a2                	ld	s1,8(sp)
    80002a9a:	6105                	addi	sp,sp,32
    80002a9c:	8082                	ret
    return p->trapframe->a1;
    80002a9e:	6d3c                	ld	a5,88(a0)
    80002aa0:	7fa8                	ld	a0,120(a5)
    80002aa2:	bfcd                	j	80002a94 <argraw+0x30>
    return p->trapframe->a2;
    80002aa4:	6d3c                	ld	a5,88(a0)
    80002aa6:	63c8                	ld	a0,128(a5)
    80002aa8:	b7f5                	j	80002a94 <argraw+0x30>
    return p->trapframe->a3;
    80002aaa:	6d3c                	ld	a5,88(a0)
    80002aac:	67c8                	ld	a0,136(a5)
    80002aae:	b7dd                	j	80002a94 <argraw+0x30>
    return p->trapframe->a4;
    80002ab0:	6d3c                	ld	a5,88(a0)
    80002ab2:	6bc8                	ld	a0,144(a5)
    80002ab4:	b7c5                	j	80002a94 <argraw+0x30>
    return p->trapframe->a5;
    80002ab6:	6d3c                	ld	a5,88(a0)
    80002ab8:	6fc8                	ld	a0,152(a5)
    80002aba:	bfe9                	j	80002a94 <argraw+0x30>
  panic("argraw");
    80002abc:	00006517          	auipc	a0,0x6
    80002ac0:	90450513          	addi	a0,a0,-1788 # 800083c0 <etext+0x3c0>
    80002ac4:	ffffe097          	auipc	ra,0xffffe
    80002ac8:	a9c080e7          	jalr	-1380(ra) # 80000560 <panic>

0000000080002acc <fetchaddr>:
{
    80002acc:	1101                	addi	sp,sp,-32
    80002ace:	ec06                	sd	ra,24(sp)
    80002ad0:	e822                	sd	s0,16(sp)
    80002ad2:	e426                	sd	s1,8(sp)
    80002ad4:	e04a                	sd	s2,0(sp)
    80002ad6:	1000                	addi	s0,sp,32
    80002ad8:	84aa                	mv	s1,a0
    80002ada:	892e                	mv	s2,a1
  struct proc *p = myproc();
    80002adc:	fffff097          	auipc	ra,0xfffff
    80002ae0:	f6e080e7          	jalr	-146(ra) # 80001a4a <myproc>
  if(addr >= p->sz || addr+sizeof(uint64) > p->sz) // both tests needed, in case of overflow
    80002ae4:	653c                	ld	a5,72(a0)
    80002ae6:	02f4f863          	bgeu	s1,a5,80002b16 <fetchaddr+0x4a>
    80002aea:	00848713          	addi	a4,s1,8
    80002aee:	02e7e663          	bltu	a5,a4,80002b1a <fetchaddr+0x4e>
  if(copyin(p->pagetable, (char *)ip, addr, sizeof(*ip)) != 0)
    80002af2:	46a1                	li	a3,8
    80002af4:	8626                	mv	a2,s1
    80002af6:	85ca                	mv	a1,s2
    80002af8:	6928                	ld	a0,80(a0)
    80002afa:	fffff097          	auipc	ra,0xfffff
    80002afe:	c74080e7          	jalr	-908(ra) # 8000176e <copyin>
    80002b02:	00a03533          	snez	a0,a0
    80002b06:	40a00533          	neg	a0,a0
}
    80002b0a:	60e2                	ld	ra,24(sp)
    80002b0c:	6442                	ld	s0,16(sp)
    80002b0e:	64a2                	ld	s1,8(sp)
    80002b10:	6902                	ld	s2,0(sp)
    80002b12:	6105                	addi	sp,sp,32
    80002b14:	8082                	ret
    return -1;
    80002b16:	557d                	li	a0,-1
    80002b18:	bfcd                	j	80002b0a <fetchaddr+0x3e>
    80002b1a:	557d                	li	a0,-1
    80002b1c:	b7fd                	j	80002b0a <fetchaddr+0x3e>

0000000080002b1e <fetchstr>:
{
    80002b1e:	7179                	addi	sp,sp,-48
    80002b20:	f406                	sd	ra,40(sp)
    80002b22:	f022                	sd	s0,32(sp)
    80002b24:	ec26                	sd	s1,24(sp)
    80002b26:	e84a                	sd	s2,16(sp)
    80002b28:	e44e                	sd	s3,8(sp)
    80002b2a:	1800                	addi	s0,sp,48
    80002b2c:	892a                	mv	s2,a0
    80002b2e:	84ae                	mv	s1,a1
    80002b30:	89b2                	mv	s3,a2
  struct proc *p = myproc();
    80002b32:	fffff097          	auipc	ra,0xfffff
    80002b36:	f18080e7          	jalr	-232(ra) # 80001a4a <myproc>
  if(copyinstr(p->pagetable, buf, addr, max) < 0)
    80002b3a:	86ce                	mv	a3,s3
    80002b3c:	864a                	mv	a2,s2
    80002b3e:	85a6                	mv	a1,s1
    80002b40:	6928                	ld	a0,80(a0)
    80002b42:	fffff097          	auipc	ra,0xfffff
    80002b46:	cba080e7          	jalr	-838(ra) # 800017fc <copyinstr>
    80002b4a:	00054e63          	bltz	a0,80002b66 <fetchstr+0x48>
  return strlen(buf);
    80002b4e:	8526                	mv	a0,s1
    80002b50:	ffffe097          	auipc	ra,0xffffe
    80002b54:	358080e7          	jalr	856(ra) # 80000ea8 <strlen>
}
    80002b58:	70a2                	ld	ra,40(sp)
    80002b5a:	7402                	ld	s0,32(sp)
    80002b5c:	64e2                	ld	s1,24(sp)
    80002b5e:	6942                	ld	s2,16(sp)
    80002b60:	69a2                	ld	s3,8(sp)
    80002b62:	6145                	addi	sp,sp,48
    80002b64:	8082                	ret
    return -1;
    80002b66:	557d                	li	a0,-1
    80002b68:	bfc5                	j	80002b58 <fetchstr+0x3a>

0000000080002b6a <argint>:

// Fetch the nth 32-bit system call argument.
void
argint(int n, int *ip)
{
    80002b6a:	1101                	addi	sp,sp,-32
    80002b6c:	ec06                	sd	ra,24(sp)
    80002b6e:	e822                	sd	s0,16(sp)
    80002b70:	e426                	sd	s1,8(sp)
    80002b72:	1000                	addi	s0,sp,32
    80002b74:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80002b76:	00000097          	auipc	ra,0x0
    80002b7a:	eee080e7          	jalr	-274(ra) # 80002a64 <argraw>
    80002b7e:	c088                	sw	a0,0(s1)
}
    80002b80:	60e2                	ld	ra,24(sp)
    80002b82:	6442                	ld	s0,16(sp)
    80002b84:	64a2                	ld	s1,8(sp)
    80002b86:	6105                	addi	sp,sp,32
    80002b88:	8082                	ret

0000000080002b8a <argaddr>:
// Retrieve an argument as a pointer.
// Doesn't check for legality, since
// copyin/copyout will do that.
void
argaddr(int n, uint64 *ip)
{
    80002b8a:	1101                	addi	sp,sp,-32
    80002b8c:	ec06                	sd	ra,24(sp)
    80002b8e:	e822                	sd	s0,16(sp)
    80002b90:	e426                	sd	s1,8(sp)
    80002b92:	1000                	addi	s0,sp,32
    80002b94:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80002b96:	00000097          	auipc	ra,0x0
    80002b9a:	ece080e7          	jalr	-306(ra) # 80002a64 <argraw>
    80002b9e:	e088                	sd	a0,0(s1)
}
    80002ba0:	60e2                	ld	ra,24(sp)
    80002ba2:	6442                	ld	s0,16(sp)
    80002ba4:	64a2                	ld	s1,8(sp)
    80002ba6:	6105                	addi	sp,sp,32
    80002ba8:	8082                	ret

0000000080002baa <argstr>:
// Fetch the nth word-sized system call argument as a null-terminated string.
// Copies into buf, at most max.
// Returns string length if OK (including nul), -1 if error.
int
argstr(int n, char *buf, int max)
{
    80002baa:	7179                	addi	sp,sp,-48
    80002bac:	f406                	sd	ra,40(sp)
    80002bae:	f022                	sd	s0,32(sp)
    80002bb0:	ec26                	sd	s1,24(sp)
    80002bb2:	e84a                	sd	s2,16(sp)
    80002bb4:	1800                	addi	s0,sp,48
    80002bb6:	84ae                	mv	s1,a1
    80002bb8:	8932                	mv	s2,a2
  uint64 addr;
  argaddr(n, &addr);
    80002bba:	fd840593          	addi	a1,s0,-40
    80002bbe:	00000097          	auipc	ra,0x0
    80002bc2:	fcc080e7          	jalr	-52(ra) # 80002b8a <argaddr>
  return fetchstr(addr, buf, max);
    80002bc6:	864a                	mv	a2,s2
    80002bc8:	85a6                	mv	a1,s1
    80002bca:	fd843503          	ld	a0,-40(s0)
    80002bce:	00000097          	auipc	ra,0x0
    80002bd2:	f50080e7          	jalr	-176(ra) # 80002b1e <fetchstr>
}
    80002bd6:	70a2                	ld	ra,40(sp)
    80002bd8:	7402                	ld	s0,32(sp)
    80002bda:	64e2                	ld	s1,24(sp)
    80002bdc:	6942                	ld	s2,16(sp)
    80002bde:	6145                	addi	sp,sp,48
    80002be0:	8082                	ret

0000000080002be2 <syscall>:
[SYS_sem_down]    sys_sem_down,
};

void
syscall(void)
{
    80002be2:	1101                	addi	sp,sp,-32
    80002be4:	ec06                	sd	ra,24(sp)
    80002be6:	e822                	sd	s0,16(sp)
    80002be8:	e426                	sd	s1,8(sp)
    80002bea:	e04a                	sd	s2,0(sp)
    80002bec:	1000                	addi	s0,sp,32
  int num;
  struct proc *p = myproc();
    80002bee:	fffff097          	auipc	ra,0xfffff
    80002bf2:	e5c080e7          	jalr	-420(ra) # 80001a4a <myproc>
    80002bf6:	84aa                	mv	s1,a0

  num = p->trapframe->a7;
    80002bf8:	05853903          	ld	s2,88(a0)
    80002bfc:	0a893783          	ld	a5,168(s2)
    80002c00:	0007869b          	sext.w	a3,a5
  if(num > 0 && num < NELEM(syscalls) && syscalls[num]) {
    80002c04:	37fd                	addiw	a5,a5,-1
    80002c06:	4761                	li	a4,24
    80002c08:	00f76f63          	bltu	a4,a5,80002c26 <syscall+0x44>
    80002c0c:	00369713          	slli	a4,a3,0x3
    80002c10:	00006797          	auipc	a5,0x6
    80002c14:	be878793          	addi	a5,a5,-1048 # 800087f8 <syscalls>
    80002c18:	97ba                	add	a5,a5,a4
    80002c1a:	639c                	ld	a5,0(a5)
    80002c1c:	c789                	beqz	a5,80002c26 <syscall+0x44>
    // Use num to lookup the system call function for num, call it,
    // and store its return value in p->trapframe->a0
    p->trapframe->a0 = syscalls[num]();
    80002c1e:	9782                	jalr	a5
    80002c20:	06a93823          	sd	a0,112(s2)
    80002c24:	a839                	j	80002c42 <syscall+0x60>
  } else {
    printf("%d %s: unknown sys call %d\n",
    80002c26:	15848613          	addi	a2,s1,344
    80002c2a:	588c                	lw	a1,48(s1)
    80002c2c:	00005517          	auipc	a0,0x5
    80002c30:	79c50513          	addi	a0,a0,1948 # 800083c8 <etext+0x3c8>
    80002c34:	ffffe097          	auipc	ra,0xffffe
    80002c38:	976080e7          	jalr	-1674(ra) # 800005aa <printf>
            p->pid, p->name, num);
    p->trapframe->a0 = -1;
    80002c3c:	6cbc                	ld	a5,88(s1)
    80002c3e:	577d                	li	a4,-1
    80002c40:	fbb8                	sd	a4,112(a5)
  }
}
    80002c42:	60e2                	ld	ra,24(sp)
    80002c44:	6442                	ld	s0,16(sp)
    80002c46:	64a2                	ld	s1,8(sp)
    80002c48:	6902                	ld	s2,0(sp)
    80002c4a:	6105                	addi	sp,sp,32
    80002c4c:	8082                	ret

0000000080002c4e <sys_exit>:
#include "spinlock.h"
#include "proc.h"

uint64
sys_exit(void)
{
    80002c4e:	1101                	addi	sp,sp,-32
    80002c50:	ec06                	sd	ra,24(sp)
    80002c52:	e822                	sd	s0,16(sp)
    80002c54:	1000                	addi	s0,sp,32
  int n;
  argint(0, &n);
    80002c56:	fec40593          	addi	a1,s0,-20
    80002c5a:	4501                	li	a0,0
    80002c5c:	00000097          	auipc	ra,0x0
    80002c60:	f0e080e7          	jalr	-242(ra) # 80002b6a <argint>
  exit(n);
    80002c64:	fec42503          	lw	a0,-20(s0)
    80002c68:	fffff097          	auipc	ra,0xfffff
    80002c6c:	5c0080e7          	jalr	1472(ra) # 80002228 <exit>
  return 0;  // not reached
}
    80002c70:	4501                	li	a0,0
    80002c72:	60e2                	ld	ra,24(sp)
    80002c74:	6442                	ld	s0,16(sp)
    80002c76:	6105                	addi	sp,sp,32
    80002c78:	8082                	ret

0000000080002c7a <sys_getpid>:

uint64
sys_getpid(void)
{
    80002c7a:	1141                	addi	sp,sp,-16
    80002c7c:	e406                	sd	ra,8(sp)
    80002c7e:	e022                	sd	s0,0(sp)
    80002c80:	0800                	addi	s0,sp,16
  return myproc()->pid;
    80002c82:	fffff097          	auipc	ra,0xfffff
    80002c86:	dc8080e7          	jalr	-568(ra) # 80001a4a <myproc>
}
    80002c8a:	5908                	lw	a0,48(a0)
    80002c8c:	60a2                	ld	ra,8(sp)
    80002c8e:	6402                	ld	s0,0(sp)
    80002c90:	0141                	addi	sp,sp,16
    80002c92:	8082                	ret

0000000080002c94 <sys_fork>:

uint64
sys_fork(void)
{
    80002c94:	1141                	addi	sp,sp,-16
    80002c96:	e406                	sd	ra,8(sp)
    80002c98:	e022                	sd	s0,0(sp)
    80002c9a:	0800                	addi	s0,sp,16
  return fork();
    80002c9c:	fffff097          	auipc	ra,0xfffff
    80002ca0:	164080e7          	jalr	356(ra) # 80001e00 <fork>
}
    80002ca4:	60a2                	ld	ra,8(sp)
    80002ca6:	6402                	ld	s0,0(sp)
    80002ca8:	0141                	addi	sp,sp,16
    80002caa:	8082                	ret

0000000080002cac <sys_wait>:

uint64
sys_wait(void)
{
    80002cac:	1101                	addi	sp,sp,-32
    80002cae:	ec06                	sd	ra,24(sp)
    80002cb0:	e822                	sd	s0,16(sp)
    80002cb2:	1000                	addi	s0,sp,32
  uint64 p;
  argaddr(0, &p);
    80002cb4:	fe840593          	addi	a1,s0,-24
    80002cb8:	4501                	li	a0,0
    80002cba:	00000097          	auipc	ra,0x0
    80002cbe:	ed0080e7          	jalr	-304(ra) # 80002b8a <argaddr>
  return wait(p);
    80002cc2:	fe843503          	ld	a0,-24(s0)
    80002cc6:	fffff097          	auipc	ra,0xfffff
    80002cca:	708080e7          	jalr	1800(ra) # 800023ce <wait>
}
    80002cce:	60e2                	ld	ra,24(sp)
    80002cd0:	6442                	ld	s0,16(sp)
    80002cd2:	6105                	addi	sp,sp,32
    80002cd4:	8082                	ret

0000000080002cd6 <sys_sbrk>:

uint64
sys_sbrk(void)
{
    80002cd6:	7179                	addi	sp,sp,-48
    80002cd8:	f406                	sd	ra,40(sp)
    80002cda:	f022                	sd	s0,32(sp)
    80002cdc:	ec26                	sd	s1,24(sp)
    80002cde:	1800                	addi	s0,sp,48
  uint64 addr;
  int n;

  argint(0, &n);
    80002ce0:	fdc40593          	addi	a1,s0,-36
    80002ce4:	4501                	li	a0,0
    80002ce6:	00000097          	auipc	ra,0x0
    80002cea:	e84080e7          	jalr	-380(ra) # 80002b6a <argint>
  addr = myproc()->sz;
    80002cee:	fffff097          	auipc	ra,0xfffff
    80002cf2:	d5c080e7          	jalr	-676(ra) # 80001a4a <myproc>
    80002cf6:	6524                	ld	s1,72(a0)
  if(growproc(n) < 0)
    80002cf8:	fdc42503          	lw	a0,-36(s0)
    80002cfc:	fffff097          	auipc	ra,0xfffff
    80002d00:	0a8080e7          	jalr	168(ra) # 80001da4 <growproc>
    80002d04:	00054863          	bltz	a0,80002d14 <sys_sbrk+0x3e>
    return -1;
  return addr;
}
    80002d08:	8526                	mv	a0,s1
    80002d0a:	70a2                	ld	ra,40(sp)
    80002d0c:	7402                	ld	s0,32(sp)
    80002d0e:	64e2                	ld	s1,24(sp)
    80002d10:	6145                	addi	sp,sp,48
    80002d12:	8082                	ret
    return -1;
    80002d14:	54fd                	li	s1,-1
    80002d16:	bfcd                	j	80002d08 <sys_sbrk+0x32>

0000000080002d18 <sys_sleep>:

uint64
sys_sleep(void)
{
    80002d18:	7139                	addi	sp,sp,-64
    80002d1a:	fc06                	sd	ra,56(sp)
    80002d1c:	f822                	sd	s0,48(sp)
    80002d1e:	f04a                	sd	s2,32(sp)
    80002d20:	0080                	addi	s0,sp,64
  int n;
  uint ticks0;

  argint(0, &n);
    80002d22:	fcc40593          	addi	a1,s0,-52
    80002d26:	4501                	li	a0,0
    80002d28:	00000097          	auipc	ra,0x0
    80002d2c:	e42080e7          	jalr	-446(ra) # 80002b6a <argint>
  acquire(&tickslock);
    80002d30:	00014517          	auipc	a0,0x14
    80002d34:	cc050513          	addi	a0,a0,-832 # 800169f0 <tickslock>
    80002d38:	ffffe097          	auipc	ra,0xffffe
    80002d3c:	f00080e7          	jalr	-256(ra) # 80000c38 <acquire>
  ticks0 = ticks;
    80002d40:	00006917          	auipc	s2,0x6
    80002d44:	c1092903          	lw	s2,-1008(s2) # 80008950 <ticks>
  while(ticks - ticks0 < n){
    80002d48:	fcc42783          	lw	a5,-52(s0)
    80002d4c:	c3b9                	beqz	a5,80002d92 <sys_sleep+0x7a>
    80002d4e:	f426                	sd	s1,40(sp)
    80002d50:	ec4e                	sd	s3,24(sp)
    if(killed(myproc())){
      release(&tickslock);
      return -1;
    }
    sleep(&ticks, &tickslock);
    80002d52:	00014997          	auipc	s3,0x14
    80002d56:	c9e98993          	addi	s3,s3,-866 # 800169f0 <tickslock>
    80002d5a:	00006497          	auipc	s1,0x6
    80002d5e:	bf648493          	addi	s1,s1,-1034 # 80008950 <ticks>
    if(killed(myproc())){
    80002d62:	fffff097          	auipc	ra,0xfffff
    80002d66:	ce8080e7          	jalr	-792(ra) # 80001a4a <myproc>
    80002d6a:	fffff097          	auipc	ra,0xfffff
    80002d6e:	632080e7          	jalr	1586(ra) # 8000239c <killed>
    80002d72:	ed15                	bnez	a0,80002dae <sys_sleep+0x96>
    sleep(&ticks, &tickslock);
    80002d74:	85ce                	mv	a1,s3
    80002d76:	8526                	mv	a0,s1
    80002d78:	fffff097          	auipc	ra,0xfffff
    80002d7c:	37c080e7          	jalr	892(ra) # 800020f4 <sleep>
  while(ticks - ticks0 < n){
    80002d80:	409c                	lw	a5,0(s1)
    80002d82:	412787bb          	subw	a5,a5,s2
    80002d86:	fcc42703          	lw	a4,-52(s0)
    80002d8a:	fce7ece3          	bltu	a5,a4,80002d62 <sys_sleep+0x4a>
    80002d8e:	74a2                	ld	s1,40(sp)
    80002d90:	69e2                	ld	s3,24(sp)
  }
  release(&tickslock);
    80002d92:	00014517          	auipc	a0,0x14
    80002d96:	c5e50513          	addi	a0,a0,-930 # 800169f0 <tickslock>
    80002d9a:	ffffe097          	auipc	ra,0xffffe
    80002d9e:	f52080e7          	jalr	-174(ra) # 80000cec <release>
  return 0;
    80002da2:	4501                	li	a0,0
}
    80002da4:	70e2                	ld	ra,56(sp)
    80002da6:	7442                	ld	s0,48(sp)
    80002da8:	7902                	ld	s2,32(sp)
    80002daa:	6121                	addi	sp,sp,64
    80002dac:	8082                	ret
      release(&tickslock);
    80002dae:	00014517          	auipc	a0,0x14
    80002db2:	c4250513          	addi	a0,a0,-958 # 800169f0 <tickslock>
    80002db6:	ffffe097          	auipc	ra,0xffffe
    80002dba:	f36080e7          	jalr	-202(ra) # 80000cec <release>
      return -1;
    80002dbe:	557d                	li	a0,-1
    80002dc0:	74a2                	ld	s1,40(sp)
    80002dc2:	69e2                	ld	s3,24(sp)
    80002dc4:	b7c5                	j	80002da4 <sys_sleep+0x8c>

0000000080002dc6 <sys_kill>:

uint64
sys_kill(void)
{
    80002dc6:	1101                	addi	sp,sp,-32
    80002dc8:	ec06                	sd	ra,24(sp)
    80002dca:	e822                	sd	s0,16(sp)
    80002dcc:	1000                	addi	s0,sp,32
  int pid;

  argint(0, &pid);
    80002dce:	fec40593          	addi	a1,s0,-20
    80002dd2:	4501                	li	a0,0
    80002dd4:	00000097          	auipc	ra,0x0
    80002dd8:	d96080e7          	jalr	-618(ra) # 80002b6a <argint>
  return kill(pid);
    80002ddc:	fec42503          	lw	a0,-20(s0)
    80002de0:	fffff097          	auipc	ra,0xfffff
    80002de4:	51e080e7          	jalr	1310(ra) # 800022fe <kill>
}
    80002de8:	60e2                	ld	ra,24(sp)
    80002dea:	6442                	ld	s0,16(sp)
    80002dec:	6105                	addi	sp,sp,32
    80002dee:	8082                	ret

0000000080002df0 <sys_uptime>:

// return how many clock tick interrupts have occurred
// since start.
uint64
sys_uptime(void)
{
    80002df0:	1101                	addi	sp,sp,-32
    80002df2:	ec06                	sd	ra,24(sp)
    80002df4:	e822                	sd	s0,16(sp)
    80002df6:	e426                	sd	s1,8(sp)
    80002df8:	1000                	addi	s0,sp,32
  uint xticks;

  acquire(&tickslock);
    80002dfa:	00014517          	auipc	a0,0x14
    80002dfe:	bf650513          	addi	a0,a0,-1034 # 800169f0 <tickslock>
    80002e02:	ffffe097          	auipc	ra,0xffffe
    80002e06:	e36080e7          	jalr	-458(ra) # 80000c38 <acquire>
  xticks = ticks;
    80002e0a:	00006497          	auipc	s1,0x6
    80002e0e:	b464a483          	lw	s1,-1210(s1) # 80008950 <ticks>
  release(&tickslock);
    80002e12:	00014517          	auipc	a0,0x14
    80002e16:	bde50513          	addi	a0,a0,-1058 # 800169f0 <tickslock>
    80002e1a:	ffffe097          	auipc	ra,0xffffe
    80002e1e:	ed2080e7          	jalr	-302(ra) # 80000cec <release>
  return xticks;
}
    80002e22:	02049513          	slli	a0,s1,0x20
    80002e26:	9101                	srli	a0,a0,0x20
    80002e28:	60e2                	ld	ra,24(sp)
    80002e2a:	6442                	ld	s0,16(sp)
    80002e2c:	64a2                	ld	s1,8(sp)
    80002e2e:	6105                	addi	sp,sp,32
    80002e30:	8082                	ret

0000000080002e32 <sys_sem_open>:


uint64
sys_sem_open(void)
{
    80002e32:	1101                	addi	sp,sp,-32
    80002e34:	ec06                	sd	ra,24(sp)
    80002e36:	e822                	sd	s0,16(sp)
    80002e38:	1000                	addi	s0,sp,32
  int sem, value;
  argint(0, &sem);
    80002e3a:	fec40593          	addi	a1,s0,-20
    80002e3e:	4501                	li	a0,0
    80002e40:	00000097          	auipc	ra,0x0
    80002e44:	d2a080e7          	jalr	-726(ra) # 80002b6a <argint>
  argint(1, &value);
    80002e48:	fe840593          	addi	a1,s0,-24
    80002e4c:	4505                	li	a0,1
    80002e4e:	00000097          	auipc	ra,0x0
    80002e52:	d1c080e7          	jalr	-740(ra) # 80002b6a <argint>
  return sem_open(sem, value);
    80002e56:	fe842583          	lw	a1,-24(s0)
    80002e5a:	fec42503          	lw	a0,-20(s0)
    80002e5e:	00003097          	auipc	ra,0x3
    80002e62:	630080e7          	jalr	1584(ra) # 8000648e <sem_open>
}
    80002e66:	60e2                	ld	ra,24(sp)
    80002e68:	6442                	ld	s0,16(sp)
    80002e6a:	6105                	addi	sp,sp,32
    80002e6c:	8082                	ret

0000000080002e6e <sys_sem_close>:

uint64
sys_sem_close(void)
{
    80002e6e:	1101                	addi	sp,sp,-32
    80002e70:	ec06                	sd	ra,24(sp)
    80002e72:	e822                	sd	s0,16(sp)
    80002e74:	1000                	addi	s0,sp,32
  int sem;
  argint(0, &sem);
    80002e76:	fec40593          	addi	a1,s0,-20
    80002e7a:	4501                	li	a0,0
    80002e7c:	00000097          	auipc	ra,0x0
    80002e80:	cee080e7          	jalr	-786(ra) # 80002b6a <argint>
  return sem_close(sem);
    80002e84:	fec42503          	lw	a0,-20(s0)
    80002e88:	00003097          	auipc	ra,0x3
    80002e8c:	6c4080e7          	jalr	1732(ra) # 8000654c <sem_close>
}
    80002e90:	60e2                	ld	ra,24(sp)
    80002e92:	6442                	ld	s0,16(sp)
    80002e94:	6105                	addi	sp,sp,32
    80002e96:	8082                	ret

0000000080002e98 <sys_sem_up>:

uint64
sys_sem_up(void)
{
    80002e98:	1101                	addi	sp,sp,-32
    80002e9a:	ec06                	sd	ra,24(sp)
    80002e9c:	e822                	sd	s0,16(sp)
    80002e9e:	1000                	addi	s0,sp,32
  int sem;
  argint(0, &sem);
    80002ea0:	fec40593          	addi	a1,s0,-20
    80002ea4:	4501                	li	a0,0
    80002ea6:	00000097          	auipc	ra,0x0
    80002eaa:	cc4080e7          	jalr	-828(ra) # 80002b6a <argint>
  return sem_up(sem);
    80002eae:	fec42503          	lw	a0,-20(s0)
    80002eb2:	00003097          	auipc	ra,0x3
    80002eb6:	706080e7          	jalr	1798(ra) # 800065b8 <sem_up>
}
    80002eba:	60e2                	ld	ra,24(sp)
    80002ebc:	6442                	ld	s0,16(sp)
    80002ebe:	6105                	addi	sp,sp,32
    80002ec0:	8082                	ret

0000000080002ec2 <sys_sem_down>:

uint64
sys_sem_down(void)
{
    80002ec2:	1101                	addi	sp,sp,-32
    80002ec4:	ec06                	sd	ra,24(sp)
    80002ec6:	e822                	sd	s0,16(sp)
    80002ec8:	1000                	addi	s0,sp,32
  int sem;
  argint(0, &sem);
    80002eca:	fec40593          	addi	a1,s0,-20
    80002ece:	4501                	li	a0,0
    80002ed0:	00000097          	auipc	ra,0x0
    80002ed4:	c9a080e7          	jalr	-870(ra) # 80002b6a <argint>
  return sem_down(sem);
    80002ed8:	fec42503          	lw	a0,-20(s0)
    80002edc:	00003097          	auipc	ra,0x3
    80002ee0:	74c080e7          	jalr	1868(ra) # 80006628 <sem_down>
}
    80002ee4:	60e2                	ld	ra,24(sp)
    80002ee6:	6442                	ld	s0,16(sp)
    80002ee8:	6105                	addi	sp,sp,32
    80002eea:	8082                	ret

0000000080002eec <binit>:
  struct buf head;
} bcache;

void
binit(void)
{
    80002eec:	7179                	addi	sp,sp,-48
    80002eee:	f406                	sd	ra,40(sp)
    80002ef0:	f022                	sd	s0,32(sp)
    80002ef2:	ec26                	sd	s1,24(sp)
    80002ef4:	e84a                	sd	s2,16(sp)
    80002ef6:	e44e                	sd	s3,8(sp)
    80002ef8:	e052                	sd	s4,0(sp)
    80002efa:	1800                	addi	s0,sp,48
  struct buf *b;

  initlock(&bcache.lock, "bcache");
    80002efc:	00005597          	auipc	a1,0x5
    80002f00:	4ec58593          	addi	a1,a1,1260 # 800083e8 <etext+0x3e8>
    80002f04:	00014517          	auipc	a0,0x14
    80002f08:	b0450513          	addi	a0,a0,-1276 # 80016a08 <bcache>
    80002f0c:	ffffe097          	auipc	ra,0xffffe
    80002f10:	c9c080e7          	jalr	-868(ra) # 80000ba8 <initlock>

  // Create linked list of buffers
  bcache.head.prev = &bcache.head;
    80002f14:	0001c797          	auipc	a5,0x1c
    80002f18:	af478793          	addi	a5,a5,-1292 # 8001ea08 <bcache+0x8000>
    80002f1c:	0001c717          	auipc	a4,0x1c
    80002f20:	d5470713          	addi	a4,a4,-684 # 8001ec70 <bcache+0x8268>
    80002f24:	2ae7b823          	sd	a4,688(a5)
  bcache.head.next = &bcache.head;
    80002f28:	2ae7bc23          	sd	a4,696(a5)
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
    80002f2c:	00014497          	auipc	s1,0x14
    80002f30:	af448493          	addi	s1,s1,-1292 # 80016a20 <bcache+0x18>
    b->next = bcache.head.next;
    80002f34:	893e                	mv	s2,a5
    b->prev = &bcache.head;
    80002f36:	89ba                	mv	s3,a4
    initsleeplock(&b->lock, "buffer");
    80002f38:	00005a17          	auipc	s4,0x5
    80002f3c:	4b8a0a13          	addi	s4,s4,1208 # 800083f0 <etext+0x3f0>
    b->next = bcache.head.next;
    80002f40:	2b893783          	ld	a5,696(s2)
    80002f44:	e8bc                	sd	a5,80(s1)
    b->prev = &bcache.head;
    80002f46:	0534b423          	sd	s3,72(s1)
    initsleeplock(&b->lock, "buffer");
    80002f4a:	85d2                	mv	a1,s4
    80002f4c:	01048513          	addi	a0,s1,16
    80002f50:	00001097          	auipc	ra,0x1
    80002f54:	4e8080e7          	jalr	1256(ra) # 80004438 <initsleeplock>
    bcache.head.next->prev = b;
    80002f58:	2b893783          	ld	a5,696(s2)
    80002f5c:	e7a4                	sd	s1,72(a5)
    bcache.head.next = b;
    80002f5e:	2a993c23          	sd	s1,696(s2)
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
    80002f62:	45848493          	addi	s1,s1,1112
    80002f66:	fd349de3          	bne	s1,s3,80002f40 <binit+0x54>
  }
}
    80002f6a:	70a2                	ld	ra,40(sp)
    80002f6c:	7402                	ld	s0,32(sp)
    80002f6e:	64e2                	ld	s1,24(sp)
    80002f70:	6942                	ld	s2,16(sp)
    80002f72:	69a2                	ld	s3,8(sp)
    80002f74:	6a02                	ld	s4,0(sp)
    80002f76:	6145                	addi	sp,sp,48
    80002f78:	8082                	ret

0000000080002f7a <bread>:
}

// Return a locked buf with the contents of the indicated block.
struct buf*
bread(uint dev, uint blockno)
{
    80002f7a:	7179                	addi	sp,sp,-48
    80002f7c:	f406                	sd	ra,40(sp)
    80002f7e:	f022                	sd	s0,32(sp)
    80002f80:	ec26                	sd	s1,24(sp)
    80002f82:	e84a                	sd	s2,16(sp)
    80002f84:	e44e                	sd	s3,8(sp)
    80002f86:	1800                	addi	s0,sp,48
    80002f88:	892a                	mv	s2,a0
    80002f8a:	89ae                	mv	s3,a1
  acquire(&bcache.lock);
    80002f8c:	00014517          	auipc	a0,0x14
    80002f90:	a7c50513          	addi	a0,a0,-1412 # 80016a08 <bcache>
    80002f94:	ffffe097          	auipc	ra,0xffffe
    80002f98:	ca4080e7          	jalr	-860(ra) # 80000c38 <acquire>
  for(b = bcache.head.next; b != &bcache.head; b = b->next){
    80002f9c:	0001c497          	auipc	s1,0x1c
    80002fa0:	d244b483          	ld	s1,-732(s1) # 8001ecc0 <bcache+0x82b8>
    80002fa4:	0001c797          	auipc	a5,0x1c
    80002fa8:	ccc78793          	addi	a5,a5,-820 # 8001ec70 <bcache+0x8268>
    80002fac:	02f48f63          	beq	s1,a5,80002fea <bread+0x70>
    80002fb0:	873e                	mv	a4,a5
    80002fb2:	a021                	j	80002fba <bread+0x40>
    80002fb4:	68a4                	ld	s1,80(s1)
    80002fb6:	02e48a63          	beq	s1,a4,80002fea <bread+0x70>
    if(b->dev == dev && b->blockno == blockno){
    80002fba:	449c                	lw	a5,8(s1)
    80002fbc:	ff279ce3          	bne	a5,s2,80002fb4 <bread+0x3a>
    80002fc0:	44dc                	lw	a5,12(s1)
    80002fc2:	ff3799e3          	bne	a5,s3,80002fb4 <bread+0x3a>
      b->refcnt++;
    80002fc6:	40bc                	lw	a5,64(s1)
    80002fc8:	2785                	addiw	a5,a5,1
    80002fca:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80002fcc:	00014517          	auipc	a0,0x14
    80002fd0:	a3c50513          	addi	a0,a0,-1476 # 80016a08 <bcache>
    80002fd4:	ffffe097          	auipc	ra,0xffffe
    80002fd8:	d18080e7          	jalr	-744(ra) # 80000cec <release>
      acquiresleep(&b->lock);
    80002fdc:	01048513          	addi	a0,s1,16
    80002fe0:	00001097          	auipc	ra,0x1
    80002fe4:	492080e7          	jalr	1170(ra) # 80004472 <acquiresleep>
      return b;
    80002fe8:	a8b9                	j	80003046 <bread+0xcc>
  for(b = bcache.head.prev; b != &bcache.head; b = b->prev){
    80002fea:	0001c497          	auipc	s1,0x1c
    80002fee:	cce4b483          	ld	s1,-818(s1) # 8001ecb8 <bcache+0x82b0>
    80002ff2:	0001c797          	auipc	a5,0x1c
    80002ff6:	c7e78793          	addi	a5,a5,-898 # 8001ec70 <bcache+0x8268>
    80002ffa:	00f48863          	beq	s1,a5,8000300a <bread+0x90>
    80002ffe:	873e                	mv	a4,a5
    if(b->refcnt == 0) {
    80003000:	40bc                	lw	a5,64(s1)
    80003002:	cf81                	beqz	a5,8000301a <bread+0xa0>
  for(b = bcache.head.prev; b != &bcache.head; b = b->prev){
    80003004:	64a4                	ld	s1,72(s1)
    80003006:	fee49de3          	bne	s1,a4,80003000 <bread+0x86>
  panic("bget: no buffers");
    8000300a:	00005517          	auipc	a0,0x5
    8000300e:	3ee50513          	addi	a0,a0,1006 # 800083f8 <etext+0x3f8>
    80003012:	ffffd097          	auipc	ra,0xffffd
    80003016:	54e080e7          	jalr	1358(ra) # 80000560 <panic>
      b->dev = dev;
    8000301a:	0124a423          	sw	s2,8(s1)
      b->blockno = blockno;
    8000301e:	0134a623          	sw	s3,12(s1)
      b->valid = 0;
    80003022:	0004a023          	sw	zero,0(s1)
      b->refcnt = 1;
    80003026:	4785                	li	a5,1
    80003028:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    8000302a:	00014517          	auipc	a0,0x14
    8000302e:	9de50513          	addi	a0,a0,-1570 # 80016a08 <bcache>
    80003032:	ffffe097          	auipc	ra,0xffffe
    80003036:	cba080e7          	jalr	-838(ra) # 80000cec <release>
      acquiresleep(&b->lock);
    8000303a:	01048513          	addi	a0,s1,16
    8000303e:	00001097          	auipc	ra,0x1
    80003042:	434080e7          	jalr	1076(ra) # 80004472 <acquiresleep>
  struct buf *b;

  b = bget(dev, blockno);
  if(!b->valid) {
    80003046:	409c                	lw	a5,0(s1)
    80003048:	cb89                	beqz	a5,8000305a <bread+0xe0>
    virtio_disk_rw(b, 0);
    b->valid = 1;
  }
  return b;
}
    8000304a:	8526                	mv	a0,s1
    8000304c:	70a2                	ld	ra,40(sp)
    8000304e:	7402                	ld	s0,32(sp)
    80003050:	64e2                	ld	s1,24(sp)
    80003052:	6942                	ld	s2,16(sp)
    80003054:	69a2                	ld	s3,8(sp)
    80003056:	6145                	addi	sp,sp,48
    80003058:	8082                	ret
    virtio_disk_rw(b, 0);
    8000305a:	4581                	li	a1,0
    8000305c:	8526                	mv	a0,s1
    8000305e:	00003097          	auipc	ra,0x3
    80003062:	0fa080e7          	jalr	250(ra) # 80006158 <virtio_disk_rw>
    b->valid = 1;
    80003066:	4785                	li	a5,1
    80003068:	c09c                	sw	a5,0(s1)
  return b;
    8000306a:	b7c5                	j	8000304a <bread+0xd0>

000000008000306c <bwrite>:

// Write b's contents to disk.  Must be locked.
void
bwrite(struct buf *b)
{
    8000306c:	1101                	addi	sp,sp,-32
    8000306e:	ec06                	sd	ra,24(sp)
    80003070:	e822                	sd	s0,16(sp)
    80003072:	e426                	sd	s1,8(sp)
    80003074:	1000                	addi	s0,sp,32
    80003076:	84aa                	mv	s1,a0
  if(!holdingsleep(&b->lock))
    80003078:	0541                	addi	a0,a0,16
    8000307a:	00001097          	auipc	ra,0x1
    8000307e:	492080e7          	jalr	1170(ra) # 8000450c <holdingsleep>
    80003082:	cd01                	beqz	a0,8000309a <bwrite+0x2e>
    panic("bwrite");
  virtio_disk_rw(b, 1);
    80003084:	4585                	li	a1,1
    80003086:	8526                	mv	a0,s1
    80003088:	00003097          	auipc	ra,0x3
    8000308c:	0d0080e7          	jalr	208(ra) # 80006158 <virtio_disk_rw>
}
    80003090:	60e2                	ld	ra,24(sp)
    80003092:	6442                	ld	s0,16(sp)
    80003094:	64a2                	ld	s1,8(sp)
    80003096:	6105                	addi	sp,sp,32
    80003098:	8082                	ret
    panic("bwrite");
    8000309a:	00005517          	auipc	a0,0x5
    8000309e:	37650513          	addi	a0,a0,886 # 80008410 <etext+0x410>
    800030a2:	ffffd097          	auipc	ra,0xffffd
    800030a6:	4be080e7          	jalr	1214(ra) # 80000560 <panic>

00000000800030aa <brelse>:

// Release a locked buffer.
// Move to the head of the most-recently-used list.
void
brelse(struct buf *b)
{
    800030aa:	1101                	addi	sp,sp,-32
    800030ac:	ec06                	sd	ra,24(sp)
    800030ae:	e822                	sd	s0,16(sp)
    800030b0:	e426                	sd	s1,8(sp)
    800030b2:	e04a                	sd	s2,0(sp)
    800030b4:	1000                	addi	s0,sp,32
    800030b6:	84aa                	mv	s1,a0
  if(!holdingsleep(&b->lock))
    800030b8:	01050913          	addi	s2,a0,16
    800030bc:	854a                	mv	a0,s2
    800030be:	00001097          	auipc	ra,0x1
    800030c2:	44e080e7          	jalr	1102(ra) # 8000450c <holdingsleep>
    800030c6:	c925                	beqz	a0,80003136 <brelse+0x8c>
    panic("brelse");

  releasesleep(&b->lock);
    800030c8:	854a                	mv	a0,s2
    800030ca:	00001097          	auipc	ra,0x1
    800030ce:	3fe080e7          	jalr	1022(ra) # 800044c8 <releasesleep>

  acquire(&bcache.lock);
    800030d2:	00014517          	auipc	a0,0x14
    800030d6:	93650513          	addi	a0,a0,-1738 # 80016a08 <bcache>
    800030da:	ffffe097          	auipc	ra,0xffffe
    800030de:	b5e080e7          	jalr	-1186(ra) # 80000c38 <acquire>
  b->refcnt--;
    800030e2:	40bc                	lw	a5,64(s1)
    800030e4:	37fd                	addiw	a5,a5,-1
    800030e6:	0007871b          	sext.w	a4,a5
    800030ea:	c0bc                	sw	a5,64(s1)
  if (b->refcnt == 0) {
    800030ec:	e71d                	bnez	a4,8000311a <brelse+0x70>
    // no one is waiting for it.
    b->next->prev = b->prev;
    800030ee:	68b8                	ld	a4,80(s1)
    800030f0:	64bc                	ld	a5,72(s1)
    800030f2:	e73c                	sd	a5,72(a4)
    b->prev->next = b->next;
    800030f4:	68b8                	ld	a4,80(s1)
    800030f6:	ebb8                	sd	a4,80(a5)
    b->next = bcache.head.next;
    800030f8:	0001c797          	auipc	a5,0x1c
    800030fc:	91078793          	addi	a5,a5,-1776 # 8001ea08 <bcache+0x8000>
    80003100:	2b87b703          	ld	a4,696(a5)
    80003104:	e8b8                	sd	a4,80(s1)
    b->prev = &bcache.head;
    80003106:	0001c717          	auipc	a4,0x1c
    8000310a:	b6a70713          	addi	a4,a4,-1174 # 8001ec70 <bcache+0x8268>
    8000310e:	e4b8                	sd	a4,72(s1)
    bcache.head.next->prev = b;
    80003110:	2b87b703          	ld	a4,696(a5)
    80003114:	e724                	sd	s1,72(a4)
    bcache.head.next = b;
    80003116:	2a97bc23          	sd	s1,696(a5)
  }
  
  release(&bcache.lock);
    8000311a:	00014517          	auipc	a0,0x14
    8000311e:	8ee50513          	addi	a0,a0,-1810 # 80016a08 <bcache>
    80003122:	ffffe097          	auipc	ra,0xffffe
    80003126:	bca080e7          	jalr	-1078(ra) # 80000cec <release>
}
    8000312a:	60e2                	ld	ra,24(sp)
    8000312c:	6442                	ld	s0,16(sp)
    8000312e:	64a2                	ld	s1,8(sp)
    80003130:	6902                	ld	s2,0(sp)
    80003132:	6105                	addi	sp,sp,32
    80003134:	8082                	ret
    panic("brelse");
    80003136:	00005517          	auipc	a0,0x5
    8000313a:	2e250513          	addi	a0,a0,738 # 80008418 <etext+0x418>
    8000313e:	ffffd097          	auipc	ra,0xffffd
    80003142:	422080e7          	jalr	1058(ra) # 80000560 <panic>

0000000080003146 <bpin>:

void
bpin(struct buf *b) {
    80003146:	1101                	addi	sp,sp,-32
    80003148:	ec06                	sd	ra,24(sp)
    8000314a:	e822                	sd	s0,16(sp)
    8000314c:	e426                	sd	s1,8(sp)
    8000314e:	1000                	addi	s0,sp,32
    80003150:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    80003152:	00014517          	auipc	a0,0x14
    80003156:	8b650513          	addi	a0,a0,-1866 # 80016a08 <bcache>
    8000315a:	ffffe097          	auipc	ra,0xffffe
    8000315e:	ade080e7          	jalr	-1314(ra) # 80000c38 <acquire>
  b->refcnt++;
    80003162:	40bc                	lw	a5,64(s1)
    80003164:	2785                	addiw	a5,a5,1
    80003166:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    80003168:	00014517          	auipc	a0,0x14
    8000316c:	8a050513          	addi	a0,a0,-1888 # 80016a08 <bcache>
    80003170:	ffffe097          	auipc	ra,0xffffe
    80003174:	b7c080e7          	jalr	-1156(ra) # 80000cec <release>
}
    80003178:	60e2                	ld	ra,24(sp)
    8000317a:	6442                	ld	s0,16(sp)
    8000317c:	64a2                	ld	s1,8(sp)
    8000317e:	6105                	addi	sp,sp,32
    80003180:	8082                	ret

0000000080003182 <bunpin>:

void
bunpin(struct buf *b) {
    80003182:	1101                	addi	sp,sp,-32
    80003184:	ec06                	sd	ra,24(sp)
    80003186:	e822                	sd	s0,16(sp)
    80003188:	e426                	sd	s1,8(sp)
    8000318a:	1000                	addi	s0,sp,32
    8000318c:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    8000318e:	00014517          	auipc	a0,0x14
    80003192:	87a50513          	addi	a0,a0,-1926 # 80016a08 <bcache>
    80003196:	ffffe097          	auipc	ra,0xffffe
    8000319a:	aa2080e7          	jalr	-1374(ra) # 80000c38 <acquire>
  b->refcnt--;
    8000319e:	40bc                	lw	a5,64(s1)
    800031a0:	37fd                	addiw	a5,a5,-1
    800031a2:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    800031a4:	00014517          	auipc	a0,0x14
    800031a8:	86450513          	addi	a0,a0,-1948 # 80016a08 <bcache>
    800031ac:	ffffe097          	auipc	ra,0xffffe
    800031b0:	b40080e7          	jalr	-1216(ra) # 80000cec <release>
}
    800031b4:	60e2                	ld	ra,24(sp)
    800031b6:	6442                	ld	s0,16(sp)
    800031b8:	64a2                	ld	s1,8(sp)
    800031ba:	6105                	addi	sp,sp,32
    800031bc:	8082                	ret

00000000800031be <bfree>:
}

// Free a disk block.
static void
bfree(int dev, uint b)
{
    800031be:	1101                	addi	sp,sp,-32
    800031c0:	ec06                	sd	ra,24(sp)
    800031c2:	e822                	sd	s0,16(sp)
    800031c4:	e426                	sd	s1,8(sp)
    800031c6:	e04a                	sd	s2,0(sp)
    800031c8:	1000                	addi	s0,sp,32
    800031ca:	84ae                	mv	s1,a1
  struct buf *bp;
  int bi, m;

  bp = bread(dev, BBLOCK(b, sb));
    800031cc:	00d5d59b          	srliw	a1,a1,0xd
    800031d0:	0001c797          	auipc	a5,0x1c
    800031d4:	f147a783          	lw	a5,-236(a5) # 8001f0e4 <sb+0x1c>
    800031d8:	9dbd                	addw	a1,a1,a5
    800031da:	00000097          	auipc	ra,0x0
    800031de:	da0080e7          	jalr	-608(ra) # 80002f7a <bread>
  bi = b % BPB;
  m = 1 << (bi % 8);
    800031e2:	0074f713          	andi	a4,s1,7
    800031e6:	4785                	li	a5,1
    800031e8:	00e797bb          	sllw	a5,a5,a4
  if((bp->data[bi/8] & m) == 0)
    800031ec:	14ce                	slli	s1,s1,0x33
    800031ee:	90d9                	srli	s1,s1,0x36
    800031f0:	00950733          	add	a4,a0,s1
    800031f4:	05874703          	lbu	a4,88(a4)
    800031f8:	00e7f6b3          	and	a3,a5,a4
    800031fc:	c69d                	beqz	a3,8000322a <bfree+0x6c>
    800031fe:	892a                	mv	s2,a0
    panic("freeing free block");
  bp->data[bi/8] &= ~m;
    80003200:	94aa                	add	s1,s1,a0
    80003202:	fff7c793          	not	a5,a5
    80003206:	8f7d                	and	a4,a4,a5
    80003208:	04e48c23          	sb	a4,88(s1)
  log_write(bp);
    8000320c:	00001097          	auipc	ra,0x1
    80003210:	148080e7          	jalr	328(ra) # 80004354 <log_write>
  brelse(bp);
    80003214:	854a                	mv	a0,s2
    80003216:	00000097          	auipc	ra,0x0
    8000321a:	e94080e7          	jalr	-364(ra) # 800030aa <brelse>
}
    8000321e:	60e2                	ld	ra,24(sp)
    80003220:	6442                	ld	s0,16(sp)
    80003222:	64a2                	ld	s1,8(sp)
    80003224:	6902                	ld	s2,0(sp)
    80003226:	6105                	addi	sp,sp,32
    80003228:	8082                	ret
    panic("freeing free block");
    8000322a:	00005517          	auipc	a0,0x5
    8000322e:	1f650513          	addi	a0,a0,502 # 80008420 <etext+0x420>
    80003232:	ffffd097          	auipc	ra,0xffffd
    80003236:	32e080e7          	jalr	814(ra) # 80000560 <panic>

000000008000323a <balloc>:
{
    8000323a:	711d                	addi	sp,sp,-96
    8000323c:	ec86                	sd	ra,88(sp)
    8000323e:	e8a2                	sd	s0,80(sp)
    80003240:	e4a6                	sd	s1,72(sp)
    80003242:	1080                	addi	s0,sp,96
  for(b = 0; b < sb.size; b += BPB){
    80003244:	0001c797          	auipc	a5,0x1c
    80003248:	e887a783          	lw	a5,-376(a5) # 8001f0cc <sb+0x4>
    8000324c:	10078f63          	beqz	a5,8000336a <balloc+0x130>
    80003250:	e0ca                	sd	s2,64(sp)
    80003252:	fc4e                	sd	s3,56(sp)
    80003254:	f852                	sd	s4,48(sp)
    80003256:	f456                	sd	s5,40(sp)
    80003258:	f05a                	sd	s6,32(sp)
    8000325a:	ec5e                	sd	s7,24(sp)
    8000325c:	e862                	sd	s8,16(sp)
    8000325e:	e466                	sd	s9,8(sp)
    80003260:	8baa                	mv	s7,a0
    80003262:	4a81                	li	s5,0
    bp = bread(dev, BBLOCK(b, sb));
    80003264:	0001cb17          	auipc	s6,0x1c
    80003268:	e64b0b13          	addi	s6,s6,-412 # 8001f0c8 <sb>
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    8000326c:	4c01                	li	s8,0
      m = 1 << (bi % 8);
    8000326e:	4985                	li	s3,1
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    80003270:	6a09                	lui	s4,0x2
  for(b = 0; b < sb.size; b += BPB){
    80003272:	6c89                	lui	s9,0x2
    80003274:	a061                	j	800032fc <balloc+0xc2>
        bp->data[bi/8] |= m;  // Mark block in use.
    80003276:	97ca                	add	a5,a5,s2
    80003278:	8e55                	or	a2,a2,a3
    8000327a:	04c78c23          	sb	a2,88(a5)
        log_write(bp);
    8000327e:	854a                	mv	a0,s2
    80003280:	00001097          	auipc	ra,0x1
    80003284:	0d4080e7          	jalr	212(ra) # 80004354 <log_write>
        brelse(bp);
    80003288:	854a                	mv	a0,s2
    8000328a:	00000097          	auipc	ra,0x0
    8000328e:	e20080e7          	jalr	-480(ra) # 800030aa <brelse>
  bp = bread(dev, bno);
    80003292:	85a6                	mv	a1,s1
    80003294:	855e                	mv	a0,s7
    80003296:	00000097          	auipc	ra,0x0
    8000329a:	ce4080e7          	jalr	-796(ra) # 80002f7a <bread>
    8000329e:	892a                	mv	s2,a0
  memset(bp->data, 0, BSIZE);
    800032a0:	40000613          	li	a2,1024
    800032a4:	4581                	li	a1,0
    800032a6:	05850513          	addi	a0,a0,88
    800032aa:	ffffe097          	auipc	ra,0xffffe
    800032ae:	a8a080e7          	jalr	-1398(ra) # 80000d34 <memset>
  log_write(bp);
    800032b2:	854a                	mv	a0,s2
    800032b4:	00001097          	auipc	ra,0x1
    800032b8:	0a0080e7          	jalr	160(ra) # 80004354 <log_write>
  brelse(bp);
    800032bc:	854a                	mv	a0,s2
    800032be:	00000097          	auipc	ra,0x0
    800032c2:	dec080e7          	jalr	-532(ra) # 800030aa <brelse>
}
    800032c6:	6906                	ld	s2,64(sp)
    800032c8:	79e2                	ld	s3,56(sp)
    800032ca:	7a42                	ld	s4,48(sp)
    800032cc:	7aa2                	ld	s5,40(sp)
    800032ce:	7b02                	ld	s6,32(sp)
    800032d0:	6be2                	ld	s7,24(sp)
    800032d2:	6c42                	ld	s8,16(sp)
    800032d4:	6ca2                	ld	s9,8(sp)
}
    800032d6:	8526                	mv	a0,s1
    800032d8:	60e6                	ld	ra,88(sp)
    800032da:	6446                	ld	s0,80(sp)
    800032dc:	64a6                	ld	s1,72(sp)
    800032de:	6125                	addi	sp,sp,96
    800032e0:	8082                	ret
    brelse(bp);
    800032e2:	854a                	mv	a0,s2
    800032e4:	00000097          	auipc	ra,0x0
    800032e8:	dc6080e7          	jalr	-570(ra) # 800030aa <brelse>
  for(b = 0; b < sb.size; b += BPB){
    800032ec:	015c87bb          	addw	a5,s9,s5
    800032f0:	00078a9b          	sext.w	s5,a5
    800032f4:	004b2703          	lw	a4,4(s6)
    800032f8:	06eaf163          	bgeu	s5,a4,8000335a <balloc+0x120>
    bp = bread(dev, BBLOCK(b, sb));
    800032fc:	41fad79b          	sraiw	a5,s5,0x1f
    80003300:	0137d79b          	srliw	a5,a5,0x13
    80003304:	015787bb          	addw	a5,a5,s5
    80003308:	40d7d79b          	sraiw	a5,a5,0xd
    8000330c:	01cb2583          	lw	a1,28(s6)
    80003310:	9dbd                	addw	a1,a1,a5
    80003312:	855e                	mv	a0,s7
    80003314:	00000097          	auipc	ra,0x0
    80003318:	c66080e7          	jalr	-922(ra) # 80002f7a <bread>
    8000331c:	892a                	mv	s2,a0
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    8000331e:	004b2503          	lw	a0,4(s6)
    80003322:	000a849b          	sext.w	s1,s5
    80003326:	8762                	mv	a4,s8
    80003328:	faa4fde3          	bgeu	s1,a0,800032e2 <balloc+0xa8>
      m = 1 << (bi % 8);
    8000332c:	00777693          	andi	a3,a4,7
    80003330:	00d996bb          	sllw	a3,s3,a3
      if((bp->data[bi/8] & m) == 0){  // Is block free?
    80003334:	41f7579b          	sraiw	a5,a4,0x1f
    80003338:	01d7d79b          	srliw	a5,a5,0x1d
    8000333c:	9fb9                	addw	a5,a5,a4
    8000333e:	4037d79b          	sraiw	a5,a5,0x3
    80003342:	00f90633          	add	a2,s2,a5
    80003346:	05864603          	lbu	a2,88(a2)
    8000334a:	00c6f5b3          	and	a1,a3,a2
    8000334e:	d585                	beqz	a1,80003276 <balloc+0x3c>
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    80003350:	2705                	addiw	a4,a4,1
    80003352:	2485                	addiw	s1,s1,1
    80003354:	fd471ae3          	bne	a4,s4,80003328 <balloc+0xee>
    80003358:	b769                	j	800032e2 <balloc+0xa8>
    8000335a:	6906                	ld	s2,64(sp)
    8000335c:	79e2                	ld	s3,56(sp)
    8000335e:	7a42                	ld	s4,48(sp)
    80003360:	7aa2                	ld	s5,40(sp)
    80003362:	7b02                	ld	s6,32(sp)
    80003364:	6be2                	ld	s7,24(sp)
    80003366:	6c42                	ld	s8,16(sp)
    80003368:	6ca2                	ld	s9,8(sp)
  printf("balloc: out of blocks\n");
    8000336a:	00005517          	auipc	a0,0x5
    8000336e:	0ce50513          	addi	a0,a0,206 # 80008438 <etext+0x438>
    80003372:	ffffd097          	auipc	ra,0xffffd
    80003376:	238080e7          	jalr	568(ra) # 800005aa <printf>
  return 0;
    8000337a:	4481                	li	s1,0
    8000337c:	bfa9                	j	800032d6 <balloc+0x9c>

000000008000337e <bmap>:
// Return the disk block address of the nth block in inode ip.
// If there is no such block, bmap allocates one.
// returns 0 if out of disk space.
static uint
bmap(struct inode *ip, uint bn)
{
    8000337e:	7179                	addi	sp,sp,-48
    80003380:	f406                	sd	ra,40(sp)
    80003382:	f022                	sd	s0,32(sp)
    80003384:	ec26                	sd	s1,24(sp)
    80003386:	e84a                	sd	s2,16(sp)
    80003388:	e44e                	sd	s3,8(sp)
    8000338a:	1800                	addi	s0,sp,48
    8000338c:	89aa                	mv	s3,a0
  uint addr, *a;
  struct buf *bp;

  if(bn < NDIRECT){
    8000338e:	47ad                	li	a5,11
    80003390:	02b7e863          	bltu	a5,a1,800033c0 <bmap+0x42>
    if((addr = ip->addrs[bn]) == 0){
    80003394:	02059793          	slli	a5,a1,0x20
    80003398:	01e7d593          	srli	a1,a5,0x1e
    8000339c:	00b504b3          	add	s1,a0,a1
    800033a0:	0504a903          	lw	s2,80(s1)
    800033a4:	08091263          	bnez	s2,80003428 <bmap+0xaa>
      addr = balloc(ip->dev);
    800033a8:	4108                	lw	a0,0(a0)
    800033aa:	00000097          	auipc	ra,0x0
    800033ae:	e90080e7          	jalr	-368(ra) # 8000323a <balloc>
    800033b2:	0005091b          	sext.w	s2,a0
      if(addr == 0)
    800033b6:	06090963          	beqz	s2,80003428 <bmap+0xaa>
        return 0;
      ip->addrs[bn] = addr;
    800033ba:	0524a823          	sw	s2,80(s1)
    800033be:	a0ad                	j	80003428 <bmap+0xaa>
    }
    return addr;
  }
  bn -= NDIRECT;
    800033c0:	ff45849b          	addiw	s1,a1,-12
    800033c4:	0004871b          	sext.w	a4,s1

  if(bn < NINDIRECT){
    800033c8:	0ff00793          	li	a5,255
    800033cc:	08e7e863          	bltu	a5,a4,8000345c <bmap+0xde>
    // Load indirect block, allocating if necessary.
    if((addr = ip->addrs[NDIRECT]) == 0){
    800033d0:	08052903          	lw	s2,128(a0)
    800033d4:	00091f63          	bnez	s2,800033f2 <bmap+0x74>
      addr = balloc(ip->dev);
    800033d8:	4108                	lw	a0,0(a0)
    800033da:	00000097          	auipc	ra,0x0
    800033de:	e60080e7          	jalr	-416(ra) # 8000323a <balloc>
    800033e2:	0005091b          	sext.w	s2,a0
      if(addr == 0)
    800033e6:	04090163          	beqz	s2,80003428 <bmap+0xaa>
    800033ea:	e052                	sd	s4,0(sp)
        return 0;
      ip->addrs[NDIRECT] = addr;
    800033ec:	0929a023          	sw	s2,128(s3)
    800033f0:	a011                	j	800033f4 <bmap+0x76>
    800033f2:	e052                	sd	s4,0(sp)
    }
    bp = bread(ip->dev, addr);
    800033f4:	85ca                	mv	a1,s2
    800033f6:	0009a503          	lw	a0,0(s3)
    800033fa:	00000097          	auipc	ra,0x0
    800033fe:	b80080e7          	jalr	-1152(ra) # 80002f7a <bread>
    80003402:	8a2a                	mv	s4,a0
    a = (uint*)bp->data;
    80003404:	05850793          	addi	a5,a0,88
    if((addr = a[bn]) == 0){
    80003408:	02049713          	slli	a4,s1,0x20
    8000340c:	01e75593          	srli	a1,a4,0x1e
    80003410:	00b784b3          	add	s1,a5,a1
    80003414:	0004a903          	lw	s2,0(s1)
    80003418:	02090063          	beqz	s2,80003438 <bmap+0xba>
      if(addr){
        a[bn] = addr;
        log_write(bp);
      }
    }
    brelse(bp);
    8000341c:	8552                	mv	a0,s4
    8000341e:	00000097          	auipc	ra,0x0
    80003422:	c8c080e7          	jalr	-884(ra) # 800030aa <brelse>
    return addr;
    80003426:	6a02                	ld	s4,0(sp)
  }

  panic("bmap: out of range");
}
    80003428:	854a                	mv	a0,s2
    8000342a:	70a2                	ld	ra,40(sp)
    8000342c:	7402                	ld	s0,32(sp)
    8000342e:	64e2                	ld	s1,24(sp)
    80003430:	6942                	ld	s2,16(sp)
    80003432:	69a2                	ld	s3,8(sp)
    80003434:	6145                	addi	sp,sp,48
    80003436:	8082                	ret
      addr = balloc(ip->dev);
    80003438:	0009a503          	lw	a0,0(s3)
    8000343c:	00000097          	auipc	ra,0x0
    80003440:	dfe080e7          	jalr	-514(ra) # 8000323a <balloc>
    80003444:	0005091b          	sext.w	s2,a0
      if(addr){
    80003448:	fc090ae3          	beqz	s2,8000341c <bmap+0x9e>
        a[bn] = addr;
    8000344c:	0124a023          	sw	s2,0(s1)
        log_write(bp);
    80003450:	8552                	mv	a0,s4
    80003452:	00001097          	auipc	ra,0x1
    80003456:	f02080e7          	jalr	-254(ra) # 80004354 <log_write>
    8000345a:	b7c9                	j	8000341c <bmap+0x9e>
    8000345c:	e052                	sd	s4,0(sp)
  panic("bmap: out of range");
    8000345e:	00005517          	auipc	a0,0x5
    80003462:	ff250513          	addi	a0,a0,-14 # 80008450 <etext+0x450>
    80003466:	ffffd097          	auipc	ra,0xffffd
    8000346a:	0fa080e7          	jalr	250(ra) # 80000560 <panic>

000000008000346e <iget>:
{
    8000346e:	7179                	addi	sp,sp,-48
    80003470:	f406                	sd	ra,40(sp)
    80003472:	f022                	sd	s0,32(sp)
    80003474:	ec26                	sd	s1,24(sp)
    80003476:	e84a                	sd	s2,16(sp)
    80003478:	e44e                	sd	s3,8(sp)
    8000347a:	e052                	sd	s4,0(sp)
    8000347c:	1800                	addi	s0,sp,48
    8000347e:	89aa                	mv	s3,a0
    80003480:	8a2e                	mv	s4,a1
  acquire(&itable.lock);
    80003482:	0001c517          	auipc	a0,0x1c
    80003486:	c6650513          	addi	a0,a0,-922 # 8001f0e8 <itable>
    8000348a:	ffffd097          	auipc	ra,0xffffd
    8000348e:	7ae080e7          	jalr	1966(ra) # 80000c38 <acquire>
  empty = 0;
    80003492:	4901                	li	s2,0
  for(ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++){
    80003494:	0001c497          	auipc	s1,0x1c
    80003498:	c6c48493          	addi	s1,s1,-916 # 8001f100 <itable+0x18>
    8000349c:	0001d697          	auipc	a3,0x1d
    800034a0:	6f468693          	addi	a3,a3,1780 # 80020b90 <log>
    800034a4:	a039                	j	800034b2 <iget+0x44>
    if(empty == 0 && ip->ref == 0)    // Remember empty slot.
    800034a6:	02090b63          	beqz	s2,800034dc <iget+0x6e>
  for(ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++){
    800034aa:	08848493          	addi	s1,s1,136
    800034ae:	02d48a63          	beq	s1,a3,800034e2 <iget+0x74>
    if(ip->ref > 0 && ip->dev == dev && ip->inum == inum){
    800034b2:	449c                	lw	a5,8(s1)
    800034b4:	fef059e3          	blez	a5,800034a6 <iget+0x38>
    800034b8:	4098                	lw	a4,0(s1)
    800034ba:	ff3716e3          	bne	a4,s3,800034a6 <iget+0x38>
    800034be:	40d8                	lw	a4,4(s1)
    800034c0:	ff4713e3          	bne	a4,s4,800034a6 <iget+0x38>
      ip->ref++;
    800034c4:	2785                	addiw	a5,a5,1
    800034c6:	c49c                	sw	a5,8(s1)
      release(&itable.lock);
    800034c8:	0001c517          	auipc	a0,0x1c
    800034cc:	c2050513          	addi	a0,a0,-992 # 8001f0e8 <itable>
    800034d0:	ffffe097          	auipc	ra,0xffffe
    800034d4:	81c080e7          	jalr	-2020(ra) # 80000cec <release>
      return ip;
    800034d8:	8926                	mv	s2,s1
    800034da:	a03d                	j	80003508 <iget+0x9a>
    if(empty == 0 && ip->ref == 0)    // Remember empty slot.
    800034dc:	f7f9                	bnez	a5,800034aa <iget+0x3c>
      empty = ip;
    800034de:	8926                	mv	s2,s1
    800034e0:	b7e9                	j	800034aa <iget+0x3c>
  if(empty == 0)
    800034e2:	02090c63          	beqz	s2,8000351a <iget+0xac>
  ip->dev = dev;
    800034e6:	01392023          	sw	s3,0(s2)
  ip->inum = inum;
    800034ea:	01492223          	sw	s4,4(s2)
  ip->ref = 1;
    800034ee:	4785                	li	a5,1
    800034f0:	00f92423          	sw	a5,8(s2)
  ip->valid = 0;
    800034f4:	04092023          	sw	zero,64(s2)
  release(&itable.lock);
    800034f8:	0001c517          	auipc	a0,0x1c
    800034fc:	bf050513          	addi	a0,a0,-1040 # 8001f0e8 <itable>
    80003500:	ffffd097          	auipc	ra,0xffffd
    80003504:	7ec080e7          	jalr	2028(ra) # 80000cec <release>
}
    80003508:	854a                	mv	a0,s2
    8000350a:	70a2                	ld	ra,40(sp)
    8000350c:	7402                	ld	s0,32(sp)
    8000350e:	64e2                	ld	s1,24(sp)
    80003510:	6942                	ld	s2,16(sp)
    80003512:	69a2                	ld	s3,8(sp)
    80003514:	6a02                	ld	s4,0(sp)
    80003516:	6145                	addi	sp,sp,48
    80003518:	8082                	ret
    panic("iget: no inodes");
    8000351a:	00005517          	auipc	a0,0x5
    8000351e:	f4e50513          	addi	a0,a0,-178 # 80008468 <etext+0x468>
    80003522:	ffffd097          	auipc	ra,0xffffd
    80003526:	03e080e7          	jalr	62(ra) # 80000560 <panic>

000000008000352a <fsinit>:
fsinit(int dev) {
    8000352a:	7179                	addi	sp,sp,-48
    8000352c:	f406                	sd	ra,40(sp)
    8000352e:	f022                	sd	s0,32(sp)
    80003530:	ec26                	sd	s1,24(sp)
    80003532:	e84a                	sd	s2,16(sp)
    80003534:	e44e                	sd	s3,8(sp)
    80003536:	1800                	addi	s0,sp,48
    80003538:	892a                	mv	s2,a0
  bp = bread(dev, 1);
    8000353a:	4585                	li	a1,1
    8000353c:	00000097          	auipc	ra,0x0
    80003540:	a3e080e7          	jalr	-1474(ra) # 80002f7a <bread>
    80003544:	84aa                	mv	s1,a0
  memmove(sb, bp->data, sizeof(*sb));
    80003546:	0001c997          	auipc	s3,0x1c
    8000354a:	b8298993          	addi	s3,s3,-1150 # 8001f0c8 <sb>
    8000354e:	02000613          	li	a2,32
    80003552:	05850593          	addi	a1,a0,88
    80003556:	854e                	mv	a0,s3
    80003558:	ffffe097          	auipc	ra,0xffffe
    8000355c:	838080e7          	jalr	-1992(ra) # 80000d90 <memmove>
  brelse(bp);
    80003560:	8526                	mv	a0,s1
    80003562:	00000097          	auipc	ra,0x0
    80003566:	b48080e7          	jalr	-1208(ra) # 800030aa <brelse>
  if(sb.magic != FSMAGIC)
    8000356a:	0009a703          	lw	a4,0(s3)
    8000356e:	102037b7          	lui	a5,0x10203
    80003572:	04078793          	addi	a5,a5,64 # 10203040 <_entry-0x6fdfcfc0>
    80003576:	02f71263          	bne	a4,a5,8000359a <fsinit+0x70>
  initlog(dev, &sb);
    8000357a:	0001c597          	auipc	a1,0x1c
    8000357e:	b4e58593          	addi	a1,a1,-1202 # 8001f0c8 <sb>
    80003582:	854a                	mv	a0,s2
    80003584:	00001097          	auipc	ra,0x1
    80003588:	b60080e7          	jalr	-1184(ra) # 800040e4 <initlog>
}
    8000358c:	70a2                	ld	ra,40(sp)
    8000358e:	7402                	ld	s0,32(sp)
    80003590:	64e2                	ld	s1,24(sp)
    80003592:	6942                	ld	s2,16(sp)
    80003594:	69a2                	ld	s3,8(sp)
    80003596:	6145                	addi	sp,sp,48
    80003598:	8082                	ret
    panic("invalid file system");
    8000359a:	00005517          	auipc	a0,0x5
    8000359e:	ede50513          	addi	a0,a0,-290 # 80008478 <etext+0x478>
    800035a2:	ffffd097          	auipc	ra,0xffffd
    800035a6:	fbe080e7          	jalr	-66(ra) # 80000560 <panic>

00000000800035aa <iinit>:
{
    800035aa:	7179                	addi	sp,sp,-48
    800035ac:	f406                	sd	ra,40(sp)
    800035ae:	f022                	sd	s0,32(sp)
    800035b0:	ec26                	sd	s1,24(sp)
    800035b2:	e84a                	sd	s2,16(sp)
    800035b4:	e44e                	sd	s3,8(sp)
    800035b6:	1800                	addi	s0,sp,48
  initlock(&itable.lock, "itable");
    800035b8:	00005597          	auipc	a1,0x5
    800035bc:	ed858593          	addi	a1,a1,-296 # 80008490 <etext+0x490>
    800035c0:	0001c517          	auipc	a0,0x1c
    800035c4:	b2850513          	addi	a0,a0,-1240 # 8001f0e8 <itable>
    800035c8:	ffffd097          	auipc	ra,0xffffd
    800035cc:	5e0080e7          	jalr	1504(ra) # 80000ba8 <initlock>
  for(i = 0; i < NINODE; i++) {
    800035d0:	0001c497          	auipc	s1,0x1c
    800035d4:	b4048493          	addi	s1,s1,-1216 # 8001f110 <itable+0x28>
    800035d8:	0001d997          	auipc	s3,0x1d
    800035dc:	5c898993          	addi	s3,s3,1480 # 80020ba0 <log+0x10>
    initsleeplock(&itable.inode[i].lock, "inode");
    800035e0:	00005917          	auipc	s2,0x5
    800035e4:	eb890913          	addi	s2,s2,-328 # 80008498 <etext+0x498>
    800035e8:	85ca                	mv	a1,s2
    800035ea:	8526                	mv	a0,s1
    800035ec:	00001097          	auipc	ra,0x1
    800035f0:	e4c080e7          	jalr	-436(ra) # 80004438 <initsleeplock>
  for(i = 0; i < NINODE; i++) {
    800035f4:	08848493          	addi	s1,s1,136
    800035f8:	ff3498e3          	bne	s1,s3,800035e8 <iinit+0x3e>
}
    800035fc:	70a2                	ld	ra,40(sp)
    800035fe:	7402                	ld	s0,32(sp)
    80003600:	64e2                	ld	s1,24(sp)
    80003602:	6942                	ld	s2,16(sp)
    80003604:	69a2                	ld	s3,8(sp)
    80003606:	6145                	addi	sp,sp,48
    80003608:	8082                	ret

000000008000360a <ialloc>:
{
    8000360a:	7139                	addi	sp,sp,-64
    8000360c:	fc06                	sd	ra,56(sp)
    8000360e:	f822                	sd	s0,48(sp)
    80003610:	0080                	addi	s0,sp,64
  for(inum = 1; inum < sb.ninodes; inum++){
    80003612:	0001c717          	auipc	a4,0x1c
    80003616:	ac272703          	lw	a4,-1342(a4) # 8001f0d4 <sb+0xc>
    8000361a:	4785                	li	a5,1
    8000361c:	06e7f463          	bgeu	a5,a4,80003684 <ialloc+0x7a>
    80003620:	f426                	sd	s1,40(sp)
    80003622:	f04a                	sd	s2,32(sp)
    80003624:	ec4e                	sd	s3,24(sp)
    80003626:	e852                	sd	s4,16(sp)
    80003628:	e456                	sd	s5,8(sp)
    8000362a:	e05a                	sd	s6,0(sp)
    8000362c:	8aaa                	mv	s5,a0
    8000362e:	8b2e                	mv	s6,a1
    80003630:	4905                	li	s2,1
    bp = bread(dev, IBLOCK(inum, sb));
    80003632:	0001ca17          	auipc	s4,0x1c
    80003636:	a96a0a13          	addi	s4,s4,-1386 # 8001f0c8 <sb>
    8000363a:	00495593          	srli	a1,s2,0x4
    8000363e:	018a2783          	lw	a5,24(s4)
    80003642:	9dbd                	addw	a1,a1,a5
    80003644:	8556                	mv	a0,s5
    80003646:	00000097          	auipc	ra,0x0
    8000364a:	934080e7          	jalr	-1740(ra) # 80002f7a <bread>
    8000364e:	84aa                	mv	s1,a0
    dip = (struct dinode*)bp->data + inum%IPB;
    80003650:	05850993          	addi	s3,a0,88
    80003654:	00f97793          	andi	a5,s2,15
    80003658:	079a                	slli	a5,a5,0x6
    8000365a:	99be                	add	s3,s3,a5
    if(dip->type == 0){  // a free inode
    8000365c:	00099783          	lh	a5,0(s3)
    80003660:	cf9d                	beqz	a5,8000369e <ialloc+0x94>
    brelse(bp);
    80003662:	00000097          	auipc	ra,0x0
    80003666:	a48080e7          	jalr	-1464(ra) # 800030aa <brelse>
  for(inum = 1; inum < sb.ninodes; inum++){
    8000366a:	0905                	addi	s2,s2,1
    8000366c:	00ca2703          	lw	a4,12(s4)
    80003670:	0009079b          	sext.w	a5,s2
    80003674:	fce7e3e3          	bltu	a5,a4,8000363a <ialloc+0x30>
    80003678:	74a2                	ld	s1,40(sp)
    8000367a:	7902                	ld	s2,32(sp)
    8000367c:	69e2                	ld	s3,24(sp)
    8000367e:	6a42                	ld	s4,16(sp)
    80003680:	6aa2                	ld	s5,8(sp)
    80003682:	6b02                	ld	s6,0(sp)
  printf("ialloc: no inodes\n");
    80003684:	00005517          	auipc	a0,0x5
    80003688:	e1c50513          	addi	a0,a0,-484 # 800084a0 <etext+0x4a0>
    8000368c:	ffffd097          	auipc	ra,0xffffd
    80003690:	f1e080e7          	jalr	-226(ra) # 800005aa <printf>
  return 0;
    80003694:	4501                	li	a0,0
}
    80003696:	70e2                	ld	ra,56(sp)
    80003698:	7442                	ld	s0,48(sp)
    8000369a:	6121                	addi	sp,sp,64
    8000369c:	8082                	ret
      memset(dip, 0, sizeof(*dip));
    8000369e:	04000613          	li	a2,64
    800036a2:	4581                	li	a1,0
    800036a4:	854e                	mv	a0,s3
    800036a6:	ffffd097          	auipc	ra,0xffffd
    800036aa:	68e080e7          	jalr	1678(ra) # 80000d34 <memset>
      dip->type = type;
    800036ae:	01699023          	sh	s6,0(s3)
      log_write(bp);   // mark it allocated on the disk
    800036b2:	8526                	mv	a0,s1
    800036b4:	00001097          	auipc	ra,0x1
    800036b8:	ca0080e7          	jalr	-864(ra) # 80004354 <log_write>
      brelse(bp);
    800036bc:	8526                	mv	a0,s1
    800036be:	00000097          	auipc	ra,0x0
    800036c2:	9ec080e7          	jalr	-1556(ra) # 800030aa <brelse>
      return iget(dev, inum);
    800036c6:	0009059b          	sext.w	a1,s2
    800036ca:	8556                	mv	a0,s5
    800036cc:	00000097          	auipc	ra,0x0
    800036d0:	da2080e7          	jalr	-606(ra) # 8000346e <iget>
    800036d4:	74a2                	ld	s1,40(sp)
    800036d6:	7902                	ld	s2,32(sp)
    800036d8:	69e2                	ld	s3,24(sp)
    800036da:	6a42                	ld	s4,16(sp)
    800036dc:	6aa2                	ld	s5,8(sp)
    800036de:	6b02                	ld	s6,0(sp)
    800036e0:	bf5d                	j	80003696 <ialloc+0x8c>

00000000800036e2 <iupdate>:
{
    800036e2:	1101                	addi	sp,sp,-32
    800036e4:	ec06                	sd	ra,24(sp)
    800036e6:	e822                	sd	s0,16(sp)
    800036e8:	e426                	sd	s1,8(sp)
    800036ea:	e04a                	sd	s2,0(sp)
    800036ec:	1000                	addi	s0,sp,32
    800036ee:	84aa                	mv	s1,a0
  bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    800036f0:	415c                	lw	a5,4(a0)
    800036f2:	0047d79b          	srliw	a5,a5,0x4
    800036f6:	0001c597          	auipc	a1,0x1c
    800036fa:	9ea5a583          	lw	a1,-1558(a1) # 8001f0e0 <sb+0x18>
    800036fe:	9dbd                	addw	a1,a1,a5
    80003700:	4108                	lw	a0,0(a0)
    80003702:	00000097          	auipc	ra,0x0
    80003706:	878080e7          	jalr	-1928(ra) # 80002f7a <bread>
    8000370a:	892a                	mv	s2,a0
  dip = (struct dinode*)bp->data + ip->inum%IPB;
    8000370c:	05850793          	addi	a5,a0,88
    80003710:	40d8                	lw	a4,4(s1)
    80003712:	8b3d                	andi	a4,a4,15
    80003714:	071a                	slli	a4,a4,0x6
    80003716:	97ba                	add	a5,a5,a4
  dip->type = ip->type;
    80003718:	04449703          	lh	a4,68(s1)
    8000371c:	00e79023          	sh	a4,0(a5)
  dip->major = ip->major;
    80003720:	04649703          	lh	a4,70(s1)
    80003724:	00e79123          	sh	a4,2(a5)
  dip->minor = ip->minor;
    80003728:	04849703          	lh	a4,72(s1)
    8000372c:	00e79223          	sh	a4,4(a5)
  dip->nlink = ip->nlink;
    80003730:	04a49703          	lh	a4,74(s1)
    80003734:	00e79323          	sh	a4,6(a5)
  dip->size = ip->size;
    80003738:	44f8                	lw	a4,76(s1)
    8000373a:	c798                	sw	a4,8(a5)
  memmove(dip->addrs, ip->addrs, sizeof(ip->addrs));
    8000373c:	03400613          	li	a2,52
    80003740:	05048593          	addi	a1,s1,80
    80003744:	00c78513          	addi	a0,a5,12
    80003748:	ffffd097          	auipc	ra,0xffffd
    8000374c:	648080e7          	jalr	1608(ra) # 80000d90 <memmove>
  log_write(bp);
    80003750:	854a                	mv	a0,s2
    80003752:	00001097          	auipc	ra,0x1
    80003756:	c02080e7          	jalr	-1022(ra) # 80004354 <log_write>
  brelse(bp);
    8000375a:	854a                	mv	a0,s2
    8000375c:	00000097          	auipc	ra,0x0
    80003760:	94e080e7          	jalr	-1714(ra) # 800030aa <brelse>
}
    80003764:	60e2                	ld	ra,24(sp)
    80003766:	6442                	ld	s0,16(sp)
    80003768:	64a2                	ld	s1,8(sp)
    8000376a:	6902                	ld	s2,0(sp)
    8000376c:	6105                	addi	sp,sp,32
    8000376e:	8082                	ret

0000000080003770 <idup>:
{
    80003770:	1101                	addi	sp,sp,-32
    80003772:	ec06                	sd	ra,24(sp)
    80003774:	e822                	sd	s0,16(sp)
    80003776:	e426                	sd	s1,8(sp)
    80003778:	1000                	addi	s0,sp,32
    8000377a:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    8000377c:	0001c517          	auipc	a0,0x1c
    80003780:	96c50513          	addi	a0,a0,-1684 # 8001f0e8 <itable>
    80003784:	ffffd097          	auipc	ra,0xffffd
    80003788:	4b4080e7          	jalr	1204(ra) # 80000c38 <acquire>
  ip->ref++;
    8000378c:	449c                	lw	a5,8(s1)
    8000378e:	2785                	addiw	a5,a5,1
    80003790:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    80003792:	0001c517          	auipc	a0,0x1c
    80003796:	95650513          	addi	a0,a0,-1706 # 8001f0e8 <itable>
    8000379a:	ffffd097          	auipc	ra,0xffffd
    8000379e:	552080e7          	jalr	1362(ra) # 80000cec <release>
}
    800037a2:	8526                	mv	a0,s1
    800037a4:	60e2                	ld	ra,24(sp)
    800037a6:	6442                	ld	s0,16(sp)
    800037a8:	64a2                	ld	s1,8(sp)
    800037aa:	6105                	addi	sp,sp,32
    800037ac:	8082                	ret

00000000800037ae <ilock>:
{
    800037ae:	1101                	addi	sp,sp,-32
    800037b0:	ec06                	sd	ra,24(sp)
    800037b2:	e822                	sd	s0,16(sp)
    800037b4:	e426                	sd	s1,8(sp)
    800037b6:	1000                	addi	s0,sp,32
  if(ip == 0 || ip->ref < 1)
    800037b8:	c10d                	beqz	a0,800037da <ilock+0x2c>
    800037ba:	84aa                	mv	s1,a0
    800037bc:	451c                	lw	a5,8(a0)
    800037be:	00f05e63          	blez	a5,800037da <ilock+0x2c>
  acquiresleep(&ip->lock);
    800037c2:	0541                	addi	a0,a0,16
    800037c4:	00001097          	auipc	ra,0x1
    800037c8:	cae080e7          	jalr	-850(ra) # 80004472 <acquiresleep>
  if(ip->valid == 0){
    800037cc:	40bc                	lw	a5,64(s1)
    800037ce:	cf99                	beqz	a5,800037ec <ilock+0x3e>
}
    800037d0:	60e2                	ld	ra,24(sp)
    800037d2:	6442                	ld	s0,16(sp)
    800037d4:	64a2                	ld	s1,8(sp)
    800037d6:	6105                	addi	sp,sp,32
    800037d8:	8082                	ret
    800037da:	e04a                	sd	s2,0(sp)
    panic("ilock");
    800037dc:	00005517          	auipc	a0,0x5
    800037e0:	cdc50513          	addi	a0,a0,-804 # 800084b8 <etext+0x4b8>
    800037e4:	ffffd097          	auipc	ra,0xffffd
    800037e8:	d7c080e7          	jalr	-644(ra) # 80000560 <panic>
    800037ec:	e04a                	sd	s2,0(sp)
    bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    800037ee:	40dc                	lw	a5,4(s1)
    800037f0:	0047d79b          	srliw	a5,a5,0x4
    800037f4:	0001c597          	auipc	a1,0x1c
    800037f8:	8ec5a583          	lw	a1,-1812(a1) # 8001f0e0 <sb+0x18>
    800037fc:	9dbd                	addw	a1,a1,a5
    800037fe:	4088                	lw	a0,0(s1)
    80003800:	fffff097          	auipc	ra,0xfffff
    80003804:	77a080e7          	jalr	1914(ra) # 80002f7a <bread>
    80003808:	892a                	mv	s2,a0
    dip = (struct dinode*)bp->data + ip->inum%IPB;
    8000380a:	05850593          	addi	a1,a0,88
    8000380e:	40dc                	lw	a5,4(s1)
    80003810:	8bbd                	andi	a5,a5,15
    80003812:	079a                	slli	a5,a5,0x6
    80003814:	95be                	add	a1,a1,a5
    ip->type = dip->type;
    80003816:	00059783          	lh	a5,0(a1)
    8000381a:	04f49223          	sh	a5,68(s1)
    ip->major = dip->major;
    8000381e:	00259783          	lh	a5,2(a1)
    80003822:	04f49323          	sh	a5,70(s1)
    ip->minor = dip->minor;
    80003826:	00459783          	lh	a5,4(a1)
    8000382a:	04f49423          	sh	a5,72(s1)
    ip->nlink = dip->nlink;
    8000382e:	00659783          	lh	a5,6(a1)
    80003832:	04f49523          	sh	a5,74(s1)
    ip->size = dip->size;
    80003836:	459c                	lw	a5,8(a1)
    80003838:	c4fc                	sw	a5,76(s1)
    memmove(ip->addrs, dip->addrs, sizeof(ip->addrs));
    8000383a:	03400613          	li	a2,52
    8000383e:	05b1                	addi	a1,a1,12
    80003840:	05048513          	addi	a0,s1,80
    80003844:	ffffd097          	auipc	ra,0xffffd
    80003848:	54c080e7          	jalr	1356(ra) # 80000d90 <memmove>
    brelse(bp);
    8000384c:	854a                	mv	a0,s2
    8000384e:	00000097          	auipc	ra,0x0
    80003852:	85c080e7          	jalr	-1956(ra) # 800030aa <brelse>
    ip->valid = 1;
    80003856:	4785                	li	a5,1
    80003858:	c0bc                	sw	a5,64(s1)
    if(ip->type == 0)
    8000385a:	04449783          	lh	a5,68(s1)
    8000385e:	c399                	beqz	a5,80003864 <ilock+0xb6>
    80003860:	6902                	ld	s2,0(sp)
    80003862:	b7bd                	j	800037d0 <ilock+0x22>
      panic("ilock: no type");
    80003864:	00005517          	auipc	a0,0x5
    80003868:	c5c50513          	addi	a0,a0,-932 # 800084c0 <etext+0x4c0>
    8000386c:	ffffd097          	auipc	ra,0xffffd
    80003870:	cf4080e7          	jalr	-780(ra) # 80000560 <panic>

0000000080003874 <iunlock>:
{
    80003874:	1101                	addi	sp,sp,-32
    80003876:	ec06                	sd	ra,24(sp)
    80003878:	e822                	sd	s0,16(sp)
    8000387a:	e426                	sd	s1,8(sp)
    8000387c:	e04a                	sd	s2,0(sp)
    8000387e:	1000                	addi	s0,sp,32
  if(ip == 0 || !holdingsleep(&ip->lock) || ip->ref < 1)
    80003880:	c905                	beqz	a0,800038b0 <iunlock+0x3c>
    80003882:	84aa                	mv	s1,a0
    80003884:	01050913          	addi	s2,a0,16
    80003888:	854a                	mv	a0,s2
    8000388a:	00001097          	auipc	ra,0x1
    8000388e:	c82080e7          	jalr	-894(ra) # 8000450c <holdingsleep>
    80003892:	cd19                	beqz	a0,800038b0 <iunlock+0x3c>
    80003894:	449c                	lw	a5,8(s1)
    80003896:	00f05d63          	blez	a5,800038b0 <iunlock+0x3c>
  releasesleep(&ip->lock);
    8000389a:	854a                	mv	a0,s2
    8000389c:	00001097          	auipc	ra,0x1
    800038a0:	c2c080e7          	jalr	-980(ra) # 800044c8 <releasesleep>
}
    800038a4:	60e2                	ld	ra,24(sp)
    800038a6:	6442                	ld	s0,16(sp)
    800038a8:	64a2                	ld	s1,8(sp)
    800038aa:	6902                	ld	s2,0(sp)
    800038ac:	6105                	addi	sp,sp,32
    800038ae:	8082                	ret
    panic("iunlock");
    800038b0:	00005517          	auipc	a0,0x5
    800038b4:	c2050513          	addi	a0,a0,-992 # 800084d0 <etext+0x4d0>
    800038b8:	ffffd097          	auipc	ra,0xffffd
    800038bc:	ca8080e7          	jalr	-856(ra) # 80000560 <panic>

00000000800038c0 <itrunc>:

// Truncate inode (discard contents).
// Caller must hold ip->lock.
void
itrunc(struct inode *ip)
{
    800038c0:	7179                	addi	sp,sp,-48
    800038c2:	f406                	sd	ra,40(sp)
    800038c4:	f022                	sd	s0,32(sp)
    800038c6:	ec26                	sd	s1,24(sp)
    800038c8:	e84a                	sd	s2,16(sp)
    800038ca:	e44e                	sd	s3,8(sp)
    800038cc:	1800                	addi	s0,sp,48
    800038ce:	89aa                	mv	s3,a0
  int i, j;
  struct buf *bp;
  uint *a;

  for(i = 0; i < NDIRECT; i++){
    800038d0:	05050493          	addi	s1,a0,80
    800038d4:	08050913          	addi	s2,a0,128
    800038d8:	a021                	j	800038e0 <itrunc+0x20>
    800038da:	0491                	addi	s1,s1,4
    800038dc:	01248d63          	beq	s1,s2,800038f6 <itrunc+0x36>
    if(ip->addrs[i]){
    800038e0:	408c                	lw	a1,0(s1)
    800038e2:	dde5                	beqz	a1,800038da <itrunc+0x1a>
      bfree(ip->dev, ip->addrs[i]);
    800038e4:	0009a503          	lw	a0,0(s3)
    800038e8:	00000097          	auipc	ra,0x0
    800038ec:	8d6080e7          	jalr	-1834(ra) # 800031be <bfree>
      ip->addrs[i] = 0;
    800038f0:	0004a023          	sw	zero,0(s1)
    800038f4:	b7dd                	j	800038da <itrunc+0x1a>
    }
  }

  if(ip->addrs[NDIRECT]){
    800038f6:	0809a583          	lw	a1,128(s3)
    800038fa:	ed99                	bnez	a1,80003918 <itrunc+0x58>
    brelse(bp);
    bfree(ip->dev, ip->addrs[NDIRECT]);
    ip->addrs[NDIRECT] = 0;
  }

  ip->size = 0;
    800038fc:	0409a623          	sw	zero,76(s3)
  iupdate(ip);
    80003900:	854e                	mv	a0,s3
    80003902:	00000097          	auipc	ra,0x0
    80003906:	de0080e7          	jalr	-544(ra) # 800036e2 <iupdate>
}
    8000390a:	70a2                	ld	ra,40(sp)
    8000390c:	7402                	ld	s0,32(sp)
    8000390e:	64e2                	ld	s1,24(sp)
    80003910:	6942                	ld	s2,16(sp)
    80003912:	69a2                	ld	s3,8(sp)
    80003914:	6145                	addi	sp,sp,48
    80003916:	8082                	ret
    80003918:	e052                	sd	s4,0(sp)
    bp = bread(ip->dev, ip->addrs[NDIRECT]);
    8000391a:	0009a503          	lw	a0,0(s3)
    8000391e:	fffff097          	auipc	ra,0xfffff
    80003922:	65c080e7          	jalr	1628(ra) # 80002f7a <bread>
    80003926:	8a2a                	mv	s4,a0
    for(j = 0; j < NINDIRECT; j++){
    80003928:	05850493          	addi	s1,a0,88
    8000392c:	45850913          	addi	s2,a0,1112
    80003930:	a021                	j	80003938 <itrunc+0x78>
    80003932:	0491                	addi	s1,s1,4
    80003934:	01248b63          	beq	s1,s2,8000394a <itrunc+0x8a>
      if(a[j])
    80003938:	408c                	lw	a1,0(s1)
    8000393a:	dde5                	beqz	a1,80003932 <itrunc+0x72>
        bfree(ip->dev, a[j]);
    8000393c:	0009a503          	lw	a0,0(s3)
    80003940:	00000097          	auipc	ra,0x0
    80003944:	87e080e7          	jalr	-1922(ra) # 800031be <bfree>
    80003948:	b7ed                	j	80003932 <itrunc+0x72>
    brelse(bp);
    8000394a:	8552                	mv	a0,s4
    8000394c:	fffff097          	auipc	ra,0xfffff
    80003950:	75e080e7          	jalr	1886(ra) # 800030aa <brelse>
    bfree(ip->dev, ip->addrs[NDIRECT]);
    80003954:	0809a583          	lw	a1,128(s3)
    80003958:	0009a503          	lw	a0,0(s3)
    8000395c:	00000097          	auipc	ra,0x0
    80003960:	862080e7          	jalr	-1950(ra) # 800031be <bfree>
    ip->addrs[NDIRECT] = 0;
    80003964:	0809a023          	sw	zero,128(s3)
    80003968:	6a02                	ld	s4,0(sp)
    8000396a:	bf49                	j	800038fc <itrunc+0x3c>

000000008000396c <iput>:
{
    8000396c:	1101                	addi	sp,sp,-32
    8000396e:	ec06                	sd	ra,24(sp)
    80003970:	e822                	sd	s0,16(sp)
    80003972:	e426                	sd	s1,8(sp)
    80003974:	1000                	addi	s0,sp,32
    80003976:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    80003978:	0001b517          	auipc	a0,0x1b
    8000397c:	77050513          	addi	a0,a0,1904 # 8001f0e8 <itable>
    80003980:	ffffd097          	auipc	ra,0xffffd
    80003984:	2b8080e7          	jalr	696(ra) # 80000c38 <acquire>
  if(ip->ref == 1 && ip->valid && ip->nlink == 0){
    80003988:	4498                	lw	a4,8(s1)
    8000398a:	4785                	li	a5,1
    8000398c:	02f70263          	beq	a4,a5,800039b0 <iput+0x44>
  ip->ref--;
    80003990:	449c                	lw	a5,8(s1)
    80003992:	37fd                	addiw	a5,a5,-1
    80003994:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    80003996:	0001b517          	auipc	a0,0x1b
    8000399a:	75250513          	addi	a0,a0,1874 # 8001f0e8 <itable>
    8000399e:	ffffd097          	auipc	ra,0xffffd
    800039a2:	34e080e7          	jalr	846(ra) # 80000cec <release>
}
    800039a6:	60e2                	ld	ra,24(sp)
    800039a8:	6442                	ld	s0,16(sp)
    800039aa:	64a2                	ld	s1,8(sp)
    800039ac:	6105                	addi	sp,sp,32
    800039ae:	8082                	ret
  if(ip->ref == 1 && ip->valid && ip->nlink == 0){
    800039b0:	40bc                	lw	a5,64(s1)
    800039b2:	dff9                	beqz	a5,80003990 <iput+0x24>
    800039b4:	04a49783          	lh	a5,74(s1)
    800039b8:	ffe1                	bnez	a5,80003990 <iput+0x24>
    800039ba:	e04a                	sd	s2,0(sp)
    acquiresleep(&ip->lock);
    800039bc:	01048913          	addi	s2,s1,16
    800039c0:	854a                	mv	a0,s2
    800039c2:	00001097          	auipc	ra,0x1
    800039c6:	ab0080e7          	jalr	-1360(ra) # 80004472 <acquiresleep>
    release(&itable.lock);
    800039ca:	0001b517          	auipc	a0,0x1b
    800039ce:	71e50513          	addi	a0,a0,1822 # 8001f0e8 <itable>
    800039d2:	ffffd097          	auipc	ra,0xffffd
    800039d6:	31a080e7          	jalr	794(ra) # 80000cec <release>
    itrunc(ip);
    800039da:	8526                	mv	a0,s1
    800039dc:	00000097          	auipc	ra,0x0
    800039e0:	ee4080e7          	jalr	-284(ra) # 800038c0 <itrunc>
    ip->type = 0;
    800039e4:	04049223          	sh	zero,68(s1)
    iupdate(ip);
    800039e8:	8526                	mv	a0,s1
    800039ea:	00000097          	auipc	ra,0x0
    800039ee:	cf8080e7          	jalr	-776(ra) # 800036e2 <iupdate>
    ip->valid = 0;
    800039f2:	0404a023          	sw	zero,64(s1)
    releasesleep(&ip->lock);
    800039f6:	854a                	mv	a0,s2
    800039f8:	00001097          	auipc	ra,0x1
    800039fc:	ad0080e7          	jalr	-1328(ra) # 800044c8 <releasesleep>
    acquire(&itable.lock);
    80003a00:	0001b517          	auipc	a0,0x1b
    80003a04:	6e850513          	addi	a0,a0,1768 # 8001f0e8 <itable>
    80003a08:	ffffd097          	auipc	ra,0xffffd
    80003a0c:	230080e7          	jalr	560(ra) # 80000c38 <acquire>
    80003a10:	6902                	ld	s2,0(sp)
    80003a12:	bfbd                	j	80003990 <iput+0x24>

0000000080003a14 <iunlockput>:
{
    80003a14:	1101                	addi	sp,sp,-32
    80003a16:	ec06                	sd	ra,24(sp)
    80003a18:	e822                	sd	s0,16(sp)
    80003a1a:	e426                	sd	s1,8(sp)
    80003a1c:	1000                	addi	s0,sp,32
    80003a1e:	84aa                	mv	s1,a0
  iunlock(ip);
    80003a20:	00000097          	auipc	ra,0x0
    80003a24:	e54080e7          	jalr	-428(ra) # 80003874 <iunlock>
  iput(ip);
    80003a28:	8526                	mv	a0,s1
    80003a2a:	00000097          	auipc	ra,0x0
    80003a2e:	f42080e7          	jalr	-190(ra) # 8000396c <iput>
}
    80003a32:	60e2                	ld	ra,24(sp)
    80003a34:	6442                	ld	s0,16(sp)
    80003a36:	64a2                	ld	s1,8(sp)
    80003a38:	6105                	addi	sp,sp,32
    80003a3a:	8082                	ret

0000000080003a3c <stati>:

// Copy stat information from inode.
// Caller must hold ip->lock.
void
stati(struct inode *ip, struct stat *st)
{
    80003a3c:	1141                	addi	sp,sp,-16
    80003a3e:	e422                	sd	s0,8(sp)
    80003a40:	0800                	addi	s0,sp,16
  st->dev = ip->dev;
    80003a42:	411c                	lw	a5,0(a0)
    80003a44:	c19c                	sw	a5,0(a1)
  st->ino = ip->inum;
    80003a46:	415c                	lw	a5,4(a0)
    80003a48:	c1dc                	sw	a5,4(a1)
  st->type = ip->type;
    80003a4a:	04451783          	lh	a5,68(a0)
    80003a4e:	00f59423          	sh	a5,8(a1)
  st->nlink = ip->nlink;
    80003a52:	04a51783          	lh	a5,74(a0)
    80003a56:	00f59523          	sh	a5,10(a1)
  st->size = ip->size;
    80003a5a:	04c56783          	lwu	a5,76(a0)
    80003a5e:	e99c                	sd	a5,16(a1)
}
    80003a60:	6422                	ld	s0,8(sp)
    80003a62:	0141                	addi	sp,sp,16
    80003a64:	8082                	ret

0000000080003a66 <readi>:
readi(struct inode *ip, int user_dst, uint64 dst, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if(off > ip->size || off + n < off)
    80003a66:	457c                	lw	a5,76(a0)
    80003a68:	10d7e563          	bltu	a5,a3,80003b72 <readi+0x10c>
{
    80003a6c:	7159                	addi	sp,sp,-112
    80003a6e:	f486                	sd	ra,104(sp)
    80003a70:	f0a2                	sd	s0,96(sp)
    80003a72:	eca6                	sd	s1,88(sp)
    80003a74:	e0d2                	sd	s4,64(sp)
    80003a76:	fc56                	sd	s5,56(sp)
    80003a78:	f85a                	sd	s6,48(sp)
    80003a7a:	f45e                	sd	s7,40(sp)
    80003a7c:	1880                	addi	s0,sp,112
    80003a7e:	8b2a                	mv	s6,a0
    80003a80:	8bae                	mv	s7,a1
    80003a82:	8a32                	mv	s4,a2
    80003a84:	84b6                	mv	s1,a3
    80003a86:	8aba                	mv	s5,a4
  if(off > ip->size || off + n < off)
    80003a88:	9f35                	addw	a4,a4,a3
    return 0;
    80003a8a:	4501                	li	a0,0
  if(off > ip->size || off + n < off)
    80003a8c:	0cd76a63          	bltu	a4,a3,80003b60 <readi+0xfa>
    80003a90:	e4ce                	sd	s3,72(sp)
  if(off + n > ip->size)
    80003a92:	00e7f463          	bgeu	a5,a4,80003a9a <readi+0x34>
    n = ip->size - off;
    80003a96:	40d78abb          	subw	s5,a5,a3

  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    80003a9a:	0a0a8963          	beqz	s5,80003b4c <readi+0xe6>
    80003a9e:	e8ca                	sd	s2,80(sp)
    80003aa0:	f062                	sd	s8,32(sp)
    80003aa2:	ec66                	sd	s9,24(sp)
    80003aa4:	e86a                	sd	s10,16(sp)
    80003aa6:	e46e                	sd	s11,8(sp)
    80003aa8:	4981                	li	s3,0
    uint addr = bmap(ip, off/BSIZE);
    if(addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off%BSIZE);
    80003aaa:	40000c93          	li	s9,1024
    if(either_copyout(user_dst, dst, bp->data + (off % BSIZE), m) == -1) {
    80003aae:	5c7d                	li	s8,-1
    80003ab0:	a82d                	j	80003aea <readi+0x84>
    80003ab2:	020d1d93          	slli	s11,s10,0x20
    80003ab6:	020ddd93          	srli	s11,s11,0x20
    80003aba:	05890613          	addi	a2,s2,88
    80003abe:	86ee                	mv	a3,s11
    80003ac0:	963a                	add	a2,a2,a4
    80003ac2:	85d2                	mv	a1,s4
    80003ac4:	855e                	mv	a0,s7
    80003ac6:	fffff097          	auipc	ra,0xfffff
    80003aca:	a36080e7          	jalr	-1482(ra) # 800024fc <either_copyout>
    80003ace:	05850d63          	beq	a0,s8,80003b28 <readi+0xc2>
      brelse(bp);
      tot = -1;
      break;
    }
    brelse(bp);
    80003ad2:	854a                	mv	a0,s2
    80003ad4:	fffff097          	auipc	ra,0xfffff
    80003ad8:	5d6080e7          	jalr	1494(ra) # 800030aa <brelse>
  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    80003adc:	013d09bb          	addw	s3,s10,s3
    80003ae0:	009d04bb          	addw	s1,s10,s1
    80003ae4:	9a6e                	add	s4,s4,s11
    80003ae6:	0559fd63          	bgeu	s3,s5,80003b40 <readi+0xda>
    uint addr = bmap(ip, off/BSIZE);
    80003aea:	00a4d59b          	srliw	a1,s1,0xa
    80003aee:	855a                	mv	a0,s6
    80003af0:	00000097          	auipc	ra,0x0
    80003af4:	88e080e7          	jalr	-1906(ra) # 8000337e <bmap>
    80003af8:	0005059b          	sext.w	a1,a0
    if(addr == 0)
    80003afc:	c9b1                	beqz	a1,80003b50 <readi+0xea>
    bp = bread(ip->dev, addr);
    80003afe:	000b2503          	lw	a0,0(s6)
    80003b02:	fffff097          	auipc	ra,0xfffff
    80003b06:	478080e7          	jalr	1144(ra) # 80002f7a <bread>
    80003b0a:	892a                	mv	s2,a0
    m = min(n - tot, BSIZE - off%BSIZE);
    80003b0c:	3ff4f713          	andi	a4,s1,1023
    80003b10:	40ec87bb          	subw	a5,s9,a4
    80003b14:	413a86bb          	subw	a3,s5,s3
    80003b18:	8d3e                	mv	s10,a5
    80003b1a:	2781                	sext.w	a5,a5
    80003b1c:	0006861b          	sext.w	a2,a3
    80003b20:	f8f679e3          	bgeu	a2,a5,80003ab2 <readi+0x4c>
    80003b24:	8d36                	mv	s10,a3
    80003b26:	b771                	j	80003ab2 <readi+0x4c>
      brelse(bp);
    80003b28:	854a                	mv	a0,s2
    80003b2a:	fffff097          	auipc	ra,0xfffff
    80003b2e:	580080e7          	jalr	1408(ra) # 800030aa <brelse>
      tot = -1;
    80003b32:	59fd                	li	s3,-1
      break;
    80003b34:	6946                	ld	s2,80(sp)
    80003b36:	7c02                	ld	s8,32(sp)
    80003b38:	6ce2                	ld	s9,24(sp)
    80003b3a:	6d42                	ld	s10,16(sp)
    80003b3c:	6da2                	ld	s11,8(sp)
    80003b3e:	a831                	j	80003b5a <readi+0xf4>
    80003b40:	6946                	ld	s2,80(sp)
    80003b42:	7c02                	ld	s8,32(sp)
    80003b44:	6ce2                	ld	s9,24(sp)
    80003b46:	6d42                	ld	s10,16(sp)
    80003b48:	6da2                	ld	s11,8(sp)
    80003b4a:	a801                	j	80003b5a <readi+0xf4>
  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    80003b4c:	89d6                	mv	s3,s5
    80003b4e:	a031                	j	80003b5a <readi+0xf4>
    80003b50:	6946                	ld	s2,80(sp)
    80003b52:	7c02                	ld	s8,32(sp)
    80003b54:	6ce2                	ld	s9,24(sp)
    80003b56:	6d42                	ld	s10,16(sp)
    80003b58:	6da2                	ld	s11,8(sp)
  }
  return tot;
    80003b5a:	0009851b          	sext.w	a0,s3
    80003b5e:	69a6                	ld	s3,72(sp)
}
    80003b60:	70a6                	ld	ra,104(sp)
    80003b62:	7406                	ld	s0,96(sp)
    80003b64:	64e6                	ld	s1,88(sp)
    80003b66:	6a06                	ld	s4,64(sp)
    80003b68:	7ae2                	ld	s5,56(sp)
    80003b6a:	7b42                	ld	s6,48(sp)
    80003b6c:	7ba2                	ld	s7,40(sp)
    80003b6e:	6165                	addi	sp,sp,112
    80003b70:	8082                	ret
    return 0;
    80003b72:	4501                	li	a0,0
}
    80003b74:	8082                	ret

0000000080003b76 <writei>:
writei(struct inode *ip, int user_src, uint64 src, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if(off > ip->size || off + n < off)
    80003b76:	457c                	lw	a5,76(a0)
    80003b78:	10d7ee63          	bltu	a5,a3,80003c94 <writei+0x11e>
{
    80003b7c:	7159                	addi	sp,sp,-112
    80003b7e:	f486                	sd	ra,104(sp)
    80003b80:	f0a2                	sd	s0,96(sp)
    80003b82:	e8ca                	sd	s2,80(sp)
    80003b84:	e0d2                	sd	s4,64(sp)
    80003b86:	fc56                	sd	s5,56(sp)
    80003b88:	f85a                	sd	s6,48(sp)
    80003b8a:	f45e                	sd	s7,40(sp)
    80003b8c:	1880                	addi	s0,sp,112
    80003b8e:	8aaa                	mv	s5,a0
    80003b90:	8bae                	mv	s7,a1
    80003b92:	8a32                	mv	s4,a2
    80003b94:	8936                	mv	s2,a3
    80003b96:	8b3a                	mv	s6,a4
  if(off > ip->size || off + n < off)
    80003b98:	00e687bb          	addw	a5,a3,a4
    80003b9c:	0ed7ee63          	bltu	a5,a3,80003c98 <writei+0x122>
    return -1;
  if(off + n > MAXFILE*BSIZE)
    80003ba0:	00043737          	lui	a4,0x43
    80003ba4:	0ef76c63          	bltu	a4,a5,80003c9c <writei+0x126>
    80003ba8:	e4ce                	sd	s3,72(sp)
    return -1;

  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    80003baa:	0c0b0d63          	beqz	s6,80003c84 <writei+0x10e>
    80003bae:	eca6                	sd	s1,88(sp)
    80003bb0:	f062                	sd	s8,32(sp)
    80003bb2:	ec66                	sd	s9,24(sp)
    80003bb4:	e86a                	sd	s10,16(sp)
    80003bb6:	e46e                	sd	s11,8(sp)
    80003bb8:	4981                	li	s3,0
    uint addr = bmap(ip, off/BSIZE);
    if(addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off%BSIZE);
    80003bba:	40000c93          	li	s9,1024
    if(either_copyin(bp->data + (off % BSIZE), user_src, src, m) == -1) {
    80003bbe:	5c7d                	li	s8,-1
    80003bc0:	a091                	j	80003c04 <writei+0x8e>
    80003bc2:	020d1d93          	slli	s11,s10,0x20
    80003bc6:	020ddd93          	srli	s11,s11,0x20
    80003bca:	05848513          	addi	a0,s1,88
    80003bce:	86ee                	mv	a3,s11
    80003bd0:	8652                	mv	a2,s4
    80003bd2:	85de                	mv	a1,s7
    80003bd4:	953a                	add	a0,a0,a4
    80003bd6:	fffff097          	auipc	ra,0xfffff
    80003bda:	97c080e7          	jalr	-1668(ra) # 80002552 <either_copyin>
    80003bde:	07850263          	beq	a0,s8,80003c42 <writei+0xcc>
      brelse(bp);
      break;
    }
    log_write(bp);
    80003be2:	8526                	mv	a0,s1
    80003be4:	00000097          	auipc	ra,0x0
    80003be8:	770080e7          	jalr	1904(ra) # 80004354 <log_write>
    brelse(bp);
    80003bec:	8526                	mv	a0,s1
    80003bee:	fffff097          	auipc	ra,0xfffff
    80003bf2:	4bc080e7          	jalr	1212(ra) # 800030aa <brelse>
  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    80003bf6:	013d09bb          	addw	s3,s10,s3
    80003bfa:	012d093b          	addw	s2,s10,s2
    80003bfe:	9a6e                	add	s4,s4,s11
    80003c00:	0569f663          	bgeu	s3,s6,80003c4c <writei+0xd6>
    uint addr = bmap(ip, off/BSIZE);
    80003c04:	00a9559b          	srliw	a1,s2,0xa
    80003c08:	8556                	mv	a0,s5
    80003c0a:	fffff097          	auipc	ra,0xfffff
    80003c0e:	774080e7          	jalr	1908(ra) # 8000337e <bmap>
    80003c12:	0005059b          	sext.w	a1,a0
    if(addr == 0)
    80003c16:	c99d                	beqz	a1,80003c4c <writei+0xd6>
    bp = bread(ip->dev, addr);
    80003c18:	000aa503          	lw	a0,0(s5)
    80003c1c:	fffff097          	auipc	ra,0xfffff
    80003c20:	35e080e7          	jalr	862(ra) # 80002f7a <bread>
    80003c24:	84aa                	mv	s1,a0
    m = min(n - tot, BSIZE - off%BSIZE);
    80003c26:	3ff97713          	andi	a4,s2,1023
    80003c2a:	40ec87bb          	subw	a5,s9,a4
    80003c2e:	413b06bb          	subw	a3,s6,s3
    80003c32:	8d3e                	mv	s10,a5
    80003c34:	2781                	sext.w	a5,a5
    80003c36:	0006861b          	sext.w	a2,a3
    80003c3a:	f8f674e3          	bgeu	a2,a5,80003bc2 <writei+0x4c>
    80003c3e:	8d36                	mv	s10,a3
    80003c40:	b749                	j	80003bc2 <writei+0x4c>
      brelse(bp);
    80003c42:	8526                	mv	a0,s1
    80003c44:	fffff097          	auipc	ra,0xfffff
    80003c48:	466080e7          	jalr	1126(ra) # 800030aa <brelse>
  }

  if(off > ip->size)
    80003c4c:	04caa783          	lw	a5,76(s5)
    80003c50:	0327fc63          	bgeu	a5,s2,80003c88 <writei+0x112>
    ip->size = off;
    80003c54:	052aa623          	sw	s2,76(s5)
    80003c58:	64e6                	ld	s1,88(sp)
    80003c5a:	7c02                	ld	s8,32(sp)
    80003c5c:	6ce2                	ld	s9,24(sp)
    80003c5e:	6d42                	ld	s10,16(sp)
    80003c60:	6da2                	ld	s11,8(sp)

  // write the i-node back to disk even if the size didn't change
  // because the loop above might have called bmap() and added a new
  // block to ip->addrs[].
  iupdate(ip);
    80003c62:	8556                	mv	a0,s5
    80003c64:	00000097          	auipc	ra,0x0
    80003c68:	a7e080e7          	jalr	-1410(ra) # 800036e2 <iupdate>

  return tot;
    80003c6c:	0009851b          	sext.w	a0,s3
    80003c70:	69a6                	ld	s3,72(sp)
}
    80003c72:	70a6                	ld	ra,104(sp)
    80003c74:	7406                	ld	s0,96(sp)
    80003c76:	6946                	ld	s2,80(sp)
    80003c78:	6a06                	ld	s4,64(sp)
    80003c7a:	7ae2                	ld	s5,56(sp)
    80003c7c:	7b42                	ld	s6,48(sp)
    80003c7e:	7ba2                	ld	s7,40(sp)
    80003c80:	6165                	addi	sp,sp,112
    80003c82:	8082                	ret
  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    80003c84:	89da                	mv	s3,s6
    80003c86:	bff1                	j	80003c62 <writei+0xec>
    80003c88:	64e6                	ld	s1,88(sp)
    80003c8a:	7c02                	ld	s8,32(sp)
    80003c8c:	6ce2                	ld	s9,24(sp)
    80003c8e:	6d42                	ld	s10,16(sp)
    80003c90:	6da2                	ld	s11,8(sp)
    80003c92:	bfc1                	j	80003c62 <writei+0xec>
    return -1;
    80003c94:	557d                	li	a0,-1
}
    80003c96:	8082                	ret
    return -1;
    80003c98:	557d                	li	a0,-1
    80003c9a:	bfe1                	j	80003c72 <writei+0xfc>
    return -1;
    80003c9c:	557d                	li	a0,-1
    80003c9e:	bfd1                	j	80003c72 <writei+0xfc>

0000000080003ca0 <namecmp>:

// Directories

int
namecmp(const char *s, const char *t)
{
    80003ca0:	1141                	addi	sp,sp,-16
    80003ca2:	e406                	sd	ra,8(sp)
    80003ca4:	e022                	sd	s0,0(sp)
    80003ca6:	0800                	addi	s0,sp,16
  return strncmp(s, t, DIRSIZ);
    80003ca8:	4639                	li	a2,14
    80003caa:	ffffd097          	auipc	ra,0xffffd
    80003cae:	15a080e7          	jalr	346(ra) # 80000e04 <strncmp>
}
    80003cb2:	60a2                	ld	ra,8(sp)
    80003cb4:	6402                	ld	s0,0(sp)
    80003cb6:	0141                	addi	sp,sp,16
    80003cb8:	8082                	ret

0000000080003cba <dirlookup>:

// Look for a directory entry in a directory.
// If found, set *poff to byte offset of entry.
struct inode*
dirlookup(struct inode *dp, char *name, uint *poff)
{
    80003cba:	7139                	addi	sp,sp,-64
    80003cbc:	fc06                	sd	ra,56(sp)
    80003cbe:	f822                	sd	s0,48(sp)
    80003cc0:	f426                	sd	s1,40(sp)
    80003cc2:	f04a                	sd	s2,32(sp)
    80003cc4:	ec4e                	sd	s3,24(sp)
    80003cc6:	e852                	sd	s4,16(sp)
    80003cc8:	0080                	addi	s0,sp,64
  uint off, inum;
  struct dirent de;

  if(dp->type != T_DIR)
    80003cca:	04451703          	lh	a4,68(a0)
    80003cce:	4785                	li	a5,1
    80003cd0:	00f71a63          	bne	a4,a5,80003ce4 <dirlookup+0x2a>
    80003cd4:	892a                	mv	s2,a0
    80003cd6:	89ae                	mv	s3,a1
    80003cd8:	8a32                	mv	s4,a2
    panic("dirlookup not DIR");

  for(off = 0; off < dp->size; off += sizeof(de)){
    80003cda:	457c                	lw	a5,76(a0)
    80003cdc:	4481                	li	s1,0
      inum = de.inum;
      return iget(dp->dev, inum);
    }
  }

  return 0;
    80003cde:	4501                	li	a0,0
  for(off = 0; off < dp->size; off += sizeof(de)){
    80003ce0:	e79d                	bnez	a5,80003d0e <dirlookup+0x54>
    80003ce2:	a8a5                	j	80003d5a <dirlookup+0xa0>
    panic("dirlookup not DIR");
    80003ce4:	00004517          	auipc	a0,0x4
    80003ce8:	7f450513          	addi	a0,a0,2036 # 800084d8 <etext+0x4d8>
    80003cec:	ffffd097          	auipc	ra,0xffffd
    80003cf0:	874080e7          	jalr	-1932(ra) # 80000560 <panic>
      panic("dirlookup read");
    80003cf4:	00004517          	auipc	a0,0x4
    80003cf8:	7fc50513          	addi	a0,a0,2044 # 800084f0 <etext+0x4f0>
    80003cfc:	ffffd097          	auipc	ra,0xffffd
    80003d00:	864080e7          	jalr	-1948(ra) # 80000560 <panic>
  for(off = 0; off < dp->size; off += sizeof(de)){
    80003d04:	24c1                	addiw	s1,s1,16
    80003d06:	04c92783          	lw	a5,76(s2)
    80003d0a:	04f4f763          	bgeu	s1,a5,80003d58 <dirlookup+0x9e>
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003d0e:	4741                	li	a4,16
    80003d10:	86a6                	mv	a3,s1
    80003d12:	fc040613          	addi	a2,s0,-64
    80003d16:	4581                	li	a1,0
    80003d18:	854a                	mv	a0,s2
    80003d1a:	00000097          	auipc	ra,0x0
    80003d1e:	d4c080e7          	jalr	-692(ra) # 80003a66 <readi>
    80003d22:	47c1                	li	a5,16
    80003d24:	fcf518e3          	bne	a0,a5,80003cf4 <dirlookup+0x3a>
    if(de.inum == 0)
    80003d28:	fc045783          	lhu	a5,-64(s0)
    80003d2c:	dfe1                	beqz	a5,80003d04 <dirlookup+0x4a>
    if(namecmp(name, de.name) == 0){
    80003d2e:	fc240593          	addi	a1,s0,-62
    80003d32:	854e                	mv	a0,s3
    80003d34:	00000097          	auipc	ra,0x0
    80003d38:	f6c080e7          	jalr	-148(ra) # 80003ca0 <namecmp>
    80003d3c:	f561                	bnez	a0,80003d04 <dirlookup+0x4a>
      if(poff)
    80003d3e:	000a0463          	beqz	s4,80003d46 <dirlookup+0x8c>
        *poff = off;
    80003d42:	009a2023          	sw	s1,0(s4)
      return iget(dp->dev, inum);
    80003d46:	fc045583          	lhu	a1,-64(s0)
    80003d4a:	00092503          	lw	a0,0(s2)
    80003d4e:	fffff097          	auipc	ra,0xfffff
    80003d52:	720080e7          	jalr	1824(ra) # 8000346e <iget>
    80003d56:	a011                	j	80003d5a <dirlookup+0xa0>
  return 0;
    80003d58:	4501                	li	a0,0
}
    80003d5a:	70e2                	ld	ra,56(sp)
    80003d5c:	7442                	ld	s0,48(sp)
    80003d5e:	74a2                	ld	s1,40(sp)
    80003d60:	7902                	ld	s2,32(sp)
    80003d62:	69e2                	ld	s3,24(sp)
    80003d64:	6a42                	ld	s4,16(sp)
    80003d66:	6121                	addi	sp,sp,64
    80003d68:	8082                	ret

0000000080003d6a <namex>:
// If parent != 0, return the inode for the parent and copy the final
// path element into name, which must have room for DIRSIZ bytes.
// Must be called inside a transaction since it calls iput().
static struct inode*
namex(char *path, int nameiparent, char *name)
{
    80003d6a:	711d                	addi	sp,sp,-96
    80003d6c:	ec86                	sd	ra,88(sp)
    80003d6e:	e8a2                	sd	s0,80(sp)
    80003d70:	e4a6                	sd	s1,72(sp)
    80003d72:	e0ca                	sd	s2,64(sp)
    80003d74:	fc4e                	sd	s3,56(sp)
    80003d76:	f852                	sd	s4,48(sp)
    80003d78:	f456                	sd	s5,40(sp)
    80003d7a:	f05a                	sd	s6,32(sp)
    80003d7c:	ec5e                	sd	s7,24(sp)
    80003d7e:	e862                	sd	s8,16(sp)
    80003d80:	e466                	sd	s9,8(sp)
    80003d82:	1080                	addi	s0,sp,96
    80003d84:	84aa                	mv	s1,a0
    80003d86:	8b2e                	mv	s6,a1
    80003d88:	8ab2                	mv	s5,a2
  struct inode *ip, *next;

  if(*path == '/')
    80003d8a:	00054703          	lbu	a4,0(a0)
    80003d8e:	02f00793          	li	a5,47
    80003d92:	02f70263          	beq	a4,a5,80003db6 <namex+0x4c>
    ip = iget(ROOTDEV, ROOTINO);
  else
    ip = idup(myproc()->cwd);
    80003d96:	ffffe097          	auipc	ra,0xffffe
    80003d9a:	cb4080e7          	jalr	-844(ra) # 80001a4a <myproc>
    80003d9e:	15053503          	ld	a0,336(a0)
    80003da2:	00000097          	auipc	ra,0x0
    80003da6:	9ce080e7          	jalr	-1586(ra) # 80003770 <idup>
    80003daa:	8a2a                	mv	s4,a0
  while(*path == '/')
    80003dac:	02f00913          	li	s2,47
  if(len >= DIRSIZ)
    80003db0:	4c35                	li	s8,13

  while((path = skipelem(path, name)) != 0){
    ilock(ip);
    if(ip->type != T_DIR){
    80003db2:	4b85                	li	s7,1
    80003db4:	a875                	j	80003e70 <namex+0x106>
    ip = iget(ROOTDEV, ROOTINO);
    80003db6:	4585                	li	a1,1
    80003db8:	4505                	li	a0,1
    80003dba:	fffff097          	auipc	ra,0xfffff
    80003dbe:	6b4080e7          	jalr	1716(ra) # 8000346e <iget>
    80003dc2:	8a2a                	mv	s4,a0
    80003dc4:	b7e5                	j	80003dac <namex+0x42>
      iunlockput(ip);
    80003dc6:	8552                	mv	a0,s4
    80003dc8:	00000097          	auipc	ra,0x0
    80003dcc:	c4c080e7          	jalr	-948(ra) # 80003a14 <iunlockput>
      return 0;
    80003dd0:	4a01                	li	s4,0
  if(nameiparent){
    iput(ip);
    return 0;
  }
  return ip;
}
    80003dd2:	8552                	mv	a0,s4
    80003dd4:	60e6                	ld	ra,88(sp)
    80003dd6:	6446                	ld	s0,80(sp)
    80003dd8:	64a6                	ld	s1,72(sp)
    80003dda:	6906                	ld	s2,64(sp)
    80003ddc:	79e2                	ld	s3,56(sp)
    80003dde:	7a42                	ld	s4,48(sp)
    80003de0:	7aa2                	ld	s5,40(sp)
    80003de2:	7b02                	ld	s6,32(sp)
    80003de4:	6be2                	ld	s7,24(sp)
    80003de6:	6c42                	ld	s8,16(sp)
    80003de8:	6ca2                	ld	s9,8(sp)
    80003dea:	6125                	addi	sp,sp,96
    80003dec:	8082                	ret
      iunlock(ip);
    80003dee:	8552                	mv	a0,s4
    80003df0:	00000097          	auipc	ra,0x0
    80003df4:	a84080e7          	jalr	-1404(ra) # 80003874 <iunlock>
      return ip;
    80003df8:	bfe9                	j	80003dd2 <namex+0x68>
      iunlockput(ip);
    80003dfa:	8552                	mv	a0,s4
    80003dfc:	00000097          	auipc	ra,0x0
    80003e00:	c18080e7          	jalr	-1000(ra) # 80003a14 <iunlockput>
      return 0;
    80003e04:	8a4e                	mv	s4,s3
    80003e06:	b7f1                	j	80003dd2 <namex+0x68>
  len = path - s;
    80003e08:	40998633          	sub	a2,s3,s1
    80003e0c:	00060c9b          	sext.w	s9,a2
  if(len >= DIRSIZ)
    80003e10:	099c5863          	bge	s8,s9,80003ea0 <namex+0x136>
    memmove(name, s, DIRSIZ);
    80003e14:	4639                	li	a2,14
    80003e16:	85a6                	mv	a1,s1
    80003e18:	8556                	mv	a0,s5
    80003e1a:	ffffd097          	auipc	ra,0xffffd
    80003e1e:	f76080e7          	jalr	-138(ra) # 80000d90 <memmove>
    80003e22:	84ce                	mv	s1,s3
  while(*path == '/')
    80003e24:	0004c783          	lbu	a5,0(s1)
    80003e28:	01279763          	bne	a5,s2,80003e36 <namex+0xcc>
    path++;
    80003e2c:	0485                	addi	s1,s1,1
  while(*path == '/')
    80003e2e:	0004c783          	lbu	a5,0(s1)
    80003e32:	ff278de3          	beq	a5,s2,80003e2c <namex+0xc2>
    ilock(ip);
    80003e36:	8552                	mv	a0,s4
    80003e38:	00000097          	auipc	ra,0x0
    80003e3c:	976080e7          	jalr	-1674(ra) # 800037ae <ilock>
    if(ip->type != T_DIR){
    80003e40:	044a1783          	lh	a5,68(s4)
    80003e44:	f97791e3          	bne	a5,s7,80003dc6 <namex+0x5c>
    if(nameiparent && *path == '\0'){
    80003e48:	000b0563          	beqz	s6,80003e52 <namex+0xe8>
    80003e4c:	0004c783          	lbu	a5,0(s1)
    80003e50:	dfd9                	beqz	a5,80003dee <namex+0x84>
    if((next = dirlookup(ip, name, 0)) == 0){
    80003e52:	4601                	li	a2,0
    80003e54:	85d6                	mv	a1,s5
    80003e56:	8552                	mv	a0,s4
    80003e58:	00000097          	auipc	ra,0x0
    80003e5c:	e62080e7          	jalr	-414(ra) # 80003cba <dirlookup>
    80003e60:	89aa                	mv	s3,a0
    80003e62:	dd41                	beqz	a0,80003dfa <namex+0x90>
    iunlockput(ip);
    80003e64:	8552                	mv	a0,s4
    80003e66:	00000097          	auipc	ra,0x0
    80003e6a:	bae080e7          	jalr	-1106(ra) # 80003a14 <iunlockput>
    ip = next;
    80003e6e:	8a4e                	mv	s4,s3
  while(*path == '/')
    80003e70:	0004c783          	lbu	a5,0(s1)
    80003e74:	01279763          	bne	a5,s2,80003e82 <namex+0x118>
    path++;
    80003e78:	0485                	addi	s1,s1,1
  while(*path == '/')
    80003e7a:	0004c783          	lbu	a5,0(s1)
    80003e7e:	ff278de3          	beq	a5,s2,80003e78 <namex+0x10e>
  if(*path == 0)
    80003e82:	cb9d                	beqz	a5,80003eb8 <namex+0x14e>
  while(*path != '/' && *path != 0)
    80003e84:	0004c783          	lbu	a5,0(s1)
    80003e88:	89a6                	mv	s3,s1
  len = path - s;
    80003e8a:	4c81                	li	s9,0
    80003e8c:	4601                	li	a2,0
  while(*path != '/' && *path != 0)
    80003e8e:	01278963          	beq	a5,s2,80003ea0 <namex+0x136>
    80003e92:	dbbd                	beqz	a5,80003e08 <namex+0x9e>
    path++;
    80003e94:	0985                	addi	s3,s3,1
  while(*path != '/' && *path != 0)
    80003e96:	0009c783          	lbu	a5,0(s3)
    80003e9a:	ff279ce3          	bne	a5,s2,80003e92 <namex+0x128>
    80003e9e:	b7ad                	j	80003e08 <namex+0x9e>
    memmove(name, s, len);
    80003ea0:	2601                	sext.w	a2,a2
    80003ea2:	85a6                	mv	a1,s1
    80003ea4:	8556                	mv	a0,s5
    80003ea6:	ffffd097          	auipc	ra,0xffffd
    80003eaa:	eea080e7          	jalr	-278(ra) # 80000d90 <memmove>
    name[len] = 0;
    80003eae:	9cd6                	add	s9,s9,s5
    80003eb0:	000c8023          	sb	zero,0(s9) # 2000 <_entry-0x7fffe000>
    80003eb4:	84ce                	mv	s1,s3
    80003eb6:	b7bd                	j	80003e24 <namex+0xba>
  if(nameiparent){
    80003eb8:	f00b0de3          	beqz	s6,80003dd2 <namex+0x68>
    iput(ip);
    80003ebc:	8552                	mv	a0,s4
    80003ebe:	00000097          	auipc	ra,0x0
    80003ec2:	aae080e7          	jalr	-1362(ra) # 8000396c <iput>
    return 0;
    80003ec6:	4a01                	li	s4,0
    80003ec8:	b729                	j	80003dd2 <namex+0x68>

0000000080003eca <dirlink>:
{
    80003eca:	7139                	addi	sp,sp,-64
    80003ecc:	fc06                	sd	ra,56(sp)
    80003ece:	f822                	sd	s0,48(sp)
    80003ed0:	f04a                	sd	s2,32(sp)
    80003ed2:	ec4e                	sd	s3,24(sp)
    80003ed4:	e852                	sd	s4,16(sp)
    80003ed6:	0080                	addi	s0,sp,64
    80003ed8:	892a                	mv	s2,a0
    80003eda:	8a2e                	mv	s4,a1
    80003edc:	89b2                	mv	s3,a2
  if((ip = dirlookup(dp, name, 0)) != 0){
    80003ede:	4601                	li	a2,0
    80003ee0:	00000097          	auipc	ra,0x0
    80003ee4:	dda080e7          	jalr	-550(ra) # 80003cba <dirlookup>
    80003ee8:	ed25                	bnez	a0,80003f60 <dirlink+0x96>
    80003eea:	f426                	sd	s1,40(sp)
  for(off = 0; off < dp->size; off += sizeof(de)){
    80003eec:	04c92483          	lw	s1,76(s2)
    80003ef0:	c49d                	beqz	s1,80003f1e <dirlink+0x54>
    80003ef2:	4481                	li	s1,0
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003ef4:	4741                	li	a4,16
    80003ef6:	86a6                	mv	a3,s1
    80003ef8:	fc040613          	addi	a2,s0,-64
    80003efc:	4581                	li	a1,0
    80003efe:	854a                	mv	a0,s2
    80003f00:	00000097          	auipc	ra,0x0
    80003f04:	b66080e7          	jalr	-1178(ra) # 80003a66 <readi>
    80003f08:	47c1                	li	a5,16
    80003f0a:	06f51163          	bne	a0,a5,80003f6c <dirlink+0xa2>
    if(de.inum == 0)
    80003f0e:	fc045783          	lhu	a5,-64(s0)
    80003f12:	c791                	beqz	a5,80003f1e <dirlink+0x54>
  for(off = 0; off < dp->size; off += sizeof(de)){
    80003f14:	24c1                	addiw	s1,s1,16
    80003f16:	04c92783          	lw	a5,76(s2)
    80003f1a:	fcf4ede3          	bltu	s1,a5,80003ef4 <dirlink+0x2a>
  strncpy(de.name, name, DIRSIZ);
    80003f1e:	4639                	li	a2,14
    80003f20:	85d2                	mv	a1,s4
    80003f22:	fc240513          	addi	a0,s0,-62
    80003f26:	ffffd097          	auipc	ra,0xffffd
    80003f2a:	f14080e7          	jalr	-236(ra) # 80000e3a <strncpy>
  de.inum = inum;
    80003f2e:	fd341023          	sh	s3,-64(s0)
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003f32:	4741                	li	a4,16
    80003f34:	86a6                	mv	a3,s1
    80003f36:	fc040613          	addi	a2,s0,-64
    80003f3a:	4581                	li	a1,0
    80003f3c:	854a                	mv	a0,s2
    80003f3e:	00000097          	auipc	ra,0x0
    80003f42:	c38080e7          	jalr	-968(ra) # 80003b76 <writei>
    80003f46:	1541                	addi	a0,a0,-16
    80003f48:	00a03533          	snez	a0,a0
    80003f4c:	40a00533          	neg	a0,a0
    80003f50:	74a2                	ld	s1,40(sp)
}
    80003f52:	70e2                	ld	ra,56(sp)
    80003f54:	7442                	ld	s0,48(sp)
    80003f56:	7902                	ld	s2,32(sp)
    80003f58:	69e2                	ld	s3,24(sp)
    80003f5a:	6a42                	ld	s4,16(sp)
    80003f5c:	6121                	addi	sp,sp,64
    80003f5e:	8082                	ret
    iput(ip);
    80003f60:	00000097          	auipc	ra,0x0
    80003f64:	a0c080e7          	jalr	-1524(ra) # 8000396c <iput>
    return -1;
    80003f68:	557d                	li	a0,-1
    80003f6a:	b7e5                	j	80003f52 <dirlink+0x88>
      panic("dirlink read");
    80003f6c:	00004517          	auipc	a0,0x4
    80003f70:	59450513          	addi	a0,a0,1428 # 80008500 <etext+0x500>
    80003f74:	ffffc097          	auipc	ra,0xffffc
    80003f78:	5ec080e7          	jalr	1516(ra) # 80000560 <panic>

0000000080003f7c <namei>:

struct inode*
namei(char *path)
{
    80003f7c:	1101                	addi	sp,sp,-32
    80003f7e:	ec06                	sd	ra,24(sp)
    80003f80:	e822                	sd	s0,16(sp)
    80003f82:	1000                	addi	s0,sp,32
  char name[DIRSIZ];
  return namex(path, 0, name);
    80003f84:	fe040613          	addi	a2,s0,-32
    80003f88:	4581                	li	a1,0
    80003f8a:	00000097          	auipc	ra,0x0
    80003f8e:	de0080e7          	jalr	-544(ra) # 80003d6a <namex>
}
    80003f92:	60e2                	ld	ra,24(sp)
    80003f94:	6442                	ld	s0,16(sp)
    80003f96:	6105                	addi	sp,sp,32
    80003f98:	8082                	ret

0000000080003f9a <nameiparent>:

struct inode*
nameiparent(char *path, char *name)
{
    80003f9a:	1141                	addi	sp,sp,-16
    80003f9c:	e406                	sd	ra,8(sp)
    80003f9e:	e022                	sd	s0,0(sp)
    80003fa0:	0800                	addi	s0,sp,16
    80003fa2:	862e                	mv	a2,a1
  return namex(path, 1, name);
    80003fa4:	4585                	li	a1,1
    80003fa6:	00000097          	auipc	ra,0x0
    80003faa:	dc4080e7          	jalr	-572(ra) # 80003d6a <namex>
}
    80003fae:	60a2                	ld	ra,8(sp)
    80003fb0:	6402                	ld	s0,0(sp)
    80003fb2:	0141                	addi	sp,sp,16
    80003fb4:	8082                	ret

0000000080003fb6 <write_head>:
// Write in-memory log header to disk.
// This is the true point at which the
// current transaction commits.
static void
write_head(void)
{
    80003fb6:	1101                	addi	sp,sp,-32
    80003fb8:	ec06                	sd	ra,24(sp)
    80003fba:	e822                	sd	s0,16(sp)
    80003fbc:	e426                	sd	s1,8(sp)
    80003fbe:	e04a                	sd	s2,0(sp)
    80003fc0:	1000                	addi	s0,sp,32
  struct buf *buf = bread(log.dev, log.start);
    80003fc2:	0001d917          	auipc	s2,0x1d
    80003fc6:	bce90913          	addi	s2,s2,-1074 # 80020b90 <log>
    80003fca:	01892583          	lw	a1,24(s2)
    80003fce:	02892503          	lw	a0,40(s2)
    80003fd2:	fffff097          	auipc	ra,0xfffff
    80003fd6:	fa8080e7          	jalr	-88(ra) # 80002f7a <bread>
    80003fda:	84aa                	mv	s1,a0
  struct logheader *hb = (struct logheader *) (buf->data);
  int i;
  hb->n = log.lh.n;
    80003fdc:	02c92603          	lw	a2,44(s2)
    80003fe0:	cd30                	sw	a2,88(a0)
  for (i = 0; i < log.lh.n; i++) {
    80003fe2:	00c05f63          	blez	a2,80004000 <write_head+0x4a>
    80003fe6:	0001d717          	auipc	a4,0x1d
    80003fea:	bda70713          	addi	a4,a4,-1062 # 80020bc0 <log+0x30>
    80003fee:	87aa                	mv	a5,a0
    80003ff0:	060a                	slli	a2,a2,0x2
    80003ff2:	962a                	add	a2,a2,a0
    hb->block[i] = log.lh.block[i];
    80003ff4:	4314                	lw	a3,0(a4)
    80003ff6:	cff4                	sw	a3,92(a5)
  for (i = 0; i < log.lh.n; i++) {
    80003ff8:	0711                	addi	a4,a4,4
    80003ffa:	0791                	addi	a5,a5,4
    80003ffc:	fec79ce3          	bne	a5,a2,80003ff4 <write_head+0x3e>
  }
  bwrite(buf);
    80004000:	8526                	mv	a0,s1
    80004002:	fffff097          	auipc	ra,0xfffff
    80004006:	06a080e7          	jalr	106(ra) # 8000306c <bwrite>
  brelse(buf);
    8000400a:	8526                	mv	a0,s1
    8000400c:	fffff097          	auipc	ra,0xfffff
    80004010:	09e080e7          	jalr	158(ra) # 800030aa <brelse>
}
    80004014:	60e2                	ld	ra,24(sp)
    80004016:	6442                	ld	s0,16(sp)
    80004018:	64a2                	ld	s1,8(sp)
    8000401a:	6902                	ld	s2,0(sp)
    8000401c:	6105                	addi	sp,sp,32
    8000401e:	8082                	ret

0000000080004020 <install_trans>:
  for (tail = 0; tail < log.lh.n; tail++) {
    80004020:	0001d797          	auipc	a5,0x1d
    80004024:	b9c7a783          	lw	a5,-1124(a5) # 80020bbc <log+0x2c>
    80004028:	0af05d63          	blez	a5,800040e2 <install_trans+0xc2>
{
    8000402c:	7139                	addi	sp,sp,-64
    8000402e:	fc06                	sd	ra,56(sp)
    80004030:	f822                	sd	s0,48(sp)
    80004032:	f426                	sd	s1,40(sp)
    80004034:	f04a                	sd	s2,32(sp)
    80004036:	ec4e                	sd	s3,24(sp)
    80004038:	e852                	sd	s4,16(sp)
    8000403a:	e456                	sd	s5,8(sp)
    8000403c:	e05a                	sd	s6,0(sp)
    8000403e:	0080                	addi	s0,sp,64
    80004040:	8b2a                	mv	s6,a0
    80004042:	0001da97          	auipc	s5,0x1d
    80004046:	b7ea8a93          	addi	s5,s5,-1154 # 80020bc0 <log+0x30>
  for (tail = 0; tail < log.lh.n; tail++) {
    8000404a:	4a01                	li	s4,0
    struct buf *lbuf = bread(log.dev, log.start+tail+1); // read log block
    8000404c:	0001d997          	auipc	s3,0x1d
    80004050:	b4498993          	addi	s3,s3,-1212 # 80020b90 <log>
    80004054:	a00d                	j	80004076 <install_trans+0x56>
    brelse(lbuf);
    80004056:	854a                	mv	a0,s2
    80004058:	fffff097          	auipc	ra,0xfffff
    8000405c:	052080e7          	jalr	82(ra) # 800030aa <brelse>
    brelse(dbuf);
    80004060:	8526                	mv	a0,s1
    80004062:	fffff097          	auipc	ra,0xfffff
    80004066:	048080e7          	jalr	72(ra) # 800030aa <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    8000406a:	2a05                	addiw	s4,s4,1
    8000406c:	0a91                	addi	s5,s5,4
    8000406e:	02c9a783          	lw	a5,44(s3)
    80004072:	04fa5e63          	bge	s4,a5,800040ce <install_trans+0xae>
    struct buf *lbuf = bread(log.dev, log.start+tail+1); // read log block
    80004076:	0189a583          	lw	a1,24(s3)
    8000407a:	014585bb          	addw	a1,a1,s4
    8000407e:	2585                	addiw	a1,a1,1
    80004080:	0289a503          	lw	a0,40(s3)
    80004084:	fffff097          	auipc	ra,0xfffff
    80004088:	ef6080e7          	jalr	-266(ra) # 80002f7a <bread>
    8000408c:	892a                	mv	s2,a0
    struct buf *dbuf = bread(log.dev, log.lh.block[tail]); // read dst
    8000408e:	000aa583          	lw	a1,0(s5)
    80004092:	0289a503          	lw	a0,40(s3)
    80004096:	fffff097          	auipc	ra,0xfffff
    8000409a:	ee4080e7          	jalr	-284(ra) # 80002f7a <bread>
    8000409e:	84aa                	mv	s1,a0
    memmove(dbuf->data, lbuf->data, BSIZE);  // copy block to dst
    800040a0:	40000613          	li	a2,1024
    800040a4:	05890593          	addi	a1,s2,88
    800040a8:	05850513          	addi	a0,a0,88
    800040ac:	ffffd097          	auipc	ra,0xffffd
    800040b0:	ce4080e7          	jalr	-796(ra) # 80000d90 <memmove>
    bwrite(dbuf);  // write dst to disk
    800040b4:	8526                	mv	a0,s1
    800040b6:	fffff097          	auipc	ra,0xfffff
    800040ba:	fb6080e7          	jalr	-74(ra) # 8000306c <bwrite>
    if(recovering == 0)
    800040be:	f80b1ce3          	bnez	s6,80004056 <install_trans+0x36>
      bunpin(dbuf);
    800040c2:	8526                	mv	a0,s1
    800040c4:	fffff097          	auipc	ra,0xfffff
    800040c8:	0be080e7          	jalr	190(ra) # 80003182 <bunpin>
    800040cc:	b769                	j	80004056 <install_trans+0x36>
}
    800040ce:	70e2                	ld	ra,56(sp)
    800040d0:	7442                	ld	s0,48(sp)
    800040d2:	74a2                	ld	s1,40(sp)
    800040d4:	7902                	ld	s2,32(sp)
    800040d6:	69e2                	ld	s3,24(sp)
    800040d8:	6a42                	ld	s4,16(sp)
    800040da:	6aa2                	ld	s5,8(sp)
    800040dc:	6b02                	ld	s6,0(sp)
    800040de:	6121                	addi	sp,sp,64
    800040e0:	8082                	ret
    800040e2:	8082                	ret

00000000800040e4 <initlog>:
{
    800040e4:	7179                	addi	sp,sp,-48
    800040e6:	f406                	sd	ra,40(sp)
    800040e8:	f022                	sd	s0,32(sp)
    800040ea:	ec26                	sd	s1,24(sp)
    800040ec:	e84a                	sd	s2,16(sp)
    800040ee:	e44e                	sd	s3,8(sp)
    800040f0:	1800                	addi	s0,sp,48
    800040f2:	892a                	mv	s2,a0
    800040f4:	89ae                	mv	s3,a1
  initlock(&log.lock, "log");
    800040f6:	0001d497          	auipc	s1,0x1d
    800040fa:	a9a48493          	addi	s1,s1,-1382 # 80020b90 <log>
    800040fe:	00004597          	auipc	a1,0x4
    80004102:	41258593          	addi	a1,a1,1042 # 80008510 <etext+0x510>
    80004106:	8526                	mv	a0,s1
    80004108:	ffffd097          	auipc	ra,0xffffd
    8000410c:	aa0080e7          	jalr	-1376(ra) # 80000ba8 <initlock>
  log.start = sb->logstart;
    80004110:	0149a583          	lw	a1,20(s3)
    80004114:	cc8c                	sw	a1,24(s1)
  log.size = sb->nlog;
    80004116:	0109a783          	lw	a5,16(s3)
    8000411a:	ccdc                	sw	a5,28(s1)
  log.dev = dev;
    8000411c:	0324a423          	sw	s2,40(s1)
  struct buf *buf = bread(log.dev, log.start);
    80004120:	854a                	mv	a0,s2
    80004122:	fffff097          	auipc	ra,0xfffff
    80004126:	e58080e7          	jalr	-424(ra) # 80002f7a <bread>
  log.lh.n = lh->n;
    8000412a:	4d30                	lw	a2,88(a0)
    8000412c:	d4d0                	sw	a2,44(s1)
  for (i = 0; i < log.lh.n; i++) {
    8000412e:	00c05f63          	blez	a2,8000414c <initlog+0x68>
    80004132:	87aa                	mv	a5,a0
    80004134:	0001d717          	auipc	a4,0x1d
    80004138:	a8c70713          	addi	a4,a4,-1396 # 80020bc0 <log+0x30>
    8000413c:	060a                	slli	a2,a2,0x2
    8000413e:	962a                	add	a2,a2,a0
    log.lh.block[i] = lh->block[i];
    80004140:	4ff4                	lw	a3,92(a5)
    80004142:	c314                	sw	a3,0(a4)
  for (i = 0; i < log.lh.n; i++) {
    80004144:	0791                	addi	a5,a5,4
    80004146:	0711                	addi	a4,a4,4
    80004148:	fec79ce3          	bne	a5,a2,80004140 <initlog+0x5c>
  brelse(buf);
    8000414c:	fffff097          	auipc	ra,0xfffff
    80004150:	f5e080e7          	jalr	-162(ra) # 800030aa <brelse>

static void
recover_from_log(void)
{
  read_head();
  install_trans(1); // if committed, copy from log to disk
    80004154:	4505                	li	a0,1
    80004156:	00000097          	auipc	ra,0x0
    8000415a:	eca080e7          	jalr	-310(ra) # 80004020 <install_trans>
  log.lh.n = 0;
    8000415e:	0001d797          	auipc	a5,0x1d
    80004162:	a407af23          	sw	zero,-1442(a5) # 80020bbc <log+0x2c>
  write_head(); // clear the log
    80004166:	00000097          	auipc	ra,0x0
    8000416a:	e50080e7          	jalr	-432(ra) # 80003fb6 <write_head>
}
    8000416e:	70a2                	ld	ra,40(sp)
    80004170:	7402                	ld	s0,32(sp)
    80004172:	64e2                	ld	s1,24(sp)
    80004174:	6942                	ld	s2,16(sp)
    80004176:	69a2                	ld	s3,8(sp)
    80004178:	6145                	addi	sp,sp,48
    8000417a:	8082                	ret

000000008000417c <begin_op>:
}

// called at the start of each FS system call.
void
begin_op(void)
{
    8000417c:	1101                	addi	sp,sp,-32
    8000417e:	ec06                	sd	ra,24(sp)
    80004180:	e822                	sd	s0,16(sp)
    80004182:	e426                	sd	s1,8(sp)
    80004184:	e04a                	sd	s2,0(sp)
    80004186:	1000                	addi	s0,sp,32
  acquire(&log.lock);
    80004188:	0001d517          	auipc	a0,0x1d
    8000418c:	a0850513          	addi	a0,a0,-1528 # 80020b90 <log>
    80004190:	ffffd097          	auipc	ra,0xffffd
    80004194:	aa8080e7          	jalr	-1368(ra) # 80000c38 <acquire>
  while(1){
    if(log.committing){
    80004198:	0001d497          	auipc	s1,0x1d
    8000419c:	9f848493          	addi	s1,s1,-1544 # 80020b90 <log>
      sleep(&log, &log.lock);
    } else if(log.lh.n + (log.outstanding+1)*MAXOPBLOCKS > LOGSIZE){
    800041a0:	4979                	li	s2,30
    800041a2:	a039                	j	800041b0 <begin_op+0x34>
      sleep(&log, &log.lock);
    800041a4:	85a6                	mv	a1,s1
    800041a6:	8526                	mv	a0,s1
    800041a8:	ffffe097          	auipc	ra,0xffffe
    800041ac:	f4c080e7          	jalr	-180(ra) # 800020f4 <sleep>
    if(log.committing){
    800041b0:	50dc                	lw	a5,36(s1)
    800041b2:	fbed                	bnez	a5,800041a4 <begin_op+0x28>
    } else if(log.lh.n + (log.outstanding+1)*MAXOPBLOCKS > LOGSIZE){
    800041b4:	5098                	lw	a4,32(s1)
    800041b6:	2705                	addiw	a4,a4,1
    800041b8:	0027179b          	slliw	a5,a4,0x2
    800041bc:	9fb9                	addw	a5,a5,a4
    800041be:	0017979b          	slliw	a5,a5,0x1
    800041c2:	54d4                	lw	a3,44(s1)
    800041c4:	9fb5                	addw	a5,a5,a3
    800041c6:	00f95963          	bge	s2,a5,800041d8 <begin_op+0x5c>
      // this op might exhaust log space; wait for commit.
      sleep(&log, &log.lock);
    800041ca:	85a6                	mv	a1,s1
    800041cc:	8526                	mv	a0,s1
    800041ce:	ffffe097          	auipc	ra,0xffffe
    800041d2:	f26080e7          	jalr	-218(ra) # 800020f4 <sleep>
    800041d6:	bfe9                	j	800041b0 <begin_op+0x34>
    } else {
      log.outstanding += 1;
    800041d8:	0001d517          	auipc	a0,0x1d
    800041dc:	9b850513          	addi	a0,a0,-1608 # 80020b90 <log>
    800041e0:	d118                	sw	a4,32(a0)
      release(&log.lock);
    800041e2:	ffffd097          	auipc	ra,0xffffd
    800041e6:	b0a080e7          	jalr	-1270(ra) # 80000cec <release>
      break;
    }
  }
}
    800041ea:	60e2                	ld	ra,24(sp)
    800041ec:	6442                	ld	s0,16(sp)
    800041ee:	64a2                	ld	s1,8(sp)
    800041f0:	6902                	ld	s2,0(sp)
    800041f2:	6105                	addi	sp,sp,32
    800041f4:	8082                	ret

00000000800041f6 <end_op>:

// called at the end of each FS system call.
// commits if this was the last outstanding operation.
void
end_op(void)
{
    800041f6:	7139                	addi	sp,sp,-64
    800041f8:	fc06                	sd	ra,56(sp)
    800041fa:	f822                	sd	s0,48(sp)
    800041fc:	f426                	sd	s1,40(sp)
    800041fe:	f04a                	sd	s2,32(sp)
    80004200:	0080                	addi	s0,sp,64
  int do_commit = 0;

  acquire(&log.lock);
    80004202:	0001d497          	auipc	s1,0x1d
    80004206:	98e48493          	addi	s1,s1,-1650 # 80020b90 <log>
    8000420a:	8526                	mv	a0,s1
    8000420c:	ffffd097          	auipc	ra,0xffffd
    80004210:	a2c080e7          	jalr	-1492(ra) # 80000c38 <acquire>
  log.outstanding -= 1;
    80004214:	509c                	lw	a5,32(s1)
    80004216:	37fd                	addiw	a5,a5,-1
    80004218:	0007891b          	sext.w	s2,a5
    8000421c:	d09c                	sw	a5,32(s1)
  if(log.committing)
    8000421e:	50dc                	lw	a5,36(s1)
    80004220:	e7b9                	bnez	a5,8000426e <end_op+0x78>
    panic("log.committing");
  if(log.outstanding == 0){
    80004222:	06091163          	bnez	s2,80004284 <end_op+0x8e>
    do_commit = 1;
    log.committing = 1;
    80004226:	0001d497          	auipc	s1,0x1d
    8000422a:	96a48493          	addi	s1,s1,-1686 # 80020b90 <log>
    8000422e:	4785                	li	a5,1
    80004230:	d0dc                	sw	a5,36(s1)
    // begin_op() may be waiting for log space,
    // and decrementing log.outstanding has decreased
    // the amount of reserved space.
    wakeup(&log);
  }
  release(&log.lock);
    80004232:	8526                	mv	a0,s1
    80004234:	ffffd097          	auipc	ra,0xffffd
    80004238:	ab8080e7          	jalr	-1352(ra) # 80000cec <release>
}

static void
commit()
{
  if (log.lh.n > 0) {
    8000423c:	54dc                	lw	a5,44(s1)
    8000423e:	06f04763          	bgtz	a5,800042ac <end_op+0xb6>
    acquire(&log.lock);
    80004242:	0001d497          	auipc	s1,0x1d
    80004246:	94e48493          	addi	s1,s1,-1714 # 80020b90 <log>
    8000424a:	8526                	mv	a0,s1
    8000424c:	ffffd097          	auipc	ra,0xffffd
    80004250:	9ec080e7          	jalr	-1556(ra) # 80000c38 <acquire>
    log.committing = 0;
    80004254:	0204a223          	sw	zero,36(s1)
    wakeup(&log);
    80004258:	8526                	mv	a0,s1
    8000425a:	ffffe097          	auipc	ra,0xffffe
    8000425e:	efe080e7          	jalr	-258(ra) # 80002158 <wakeup>
    release(&log.lock);
    80004262:	8526                	mv	a0,s1
    80004264:	ffffd097          	auipc	ra,0xffffd
    80004268:	a88080e7          	jalr	-1400(ra) # 80000cec <release>
}
    8000426c:	a815                	j	800042a0 <end_op+0xaa>
    8000426e:	ec4e                	sd	s3,24(sp)
    80004270:	e852                	sd	s4,16(sp)
    80004272:	e456                	sd	s5,8(sp)
    panic("log.committing");
    80004274:	00004517          	auipc	a0,0x4
    80004278:	2a450513          	addi	a0,a0,676 # 80008518 <etext+0x518>
    8000427c:	ffffc097          	auipc	ra,0xffffc
    80004280:	2e4080e7          	jalr	740(ra) # 80000560 <panic>
    wakeup(&log);
    80004284:	0001d497          	auipc	s1,0x1d
    80004288:	90c48493          	addi	s1,s1,-1780 # 80020b90 <log>
    8000428c:	8526                	mv	a0,s1
    8000428e:	ffffe097          	auipc	ra,0xffffe
    80004292:	eca080e7          	jalr	-310(ra) # 80002158 <wakeup>
  release(&log.lock);
    80004296:	8526                	mv	a0,s1
    80004298:	ffffd097          	auipc	ra,0xffffd
    8000429c:	a54080e7          	jalr	-1452(ra) # 80000cec <release>
}
    800042a0:	70e2                	ld	ra,56(sp)
    800042a2:	7442                	ld	s0,48(sp)
    800042a4:	74a2                	ld	s1,40(sp)
    800042a6:	7902                	ld	s2,32(sp)
    800042a8:	6121                	addi	sp,sp,64
    800042aa:	8082                	ret
    800042ac:	ec4e                	sd	s3,24(sp)
    800042ae:	e852                	sd	s4,16(sp)
    800042b0:	e456                	sd	s5,8(sp)
  for (tail = 0; tail < log.lh.n; tail++) {
    800042b2:	0001da97          	auipc	s5,0x1d
    800042b6:	90ea8a93          	addi	s5,s5,-1778 # 80020bc0 <log+0x30>
    struct buf *to = bread(log.dev, log.start+tail+1); // log block
    800042ba:	0001da17          	auipc	s4,0x1d
    800042be:	8d6a0a13          	addi	s4,s4,-1834 # 80020b90 <log>
    800042c2:	018a2583          	lw	a1,24(s4)
    800042c6:	012585bb          	addw	a1,a1,s2
    800042ca:	2585                	addiw	a1,a1,1
    800042cc:	028a2503          	lw	a0,40(s4)
    800042d0:	fffff097          	auipc	ra,0xfffff
    800042d4:	caa080e7          	jalr	-854(ra) # 80002f7a <bread>
    800042d8:	84aa                	mv	s1,a0
    struct buf *from = bread(log.dev, log.lh.block[tail]); // cache block
    800042da:	000aa583          	lw	a1,0(s5)
    800042de:	028a2503          	lw	a0,40(s4)
    800042e2:	fffff097          	auipc	ra,0xfffff
    800042e6:	c98080e7          	jalr	-872(ra) # 80002f7a <bread>
    800042ea:	89aa                	mv	s3,a0
    memmove(to->data, from->data, BSIZE);
    800042ec:	40000613          	li	a2,1024
    800042f0:	05850593          	addi	a1,a0,88
    800042f4:	05848513          	addi	a0,s1,88
    800042f8:	ffffd097          	auipc	ra,0xffffd
    800042fc:	a98080e7          	jalr	-1384(ra) # 80000d90 <memmove>
    bwrite(to);  // write the log
    80004300:	8526                	mv	a0,s1
    80004302:	fffff097          	auipc	ra,0xfffff
    80004306:	d6a080e7          	jalr	-662(ra) # 8000306c <bwrite>
    brelse(from);
    8000430a:	854e                	mv	a0,s3
    8000430c:	fffff097          	auipc	ra,0xfffff
    80004310:	d9e080e7          	jalr	-610(ra) # 800030aa <brelse>
    brelse(to);
    80004314:	8526                	mv	a0,s1
    80004316:	fffff097          	auipc	ra,0xfffff
    8000431a:	d94080e7          	jalr	-620(ra) # 800030aa <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    8000431e:	2905                	addiw	s2,s2,1
    80004320:	0a91                	addi	s5,s5,4
    80004322:	02ca2783          	lw	a5,44(s4)
    80004326:	f8f94ee3          	blt	s2,a5,800042c2 <end_op+0xcc>
    write_log();     // Write modified blocks from cache to log
    write_head();    // Write header to disk -- the real commit
    8000432a:	00000097          	auipc	ra,0x0
    8000432e:	c8c080e7          	jalr	-884(ra) # 80003fb6 <write_head>
    install_trans(0); // Now install writes to home locations
    80004332:	4501                	li	a0,0
    80004334:	00000097          	auipc	ra,0x0
    80004338:	cec080e7          	jalr	-788(ra) # 80004020 <install_trans>
    log.lh.n = 0;
    8000433c:	0001d797          	auipc	a5,0x1d
    80004340:	8807a023          	sw	zero,-1920(a5) # 80020bbc <log+0x2c>
    write_head();    // Erase the transaction from the log
    80004344:	00000097          	auipc	ra,0x0
    80004348:	c72080e7          	jalr	-910(ra) # 80003fb6 <write_head>
    8000434c:	69e2                	ld	s3,24(sp)
    8000434e:	6a42                	ld	s4,16(sp)
    80004350:	6aa2                	ld	s5,8(sp)
    80004352:	bdc5                	j	80004242 <end_op+0x4c>

0000000080004354 <log_write>:
//   modify bp->data[]
//   log_write(bp)
//   brelse(bp)
void
log_write(struct buf *b)
{
    80004354:	1101                	addi	sp,sp,-32
    80004356:	ec06                	sd	ra,24(sp)
    80004358:	e822                	sd	s0,16(sp)
    8000435a:	e426                	sd	s1,8(sp)
    8000435c:	e04a                	sd	s2,0(sp)
    8000435e:	1000                	addi	s0,sp,32
    80004360:	84aa                	mv	s1,a0
  int i;

  acquire(&log.lock);
    80004362:	0001d917          	auipc	s2,0x1d
    80004366:	82e90913          	addi	s2,s2,-2002 # 80020b90 <log>
    8000436a:	854a                	mv	a0,s2
    8000436c:	ffffd097          	auipc	ra,0xffffd
    80004370:	8cc080e7          	jalr	-1844(ra) # 80000c38 <acquire>
  if (log.lh.n >= LOGSIZE || log.lh.n >= log.size - 1)
    80004374:	02c92603          	lw	a2,44(s2)
    80004378:	47f5                	li	a5,29
    8000437a:	06c7c563          	blt	a5,a2,800043e4 <log_write+0x90>
    8000437e:	0001d797          	auipc	a5,0x1d
    80004382:	82e7a783          	lw	a5,-2002(a5) # 80020bac <log+0x1c>
    80004386:	37fd                	addiw	a5,a5,-1
    80004388:	04f65e63          	bge	a2,a5,800043e4 <log_write+0x90>
    panic("too big a transaction");
  if (log.outstanding < 1)
    8000438c:	0001d797          	auipc	a5,0x1d
    80004390:	8247a783          	lw	a5,-2012(a5) # 80020bb0 <log+0x20>
    80004394:	06f05063          	blez	a5,800043f4 <log_write+0xa0>
    panic("log_write outside of trans");

  for (i = 0; i < log.lh.n; i++) {
    80004398:	4781                	li	a5,0
    8000439a:	06c05563          	blez	a2,80004404 <log_write+0xb0>
    if (log.lh.block[i] == b->blockno)   // log absorption
    8000439e:	44cc                	lw	a1,12(s1)
    800043a0:	0001d717          	auipc	a4,0x1d
    800043a4:	82070713          	addi	a4,a4,-2016 # 80020bc0 <log+0x30>
  for (i = 0; i < log.lh.n; i++) {
    800043a8:	4781                	li	a5,0
    if (log.lh.block[i] == b->blockno)   // log absorption
    800043aa:	4314                	lw	a3,0(a4)
    800043ac:	04b68c63          	beq	a3,a1,80004404 <log_write+0xb0>
  for (i = 0; i < log.lh.n; i++) {
    800043b0:	2785                	addiw	a5,a5,1
    800043b2:	0711                	addi	a4,a4,4
    800043b4:	fef61be3          	bne	a2,a5,800043aa <log_write+0x56>
      break;
  }
  log.lh.block[i] = b->blockno;
    800043b8:	0621                	addi	a2,a2,8
    800043ba:	060a                	slli	a2,a2,0x2
    800043bc:	0001c797          	auipc	a5,0x1c
    800043c0:	7d478793          	addi	a5,a5,2004 # 80020b90 <log>
    800043c4:	97b2                	add	a5,a5,a2
    800043c6:	44d8                	lw	a4,12(s1)
    800043c8:	cb98                	sw	a4,16(a5)
  if (i == log.lh.n) {  // Add new block to log?
    bpin(b);
    800043ca:	8526                	mv	a0,s1
    800043cc:	fffff097          	auipc	ra,0xfffff
    800043d0:	d7a080e7          	jalr	-646(ra) # 80003146 <bpin>
    log.lh.n++;
    800043d4:	0001c717          	auipc	a4,0x1c
    800043d8:	7bc70713          	addi	a4,a4,1980 # 80020b90 <log>
    800043dc:	575c                	lw	a5,44(a4)
    800043de:	2785                	addiw	a5,a5,1
    800043e0:	d75c                	sw	a5,44(a4)
    800043e2:	a82d                	j	8000441c <log_write+0xc8>
    panic("too big a transaction");
    800043e4:	00004517          	auipc	a0,0x4
    800043e8:	14450513          	addi	a0,a0,324 # 80008528 <etext+0x528>
    800043ec:	ffffc097          	auipc	ra,0xffffc
    800043f0:	174080e7          	jalr	372(ra) # 80000560 <panic>
    panic("log_write outside of trans");
    800043f4:	00004517          	auipc	a0,0x4
    800043f8:	14c50513          	addi	a0,a0,332 # 80008540 <etext+0x540>
    800043fc:	ffffc097          	auipc	ra,0xffffc
    80004400:	164080e7          	jalr	356(ra) # 80000560 <panic>
  log.lh.block[i] = b->blockno;
    80004404:	00878693          	addi	a3,a5,8
    80004408:	068a                	slli	a3,a3,0x2
    8000440a:	0001c717          	auipc	a4,0x1c
    8000440e:	78670713          	addi	a4,a4,1926 # 80020b90 <log>
    80004412:	9736                	add	a4,a4,a3
    80004414:	44d4                	lw	a3,12(s1)
    80004416:	cb14                	sw	a3,16(a4)
  if (i == log.lh.n) {  // Add new block to log?
    80004418:	faf609e3          	beq	a2,a5,800043ca <log_write+0x76>
  }
  release(&log.lock);
    8000441c:	0001c517          	auipc	a0,0x1c
    80004420:	77450513          	addi	a0,a0,1908 # 80020b90 <log>
    80004424:	ffffd097          	auipc	ra,0xffffd
    80004428:	8c8080e7          	jalr	-1848(ra) # 80000cec <release>
}
    8000442c:	60e2                	ld	ra,24(sp)
    8000442e:	6442                	ld	s0,16(sp)
    80004430:	64a2                	ld	s1,8(sp)
    80004432:	6902                	ld	s2,0(sp)
    80004434:	6105                	addi	sp,sp,32
    80004436:	8082                	ret

0000000080004438 <initsleeplock>:
#include "proc.h"
#include "sleeplock.h"

void
initsleeplock(struct sleeplock *lk, char *name)
{
    80004438:	1101                	addi	sp,sp,-32
    8000443a:	ec06                	sd	ra,24(sp)
    8000443c:	e822                	sd	s0,16(sp)
    8000443e:	e426                	sd	s1,8(sp)
    80004440:	e04a                	sd	s2,0(sp)
    80004442:	1000                	addi	s0,sp,32
    80004444:	84aa                	mv	s1,a0
    80004446:	892e                	mv	s2,a1
  initlock(&lk->lk, "sleep lock");
    80004448:	00004597          	auipc	a1,0x4
    8000444c:	11858593          	addi	a1,a1,280 # 80008560 <etext+0x560>
    80004450:	0521                	addi	a0,a0,8
    80004452:	ffffc097          	auipc	ra,0xffffc
    80004456:	756080e7          	jalr	1878(ra) # 80000ba8 <initlock>
  lk->name = name;
    8000445a:	0324b023          	sd	s2,32(s1)
  lk->locked = 0;
    8000445e:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    80004462:	0204a423          	sw	zero,40(s1)
}
    80004466:	60e2                	ld	ra,24(sp)
    80004468:	6442                	ld	s0,16(sp)
    8000446a:	64a2                	ld	s1,8(sp)
    8000446c:	6902                	ld	s2,0(sp)
    8000446e:	6105                	addi	sp,sp,32
    80004470:	8082                	ret

0000000080004472 <acquiresleep>:

void
acquiresleep(struct sleeplock *lk)
{
    80004472:	1101                	addi	sp,sp,-32
    80004474:	ec06                	sd	ra,24(sp)
    80004476:	e822                	sd	s0,16(sp)
    80004478:	e426                	sd	s1,8(sp)
    8000447a:	e04a                	sd	s2,0(sp)
    8000447c:	1000                	addi	s0,sp,32
    8000447e:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    80004480:	00850913          	addi	s2,a0,8
    80004484:	854a                	mv	a0,s2
    80004486:	ffffc097          	auipc	ra,0xffffc
    8000448a:	7b2080e7          	jalr	1970(ra) # 80000c38 <acquire>
  while (lk->locked) {
    8000448e:	409c                	lw	a5,0(s1)
    80004490:	cb89                	beqz	a5,800044a2 <acquiresleep+0x30>
    sleep(lk, &lk->lk);
    80004492:	85ca                	mv	a1,s2
    80004494:	8526                	mv	a0,s1
    80004496:	ffffe097          	auipc	ra,0xffffe
    8000449a:	c5e080e7          	jalr	-930(ra) # 800020f4 <sleep>
  while (lk->locked) {
    8000449e:	409c                	lw	a5,0(s1)
    800044a0:	fbed                	bnez	a5,80004492 <acquiresleep+0x20>
  }
  lk->locked = 1;
    800044a2:	4785                	li	a5,1
    800044a4:	c09c                	sw	a5,0(s1)
  lk->pid = myproc()->pid;
    800044a6:	ffffd097          	auipc	ra,0xffffd
    800044aa:	5a4080e7          	jalr	1444(ra) # 80001a4a <myproc>
    800044ae:	591c                	lw	a5,48(a0)
    800044b0:	d49c                	sw	a5,40(s1)
  release(&lk->lk);
    800044b2:	854a                	mv	a0,s2
    800044b4:	ffffd097          	auipc	ra,0xffffd
    800044b8:	838080e7          	jalr	-1992(ra) # 80000cec <release>
}
    800044bc:	60e2                	ld	ra,24(sp)
    800044be:	6442                	ld	s0,16(sp)
    800044c0:	64a2                	ld	s1,8(sp)
    800044c2:	6902                	ld	s2,0(sp)
    800044c4:	6105                	addi	sp,sp,32
    800044c6:	8082                	ret

00000000800044c8 <releasesleep>:

void
releasesleep(struct sleeplock *lk)
{
    800044c8:	1101                	addi	sp,sp,-32
    800044ca:	ec06                	sd	ra,24(sp)
    800044cc:	e822                	sd	s0,16(sp)
    800044ce:	e426                	sd	s1,8(sp)
    800044d0:	e04a                	sd	s2,0(sp)
    800044d2:	1000                	addi	s0,sp,32
    800044d4:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    800044d6:	00850913          	addi	s2,a0,8
    800044da:	854a                	mv	a0,s2
    800044dc:	ffffc097          	auipc	ra,0xffffc
    800044e0:	75c080e7          	jalr	1884(ra) # 80000c38 <acquire>
  lk->locked = 0;
    800044e4:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    800044e8:	0204a423          	sw	zero,40(s1)
  wakeup(lk);
    800044ec:	8526                	mv	a0,s1
    800044ee:	ffffe097          	auipc	ra,0xffffe
    800044f2:	c6a080e7          	jalr	-918(ra) # 80002158 <wakeup>
  release(&lk->lk);
    800044f6:	854a                	mv	a0,s2
    800044f8:	ffffc097          	auipc	ra,0xffffc
    800044fc:	7f4080e7          	jalr	2036(ra) # 80000cec <release>
}
    80004500:	60e2                	ld	ra,24(sp)
    80004502:	6442                	ld	s0,16(sp)
    80004504:	64a2                	ld	s1,8(sp)
    80004506:	6902                	ld	s2,0(sp)
    80004508:	6105                	addi	sp,sp,32
    8000450a:	8082                	ret

000000008000450c <holdingsleep>:

int
holdingsleep(struct sleeplock *lk)
{
    8000450c:	7179                	addi	sp,sp,-48
    8000450e:	f406                	sd	ra,40(sp)
    80004510:	f022                	sd	s0,32(sp)
    80004512:	ec26                	sd	s1,24(sp)
    80004514:	e84a                	sd	s2,16(sp)
    80004516:	1800                	addi	s0,sp,48
    80004518:	84aa                	mv	s1,a0
  int r;
  
  acquire(&lk->lk);
    8000451a:	00850913          	addi	s2,a0,8
    8000451e:	854a                	mv	a0,s2
    80004520:	ffffc097          	auipc	ra,0xffffc
    80004524:	718080e7          	jalr	1816(ra) # 80000c38 <acquire>
  r = lk->locked && (lk->pid == myproc()->pid);
    80004528:	409c                	lw	a5,0(s1)
    8000452a:	ef91                	bnez	a5,80004546 <holdingsleep+0x3a>
    8000452c:	4481                	li	s1,0
  release(&lk->lk);
    8000452e:	854a                	mv	a0,s2
    80004530:	ffffc097          	auipc	ra,0xffffc
    80004534:	7bc080e7          	jalr	1980(ra) # 80000cec <release>
  return r;
}
    80004538:	8526                	mv	a0,s1
    8000453a:	70a2                	ld	ra,40(sp)
    8000453c:	7402                	ld	s0,32(sp)
    8000453e:	64e2                	ld	s1,24(sp)
    80004540:	6942                	ld	s2,16(sp)
    80004542:	6145                	addi	sp,sp,48
    80004544:	8082                	ret
    80004546:	e44e                	sd	s3,8(sp)
  r = lk->locked && (lk->pid == myproc()->pid);
    80004548:	0284a983          	lw	s3,40(s1)
    8000454c:	ffffd097          	auipc	ra,0xffffd
    80004550:	4fe080e7          	jalr	1278(ra) # 80001a4a <myproc>
    80004554:	5904                	lw	s1,48(a0)
    80004556:	413484b3          	sub	s1,s1,s3
    8000455a:	0014b493          	seqz	s1,s1
    8000455e:	69a2                	ld	s3,8(sp)
    80004560:	b7f9                	j	8000452e <holdingsleep+0x22>

0000000080004562 <fileinit>:
  struct file file[NFILE];
} ftable;

void
fileinit(void)
{
    80004562:	1141                	addi	sp,sp,-16
    80004564:	e406                	sd	ra,8(sp)
    80004566:	e022                	sd	s0,0(sp)
    80004568:	0800                	addi	s0,sp,16
  initlock(&ftable.lock, "ftable");
    8000456a:	00004597          	auipc	a1,0x4
    8000456e:	00658593          	addi	a1,a1,6 # 80008570 <etext+0x570>
    80004572:	0001c517          	auipc	a0,0x1c
    80004576:	76650513          	addi	a0,a0,1894 # 80020cd8 <ftable>
    8000457a:	ffffc097          	auipc	ra,0xffffc
    8000457e:	62e080e7          	jalr	1582(ra) # 80000ba8 <initlock>
}
    80004582:	60a2                	ld	ra,8(sp)
    80004584:	6402                	ld	s0,0(sp)
    80004586:	0141                	addi	sp,sp,16
    80004588:	8082                	ret

000000008000458a <filealloc>:

// Allocate a file structure.
struct file*
filealloc(void)
{
    8000458a:	1101                	addi	sp,sp,-32
    8000458c:	ec06                	sd	ra,24(sp)
    8000458e:	e822                	sd	s0,16(sp)
    80004590:	e426                	sd	s1,8(sp)
    80004592:	1000                	addi	s0,sp,32
  struct file *f;

  acquire(&ftable.lock);
    80004594:	0001c517          	auipc	a0,0x1c
    80004598:	74450513          	addi	a0,a0,1860 # 80020cd8 <ftable>
    8000459c:	ffffc097          	auipc	ra,0xffffc
    800045a0:	69c080e7          	jalr	1692(ra) # 80000c38 <acquire>
  for(f = ftable.file; f < ftable.file + NFILE; f++){
    800045a4:	0001c497          	auipc	s1,0x1c
    800045a8:	74c48493          	addi	s1,s1,1868 # 80020cf0 <ftable+0x18>
    800045ac:	0001d717          	auipc	a4,0x1d
    800045b0:	6e470713          	addi	a4,a4,1764 # 80021c90 <disk>
    if(f->ref == 0){
    800045b4:	40dc                	lw	a5,4(s1)
    800045b6:	cf99                	beqz	a5,800045d4 <filealloc+0x4a>
  for(f = ftable.file; f < ftable.file + NFILE; f++){
    800045b8:	02848493          	addi	s1,s1,40
    800045bc:	fee49ce3          	bne	s1,a4,800045b4 <filealloc+0x2a>
      f->ref = 1;
      release(&ftable.lock);
      return f;
    }
  }
  release(&ftable.lock);
    800045c0:	0001c517          	auipc	a0,0x1c
    800045c4:	71850513          	addi	a0,a0,1816 # 80020cd8 <ftable>
    800045c8:	ffffc097          	auipc	ra,0xffffc
    800045cc:	724080e7          	jalr	1828(ra) # 80000cec <release>
  return 0;
    800045d0:	4481                	li	s1,0
    800045d2:	a819                	j	800045e8 <filealloc+0x5e>
      f->ref = 1;
    800045d4:	4785                	li	a5,1
    800045d6:	c0dc                	sw	a5,4(s1)
      release(&ftable.lock);
    800045d8:	0001c517          	auipc	a0,0x1c
    800045dc:	70050513          	addi	a0,a0,1792 # 80020cd8 <ftable>
    800045e0:	ffffc097          	auipc	ra,0xffffc
    800045e4:	70c080e7          	jalr	1804(ra) # 80000cec <release>
}
    800045e8:	8526                	mv	a0,s1
    800045ea:	60e2                	ld	ra,24(sp)
    800045ec:	6442                	ld	s0,16(sp)
    800045ee:	64a2                	ld	s1,8(sp)
    800045f0:	6105                	addi	sp,sp,32
    800045f2:	8082                	ret

00000000800045f4 <filedup>:

// Increment ref count for file f.
struct file*
filedup(struct file *f)
{
    800045f4:	1101                	addi	sp,sp,-32
    800045f6:	ec06                	sd	ra,24(sp)
    800045f8:	e822                	sd	s0,16(sp)
    800045fa:	e426                	sd	s1,8(sp)
    800045fc:	1000                	addi	s0,sp,32
    800045fe:	84aa                	mv	s1,a0
  acquire(&ftable.lock);
    80004600:	0001c517          	auipc	a0,0x1c
    80004604:	6d850513          	addi	a0,a0,1752 # 80020cd8 <ftable>
    80004608:	ffffc097          	auipc	ra,0xffffc
    8000460c:	630080e7          	jalr	1584(ra) # 80000c38 <acquire>
  if(f->ref < 1)
    80004610:	40dc                	lw	a5,4(s1)
    80004612:	02f05263          	blez	a5,80004636 <filedup+0x42>
    panic("filedup");
  f->ref++;
    80004616:	2785                	addiw	a5,a5,1
    80004618:	c0dc                	sw	a5,4(s1)
  release(&ftable.lock);
    8000461a:	0001c517          	auipc	a0,0x1c
    8000461e:	6be50513          	addi	a0,a0,1726 # 80020cd8 <ftable>
    80004622:	ffffc097          	auipc	ra,0xffffc
    80004626:	6ca080e7          	jalr	1738(ra) # 80000cec <release>
  return f;
}
    8000462a:	8526                	mv	a0,s1
    8000462c:	60e2                	ld	ra,24(sp)
    8000462e:	6442                	ld	s0,16(sp)
    80004630:	64a2                	ld	s1,8(sp)
    80004632:	6105                	addi	sp,sp,32
    80004634:	8082                	ret
    panic("filedup");
    80004636:	00004517          	auipc	a0,0x4
    8000463a:	f4250513          	addi	a0,a0,-190 # 80008578 <etext+0x578>
    8000463e:	ffffc097          	auipc	ra,0xffffc
    80004642:	f22080e7          	jalr	-222(ra) # 80000560 <panic>

0000000080004646 <fileclose>:

// Close file f.  (Decrement ref count, close when reaches 0.)
void
fileclose(struct file *f)
{
    80004646:	7139                	addi	sp,sp,-64
    80004648:	fc06                	sd	ra,56(sp)
    8000464a:	f822                	sd	s0,48(sp)
    8000464c:	f426                	sd	s1,40(sp)
    8000464e:	0080                	addi	s0,sp,64
    80004650:	84aa                	mv	s1,a0
  struct file ff;

  acquire(&ftable.lock);
    80004652:	0001c517          	auipc	a0,0x1c
    80004656:	68650513          	addi	a0,a0,1670 # 80020cd8 <ftable>
    8000465a:	ffffc097          	auipc	ra,0xffffc
    8000465e:	5de080e7          	jalr	1502(ra) # 80000c38 <acquire>
  if(f->ref < 1)
    80004662:	40dc                	lw	a5,4(s1)
    80004664:	04f05c63          	blez	a5,800046bc <fileclose+0x76>
    panic("fileclose");
  if(--f->ref > 0){
    80004668:	37fd                	addiw	a5,a5,-1
    8000466a:	0007871b          	sext.w	a4,a5
    8000466e:	c0dc                	sw	a5,4(s1)
    80004670:	06e04263          	bgtz	a4,800046d4 <fileclose+0x8e>
    80004674:	f04a                	sd	s2,32(sp)
    80004676:	ec4e                	sd	s3,24(sp)
    80004678:	e852                	sd	s4,16(sp)
    8000467a:	e456                	sd	s5,8(sp)
    release(&ftable.lock);
    return;
  }
  ff = *f;
    8000467c:	0004a903          	lw	s2,0(s1)
    80004680:	0094ca83          	lbu	s5,9(s1)
    80004684:	0104ba03          	ld	s4,16(s1)
    80004688:	0184b983          	ld	s3,24(s1)
  f->ref = 0;
    8000468c:	0004a223          	sw	zero,4(s1)
  f->type = FD_NONE;
    80004690:	0004a023          	sw	zero,0(s1)
  release(&ftable.lock);
    80004694:	0001c517          	auipc	a0,0x1c
    80004698:	64450513          	addi	a0,a0,1604 # 80020cd8 <ftable>
    8000469c:	ffffc097          	auipc	ra,0xffffc
    800046a0:	650080e7          	jalr	1616(ra) # 80000cec <release>

  if(ff.type == FD_PIPE){
    800046a4:	4785                	li	a5,1
    800046a6:	04f90463          	beq	s2,a5,800046ee <fileclose+0xa8>
    pipeclose(ff.pipe, ff.writable);
  } else if(ff.type == FD_INODE || ff.type == FD_DEVICE){
    800046aa:	3979                	addiw	s2,s2,-2
    800046ac:	4785                	li	a5,1
    800046ae:	0527fb63          	bgeu	a5,s2,80004704 <fileclose+0xbe>
    800046b2:	7902                	ld	s2,32(sp)
    800046b4:	69e2                	ld	s3,24(sp)
    800046b6:	6a42                	ld	s4,16(sp)
    800046b8:	6aa2                	ld	s5,8(sp)
    800046ba:	a02d                	j	800046e4 <fileclose+0x9e>
    800046bc:	f04a                	sd	s2,32(sp)
    800046be:	ec4e                	sd	s3,24(sp)
    800046c0:	e852                	sd	s4,16(sp)
    800046c2:	e456                	sd	s5,8(sp)
    panic("fileclose");
    800046c4:	00004517          	auipc	a0,0x4
    800046c8:	ebc50513          	addi	a0,a0,-324 # 80008580 <etext+0x580>
    800046cc:	ffffc097          	auipc	ra,0xffffc
    800046d0:	e94080e7          	jalr	-364(ra) # 80000560 <panic>
    release(&ftable.lock);
    800046d4:	0001c517          	auipc	a0,0x1c
    800046d8:	60450513          	addi	a0,a0,1540 # 80020cd8 <ftable>
    800046dc:	ffffc097          	auipc	ra,0xffffc
    800046e0:	610080e7          	jalr	1552(ra) # 80000cec <release>
    begin_op();
    iput(ff.ip);
    end_op();
  }
}
    800046e4:	70e2                	ld	ra,56(sp)
    800046e6:	7442                	ld	s0,48(sp)
    800046e8:	74a2                	ld	s1,40(sp)
    800046ea:	6121                	addi	sp,sp,64
    800046ec:	8082                	ret
    pipeclose(ff.pipe, ff.writable);
    800046ee:	85d6                	mv	a1,s5
    800046f0:	8552                	mv	a0,s4
    800046f2:	00000097          	auipc	ra,0x0
    800046f6:	3a2080e7          	jalr	930(ra) # 80004a94 <pipeclose>
    800046fa:	7902                	ld	s2,32(sp)
    800046fc:	69e2                	ld	s3,24(sp)
    800046fe:	6a42                	ld	s4,16(sp)
    80004700:	6aa2                	ld	s5,8(sp)
    80004702:	b7cd                	j	800046e4 <fileclose+0x9e>
    begin_op();
    80004704:	00000097          	auipc	ra,0x0
    80004708:	a78080e7          	jalr	-1416(ra) # 8000417c <begin_op>
    iput(ff.ip);
    8000470c:	854e                	mv	a0,s3
    8000470e:	fffff097          	auipc	ra,0xfffff
    80004712:	25e080e7          	jalr	606(ra) # 8000396c <iput>
    end_op();
    80004716:	00000097          	auipc	ra,0x0
    8000471a:	ae0080e7          	jalr	-1312(ra) # 800041f6 <end_op>
    8000471e:	7902                	ld	s2,32(sp)
    80004720:	69e2                	ld	s3,24(sp)
    80004722:	6a42                	ld	s4,16(sp)
    80004724:	6aa2                	ld	s5,8(sp)
    80004726:	bf7d                	j	800046e4 <fileclose+0x9e>

0000000080004728 <filestat>:

// Get metadata about file f.
// addr is a user virtual address, pointing to a struct stat.
int
filestat(struct file *f, uint64 addr)
{
    80004728:	715d                	addi	sp,sp,-80
    8000472a:	e486                	sd	ra,72(sp)
    8000472c:	e0a2                	sd	s0,64(sp)
    8000472e:	fc26                	sd	s1,56(sp)
    80004730:	f44e                	sd	s3,40(sp)
    80004732:	0880                	addi	s0,sp,80
    80004734:	84aa                	mv	s1,a0
    80004736:	89ae                	mv	s3,a1
  struct proc *p = myproc();
    80004738:	ffffd097          	auipc	ra,0xffffd
    8000473c:	312080e7          	jalr	786(ra) # 80001a4a <myproc>
  struct stat st;
  
  if(f->type == FD_INODE || f->type == FD_DEVICE){
    80004740:	409c                	lw	a5,0(s1)
    80004742:	37f9                	addiw	a5,a5,-2
    80004744:	4705                	li	a4,1
    80004746:	04f76863          	bltu	a4,a5,80004796 <filestat+0x6e>
    8000474a:	f84a                	sd	s2,48(sp)
    8000474c:	892a                	mv	s2,a0
    ilock(f->ip);
    8000474e:	6c88                	ld	a0,24(s1)
    80004750:	fffff097          	auipc	ra,0xfffff
    80004754:	05e080e7          	jalr	94(ra) # 800037ae <ilock>
    stati(f->ip, &st);
    80004758:	fb840593          	addi	a1,s0,-72
    8000475c:	6c88                	ld	a0,24(s1)
    8000475e:	fffff097          	auipc	ra,0xfffff
    80004762:	2de080e7          	jalr	734(ra) # 80003a3c <stati>
    iunlock(f->ip);
    80004766:	6c88                	ld	a0,24(s1)
    80004768:	fffff097          	auipc	ra,0xfffff
    8000476c:	10c080e7          	jalr	268(ra) # 80003874 <iunlock>
    if(copyout(p->pagetable, addr, (char *)&st, sizeof(st)) < 0)
    80004770:	46e1                	li	a3,24
    80004772:	fb840613          	addi	a2,s0,-72
    80004776:	85ce                	mv	a1,s3
    80004778:	05093503          	ld	a0,80(s2)
    8000477c:	ffffd097          	auipc	ra,0xffffd
    80004780:	f66080e7          	jalr	-154(ra) # 800016e2 <copyout>
    80004784:	41f5551b          	sraiw	a0,a0,0x1f
    80004788:	7942                	ld	s2,48(sp)
      return -1;
    return 0;
  }
  return -1;
}
    8000478a:	60a6                	ld	ra,72(sp)
    8000478c:	6406                	ld	s0,64(sp)
    8000478e:	74e2                	ld	s1,56(sp)
    80004790:	79a2                	ld	s3,40(sp)
    80004792:	6161                	addi	sp,sp,80
    80004794:	8082                	ret
  return -1;
    80004796:	557d                	li	a0,-1
    80004798:	bfcd                	j	8000478a <filestat+0x62>

000000008000479a <fileread>:

// Read from file f.
// addr is a user virtual address.
int
fileread(struct file *f, uint64 addr, int n)
{
    8000479a:	7179                	addi	sp,sp,-48
    8000479c:	f406                	sd	ra,40(sp)
    8000479e:	f022                	sd	s0,32(sp)
    800047a0:	e84a                	sd	s2,16(sp)
    800047a2:	1800                	addi	s0,sp,48
  int r = 0;

  if(f->readable == 0)
    800047a4:	00854783          	lbu	a5,8(a0)
    800047a8:	cbc5                	beqz	a5,80004858 <fileread+0xbe>
    800047aa:	ec26                	sd	s1,24(sp)
    800047ac:	e44e                	sd	s3,8(sp)
    800047ae:	84aa                	mv	s1,a0
    800047b0:	89ae                	mv	s3,a1
    800047b2:	8932                	mv	s2,a2
    return -1;

  if(f->type == FD_PIPE){
    800047b4:	411c                	lw	a5,0(a0)
    800047b6:	4705                	li	a4,1
    800047b8:	04e78963          	beq	a5,a4,8000480a <fileread+0x70>
    r = piperead(f->pipe, addr, n);
  } else if(f->type == FD_DEVICE){
    800047bc:	470d                	li	a4,3
    800047be:	04e78f63          	beq	a5,a4,8000481c <fileread+0x82>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
      return -1;
    r = devsw[f->major].read(1, addr, n);
  } else if(f->type == FD_INODE){
    800047c2:	4709                	li	a4,2
    800047c4:	08e79263          	bne	a5,a4,80004848 <fileread+0xae>
    ilock(f->ip);
    800047c8:	6d08                	ld	a0,24(a0)
    800047ca:	fffff097          	auipc	ra,0xfffff
    800047ce:	fe4080e7          	jalr	-28(ra) # 800037ae <ilock>
    if((r = readi(f->ip, 1, addr, f->off, n)) > 0)
    800047d2:	874a                	mv	a4,s2
    800047d4:	5094                	lw	a3,32(s1)
    800047d6:	864e                	mv	a2,s3
    800047d8:	4585                	li	a1,1
    800047da:	6c88                	ld	a0,24(s1)
    800047dc:	fffff097          	auipc	ra,0xfffff
    800047e0:	28a080e7          	jalr	650(ra) # 80003a66 <readi>
    800047e4:	892a                	mv	s2,a0
    800047e6:	00a05563          	blez	a0,800047f0 <fileread+0x56>
      f->off += r;
    800047ea:	509c                	lw	a5,32(s1)
    800047ec:	9fa9                	addw	a5,a5,a0
    800047ee:	d09c                	sw	a5,32(s1)
    iunlock(f->ip);
    800047f0:	6c88                	ld	a0,24(s1)
    800047f2:	fffff097          	auipc	ra,0xfffff
    800047f6:	082080e7          	jalr	130(ra) # 80003874 <iunlock>
    800047fa:	64e2                	ld	s1,24(sp)
    800047fc:	69a2                	ld	s3,8(sp)
  } else {
    panic("fileread");
  }

  return r;
}
    800047fe:	854a                	mv	a0,s2
    80004800:	70a2                	ld	ra,40(sp)
    80004802:	7402                	ld	s0,32(sp)
    80004804:	6942                	ld	s2,16(sp)
    80004806:	6145                	addi	sp,sp,48
    80004808:	8082                	ret
    r = piperead(f->pipe, addr, n);
    8000480a:	6908                	ld	a0,16(a0)
    8000480c:	00000097          	auipc	ra,0x0
    80004810:	400080e7          	jalr	1024(ra) # 80004c0c <piperead>
    80004814:	892a                	mv	s2,a0
    80004816:	64e2                	ld	s1,24(sp)
    80004818:	69a2                	ld	s3,8(sp)
    8000481a:	b7d5                	j	800047fe <fileread+0x64>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
    8000481c:	02451783          	lh	a5,36(a0)
    80004820:	03079693          	slli	a3,a5,0x30
    80004824:	92c1                	srli	a3,a3,0x30
    80004826:	4725                	li	a4,9
    80004828:	02d76a63          	bltu	a4,a3,8000485c <fileread+0xc2>
    8000482c:	0792                	slli	a5,a5,0x4
    8000482e:	0001c717          	auipc	a4,0x1c
    80004832:	40a70713          	addi	a4,a4,1034 # 80020c38 <devsw>
    80004836:	97ba                	add	a5,a5,a4
    80004838:	639c                	ld	a5,0(a5)
    8000483a:	c78d                	beqz	a5,80004864 <fileread+0xca>
    r = devsw[f->major].read(1, addr, n);
    8000483c:	4505                	li	a0,1
    8000483e:	9782                	jalr	a5
    80004840:	892a                	mv	s2,a0
    80004842:	64e2                	ld	s1,24(sp)
    80004844:	69a2                	ld	s3,8(sp)
    80004846:	bf65                	j	800047fe <fileread+0x64>
    panic("fileread");
    80004848:	00004517          	auipc	a0,0x4
    8000484c:	d4850513          	addi	a0,a0,-696 # 80008590 <etext+0x590>
    80004850:	ffffc097          	auipc	ra,0xffffc
    80004854:	d10080e7          	jalr	-752(ra) # 80000560 <panic>
    return -1;
    80004858:	597d                	li	s2,-1
    8000485a:	b755                	j	800047fe <fileread+0x64>
      return -1;
    8000485c:	597d                	li	s2,-1
    8000485e:	64e2                	ld	s1,24(sp)
    80004860:	69a2                	ld	s3,8(sp)
    80004862:	bf71                	j	800047fe <fileread+0x64>
    80004864:	597d                	li	s2,-1
    80004866:	64e2                	ld	s1,24(sp)
    80004868:	69a2                	ld	s3,8(sp)
    8000486a:	bf51                	j	800047fe <fileread+0x64>

000000008000486c <filewrite>:
int
filewrite(struct file *f, uint64 addr, int n)
{
  int r, ret = 0;

  if(f->writable == 0)
    8000486c:	00954783          	lbu	a5,9(a0)
    80004870:	12078963          	beqz	a5,800049a2 <filewrite+0x136>
{
    80004874:	715d                	addi	sp,sp,-80
    80004876:	e486                	sd	ra,72(sp)
    80004878:	e0a2                	sd	s0,64(sp)
    8000487a:	f84a                	sd	s2,48(sp)
    8000487c:	f052                	sd	s4,32(sp)
    8000487e:	e85a                	sd	s6,16(sp)
    80004880:	0880                	addi	s0,sp,80
    80004882:	892a                	mv	s2,a0
    80004884:	8b2e                	mv	s6,a1
    80004886:	8a32                	mv	s4,a2
    return -1;

  if(f->type == FD_PIPE){
    80004888:	411c                	lw	a5,0(a0)
    8000488a:	4705                	li	a4,1
    8000488c:	02e78763          	beq	a5,a4,800048ba <filewrite+0x4e>
    ret = pipewrite(f->pipe, addr, n);
  } else if(f->type == FD_DEVICE){
    80004890:	470d                	li	a4,3
    80004892:	02e78a63          	beq	a5,a4,800048c6 <filewrite+0x5a>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
      return -1;
    ret = devsw[f->major].write(1, addr, n);
  } else if(f->type == FD_INODE){
    80004896:	4709                	li	a4,2
    80004898:	0ee79863          	bne	a5,a4,80004988 <filewrite+0x11c>
    8000489c:	f44e                	sd	s3,40(sp)
    // and 2 blocks of slop for non-aligned writes.
    // this really belongs lower down, since writei()
    // might be writing a device like the console.
    int max = ((MAXOPBLOCKS-1-1-2) / 2) * BSIZE;
    int i = 0;
    while(i < n){
    8000489e:	0cc05463          	blez	a2,80004966 <filewrite+0xfa>
    800048a2:	fc26                	sd	s1,56(sp)
    800048a4:	ec56                	sd	s5,24(sp)
    800048a6:	e45e                	sd	s7,8(sp)
    800048a8:	e062                	sd	s8,0(sp)
    int i = 0;
    800048aa:	4981                	li	s3,0
      int n1 = n - i;
      if(n1 > max)
    800048ac:	6b85                	lui	s7,0x1
    800048ae:	c00b8b93          	addi	s7,s7,-1024 # c00 <_entry-0x7ffff400>
    800048b2:	6c05                	lui	s8,0x1
    800048b4:	c00c0c1b          	addiw	s8,s8,-1024 # c00 <_entry-0x7ffff400>
    800048b8:	a851                	j	8000494c <filewrite+0xe0>
    ret = pipewrite(f->pipe, addr, n);
    800048ba:	6908                	ld	a0,16(a0)
    800048bc:	00000097          	auipc	ra,0x0
    800048c0:	248080e7          	jalr	584(ra) # 80004b04 <pipewrite>
    800048c4:	a85d                	j	8000497a <filewrite+0x10e>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
    800048c6:	02451783          	lh	a5,36(a0)
    800048ca:	03079693          	slli	a3,a5,0x30
    800048ce:	92c1                	srli	a3,a3,0x30
    800048d0:	4725                	li	a4,9
    800048d2:	0cd76a63          	bltu	a4,a3,800049a6 <filewrite+0x13a>
    800048d6:	0792                	slli	a5,a5,0x4
    800048d8:	0001c717          	auipc	a4,0x1c
    800048dc:	36070713          	addi	a4,a4,864 # 80020c38 <devsw>
    800048e0:	97ba                	add	a5,a5,a4
    800048e2:	679c                	ld	a5,8(a5)
    800048e4:	c3f9                	beqz	a5,800049aa <filewrite+0x13e>
    ret = devsw[f->major].write(1, addr, n);
    800048e6:	4505                	li	a0,1
    800048e8:	9782                	jalr	a5
    800048ea:	a841                	j	8000497a <filewrite+0x10e>
      if(n1 > max)
    800048ec:	00048a9b          	sext.w	s5,s1
        n1 = max;

      begin_op();
    800048f0:	00000097          	auipc	ra,0x0
    800048f4:	88c080e7          	jalr	-1908(ra) # 8000417c <begin_op>
      ilock(f->ip);
    800048f8:	01893503          	ld	a0,24(s2)
    800048fc:	fffff097          	auipc	ra,0xfffff
    80004900:	eb2080e7          	jalr	-334(ra) # 800037ae <ilock>
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    80004904:	8756                	mv	a4,s5
    80004906:	02092683          	lw	a3,32(s2)
    8000490a:	01698633          	add	a2,s3,s6
    8000490e:	4585                	li	a1,1
    80004910:	01893503          	ld	a0,24(s2)
    80004914:	fffff097          	auipc	ra,0xfffff
    80004918:	262080e7          	jalr	610(ra) # 80003b76 <writei>
    8000491c:	84aa                	mv	s1,a0
    8000491e:	00a05763          	blez	a0,8000492c <filewrite+0xc0>
        f->off += r;
    80004922:	02092783          	lw	a5,32(s2)
    80004926:	9fa9                	addw	a5,a5,a0
    80004928:	02f92023          	sw	a5,32(s2)
      iunlock(f->ip);
    8000492c:	01893503          	ld	a0,24(s2)
    80004930:	fffff097          	auipc	ra,0xfffff
    80004934:	f44080e7          	jalr	-188(ra) # 80003874 <iunlock>
      end_op();
    80004938:	00000097          	auipc	ra,0x0
    8000493c:	8be080e7          	jalr	-1858(ra) # 800041f6 <end_op>

      if(r != n1){
    80004940:	029a9563          	bne	s5,s1,8000496a <filewrite+0xfe>
        // error from writei
        break;
      }
      i += r;
    80004944:	013489bb          	addw	s3,s1,s3
    while(i < n){
    80004948:	0149da63          	bge	s3,s4,8000495c <filewrite+0xf0>
      int n1 = n - i;
    8000494c:	413a04bb          	subw	s1,s4,s3
      if(n1 > max)
    80004950:	0004879b          	sext.w	a5,s1
    80004954:	f8fbdce3          	bge	s7,a5,800048ec <filewrite+0x80>
    80004958:	84e2                	mv	s1,s8
    8000495a:	bf49                	j	800048ec <filewrite+0x80>
    8000495c:	74e2                	ld	s1,56(sp)
    8000495e:	6ae2                	ld	s5,24(sp)
    80004960:	6ba2                	ld	s7,8(sp)
    80004962:	6c02                	ld	s8,0(sp)
    80004964:	a039                	j	80004972 <filewrite+0x106>
    int i = 0;
    80004966:	4981                	li	s3,0
    80004968:	a029                	j	80004972 <filewrite+0x106>
    8000496a:	74e2                	ld	s1,56(sp)
    8000496c:	6ae2                	ld	s5,24(sp)
    8000496e:	6ba2                	ld	s7,8(sp)
    80004970:	6c02                	ld	s8,0(sp)
    }
    ret = (i == n ? n : -1);
    80004972:	033a1e63          	bne	s4,s3,800049ae <filewrite+0x142>
    80004976:	8552                	mv	a0,s4
    80004978:	79a2                	ld	s3,40(sp)
  } else {
    panic("filewrite");
  }

  return ret;
}
    8000497a:	60a6                	ld	ra,72(sp)
    8000497c:	6406                	ld	s0,64(sp)
    8000497e:	7942                	ld	s2,48(sp)
    80004980:	7a02                	ld	s4,32(sp)
    80004982:	6b42                	ld	s6,16(sp)
    80004984:	6161                	addi	sp,sp,80
    80004986:	8082                	ret
    80004988:	fc26                	sd	s1,56(sp)
    8000498a:	f44e                	sd	s3,40(sp)
    8000498c:	ec56                	sd	s5,24(sp)
    8000498e:	e45e                	sd	s7,8(sp)
    80004990:	e062                	sd	s8,0(sp)
    panic("filewrite");
    80004992:	00004517          	auipc	a0,0x4
    80004996:	c0e50513          	addi	a0,a0,-1010 # 800085a0 <etext+0x5a0>
    8000499a:	ffffc097          	auipc	ra,0xffffc
    8000499e:	bc6080e7          	jalr	-1082(ra) # 80000560 <panic>
    return -1;
    800049a2:	557d                	li	a0,-1
}
    800049a4:	8082                	ret
      return -1;
    800049a6:	557d                	li	a0,-1
    800049a8:	bfc9                	j	8000497a <filewrite+0x10e>
    800049aa:	557d                	li	a0,-1
    800049ac:	b7f9                	j	8000497a <filewrite+0x10e>
    ret = (i == n ? n : -1);
    800049ae:	557d                	li	a0,-1
    800049b0:	79a2                	ld	s3,40(sp)
    800049b2:	b7e1                	j	8000497a <filewrite+0x10e>

00000000800049b4 <pipealloc>:
  int writeopen;  // write fd is still open
};

int
pipealloc(struct file **f0, struct file **f1)
{
    800049b4:	7179                	addi	sp,sp,-48
    800049b6:	f406                	sd	ra,40(sp)
    800049b8:	f022                	sd	s0,32(sp)
    800049ba:	ec26                	sd	s1,24(sp)
    800049bc:	e052                	sd	s4,0(sp)
    800049be:	1800                	addi	s0,sp,48
    800049c0:	84aa                	mv	s1,a0
    800049c2:	8a2e                	mv	s4,a1
  struct pipe *pi;

  pi = 0;
  *f0 = *f1 = 0;
    800049c4:	0005b023          	sd	zero,0(a1)
    800049c8:	00053023          	sd	zero,0(a0)
  if((*f0 = filealloc()) == 0 || (*f1 = filealloc()) == 0)
    800049cc:	00000097          	auipc	ra,0x0
    800049d0:	bbe080e7          	jalr	-1090(ra) # 8000458a <filealloc>
    800049d4:	e088                	sd	a0,0(s1)
    800049d6:	cd49                	beqz	a0,80004a70 <pipealloc+0xbc>
    800049d8:	00000097          	auipc	ra,0x0
    800049dc:	bb2080e7          	jalr	-1102(ra) # 8000458a <filealloc>
    800049e0:	00aa3023          	sd	a0,0(s4)
    800049e4:	c141                	beqz	a0,80004a64 <pipealloc+0xb0>
    800049e6:	e84a                	sd	s2,16(sp)
    goto bad;
  if((pi = (struct pipe*)kalloc()) == 0)
    800049e8:	ffffc097          	auipc	ra,0xffffc
    800049ec:	160080e7          	jalr	352(ra) # 80000b48 <kalloc>
    800049f0:	892a                	mv	s2,a0
    800049f2:	c13d                	beqz	a0,80004a58 <pipealloc+0xa4>
    800049f4:	e44e                	sd	s3,8(sp)
    goto bad;
  pi->readopen = 1;
    800049f6:	4985                	li	s3,1
    800049f8:	23352023          	sw	s3,544(a0)
  pi->writeopen = 1;
    800049fc:	23352223          	sw	s3,548(a0)
  pi->nwrite = 0;
    80004a00:	20052e23          	sw	zero,540(a0)
  pi->nread = 0;
    80004a04:	20052c23          	sw	zero,536(a0)
  initlock(&pi->lock, "pipe");
    80004a08:	00004597          	auipc	a1,0x4
    80004a0c:	ba858593          	addi	a1,a1,-1112 # 800085b0 <etext+0x5b0>
    80004a10:	ffffc097          	auipc	ra,0xffffc
    80004a14:	198080e7          	jalr	408(ra) # 80000ba8 <initlock>
  (*f0)->type = FD_PIPE;
    80004a18:	609c                	ld	a5,0(s1)
    80004a1a:	0137a023          	sw	s3,0(a5)
  (*f0)->readable = 1;
    80004a1e:	609c                	ld	a5,0(s1)
    80004a20:	01378423          	sb	s3,8(a5)
  (*f0)->writable = 0;
    80004a24:	609c                	ld	a5,0(s1)
    80004a26:	000784a3          	sb	zero,9(a5)
  (*f0)->pipe = pi;
    80004a2a:	609c                	ld	a5,0(s1)
    80004a2c:	0127b823          	sd	s2,16(a5)
  (*f1)->type = FD_PIPE;
    80004a30:	000a3783          	ld	a5,0(s4)
    80004a34:	0137a023          	sw	s3,0(a5)
  (*f1)->readable = 0;
    80004a38:	000a3783          	ld	a5,0(s4)
    80004a3c:	00078423          	sb	zero,8(a5)
  (*f1)->writable = 1;
    80004a40:	000a3783          	ld	a5,0(s4)
    80004a44:	013784a3          	sb	s3,9(a5)
  (*f1)->pipe = pi;
    80004a48:	000a3783          	ld	a5,0(s4)
    80004a4c:	0127b823          	sd	s2,16(a5)
  return 0;
    80004a50:	4501                	li	a0,0
    80004a52:	6942                	ld	s2,16(sp)
    80004a54:	69a2                	ld	s3,8(sp)
    80004a56:	a03d                	j	80004a84 <pipealloc+0xd0>

 bad:
  if(pi)
    kfree((char*)pi);
  if(*f0)
    80004a58:	6088                	ld	a0,0(s1)
    80004a5a:	c119                	beqz	a0,80004a60 <pipealloc+0xac>
    80004a5c:	6942                	ld	s2,16(sp)
    80004a5e:	a029                	j	80004a68 <pipealloc+0xb4>
    80004a60:	6942                	ld	s2,16(sp)
    80004a62:	a039                	j	80004a70 <pipealloc+0xbc>
    80004a64:	6088                	ld	a0,0(s1)
    80004a66:	c50d                	beqz	a0,80004a90 <pipealloc+0xdc>
    fileclose(*f0);
    80004a68:	00000097          	auipc	ra,0x0
    80004a6c:	bde080e7          	jalr	-1058(ra) # 80004646 <fileclose>
  if(*f1)
    80004a70:	000a3783          	ld	a5,0(s4)
    fileclose(*f1);
  return -1;
    80004a74:	557d                	li	a0,-1
  if(*f1)
    80004a76:	c799                	beqz	a5,80004a84 <pipealloc+0xd0>
    fileclose(*f1);
    80004a78:	853e                	mv	a0,a5
    80004a7a:	00000097          	auipc	ra,0x0
    80004a7e:	bcc080e7          	jalr	-1076(ra) # 80004646 <fileclose>
  return -1;
    80004a82:	557d                	li	a0,-1
}
    80004a84:	70a2                	ld	ra,40(sp)
    80004a86:	7402                	ld	s0,32(sp)
    80004a88:	64e2                	ld	s1,24(sp)
    80004a8a:	6a02                	ld	s4,0(sp)
    80004a8c:	6145                	addi	sp,sp,48
    80004a8e:	8082                	ret
  return -1;
    80004a90:	557d                	li	a0,-1
    80004a92:	bfcd                	j	80004a84 <pipealloc+0xd0>

0000000080004a94 <pipeclose>:

void
pipeclose(struct pipe *pi, int writable)
{
    80004a94:	1101                	addi	sp,sp,-32
    80004a96:	ec06                	sd	ra,24(sp)
    80004a98:	e822                	sd	s0,16(sp)
    80004a9a:	e426                	sd	s1,8(sp)
    80004a9c:	e04a                	sd	s2,0(sp)
    80004a9e:	1000                	addi	s0,sp,32
    80004aa0:	84aa                	mv	s1,a0
    80004aa2:	892e                	mv	s2,a1
  acquire(&pi->lock);
    80004aa4:	ffffc097          	auipc	ra,0xffffc
    80004aa8:	194080e7          	jalr	404(ra) # 80000c38 <acquire>
  if(writable){
    80004aac:	02090d63          	beqz	s2,80004ae6 <pipeclose+0x52>
    pi->writeopen = 0;
    80004ab0:	2204a223          	sw	zero,548(s1)
    wakeup(&pi->nread);
    80004ab4:	21848513          	addi	a0,s1,536
    80004ab8:	ffffd097          	auipc	ra,0xffffd
    80004abc:	6a0080e7          	jalr	1696(ra) # 80002158 <wakeup>
  } else {
    pi->readopen = 0;
    wakeup(&pi->nwrite);
  }
  if(pi->readopen == 0 && pi->writeopen == 0){
    80004ac0:	2204b783          	ld	a5,544(s1)
    80004ac4:	eb95                	bnez	a5,80004af8 <pipeclose+0x64>
    release(&pi->lock);
    80004ac6:	8526                	mv	a0,s1
    80004ac8:	ffffc097          	auipc	ra,0xffffc
    80004acc:	224080e7          	jalr	548(ra) # 80000cec <release>
    kfree((char*)pi);
    80004ad0:	8526                	mv	a0,s1
    80004ad2:	ffffc097          	auipc	ra,0xffffc
    80004ad6:	f78080e7          	jalr	-136(ra) # 80000a4a <kfree>
  } else
    release(&pi->lock);
}
    80004ada:	60e2                	ld	ra,24(sp)
    80004adc:	6442                	ld	s0,16(sp)
    80004ade:	64a2                	ld	s1,8(sp)
    80004ae0:	6902                	ld	s2,0(sp)
    80004ae2:	6105                	addi	sp,sp,32
    80004ae4:	8082                	ret
    pi->readopen = 0;
    80004ae6:	2204a023          	sw	zero,544(s1)
    wakeup(&pi->nwrite);
    80004aea:	21c48513          	addi	a0,s1,540
    80004aee:	ffffd097          	auipc	ra,0xffffd
    80004af2:	66a080e7          	jalr	1642(ra) # 80002158 <wakeup>
    80004af6:	b7e9                	j	80004ac0 <pipeclose+0x2c>
    release(&pi->lock);
    80004af8:	8526                	mv	a0,s1
    80004afa:	ffffc097          	auipc	ra,0xffffc
    80004afe:	1f2080e7          	jalr	498(ra) # 80000cec <release>
}
    80004b02:	bfe1                	j	80004ada <pipeclose+0x46>

0000000080004b04 <pipewrite>:

int
pipewrite(struct pipe *pi, uint64 addr, int n)
{
    80004b04:	711d                	addi	sp,sp,-96
    80004b06:	ec86                	sd	ra,88(sp)
    80004b08:	e8a2                	sd	s0,80(sp)
    80004b0a:	e4a6                	sd	s1,72(sp)
    80004b0c:	e0ca                	sd	s2,64(sp)
    80004b0e:	fc4e                	sd	s3,56(sp)
    80004b10:	f852                	sd	s4,48(sp)
    80004b12:	f456                	sd	s5,40(sp)
    80004b14:	1080                	addi	s0,sp,96
    80004b16:	84aa                	mv	s1,a0
    80004b18:	8aae                	mv	s5,a1
    80004b1a:	8a32                	mv	s4,a2
  int i = 0;
  struct proc *pr = myproc();
    80004b1c:	ffffd097          	auipc	ra,0xffffd
    80004b20:	f2e080e7          	jalr	-210(ra) # 80001a4a <myproc>
    80004b24:	89aa                	mv	s3,a0

  acquire(&pi->lock);
    80004b26:	8526                	mv	a0,s1
    80004b28:	ffffc097          	auipc	ra,0xffffc
    80004b2c:	110080e7          	jalr	272(ra) # 80000c38 <acquire>
  while(i < n){
    80004b30:	0d405863          	blez	s4,80004c00 <pipewrite+0xfc>
    80004b34:	f05a                	sd	s6,32(sp)
    80004b36:	ec5e                	sd	s7,24(sp)
    80004b38:	e862                	sd	s8,16(sp)
  int i = 0;
    80004b3a:	4901                	li	s2,0
    if(pi->nwrite == pi->nread + PIPESIZE){ //DOC: pipewrite-full
      wakeup(&pi->nread);
      sleep(&pi->nwrite, &pi->lock);
    } else {
      char ch;
      if(copyin(pr->pagetable, &ch, addr + i, 1) == -1)
    80004b3c:	5b7d                	li	s6,-1
      wakeup(&pi->nread);
    80004b3e:	21848c13          	addi	s8,s1,536
      sleep(&pi->nwrite, &pi->lock);
    80004b42:	21c48b93          	addi	s7,s1,540
    80004b46:	a089                	j	80004b88 <pipewrite+0x84>
      release(&pi->lock);
    80004b48:	8526                	mv	a0,s1
    80004b4a:	ffffc097          	auipc	ra,0xffffc
    80004b4e:	1a2080e7          	jalr	418(ra) # 80000cec <release>
      return -1;
    80004b52:	597d                	li	s2,-1
    80004b54:	7b02                	ld	s6,32(sp)
    80004b56:	6be2                	ld	s7,24(sp)
    80004b58:	6c42                	ld	s8,16(sp)
  }
  wakeup(&pi->nread);
  release(&pi->lock);

  return i;
}
    80004b5a:	854a                	mv	a0,s2
    80004b5c:	60e6                	ld	ra,88(sp)
    80004b5e:	6446                	ld	s0,80(sp)
    80004b60:	64a6                	ld	s1,72(sp)
    80004b62:	6906                	ld	s2,64(sp)
    80004b64:	79e2                	ld	s3,56(sp)
    80004b66:	7a42                	ld	s4,48(sp)
    80004b68:	7aa2                	ld	s5,40(sp)
    80004b6a:	6125                	addi	sp,sp,96
    80004b6c:	8082                	ret
      wakeup(&pi->nread);
    80004b6e:	8562                	mv	a0,s8
    80004b70:	ffffd097          	auipc	ra,0xffffd
    80004b74:	5e8080e7          	jalr	1512(ra) # 80002158 <wakeup>
      sleep(&pi->nwrite, &pi->lock);
    80004b78:	85a6                	mv	a1,s1
    80004b7a:	855e                	mv	a0,s7
    80004b7c:	ffffd097          	auipc	ra,0xffffd
    80004b80:	578080e7          	jalr	1400(ra) # 800020f4 <sleep>
  while(i < n){
    80004b84:	05495f63          	bge	s2,s4,80004be2 <pipewrite+0xde>
    if(pi->readopen == 0 || killed(pr)){
    80004b88:	2204a783          	lw	a5,544(s1)
    80004b8c:	dfd5                	beqz	a5,80004b48 <pipewrite+0x44>
    80004b8e:	854e                	mv	a0,s3
    80004b90:	ffffe097          	auipc	ra,0xffffe
    80004b94:	80c080e7          	jalr	-2036(ra) # 8000239c <killed>
    80004b98:	f945                	bnez	a0,80004b48 <pipewrite+0x44>
    if(pi->nwrite == pi->nread + PIPESIZE){ //DOC: pipewrite-full
    80004b9a:	2184a783          	lw	a5,536(s1)
    80004b9e:	21c4a703          	lw	a4,540(s1)
    80004ba2:	2007879b          	addiw	a5,a5,512
    80004ba6:	fcf704e3          	beq	a4,a5,80004b6e <pipewrite+0x6a>
      if(copyin(pr->pagetable, &ch, addr + i, 1) == -1)
    80004baa:	4685                	li	a3,1
    80004bac:	01590633          	add	a2,s2,s5
    80004bb0:	faf40593          	addi	a1,s0,-81
    80004bb4:	0509b503          	ld	a0,80(s3)
    80004bb8:	ffffd097          	auipc	ra,0xffffd
    80004bbc:	bb6080e7          	jalr	-1098(ra) # 8000176e <copyin>
    80004bc0:	05650263          	beq	a0,s6,80004c04 <pipewrite+0x100>
      pi->data[pi->nwrite++ % PIPESIZE] = ch;
    80004bc4:	21c4a783          	lw	a5,540(s1)
    80004bc8:	0017871b          	addiw	a4,a5,1
    80004bcc:	20e4ae23          	sw	a4,540(s1)
    80004bd0:	1ff7f793          	andi	a5,a5,511
    80004bd4:	97a6                	add	a5,a5,s1
    80004bd6:	faf44703          	lbu	a4,-81(s0)
    80004bda:	00e78c23          	sb	a4,24(a5)
      i++;
    80004bde:	2905                	addiw	s2,s2,1
    80004be0:	b755                	j	80004b84 <pipewrite+0x80>
    80004be2:	7b02                	ld	s6,32(sp)
    80004be4:	6be2                	ld	s7,24(sp)
    80004be6:	6c42                	ld	s8,16(sp)
  wakeup(&pi->nread);
    80004be8:	21848513          	addi	a0,s1,536
    80004bec:	ffffd097          	auipc	ra,0xffffd
    80004bf0:	56c080e7          	jalr	1388(ra) # 80002158 <wakeup>
  release(&pi->lock);
    80004bf4:	8526                	mv	a0,s1
    80004bf6:	ffffc097          	auipc	ra,0xffffc
    80004bfa:	0f6080e7          	jalr	246(ra) # 80000cec <release>
  return i;
    80004bfe:	bfb1                	j	80004b5a <pipewrite+0x56>
  int i = 0;
    80004c00:	4901                	li	s2,0
    80004c02:	b7dd                	j	80004be8 <pipewrite+0xe4>
    80004c04:	7b02                	ld	s6,32(sp)
    80004c06:	6be2                	ld	s7,24(sp)
    80004c08:	6c42                	ld	s8,16(sp)
    80004c0a:	bff9                	j	80004be8 <pipewrite+0xe4>

0000000080004c0c <piperead>:

int
piperead(struct pipe *pi, uint64 addr, int n)
{
    80004c0c:	715d                	addi	sp,sp,-80
    80004c0e:	e486                	sd	ra,72(sp)
    80004c10:	e0a2                	sd	s0,64(sp)
    80004c12:	fc26                	sd	s1,56(sp)
    80004c14:	f84a                	sd	s2,48(sp)
    80004c16:	f44e                	sd	s3,40(sp)
    80004c18:	f052                	sd	s4,32(sp)
    80004c1a:	ec56                	sd	s5,24(sp)
    80004c1c:	0880                	addi	s0,sp,80
    80004c1e:	84aa                	mv	s1,a0
    80004c20:	892e                	mv	s2,a1
    80004c22:	8ab2                	mv	s5,a2
  int i;
  struct proc *pr = myproc();
    80004c24:	ffffd097          	auipc	ra,0xffffd
    80004c28:	e26080e7          	jalr	-474(ra) # 80001a4a <myproc>
    80004c2c:	8a2a                	mv	s4,a0
  char ch;

  acquire(&pi->lock);
    80004c2e:	8526                	mv	a0,s1
    80004c30:	ffffc097          	auipc	ra,0xffffc
    80004c34:	008080e7          	jalr	8(ra) # 80000c38 <acquire>
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    80004c38:	2184a703          	lw	a4,536(s1)
    80004c3c:	21c4a783          	lw	a5,540(s1)
    if(killed(pr)){
      release(&pi->lock);
      return -1;
    }
    sleep(&pi->nread, &pi->lock); //DOC: piperead-sleep
    80004c40:	21848993          	addi	s3,s1,536
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    80004c44:	02f71963          	bne	a4,a5,80004c76 <piperead+0x6a>
    80004c48:	2244a783          	lw	a5,548(s1)
    80004c4c:	cf95                	beqz	a5,80004c88 <piperead+0x7c>
    if(killed(pr)){
    80004c4e:	8552                	mv	a0,s4
    80004c50:	ffffd097          	auipc	ra,0xffffd
    80004c54:	74c080e7          	jalr	1868(ra) # 8000239c <killed>
    80004c58:	e10d                	bnez	a0,80004c7a <piperead+0x6e>
    sleep(&pi->nread, &pi->lock); //DOC: piperead-sleep
    80004c5a:	85a6                	mv	a1,s1
    80004c5c:	854e                	mv	a0,s3
    80004c5e:	ffffd097          	auipc	ra,0xffffd
    80004c62:	496080e7          	jalr	1174(ra) # 800020f4 <sleep>
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    80004c66:	2184a703          	lw	a4,536(s1)
    80004c6a:	21c4a783          	lw	a5,540(s1)
    80004c6e:	fcf70de3          	beq	a4,a5,80004c48 <piperead+0x3c>
    80004c72:	e85a                	sd	s6,16(sp)
    80004c74:	a819                	j	80004c8a <piperead+0x7e>
    80004c76:	e85a                	sd	s6,16(sp)
    80004c78:	a809                	j	80004c8a <piperead+0x7e>
      release(&pi->lock);
    80004c7a:	8526                	mv	a0,s1
    80004c7c:	ffffc097          	auipc	ra,0xffffc
    80004c80:	070080e7          	jalr	112(ra) # 80000cec <release>
      return -1;
    80004c84:	59fd                	li	s3,-1
    80004c86:	a0a5                	j	80004cee <piperead+0xe2>
    80004c88:	e85a                	sd	s6,16(sp)
  }
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    80004c8a:	4981                	li	s3,0
    if(pi->nread == pi->nwrite)
      break;
    ch = pi->data[pi->nread++ % PIPESIZE];
    if(copyout(pr->pagetable, addr + i, &ch, 1) == -1)
    80004c8c:	5b7d                	li	s6,-1
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    80004c8e:	05505463          	blez	s5,80004cd6 <piperead+0xca>
    if(pi->nread == pi->nwrite)
    80004c92:	2184a783          	lw	a5,536(s1)
    80004c96:	21c4a703          	lw	a4,540(s1)
    80004c9a:	02f70e63          	beq	a4,a5,80004cd6 <piperead+0xca>
    ch = pi->data[pi->nread++ % PIPESIZE];
    80004c9e:	0017871b          	addiw	a4,a5,1
    80004ca2:	20e4ac23          	sw	a4,536(s1)
    80004ca6:	1ff7f793          	andi	a5,a5,511
    80004caa:	97a6                	add	a5,a5,s1
    80004cac:	0187c783          	lbu	a5,24(a5)
    80004cb0:	faf40fa3          	sb	a5,-65(s0)
    if(copyout(pr->pagetable, addr + i, &ch, 1) == -1)
    80004cb4:	4685                	li	a3,1
    80004cb6:	fbf40613          	addi	a2,s0,-65
    80004cba:	85ca                	mv	a1,s2
    80004cbc:	050a3503          	ld	a0,80(s4)
    80004cc0:	ffffd097          	auipc	ra,0xffffd
    80004cc4:	a22080e7          	jalr	-1502(ra) # 800016e2 <copyout>
    80004cc8:	01650763          	beq	a0,s6,80004cd6 <piperead+0xca>
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    80004ccc:	2985                	addiw	s3,s3,1
    80004cce:	0905                	addi	s2,s2,1
    80004cd0:	fd3a91e3          	bne	s5,s3,80004c92 <piperead+0x86>
    80004cd4:	89d6                	mv	s3,s5
      break;
  }
  wakeup(&pi->nwrite);  //DOC: piperead-wakeup
    80004cd6:	21c48513          	addi	a0,s1,540
    80004cda:	ffffd097          	auipc	ra,0xffffd
    80004cde:	47e080e7          	jalr	1150(ra) # 80002158 <wakeup>
  release(&pi->lock);
    80004ce2:	8526                	mv	a0,s1
    80004ce4:	ffffc097          	auipc	ra,0xffffc
    80004ce8:	008080e7          	jalr	8(ra) # 80000cec <release>
    80004cec:	6b42                	ld	s6,16(sp)
  return i;
}
    80004cee:	854e                	mv	a0,s3
    80004cf0:	60a6                	ld	ra,72(sp)
    80004cf2:	6406                	ld	s0,64(sp)
    80004cf4:	74e2                	ld	s1,56(sp)
    80004cf6:	7942                	ld	s2,48(sp)
    80004cf8:	79a2                	ld	s3,40(sp)
    80004cfa:	7a02                	ld	s4,32(sp)
    80004cfc:	6ae2                	ld	s5,24(sp)
    80004cfe:	6161                	addi	sp,sp,80
    80004d00:	8082                	ret

0000000080004d02 <flags2perm>:
#include "elf.h"

static int loadseg(pde_t *, uint64, struct inode *, uint, uint);

int flags2perm(int flags)
{
    80004d02:	1141                	addi	sp,sp,-16
    80004d04:	e422                	sd	s0,8(sp)
    80004d06:	0800                	addi	s0,sp,16
    80004d08:	87aa                	mv	a5,a0
    int perm = 0;
    if(flags & 0x1)
    80004d0a:	8905                	andi	a0,a0,1
    80004d0c:	050e                	slli	a0,a0,0x3
      perm = PTE_X;
    if(flags & 0x2)
    80004d0e:	8b89                	andi	a5,a5,2
    80004d10:	c399                	beqz	a5,80004d16 <flags2perm+0x14>
      perm |= PTE_W;
    80004d12:	00456513          	ori	a0,a0,4
    return perm;
}
    80004d16:	6422                	ld	s0,8(sp)
    80004d18:	0141                	addi	sp,sp,16
    80004d1a:	8082                	ret

0000000080004d1c <exec>:

int
exec(char *path, char **argv)
{
    80004d1c:	df010113          	addi	sp,sp,-528
    80004d20:	20113423          	sd	ra,520(sp)
    80004d24:	20813023          	sd	s0,512(sp)
    80004d28:	ffa6                	sd	s1,504(sp)
    80004d2a:	fbca                	sd	s2,496(sp)
    80004d2c:	0c00                	addi	s0,sp,528
    80004d2e:	892a                	mv	s2,a0
    80004d30:	dea43c23          	sd	a0,-520(s0)
    80004d34:	e0b43023          	sd	a1,-512(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
  struct elfhdr elf;
  struct inode *ip;
  struct proghdr ph;
  pagetable_t pagetable = 0, oldpagetable;
  struct proc *p = myproc();
    80004d38:	ffffd097          	auipc	ra,0xffffd
    80004d3c:	d12080e7          	jalr	-750(ra) # 80001a4a <myproc>
    80004d40:	84aa                	mv	s1,a0

  begin_op();
    80004d42:	fffff097          	auipc	ra,0xfffff
    80004d46:	43a080e7          	jalr	1082(ra) # 8000417c <begin_op>

  if((ip = namei(path)) == 0){
    80004d4a:	854a                	mv	a0,s2
    80004d4c:	fffff097          	auipc	ra,0xfffff
    80004d50:	230080e7          	jalr	560(ra) # 80003f7c <namei>
    80004d54:	c135                	beqz	a0,80004db8 <exec+0x9c>
    80004d56:	f3d2                	sd	s4,480(sp)
    80004d58:	8a2a                	mv	s4,a0
    end_op();
    return -1;
  }
  ilock(ip);
    80004d5a:	fffff097          	auipc	ra,0xfffff
    80004d5e:	a54080e7          	jalr	-1452(ra) # 800037ae <ilock>

  // Check ELF header
  if(readi(ip, 0, (uint64)&elf, 0, sizeof(elf)) != sizeof(elf))
    80004d62:	04000713          	li	a4,64
    80004d66:	4681                	li	a3,0
    80004d68:	e5040613          	addi	a2,s0,-432
    80004d6c:	4581                	li	a1,0
    80004d6e:	8552                	mv	a0,s4
    80004d70:	fffff097          	auipc	ra,0xfffff
    80004d74:	cf6080e7          	jalr	-778(ra) # 80003a66 <readi>
    80004d78:	04000793          	li	a5,64
    80004d7c:	00f51a63          	bne	a0,a5,80004d90 <exec+0x74>
    goto bad;

  if(elf.magic != ELF_MAGIC)
    80004d80:	e5042703          	lw	a4,-432(s0)
    80004d84:	464c47b7          	lui	a5,0x464c4
    80004d88:	57f78793          	addi	a5,a5,1407 # 464c457f <_entry-0x39b3ba81>
    80004d8c:	02f70c63          	beq	a4,a5,80004dc4 <exec+0xa8>

 bad:
  if(pagetable)
    proc_freepagetable(pagetable, sz);
  if(ip){
    iunlockput(ip);
    80004d90:	8552                	mv	a0,s4
    80004d92:	fffff097          	auipc	ra,0xfffff
    80004d96:	c82080e7          	jalr	-894(ra) # 80003a14 <iunlockput>
    end_op();
    80004d9a:	fffff097          	auipc	ra,0xfffff
    80004d9e:	45c080e7          	jalr	1116(ra) # 800041f6 <end_op>
  }
  return -1;
    80004da2:	557d                	li	a0,-1
    80004da4:	7a1e                	ld	s4,480(sp)
}
    80004da6:	20813083          	ld	ra,520(sp)
    80004daa:	20013403          	ld	s0,512(sp)
    80004dae:	74fe                	ld	s1,504(sp)
    80004db0:	795e                	ld	s2,496(sp)
    80004db2:	21010113          	addi	sp,sp,528
    80004db6:	8082                	ret
    end_op();
    80004db8:	fffff097          	auipc	ra,0xfffff
    80004dbc:	43e080e7          	jalr	1086(ra) # 800041f6 <end_op>
    return -1;
    80004dc0:	557d                	li	a0,-1
    80004dc2:	b7d5                	j	80004da6 <exec+0x8a>
    80004dc4:	ebda                	sd	s6,464(sp)
  if((pagetable = proc_pagetable(p)) == 0)
    80004dc6:	8526                	mv	a0,s1
    80004dc8:	ffffd097          	auipc	ra,0xffffd
    80004dcc:	d46080e7          	jalr	-698(ra) # 80001b0e <proc_pagetable>
    80004dd0:	8b2a                	mv	s6,a0
    80004dd2:	30050f63          	beqz	a0,800050f0 <exec+0x3d4>
    80004dd6:	f7ce                	sd	s3,488(sp)
    80004dd8:	efd6                	sd	s5,472(sp)
    80004dda:	e7de                	sd	s7,456(sp)
    80004ddc:	e3e2                	sd	s8,448(sp)
    80004dde:	ff66                	sd	s9,440(sp)
    80004de0:	fb6a                	sd	s10,432(sp)
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    80004de2:	e7042d03          	lw	s10,-400(s0)
    80004de6:	e8845783          	lhu	a5,-376(s0)
    80004dea:	14078d63          	beqz	a5,80004f44 <exec+0x228>
    80004dee:	f76e                	sd	s11,424(sp)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    80004df0:	4901                	li	s2,0
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    80004df2:	4d81                	li	s11,0
    if(ph.vaddr % PGSIZE != 0)
    80004df4:	6c85                	lui	s9,0x1
    80004df6:	fffc8793          	addi	a5,s9,-1 # fff <_entry-0x7ffff001>
    80004dfa:	def43823          	sd	a5,-528(s0)

  for(i = 0; i < sz; i += PGSIZE){
    pa = walkaddr(pagetable, va + i);
    if(pa == 0)
      panic("loadseg: address should exist");
    if(sz - i < PGSIZE)
    80004dfe:	6a85                	lui	s5,0x1
    80004e00:	a0b5                	j	80004e6c <exec+0x150>
      panic("loadseg: address should exist");
    80004e02:	00003517          	auipc	a0,0x3
    80004e06:	7b650513          	addi	a0,a0,1974 # 800085b8 <etext+0x5b8>
    80004e0a:	ffffb097          	auipc	ra,0xffffb
    80004e0e:	756080e7          	jalr	1878(ra) # 80000560 <panic>
    if(sz - i < PGSIZE)
    80004e12:	2481                	sext.w	s1,s1
      n = sz - i;
    else
      n = PGSIZE;
    if(readi(ip, 0, (uint64)pa, offset+i, n) != n)
    80004e14:	8726                	mv	a4,s1
    80004e16:	012c06bb          	addw	a3,s8,s2
    80004e1a:	4581                	li	a1,0
    80004e1c:	8552                	mv	a0,s4
    80004e1e:	fffff097          	auipc	ra,0xfffff
    80004e22:	c48080e7          	jalr	-952(ra) # 80003a66 <readi>
    80004e26:	2501                	sext.w	a0,a0
    80004e28:	28a49863          	bne	s1,a0,800050b8 <exec+0x39c>
  for(i = 0; i < sz; i += PGSIZE){
    80004e2c:	012a893b          	addw	s2,s5,s2
    80004e30:	03397563          	bgeu	s2,s3,80004e5a <exec+0x13e>
    pa = walkaddr(pagetable, va + i);
    80004e34:	02091593          	slli	a1,s2,0x20
    80004e38:	9181                	srli	a1,a1,0x20
    80004e3a:	95de                	add	a1,a1,s7
    80004e3c:	855a                	mv	a0,s6
    80004e3e:	ffffc097          	auipc	ra,0xffffc
    80004e42:	278080e7          	jalr	632(ra) # 800010b6 <walkaddr>
    80004e46:	862a                	mv	a2,a0
    if(pa == 0)
    80004e48:	dd4d                	beqz	a0,80004e02 <exec+0xe6>
    if(sz - i < PGSIZE)
    80004e4a:	412984bb          	subw	s1,s3,s2
    80004e4e:	0004879b          	sext.w	a5,s1
    80004e52:	fcfcf0e3          	bgeu	s9,a5,80004e12 <exec+0xf6>
    80004e56:	84d6                	mv	s1,s5
    80004e58:	bf6d                	j	80004e12 <exec+0xf6>
    sz = sz1;
    80004e5a:	e0843903          	ld	s2,-504(s0)
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    80004e5e:	2d85                	addiw	s11,s11,1
    80004e60:	038d0d1b          	addiw	s10,s10,56
    80004e64:	e8845783          	lhu	a5,-376(s0)
    80004e68:	08fdd663          	bge	s11,a5,80004ef4 <exec+0x1d8>
    if(readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
    80004e6c:	2d01                	sext.w	s10,s10
    80004e6e:	03800713          	li	a4,56
    80004e72:	86ea                	mv	a3,s10
    80004e74:	e1840613          	addi	a2,s0,-488
    80004e78:	4581                	li	a1,0
    80004e7a:	8552                	mv	a0,s4
    80004e7c:	fffff097          	auipc	ra,0xfffff
    80004e80:	bea080e7          	jalr	-1046(ra) # 80003a66 <readi>
    80004e84:	03800793          	li	a5,56
    80004e88:	20f51063          	bne	a0,a5,80005088 <exec+0x36c>
    if(ph.type != ELF_PROG_LOAD)
    80004e8c:	e1842783          	lw	a5,-488(s0)
    80004e90:	4705                	li	a4,1
    80004e92:	fce796e3          	bne	a5,a4,80004e5e <exec+0x142>
    if(ph.memsz < ph.filesz)
    80004e96:	e4043483          	ld	s1,-448(s0)
    80004e9a:	e3843783          	ld	a5,-456(s0)
    80004e9e:	1ef4e963          	bltu	s1,a5,80005090 <exec+0x374>
    if(ph.vaddr + ph.memsz < ph.vaddr)
    80004ea2:	e2843783          	ld	a5,-472(s0)
    80004ea6:	94be                	add	s1,s1,a5
    80004ea8:	1ef4e863          	bltu	s1,a5,80005098 <exec+0x37c>
    if(ph.vaddr % PGSIZE != 0)
    80004eac:	df043703          	ld	a4,-528(s0)
    80004eb0:	8ff9                	and	a5,a5,a4
    80004eb2:	1e079763          	bnez	a5,800050a0 <exec+0x384>
    if((sz1 = uvmalloc(pagetable, sz, ph.vaddr + ph.memsz, flags2perm(ph.flags))) == 0)
    80004eb6:	e1c42503          	lw	a0,-484(s0)
    80004eba:	00000097          	auipc	ra,0x0
    80004ebe:	e48080e7          	jalr	-440(ra) # 80004d02 <flags2perm>
    80004ec2:	86aa                	mv	a3,a0
    80004ec4:	8626                	mv	a2,s1
    80004ec6:	85ca                	mv	a1,s2
    80004ec8:	855a                	mv	a0,s6
    80004eca:	ffffc097          	auipc	ra,0xffffc
    80004ece:	5b0080e7          	jalr	1456(ra) # 8000147a <uvmalloc>
    80004ed2:	e0a43423          	sd	a0,-504(s0)
    80004ed6:	1c050963          	beqz	a0,800050a8 <exec+0x38c>
    if(loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
    80004eda:	e2843b83          	ld	s7,-472(s0)
    80004ede:	e2042c03          	lw	s8,-480(s0)
    80004ee2:	e3842983          	lw	s3,-456(s0)
  for(i = 0; i < sz; i += PGSIZE){
    80004ee6:	00098463          	beqz	s3,80004eee <exec+0x1d2>
    80004eea:	4901                	li	s2,0
    80004eec:	b7a1                	j	80004e34 <exec+0x118>
    sz = sz1;
    80004eee:	e0843903          	ld	s2,-504(s0)
    80004ef2:	b7b5                	j	80004e5e <exec+0x142>
    80004ef4:	7dba                	ld	s11,424(sp)
  iunlockput(ip);
    80004ef6:	8552                	mv	a0,s4
    80004ef8:	fffff097          	auipc	ra,0xfffff
    80004efc:	b1c080e7          	jalr	-1252(ra) # 80003a14 <iunlockput>
  end_op();
    80004f00:	fffff097          	auipc	ra,0xfffff
    80004f04:	2f6080e7          	jalr	758(ra) # 800041f6 <end_op>
  p = myproc();
    80004f08:	ffffd097          	auipc	ra,0xffffd
    80004f0c:	b42080e7          	jalr	-1214(ra) # 80001a4a <myproc>
    80004f10:	8aaa                	mv	s5,a0
  uint64 oldsz = p->sz;
    80004f12:	04853c83          	ld	s9,72(a0)
  sz = PGROUNDUP(sz);
    80004f16:	6985                	lui	s3,0x1
    80004f18:	19fd                	addi	s3,s3,-1 # fff <_entry-0x7ffff001>
    80004f1a:	99ca                	add	s3,s3,s2
    80004f1c:	77fd                	lui	a5,0xfffff
    80004f1e:	00f9f9b3          	and	s3,s3,a5
  if((sz1 = uvmalloc(pagetable, sz, sz + 2*PGSIZE, PTE_W)) == 0)
    80004f22:	4691                	li	a3,4
    80004f24:	6609                	lui	a2,0x2
    80004f26:	964e                	add	a2,a2,s3
    80004f28:	85ce                	mv	a1,s3
    80004f2a:	855a                	mv	a0,s6
    80004f2c:	ffffc097          	auipc	ra,0xffffc
    80004f30:	54e080e7          	jalr	1358(ra) # 8000147a <uvmalloc>
    80004f34:	892a                	mv	s2,a0
    80004f36:	e0a43423          	sd	a0,-504(s0)
    80004f3a:	e519                	bnez	a0,80004f48 <exec+0x22c>
  if(pagetable)
    80004f3c:	e1343423          	sd	s3,-504(s0)
    80004f40:	4a01                	li	s4,0
    80004f42:	aaa5                	j	800050ba <exec+0x39e>
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    80004f44:	4901                	li	s2,0
    80004f46:	bf45                	j	80004ef6 <exec+0x1da>
  uvmclear(pagetable, sz-2*PGSIZE);
    80004f48:	75f9                	lui	a1,0xffffe
    80004f4a:	95aa                	add	a1,a1,a0
    80004f4c:	855a                	mv	a0,s6
    80004f4e:	ffffc097          	auipc	ra,0xffffc
    80004f52:	762080e7          	jalr	1890(ra) # 800016b0 <uvmclear>
  stackbase = sp - PGSIZE;
    80004f56:	7bfd                	lui	s7,0xfffff
    80004f58:	9bca                	add	s7,s7,s2
  for(argc = 0; argv[argc]; argc++) {
    80004f5a:	e0043783          	ld	a5,-512(s0)
    80004f5e:	6388                	ld	a0,0(a5)
    80004f60:	c52d                	beqz	a0,80004fca <exec+0x2ae>
    80004f62:	e9040993          	addi	s3,s0,-368
    80004f66:	f9040c13          	addi	s8,s0,-112
    80004f6a:	4481                	li	s1,0
    sp -= strlen(argv[argc]) + 1;
    80004f6c:	ffffc097          	auipc	ra,0xffffc
    80004f70:	f3c080e7          	jalr	-196(ra) # 80000ea8 <strlen>
    80004f74:	0015079b          	addiw	a5,a0,1
    80004f78:	40f907b3          	sub	a5,s2,a5
    sp -= sp % 16; // riscv sp must be 16-byte aligned
    80004f7c:	ff07f913          	andi	s2,a5,-16
    if(sp < stackbase)
    80004f80:	13796863          	bltu	s2,s7,800050b0 <exec+0x394>
    if(copyout(pagetable, sp, argv[argc], strlen(argv[argc]) + 1) < 0)
    80004f84:	e0043d03          	ld	s10,-512(s0)
    80004f88:	000d3a03          	ld	s4,0(s10)
    80004f8c:	8552                	mv	a0,s4
    80004f8e:	ffffc097          	auipc	ra,0xffffc
    80004f92:	f1a080e7          	jalr	-230(ra) # 80000ea8 <strlen>
    80004f96:	0015069b          	addiw	a3,a0,1
    80004f9a:	8652                	mv	a2,s4
    80004f9c:	85ca                	mv	a1,s2
    80004f9e:	855a                	mv	a0,s6
    80004fa0:	ffffc097          	auipc	ra,0xffffc
    80004fa4:	742080e7          	jalr	1858(ra) # 800016e2 <copyout>
    80004fa8:	10054663          	bltz	a0,800050b4 <exec+0x398>
    ustack[argc] = sp;
    80004fac:	0129b023          	sd	s2,0(s3)
  for(argc = 0; argv[argc]; argc++) {
    80004fb0:	0485                	addi	s1,s1,1
    80004fb2:	008d0793          	addi	a5,s10,8
    80004fb6:	e0f43023          	sd	a5,-512(s0)
    80004fba:	008d3503          	ld	a0,8(s10)
    80004fbe:	c909                	beqz	a0,80004fd0 <exec+0x2b4>
    if(argc >= MAXARG)
    80004fc0:	09a1                	addi	s3,s3,8
    80004fc2:	fb8995e3          	bne	s3,s8,80004f6c <exec+0x250>
  ip = 0;
    80004fc6:	4a01                	li	s4,0
    80004fc8:	a8cd                	j	800050ba <exec+0x39e>
  sp = sz;
    80004fca:	e0843903          	ld	s2,-504(s0)
  for(argc = 0; argv[argc]; argc++) {
    80004fce:	4481                	li	s1,0
  ustack[argc] = 0;
    80004fd0:	00349793          	slli	a5,s1,0x3
    80004fd4:	f9078793          	addi	a5,a5,-112 # ffffffffffffef90 <end+0xffffffff7ffdc9c0>
    80004fd8:	97a2                	add	a5,a5,s0
    80004fda:	f007b023          	sd	zero,-256(a5)
  sp -= (argc+1) * sizeof(uint64);
    80004fde:	00148693          	addi	a3,s1,1
    80004fe2:	068e                	slli	a3,a3,0x3
    80004fe4:	40d90933          	sub	s2,s2,a3
  sp -= sp % 16;
    80004fe8:	ff097913          	andi	s2,s2,-16
  sz = sz1;
    80004fec:	e0843983          	ld	s3,-504(s0)
  if(sp < stackbase)
    80004ff0:	f57966e3          	bltu	s2,s7,80004f3c <exec+0x220>
  if(copyout(pagetable, sp, (char *)ustack, (argc+1)*sizeof(uint64)) < 0)
    80004ff4:	e9040613          	addi	a2,s0,-368
    80004ff8:	85ca                	mv	a1,s2
    80004ffa:	855a                	mv	a0,s6
    80004ffc:	ffffc097          	auipc	ra,0xffffc
    80005000:	6e6080e7          	jalr	1766(ra) # 800016e2 <copyout>
    80005004:	0e054863          	bltz	a0,800050f4 <exec+0x3d8>
  p->trapframe->a1 = sp;
    80005008:	058ab783          	ld	a5,88(s5) # 1058 <_entry-0x7fffefa8>
    8000500c:	0727bc23          	sd	s2,120(a5)
  for(last=s=path; *s; s++)
    80005010:	df843783          	ld	a5,-520(s0)
    80005014:	0007c703          	lbu	a4,0(a5)
    80005018:	cf11                	beqz	a4,80005034 <exec+0x318>
    8000501a:	0785                	addi	a5,a5,1
    if(*s == '/')
    8000501c:	02f00693          	li	a3,47
    80005020:	a039                	j	8000502e <exec+0x312>
      last = s+1;
    80005022:	def43c23          	sd	a5,-520(s0)
  for(last=s=path; *s; s++)
    80005026:	0785                	addi	a5,a5,1
    80005028:	fff7c703          	lbu	a4,-1(a5)
    8000502c:	c701                	beqz	a4,80005034 <exec+0x318>
    if(*s == '/')
    8000502e:	fed71ce3          	bne	a4,a3,80005026 <exec+0x30a>
    80005032:	bfc5                	j	80005022 <exec+0x306>
  safestrcpy(p->name, last, sizeof(p->name));
    80005034:	4641                	li	a2,16
    80005036:	df843583          	ld	a1,-520(s0)
    8000503a:	158a8513          	addi	a0,s5,344
    8000503e:	ffffc097          	auipc	ra,0xffffc
    80005042:	e38080e7          	jalr	-456(ra) # 80000e76 <safestrcpy>
  oldpagetable = p->pagetable;
    80005046:	050ab503          	ld	a0,80(s5)
  p->pagetable = pagetable;
    8000504a:	056ab823          	sd	s6,80(s5)
  p->sz = sz;
    8000504e:	e0843783          	ld	a5,-504(s0)
    80005052:	04fab423          	sd	a5,72(s5)
  p->trapframe->epc = elf.entry;  // initial program counter = main
    80005056:	058ab783          	ld	a5,88(s5)
    8000505a:	e6843703          	ld	a4,-408(s0)
    8000505e:	ef98                	sd	a4,24(a5)
  p->trapframe->sp = sp; // initial stack pointer
    80005060:	058ab783          	ld	a5,88(s5)
    80005064:	0327b823          	sd	s2,48(a5)
  proc_freepagetable(oldpagetable, oldsz);
    80005068:	85e6                	mv	a1,s9
    8000506a:	ffffd097          	auipc	ra,0xffffd
    8000506e:	b40080e7          	jalr	-1216(ra) # 80001baa <proc_freepagetable>
  return argc; // this ends up in a0, the first argument to main(argc, argv)
    80005072:	0004851b          	sext.w	a0,s1
    80005076:	79be                	ld	s3,488(sp)
    80005078:	7a1e                	ld	s4,480(sp)
    8000507a:	6afe                	ld	s5,472(sp)
    8000507c:	6b5e                	ld	s6,464(sp)
    8000507e:	6bbe                	ld	s7,456(sp)
    80005080:	6c1e                	ld	s8,448(sp)
    80005082:	7cfa                	ld	s9,440(sp)
    80005084:	7d5a                	ld	s10,432(sp)
    80005086:	b305                	j	80004da6 <exec+0x8a>
    80005088:	e1243423          	sd	s2,-504(s0)
    8000508c:	7dba                	ld	s11,424(sp)
    8000508e:	a035                	j	800050ba <exec+0x39e>
    80005090:	e1243423          	sd	s2,-504(s0)
    80005094:	7dba                	ld	s11,424(sp)
    80005096:	a015                	j	800050ba <exec+0x39e>
    80005098:	e1243423          	sd	s2,-504(s0)
    8000509c:	7dba                	ld	s11,424(sp)
    8000509e:	a831                	j	800050ba <exec+0x39e>
    800050a0:	e1243423          	sd	s2,-504(s0)
    800050a4:	7dba                	ld	s11,424(sp)
    800050a6:	a811                	j	800050ba <exec+0x39e>
    800050a8:	e1243423          	sd	s2,-504(s0)
    800050ac:	7dba                	ld	s11,424(sp)
    800050ae:	a031                	j	800050ba <exec+0x39e>
  ip = 0;
    800050b0:	4a01                	li	s4,0
    800050b2:	a021                	j	800050ba <exec+0x39e>
    800050b4:	4a01                	li	s4,0
  if(pagetable)
    800050b6:	a011                	j	800050ba <exec+0x39e>
    800050b8:	7dba                	ld	s11,424(sp)
    proc_freepagetable(pagetable, sz);
    800050ba:	e0843583          	ld	a1,-504(s0)
    800050be:	855a                	mv	a0,s6
    800050c0:	ffffd097          	auipc	ra,0xffffd
    800050c4:	aea080e7          	jalr	-1302(ra) # 80001baa <proc_freepagetable>
  return -1;
    800050c8:	557d                	li	a0,-1
  if(ip){
    800050ca:	000a1b63          	bnez	s4,800050e0 <exec+0x3c4>
    800050ce:	79be                	ld	s3,488(sp)
    800050d0:	7a1e                	ld	s4,480(sp)
    800050d2:	6afe                	ld	s5,472(sp)
    800050d4:	6b5e                	ld	s6,464(sp)
    800050d6:	6bbe                	ld	s7,456(sp)
    800050d8:	6c1e                	ld	s8,448(sp)
    800050da:	7cfa                	ld	s9,440(sp)
    800050dc:	7d5a                	ld	s10,432(sp)
    800050de:	b1e1                	j	80004da6 <exec+0x8a>
    800050e0:	79be                	ld	s3,488(sp)
    800050e2:	6afe                	ld	s5,472(sp)
    800050e4:	6b5e                	ld	s6,464(sp)
    800050e6:	6bbe                	ld	s7,456(sp)
    800050e8:	6c1e                	ld	s8,448(sp)
    800050ea:	7cfa                	ld	s9,440(sp)
    800050ec:	7d5a                	ld	s10,432(sp)
    800050ee:	b14d                	j	80004d90 <exec+0x74>
    800050f0:	6b5e                	ld	s6,464(sp)
    800050f2:	b979                	j	80004d90 <exec+0x74>
  sz = sz1;
    800050f4:	e0843983          	ld	s3,-504(s0)
    800050f8:	b591                	j	80004f3c <exec+0x220>

00000000800050fa <argfd>:

// Fetch the nth word-sized system call argument as a file descriptor
// and return both the descriptor and the corresponding struct file.
static int
argfd(int n, int *pfd, struct file **pf)
{
    800050fa:	7179                	addi	sp,sp,-48
    800050fc:	f406                	sd	ra,40(sp)
    800050fe:	f022                	sd	s0,32(sp)
    80005100:	ec26                	sd	s1,24(sp)
    80005102:	e84a                	sd	s2,16(sp)
    80005104:	1800                	addi	s0,sp,48
    80005106:	892e                	mv	s2,a1
    80005108:	84b2                	mv	s1,a2
  int fd;
  struct file *f;

  argint(n, &fd);
    8000510a:	fdc40593          	addi	a1,s0,-36
    8000510e:	ffffe097          	auipc	ra,0xffffe
    80005112:	a5c080e7          	jalr	-1444(ra) # 80002b6a <argint>
  if(fd < 0 || fd >= NOFILE || (f=myproc()->ofile[fd]) == 0)
    80005116:	fdc42703          	lw	a4,-36(s0)
    8000511a:	47bd                	li	a5,15
    8000511c:	02e7eb63          	bltu	a5,a4,80005152 <argfd+0x58>
    80005120:	ffffd097          	auipc	ra,0xffffd
    80005124:	92a080e7          	jalr	-1750(ra) # 80001a4a <myproc>
    80005128:	fdc42703          	lw	a4,-36(s0)
    8000512c:	01a70793          	addi	a5,a4,26
    80005130:	078e                	slli	a5,a5,0x3
    80005132:	953e                	add	a0,a0,a5
    80005134:	611c                	ld	a5,0(a0)
    80005136:	c385                	beqz	a5,80005156 <argfd+0x5c>
    return -1;
  if(pfd)
    80005138:	00090463          	beqz	s2,80005140 <argfd+0x46>
    *pfd = fd;
    8000513c:	00e92023          	sw	a4,0(s2)
  if(pf)
    *pf = f;
  return 0;
    80005140:	4501                	li	a0,0
  if(pf)
    80005142:	c091                	beqz	s1,80005146 <argfd+0x4c>
    *pf = f;
    80005144:	e09c                	sd	a5,0(s1)
}
    80005146:	70a2                	ld	ra,40(sp)
    80005148:	7402                	ld	s0,32(sp)
    8000514a:	64e2                	ld	s1,24(sp)
    8000514c:	6942                	ld	s2,16(sp)
    8000514e:	6145                	addi	sp,sp,48
    80005150:	8082                	ret
    return -1;
    80005152:	557d                	li	a0,-1
    80005154:	bfcd                	j	80005146 <argfd+0x4c>
    80005156:	557d                	li	a0,-1
    80005158:	b7fd                	j	80005146 <argfd+0x4c>

000000008000515a <fdalloc>:

// Allocate a file descriptor for the given file.
// Takes over file reference from caller on success.
static int
fdalloc(struct file *f)
{
    8000515a:	1101                	addi	sp,sp,-32
    8000515c:	ec06                	sd	ra,24(sp)
    8000515e:	e822                	sd	s0,16(sp)
    80005160:	e426                	sd	s1,8(sp)
    80005162:	1000                	addi	s0,sp,32
    80005164:	84aa                	mv	s1,a0
  int fd;
  struct proc *p = myproc();
    80005166:	ffffd097          	auipc	ra,0xffffd
    8000516a:	8e4080e7          	jalr	-1820(ra) # 80001a4a <myproc>
    8000516e:	862a                	mv	a2,a0

  for(fd = 0; fd < NOFILE; fd++){
    80005170:	0d050793          	addi	a5,a0,208
    80005174:	4501                	li	a0,0
    80005176:	46c1                	li	a3,16
    if(p->ofile[fd] == 0){
    80005178:	6398                	ld	a4,0(a5)
    8000517a:	cb19                	beqz	a4,80005190 <fdalloc+0x36>
  for(fd = 0; fd < NOFILE; fd++){
    8000517c:	2505                	addiw	a0,a0,1
    8000517e:	07a1                	addi	a5,a5,8
    80005180:	fed51ce3          	bne	a0,a3,80005178 <fdalloc+0x1e>
      p->ofile[fd] = f;
      return fd;
    }
  }
  return -1;
    80005184:	557d                	li	a0,-1
}
    80005186:	60e2                	ld	ra,24(sp)
    80005188:	6442                	ld	s0,16(sp)
    8000518a:	64a2                	ld	s1,8(sp)
    8000518c:	6105                	addi	sp,sp,32
    8000518e:	8082                	ret
      p->ofile[fd] = f;
    80005190:	01a50793          	addi	a5,a0,26
    80005194:	078e                	slli	a5,a5,0x3
    80005196:	963e                	add	a2,a2,a5
    80005198:	e204                	sd	s1,0(a2)
      return fd;
    8000519a:	b7f5                	j	80005186 <fdalloc+0x2c>

000000008000519c <create>:
  return -1;
}

static struct inode*
create(char *path, short type, short major, short minor)
{
    8000519c:	715d                	addi	sp,sp,-80
    8000519e:	e486                	sd	ra,72(sp)
    800051a0:	e0a2                	sd	s0,64(sp)
    800051a2:	fc26                	sd	s1,56(sp)
    800051a4:	f84a                	sd	s2,48(sp)
    800051a6:	f44e                	sd	s3,40(sp)
    800051a8:	ec56                	sd	s5,24(sp)
    800051aa:	e85a                	sd	s6,16(sp)
    800051ac:	0880                	addi	s0,sp,80
    800051ae:	8b2e                	mv	s6,a1
    800051b0:	89b2                	mv	s3,a2
    800051b2:	8936                	mv	s2,a3
  struct inode *ip, *dp;
  char name[DIRSIZ];

  if((dp = nameiparent(path, name)) == 0)
    800051b4:	fb040593          	addi	a1,s0,-80
    800051b8:	fffff097          	auipc	ra,0xfffff
    800051bc:	de2080e7          	jalr	-542(ra) # 80003f9a <nameiparent>
    800051c0:	84aa                	mv	s1,a0
    800051c2:	14050e63          	beqz	a0,8000531e <create+0x182>
    return 0;

  ilock(dp);
    800051c6:	ffffe097          	auipc	ra,0xffffe
    800051ca:	5e8080e7          	jalr	1512(ra) # 800037ae <ilock>

  if((ip = dirlookup(dp, name, 0)) != 0){
    800051ce:	4601                	li	a2,0
    800051d0:	fb040593          	addi	a1,s0,-80
    800051d4:	8526                	mv	a0,s1
    800051d6:	fffff097          	auipc	ra,0xfffff
    800051da:	ae4080e7          	jalr	-1308(ra) # 80003cba <dirlookup>
    800051de:	8aaa                	mv	s5,a0
    800051e0:	c539                	beqz	a0,8000522e <create+0x92>
    iunlockput(dp);
    800051e2:	8526                	mv	a0,s1
    800051e4:	fffff097          	auipc	ra,0xfffff
    800051e8:	830080e7          	jalr	-2000(ra) # 80003a14 <iunlockput>
    ilock(ip);
    800051ec:	8556                	mv	a0,s5
    800051ee:	ffffe097          	auipc	ra,0xffffe
    800051f2:	5c0080e7          	jalr	1472(ra) # 800037ae <ilock>
    if(type == T_FILE && (ip->type == T_FILE || ip->type == T_DEVICE))
    800051f6:	4789                	li	a5,2
    800051f8:	02fb1463          	bne	s6,a5,80005220 <create+0x84>
    800051fc:	044ad783          	lhu	a5,68(s5)
    80005200:	37f9                	addiw	a5,a5,-2
    80005202:	17c2                	slli	a5,a5,0x30
    80005204:	93c1                	srli	a5,a5,0x30
    80005206:	4705                	li	a4,1
    80005208:	00f76c63          	bltu	a4,a5,80005220 <create+0x84>
  ip->nlink = 0;
  iupdate(ip);
  iunlockput(ip);
  iunlockput(dp);
  return 0;
}
    8000520c:	8556                	mv	a0,s5
    8000520e:	60a6                	ld	ra,72(sp)
    80005210:	6406                	ld	s0,64(sp)
    80005212:	74e2                	ld	s1,56(sp)
    80005214:	7942                	ld	s2,48(sp)
    80005216:	79a2                	ld	s3,40(sp)
    80005218:	6ae2                	ld	s5,24(sp)
    8000521a:	6b42                	ld	s6,16(sp)
    8000521c:	6161                	addi	sp,sp,80
    8000521e:	8082                	ret
    iunlockput(ip);
    80005220:	8556                	mv	a0,s5
    80005222:	ffffe097          	auipc	ra,0xffffe
    80005226:	7f2080e7          	jalr	2034(ra) # 80003a14 <iunlockput>
    return 0;
    8000522a:	4a81                	li	s5,0
    8000522c:	b7c5                	j	8000520c <create+0x70>
    8000522e:	f052                	sd	s4,32(sp)
  if((ip = ialloc(dp->dev, type)) == 0){
    80005230:	85da                	mv	a1,s6
    80005232:	4088                	lw	a0,0(s1)
    80005234:	ffffe097          	auipc	ra,0xffffe
    80005238:	3d6080e7          	jalr	982(ra) # 8000360a <ialloc>
    8000523c:	8a2a                	mv	s4,a0
    8000523e:	c531                	beqz	a0,8000528a <create+0xee>
  ilock(ip);
    80005240:	ffffe097          	auipc	ra,0xffffe
    80005244:	56e080e7          	jalr	1390(ra) # 800037ae <ilock>
  ip->major = major;
    80005248:	053a1323          	sh	s3,70(s4)
  ip->minor = minor;
    8000524c:	052a1423          	sh	s2,72(s4)
  ip->nlink = 1;
    80005250:	4905                	li	s2,1
    80005252:	052a1523          	sh	s2,74(s4)
  iupdate(ip);
    80005256:	8552                	mv	a0,s4
    80005258:	ffffe097          	auipc	ra,0xffffe
    8000525c:	48a080e7          	jalr	1162(ra) # 800036e2 <iupdate>
  if(type == T_DIR){  // Create . and .. entries.
    80005260:	032b0d63          	beq	s6,s2,8000529a <create+0xfe>
  if(dirlink(dp, name, ip->inum) < 0)
    80005264:	004a2603          	lw	a2,4(s4)
    80005268:	fb040593          	addi	a1,s0,-80
    8000526c:	8526                	mv	a0,s1
    8000526e:	fffff097          	auipc	ra,0xfffff
    80005272:	c5c080e7          	jalr	-932(ra) # 80003eca <dirlink>
    80005276:	08054163          	bltz	a0,800052f8 <create+0x15c>
  iunlockput(dp);
    8000527a:	8526                	mv	a0,s1
    8000527c:	ffffe097          	auipc	ra,0xffffe
    80005280:	798080e7          	jalr	1944(ra) # 80003a14 <iunlockput>
  return ip;
    80005284:	8ad2                	mv	s5,s4
    80005286:	7a02                	ld	s4,32(sp)
    80005288:	b751                	j	8000520c <create+0x70>
    iunlockput(dp);
    8000528a:	8526                	mv	a0,s1
    8000528c:	ffffe097          	auipc	ra,0xffffe
    80005290:	788080e7          	jalr	1928(ra) # 80003a14 <iunlockput>
    return 0;
    80005294:	8ad2                	mv	s5,s4
    80005296:	7a02                	ld	s4,32(sp)
    80005298:	bf95                	j	8000520c <create+0x70>
    if(dirlink(ip, ".", ip->inum) < 0 || dirlink(ip, "..", dp->inum) < 0)
    8000529a:	004a2603          	lw	a2,4(s4)
    8000529e:	00003597          	auipc	a1,0x3
    800052a2:	33a58593          	addi	a1,a1,826 # 800085d8 <etext+0x5d8>
    800052a6:	8552                	mv	a0,s4
    800052a8:	fffff097          	auipc	ra,0xfffff
    800052ac:	c22080e7          	jalr	-990(ra) # 80003eca <dirlink>
    800052b0:	04054463          	bltz	a0,800052f8 <create+0x15c>
    800052b4:	40d0                	lw	a2,4(s1)
    800052b6:	00003597          	auipc	a1,0x3
    800052ba:	32a58593          	addi	a1,a1,810 # 800085e0 <etext+0x5e0>
    800052be:	8552                	mv	a0,s4
    800052c0:	fffff097          	auipc	ra,0xfffff
    800052c4:	c0a080e7          	jalr	-1014(ra) # 80003eca <dirlink>
    800052c8:	02054863          	bltz	a0,800052f8 <create+0x15c>
  if(dirlink(dp, name, ip->inum) < 0)
    800052cc:	004a2603          	lw	a2,4(s4)
    800052d0:	fb040593          	addi	a1,s0,-80
    800052d4:	8526                	mv	a0,s1
    800052d6:	fffff097          	auipc	ra,0xfffff
    800052da:	bf4080e7          	jalr	-1036(ra) # 80003eca <dirlink>
    800052de:	00054d63          	bltz	a0,800052f8 <create+0x15c>
    dp->nlink++;  // for ".."
    800052e2:	04a4d783          	lhu	a5,74(s1)
    800052e6:	2785                	addiw	a5,a5,1
    800052e8:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    800052ec:	8526                	mv	a0,s1
    800052ee:	ffffe097          	auipc	ra,0xffffe
    800052f2:	3f4080e7          	jalr	1012(ra) # 800036e2 <iupdate>
    800052f6:	b751                	j	8000527a <create+0xde>
  ip->nlink = 0;
    800052f8:	040a1523          	sh	zero,74(s4)
  iupdate(ip);
    800052fc:	8552                	mv	a0,s4
    800052fe:	ffffe097          	auipc	ra,0xffffe
    80005302:	3e4080e7          	jalr	996(ra) # 800036e2 <iupdate>
  iunlockput(ip);
    80005306:	8552                	mv	a0,s4
    80005308:	ffffe097          	auipc	ra,0xffffe
    8000530c:	70c080e7          	jalr	1804(ra) # 80003a14 <iunlockput>
  iunlockput(dp);
    80005310:	8526                	mv	a0,s1
    80005312:	ffffe097          	auipc	ra,0xffffe
    80005316:	702080e7          	jalr	1794(ra) # 80003a14 <iunlockput>
  return 0;
    8000531a:	7a02                	ld	s4,32(sp)
    8000531c:	bdc5                	j	8000520c <create+0x70>
    return 0;
    8000531e:	8aaa                	mv	s5,a0
    80005320:	b5f5                	j	8000520c <create+0x70>

0000000080005322 <sys_dup>:
{
    80005322:	7179                	addi	sp,sp,-48
    80005324:	f406                	sd	ra,40(sp)
    80005326:	f022                	sd	s0,32(sp)
    80005328:	1800                	addi	s0,sp,48
  if(argfd(0, 0, &f) < 0)
    8000532a:	fd840613          	addi	a2,s0,-40
    8000532e:	4581                	li	a1,0
    80005330:	4501                	li	a0,0
    80005332:	00000097          	auipc	ra,0x0
    80005336:	dc8080e7          	jalr	-568(ra) # 800050fa <argfd>
    return -1;
    8000533a:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0)
    8000533c:	02054763          	bltz	a0,8000536a <sys_dup+0x48>
    80005340:	ec26                	sd	s1,24(sp)
    80005342:	e84a                	sd	s2,16(sp)
  if((fd=fdalloc(f)) < 0)
    80005344:	fd843903          	ld	s2,-40(s0)
    80005348:	854a                	mv	a0,s2
    8000534a:	00000097          	auipc	ra,0x0
    8000534e:	e10080e7          	jalr	-496(ra) # 8000515a <fdalloc>
    80005352:	84aa                	mv	s1,a0
    return -1;
    80005354:	57fd                	li	a5,-1
  if((fd=fdalloc(f)) < 0)
    80005356:	00054f63          	bltz	a0,80005374 <sys_dup+0x52>
  filedup(f);
    8000535a:	854a                	mv	a0,s2
    8000535c:	fffff097          	auipc	ra,0xfffff
    80005360:	298080e7          	jalr	664(ra) # 800045f4 <filedup>
  return fd;
    80005364:	87a6                	mv	a5,s1
    80005366:	64e2                	ld	s1,24(sp)
    80005368:	6942                	ld	s2,16(sp)
}
    8000536a:	853e                	mv	a0,a5
    8000536c:	70a2                	ld	ra,40(sp)
    8000536e:	7402                	ld	s0,32(sp)
    80005370:	6145                	addi	sp,sp,48
    80005372:	8082                	ret
    80005374:	64e2                	ld	s1,24(sp)
    80005376:	6942                	ld	s2,16(sp)
    80005378:	bfcd                	j	8000536a <sys_dup+0x48>

000000008000537a <sys_read>:
{
    8000537a:	7179                	addi	sp,sp,-48
    8000537c:	f406                	sd	ra,40(sp)
    8000537e:	f022                	sd	s0,32(sp)
    80005380:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    80005382:	fd840593          	addi	a1,s0,-40
    80005386:	4505                	li	a0,1
    80005388:	ffffe097          	auipc	ra,0xffffe
    8000538c:	802080e7          	jalr	-2046(ra) # 80002b8a <argaddr>
  argint(2, &n);
    80005390:	fe440593          	addi	a1,s0,-28
    80005394:	4509                	li	a0,2
    80005396:	ffffd097          	auipc	ra,0xffffd
    8000539a:	7d4080e7          	jalr	2004(ra) # 80002b6a <argint>
  if(argfd(0, 0, &f) < 0)
    8000539e:	fe840613          	addi	a2,s0,-24
    800053a2:	4581                	li	a1,0
    800053a4:	4501                	li	a0,0
    800053a6:	00000097          	auipc	ra,0x0
    800053aa:	d54080e7          	jalr	-684(ra) # 800050fa <argfd>
    800053ae:	87aa                	mv	a5,a0
    return -1;
    800053b0:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    800053b2:	0007cc63          	bltz	a5,800053ca <sys_read+0x50>
  return fileread(f, p, n);
    800053b6:	fe442603          	lw	a2,-28(s0)
    800053ba:	fd843583          	ld	a1,-40(s0)
    800053be:	fe843503          	ld	a0,-24(s0)
    800053c2:	fffff097          	auipc	ra,0xfffff
    800053c6:	3d8080e7          	jalr	984(ra) # 8000479a <fileread>
}
    800053ca:	70a2                	ld	ra,40(sp)
    800053cc:	7402                	ld	s0,32(sp)
    800053ce:	6145                	addi	sp,sp,48
    800053d0:	8082                	ret

00000000800053d2 <sys_write>:
{
    800053d2:	7179                	addi	sp,sp,-48
    800053d4:	f406                	sd	ra,40(sp)
    800053d6:	f022                	sd	s0,32(sp)
    800053d8:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    800053da:	fd840593          	addi	a1,s0,-40
    800053de:	4505                	li	a0,1
    800053e0:	ffffd097          	auipc	ra,0xffffd
    800053e4:	7aa080e7          	jalr	1962(ra) # 80002b8a <argaddr>
  argint(2, &n);
    800053e8:	fe440593          	addi	a1,s0,-28
    800053ec:	4509                	li	a0,2
    800053ee:	ffffd097          	auipc	ra,0xffffd
    800053f2:	77c080e7          	jalr	1916(ra) # 80002b6a <argint>
  if(argfd(0, 0, &f) < 0)
    800053f6:	fe840613          	addi	a2,s0,-24
    800053fa:	4581                	li	a1,0
    800053fc:	4501                	li	a0,0
    800053fe:	00000097          	auipc	ra,0x0
    80005402:	cfc080e7          	jalr	-772(ra) # 800050fa <argfd>
    80005406:	87aa                	mv	a5,a0
    return -1;
    80005408:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    8000540a:	0007cc63          	bltz	a5,80005422 <sys_write+0x50>
  return filewrite(f, p, n);
    8000540e:	fe442603          	lw	a2,-28(s0)
    80005412:	fd843583          	ld	a1,-40(s0)
    80005416:	fe843503          	ld	a0,-24(s0)
    8000541a:	fffff097          	auipc	ra,0xfffff
    8000541e:	452080e7          	jalr	1106(ra) # 8000486c <filewrite>
}
    80005422:	70a2                	ld	ra,40(sp)
    80005424:	7402                	ld	s0,32(sp)
    80005426:	6145                	addi	sp,sp,48
    80005428:	8082                	ret

000000008000542a <sys_close>:
{
    8000542a:	1101                	addi	sp,sp,-32
    8000542c:	ec06                	sd	ra,24(sp)
    8000542e:	e822                	sd	s0,16(sp)
    80005430:	1000                	addi	s0,sp,32
  if(argfd(0, &fd, &f) < 0)
    80005432:	fe040613          	addi	a2,s0,-32
    80005436:	fec40593          	addi	a1,s0,-20
    8000543a:	4501                	li	a0,0
    8000543c:	00000097          	auipc	ra,0x0
    80005440:	cbe080e7          	jalr	-834(ra) # 800050fa <argfd>
    return -1;
    80005444:	57fd                	li	a5,-1
  if(argfd(0, &fd, &f) < 0)
    80005446:	02054463          	bltz	a0,8000546e <sys_close+0x44>
  myproc()->ofile[fd] = 0;
    8000544a:	ffffc097          	auipc	ra,0xffffc
    8000544e:	600080e7          	jalr	1536(ra) # 80001a4a <myproc>
    80005452:	fec42783          	lw	a5,-20(s0)
    80005456:	07e9                	addi	a5,a5,26
    80005458:	078e                	slli	a5,a5,0x3
    8000545a:	953e                	add	a0,a0,a5
    8000545c:	00053023          	sd	zero,0(a0)
  fileclose(f);
    80005460:	fe043503          	ld	a0,-32(s0)
    80005464:	fffff097          	auipc	ra,0xfffff
    80005468:	1e2080e7          	jalr	482(ra) # 80004646 <fileclose>
  return 0;
    8000546c:	4781                	li	a5,0
}
    8000546e:	853e                	mv	a0,a5
    80005470:	60e2                	ld	ra,24(sp)
    80005472:	6442                	ld	s0,16(sp)
    80005474:	6105                	addi	sp,sp,32
    80005476:	8082                	ret

0000000080005478 <sys_fstat>:
{
    80005478:	1101                	addi	sp,sp,-32
    8000547a:	ec06                	sd	ra,24(sp)
    8000547c:	e822                	sd	s0,16(sp)
    8000547e:	1000                	addi	s0,sp,32
  argaddr(1, &st);
    80005480:	fe040593          	addi	a1,s0,-32
    80005484:	4505                	li	a0,1
    80005486:	ffffd097          	auipc	ra,0xffffd
    8000548a:	704080e7          	jalr	1796(ra) # 80002b8a <argaddr>
  if(argfd(0, 0, &f) < 0)
    8000548e:	fe840613          	addi	a2,s0,-24
    80005492:	4581                	li	a1,0
    80005494:	4501                	li	a0,0
    80005496:	00000097          	auipc	ra,0x0
    8000549a:	c64080e7          	jalr	-924(ra) # 800050fa <argfd>
    8000549e:	87aa                	mv	a5,a0
    return -1;
    800054a0:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    800054a2:	0007ca63          	bltz	a5,800054b6 <sys_fstat+0x3e>
  return filestat(f, st);
    800054a6:	fe043583          	ld	a1,-32(s0)
    800054aa:	fe843503          	ld	a0,-24(s0)
    800054ae:	fffff097          	auipc	ra,0xfffff
    800054b2:	27a080e7          	jalr	634(ra) # 80004728 <filestat>
}
    800054b6:	60e2                	ld	ra,24(sp)
    800054b8:	6442                	ld	s0,16(sp)
    800054ba:	6105                	addi	sp,sp,32
    800054bc:	8082                	ret

00000000800054be <sys_link>:
{
    800054be:	7169                	addi	sp,sp,-304
    800054c0:	f606                	sd	ra,296(sp)
    800054c2:	f222                	sd	s0,288(sp)
    800054c4:	1a00                	addi	s0,sp,304
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    800054c6:	08000613          	li	a2,128
    800054ca:	ed040593          	addi	a1,s0,-304
    800054ce:	4501                	li	a0,0
    800054d0:	ffffd097          	auipc	ra,0xffffd
    800054d4:	6da080e7          	jalr	1754(ra) # 80002baa <argstr>
    return -1;
    800054d8:	57fd                	li	a5,-1
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    800054da:	12054663          	bltz	a0,80005606 <sys_link+0x148>
    800054de:	08000613          	li	a2,128
    800054e2:	f5040593          	addi	a1,s0,-176
    800054e6:	4505                	li	a0,1
    800054e8:	ffffd097          	auipc	ra,0xffffd
    800054ec:	6c2080e7          	jalr	1730(ra) # 80002baa <argstr>
    return -1;
    800054f0:	57fd                	li	a5,-1
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    800054f2:	10054a63          	bltz	a0,80005606 <sys_link+0x148>
    800054f6:	ee26                	sd	s1,280(sp)
  begin_op();
    800054f8:	fffff097          	auipc	ra,0xfffff
    800054fc:	c84080e7          	jalr	-892(ra) # 8000417c <begin_op>
  if((ip = namei(old)) == 0){
    80005500:	ed040513          	addi	a0,s0,-304
    80005504:	fffff097          	auipc	ra,0xfffff
    80005508:	a78080e7          	jalr	-1416(ra) # 80003f7c <namei>
    8000550c:	84aa                	mv	s1,a0
    8000550e:	c949                	beqz	a0,800055a0 <sys_link+0xe2>
  ilock(ip);
    80005510:	ffffe097          	auipc	ra,0xffffe
    80005514:	29e080e7          	jalr	670(ra) # 800037ae <ilock>
  if(ip->type == T_DIR){
    80005518:	04449703          	lh	a4,68(s1)
    8000551c:	4785                	li	a5,1
    8000551e:	08f70863          	beq	a4,a5,800055ae <sys_link+0xf0>
    80005522:	ea4a                	sd	s2,272(sp)
  ip->nlink++;
    80005524:	04a4d783          	lhu	a5,74(s1)
    80005528:	2785                	addiw	a5,a5,1
    8000552a:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    8000552e:	8526                	mv	a0,s1
    80005530:	ffffe097          	auipc	ra,0xffffe
    80005534:	1b2080e7          	jalr	434(ra) # 800036e2 <iupdate>
  iunlock(ip);
    80005538:	8526                	mv	a0,s1
    8000553a:	ffffe097          	auipc	ra,0xffffe
    8000553e:	33a080e7          	jalr	826(ra) # 80003874 <iunlock>
  if((dp = nameiparent(new, name)) == 0)
    80005542:	fd040593          	addi	a1,s0,-48
    80005546:	f5040513          	addi	a0,s0,-176
    8000554a:	fffff097          	auipc	ra,0xfffff
    8000554e:	a50080e7          	jalr	-1456(ra) # 80003f9a <nameiparent>
    80005552:	892a                	mv	s2,a0
    80005554:	cd35                	beqz	a0,800055d0 <sys_link+0x112>
  ilock(dp);
    80005556:	ffffe097          	auipc	ra,0xffffe
    8000555a:	258080e7          	jalr	600(ra) # 800037ae <ilock>
  if(dp->dev != ip->dev || dirlink(dp, name, ip->inum) < 0){
    8000555e:	00092703          	lw	a4,0(s2)
    80005562:	409c                	lw	a5,0(s1)
    80005564:	06f71163          	bne	a4,a5,800055c6 <sys_link+0x108>
    80005568:	40d0                	lw	a2,4(s1)
    8000556a:	fd040593          	addi	a1,s0,-48
    8000556e:	854a                	mv	a0,s2
    80005570:	fffff097          	auipc	ra,0xfffff
    80005574:	95a080e7          	jalr	-1702(ra) # 80003eca <dirlink>
    80005578:	04054763          	bltz	a0,800055c6 <sys_link+0x108>
  iunlockput(dp);
    8000557c:	854a                	mv	a0,s2
    8000557e:	ffffe097          	auipc	ra,0xffffe
    80005582:	496080e7          	jalr	1174(ra) # 80003a14 <iunlockput>
  iput(ip);
    80005586:	8526                	mv	a0,s1
    80005588:	ffffe097          	auipc	ra,0xffffe
    8000558c:	3e4080e7          	jalr	996(ra) # 8000396c <iput>
  end_op();
    80005590:	fffff097          	auipc	ra,0xfffff
    80005594:	c66080e7          	jalr	-922(ra) # 800041f6 <end_op>
  return 0;
    80005598:	4781                	li	a5,0
    8000559a:	64f2                	ld	s1,280(sp)
    8000559c:	6952                	ld	s2,272(sp)
    8000559e:	a0a5                	j	80005606 <sys_link+0x148>
    end_op();
    800055a0:	fffff097          	auipc	ra,0xfffff
    800055a4:	c56080e7          	jalr	-938(ra) # 800041f6 <end_op>
    return -1;
    800055a8:	57fd                	li	a5,-1
    800055aa:	64f2                	ld	s1,280(sp)
    800055ac:	a8a9                	j	80005606 <sys_link+0x148>
    iunlockput(ip);
    800055ae:	8526                	mv	a0,s1
    800055b0:	ffffe097          	auipc	ra,0xffffe
    800055b4:	464080e7          	jalr	1124(ra) # 80003a14 <iunlockput>
    end_op();
    800055b8:	fffff097          	auipc	ra,0xfffff
    800055bc:	c3e080e7          	jalr	-962(ra) # 800041f6 <end_op>
    return -1;
    800055c0:	57fd                	li	a5,-1
    800055c2:	64f2                	ld	s1,280(sp)
    800055c4:	a089                	j	80005606 <sys_link+0x148>
    iunlockput(dp);
    800055c6:	854a                	mv	a0,s2
    800055c8:	ffffe097          	auipc	ra,0xffffe
    800055cc:	44c080e7          	jalr	1100(ra) # 80003a14 <iunlockput>
  ilock(ip);
    800055d0:	8526                	mv	a0,s1
    800055d2:	ffffe097          	auipc	ra,0xffffe
    800055d6:	1dc080e7          	jalr	476(ra) # 800037ae <ilock>
  ip->nlink--;
    800055da:	04a4d783          	lhu	a5,74(s1)
    800055de:	37fd                	addiw	a5,a5,-1
    800055e0:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    800055e4:	8526                	mv	a0,s1
    800055e6:	ffffe097          	auipc	ra,0xffffe
    800055ea:	0fc080e7          	jalr	252(ra) # 800036e2 <iupdate>
  iunlockput(ip);
    800055ee:	8526                	mv	a0,s1
    800055f0:	ffffe097          	auipc	ra,0xffffe
    800055f4:	424080e7          	jalr	1060(ra) # 80003a14 <iunlockput>
  end_op();
    800055f8:	fffff097          	auipc	ra,0xfffff
    800055fc:	bfe080e7          	jalr	-1026(ra) # 800041f6 <end_op>
  return -1;
    80005600:	57fd                	li	a5,-1
    80005602:	64f2                	ld	s1,280(sp)
    80005604:	6952                	ld	s2,272(sp)
}
    80005606:	853e                	mv	a0,a5
    80005608:	70b2                	ld	ra,296(sp)
    8000560a:	7412                	ld	s0,288(sp)
    8000560c:	6155                	addi	sp,sp,304
    8000560e:	8082                	ret

0000000080005610 <sys_unlink>:
{
    80005610:	7151                	addi	sp,sp,-240
    80005612:	f586                	sd	ra,232(sp)
    80005614:	f1a2                	sd	s0,224(sp)
    80005616:	1980                	addi	s0,sp,240
  if(argstr(0, path, MAXPATH) < 0)
    80005618:	08000613          	li	a2,128
    8000561c:	f3040593          	addi	a1,s0,-208
    80005620:	4501                	li	a0,0
    80005622:	ffffd097          	auipc	ra,0xffffd
    80005626:	588080e7          	jalr	1416(ra) # 80002baa <argstr>
    8000562a:	1a054a63          	bltz	a0,800057de <sys_unlink+0x1ce>
    8000562e:	eda6                	sd	s1,216(sp)
  begin_op();
    80005630:	fffff097          	auipc	ra,0xfffff
    80005634:	b4c080e7          	jalr	-1204(ra) # 8000417c <begin_op>
  if((dp = nameiparent(path, name)) == 0){
    80005638:	fb040593          	addi	a1,s0,-80
    8000563c:	f3040513          	addi	a0,s0,-208
    80005640:	fffff097          	auipc	ra,0xfffff
    80005644:	95a080e7          	jalr	-1702(ra) # 80003f9a <nameiparent>
    80005648:	84aa                	mv	s1,a0
    8000564a:	cd71                	beqz	a0,80005726 <sys_unlink+0x116>
  ilock(dp);
    8000564c:	ffffe097          	auipc	ra,0xffffe
    80005650:	162080e7          	jalr	354(ra) # 800037ae <ilock>
  if(namecmp(name, ".") == 0 || namecmp(name, "..") == 0)
    80005654:	00003597          	auipc	a1,0x3
    80005658:	f8458593          	addi	a1,a1,-124 # 800085d8 <etext+0x5d8>
    8000565c:	fb040513          	addi	a0,s0,-80
    80005660:	ffffe097          	auipc	ra,0xffffe
    80005664:	640080e7          	jalr	1600(ra) # 80003ca0 <namecmp>
    80005668:	14050c63          	beqz	a0,800057c0 <sys_unlink+0x1b0>
    8000566c:	00003597          	auipc	a1,0x3
    80005670:	f7458593          	addi	a1,a1,-140 # 800085e0 <etext+0x5e0>
    80005674:	fb040513          	addi	a0,s0,-80
    80005678:	ffffe097          	auipc	ra,0xffffe
    8000567c:	628080e7          	jalr	1576(ra) # 80003ca0 <namecmp>
    80005680:	14050063          	beqz	a0,800057c0 <sys_unlink+0x1b0>
    80005684:	e9ca                	sd	s2,208(sp)
  if((ip = dirlookup(dp, name, &off)) == 0)
    80005686:	f2c40613          	addi	a2,s0,-212
    8000568a:	fb040593          	addi	a1,s0,-80
    8000568e:	8526                	mv	a0,s1
    80005690:	ffffe097          	auipc	ra,0xffffe
    80005694:	62a080e7          	jalr	1578(ra) # 80003cba <dirlookup>
    80005698:	892a                	mv	s2,a0
    8000569a:	12050263          	beqz	a0,800057be <sys_unlink+0x1ae>
  ilock(ip);
    8000569e:	ffffe097          	auipc	ra,0xffffe
    800056a2:	110080e7          	jalr	272(ra) # 800037ae <ilock>
  if(ip->nlink < 1)
    800056a6:	04a91783          	lh	a5,74(s2)
    800056aa:	08f05563          	blez	a5,80005734 <sys_unlink+0x124>
  if(ip->type == T_DIR && !isdirempty(ip)){
    800056ae:	04491703          	lh	a4,68(s2)
    800056b2:	4785                	li	a5,1
    800056b4:	08f70963          	beq	a4,a5,80005746 <sys_unlink+0x136>
  memset(&de, 0, sizeof(de));
    800056b8:	4641                	li	a2,16
    800056ba:	4581                	li	a1,0
    800056bc:	fc040513          	addi	a0,s0,-64
    800056c0:	ffffb097          	auipc	ra,0xffffb
    800056c4:	674080e7          	jalr	1652(ra) # 80000d34 <memset>
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    800056c8:	4741                	li	a4,16
    800056ca:	f2c42683          	lw	a3,-212(s0)
    800056ce:	fc040613          	addi	a2,s0,-64
    800056d2:	4581                	li	a1,0
    800056d4:	8526                	mv	a0,s1
    800056d6:	ffffe097          	auipc	ra,0xffffe
    800056da:	4a0080e7          	jalr	1184(ra) # 80003b76 <writei>
    800056de:	47c1                	li	a5,16
    800056e0:	0af51b63          	bne	a0,a5,80005796 <sys_unlink+0x186>
  if(ip->type == T_DIR){
    800056e4:	04491703          	lh	a4,68(s2)
    800056e8:	4785                	li	a5,1
    800056ea:	0af70f63          	beq	a4,a5,800057a8 <sys_unlink+0x198>
  iunlockput(dp);
    800056ee:	8526                	mv	a0,s1
    800056f0:	ffffe097          	auipc	ra,0xffffe
    800056f4:	324080e7          	jalr	804(ra) # 80003a14 <iunlockput>
  ip->nlink--;
    800056f8:	04a95783          	lhu	a5,74(s2)
    800056fc:	37fd                	addiw	a5,a5,-1
    800056fe:	04f91523          	sh	a5,74(s2)
  iupdate(ip);
    80005702:	854a                	mv	a0,s2
    80005704:	ffffe097          	auipc	ra,0xffffe
    80005708:	fde080e7          	jalr	-34(ra) # 800036e2 <iupdate>
  iunlockput(ip);
    8000570c:	854a                	mv	a0,s2
    8000570e:	ffffe097          	auipc	ra,0xffffe
    80005712:	306080e7          	jalr	774(ra) # 80003a14 <iunlockput>
  end_op();
    80005716:	fffff097          	auipc	ra,0xfffff
    8000571a:	ae0080e7          	jalr	-1312(ra) # 800041f6 <end_op>
  return 0;
    8000571e:	4501                	li	a0,0
    80005720:	64ee                	ld	s1,216(sp)
    80005722:	694e                	ld	s2,208(sp)
    80005724:	a84d                	j	800057d6 <sys_unlink+0x1c6>
    end_op();
    80005726:	fffff097          	auipc	ra,0xfffff
    8000572a:	ad0080e7          	jalr	-1328(ra) # 800041f6 <end_op>
    return -1;
    8000572e:	557d                	li	a0,-1
    80005730:	64ee                	ld	s1,216(sp)
    80005732:	a055                	j	800057d6 <sys_unlink+0x1c6>
    80005734:	e5ce                	sd	s3,200(sp)
    panic("unlink: nlink < 1");
    80005736:	00003517          	auipc	a0,0x3
    8000573a:	eb250513          	addi	a0,a0,-334 # 800085e8 <etext+0x5e8>
    8000573e:	ffffb097          	auipc	ra,0xffffb
    80005742:	e22080e7          	jalr	-478(ra) # 80000560 <panic>
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
    80005746:	04c92703          	lw	a4,76(s2)
    8000574a:	02000793          	li	a5,32
    8000574e:	f6e7f5e3          	bgeu	a5,a4,800056b8 <sys_unlink+0xa8>
    80005752:	e5ce                	sd	s3,200(sp)
    80005754:	02000993          	li	s3,32
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80005758:	4741                	li	a4,16
    8000575a:	86ce                	mv	a3,s3
    8000575c:	f1840613          	addi	a2,s0,-232
    80005760:	4581                	li	a1,0
    80005762:	854a                	mv	a0,s2
    80005764:	ffffe097          	auipc	ra,0xffffe
    80005768:	302080e7          	jalr	770(ra) # 80003a66 <readi>
    8000576c:	47c1                	li	a5,16
    8000576e:	00f51c63          	bne	a0,a5,80005786 <sys_unlink+0x176>
    if(de.inum != 0)
    80005772:	f1845783          	lhu	a5,-232(s0)
    80005776:	e7b5                	bnez	a5,800057e2 <sys_unlink+0x1d2>
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
    80005778:	29c1                	addiw	s3,s3,16
    8000577a:	04c92783          	lw	a5,76(s2)
    8000577e:	fcf9ede3          	bltu	s3,a5,80005758 <sys_unlink+0x148>
    80005782:	69ae                	ld	s3,200(sp)
    80005784:	bf15                	j	800056b8 <sys_unlink+0xa8>
      panic("isdirempty: readi");
    80005786:	00003517          	auipc	a0,0x3
    8000578a:	e7a50513          	addi	a0,a0,-390 # 80008600 <etext+0x600>
    8000578e:	ffffb097          	auipc	ra,0xffffb
    80005792:	dd2080e7          	jalr	-558(ra) # 80000560 <panic>
    80005796:	e5ce                	sd	s3,200(sp)
    panic("unlink: writei");
    80005798:	00003517          	auipc	a0,0x3
    8000579c:	e8050513          	addi	a0,a0,-384 # 80008618 <etext+0x618>
    800057a0:	ffffb097          	auipc	ra,0xffffb
    800057a4:	dc0080e7          	jalr	-576(ra) # 80000560 <panic>
    dp->nlink--;
    800057a8:	04a4d783          	lhu	a5,74(s1)
    800057ac:	37fd                	addiw	a5,a5,-1
    800057ae:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    800057b2:	8526                	mv	a0,s1
    800057b4:	ffffe097          	auipc	ra,0xffffe
    800057b8:	f2e080e7          	jalr	-210(ra) # 800036e2 <iupdate>
    800057bc:	bf0d                	j	800056ee <sys_unlink+0xde>
    800057be:	694e                	ld	s2,208(sp)
  iunlockput(dp);
    800057c0:	8526                	mv	a0,s1
    800057c2:	ffffe097          	auipc	ra,0xffffe
    800057c6:	252080e7          	jalr	594(ra) # 80003a14 <iunlockput>
  end_op();
    800057ca:	fffff097          	auipc	ra,0xfffff
    800057ce:	a2c080e7          	jalr	-1492(ra) # 800041f6 <end_op>
  return -1;
    800057d2:	557d                	li	a0,-1
    800057d4:	64ee                	ld	s1,216(sp)
}
    800057d6:	70ae                	ld	ra,232(sp)
    800057d8:	740e                	ld	s0,224(sp)
    800057da:	616d                	addi	sp,sp,240
    800057dc:	8082                	ret
    return -1;
    800057de:	557d                	li	a0,-1
    800057e0:	bfdd                	j	800057d6 <sys_unlink+0x1c6>
    iunlockput(ip);
    800057e2:	854a                	mv	a0,s2
    800057e4:	ffffe097          	auipc	ra,0xffffe
    800057e8:	230080e7          	jalr	560(ra) # 80003a14 <iunlockput>
    goto bad;
    800057ec:	694e                	ld	s2,208(sp)
    800057ee:	69ae                	ld	s3,200(sp)
    800057f0:	bfc1                	j	800057c0 <sys_unlink+0x1b0>

00000000800057f2 <sys_open>:

uint64
sys_open(void)
{
    800057f2:	7131                	addi	sp,sp,-192
    800057f4:	fd06                	sd	ra,184(sp)
    800057f6:	f922                	sd	s0,176(sp)
    800057f8:	0180                	addi	s0,sp,192
  int fd, omode;
  struct file *f;
  struct inode *ip;
  int n;

  argint(1, &omode);
    800057fa:	f4c40593          	addi	a1,s0,-180
    800057fe:	4505                	li	a0,1
    80005800:	ffffd097          	auipc	ra,0xffffd
    80005804:	36a080e7          	jalr	874(ra) # 80002b6a <argint>
  if((n = argstr(0, path, MAXPATH)) < 0)
    80005808:	08000613          	li	a2,128
    8000580c:	f5040593          	addi	a1,s0,-176
    80005810:	4501                	li	a0,0
    80005812:	ffffd097          	auipc	ra,0xffffd
    80005816:	398080e7          	jalr	920(ra) # 80002baa <argstr>
    8000581a:	87aa                	mv	a5,a0
    return -1;
    8000581c:	557d                	li	a0,-1
  if((n = argstr(0, path, MAXPATH)) < 0)
    8000581e:	0a07ce63          	bltz	a5,800058da <sys_open+0xe8>
    80005822:	f526                	sd	s1,168(sp)

  begin_op();
    80005824:	fffff097          	auipc	ra,0xfffff
    80005828:	958080e7          	jalr	-1704(ra) # 8000417c <begin_op>

  if(omode & O_CREATE){
    8000582c:	f4c42783          	lw	a5,-180(s0)
    80005830:	2007f793          	andi	a5,a5,512
    80005834:	cfd5                	beqz	a5,800058f0 <sys_open+0xfe>
    ip = create(path, T_FILE, 0, 0);
    80005836:	4681                	li	a3,0
    80005838:	4601                	li	a2,0
    8000583a:	4589                	li	a1,2
    8000583c:	f5040513          	addi	a0,s0,-176
    80005840:	00000097          	auipc	ra,0x0
    80005844:	95c080e7          	jalr	-1700(ra) # 8000519c <create>
    80005848:	84aa                	mv	s1,a0
    if(ip == 0){
    8000584a:	cd41                	beqz	a0,800058e2 <sys_open+0xf0>
      end_op();
      return -1;
    }
  }

  if(ip->type == T_DEVICE && (ip->major < 0 || ip->major >= NDEV)){
    8000584c:	04449703          	lh	a4,68(s1)
    80005850:	478d                	li	a5,3
    80005852:	00f71763          	bne	a4,a5,80005860 <sys_open+0x6e>
    80005856:	0464d703          	lhu	a4,70(s1)
    8000585a:	47a5                	li	a5,9
    8000585c:	0ee7e163          	bltu	a5,a4,8000593e <sys_open+0x14c>
    80005860:	f14a                	sd	s2,160(sp)
    iunlockput(ip);
    end_op();
    return -1;
  }

  if((f = filealloc()) == 0 || (fd = fdalloc(f)) < 0){
    80005862:	fffff097          	auipc	ra,0xfffff
    80005866:	d28080e7          	jalr	-728(ra) # 8000458a <filealloc>
    8000586a:	892a                	mv	s2,a0
    8000586c:	c97d                	beqz	a0,80005962 <sys_open+0x170>
    8000586e:	ed4e                	sd	s3,152(sp)
    80005870:	00000097          	auipc	ra,0x0
    80005874:	8ea080e7          	jalr	-1814(ra) # 8000515a <fdalloc>
    80005878:	89aa                	mv	s3,a0
    8000587a:	0c054e63          	bltz	a0,80005956 <sys_open+0x164>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if(ip->type == T_DEVICE){
    8000587e:	04449703          	lh	a4,68(s1)
    80005882:	478d                	li	a5,3
    80005884:	0ef70c63          	beq	a4,a5,8000597c <sys_open+0x18a>
    f->type = FD_DEVICE;
    f->major = ip->major;
  } else {
    f->type = FD_INODE;
    80005888:	4789                	li	a5,2
    8000588a:	00f92023          	sw	a5,0(s2)
    f->off = 0;
    8000588e:	02092023          	sw	zero,32(s2)
  }
  f->ip = ip;
    80005892:	00993c23          	sd	s1,24(s2)
  f->readable = !(omode & O_WRONLY);
    80005896:	f4c42783          	lw	a5,-180(s0)
    8000589a:	0017c713          	xori	a4,a5,1
    8000589e:	8b05                	andi	a4,a4,1
    800058a0:	00e90423          	sb	a4,8(s2)
  f->writable = (omode & O_WRONLY) || (omode & O_RDWR);
    800058a4:	0037f713          	andi	a4,a5,3
    800058a8:	00e03733          	snez	a4,a4
    800058ac:	00e904a3          	sb	a4,9(s2)

  if((omode & O_TRUNC) && ip->type == T_FILE){
    800058b0:	4007f793          	andi	a5,a5,1024
    800058b4:	c791                	beqz	a5,800058c0 <sys_open+0xce>
    800058b6:	04449703          	lh	a4,68(s1)
    800058ba:	4789                	li	a5,2
    800058bc:	0cf70763          	beq	a4,a5,8000598a <sys_open+0x198>
    itrunc(ip);
  }

  iunlock(ip);
    800058c0:	8526                	mv	a0,s1
    800058c2:	ffffe097          	auipc	ra,0xffffe
    800058c6:	fb2080e7          	jalr	-78(ra) # 80003874 <iunlock>
  end_op();
    800058ca:	fffff097          	auipc	ra,0xfffff
    800058ce:	92c080e7          	jalr	-1748(ra) # 800041f6 <end_op>

  return fd;
    800058d2:	854e                	mv	a0,s3
    800058d4:	74aa                	ld	s1,168(sp)
    800058d6:	790a                	ld	s2,160(sp)
    800058d8:	69ea                	ld	s3,152(sp)
}
    800058da:	70ea                	ld	ra,184(sp)
    800058dc:	744a                	ld	s0,176(sp)
    800058de:	6129                	addi	sp,sp,192
    800058e0:	8082                	ret
      end_op();
    800058e2:	fffff097          	auipc	ra,0xfffff
    800058e6:	914080e7          	jalr	-1772(ra) # 800041f6 <end_op>
      return -1;
    800058ea:	557d                	li	a0,-1
    800058ec:	74aa                	ld	s1,168(sp)
    800058ee:	b7f5                	j	800058da <sys_open+0xe8>
    if((ip = namei(path)) == 0){
    800058f0:	f5040513          	addi	a0,s0,-176
    800058f4:	ffffe097          	auipc	ra,0xffffe
    800058f8:	688080e7          	jalr	1672(ra) # 80003f7c <namei>
    800058fc:	84aa                	mv	s1,a0
    800058fe:	c90d                	beqz	a0,80005930 <sys_open+0x13e>
    ilock(ip);
    80005900:	ffffe097          	auipc	ra,0xffffe
    80005904:	eae080e7          	jalr	-338(ra) # 800037ae <ilock>
    if(ip->type == T_DIR && omode != O_RDONLY){
    80005908:	04449703          	lh	a4,68(s1)
    8000590c:	4785                	li	a5,1
    8000590e:	f2f71fe3          	bne	a4,a5,8000584c <sys_open+0x5a>
    80005912:	f4c42783          	lw	a5,-180(s0)
    80005916:	d7a9                	beqz	a5,80005860 <sys_open+0x6e>
      iunlockput(ip);
    80005918:	8526                	mv	a0,s1
    8000591a:	ffffe097          	auipc	ra,0xffffe
    8000591e:	0fa080e7          	jalr	250(ra) # 80003a14 <iunlockput>
      end_op();
    80005922:	fffff097          	auipc	ra,0xfffff
    80005926:	8d4080e7          	jalr	-1836(ra) # 800041f6 <end_op>
      return -1;
    8000592a:	557d                	li	a0,-1
    8000592c:	74aa                	ld	s1,168(sp)
    8000592e:	b775                	j	800058da <sys_open+0xe8>
      end_op();
    80005930:	fffff097          	auipc	ra,0xfffff
    80005934:	8c6080e7          	jalr	-1850(ra) # 800041f6 <end_op>
      return -1;
    80005938:	557d                	li	a0,-1
    8000593a:	74aa                	ld	s1,168(sp)
    8000593c:	bf79                	j	800058da <sys_open+0xe8>
    iunlockput(ip);
    8000593e:	8526                	mv	a0,s1
    80005940:	ffffe097          	auipc	ra,0xffffe
    80005944:	0d4080e7          	jalr	212(ra) # 80003a14 <iunlockput>
    end_op();
    80005948:	fffff097          	auipc	ra,0xfffff
    8000594c:	8ae080e7          	jalr	-1874(ra) # 800041f6 <end_op>
    return -1;
    80005950:	557d                	li	a0,-1
    80005952:	74aa                	ld	s1,168(sp)
    80005954:	b759                	j	800058da <sys_open+0xe8>
      fileclose(f);
    80005956:	854a                	mv	a0,s2
    80005958:	fffff097          	auipc	ra,0xfffff
    8000595c:	cee080e7          	jalr	-786(ra) # 80004646 <fileclose>
    80005960:	69ea                	ld	s3,152(sp)
    iunlockput(ip);
    80005962:	8526                	mv	a0,s1
    80005964:	ffffe097          	auipc	ra,0xffffe
    80005968:	0b0080e7          	jalr	176(ra) # 80003a14 <iunlockput>
    end_op();
    8000596c:	fffff097          	auipc	ra,0xfffff
    80005970:	88a080e7          	jalr	-1910(ra) # 800041f6 <end_op>
    return -1;
    80005974:	557d                	li	a0,-1
    80005976:	74aa                	ld	s1,168(sp)
    80005978:	790a                	ld	s2,160(sp)
    8000597a:	b785                	j	800058da <sys_open+0xe8>
    f->type = FD_DEVICE;
    8000597c:	00f92023          	sw	a5,0(s2)
    f->major = ip->major;
    80005980:	04649783          	lh	a5,70(s1)
    80005984:	02f91223          	sh	a5,36(s2)
    80005988:	b729                	j	80005892 <sys_open+0xa0>
    itrunc(ip);
    8000598a:	8526                	mv	a0,s1
    8000598c:	ffffe097          	auipc	ra,0xffffe
    80005990:	f34080e7          	jalr	-204(ra) # 800038c0 <itrunc>
    80005994:	b735                	j	800058c0 <sys_open+0xce>

0000000080005996 <sys_mkdir>:

uint64
sys_mkdir(void)
{
    80005996:	7175                	addi	sp,sp,-144
    80005998:	e506                	sd	ra,136(sp)
    8000599a:	e122                	sd	s0,128(sp)
    8000599c:	0900                	addi	s0,sp,144
  char path[MAXPATH];
  struct inode *ip;

  begin_op();
    8000599e:	ffffe097          	auipc	ra,0xffffe
    800059a2:	7de080e7          	jalr	2014(ra) # 8000417c <begin_op>
  if(argstr(0, path, MAXPATH) < 0 || (ip = create(path, T_DIR, 0, 0)) == 0){
    800059a6:	08000613          	li	a2,128
    800059aa:	f7040593          	addi	a1,s0,-144
    800059ae:	4501                	li	a0,0
    800059b0:	ffffd097          	auipc	ra,0xffffd
    800059b4:	1fa080e7          	jalr	506(ra) # 80002baa <argstr>
    800059b8:	02054963          	bltz	a0,800059ea <sys_mkdir+0x54>
    800059bc:	4681                	li	a3,0
    800059be:	4601                	li	a2,0
    800059c0:	4585                	li	a1,1
    800059c2:	f7040513          	addi	a0,s0,-144
    800059c6:	fffff097          	auipc	ra,0xfffff
    800059ca:	7d6080e7          	jalr	2006(ra) # 8000519c <create>
    800059ce:	cd11                	beqz	a0,800059ea <sys_mkdir+0x54>
    end_op();
    return -1;
  }
  iunlockput(ip);
    800059d0:	ffffe097          	auipc	ra,0xffffe
    800059d4:	044080e7          	jalr	68(ra) # 80003a14 <iunlockput>
  end_op();
    800059d8:	fffff097          	auipc	ra,0xfffff
    800059dc:	81e080e7          	jalr	-2018(ra) # 800041f6 <end_op>
  return 0;
    800059e0:	4501                	li	a0,0
}
    800059e2:	60aa                	ld	ra,136(sp)
    800059e4:	640a                	ld	s0,128(sp)
    800059e6:	6149                	addi	sp,sp,144
    800059e8:	8082                	ret
    end_op();
    800059ea:	fffff097          	auipc	ra,0xfffff
    800059ee:	80c080e7          	jalr	-2036(ra) # 800041f6 <end_op>
    return -1;
    800059f2:	557d                	li	a0,-1
    800059f4:	b7fd                	j	800059e2 <sys_mkdir+0x4c>

00000000800059f6 <sys_mknod>:

uint64
sys_mknod(void)
{
    800059f6:	7135                	addi	sp,sp,-160
    800059f8:	ed06                	sd	ra,152(sp)
    800059fa:	e922                	sd	s0,144(sp)
    800059fc:	1100                	addi	s0,sp,160
  struct inode *ip;
  char path[MAXPATH];
  int major, minor;

  begin_op();
    800059fe:	ffffe097          	auipc	ra,0xffffe
    80005a02:	77e080e7          	jalr	1918(ra) # 8000417c <begin_op>
  argint(1, &major);
    80005a06:	f6c40593          	addi	a1,s0,-148
    80005a0a:	4505                	li	a0,1
    80005a0c:	ffffd097          	auipc	ra,0xffffd
    80005a10:	15e080e7          	jalr	350(ra) # 80002b6a <argint>
  argint(2, &minor);
    80005a14:	f6840593          	addi	a1,s0,-152
    80005a18:	4509                	li	a0,2
    80005a1a:	ffffd097          	auipc	ra,0xffffd
    80005a1e:	150080e7          	jalr	336(ra) # 80002b6a <argint>
  if((argstr(0, path, MAXPATH)) < 0 ||
    80005a22:	08000613          	li	a2,128
    80005a26:	f7040593          	addi	a1,s0,-144
    80005a2a:	4501                	li	a0,0
    80005a2c:	ffffd097          	auipc	ra,0xffffd
    80005a30:	17e080e7          	jalr	382(ra) # 80002baa <argstr>
    80005a34:	02054b63          	bltz	a0,80005a6a <sys_mknod+0x74>
     (ip = create(path, T_DEVICE, major, minor)) == 0){
    80005a38:	f6841683          	lh	a3,-152(s0)
    80005a3c:	f6c41603          	lh	a2,-148(s0)
    80005a40:	458d                	li	a1,3
    80005a42:	f7040513          	addi	a0,s0,-144
    80005a46:	fffff097          	auipc	ra,0xfffff
    80005a4a:	756080e7          	jalr	1878(ra) # 8000519c <create>
  if((argstr(0, path, MAXPATH)) < 0 ||
    80005a4e:	cd11                	beqz	a0,80005a6a <sys_mknod+0x74>
    end_op();
    return -1;
  }
  iunlockput(ip);
    80005a50:	ffffe097          	auipc	ra,0xffffe
    80005a54:	fc4080e7          	jalr	-60(ra) # 80003a14 <iunlockput>
  end_op();
    80005a58:	ffffe097          	auipc	ra,0xffffe
    80005a5c:	79e080e7          	jalr	1950(ra) # 800041f6 <end_op>
  return 0;
    80005a60:	4501                	li	a0,0
}
    80005a62:	60ea                	ld	ra,152(sp)
    80005a64:	644a                	ld	s0,144(sp)
    80005a66:	610d                	addi	sp,sp,160
    80005a68:	8082                	ret
    end_op();
    80005a6a:	ffffe097          	auipc	ra,0xffffe
    80005a6e:	78c080e7          	jalr	1932(ra) # 800041f6 <end_op>
    return -1;
    80005a72:	557d                	li	a0,-1
    80005a74:	b7fd                	j	80005a62 <sys_mknod+0x6c>

0000000080005a76 <sys_chdir>:

uint64
sys_chdir(void)
{
    80005a76:	7135                	addi	sp,sp,-160
    80005a78:	ed06                	sd	ra,152(sp)
    80005a7a:	e922                	sd	s0,144(sp)
    80005a7c:	e14a                	sd	s2,128(sp)
    80005a7e:	1100                	addi	s0,sp,160
  char path[MAXPATH];
  struct inode *ip;
  struct proc *p = myproc();
    80005a80:	ffffc097          	auipc	ra,0xffffc
    80005a84:	fca080e7          	jalr	-54(ra) # 80001a4a <myproc>
    80005a88:	892a                	mv	s2,a0
  
  begin_op();
    80005a8a:	ffffe097          	auipc	ra,0xffffe
    80005a8e:	6f2080e7          	jalr	1778(ra) # 8000417c <begin_op>
  if(argstr(0, path, MAXPATH) < 0 || (ip = namei(path)) == 0){
    80005a92:	08000613          	li	a2,128
    80005a96:	f6040593          	addi	a1,s0,-160
    80005a9a:	4501                	li	a0,0
    80005a9c:	ffffd097          	auipc	ra,0xffffd
    80005aa0:	10e080e7          	jalr	270(ra) # 80002baa <argstr>
    80005aa4:	04054d63          	bltz	a0,80005afe <sys_chdir+0x88>
    80005aa8:	e526                	sd	s1,136(sp)
    80005aaa:	f6040513          	addi	a0,s0,-160
    80005aae:	ffffe097          	auipc	ra,0xffffe
    80005ab2:	4ce080e7          	jalr	1230(ra) # 80003f7c <namei>
    80005ab6:	84aa                	mv	s1,a0
    80005ab8:	c131                	beqz	a0,80005afc <sys_chdir+0x86>
    end_op();
    return -1;
  }
  ilock(ip);
    80005aba:	ffffe097          	auipc	ra,0xffffe
    80005abe:	cf4080e7          	jalr	-780(ra) # 800037ae <ilock>
  if(ip->type != T_DIR){
    80005ac2:	04449703          	lh	a4,68(s1)
    80005ac6:	4785                	li	a5,1
    80005ac8:	04f71163          	bne	a4,a5,80005b0a <sys_chdir+0x94>
    iunlockput(ip);
    end_op();
    return -1;
  }
  iunlock(ip);
    80005acc:	8526                	mv	a0,s1
    80005ace:	ffffe097          	auipc	ra,0xffffe
    80005ad2:	da6080e7          	jalr	-602(ra) # 80003874 <iunlock>
  iput(p->cwd);
    80005ad6:	15093503          	ld	a0,336(s2)
    80005ada:	ffffe097          	auipc	ra,0xffffe
    80005ade:	e92080e7          	jalr	-366(ra) # 8000396c <iput>
  end_op();
    80005ae2:	ffffe097          	auipc	ra,0xffffe
    80005ae6:	714080e7          	jalr	1812(ra) # 800041f6 <end_op>
  p->cwd = ip;
    80005aea:	14993823          	sd	s1,336(s2)
  return 0;
    80005aee:	4501                	li	a0,0
    80005af0:	64aa                	ld	s1,136(sp)
}
    80005af2:	60ea                	ld	ra,152(sp)
    80005af4:	644a                	ld	s0,144(sp)
    80005af6:	690a                	ld	s2,128(sp)
    80005af8:	610d                	addi	sp,sp,160
    80005afa:	8082                	ret
    80005afc:	64aa                	ld	s1,136(sp)
    end_op();
    80005afe:	ffffe097          	auipc	ra,0xffffe
    80005b02:	6f8080e7          	jalr	1784(ra) # 800041f6 <end_op>
    return -1;
    80005b06:	557d                	li	a0,-1
    80005b08:	b7ed                	j	80005af2 <sys_chdir+0x7c>
    iunlockput(ip);
    80005b0a:	8526                	mv	a0,s1
    80005b0c:	ffffe097          	auipc	ra,0xffffe
    80005b10:	f08080e7          	jalr	-248(ra) # 80003a14 <iunlockput>
    end_op();
    80005b14:	ffffe097          	auipc	ra,0xffffe
    80005b18:	6e2080e7          	jalr	1762(ra) # 800041f6 <end_op>
    return -1;
    80005b1c:	557d                	li	a0,-1
    80005b1e:	64aa                	ld	s1,136(sp)
    80005b20:	bfc9                	j	80005af2 <sys_chdir+0x7c>

0000000080005b22 <sys_exec>:

uint64
sys_exec(void)
{
    80005b22:	7121                	addi	sp,sp,-448
    80005b24:	ff06                	sd	ra,440(sp)
    80005b26:	fb22                	sd	s0,432(sp)
    80005b28:	0380                	addi	s0,sp,448
  char path[MAXPATH], *argv[MAXARG];
  int i;
  uint64 uargv, uarg;

  argaddr(1, &uargv);
    80005b2a:	e4840593          	addi	a1,s0,-440
    80005b2e:	4505                	li	a0,1
    80005b30:	ffffd097          	auipc	ra,0xffffd
    80005b34:	05a080e7          	jalr	90(ra) # 80002b8a <argaddr>
  if(argstr(0, path, MAXPATH) < 0) {
    80005b38:	08000613          	li	a2,128
    80005b3c:	f5040593          	addi	a1,s0,-176
    80005b40:	4501                	li	a0,0
    80005b42:	ffffd097          	auipc	ra,0xffffd
    80005b46:	068080e7          	jalr	104(ra) # 80002baa <argstr>
    80005b4a:	87aa                	mv	a5,a0
    return -1;
    80005b4c:	557d                	li	a0,-1
  if(argstr(0, path, MAXPATH) < 0) {
    80005b4e:	0e07c263          	bltz	a5,80005c32 <sys_exec+0x110>
    80005b52:	f726                	sd	s1,424(sp)
    80005b54:	f34a                	sd	s2,416(sp)
    80005b56:	ef4e                	sd	s3,408(sp)
    80005b58:	eb52                	sd	s4,400(sp)
  }
  memset(argv, 0, sizeof(argv));
    80005b5a:	10000613          	li	a2,256
    80005b5e:	4581                	li	a1,0
    80005b60:	e5040513          	addi	a0,s0,-432
    80005b64:	ffffb097          	auipc	ra,0xffffb
    80005b68:	1d0080e7          	jalr	464(ra) # 80000d34 <memset>
  for(i=0;; i++){
    if(i >= NELEM(argv)){
    80005b6c:	e5040493          	addi	s1,s0,-432
  memset(argv, 0, sizeof(argv));
    80005b70:	89a6                	mv	s3,s1
    80005b72:	4901                	li	s2,0
    if(i >= NELEM(argv)){
    80005b74:	02000a13          	li	s4,32
      goto bad;
    }
    if(fetchaddr(uargv+sizeof(uint64)*i, (uint64*)&uarg) < 0){
    80005b78:	00391513          	slli	a0,s2,0x3
    80005b7c:	e4040593          	addi	a1,s0,-448
    80005b80:	e4843783          	ld	a5,-440(s0)
    80005b84:	953e                	add	a0,a0,a5
    80005b86:	ffffd097          	auipc	ra,0xffffd
    80005b8a:	f46080e7          	jalr	-186(ra) # 80002acc <fetchaddr>
    80005b8e:	02054a63          	bltz	a0,80005bc2 <sys_exec+0xa0>
      goto bad;
    }
    if(uarg == 0){
    80005b92:	e4043783          	ld	a5,-448(s0)
    80005b96:	c7b9                	beqz	a5,80005be4 <sys_exec+0xc2>
      argv[i] = 0;
      break;
    }
    argv[i] = kalloc();
    80005b98:	ffffb097          	auipc	ra,0xffffb
    80005b9c:	fb0080e7          	jalr	-80(ra) # 80000b48 <kalloc>
    80005ba0:	85aa                	mv	a1,a0
    80005ba2:	00a9b023          	sd	a0,0(s3)
    if(argv[i] == 0)
    80005ba6:	cd11                	beqz	a0,80005bc2 <sys_exec+0xa0>
      goto bad;
    if(fetchstr(uarg, argv[i], PGSIZE) < 0)
    80005ba8:	6605                	lui	a2,0x1
    80005baa:	e4043503          	ld	a0,-448(s0)
    80005bae:	ffffd097          	auipc	ra,0xffffd
    80005bb2:	f70080e7          	jalr	-144(ra) # 80002b1e <fetchstr>
    80005bb6:	00054663          	bltz	a0,80005bc2 <sys_exec+0xa0>
    if(i >= NELEM(argv)){
    80005bba:	0905                	addi	s2,s2,1
    80005bbc:	09a1                	addi	s3,s3,8
    80005bbe:	fb491de3          	bne	s2,s4,80005b78 <sys_exec+0x56>
    kfree(argv[i]);

  return ret;

 bad:
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005bc2:	f5040913          	addi	s2,s0,-176
    80005bc6:	6088                	ld	a0,0(s1)
    80005bc8:	c125                	beqz	a0,80005c28 <sys_exec+0x106>
    kfree(argv[i]);
    80005bca:	ffffb097          	auipc	ra,0xffffb
    80005bce:	e80080e7          	jalr	-384(ra) # 80000a4a <kfree>
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005bd2:	04a1                	addi	s1,s1,8
    80005bd4:	ff2499e3          	bne	s1,s2,80005bc6 <sys_exec+0xa4>
  return -1;
    80005bd8:	557d                	li	a0,-1
    80005bda:	74ba                	ld	s1,424(sp)
    80005bdc:	791a                	ld	s2,416(sp)
    80005bde:	69fa                	ld	s3,408(sp)
    80005be0:	6a5a                	ld	s4,400(sp)
    80005be2:	a881                	j	80005c32 <sys_exec+0x110>
      argv[i] = 0;
    80005be4:	0009079b          	sext.w	a5,s2
    80005be8:	078e                	slli	a5,a5,0x3
    80005bea:	fd078793          	addi	a5,a5,-48
    80005bee:	97a2                	add	a5,a5,s0
    80005bf0:	e807b023          	sd	zero,-384(a5)
  int ret = exec(path, argv);
    80005bf4:	e5040593          	addi	a1,s0,-432
    80005bf8:	f5040513          	addi	a0,s0,-176
    80005bfc:	fffff097          	auipc	ra,0xfffff
    80005c00:	120080e7          	jalr	288(ra) # 80004d1c <exec>
    80005c04:	892a                	mv	s2,a0
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005c06:	f5040993          	addi	s3,s0,-176
    80005c0a:	6088                	ld	a0,0(s1)
    80005c0c:	c901                	beqz	a0,80005c1c <sys_exec+0xfa>
    kfree(argv[i]);
    80005c0e:	ffffb097          	auipc	ra,0xffffb
    80005c12:	e3c080e7          	jalr	-452(ra) # 80000a4a <kfree>
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005c16:	04a1                	addi	s1,s1,8
    80005c18:	ff3499e3          	bne	s1,s3,80005c0a <sys_exec+0xe8>
  return ret;
    80005c1c:	854a                	mv	a0,s2
    80005c1e:	74ba                	ld	s1,424(sp)
    80005c20:	791a                	ld	s2,416(sp)
    80005c22:	69fa                	ld	s3,408(sp)
    80005c24:	6a5a                	ld	s4,400(sp)
    80005c26:	a031                	j	80005c32 <sys_exec+0x110>
  return -1;
    80005c28:	557d                	li	a0,-1
    80005c2a:	74ba                	ld	s1,424(sp)
    80005c2c:	791a                	ld	s2,416(sp)
    80005c2e:	69fa                	ld	s3,408(sp)
    80005c30:	6a5a                	ld	s4,400(sp)
}
    80005c32:	70fa                	ld	ra,440(sp)
    80005c34:	745a                	ld	s0,432(sp)
    80005c36:	6139                	addi	sp,sp,448
    80005c38:	8082                	ret

0000000080005c3a <sys_pipe>:

uint64
sys_pipe(void)
{
    80005c3a:	7139                	addi	sp,sp,-64
    80005c3c:	fc06                	sd	ra,56(sp)
    80005c3e:	f822                	sd	s0,48(sp)
    80005c40:	f426                	sd	s1,40(sp)
    80005c42:	0080                	addi	s0,sp,64
  uint64 fdarray; // user pointer to array of two integers
  struct file *rf, *wf;
  int fd0, fd1;
  struct proc *p = myproc();
    80005c44:	ffffc097          	auipc	ra,0xffffc
    80005c48:	e06080e7          	jalr	-506(ra) # 80001a4a <myproc>
    80005c4c:	84aa                	mv	s1,a0

  argaddr(0, &fdarray);
    80005c4e:	fd840593          	addi	a1,s0,-40
    80005c52:	4501                	li	a0,0
    80005c54:	ffffd097          	auipc	ra,0xffffd
    80005c58:	f36080e7          	jalr	-202(ra) # 80002b8a <argaddr>
  if(pipealloc(&rf, &wf) < 0)
    80005c5c:	fc840593          	addi	a1,s0,-56
    80005c60:	fd040513          	addi	a0,s0,-48
    80005c64:	fffff097          	auipc	ra,0xfffff
    80005c68:	d50080e7          	jalr	-688(ra) # 800049b4 <pipealloc>
    return -1;
    80005c6c:	57fd                	li	a5,-1
  if(pipealloc(&rf, &wf) < 0)
    80005c6e:	0c054463          	bltz	a0,80005d36 <sys_pipe+0xfc>
  fd0 = -1;
    80005c72:	fcf42223          	sw	a5,-60(s0)
  if((fd0 = fdalloc(rf)) < 0 || (fd1 = fdalloc(wf)) < 0){
    80005c76:	fd043503          	ld	a0,-48(s0)
    80005c7a:	fffff097          	auipc	ra,0xfffff
    80005c7e:	4e0080e7          	jalr	1248(ra) # 8000515a <fdalloc>
    80005c82:	fca42223          	sw	a0,-60(s0)
    80005c86:	08054b63          	bltz	a0,80005d1c <sys_pipe+0xe2>
    80005c8a:	fc843503          	ld	a0,-56(s0)
    80005c8e:	fffff097          	auipc	ra,0xfffff
    80005c92:	4cc080e7          	jalr	1228(ra) # 8000515a <fdalloc>
    80005c96:	fca42023          	sw	a0,-64(s0)
    80005c9a:	06054863          	bltz	a0,80005d0a <sys_pipe+0xd0>
      p->ofile[fd0] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  if(copyout(p->pagetable, fdarray, (char*)&fd0, sizeof(fd0)) < 0 ||
    80005c9e:	4691                	li	a3,4
    80005ca0:	fc440613          	addi	a2,s0,-60
    80005ca4:	fd843583          	ld	a1,-40(s0)
    80005ca8:	68a8                	ld	a0,80(s1)
    80005caa:	ffffc097          	auipc	ra,0xffffc
    80005cae:	a38080e7          	jalr	-1480(ra) # 800016e2 <copyout>
    80005cb2:	02054063          	bltz	a0,80005cd2 <sys_pipe+0x98>
     copyout(p->pagetable, fdarray+sizeof(fd0), (char *)&fd1, sizeof(fd1)) < 0){
    80005cb6:	4691                	li	a3,4
    80005cb8:	fc040613          	addi	a2,s0,-64
    80005cbc:	fd843583          	ld	a1,-40(s0)
    80005cc0:	0591                	addi	a1,a1,4
    80005cc2:	68a8                	ld	a0,80(s1)
    80005cc4:	ffffc097          	auipc	ra,0xffffc
    80005cc8:	a1e080e7          	jalr	-1506(ra) # 800016e2 <copyout>
    p->ofile[fd1] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  return 0;
    80005ccc:	4781                	li	a5,0
  if(copyout(p->pagetable, fdarray, (char*)&fd0, sizeof(fd0)) < 0 ||
    80005cce:	06055463          	bgez	a0,80005d36 <sys_pipe+0xfc>
    p->ofile[fd0] = 0;
    80005cd2:	fc442783          	lw	a5,-60(s0)
    80005cd6:	07e9                	addi	a5,a5,26
    80005cd8:	078e                	slli	a5,a5,0x3
    80005cda:	97a6                	add	a5,a5,s1
    80005cdc:	0007b023          	sd	zero,0(a5)
    p->ofile[fd1] = 0;
    80005ce0:	fc042783          	lw	a5,-64(s0)
    80005ce4:	07e9                	addi	a5,a5,26
    80005ce6:	078e                	slli	a5,a5,0x3
    80005ce8:	94be                	add	s1,s1,a5
    80005cea:	0004b023          	sd	zero,0(s1)
    fileclose(rf);
    80005cee:	fd043503          	ld	a0,-48(s0)
    80005cf2:	fffff097          	auipc	ra,0xfffff
    80005cf6:	954080e7          	jalr	-1708(ra) # 80004646 <fileclose>
    fileclose(wf);
    80005cfa:	fc843503          	ld	a0,-56(s0)
    80005cfe:	fffff097          	auipc	ra,0xfffff
    80005d02:	948080e7          	jalr	-1720(ra) # 80004646 <fileclose>
    return -1;
    80005d06:	57fd                	li	a5,-1
    80005d08:	a03d                	j	80005d36 <sys_pipe+0xfc>
    if(fd0 >= 0)
    80005d0a:	fc442783          	lw	a5,-60(s0)
    80005d0e:	0007c763          	bltz	a5,80005d1c <sys_pipe+0xe2>
      p->ofile[fd0] = 0;
    80005d12:	07e9                	addi	a5,a5,26
    80005d14:	078e                	slli	a5,a5,0x3
    80005d16:	97a6                	add	a5,a5,s1
    80005d18:	0007b023          	sd	zero,0(a5)
    fileclose(rf);
    80005d1c:	fd043503          	ld	a0,-48(s0)
    80005d20:	fffff097          	auipc	ra,0xfffff
    80005d24:	926080e7          	jalr	-1754(ra) # 80004646 <fileclose>
    fileclose(wf);
    80005d28:	fc843503          	ld	a0,-56(s0)
    80005d2c:	fffff097          	auipc	ra,0xfffff
    80005d30:	91a080e7          	jalr	-1766(ra) # 80004646 <fileclose>
    return -1;
    80005d34:	57fd                	li	a5,-1
}
    80005d36:	853e                	mv	a0,a5
    80005d38:	70e2                	ld	ra,56(sp)
    80005d3a:	7442                	ld	s0,48(sp)
    80005d3c:	74a2                	ld	s1,40(sp)
    80005d3e:	6121                	addi	sp,sp,64
    80005d40:	8082                	ret
	...

0000000080005d50 <kernelvec>:
    80005d50:	7111                	addi	sp,sp,-256
    80005d52:	e006                	sd	ra,0(sp)
    80005d54:	e40a                	sd	sp,8(sp)
    80005d56:	e80e                	sd	gp,16(sp)
    80005d58:	ec12                	sd	tp,24(sp)
    80005d5a:	f016                	sd	t0,32(sp)
    80005d5c:	f41a                	sd	t1,40(sp)
    80005d5e:	f81e                	sd	t2,48(sp)
    80005d60:	fc22                	sd	s0,56(sp)
    80005d62:	e0a6                	sd	s1,64(sp)
    80005d64:	e4aa                	sd	a0,72(sp)
    80005d66:	e8ae                	sd	a1,80(sp)
    80005d68:	ecb2                	sd	a2,88(sp)
    80005d6a:	f0b6                	sd	a3,96(sp)
    80005d6c:	f4ba                	sd	a4,104(sp)
    80005d6e:	f8be                	sd	a5,112(sp)
    80005d70:	fcc2                	sd	a6,120(sp)
    80005d72:	e146                	sd	a7,128(sp)
    80005d74:	e54a                	sd	s2,136(sp)
    80005d76:	e94e                	sd	s3,144(sp)
    80005d78:	ed52                	sd	s4,152(sp)
    80005d7a:	f156                	sd	s5,160(sp)
    80005d7c:	f55a                	sd	s6,168(sp)
    80005d7e:	f95e                	sd	s7,176(sp)
    80005d80:	fd62                	sd	s8,184(sp)
    80005d82:	e1e6                	sd	s9,192(sp)
    80005d84:	e5ea                	sd	s10,200(sp)
    80005d86:	e9ee                	sd	s11,208(sp)
    80005d88:	edf2                	sd	t3,216(sp)
    80005d8a:	f1f6                	sd	t4,224(sp)
    80005d8c:	f5fa                	sd	t5,232(sp)
    80005d8e:	f9fe                	sd	t6,240(sp)
    80005d90:	c09fc0ef          	jal	80002998 <kerneltrap>
    80005d94:	6082                	ld	ra,0(sp)
    80005d96:	6122                	ld	sp,8(sp)
    80005d98:	61c2                	ld	gp,16(sp)
    80005d9a:	7282                	ld	t0,32(sp)
    80005d9c:	7322                	ld	t1,40(sp)
    80005d9e:	73c2                	ld	t2,48(sp)
    80005da0:	7462                	ld	s0,56(sp)
    80005da2:	6486                	ld	s1,64(sp)
    80005da4:	6526                	ld	a0,72(sp)
    80005da6:	65c6                	ld	a1,80(sp)
    80005da8:	6666                	ld	a2,88(sp)
    80005daa:	7686                	ld	a3,96(sp)
    80005dac:	7726                	ld	a4,104(sp)
    80005dae:	77c6                	ld	a5,112(sp)
    80005db0:	7866                	ld	a6,120(sp)
    80005db2:	688a                	ld	a7,128(sp)
    80005db4:	692a                	ld	s2,136(sp)
    80005db6:	69ca                	ld	s3,144(sp)
    80005db8:	6a6a                	ld	s4,152(sp)
    80005dba:	7a8a                	ld	s5,160(sp)
    80005dbc:	7b2a                	ld	s6,168(sp)
    80005dbe:	7bca                	ld	s7,176(sp)
    80005dc0:	7c6a                	ld	s8,184(sp)
    80005dc2:	6c8e                	ld	s9,192(sp)
    80005dc4:	6d2e                	ld	s10,200(sp)
    80005dc6:	6dce                	ld	s11,208(sp)
    80005dc8:	6e6e                	ld	t3,216(sp)
    80005dca:	7e8e                	ld	t4,224(sp)
    80005dcc:	7f2e                	ld	t5,232(sp)
    80005dce:	7fce                	ld	t6,240(sp)
    80005dd0:	6111                	addi	sp,sp,256
    80005dd2:	10200073          	sret
    80005dd6:	00000013          	nop
    80005dda:	00000013          	nop
    80005dde:	0001                	nop

0000000080005de0 <timervec>:
    80005de0:	34051573          	csrrw	a0,mscratch,a0
    80005de4:	e10c                	sd	a1,0(a0)
    80005de6:	e510                	sd	a2,8(a0)
    80005de8:	e914                	sd	a3,16(a0)
    80005dea:	6d0c                	ld	a1,24(a0)
    80005dec:	7110                	ld	a2,32(a0)
    80005dee:	6194                	ld	a3,0(a1)
    80005df0:	96b2                	add	a3,a3,a2
    80005df2:	e194                	sd	a3,0(a1)
    80005df4:	4589                	li	a1,2
    80005df6:	14459073          	csrw	sip,a1
    80005dfa:	6914                	ld	a3,16(a0)
    80005dfc:	6510                	ld	a2,8(a0)
    80005dfe:	610c                	ld	a1,0(a0)
    80005e00:	34051573          	csrrw	a0,mscratch,a0
    80005e04:	30200073          	mret
	...

0000000080005e0a <plicinit>:
// the riscv Platform Level Interrupt Controller (PLIC).
//

void
plicinit(void)
{
    80005e0a:	1141                	addi	sp,sp,-16
    80005e0c:	e422                	sd	s0,8(sp)
    80005e0e:	0800                	addi	s0,sp,16
  // set desired IRQ priorities non-zero (otherwise disabled).
  *(uint32*)(PLIC + UART0_IRQ*4) = 1;
    80005e10:	0c0007b7          	lui	a5,0xc000
    80005e14:	4705                	li	a4,1
    80005e16:	d798                	sw	a4,40(a5)
  *(uint32*)(PLIC + VIRTIO0_IRQ*4) = 1;
    80005e18:	0c0007b7          	lui	a5,0xc000
    80005e1c:	c3d8                	sw	a4,4(a5)
}
    80005e1e:	6422                	ld	s0,8(sp)
    80005e20:	0141                	addi	sp,sp,16
    80005e22:	8082                	ret

0000000080005e24 <plicinithart>:

void
plicinithart(void)
{
    80005e24:	1141                	addi	sp,sp,-16
    80005e26:	e406                	sd	ra,8(sp)
    80005e28:	e022                	sd	s0,0(sp)
    80005e2a:	0800                	addi	s0,sp,16
  int hart = cpuid();
    80005e2c:	ffffc097          	auipc	ra,0xffffc
    80005e30:	bf2080e7          	jalr	-1038(ra) # 80001a1e <cpuid>
  
  // set enable bits for this hart's S-mode
  // for the uart and virtio disk.
  *(uint32*)PLIC_SENABLE(hart) = (1 << UART0_IRQ) | (1 << VIRTIO0_IRQ);
    80005e34:	0085171b          	slliw	a4,a0,0x8
    80005e38:	0c0027b7          	lui	a5,0xc002
    80005e3c:	97ba                	add	a5,a5,a4
    80005e3e:	40200713          	li	a4,1026
    80005e42:	08e7a023          	sw	a4,128(a5) # c002080 <_entry-0x73ffdf80>

  // set this hart's S-mode priority threshold to 0.
  *(uint32*)PLIC_SPRIORITY(hart) = 0;
    80005e46:	00d5151b          	slliw	a0,a0,0xd
    80005e4a:	0c2017b7          	lui	a5,0xc201
    80005e4e:	97aa                	add	a5,a5,a0
    80005e50:	0007a023          	sw	zero,0(a5) # c201000 <_entry-0x73dff000>
}
    80005e54:	60a2                	ld	ra,8(sp)
    80005e56:	6402                	ld	s0,0(sp)
    80005e58:	0141                	addi	sp,sp,16
    80005e5a:	8082                	ret

0000000080005e5c <plic_claim>:

// ask the PLIC what interrupt we should serve.
int
plic_claim(void)
{
    80005e5c:	1141                	addi	sp,sp,-16
    80005e5e:	e406                	sd	ra,8(sp)
    80005e60:	e022                	sd	s0,0(sp)
    80005e62:	0800                	addi	s0,sp,16
  int hart = cpuid();
    80005e64:	ffffc097          	auipc	ra,0xffffc
    80005e68:	bba080e7          	jalr	-1094(ra) # 80001a1e <cpuid>
  int irq = *(uint32*)PLIC_SCLAIM(hart);
    80005e6c:	00d5151b          	slliw	a0,a0,0xd
    80005e70:	0c2017b7          	lui	a5,0xc201
    80005e74:	97aa                	add	a5,a5,a0
  return irq;
}
    80005e76:	43c8                	lw	a0,4(a5)
    80005e78:	60a2                	ld	ra,8(sp)
    80005e7a:	6402                	ld	s0,0(sp)
    80005e7c:	0141                	addi	sp,sp,16
    80005e7e:	8082                	ret

0000000080005e80 <plic_complete>:

// tell the PLIC we've served this IRQ.
void
plic_complete(int irq)
{
    80005e80:	1101                	addi	sp,sp,-32
    80005e82:	ec06                	sd	ra,24(sp)
    80005e84:	e822                	sd	s0,16(sp)
    80005e86:	e426                	sd	s1,8(sp)
    80005e88:	1000                	addi	s0,sp,32
    80005e8a:	84aa                	mv	s1,a0
  int hart = cpuid();
    80005e8c:	ffffc097          	auipc	ra,0xffffc
    80005e90:	b92080e7          	jalr	-1134(ra) # 80001a1e <cpuid>
  *(uint32*)PLIC_SCLAIM(hart) = irq;
    80005e94:	00d5151b          	slliw	a0,a0,0xd
    80005e98:	0c2017b7          	lui	a5,0xc201
    80005e9c:	97aa                	add	a5,a5,a0
    80005e9e:	c3c4                	sw	s1,4(a5)
}
    80005ea0:	60e2                	ld	ra,24(sp)
    80005ea2:	6442                	ld	s0,16(sp)
    80005ea4:	64a2                	ld	s1,8(sp)
    80005ea6:	6105                	addi	sp,sp,32
    80005ea8:	8082                	ret

0000000080005eaa <free_desc>:
}

// mark a descriptor as free.
static void
free_desc(int i)
{
    80005eaa:	1141                	addi	sp,sp,-16
    80005eac:	e406                	sd	ra,8(sp)
    80005eae:	e022                	sd	s0,0(sp)
    80005eb0:	0800                	addi	s0,sp,16
  if(i >= NUM)
    80005eb2:	479d                	li	a5,7
    80005eb4:	04a7cc63          	blt	a5,a0,80005f0c <free_desc+0x62>
    panic("free_desc 1");
  if(disk.free[i])
    80005eb8:	0001c797          	auipc	a5,0x1c
    80005ebc:	dd878793          	addi	a5,a5,-552 # 80021c90 <disk>
    80005ec0:	97aa                	add	a5,a5,a0
    80005ec2:	0187c783          	lbu	a5,24(a5)
    80005ec6:	ebb9                	bnez	a5,80005f1c <free_desc+0x72>
    panic("free_desc 2");
  disk.desc[i].addr = 0;
    80005ec8:	00451693          	slli	a3,a0,0x4
    80005ecc:	0001c797          	auipc	a5,0x1c
    80005ed0:	dc478793          	addi	a5,a5,-572 # 80021c90 <disk>
    80005ed4:	6398                	ld	a4,0(a5)
    80005ed6:	9736                	add	a4,a4,a3
    80005ed8:	00073023          	sd	zero,0(a4)
  disk.desc[i].len = 0;
    80005edc:	6398                	ld	a4,0(a5)
    80005ede:	9736                	add	a4,a4,a3
    80005ee0:	00072423          	sw	zero,8(a4)
  disk.desc[i].flags = 0;
    80005ee4:	00071623          	sh	zero,12(a4)
  disk.desc[i].next = 0;
    80005ee8:	00071723          	sh	zero,14(a4)
  disk.free[i] = 1;
    80005eec:	97aa                	add	a5,a5,a0
    80005eee:	4705                	li	a4,1
    80005ef0:	00e78c23          	sb	a4,24(a5)
  wakeup(&disk.free[0]);
    80005ef4:	0001c517          	auipc	a0,0x1c
    80005ef8:	db450513          	addi	a0,a0,-588 # 80021ca8 <disk+0x18>
    80005efc:	ffffc097          	auipc	ra,0xffffc
    80005f00:	25c080e7          	jalr	604(ra) # 80002158 <wakeup>
}
    80005f04:	60a2                	ld	ra,8(sp)
    80005f06:	6402                	ld	s0,0(sp)
    80005f08:	0141                	addi	sp,sp,16
    80005f0a:	8082                	ret
    panic("free_desc 1");
    80005f0c:	00002517          	auipc	a0,0x2
    80005f10:	71c50513          	addi	a0,a0,1820 # 80008628 <etext+0x628>
    80005f14:	ffffa097          	auipc	ra,0xffffa
    80005f18:	64c080e7          	jalr	1612(ra) # 80000560 <panic>
    panic("free_desc 2");
    80005f1c:	00002517          	auipc	a0,0x2
    80005f20:	71c50513          	addi	a0,a0,1820 # 80008638 <etext+0x638>
    80005f24:	ffffa097          	auipc	ra,0xffffa
    80005f28:	63c080e7          	jalr	1596(ra) # 80000560 <panic>

0000000080005f2c <virtio_disk_init>:
{
    80005f2c:	1101                	addi	sp,sp,-32
    80005f2e:	ec06                	sd	ra,24(sp)
    80005f30:	e822                	sd	s0,16(sp)
    80005f32:	e426                	sd	s1,8(sp)
    80005f34:	e04a                	sd	s2,0(sp)
    80005f36:	1000                	addi	s0,sp,32
  initlock(&disk.vdisk_lock, "virtio_disk");
    80005f38:	00002597          	auipc	a1,0x2
    80005f3c:	71058593          	addi	a1,a1,1808 # 80008648 <etext+0x648>
    80005f40:	0001c517          	auipc	a0,0x1c
    80005f44:	e7850513          	addi	a0,a0,-392 # 80021db8 <disk+0x128>
    80005f48:	ffffb097          	auipc	ra,0xffffb
    80005f4c:	c60080e7          	jalr	-928(ra) # 80000ba8 <initlock>
  if(*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    80005f50:	100017b7          	lui	a5,0x10001
    80005f54:	4398                	lw	a4,0(a5)
    80005f56:	2701                	sext.w	a4,a4
    80005f58:	747277b7          	lui	a5,0x74727
    80005f5c:	97678793          	addi	a5,a5,-1674 # 74726976 <_entry-0xb8d968a>
    80005f60:	18f71c63          	bne	a4,a5,800060f8 <virtio_disk_init+0x1cc>
     *R(VIRTIO_MMIO_VERSION) != 2 ||
    80005f64:	100017b7          	lui	a5,0x10001
    80005f68:	0791                	addi	a5,a5,4 # 10001004 <_entry-0x6fffeffc>
    80005f6a:	439c                	lw	a5,0(a5)
    80005f6c:	2781                	sext.w	a5,a5
  if(*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    80005f6e:	4709                	li	a4,2
    80005f70:	18e79463          	bne	a5,a4,800060f8 <virtio_disk_init+0x1cc>
     *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80005f74:	100017b7          	lui	a5,0x10001
    80005f78:	07a1                	addi	a5,a5,8 # 10001008 <_entry-0x6fffeff8>
    80005f7a:	439c                	lw	a5,0(a5)
    80005f7c:	2781                	sext.w	a5,a5
     *R(VIRTIO_MMIO_VERSION) != 2 ||
    80005f7e:	16e79d63          	bne	a5,a4,800060f8 <virtio_disk_init+0x1cc>
     *R(VIRTIO_MMIO_VENDOR_ID) != 0x554d4551){
    80005f82:	100017b7          	lui	a5,0x10001
    80005f86:	47d8                	lw	a4,12(a5)
    80005f88:	2701                	sext.w	a4,a4
     *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80005f8a:	554d47b7          	lui	a5,0x554d4
    80005f8e:	55178793          	addi	a5,a5,1361 # 554d4551 <_entry-0x2ab2baaf>
    80005f92:	16f71363          	bne	a4,a5,800060f8 <virtio_disk_init+0x1cc>
  *R(VIRTIO_MMIO_STATUS) = status;
    80005f96:	100017b7          	lui	a5,0x10001
    80005f9a:	0607a823          	sw	zero,112(a5) # 10001070 <_entry-0x6fffef90>
  *R(VIRTIO_MMIO_STATUS) = status;
    80005f9e:	4705                	li	a4,1
    80005fa0:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005fa2:	470d                	li	a4,3
    80005fa4:	dbb8                	sw	a4,112(a5)
  uint64 features = *R(VIRTIO_MMIO_DEVICE_FEATURES);
    80005fa6:	10001737          	lui	a4,0x10001
    80005faa:	4b14                	lw	a3,16(a4)
  features &= ~(1 << VIRTIO_RING_F_INDIRECT_DESC);
    80005fac:	c7ffe737          	lui	a4,0xc7ffe
    80005fb0:	75f70713          	addi	a4,a4,1887 # ffffffffc7ffe75f <end+0xffffffff47fdc18f>
  *R(VIRTIO_MMIO_DRIVER_FEATURES) = features;
    80005fb4:	8ef9                	and	a3,a3,a4
    80005fb6:	10001737          	lui	a4,0x10001
    80005fba:	d314                	sw	a3,32(a4)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005fbc:	472d                	li	a4,11
    80005fbe:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005fc0:	07078793          	addi	a5,a5,112
  status = *R(VIRTIO_MMIO_STATUS);
    80005fc4:	439c                	lw	a5,0(a5)
    80005fc6:	0007891b          	sext.w	s2,a5
  if(!(status & VIRTIO_CONFIG_S_FEATURES_OK))
    80005fca:	8ba1                	andi	a5,a5,8
    80005fcc:	12078e63          	beqz	a5,80006108 <virtio_disk_init+0x1dc>
  *R(VIRTIO_MMIO_QUEUE_SEL) = 0;
    80005fd0:	100017b7          	lui	a5,0x10001
    80005fd4:	0207a823          	sw	zero,48(a5) # 10001030 <_entry-0x6fffefd0>
  if(*R(VIRTIO_MMIO_QUEUE_READY))
    80005fd8:	100017b7          	lui	a5,0x10001
    80005fdc:	04478793          	addi	a5,a5,68 # 10001044 <_entry-0x6fffefbc>
    80005fe0:	439c                	lw	a5,0(a5)
    80005fe2:	2781                	sext.w	a5,a5
    80005fe4:	12079a63          	bnez	a5,80006118 <virtio_disk_init+0x1ec>
  uint32 max = *R(VIRTIO_MMIO_QUEUE_NUM_MAX);
    80005fe8:	100017b7          	lui	a5,0x10001
    80005fec:	03478793          	addi	a5,a5,52 # 10001034 <_entry-0x6fffefcc>
    80005ff0:	439c                	lw	a5,0(a5)
    80005ff2:	2781                	sext.w	a5,a5
  if(max == 0)
    80005ff4:	12078a63          	beqz	a5,80006128 <virtio_disk_init+0x1fc>
  if(max < NUM)
    80005ff8:	471d                	li	a4,7
    80005ffa:	12f77f63          	bgeu	a4,a5,80006138 <virtio_disk_init+0x20c>
  disk.desc = kalloc();
    80005ffe:	ffffb097          	auipc	ra,0xffffb
    80006002:	b4a080e7          	jalr	-1206(ra) # 80000b48 <kalloc>
    80006006:	0001c497          	auipc	s1,0x1c
    8000600a:	c8a48493          	addi	s1,s1,-886 # 80021c90 <disk>
    8000600e:	e088                	sd	a0,0(s1)
  disk.avail = kalloc();
    80006010:	ffffb097          	auipc	ra,0xffffb
    80006014:	b38080e7          	jalr	-1224(ra) # 80000b48 <kalloc>
    80006018:	e488                	sd	a0,8(s1)
  disk.used = kalloc();
    8000601a:	ffffb097          	auipc	ra,0xffffb
    8000601e:	b2e080e7          	jalr	-1234(ra) # 80000b48 <kalloc>
    80006022:	87aa                	mv	a5,a0
    80006024:	e888                	sd	a0,16(s1)
  if(!disk.desc || !disk.avail || !disk.used)
    80006026:	6088                	ld	a0,0(s1)
    80006028:	12050063          	beqz	a0,80006148 <virtio_disk_init+0x21c>
    8000602c:	0001c717          	auipc	a4,0x1c
    80006030:	c6c73703          	ld	a4,-916(a4) # 80021c98 <disk+0x8>
    80006034:	10070a63          	beqz	a4,80006148 <virtio_disk_init+0x21c>
    80006038:	10078863          	beqz	a5,80006148 <virtio_disk_init+0x21c>
  memset(disk.desc, 0, PGSIZE);
    8000603c:	6605                	lui	a2,0x1
    8000603e:	4581                	li	a1,0
    80006040:	ffffb097          	auipc	ra,0xffffb
    80006044:	cf4080e7          	jalr	-780(ra) # 80000d34 <memset>
  memset(disk.avail, 0, PGSIZE);
    80006048:	0001c497          	auipc	s1,0x1c
    8000604c:	c4848493          	addi	s1,s1,-952 # 80021c90 <disk>
    80006050:	6605                	lui	a2,0x1
    80006052:	4581                	li	a1,0
    80006054:	6488                	ld	a0,8(s1)
    80006056:	ffffb097          	auipc	ra,0xffffb
    8000605a:	cde080e7          	jalr	-802(ra) # 80000d34 <memset>
  memset(disk.used, 0, PGSIZE);
    8000605e:	6605                	lui	a2,0x1
    80006060:	4581                	li	a1,0
    80006062:	6888                	ld	a0,16(s1)
    80006064:	ffffb097          	auipc	ra,0xffffb
    80006068:	cd0080e7          	jalr	-816(ra) # 80000d34 <memset>
  *R(VIRTIO_MMIO_QUEUE_NUM) = NUM;
    8000606c:	100017b7          	lui	a5,0x10001
    80006070:	4721                	li	a4,8
    80006072:	df98                	sw	a4,56(a5)
  *R(VIRTIO_MMIO_QUEUE_DESC_LOW) = (uint64)disk.desc;
    80006074:	4098                	lw	a4,0(s1)
    80006076:	100017b7          	lui	a5,0x10001
    8000607a:	08e7a023          	sw	a4,128(a5) # 10001080 <_entry-0x6fffef80>
  *R(VIRTIO_MMIO_QUEUE_DESC_HIGH) = (uint64)disk.desc >> 32;
    8000607e:	40d8                	lw	a4,4(s1)
    80006080:	100017b7          	lui	a5,0x10001
    80006084:	08e7a223          	sw	a4,132(a5) # 10001084 <_entry-0x6fffef7c>
  *R(VIRTIO_MMIO_DRIVER_DESC_LOW) = (uint64)disk.avail;
    80006088:	649c                	ld	a5,8(s1)
    8000608a:	0007869b          	sext.w	a3,a5
    8000608e:	10001737          	lui	a4,0x10001
    80006092:	08d72823          	sw	a3,144(a4) # 10001090 <_entry-0x6fffef70>
  *R(VIRTIO_MMIO_DRIVER_DESC_HIGH) = (uint64)disk.avail >> 32;
    80006096:	9781                	srai	a5,a5,0x20
    80006098:	10001737          	lui	a4,0x10001
    8000609c:	08f72a23          	sw	a5,148(a4) # 10001094 <_entry-0x6fffef6c>
  *R(VIRTIO_MMIO_DEVICE_DESC_LOW) = (uint64)disk.used;
    800060a0:	689c                	ld	a5,16(s1)
    800060a2:	0007869b          	sext.w	a3,a5
    800060a6:	10001737          	lui	a4,0x10001
    800060aa:	0ad72023          	sw	a3,160(a4) # 100010a0 <_entry-0x6fffef60>
  *R(VIRTIO_MMIO_DEVICE_DESC_HIGH) = (uint64)disk.used >> 32;
    800060ae:	9781                	srai	a5,a5,0x20
    800060b0:	10001737          	lui	a4,0x10001
    800060b4:	0af72223          	sw	a5,164(a4) # 100010a4 <_entry-0x6fffef5c>
  *R(VIRTIO_MMIO_QUEUE_READY) = 0x1;
    800060b8:	10001737          	lui	a4,0x10001
    800060bc:	4785                	li	a5,1
    800060be:	c37c                	sw	a5,68(a4)
    disk.free[i] = 1;
    800060c0:	00f48c23          	sb	a5,24(s1)
    800060c4:	00f48ca3          	sb	a5,25(s1)
    800060c8:	00f48d23          	sb	a5,26(s1)
    800060cc:	00f48da3          	sb	a5,27(s1)
    800060d0:	00f48e23          	sb	a5,28(s1)
    800060d4:	00f48ea3          	sb	a5,29(s1)
    800060d8:	00f48f23          	sb	a5,30(s1)
    800060dc:	00f48fa3          	sb	a5,31(s1)
  status |= VIRTIO_CONFIG_S_DRIVER_OK;
    800060e0:	00496913          	ori	s2,s2,4
  *R(VIRTIO_MMIO_STATUS) = status;
    800060e4:	100017b7          	lui	a5,0x10001
    800060e8:	0727a823          	sw	s2,112(a5) # 10001070 <_entry-0x6fffef90>
}
    800060ec:	60e2                	ld	ra,24(sp)
    800060ee:	6442                	ld	s0,16(sp)
    800060f0:	64a2                	ld	s1,8(sp)
    800060f2:	6902                	ld	s2,0(sp)
    800060f4:	6105                	addi	sp,sp,32
    800060f6:	8082                	ret
    panic("could not find virtio disk");
    800060f8:	00002517          	auipc	a0,0x2
    800060fc:	56050513          	addi	a0,a0,1376 # 80008658 <etext+0x658>
    80006100:	ffffa097          	auipc	ra,0xffffa
    80006104:	460080e7          	jalr	1120(ra) # 80000560 <panic>
    panic("virtio disk FEATURES_OK unset");
    80006108:	00002517          	auipc	a0,0x2
    8000610c:	57050513          	addi	a0,a0,1392 # 80008678 <etext+0x678>
    80006110:	ffffa097          	auipc	ra,0xffffa
    80006114:	450080e7          	jalr	1104(ra) # 80000560 <panic>
    panic("virtio disk should not be ready");
    80006118:	00002517          	auipc	a0,0x2
    8000611c:	58050513          	addi	a0,a0,1408 # 80008698 <etext+0x698>
    80006120:	ffffa097          	auipc	ra,0xffffa
    80006124:	440080e7          	jalr	1088(ra) # 80000560 <panic>
    panic("virtio disk has no queue 0");
    80006128:	00002517          	auipc	a0,0x2
    8000612c:	59050513          	addi	a0,a0,1424 # 800086b8 <etext+0x6b8>
    80006130:	ffffa097          	auipc	ra,0xffffa
    80006134:	430080e7          	jalr	1072(ra) # 80000560 <panic>
    panic("virtio disk max queue too short");
    80006138:	00002517          	auipc	a0,0x2
    8000613c:	5a050513          	addi	a0,a0,1440 # 800086d8 <etext+0x6d8>
    80006140:	ffffa097          	auipc	ra,0xffffa
    80006144:	420080e7          	jalr	1056(ra) # 80000560 <panic>
    panic("virtio disk kalloc");
    80006148:	00002517          	auipc	a0,0x2
    8000614c:	5b050513          	addi	a0,a0,1456 # 800086f8 <etext+0x6f8>
    80006150:	ffffa097          	auipc	ra,0xffffa
    80006154:	410080e7          	jalr	1040(ra) # 80000560 <panic>

0000000080006158 <virtio_disk_rw>:
  return 0;
}

void
virtio_disk_rw(struct buf *b, int write)
{
    80006158:	7159                	addi	sp,sp,-112
    8000615a:	f486                	sd	ra,104(sp)
    8000615c:	f0a2                	sd	s0,96(sp)
    8000615e:	eca6                	sd	s1,88(sp)
    80006160:	e8ca                	sd	s2,80(sp)
    80006162:	e4ce                	sd	s3,72(sp)
    80006164:	e0d2                	sd	s4,64(sp)
    80006166:	fc56                	sd	s5,56(sp)
    80006168:	f85a                	sd	s6,48(sp)
    8000616a:	f45e                	sd	s7,40(sp)
    8000616c:	f062                	sd	s8,32(sp)
    8000616e:	ec66                	sd	s9,24(sp)
    80006170:	1880                	addi	s0,sp,112
    80006172:	8a2a                	mv	s4,a0
    80006174:	8bae                	mv	s7,a1
  uint64 sector = b->blockno * (BSIZE / 512);
    80006176:	00c52c83          	lw	s9,12(a0)
    8000617a:	001c9c9b          	slliw	s9,s9,0x1
    8000617e:	1c82                	slli	s9,s9,0x20
    80006180:	020cdc93          	srli	s9,s9,0x20

  acquire(&disk.vdisk_lock);
    80006184:	0001c517          	auipc	a0,0x1c
    80006188:	c3450513          	addi	a0,a0,-972 # 80021db8 <disk+0x128>
    8000618c:	ffffb097          	auipc	ra,0xffffb
    80006190:	aac080e7          	jalr	-1364(ra) # 80000c38 <acquire>
  for(int i = 0; i < 3; i++){
    80006194:	4981                	li	s3,0
  for(int i = 0; i < NUM; i++){
    80006196:	44a1                	li	s1,8
      disk.free[i] = 0;
    80006198:	0001cb17          	auipc	s6,0x1c
    8000619c:	af8b0b13          	addi	s6,s6,-1288 # 80021c90 <disk>
  for(int i = 0; i < 3; i++){
    800061a0:	4a8d                	li	s5,3
  int idx[3];
  while(1){
    if(alloc3_desc(idx) == 0) {
      break;
    }
    sleep(&disk.free[0], &disk.vdisk_lock);
    800061a2:	0001cc17          	auipc	s8,0x1c
    800061a6:	c16c0c13          	addi	s8,s8,-1002 # 80021db8 <disk+0x128>
    800061aa:	a0ad                	j	80006214 <virtio_disk_rw+0xbc>
      disk.free[i] = 0;
    800061ac:	00fb0733          	add	a4,s6,a5
    800061b0:	00070c23          	sb	zero,24(a4) # 10001018 <_entry-0x6fffefe8>
    idx[i] = alloc_desc();
    800061b4:	c19c                	sw	a5,0(a1)
    if(idx[i] < 0){
    800061b6:	0207c563          	bltz	a5,800061e0 <virtio_disk_rw+0x88>
  for(int i = 0; i < 3; i++){
    800061ba:	2905                	addiw	s2,s2,1
    800061bc:	0611                	addi	a2,a2,4 # 1004 <_entry-0x7fffeffc>
    800061be:	05590f63          	beq	s2,s5,8000621c <virtio_disk_rw+0xc4>
    idx[i] = alloc_desc();
    800061c2:	85b2                	mv	a1,a2
  for(int i = 0; i < NUM; i++){
    800061c4:	0001c717          	auipc	a4,0x1c
    800061c8:	acc70713          	addi	a4,a4,-1332 # 80021c90 <disk>
    800061cc:	87ce                	mv	a5,s3
    if(disk.free[i]){
    800061ce:	01874683          	lbu	a3,24(a4)
    800061d2:	fee9                	bnez	a3,800061ac <virtio_disk_rw+0x54>
  for(int i = 0; i < NUM; i++){
    800061d4:	2785                	addiw	a5,a5,1
    800061d6:	0705                	addi	a4,a4,1
    800061d8:	fe979be3          	bne	a5,s1,800061ce <virtio_disk_rw+0x76>
    idx[i] = alloc_desc();
    800061dc:	57fd                	li	a5,-1
    800061de:	c19c                	sw	a5,0(a1)
      for(int j = 0; j < i; j++)
    800061e0:	03205163          	blez	s2,80006202 <virtio_disk_rw+0xaa>
        free_desc(idx[j]);
    800061e4:	f9042503          	lw	a0,-112(s0)
    800061e8:	00000097          	auipc	ra,0x0
    800061ec:	cc2080e7          	jalr	-830(ra) # 80005eaa <free_desc>
      for(int j = 0; j < i; j++)
    800061f0:	4785                	li	a5,1
    800061f2:	0127d863          	bge	a5,s2,80006202 <virtio_disk_rw+0xaa>
        free_desc(idx[j]);
    800061f6:	f9442503          	lw	a0,-108(s0)
    800061fa:	00000097          	auipc	ra,0x0
    800061fe:	cb0080e7          	jalr	-848(ra) # 80005eaa <free_desc>
    sleep(&disk.free[0], &disk.vdisk_lock);
    80006202:	85e2                	mv	a1,s8
    80006204:	0001c517          	auipc	a0,0x1c
    80006208:	aa450513          	addi	a0,a0,-1372 # 80021ca8 <disk+0x18>
    8000620c:	ffffc097          	auipc	ra,0xffffc
    80006210:	ee8080e7          	jalr	-280(ra) # 800020f4 <sleep>
  for(int i = 0; i < 3; i++){
    80006214:	f9040613          	addi	a2,s0,-112
    80006218:	894e                	mv	s2,s3
    8000621a:	b765                	j	800061c2 <virtio_disk_rw+0x6a>
  }

  // format the three descriptors.
  // qemu's virtio-blk.c reads them.

  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    8000621c:	f9042503          	lw	a0,-112(s0)
    80006220:	00451693          	slli	a3,a0,0x4

  if(write)
    80006224:	0001c797          	auipc	a5,0x1c
    80006228:	a6c78793          	addi	a5,a5,-1428 # 80021c90 <disk>
    8000622c:	00a50713          	addi	a4,a0,10
    80006230:	0712                	slli	a4,a4,0x4
    80006232:	973e                	add	a4,a4,a5
    80006234:	01703633          	snez	a2,s7
    80006238:	c710                	sw	a2,8(a4)
    buf0->type = VIRTIO_BLK_T_OUT; // write the disk
  else
    buf0->type = VIRTIO_BLK_T_IN; // read the disk
  buf0->reserved = 0;
    8000623a:	00072623          	sw	zero,12(a4)
  buf0->sector = sector;
    8000623e:	01973823          	sd	s9,16(a4)

  disk.desc[idx[0]].addr = (uint64) buf0;
    80006242:	6398                	ld	a4,0(a5)
    80006244:	9736                	add	a4,a4,a3
  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    80006246:	0a868613          	addi	a2,a3,168
    8000624a:	963e                	add	a2,a2,a5
  disk.desc[idx[0]].addr = (uint64) buf0;
    8000624c:	e310                	sd	a2,0(a4)
  disk.desc[idx[0]].len = sizeof(struct virtio_blk_req);
    8000624e:	6390                	ld	a2,0(a5)
    80006250:	00d605b3          	add	a1,a2,a3
    80006254:	4741                	li	a4,16
    80006256:	c598                	sw	a4,8(a1)
  disk.desc[idx[0]].flags = VRING_DESC_F_NEXT;
    80006258:	4805                	li	a6,1
    8000625a:	01059623          	sh	a6,12(a1)
  disk.desc[idx[0]].next = idx[1];
    8000625e:	f9442703          	lw	a4,-108(s0)
    80006262:	00e59723          	sh	a4,14(a1)

  disk.desc[idx[1]].addr = (uint64) b->data;
    80006266:	0712                	slli	a4,a4,0x4
    80006268:	963a                	add	a2,a2,a4
    8000626a:	058a0593          	addi	a1,s4,88
    8000626e:	e20c                	sd	a1,0(a2)
  disk.desc[idx[1]].len = BSIZE;
    80006270:	0007b883          	ld	a7,0(a5)
    80006274:	9746                	add	a4,a4,a7
    80006276:	40000613          	li	a2,1024
    8000627a:	c710                	sw	a2,8(a4)
  if(write)
    8000627c:	001bb613          	seqz	a2,s7
    80006280:	0016161b          	slliw	a2,a2,0x1
    disk.desc[idx[1]].flags = 0; // device reads b->data
  else
    disk.desc[idx[1]].flags = VRING_DESC_F_WRITE; // device writes b->data
  disk.desc[idx[1]].flags |= VRING_DESC_F_NEXT;
    80006284:	00166613          	ori	a2,a2,1
    80006288:	00c71623          	sh	a2,12(a4)
  disk.desc[idx[1]].next = idx[2];
    8000628c:	f9842583          	lw	a1,-104(s0)
    80006290:	00b71723          	sh	a1,14(a4)

  disk.info[idx[0]].status = 0xff; // device writes 0 on success
    80006294:	00250613          	addi	a2,a0,2
    80006298:	0612                	slli	a2,a2,0x4
    8000629a:	963e                	add	a2,a2,a5
    8000629c:	577d                	li	a4,-1
    8000629e:	00e60823          	sb	a4,16(a2)
  disk.desc[idx[2]].addr = (uint64) &disk.info[idx[0]].status;
    800062a2:	0592                	slli	a1,a1,0x4
    800062a4:	98ae                	add	a7,a7,a1
    800062a6:	03068713          	addi	a4,a3,48
    800062aa:	973e                	add	a4,a4,a5
    800062ac:	00e8b023          	sd	a4,0(a7)
  disk.desc[idx[2]].len = 1;
    800062b0:	6398                	ld	a4,0(a5)
    800062b2:	972e                	add	a4,a4,a1
    800062b4:	01072423          	sw	a6,8(a4)
  disk.desc[idx[2]].flags = VRING_DESC_F_WRITE; // device writes the status
    800062b8:	4689                	li	a3,2
    800062ba:	00d71623          	sh	a3,12(a4)
  disk.desc[idx[2]].next = 0;
    800062be:	00071723          	sh	zero,14(a4)

  // record struct buf for virtio_disk_intr().
  b->disk = 1;
    800062c2:	010a2223          	sw	a6,4(s4)
  disk.info[idx[0]].b = b;
    800062c6:	01463423          	sd	s4,8(a2)

  // tell the device the first index in our chain of descriptors.
  disk.avail->ring[disk.avail->idx % NUM] = idx[0];
    800062ca:	6794                	ld	a3,8(a5)
    800062cc:	0026d703          	lhu	a4,2(a3)
    800062d0:	8b1d                	andi	a4,a4,7
    800062d2:	0706                	slli	a4,a4,0x1
    800062d4:	96ba                	add	a3,a3,a4
    800062d6:	00a69223          	sh	a0,4(a3)

  __sync_synchronize();
    800062da:	0ff0000f          	fence

  // tell the device another avail ring entry is available.
  disk.avail->idx += 1; // not % NUM ...
    800062de:	6798                	ld	a4,8(a5)
    800062e0:	00275783          	lhu	a5,2(a4)
    800062e4:	2785                	addiw	a5,a5,1
    800062e6:	00f71123          	sh	a5,2(a4)

  __sync_synchronize();
    800062ea:	0ff0000f          	fence

  *R(VIRTIO_MMIO_QUEUE_NOTIFY) = 0; // value is queue number
    800062ee:	100017b7          	lui	a5,0x10001
    800062f2:	0407a823          	sw	zero,80(a5) # 10001050 <_entry-0x6fffefb0>

  // Wait for virtio_disk_intr() to say request has finished.
  while(b->disk == 1) {
    800062f6:	004a2783          	lw	a5,4(s4)
    sleep(b, &disk.vdisk_lock);
    800062fa:	0001c917          	auipc	s2,0x1c
    800062fe:	abe90913          	addi	s2,s2,-1346 # 80021db8 <disk+0x128>
  while(b->disk == 1) {
    80006302:	4485                	li	s1,1
    80006304:	01079c63          	bne	a5,a6,8000631c <virtio_disk_rw+0x1c4>
    sleep(b, &disk.vdisk_lock);
    80006308:	85ca                	mv	a1,s2
    8000630a:	8552                	mv	a0,s4
    8000630c:	ffffc097          	auipc	ra,0xffffc
    80006310:	de8080e7          	jalr	-536(ra) # 800020f4 <sleep>
  while(b->disk == 1) {
    80006314:	004a2783          	lw	a5,4(s4)
    80006318:	fe9788e3          	beq	a5,s1,80006308 <virtio_disk_rw+0x1b0>
  }

  disk.info[idx[0]].b = 0;
    8000631c:	f9042903          	lw	s2,-112(s0)
    80006320:	00290713          	addi	a4,s2,2
    80006324:	0712                	slli	a4,a4,0x4
    80006326:	0001c797          	auipc	a5,0x1c
    8000632a:	96a78793          	addi	a5,a5,-1686 # 80021c90 <disk>
    8000632e:	97ba                	add	a5,a5,a4
    80006330:	0007b423          	sd	zero,8(a5)
    int flag = disk.desc[i].flags;
    80006334:	0001c997          	auipc	s3,0x1c
    80006338:	95c98993          	addi	s3,s3,-1700 # 80021c90 <disk>
    8000633c:	00491713          	slli	a4,s2,0x4
    80006340:	0009b783          	ld	a5,0(s3)
    80006344:	97ba                	add	a5,a5,a4
    80006346:	00c7d483          	lhu	s1,12(a5)
    int nxt = disk.desc[i].next;
    8000634a:	854a                	mv	a0,s2
    8000634c:	00e7d903          	lhu	s2,14(a5)
    free_desc(i);
    80006350:	00000097          	auipc	ra,0x0
    80006354:	b5a080e7          	jalr	-1190(ra) # 80005eaa <free_desc>
    if(flag & VRING_DESC_F_NEXT)
    80006358:	8885                	andi	s1,s1,1
    8000635a:	f0ed                	bnez	s1,8000633c <virtio_disk_rw+0x1e4>
  free_chain(idx[0]);

  release(&disk.vdisk_lock);
    8000635c:	0001c517          	auipc	a0,0x1c
    80006360:	a5c50513          	addi	a0,a0,-1444 # 80021db8 <disk+0x128>
    80006364:	ffffb097          	auipc	ra,0xffffb
    80006368:	988080e7          	jalr	-1656(ra) # 80000cec <release>
}
    8000636c:	70a6                	ld	ra,104(sp)
    8000636e:	7406                	ld	s0,96(sp)
    80006370:	64e6                	ld	s1,88(sp)
    80006372:	6946                	ld	s2,80(sp)
    80006374:	69a6                	ld	s3,72(sp)
    80006376:	6a06                	ld	s4,64(sp)
    80006378:	7ae2                	ld	s5,56(sp)
    8000637a:	7b42                	ld	s6,48(sp)
    8000637c:	7ba2                	ld	s7,40(sp)
    8000637e:	7c02                	ld	s8,32(sp)
    80006380:	6ce2                	ld	s9,24(sp)
    80006382:	6165                	addi	sp,sp,112
    80006384:	8082                	ret

0000000080006386 <virtio_disk_intr>:

void
virtio_disk_intr()
{
    80006386:	1101                	addi	sp,sp,-32
    80006388:	ec06                	sd	ra,24(sp)
    8000638a:	e822                	sd	s0,16(sp)
    8000638c:	e426                	sd	s1,8(sp)
    8000638e:	1000                	addi	s0,sp,32
  acquire(&disk.vdisk_lock);
    80006390:	0001c497          	auipc	s1,0x1c
    80006394:	90048493          	addi	s1,s1,-1792 # 80021c90 <disk>
    80006398:	0001c517          	auipc	a0,0x1c
    8000639c:	a2050513          	addi	a0,a0,-1504 # 80021db8 <disk+0x128>
    800063a0:	ffffb097          	auipc	ra,0xffffb
    800063a4:	898080e7          	jalr	-1896(ra) # 80000c38 <acquire>
  // we've seen this interrupt, which the following line does.
  // this may race with the device writing new entries to
  // the "used" ring, in which case we may process the new
  // completion entries in this interrupt, and have nothing to do
  // in the next interrupt, which is harmless.
  *R(VIRTIO_MMIO_INTERRUPT_ACK) = *R(VIRTIO_MMIO_INTERRUPT_STATUS) & 0x3;
    800063a8:	100017b7          	lui	a5,0x10001
    800063ac:	53b8                	lw	a4,96(a5)
    800063ae:	8b0d                	andi	a4,a4,3
    800063b0:	100017b7          	lui	a5,0x10001
    800063b4:	d3f8                	sw	a4,100(a5)

  __sync_synchronize();
    800063b6:	0ff0000f          	fence

  // the device increments disk.used->idx when it
  // adds an entry to the used ring.

  while(disk.used_idx != disk.used->idx){
    800063ba:	689c                	ld	a5,16(s1)
    800063bc:	0204d703          	lhu	a4,32(s1)
    800063c0:	0027d783          	lhu	a5,2(a5) # 10001002 <_entry-0x6fffeffe>
    800063c4:	04f70863          	beq	a4,a5,80006414 <virtio_disk_intr+0x8e>
    __sync_synchronize();
    800063c8:	0ff0000f          	fence
    int id = disk.used->ring[disk.used_idx % NUM].id;
    800063cc:	6898                	ld	a4,16(s1)
    800063ce:	0204d783          	lhu	a5,32(s1)
    800063d2:	8b9d                	andi	a5,a5,7
    800063d4:	078e                	slli	a5,a5,0x3
    800063d6:	97ba                	add	a5,a5,a4
    800063d8:	43dc                	lw	a5,4(a5)

    if(disk.info[id].status != 0)
    800063da:	00278713          	addi	a4,a5,2
    800063de:	0712                	slli	a4,a4,0x4
    800063e0:	9726                	add	a4,a4,s1
    800063e2:	01074703          	lbu	a4,16(a4)
    800063e6:	e721                	bnez	a4,8000642e <virtio_disk_intr+0xa8>
      panic("virtio_disk_intr status");

    struct buf *b = disk.info[id].b;
    800063e8:	0789                	addi	a5,a5,2
    800063ea:	0792                	slli	a5,a5,0x4
    800063ec:	97a6                	add	a5,a5,s1
    800063ee:	6788                	ld	a0,8(a5)
    b->disk = 0;   // disk is done with buf
    800063f0:	00052223          	sw	zero,4(a0)
    wakeup(b);
    800063f4:	ffffc097          	auipc	ra,0xffffc
    800063f8:	d64080e7          	jalr	-668(ra) # 80002158 <wakeup>

    disk.used_idx += 1;
    800063fc:	0204d783          	lhu	a5,32(s1)
    80006400:	2785                	addiw	a5,a5,1
    80006402:	17c2                	slli	a5,a5,0x30
    80006404:	93c1                	srli	a5,a5,0x30
    80006406:	02f49023          	sh	a5,32(s1)
  while(disk.used_idx != disk.used->idx){
    8000640a:	6898                	ld	a4,16(s1)
    8000640c:	00275703          	lhu	a4,2(a4)
    80006410:	faf71ce3          	bne	a4,a5,800063c8 <virtio_disk_intr+0x42>
  }

  release(&disk.vdisk_lock);
    80006414:	0001c517          	auipc	a0,0x1c
    80006418:	9a450513          	addi	a0,a0,-1628 # 80021db8 <disk+0x128>
    8000641c:	ffffb097          	auipc	ra,0xffffb
    80006420:	8d0080e7          	jalr	-1840(ra) # 80000cec <release>
}
    80006424:	60e2                	ld	ra,24(sp)
    80006426:	6442                	ld	s0,16(sp)
    80006428:	64a2                	ld	s1,8(sp)
    8000642a:	6105                	addi	sp,sp,32
    8000642c:	8082                	ret
      panic("virtio_disk_intr status");
    8000642e:	00002517          	auipc	a0,0x2
    80006432:	2e250513          	addi	a0,a0,738 # 80008710 <etext+0x710>
    80006436:	ffffa097          	auipc	ra,0xffffa
    8000643a:	12a080e7          	jalr	298(ra) # 80000560 <panic>

000000008000643e <sem_init>:
    struct spinlock lock;
};

struct semaphore semaphores[MAX_SEM];

void sem_init(void){ //inicializamos el semaforo 
    8000643e:	7179                	addi	sp,sp,-48
    80006440:	f406                	sd	ra,40(sp)
    80006442:	f022                	sd	s0,32(sp)
    80006444:	ec26                	sd	s1,24(sp)
    80006446:	e84a                	sd	s2,16(sp)
    80006448:	e44e                	sd	s3,8(sp)
    8000644a:	1800                	addi	s0,sp,48
    for(int i = 0; i < MAX_SEM; i++){
    8000644c:	0001c497          	auipc	s1,0x1c
    80006450:	98c48493          	addi	s1,s1,-1652 # 80021dd8 <semaphores+0x8>
    80006454:	0001c997          	auipc	s3,0x1c
    80006458:	18498993          	addi	s3,s3,388 # 800225d8 <end+0x8>
        initlock(&(semaphores[i].lock), "semaphore");
    8000645c:	00002917          	auipc	s2,0x2
    80006460:	2cc90913          	addi	s2,s2,716 # 80008728 <etext+0x728>
    80006464:	85ca                	mv	a1,s2
    80006466:	8526                	mv	a0,s1
    80006468:	ffffa097          	auipc	ra,0xffffa
    8000646c:	740080e7          	jalr	1856(ra) # 80000ba8 <initlock>
        semaphores[i].init = 0;
    80006470:	fe04ac23          	sw	zero,-8(s1)
        semaphores[i].value = 0;    
    80006474:	fe04ae23          	sw	zero,-4(s1)
    for(int i = 0; i < MAX_SEM; i++){
    80006478:	02048493          	addi	s1,s1,32
    8000647c:	ff3494e3          	bne	s1,s3,80006464 <sem_init+0x26>
    }
}
    80006480:	70a2                	ld	ra,40(sp)
    80006482:	7402                	ld	s0,32(sp)
    80006484:	64e2                	ld	s1,24(sp)
    80006486:	6942                	ld	s2,16(sp)
    80006488:	69a2                	ld	s3,8(sp)
    8000648a:	6145                	addi	sp,sp,48
    8000648c:	8082                	ret

000000008000648e <sem_open>:

int sem_open(int sem, int value){
    8000648e:	7139                	addi	sp,sp,-64
    80006490:	fc06                	sd	ra,56(sp)
    80006492:	f822                	sd	s0,48(sp)
    80006494:	f426                	sd	s1,40(sp)
    80006496:	0080                	addi	s0,sp,64
    if(sem < 0 || sem > MAX_SEM){
    80006498:	04000793          	li	a5,64
    8000649c:	08a7e263          	bltu	a5,a0,80006520 <sem_open+0x92>
    800064a0:	f04a                	sd	s2,32(sp)
    800064a2:	e852                	sd	s4,16(sp)
    800064a4:	8a2e                	mv	s4,a1
        printf("ERROR: semaforo invalido(open)"); // pongo open para saber donde fallo despues lo sacamos en el final
        return 0;
    }
    int sem_actual=0; //iteramos todos los semaforos del array a fuerza bruta para ver cual esta sin usarse.
    while(semaphores[sem_actual].init && sem_actual<MAX_SEM){ //cuando devuelve falso entonces encontramos el que no se esta usando
    800064a6:	0001c497          	auipc	s1,0x1c
    800064aa:	92a4a483          	lw	s1,-1750(s1) # 80021dd0 <semaphores>
    800064ae:	c4b5                	beqz	s1,8000651a <sem_open+0x8c>
    800064b0:	0001c797          	auipc	a5,0x1c
    800064b4:	94078793          	addi	a5,a5,-1728 # 80021df0 <semaphores+0x20>
    int sem_actual=0; //iteramos todos los semaforos del array a fuerza bruta para ver cual esta sin usarse.
    800064b8:	4481                	li	s1,0
        sem_actual++;
    800064ba:	2485                	addiw	s1,s1,1
    while(semaphores[sem_actual].init && sem_actual<MAX_SEM){ //cuando devuelve falso entonces encontramos el que no se esta usando
    800064bc:	02078793          	addi	a5,a5,32
    800064c0:	fe07a903          	lw	s2,-32(a5)
    800064c4:	fe091be3          	bnez	s2,800064ba <sem_open+0x2c>
    }
    if(sem_actual==MAX_SEM){
    800064c8:	04000793          	li	a5,64
    800064cc:	06f48463          	beq	s1,a5,80006534 <sem_open+0xa6>
    800064d0:	ec4e                	sd	s3,24(sp)
    800064d2:	e456                	sd	s5,8(sp)
        printf("ERROR: no hay semaforos sin uso");
        return 0;
    }

    acquire(&(semaphores[sem_actual].lock)); //adquiero el lock
    800064d4:	00549a93          	slli	s5,s1,0x5
    800064d8:	008a8993          	addi	s3,s5,8
    800064dc:	0001c917          	auipc	s2,0x1c
    800064e0:	8f490913          	addi	s2,s2,-1804 # 80021dd0 <semaphores>
    800064e4:	99ca                	add	s3,s3,s2
    800064e6:	854e                	mv	a0,s3
    800064e8:	ffffa097          	auipc	ra,0xffffa
    800064ec:	750080e7          	jalr	1872(ra) # 80000c38 <acquire>
    semaphores[sem_actual].init=1;
    800064f0:	9956                	add	s2,s2,s5
    800064f2:	4785                	li	a5,1
    800064f4:	00f92023          	sw	a5,0(s2)
    semaphores[sem_actual].value=value;
    800064f8:	01492223          	sw	s4,4(s2)
    release(&(semaphores[sem_actual].lock)); //suelto el lock
    800064fc:	854e                	mv	a0,s3
    800064fe:	ffffa097          	auipc	ra,0xffffa
    80006502:	7ee080e7          	jalr	2030(ra) # 80000cec <release>
    80006506:	7902                	ld	s2,32(sp)
    80006508:	69e2                	ld	s3,24(sp)
    8000650a:	6a42                	ld	s4,16(sp)
    8000650c:	6aa2                	ld	s5,8(sp)

    return sem_actual; // devuelve el indice del semaforo en uso
}
    8000650e:	8526                	mv	a0,s1
    80006510:	70e2                	ld	ra,56(sp)
    80006512:	7442                	ld	s0,48(sp)
    80006514:	74a2                	ld	s1,40(sp)
    80006516:	6121                	addi	sp,sp,64
    80006518:	8082                	ret
    8000651a:	ec4e                	sd	s3,24(sp)
    8000651c:	e456                	sd	s5,8(sp)
    8000651e:	bf5d                	j	800064d4 <sem_open+0x46>
        printf("ERROR: semaforo invalido(open)"); // pongo open para saber donde fallo despues lo sacamos en el final
    80006520:	00002517          	auipc	a0,0x2
    80006524:	21850513          	addi	a0,a0,536 # 80008738 <etext+0x738>
    80006528:	ffffa097          	auipc	ra,0xffffa
    8000652c:	082080e7          	jalr	130(ra) # 800005aa <printf>
        return 0;
    80006530:	4481                	li	s1,0
    80006532:	bff1                	j	8000650e <sem_open+0x80>
        printf("ERROR: no hay semaforos sin uso");
    80006534:	00002517          	auipc	a0,0x2
    80006538:	22450513          	addi	a0,a0,548 # 80008758 <etext+0x758>
    8000653c:	ffffa097          	auipc	ra,0xffffa
    80006540:	06e080e7          	jalr	110(ra) # 800005aa <printf>
        return 0;
    80006544:	84ca                	mv	s1,s2
    80006546:	7902                	ld	s2,32(sp)
    80006548:	6a42                	ld	s4,16(sp)
    8000654a:	b7d1                	j	8000650e <sem_open+0x80>

000000008000654c <sem_close>:

int sem_close(int sem){
    8000654c:	7179                	addi	sp,sp,-48
    8000654e:	f406                	sd	ra,40(sp)
    80006550:	f022                	sd	s0,32(sp)
    80006552:	1800                	addi	s0,sp,48

    if(sem < 0 || sem > MAX_SEM){
    80006554:	04000793          	li	a5,64
    80006558:	04a7e663          	bltu	a5,a0,800065a4 <sem_close+0x58>
    8000655c:	ec26                	sd	s1,24(sp)
    8000655e:	e84a                	sd	s2,16(sp)
    80006560:	e44e                	sd	s3,8(sp)
    80006562:	e052                	sd	s4,0(sp)
    80006564:	84aa                	mv	s1,a0
    printf("ERROR: semaforo invalido(close)"); // pongo close para saber donde fallo despues lo sacamos en el final
    return 0;
    }

    acquire(&(semaphores[sem].lock));
    80006566:	00551a13          	slli	s4,a0,0x5
    8000656a:	008a0913          	addi	s2,s4,8
    8000656e:	0001c997          	auipc	s3,0x1c
    80006572:	86298993          	addi	s3,s3,-1950 # 80021dd0 <semaphores>
    80006576:	994e                	add	s2,s2,s3
    80006578:	854a                	mv	a0,s2
    8000657a:	ffffa097          	auipc	ra,0xffffa
    8000657e:	6be080e7          	jalr	1726(ra) # 80000c38 <acquire>
    semaphores[sem].init=0;
    80006582:	99d2                	add	s3,s3,s4
    80006584:	0009a023          	sw	zero,0(s3)
    release(&(semaphores[sem].lock));
    80006588:	854a                	mv	a0,s2
    8000658a:	ffffa097          	auipc	ra,0xffffa
    8000658e:	762080e7          	jalr	1890(ra) # 80000cec <release>

    return sem;
    80006592:	8526                	mv	a0,s1
    80006594:	64e2                	ld	s1,24(sp)
    80006596:	6942                	ld	s2,16(sp)
    80006598:	69a2                	ld	s3,8(sp)
    8000659a:	6a02                	ld	s4,0(sp)
}
    8000659c:	70a2                	ld	ra,40(sp)
    8000659e:	7402                	ld	s0,32(sp)
    800065a0:	6145                	addi	sp,sp,48
    800065a2:	8082                	ret
    printf("ERROR: semaforo invalido(close)"); // pongo close para saber donde fallo despues lo sacamos en el final
    800065a4:	00002517          	auipc	a0,0x2
    800065a8:	1d450513          	addi	a0,a0,468 # 80008778 <etext+0x778>
    800065ac:	ffffa097          	auipc	ra,0xffffa
    800065b0:	ffe080e7          	jalr	-2(ra) # 800005aa <printf>
    return 0;
    800065b4:	4501                	li	a0,0
    800065b6:	b7dd                	j	8000659c <sem_close+0x50>

00000000800065b8 <sem_up>:

int sem_up(int sem){ //puede ser que se intente hacer up de un sem
    800065b8:	7179                	addi	sp,sp,-48
    800065ba:	f406                	sd	ra,40(sp)
    800065bc:	f022                	sd	s0,32(sp)
    800065be:	ec26                	sd	s1,24(sp)
    800065c0:	e84a                	sd	s2,16(sp)
    800065c2:	e44e                	sd	s3,8(sp)
    800065c4:	e052                	sd	s4,0(sp)
    800065c6:	1800                	addi	s0,sp,48
    800065c8:	84aa                	mv	s1,a0
    acquire(&(semaphores[sem].lock));
    800065ca:	00551a13          	slli	s4,a0,0x5
    800065ce:	008a0913          	addi	s2,s4,8
    800065d2:	0001b997          	auipc	s3,0x1b
    800065d6:	7fe98993          	addi	s3,s3,2046 # 80021dd0 <semaphores>
    800065da:	994e                	add	s2,s2,s3
    800065dc:	854a                	mv	a0,s2
    800065de:	ffffa097          	auipc	ra,0xffffa
    800065e2:	65a080e7          	jalr	1626(ra) # 80000c38 <acquire>

    if(semaphores[sem].value==0){ //si esta "dormido", lo "levantamos"
    800065e6:	99d2                	add	s3,s3,s4
    800065e8:	0049a783          	lw	a5,4(s3)
    800065ec:	cb85                	beqz	a5,8000661c <sem_up+0x64>
        wakeup(&semaphores[sem]);
    }
    semaphores[sem].value++;
    800065ee:	0496                	slli	s1,s1,0x5
    800065f0:	0001b797          	auipc	a5,0x1b
    800065f4:	7e078793          	addi	a5,a5,2016 # 80021dd0 <semaphores>
    800065f8:	94be                	add	s1,s1,a5
    800065fa:	40dc                	lw	a5,4(s1)
    800065fc:	2785                	addiw	a5,a5,1
    800065fe:	c0dc                	sw	a5,4(s1)
    release(&(semaphores[sem].lock));
    80006600:	854a                	mv	a0,s2
    80006602:	ffffa097          	auipc	ra,0xffffa
    80006606:	6ea080e7          	jalr	1770(ra) # 80000cec <release>

    return semaphores[sem].value;
}
    8000660a:	40c8                	lw	a0,4(s1)
    8000660c:	70a2                	ld	ra,40(sp)
    8000660e:	7402                	ld	s0,32(sp)
    80006610:	64e2                	ld	s1,24(sp)
    80006612:	6942                	ld	s2,16(sp)
    80006614:	69a2                	ld	s3,8(sp)
    80006616:	6a02                	ld	s4,0(sp)
    80006618:	6145                	addi	sp,sp,48
    8000661a:	8082                	ret
        wakeup(&semaphores[sem]);
    8000661c:	854e                	mv	a0,s3
    8000661e:	ffffc097          	auipc	ra,0xffffc
    80006622:	b3a080e7          	jalr	-1222(ra) # 80002158 <wakeup>
    80006626:	b7e1                	j	800065ee <sem_up+0x36>

0000000080006628 <sem_down>:

int sem_down(int sem){
    80006628:	7179                	addi	sp,sp,-48
    8000662a:	f406                	sd	ra,40(sp)
    8000662c:	f022                	sd	s0,32(sp)
    8000662e:	ec26                	sd	s1,24(sp)
    80006630:	e84a                	sd	s2,16(sp)
    80006632:	e44e                	sd	s3,8(sp)
    80006634:	e052                	sd	s4,0(sp)
    80006636:	1800                	addi	s0,sp,48
    80006638:	8a2a                	mv	s4,a0
    
    acquire(&(semaphores[sem].lock));
    8000663a:	00551913          	slli	s2,a0,0x5
    8000663e:	00890493          	addi	s1,s2,8
    80006642:	0001b997          	auipc	s3,0x1b
    80006646:	78e98993          	addi	s3,s3,1934 # 80021dd0 <semaphores>
    8000664a:	94ce                	add	s1,s1,s3
    8000664c:	8526                	mv	a0,s1
    8000664e:	ffffa097          	auipc	ra,0xffffa
    80006652:	5ea080e7          	jalr	1514(ra) # 80000c38 <acquire>
    while (semaphores[sem].value==0){ // mientras el semaforo este en 0 significa que esta dormido y tiene que esperar un up que le hace wakeup.
    80006656:	99ca                	add	s3,s3,s2
    80006658:	0049a783          	lw	a5,4(s3)
    8000665c:	eb99                	bnez	a5,80006672 <sem_down+0x4a>
        sleep(&(semaphores[sem]), &(semaphores[sem].lock));
    8000665e:	894e                	mv	s2,s3
    80006660:	85a6                	mv	a1,s1
    80006662:	854a                	mv	a0,s2
    80006664:	ffffc097          	auipc	ra,0xffffc
    80006668:	a90080e7          	jalr	-1392(ra) # 800020f4 <sleep>
    while (semaphores[sem].value==0){ // mientras el semaforo este en 0 significa que esta dormido y tiene que esperar un up que le hace wakeup.
    8000666c:	0049a783          	lw	a5,4(s3)
    80006670:	dbe5                	beqz	a5,80006660 <sem_down+0x38>
    }
    semaphores[sem].value--;
    80006672:	0a16                	slli	s4,s4,0x5
    80006674:	0001b917          	auipc	s2,0x1b
    80006678:	75c90913          	addi	s2,s2,1884 # 80021dd0 <semaphores>
    8000667c:	9952                	add	s2,s2,s4
    8000667e:	37fd                	addiw	a5,a5,-1
    80006680:	00f92223          	sw	a5,4(s2)
    release(&semaphores[sem].lock);
    80006684:	8526                	mv	a0,s1
    80006686:	ffffa097          	auipc	ra,0xffffa
    8000668a:	666080e7          	jalr	1638(ra) # 80000cec <release>

    return semaphores[sem].value;
    8000668e:	00492503          	lw	a0,4(s2)
    80006692:	70a2                	ld	ra,40(sp)
    80006694:	7402                	ld	s0,32(sp)
    80006696:	64e2                	ld	s1,24(sp)
    80006698:	6942                	ld	s2,16(sp)
    8000669a:	69a2                	ld	s3,8(sp)
    8000669c:	6a02                	ld	s4,0(sp)
    8000669e:	6145                	addi	sp,sp,48
    800066a0:	8082                	ret
	...

0000000080007000 <_trampoline>:
    80007000:	14051073          	csrw	sscratch,a0
    80007004:	02000537          	lui	a0,0x2000
    80007008:	357d                	addiw	a0,a0,-1 # 1ffffff <_entry-0x7e000001>
    8000700a:	0536                	slli	a0,a0,0xd
    8000700c:	02153423          	sd	ra,40(a0)
    80007010:	02253823          	sd	sp,48(a0)
    80007014:	02353c23          	sd	gp,56(a0)
    80007018:	04453023          	sd	tp,64(a0)
    8000701c:	04553423          	sd	t0,72(a0)
    80007020:	04653823          	sd	t1,80(a0)
    80007024:	04753c23          	sd	t2,88(a0)
    80007028:	f120                	sd	s0,96(a0)
    8000702a:	f524                	sd	s1,104(a0)
    8000702c:	fd2c                	sd	a1,120(a0)
    8000702e:	e150                	sd	a2,128(a0)
    80007030:	e554                	sd	a3,136(a0)
    80007032:	e958                	sd	a4,144(a0)
    80007034:	ed5c                	sd	a5,152(a0)
    80007036:	0b053023          	sd	a6,160(a0)
    8000703a:	0b153423          	sd	a7,168(a0)
    8000703e:	0b253823          	sd	s2,176(a0)
    80007042:	0b353c23          	sd	s3,184(a0)
    80007046:	0d453023          	sd	s4,192(a0)
    8000704a:	0d553423          	sd	s5,200(a0)
    8000704e:	0d653823          	sd	s6,208(a0)
    80007052:	0d753c23          	sd	s7,216(a0)
    80007056:	0f853023          	sd	s8,224(a0)
    8000705a:	0f953423          	sd	s9,232(a0)
    8000705e:	0fa53823          	sd	s10,240(a0)
    80007062:	0fb53c23          	sd	s11,248(a0)
    80007066:	11c53023          	sd	t3,256(a0)
    8000706a:	11d53423          	sd	t4,264(a0)
    8000706e:	11e53823          	sd	t5,272(a0)
    80007072:	11f53c23          	sd	t6,280(a0)
    80007076:	140022f3          	csrr	t0,sscratch
    8000707a:	06553823          	sd	t0,112(a0)
    8000707e:	00853103          	ld	sp,8(a0)
    80007082:	02053203          	ld	tp,32(a0)
    80007086:	01053283          	ld	t0,16(a0)
    8000708a:	00053303          	ld	t1,0(a0)
    8000708e:	12000073          	sfence.vma
    80007092:	18031073          	csrw	satp,t1
    80007096:	12000073          	sfence.vma
    8000709a:	8282                	jr	t0

000000008000709c <userret>:
    8000709c:	12000073          	sfence.vma
    800070a0:	18051073          	csrw	satp,a0
    800070a4:	12000073          	sfence.vma
    800070a8:	02000537          	lui	a0,0x2000
    800070ac:	357d                	addiw	a0,a0,-1 # 1ffffff <_entry-0x7e000001>
    800070ae:	0536                	slli	a0,a0,0xd
    800070b0:	02853083          	ld	ra,40(a0)
    800070b4:	03053103          	ld	sp,48(a0)
    800070b8:	03853183          	ld	gp,56(a0)
    800070bc:	04053203          	ld	tp,64(a0)
    800070c0:	04853283          	ld	t0,72(a0)
    800070c4:	05053303          	ld	t1,80(a0)
    800070c8:	05853383          	ld	t2,88(a0)
    800070cc:	7120                	ld	s0,96(a0)
    800070ce:	7524                	ld	s1,104(a0)
    800070d0:	7d2c                	ld	a1,120(a0)
    800070d2:	6150                	ld	a2,128(a0)
    800070d4:	6554                	ld	a3,136(a0)
    800070d6:	6958                	ld	a4,144(a0)
    800070d8:	6d5c                	ld	a5,152(a0)
    800070da:	0a053803          	ld	a6,160(a0)
    800070de:	0a853883          	ld	a7,168(a0)
    800070e2:	0b053903          	ld	s2,176(a0)
    800070e6:	0b853983          	ld	s3,184(a0)
    800070ea:	0c053a03          	ld	s4,192(a0)
    800070ee:	0c853a83          	ld	s5,200(a0)
    800070f2:	0d053b03          	ld	s6,208(a0)
    800070f6:	0d853b83          	ld	s7,216(a0)
    800070fa:	0e053c03          	ld	s8,224(a0)
    800070fe:	0e853c83          	ld	s9,232(a0)
    80007102:	0f053d03          	ld	s10,240(a0)
    80007106:	0f853d83          	ld	s11,248(a0)
    8000710a:	10053e03          	ld	t3,256(a0)
    8000710e:	10853e83          	ld	t4,264(a0)
    80007112:	11053f03          	ld	t5,272(a0)
    80007116:	11853f83          	ld	t6,280(a0)
    8000711a:	7928                	ld	a0,112(a0)
    8000711c:	10200073          	sret
	...
