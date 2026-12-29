# Week 61a: Every Line and Every Step in GDB

This is the second notebook of [Week 61](WEEK061.md), *SSE: Four Numbers at Once and Alignment*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `four.asm`: the source code

```nasm
;
; FILE: four.asm
;
; DESCRIPTION:
; Adds four pairs of numbers with one instruction.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen
extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
  align     16                                                  ; begin at a multiple of 16
Left:
  dd        1.0, 2.0, 3.0, 4.0                                  ; four numbers
Right:
  dd        10.0, 20.0, 30.0, 40.0                              ; four more
Form:
  db        "%.0f ", 0                                          ; one number

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
  alignb    16                                                  ; begin at a multiple of 16
Sum:
  resd      4                                                   ; room for four results

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Adds and shows the four results.
;
; @details One register holds four floats with 32 bits each.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  movaps    xmm0, [Left]                                        ; load four numbers at once
  addps     xmm0, [Right]                                       ; add four numbers at once
  movaps    [Sum], xmm0                                         ; store four numbers at once
  xor       ebx, ebx                                            ; begin with number 0
.main_Next:
  lea       rax, [Sum]                                          ; load address of the results
  cvtss2sd  xmm1, dword [rax+rbx*4]                             ; load one result
  movq      rdx, xmm1                                           ; Windows wants a copy
  lea       rcx, [Form]                                         ; load address of the line
  call      printf                                              ; show it
  inc       ebx                                                 ; go to the next one
  cmp       ebx, 4                                              ; compare with the count
  jl        .main_Next                                          ; repeat for all
  mov       ecx, 10                                             ; load the letter
  call      putchar                                             ; end the line
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                           | **What it does**                                             |
| -------- | ---------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                      | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`                    | `printf` is not in this file. The linker finds it in a library. |
| 15       | `extern putchar`                   | `putchar` is not in this file. The linker finds it in a library. |
| 17       | `global main`                      | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 23       | `section .data`                    | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 24       | `align 16`                         | It leaves bytes empty until the address is divisible by 16.  |
| 25       | `Left:`                            | A name for the memory that follows. In the code, `Left` is the address of its first byte, and `[Left]` is what lies there. |
| 26       | `dd 1.0, 2.0, 3.0, 4.0`            | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 27       | `Right:`                           | A name for the memory that follows. In the code, `Right` is the address of its first byte, and `[Right]` is what lies there. |
| 28       | `dd 10.0, 20.0, 30.0, 40.0`        | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 29       | `Form:`                            | A name for the memory that follows. In the code, `Form` is the address of its first byte, and `[Form]` is what lies there. |
| 30       | `db "%.0f ", 0`                    | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 36       | `section .bss`                     | From here on NASM reserves room in the part `.bss`. It holds data that is 0 at the start, and it takes no room in the file. |
| 37       | `alignb 16`                        | It leaves bytes empty until the address is divisible by 16.  |
| 38       | `Sum:`                             | A name for the memory that follows. In the code, `Sum` is the address of its first byte, and `[Sum]` is what lies there. |
| 39       | `resd 4`                           | It reserves room in memory: `4` times 4 bytes. It is 0 when the program starts. |
| 45       | `section .text`                    | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 55       | `main:`                            | The function `main` begins here. What it does: Adds and shows the four results. |
| 56       | `.main_Push_Registers:`            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 57       | `push rbx`                         | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 58       | `sub rsp, 32`                      | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 59       | `movaps xmm0, [Left]`              | It copies four floats (16 bytes) from the memory at the place that is called `Left` into `xmm0`. The address must be divisible by 16, or the program crashes. No flag changes. |
| 60       | `addps xmm0, [Right]`              | It adds the number in memory at the place that is called `Right` to `xmm0`. These are four pairs of floats at once. The result stays in `xmm0`. No flag changes. |
| 61       | `movaps [Sum], xmm0`               | It copies four floats (16 bytes) from `xmm0` into the memory at the place that is called `Sum`. The address must be divisible by 16, or the program crashes. No flag changes. |
| 62       | `xor ebx, ebx`                     | It compares `ebx` with itself, bit by bit. Equal bits give 0, so `ebx` becomes 0. This is the short way to write 0 into a register. Writing to `ebx` sets the upper half of `rbx` to 0. ZF becomes 1. |
| 63       | `.main_Next:`                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 64       | `lea rax, [Sum]`                   | It works out the address of `Sum` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 65       | `cvtss2sd xmm1, dword [rax+rbx*4]` | It makes a double from the float: it takes the number in memory at the address in `rax` plus `rbx` times 4 and puts the result into `xmm1`. No flag changes. |
| 66       | `movq rdx, xmm1`                   | It copies 64 bits from `xmm1` into `rdx`, just as they are. Nothing is converted. No flag changes. |
| 67       | `lea rcx, [Form]`                  | It works out the address of `Form` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 68       | `call printf`                      | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 69       | `inc ebx`                          | It adds 1 to `ebx` (4 bytes). Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 70       | `cmp ebx, 4`                       | It compares the number in `ebx` (4 bytes) with the number 4. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 71       | `jl .main_Next`                    | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 72       | `mov ecx, 10`                      | It puts the number 10 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 73       | `call putchar`                     | It calls the function `putchar`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `putchar`. When `putchar` is done, its `ret` comes back to the next line. What `putchar` does: writes one letter on the screen. |
| 74       | `.main_Pop_Registers:`             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 75       | `xor eax, eax`                     | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 76       | `add rsp, 32`                      | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 77       | `pop rbx`                          | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 78       | `ret`                              | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `four` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK061
PS> nasm -f win64 four.asm
PS> gcc four.obj -o four.exe
PS> gdb -q .\four.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff64f111450 in main ()
(gdb) x/i $rip
=> 0x7ff64f111450 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 61 four
```

#### Step 1 of 44, line 57: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff64f111450 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff64f117190     140695865225616        r8  0x66b8b0           6731952              * rip    0x7ff64f111451     <main+1>
  rbx 0x7ff64f117050     140695865225296        r9  0x66b4f8           6731000                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x32dd543f65e3     55926182602211         cs     0x33               51
  rdx 0x668610           6718992                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668610           6718992                es     0x2b               43
  rbp 0x7ff64f117058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x6685a0           6718880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff64f117050    0x00007ff64f1110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff64f1114b0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/38xb 0x7ff64f113000
0x7ff64f113000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x7ff64f113008 <__data_start__+8>:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x7ff64f113010 <Right>:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x7ff64f113018 <Right+8>:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x7ff64f113020 <Form>:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff64f117050` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff64f111450` and is now `0x7ff64f111451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `50 70 11 4f f6 7f 00 00`. As a number that is `0x7ff64f117050`.

#### Step 2 of 44, line 58: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff64f111451 <main+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff64f117190     140695865225616        r8  0x66b8b0           6731952              * rip    0x7ff64f111455     <main+5>
  rbx 0x7ff64f117050     140695865225296        r9  0x66b4f8           6731000                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x32dd543f65e3     55926182602211         cs     0x33               51
  rdx 0x668610           6718992                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668610           6718992                es     0x2b               43
  rbp 0x7ff64f117058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x6685a0           6718880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff64f117050
0x5ffe80:    0x00007ff64f117050    0x00007ff64f1110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/38xb 0x7ff64f113000
0x7ff64f113000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x7ff64f113008 <__data_start__+8>:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x7ff64f113010 <Right>:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x7ff64f113018 <Right+8>:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x7ff64f113020 <Form>:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** `rsp` held 6291072 (in hex `0x5ffe80`). The processor calculates 6291072 − 32 = 6291040 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe60`. `rip` was `0x7ff64f111451` and is now `0x7ff64f111455`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 3 of 44, line 59: `movaps xmm0, [Left]`

*load four numbers at once*

```text
(gdb) x/i $rip
=> 0x7ff64f111455 <main+5>:    movaps xmm0,XMMWORD PTR [rip+0x1ba4]        # 0x7ff64f113000 <__data_start__>
(gdb) x/16xb 0x7ff64f113000
0x7ff64f113000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x7ff64f113008 <__data_start__+8>:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
(gdb) stepi
(gdb) info registers
  rax 0x7ff64f117190     140695865225616        r8  0x66b8b0           6731952              * rip    0x7ff64f11145c     <main+12>
  rbx 0x7ff64f117050     140695865225296        r9  0x66b4f8           6731000                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x32dd543f65e3     55926182602211         cs     0x33               51
  rdx 0x668610           6718992                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668610           6718992                es     0x2b               43
  rbp 0x7ff64f117058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6685a0           6718880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff64f117050
0x5ffe80:    0x00007ff64f117050    0x00007ff64f1110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/16xb 0x7ff64f113000
0x7ff64f113000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x7ff64f113008 <__data_start__+8>:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
(gdb) x/38xb 0x7ff64f113000
0x7ff64f113000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x7ff64f113008 <__data_start__+8>:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x7ff64f113010 <Right>:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x7ff64f113018 <Right+8>:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x7ff64f113020 <Form>:    0x25    0x2e    0x30    0x66    0x20    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x4000, 0x0, 0x4040, 0x0, 0x4080}, v8_half = {0x0, 0x3f80, 0x0, 0x4000, 0x0, 0x4040, 0x0, 0x4080}, v4_float = {0x3f800000, 0x40000000, 0x40400000, 0x40800000}, v2_double = {0x400000003f800000, 0x4080000040400000}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x40, 0x0, 0x0, 0x40, 0x40, 0x0, 0x0, 0x80, 0x40}, v8_int16 = {0x0, 0x3f80, 0x0, 0x4000, 0x0, 0x4040, 0x0, 0x4080}, v4_int32 = {0x3f800000, 0x40000000, 0x40400000, 0x40800000}, v2_int64 = {0x400000003f800000, 0x4080000040400000}, uint128 = 0x4080000040400000400000003f800000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff64f113000`. That is the place that we call `Left`. It copies 16 bytes at once from the memory at `[Left]` into `xmm0`. These are four floats: ` 1 2 3 4` The `a` in the name means \_aligned\_: an address in memory must be a multiple of 16.
- **Registers:**  `rip` was `0x7ff64f111455` and is now `0x7ff64f11145c`. The instruction is 7 bytes long (`0f 28 05 a4 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff64f113000` (`Left`): `00 00 80 3f 00 00 00 40 00 00 40 40 00 00 80 40`. The lowest byte stands first. Reading does not change them.

#### Step 4 of 44, line 60: `addps xmm0, [Right]`

*add four numbers at once*

```text
(gdb) x/i $rip
=> 0x7ff64f11145c <main+12>:    addps  xmm0,XMMWORD PTR [rip+0x1bad]        # 0x7ff64f113010 <Right>
(gdb) x/16xb 0x7ff64f113010
0x7ff64f113010 <Right>:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x7ff64f113018 <Right+8>:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
(gdb) stepi
(gdb) info registers
  rax 0x7ff64f117190     140695865225616        r8  0x66b8b0           6731952              * rip    0x7ff64f111463     <main+19>
  rbx 0x7ff64f117050     140695865225296        r9  0x66b4f8           6731000                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x32dd543f65e3     55926182602211         cs     0x33               51
  rdx 0x668610           6718992                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668610           6718992                es     0x2b               43
  rbp 0x7ff64f117058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6685a0           6718880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff64f117050
0x5ffe80:    0x00007ff64f117050    0x00007ff64f1110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/16xb 0x7ff64f113010
0x7ff64f113010 <Right>:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x7ff64f113018 <Right+8>:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
(gdb) x/38xb 0x7ff64f113000
0x7ff64f113000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x7ff64f113008 <__data_start__+8>:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x7ff64f113010 <Right>:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x7ff64f113018 <Right+8>:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x7ff64f113020 <Form>:    0x25    0x2e    0x30    0x66    0x20    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4130, 0x0, 0x41b0, 0x0, 0x4204, 0x0, 0x4230}, v8_half = {0x0, 0x4130, 0x0, 0x41b0, 0x0, 0x4204, 0x0, 0x4230}, v4_float = {0x41300000, 0x41b00000, 0x42040000, 0x42300000}, v2_double = {0x41b0000041300000, 0x4230000042040000}, v16_int8 = {0x0, 0x0, 0x30, 0x41, 0x0, 0x0, 0xb0, 0x41, 0x0, 0x0, 0x4, 0x42, 0x0, 0x0, 0x30, 0x42}, v8_int16 = {0x0, 0x4130, 0x0, 0x41b0, 0x0, 0x4204, 0x0, 0x4230}, v4_int32 = {0x41300000, 0x41b00000, 0x42040000, 0x42300000}, v2_int64 = {0x41b0000041300000, 0x4230000042040000}, uint128 = 0x423000004204000041b0000041300000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff64f113010`. That is the place that we call `Right`. It works on four floats at once. Read each column from top to bottom: ` 1 2 3 4 first 10 20 30 40 second 11 22 33 44 result`
- **Registers:**  `rip` was `0x7ff64f11145c` and is now `0x7ff64f111463`. The instruction is 7 bytes long (`0f 58 05 ad 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff64f113010` (`Right`): `00 00 20 41 00 00 a0 41 00 00 f0 41 00 00 20 42`. The lowest byte stands first. Reading does not change them.

#### Step 5 of 44, line 61: `movaps [Sum], xmm0`

*store four numbers at once*

```text
(gdb) x/i $rip
=> 0x7ff64f111463 <main+19>:    movaps XMMWORD PTR [rip+0x5bc6],xmm0        # 0x7ff64f117030 <Sum>
(gdb) x/16xb 0x7ff64f117030
0x7ff64f117030 <Sum>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff64f117038 <Sum+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff64f117190     140695865225616        r8  0x66b8b0           6731952              * rip    0x7ff64f11146a     <main+26>
  rbx 0x7ff64f117050     140695865225296        r9  0x66b4f8           6731000                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x32dd543f65e3     55926182602211         cs     0x33               51
  rdx 0x668610           6718992                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668610           6718992                es     0x2b               43
  rbp 0x7ff64f117058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6685a0           6718880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff64f117050
0x5ffe80:    0x00007ff64f117050    0x00007ff64f1110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/16xb 0x7ff64f117030
0x7ff64f117030 <Sum>:    0x00    0x00    0x30    0x41    0x00    0x00    0xb0    0x41
0x7ff64f117038 <Sum+8>:    0x00    0x00    0x04    0x42    0x00    0x00    0x30    0x42
(gdb) x/38xb 0x7ff64f113000
0x7ff64f113000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x7ff64f113008 <__data_start__+8>:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x7ff64f113010 <Right>:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x7ff64f113018 <Right+8>:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x7ff64f113020 <Form>:    0x25    0x2e    0x30    0x66    0x20    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4130, 0x0, 0x41b0, 0x0, 0x4204, 0x0, 0x4230}, v8_half = {0x0, 0x4130, 0x0, 0x41b0, 0x0, 0x4204, 0x0, 0x4230}, v4_float = {0x41300000, 0x41b00000, 0x42040000, 0x42300000}, v2_double = {0x41b0000041300000, 0x4230000042040000}, v16_int8 = {0x0, 0x0, 0x30, 0x41, 0x0, 0x0, 0xb0, 0x41, 0x0, 0x0, 0x4, 0x42, 0x0, 0x0, 0x30, 0x42}, v8_int16 = {0x0, 0x4130, 0x0, 0x41b0, 0x0, 0x4204, 0x0, 0x4230}, v4_int32 = {0x41300000, 0x41b00000, 0x42040000, 0x42300000}, v2_int64 = {0x41b0000041300000, 0x4230000042040000}, uint128 = 0x423000004204000041b0000041300000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff64f117030`. It copies 16 bytes at once from `xmm0` into the memory at `[Sum]`. These are four floats: ` 11 22 33 44` The `a` in the name means \_aligned\_: an address in memory must be a multiple of 16.
- **Registers:**  `rip` was `0x7ff64f111463` and is now `0x7ff64f11146a`. The instruction is 7 bytes long (`0f 29 05 c6 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff64f117030` were `00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00` and are now `00 00 30 41 00 00 b0 41 00 00 04 42 00 00 30 42`. The lowest byte stands first.

#### Step 6 of 44, line 62: `xor ebx, ebx`

*begin with number 0*

```text
(gdb) x/i $rip
=> 0x7ff64f11146a <main+26>:    xor    ebx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x7ff64f117190     140695865225616        r8  0x66b8b0           6731952              * rip    0x7ff64f11146c     <main.main_Next>
* rbx 0x0                0                      r9  0x66b4f8           6731000              * eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x32dd543f65e3     55926182602211         cs     0x33               51
  rdx 0x668610           6718992                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668610           6718992                es     0x2b               43
  rbp 0x7ff64f117058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6685a0           6718880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff64f117050
0x5ffe80:    0x00007ff64f117050    0x00007ff64f1110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/38xb 0x7ff64f113000
0x7ff64f113000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x7ff64f113008 <__data_start__+8>:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x7ff64f113010 <Right>:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x7ff64f113018 <Right+8>:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x7ff64f113020 <Form>:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ebx`. Before, it held `0x4f117050`.
- **Registers:**  `rbx` was `0x7ff64f117050` and is now `0x0`. `rip` was `0x7ff64f11146a` and is now `0x7ff64f11146c`. The instruction is 2 bytes long (`31 db`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 44, line 64: `lea rax, [Sum]`

*load address of the results*

```text
(gdb) x/i $rip
=> 0x7ff64f11146c <main.main_Next>:    lea    rax,[rip+0x5bbd]        # 0x7ff64f117030 <Sum>
(gdb) stepi
(gdb) info registers
* rax 0x7ff64f117030     140695865225264        r8  0x66b8b0           6731952              * rip    0x7ff64f111473     <main.main_Next+7>
  rbx 0x0                0                      r9  0x66b4f8           6731000                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x32dd543f65e3     55926182602211         cs     0x33               51
  rdx 0x668610           6718992                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668610           6718992                es     0x2b               43
  rbp 0x7ff64f117058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6685a0           6718880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff64f117050
0x5ffe80:    0x00007ff64f117050    0x00007ff64f1110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/38xb 0x7ff64f113000
0x7ff64f113000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x7ff64f113008 <__data_start__+8>:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x7ff64f113010 <Right>:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x7ff64f113018 <Right+8>:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x7ff64f113020 <Form>:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff64f117030` goes into `rax`.
- **Registers:**  `rax` was `0x7ff64f117190` and is now `0x7ff64f117030`. `rip` was `0x7ff64f11146c` and is now `0x7ff64f111473`. The instruction is 7 bytes long (`48 8d 05 bd 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 44, line 65: `cvtss2sd xmm1, dword [rax+rbx*4]`

*load one result*

```text
(gdb) x/i $rip
=> 0x7ff64f111473 <main.main_Next+7>:    cvtss2sd xmm1,DWORD PTR [rax+rbx*4]
(gdb) x/4xb 0x7ff64f117030
0x7ff64f117030 <Sum>:    0x00    0x00    0x30    0x41
(gdb) stepi
(gdb) info registers
  rax 0x7ff64f117030     140695865225264        r8  0x66b8b0           6731952              * rip    0x7ff64f111478     <main.main_Next+12>
  rbx 0x0                0                      r9  0x66b4f8           6731000                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x32dd543f65e3     55926182602211         cs     0x33               51
  rdx 0x668610           6718992                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668610           6718992                es     0x2b               43
  rbp 0x7ff64f117058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6685a0           6718880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff64f117050
0x5ffe80:    0x00007ff64f117050    0x00007ff64f1110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff64f117030
0x7ff64f117030 <Sum>:    0x00    0x00    0x30    0x41
(gdb) x/38xb 0x7ff64f113000
0x7ff64f113000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x7ff64f113008 <__data_start__+8>:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x7ff64f113010 <Right>:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x7ff64f113018 <Right+8>:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x7ff64f113020 <Form>:    0x25    0x2e    0x30    0x66    0x20    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4026, 0x505c, 0x6275, 0x696c, 0x5c63}, v8_half = {0x0, 0x0, 0x0, 0x4026, 0x505c, 0x6275, 0x696c, 0x5c63}, v4_float = {0x0, 0x40260000, 0x6275505c, 0x5c63696c}, v2_double = {0x4026000000000000, 0x5c63696c6275505c}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x26, 0x40, 0x5c, 0x50, 0x75, 0x62, 0x6c, 0x69, 0x63, 0x5c}, v8_int16 = {0x0, 0x0, 0x0, 0x4026, 0x505c, 0x6275, 0x696c, 0x5c63}, v4_int32 = {0x0, 0x40260000, 0x6275505c, 0x5c63696c}, v2_int64 = {0x4026000000000000, 0x5c63696c6275505c}, uint128 = 0x5c63696c6275505c4026000000000000}
```

- **What:** First the processor works out the address. `rax` holds `0x7ff64f117030` and `rbx` holds `0`. It calculates `rax+rbx*4` and gets `0x7ff64f117030`. It makes a double (8 bytes) from the float 11. The result is 11. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff64f111473` and is now `0x7ff64f111478`. The instruction is 5 bytes long (`f3 0f 5a 0c 98`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff64f117030`: `00 00 30 41`. The lowest byte stands first. Reading does not change them. As a float that is 11.

#### Step 9 of 44, line 66: `movq rdx, xmm1`

*Windows wants a copy*

```text
(gdb) x/i $rip
=> 0x7ff64f111478 <main.main_Next+12>:    movq   rdx,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x7ff64f117030     140695865225264        r8  0x66b8b0           6731952              * rip    0x7ff64f11147d     <main.main_Next+17>
  rbx 0x0                0                      r9  0x66b4f8           6731000                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x32dd543f65e3     55926182602211         cs     0x33               51
* rdx 0x4026000000000000 4622382067542392832    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668610           6718992                es     0x2b               43
  rbp 0x7ff64f117058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6685a0           6718880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff64f117050
0x5ffe80:    0x00007ff64f117050    0x00007ff64f1110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/38xb 0x7ff64f113000
0x7ff64f113000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x7ff64f113008 <__data_start__+8>:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x7ff64f113010 <Right>:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x7ff64f113018 <Right+8>:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x7ff64f113020 <Form>:    0x25    0x2e    0x30    0x66    0x20    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4026, 0x505c, 0x6275, 0x696c, 0x5c63}, v8_half = {0x0, 0x0, 0x0, 0x4026, 0x505c, 0x6275, 0x696c, 0x5c63}, v4_float = {0x0, 0x40260000, 0x6275505c, 0x5c63696c}, v2_double = {0x4026000000000000, 0x5c63696c6275505c}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x26, 0x40, 0x5c, 0x50, 0x75, 0x62, 0x6c, 0x69, 0x63, 0x5c}, v8_int16 = {0x0, 0x0, 0x0, 0x4026, 0x505c, 0x6275, 0x696c, 0x5c63}, v4_int32 = {0x0, 0x40260000, 0x6275505c, 0x5c63696c}, v2_int64 = {0x4026000000000000, 0x5c63696c6275505c}, uint128 = 0x5c63696c6275505c4026000000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm1` into `rdx`: `0x4026000000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `rdx` was `0x668610` and is now `0x4026000000000000`. `rip` was `0x7ff64f111478` and is now `0x7ff64f11147d`. The instruction is 5 bytes long (`66 48 0f 7e ca`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 44, line 67: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff64f11147d <main.main_Next+17>:    lea    rcx,[rip+0x1b9c]        # 0x7ff64f113020 <Form>
(gdb) stepi
(gdb) info registers
  rax 0x7ff64f117030     140695865225264        r8  0x66b8b0           6731952              * rip    0x7ff64f111484     <main.main_Next+24>
  rbx 0x0                0                      r9  0x66b4f8           6731000                eflags 0x246              [ PF ZF IF ]
* rcx 0x7ff64f113020     140695865208864        r10 0x32dd543f65e3     55926182602211         cs     0x33               51
  rdx 0x4026000000000000 4622382067542392832    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668610           6718992                es     0x2b               43
  rbp 0x7ff64f117058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6685a0           6718880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff64f117050
0x5ffe80:    0x00007ff64f117050    0x00007ff64f1110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/38xb 0x7ff64f113000
0x7ff64f113000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x7ff64f113008 <__data_start__+8>:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x7ff64f113010 <Right>:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x7ff64f113018 <Right+8>:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x7ff64f113020 <Form>:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff64f113020` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff64f113020`. `rip` was `0x7ff64f11147d` and is now `0x7ff64f111484`. The instruction is 7 bytes long (`48 8d 0d 9c 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 44, line 68: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff64f111484 <main.main_Next+24>:    call   0x7ff64f112600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64f111489     <main.main_Next+29>
  rbx 0x0                0                    * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x1                1                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668610           6718992                es     0x2b               43
  rbp 0x7ff64f117058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6685a0           6718880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4026000000000000
0x5ffe70:    0x000000000066b8b0    0x000000000066b4f8
0x5ffe80:    0x00007ff64f117050    0x00007ff64f1110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/38xb 0x7ff64f113000
0x7ff64f113000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x7ff64f113008 <__data_start__+8>:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x7ff64f113010 <Right>:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x7ff64f113018 <Right+8>:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x7ff64f113020 <Form>:    0x25    0x2e    0x30    0x66    0x20    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff64f117030` and is now `0x3`. `rcx` was `0x7ff64f113020` and is now `0x5ffdb0`. `rdx` was `0x4026000000000000` and is now `0x10000`. `r8` was `0x66b8b0` and is now `0x7ffffffffffffffc`. `r9` was `0x66b4f8` and is now `0x2042`. `r10` was `0x32dd543f65e3` and is now `0x1`. `r11` was `0x5ffe88` and is now `0x5ffcb0`. `rip` was `0x7ff64f111484` and is now `0x7ff64f111489`. The instruction is 5 bytes long (`e8 77 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 12 of 44, line 69: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff64f111489 <main.main_Next+29>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64f11148b     <main.main_Next+31>
* rbx 0x1                1                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668610           6718992                es     0x2b               43
  rbp 0x7ff64f117058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6685a0           6718880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4026000000000000
0x5ffe70:    0x000000000066b8b0    0x000000000066b4f8
0x5ffe80:    0x00007ff64f117050    0x00007ff64f1110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/38xb 0x7ff64f113000
0x7ff64f113000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x7ff64f113008 <__data_start__+8>:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x7ff64f113010 <Right>:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x7ff64f113018 <Right+8>:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x7ff64f113020 <Form>:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** `ebx` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `rbx` was `0x0` and is now `0x1`. `rip` was `0x7ff64f111489` and is now `0x7ff64f11148b`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 44, line 70: `cmp ebx, 4`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff64f11148b <main.main_Next+31>:    cmp    ebx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64f11148e     <main.main_Next+34>
  rbx 0x1                1                      r9  0x2042             8258                 * eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668610           6718992                es     0x2b               43
  rbp 0x7ff64f117058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6685a0           6718880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4026000000000000
0x5ffe70:    0x000000000066b8b0    0x000000000066b4f8
0x5ffe80:    0x00007ff64f117050    0x00007ff64f1110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/38xb 0x7ff64f113000
0x7ff64f113000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x7ff64f113008 <__data_start__+8>:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x7ff64f113010 <Right>:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x7ff64f113018 <Right+8>:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x7ff64f113020 <Form>:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** `cmp` compares `ebx`, which holds `1`, with the number `4`. Secretly it subtracts: 1 − 4 = -3. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff64f11148b` and is now `0x7ff64f11148e`. The instruction is 3 bytes long (`83 fb 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 44, line 71: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff64f11148e <main.main_Next+34>:    jl     0x7ff64f11146c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64f11146c     <main.main_Next>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668610           6718992                es     0x2b               43
  rbp 0x7ff64f117058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6685a0           6718880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4026000000000000
0x5ffe70:    0x000000000066b8b0    0x000000000066b4f8
0x5ffe80:    0x00007ff64f117050    0x00007ff64f1110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/38xb 0x7ff64f113000
0x7ff64f113000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x7ff64f113008 <__data_start__+8>:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x7ff64f113010 <Right>:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x7ff64f113018 <Right+8>:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x7ff64f113020 <Form>:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff64f11148e` and is now `0x7ff64f11146c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 44, line 64: `lea rax, [Sum]`

*load address of the results*

```text
(gdb) x/i $rip
=> 0x7ff64f11146c <main.main_Next>:    lea    rax,[rip+0x5bbd]        # 0x7ff64f117030 <Sum>
(gdb) stepi
(gdb) info registers
* rax 0x7ff64f117030     140695865225264        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64f111473     <main.main_Next+7>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668610           6718992                es     0x2b               43
  rbp 0x7ff64f117058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6685a0           6718880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4026000000000000
0x5ffe70:    0x000000000066b8b0    0x000000000066b4f8
0x5ffe80:    0x00007ff64f117050    0x00007ff64f1110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/38xb 0x7ff64f113000
0x7ff64f113000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x7ff64f113008 <__data_start__+8>:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x7ff64f113010 <Right>:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x7ff64f113018 <Right+8>:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x7ff64f113020 <Form>:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff64f117030` goes into `rax`.
- **Registers:**  `rax` was `0x3` and is now `0x7ff64f117030`. `rip` was `0x7ff64f11146c` and is now `0x7ff64f111473`. The instruction is 7 bytes long (`48 8d 05 bd 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 44, line 65: `cvtss2sd xmm1, dword [rax+rbx*4]`

*load one result*

```text
(gdb) x/i $rip
=> 0x7ff64f111473 <main.main_Next+7>:    cvtss2sd xmm1,DWORD PTR [rax+rbx*4]
(gdb) x/4xb 0x7ff64f117034
0x7ff64f117034 <Sum+4>:    0x00    0x00    0xb0    0x41
(gdb) stepi
(gdb) info registers
  rax 0x7ff64f117030     140695865225264        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64f111478     <main.main_Next+12>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668610           6718992                es     0x2b               43
  rbp 0x7ff64f117058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6685a0           6718880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4026000000000000
0x5ffe70:    0x000000000066b8b0    0x000000000066b4f8
0x5ffe80:    0x00007ff64f117050    0x00007ff64f1110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff64f117034
0x7ff64f117034 <Sum+4>:    0x00    0x00    0xb0    0x41
(gdb) x/38xb 0x7ff64f113000
0x7ff64f113000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x7ff64f113008 <__data_start__+8>:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x7ff64f113010 <Right>:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x7ff64f113018 <Right+8>:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x7ff64f113020 <Form>:    0x25    0x2e    0x30    0x66    0x20    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4036, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4036, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40360000, 0x0, 0x0}, v2_double = {0x4036000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x36, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4036, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40360000, 0x0, 0x0}, v2_int64 = {0x4036000000000000, 0x0}, uint128 = 0x4036000000000000}
```

- **What:** First the processor works out the address. `rax` holds `0x7ff64f117030` and `rbx` holds `1`. It calculates `rax+rbx*4` and gets `0x7ff64f117034`. It makes a double (8 bytes) from the float 22. The result is 22. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff64f111473` and is now `0x7ff64f111478`. The instruction is 5 bytes long (`f3 0f 5a 0c 98`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff64f117034`: `00 00 b0 41`. The lowest byte stands first. Reading does not change them. As a float that is 22.

#### Step 17 of 44, line 66: `movq rdx, xmm1`

*Windows wants a copy*

```text
(gdb) x/i $rip
=> 0x7ff64f111478 <main.main_Next+12>:    movq   rdx,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x7ff64f117030     140695865225264        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64f11147d     <main.main_Next+17>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x1                1                      cs     0x33               51
* rdx 0x4036000000000000 4626885667169763328    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668610           6718992                es     0x2b               43
  rbp 0x7ff64f117058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6685a0           6718880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4026000000000000
0x5ffe70:    0x000000000066b8b0    0x000000000066b4f8
0x5ffe80:    0x00007ff64f117050    0x00007ff64f1110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/38xb 0x7ff64f113000
0x7ff64f113000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x7ff64f113008 <__data_start__+8>:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x7ff64f113010 <Right>:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x7ff64f113018 <Right+8>:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x7ff64f113020 <Form>:    0x25    0x2e    0x30    0x66    0x20    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4036, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4036, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40360000, 0x0, 0x0}, v2_double = {0x4036000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x36, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4036, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40360000, 0x0, 0x0}, v2_int64 = {0x4036000000000000, 0x0}, uint128 = 0x4036000000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm1` into `rdx`: `0x4036000000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `rdx` was `0x10000` and is now `0x4036000000000000`. `rip` was `0x7ff64f111478` and is now `0x7ff64f11147d`. The instruction is 5 bytes long (`66 48 0f 7e ca`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 44, line 67: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff64f11147d <main.main_Next+17>:    lea    rcx,[rip+0x1b9c]        # 0x7ff64f113020 <Form>
(gdb) stepi
(gdb) info registers
  rax 0x7ff64f117030     140695865225264        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64f111484     <main.main_Next+24>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
* rcx 0x7ff64f113020     140695865208864        r10 0x1                1                      cs     0x33               51
  rdx 0x4036000000000000 4626885667169763328    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668610           6718992                es     0x2b               43
  rbp 0x7ff64f117058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6685a0           6718880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4026000000000000
0x5ffe70:    0x000000000066b8b0    0x000000000066b4f8
0x5ffe80:    0x00007ff64f117050    0x00007ff64f1110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/38xb 0x7ff64f113000
0x7ff64f113000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x7ff64f113008 <__data_start__+8>:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x7ff64f113010 <Right>:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x7ff64f113018 <Right+8>:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x7ff64f113020 <Form>:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff64f113020` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff64f113020`. `rip` was `0x7ff64f11147d` and is now `0x7ff64f111484`. The instruction is 7 bytes long (`48 8d 0d 9c 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 44, line 68: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff64f111484 <main.main_Next+24>:    call   0x7ff64f112600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64f111489     <main.main_Next+29>
  rbx 0x1                1                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ff880           6289536                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668610           6718992                es     0x2b               43
  rbp 0x7ff64f117058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6685a0           6718880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4036000000000000
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff64f117050    0x00007ff64f1110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/38xb 0x7ff64f113000
0x7ff64f113000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x7ff64f113008 <__data_start__+8>:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x7ff64f113010 <Right>:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x7ff64f113018 <Right+8>:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x7ff64f113020 <Form>:    0x25    0x2e    0x30    0x66    0x20    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x4abc, 0x7254, 0xc51f, 0x3e43, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x4abc, 0x7254, 0xc51f, 0x3e43, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x72544abc, 0x3e43c51f, 0x0, 0x0}, v2_double = {0x3e43c51f72544abc, 0x0}, v16_int8 = {0xbc, 0x4a, 0x54, 0x72, 0x1f, 0xc5, 0x43, 0x3e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x4abc, 0x7254, 0xc51f, 0x3e43, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x72544abc, 0x3e43c51f, 0x0, 0x0}, v2_int64 = {0x3e43c51f72544abc, 0x0}, uint128 = 0x3e43c51f72544abc}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3fd00000, 0x0, 0x0}, v2_double = {0x3fd0000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xd0, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3fd00000, 0x0, 0x0}, v2_int64 = {0x3fd0000000000000, 0x0}, uint128 = 0x3fd0000000000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x3e25, 0xde62, 0xef3f, 0x3e23, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x3e25, 0xde62, 0xef3f, 0x3e23, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xde623e25, 0x3e23ef3f, 0x0, 0x0}, v2_double = {0x3e23ef3fde623e25, 0x0}, v16_int8 = {0x25, 0x3e, 0x62, 0xde, 0x3f, 0xef, 0x23, 0x3e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x3e25, 0xde62, 0xef3f, 0x3e23, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xde623e25, 0x3e23ef3f, 0x0, 0x0}, v2_int64 = {0x3e23ef3fde623e25, 0x0}, uint128 = 0x3e23ef3fde623e25}
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff64f117030` and is now `0x3`. `rcx` was `0x7ff64f113020` and is now `0x5ffdb0`. `rdx` was `0x4036000000000000` and is now `0x10000`. `r10` was `0x1` and is now `0x5ff880`. `rip` was `0x7ff64f111484` and is now `0x7ff64f111489`. The instruction is 5 bytes long (`e8 77 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 20 of 44, line 69: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff64f111489 <main.main_Next+29>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64f11148b     <main.main_Next+31>
* rbx 0x2                2                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668610           6718992                es     0x2b               43
  rbp 0x7ff64f117058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6685a0           6718880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4036000000000000
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff64f117050    0x00007ff64f1110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/38xb 0x7ff64f113000
0x7ff64f113000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x7ff64f113008 <__data_start__+8>:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x7ff64f113010 <Right>:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x7ff64f113018 <Right+8>:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x7ff64f113020 <Form>:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** `ebx` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `rbx` was `0x1` and is now `0x2`. `rip` was `0x7ff64f111489` and is now `0x7ff64f11148b`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 44, line 70: `cmp ebx, 4`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff64f11148b <main.main_Next+31>:    cmp    ebx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64f11148e     <main.main_Next+34>
  rbx 0x2                2                      r9  0x2042             8258                 * eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668610           6718992                es     0x2b               43
  rbp 0x7ff64f117058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6685a0           6718880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4036000000000000
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff64f117050    0x00007ff64f1110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/38xb 0x7ff64f113000
0x7ff64f113000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x7ff64f113008 <__data_start__+8>:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x7ff64f113010 <Right>:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x7ff64f113018 <Right+8>:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x7ff64f113020 <Form>:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** `cmp` compares `ebx`, which holds `2`, with the number `4`. Secretly it subtracts: 2 − 4 = -2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff64f11148b` and is now `0x7ff64f11148e`. The instruction is 3 bytes long (`83 fb 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 44, line 71: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff64f11148e <main.main_Next+34>:    jl     0x7ff64f11146c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64f11146c     <main.main_Next>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668610           6718992                es     0x2b               43
  rbp 0x7ff64f117058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6685a0           6718880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4036000000000000
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff64f117050    0x00007ff64f1110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/38xb 0x7ff64f113000
0x7ff64f113000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x7ff64f113008 <__data_start__+8>:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x7ff64f113010 <Right>:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x7ff64f113018 <Right+8>:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x7ff64f113020 <Form>:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff64f11148e` and is now `0x7ff64f11146c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 44, line 64: `lea rax, [Sum]`

*load address of the results*

```text
(gdb) x/i $rip
=> 0x7ff64f11146c <main.main_Next>:    lea    rax,[rip+0x5bbd]        # 0x7ff64f117030 <Sum>
(gdb) stepi
(gdb) info registers
* rax 0x7ff64f117030     140695865225264        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64f111473     <main.main_Next+7>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668610           6718992                es     0x2b               43
  rbp 0x7ff64f117058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6685a0           6718880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4036000000000000
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff64f117050    0x00007ff64f1110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/38xb 0x7ff64f113000
0x7ff64f113000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x7ff64f113008 <__data_start__+8>:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x7ff64f113010 <Right>:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x7ff64f113018 <Right+8>:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x7ff64f113020 <Form>:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff64f117030` goes into `rax`.
- **Registers:**  `rax` was `0x3` and is now `0x7ff64f117030`. `rip` was `0x7ff64f11146c` and is now `0x7ff64f111473`. The instruction is 7 bytes long (`48 8d 05 bd 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 44, line 65: `cvtss2sd xmm1, dword [rax+rbx*4]`

*load one result*

```text
(gdb) x/i $rip
=> 0x7ff64f111473 <main.main_Next+7>:    cvtss2sd xmm1,DWORD PTR [rax+rbx*4]
(gdb) x/4xb 0x7ff64f117038
0x7ff64f117038 <Sum+8>:    0x00    0x00    0x04    0x42
(gdb) stepi
(gdb) info registers
  rax 0x7ff64f117030     140695865225264        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64f111478     <main.main_Next+12>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668610           6718992                es     0x2b               43
  rbp 0x7ff64f117058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6685a0           6718880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4036000000000000
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff64f117050    0x00007ff64f1110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff64f117038
0x7ff64f117038 <Sum+8>:    0x00    0x00    0x04    0x42
(gdb) x/38xb 0x7ff64f113000
0x7ff64f113000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x7ff64f113008 <__data_start__+8>:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x7ff64f113010 <Right>:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x7ff64f113018 <Right+8>:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x7ff64f113020 <Form>:    0x25    0x2e    0x30    0x66    0x20    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x8000, 0x4040, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x8000, 0x4040, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40408000, 0x0, 0x0}, v2_double = {0x4040800000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x40, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x8000, 0x4040, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40408000, 0x0, 0x0}, v2_int64 = {0x4040800000000000, 0x0}, uint128 = 0x4040800000000000}
```

- **What:** First the processor works out the address. `rax` holds `0x7ff64f117030` and `rbx` holds `2`. It calculates `rax+rbx*4` and gets `0x7ff64f117038`. It makes a double (8 bytes) from the float 33. The result is 33. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff64f111473` and is now `0x7ff64f111478`. The instruction is 5 bytes long (`f3 0f 5a 0c 98`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff64f117038`: `00 00 04 42`. The lowest byte stands first. Reading does not change them. As a float that is 33.

#### Step 25 of 44, line 66: `movq rdx, xmm1`

*Windows wants a copy*

```text
(gdb) x/i $rip
=> 0x7ff64f111478 <main.main_Next+12>:    movq   rdx,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x7ff64f117030     140695865225264        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64f11147d     <main.main_Next+17>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
* rdx 0x4040800000000000 4629841154425225216    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668610           6718992                es     0x2b               43
  rbp 0x7ff64f117058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6685a0           6718880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4036000000000000
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff64f117050    0x00007ff64f1110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/38xb 0x7ff64f113000
0x7ff64f113000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x7ff64f113008 <__data_start__+8>:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x7ff64f113010 <Right>:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x7ff64f113018 <Right+8>:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x7ff64f113020 <Form>:    0x25    0x2e    0x30    0x66    0x20    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x8000, 0x4040, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x8000, 0x4040, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40408000, 0x0, 0x0}, v2_double = {0x4040800000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x40, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x8000, 0x4040, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40408000, 0x0, 0x0}, v2_int64 = {0x4040800000000000, 0x0}, uint128 = 0x4040800000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm1` into `rdx`: `0x4040800000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `rdx` was `0x10000` and is now `0x4040800000000000`. `rip` was `0x7ff64f111478` and is now `0x7ff64f11147d`. The instruction is 5 bytes long (`66 48 0f 7e ca`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 44, line 67: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff64f11147d <main.main_Next+17>:    lea    rcx,[rip+0x1b9c]        # 0x7ff64f113020 <Form>
(gdb) stepi
(gdb) info registers
  rax 0x7ff64f117030     140695865225264        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64f111484     <main.main_Next+24>
  rbx 0x2                2                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
* rcx 0x7ff64f113020     140695865208864        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x4040800000000000 4629841154425225216    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668610           6718992                es     0x2b               43
  rbp 0x7ff64f117058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6685a0           6718880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4036000000000000
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff64f117050    0x00007ff64f1110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/38xb 0x7ff64f113000
0x7ff64f113000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x7ff64f113008 <__data_start__+8>:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x7ff64f113010 <Right>:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x7ff64f113018 <Right+8>:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x7ff64f113020 <Form>:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff64f113020` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff64f113020`. `rip` was `0x7ff64f11147d` and is now `0x7ff64f111484`. The instruction is 7 bytes long (`48 8d 0d 9c 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 44, line 68: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff64f111484 <main.main_Next+24>:    call   0x7ff64f112600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64f111489     <main.main_Next+29>
  rbx 0x2                2                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668610           6718992                es     0x2b               43
  rbp 0x7ff64f117058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6685a0           6718880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4040800000000000
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff64f117050    0x00007ff64f1110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/38xb 0x7ff64f113000
0x7ff64f113000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x7ff64f113008 <__data_start__+8>:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x7ff64f113010 <Right>:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x7ff64f113018 <Right+8>:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x7ff64f113020 <Form>:    0x25    0x2e    0x30    0x66    0x20    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xb382, 0xb9fe, 0x975d, 0x3e2c, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xb382, 0xb9fe, 0x975d, 0x3e2c, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xb9feb382, 0x3e2c975d, 0x0, 0x0}, v2_double = {0x3e2c975db9feb382, 0x0}, v16_int8 = {0x82, 0xb3, 0xfe, 0xb9, 0x5d, 0x97, 0x2c, 0x3e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xb382, 0xb9fe, 0x975d, 0x3e2c, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xb9feb382, 0x3e2c975d, 0x0, 0x0}, v2_int64 = {0x3e2c975db9feb382, 0x0}, uint128 = 0x3e2c975db9feb382}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xcdae, 0xd5fa, 0xeb0f, 0x3e28, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xcdae, 0xd5fa, 0xeb0f, 0x3e28, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xd5facdae, 0x3e28eb0f, 0x0, 0x0}, v2_double = {0x3e28eb0fd5facdae, 0x0}, v16_int8 = {0xae, 0xcd, 0xfa, 0xd5, 0xf, 0xeb, 0x28, 0x3e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xcdae, 0xd5fa, 0xeb0f, 0x3e28, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xd5facdae, 0x3e28eb0f, 0x0, 0x0}, v2_int64 = {0x3e28eb0fd5facdae, 0x0}, uint128 = 0x3e28eb0fd5facdae}
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff64f117030` and is now `0x3`. `rcx` was `0x7ff64f113020` and is now `0x5ffdb0`. `rdx` was `0x4040800000000000` and is now `0x10000`. `rip` was `0x7ff64f111484` and is now `0x7ff64f111489`. The instruction is 5 bytes long (`e8 77 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 28 of 44, line 69: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff64f111489 <main.main_Next+29>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64f11148b     <main.main_Next+31>
* rbx 0x3                3                      r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668610           6718992                es     0x2b               43
  rbp 0x7ff64f117058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6685a0           6718880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4040800000000000
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff64f117050    0x00007ff64f1110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/38xb 0x7ff64f113000
0x7ff64f113000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x7ff64f113008 <__data_start__+8>:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x7ff64f113010 <Right>:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x7ff64f113018 <Right+8>:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x7ff64f113020 <Form>:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** `ebx` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `rbx` was `0x2` and is now `0x3`. `rip` was `0x7ff64f111489` and is now `0x7ff64f11148b`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 44, line 70: `cmp ebx, 4`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff64f11148b <main.main_Next+31>:    cmp    ebx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64f11148e     <main.main_Next+34>
  rbx 0x3                3                      r9  0x2042             8258                 * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668610           6718992                es     0x2b               43
  rbp 0x7ff64f117058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6685a0           6718880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4040800000000000
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff64f117050    0x00007ff64f1110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/38xb 0x7ff64f113000
0x7ff64f113000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x7ff64f113008 <__data_start__+8>:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x7ff64f113010 <Right>:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x7ff64f113018 <Right+8>:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x7ff64f113020 <Form>:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** `cmp` compares `ebx`, which holds `3`, with the number `4`. Secretly it subtracts: 3 − 4 = -1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff64f11148b` and is now `0x7ff64f11148e`. The instruction is 3 bytes long (`83 fb 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 44, line 71: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff64f11148e <main.main_Next+34>:    jl     0x7ff64f11146c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64f11146c     <main.main_Next>
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668610           6718992                es     0x2b               43
  rbp 0x7ff64f117058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6685a0           6718880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4040800000000000
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff64f117050    0x00007ff64f1110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/38xb 0x7ff64f113000
0x7ff64f113000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x7ff64f113008 <__data_start__+8>:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x7ff64f113010 <Right>:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x7ff64f113018 <Right+8>:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x7ff64f113020 <Form>:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff64f11148e` and is now `0x7ff64f11146c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 44, line 64: `lea rax, [Sum]`

*load address of the results*

```text
(gdb) x/i $rip
=> 0x7ff64f11146c <main.main_Next>:    lea    rax,[rip+0x5bbd]        # 0x7ff64f117030 <Sum>
(gdb) stepi
(gdb) info registers
* rax 0x7ff64f117030     140695865225264        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64f111473     <main.main_Next+7>
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668610           6718992                es     0x2b               43
  rbp 0x7ff64f117058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6685a0           6718880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4040800000000000
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff64f117050    0x00007ff64f1110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/38xb 0x7ff64f113000
0x7ff64f113000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x7ff64f113008 <__data_start__+8>:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x7ff64f113010 <Right>:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x7ff64f113018 <Right+8>:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x7ff64f113020 <Form>:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff64f117030` goes into `rax`.
- **Registers:**  `rax` was `0x3` and is now `0x7ff64f117030`. `rip` was `0x7ff64f11146c` and is now `0x7ff64f111473`. The instruction is 7 bytes long (`48 8d 05 bd 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 44, line 65: `cvtss2sd xmm1, dword [rax+rbx*4]`

*load one result*

```text
(gdb) x/i $rip
=> 0x7ff64f111473 <main.main_Next+7>:    cvtss2sd xmm1,DWORD PTR [rax+rbx*4]
(gdb) x/4xb 0x7ff64f11703c
0x7ff64f11703c <Sum+12>:    0x00    0x00    0x30    0x42
(gdb) stepi
(gdb) info registers
  rax 0x7ff64f117030     140695865225264        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64f111478     <main.main_Next+12>
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668610           6718992                es     0x2b               43
  rbp 0x7ff64f117058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6685a0           6718880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4040800000000000
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff64f117050    0x00007ff64f1110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff64f11703c
0x7ff64f11703c <Sum+12>:    0x00    0x00    0x30    0x42
(gdb) x/38xb 0x7ff64f113000
0x7ff64f113000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x7ff64f113008 <__data_start__+8>:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x7ff64f113010 <Right>:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x7ff64f113018 <Right+8>:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x7ff64f113020 <Form>:    0x25    0x2e    0x30    0x66    0x20    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4046, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4046, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40460000, 0x0, 0x0}, v2_double = {0x4046000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x46, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4046, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40460000, 0x0, 0x0}, v2_int64 = {0x4046000000000000, 0x0}, uint128 = 0x4046000000000000}
```

- **What:** First the processor works out the address. `rax` holds `0x7ff64f117030` and `rbx` holds `3`. It calculates `rax+rbx*4` and gets `0x7ff64f11703c`. It makes a double (8 bytes) from the float 44. The result is 44. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff64f111473` and is now `0x7ff64f111478`. The instruction is 5 bytes long (`f3 0f 5a 0c 98`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff64f11703c`: `00 00 30 42`. The lowest byte stands first. Reading does not change them. As a float that is 44.

#### Step 33 of 44, line 66: `movq rdx, xmm1`

*Windows wants a copy*

```text
(gdb) x/i $rip
=> 0x7ff64f111478 <main.main_Next+12>:    movq   rdx,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x7ff64f117030     140695865225264        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64f11147d     <main.main_Next+17>
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
* rdx 0x4046000000000000 4631389266797133824    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668610           6718992                es     0x2b               43
  rbp 0x7ff64f117058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6685a0           6718880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4040800000000000
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff64f117050    0x00007ff64f1110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/38xb 0x7ff64f113000
0x7ff64f113000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x7ff64f113008 <__data_start__+8>:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x7ff64f113010 <Right>:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x7ff64f113018 <Right+8>:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x7ff64f113020 <Form>:    0x25    0x2e    0x30    0x66    0x20    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4046, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4046, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40460000, 0x0, 0x0}, v2_double = {0x4046000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x46, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4046, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40460000, 0x0, 0x0}, v2_int64 = {0x4046000000000000, 0x0}, uint128 = 0x4046000000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm1` into `rdx`: `0x4046000000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `rdx` was `0x10000` and is now `0x4046000000000000`. `rip` was `0x7ff64f111478` and is now `0x7ff64f11147d`. The instruction is 5 bytes long (`66 48 0f 7e ca`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 44, line 67: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff64f11147d <main.main_Next+17>:    lea    rcx,[rip+0x1b9c]        # 0x7ff64f113020 <Form>
(gdb) stepi
(gdb) info registers
  rax 0x7ff64f117030     140695865225264        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64f111484     <main.main_Next+24>
  rbx 0x3                3                      r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
* rcx 0x7ff64f113020     140695865208864        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x4046000000000000 4631389266797133824    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668610           6718992                es     0x2b               43
  rbp 0x7ff64f117058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6685a0           6718880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4040800000000000
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff64f117050    0x00007ff64f1110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/38xb 0x7ff64f113000
0x7ff64f113000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x7ff64f113008 <__data_start__+8>:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x7ff64f113010 <Right>:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x7ff64f113018 <Right+8>:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x7ff64f113020 <Form>:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff64f113020` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff64f113020`. `rip` was `0x7ff64f11147d` and is now `0x7ff64f111484`. The instruction is 7 bytes long (`48 8d 0d 9c 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 44, line 68: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff64f111484 <main.main_Next+24>:    call   0x7ff64f112600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64f111489     <main.main_Next+29>
  rbx 0x3                3                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668610           6718992                es     0x2b               43
  rbp 0x7ff64f117058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6685a0           6718880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4046000000000000
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff64f117050    0x00007ff64f1110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/38xb 0x7ff64f113000
0x7ff64f113000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x7ff64f113008 <__data_start__+8>:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x7ff64f113010 <Right>:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x7ff64f113018 <Right+8>:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x7ff64f113020 <Form>:    0x25    0x2e    0x30    0x66    0x20    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x6e9e, 0x703a, 0x413, 0x3e45, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6e9e, 0x703a, 0x413, 0x3e45, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x703a6e9e, 0x3e450413, 0x0, 0x0}, v2_double = {0x3e450413703a6e9e, 0x0}, v16_int8 = {0x9e, 0x6e, 0x3a, 0x70, 0x13, 0x4, 0x45, 0x3e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x6e9e, 0x703a, 0x413, 0x3e45, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x703a6e9e, 0x3e450413, 0x0, 0x0}, v2_int64 = {0x3e450413703a6e9e, 0x0}, uint128 = 0x3e450413703a6e9e}
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff64f117030` and is now `0x3`. `rcx` was `0x7ff64f113020` and is now `0x5ffdb0`. `rdx` was `0x4046000000000000` and is now `0x10000`. `rip` was `0x7ff64f111484` and is now `0x7ff64f111489`. The instruction is 5 bytes long (`e8 77 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=0`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 36 of 44, line 69: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff64f111489 <main.main_Next+29>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64f11148b     <main.main_Next+31>
* rbx 0x4                4                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668610           6718992                es     0x2b               43
  rbp 0x7ff64f117058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6685a0           6718880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4046000000000000
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff64f117050    0x00007ff64f1110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/38xb 0x7ff64f113000
0x7ff64f113000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x7ff64f113008 <__data_start__+8>:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x7ff64f113010 <Right>:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x7ff64f113018 <Right+8>:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x7ff64f113020 <Form>:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** `ebx` held `3`. `inc` adds 1, and now it holds `4`.
- **Registers:**  `rbx` was `0x3` and is now `0x4`. `rip` was `0x7ff64f111489` and is now `0x7ff64f11148b`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 44, line 70: `cmp ebx, 4`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff64f11148b <main.main_Next+31>:    cmp    ebx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64f11148e     <main.main_Next+34>
  rbx 0x4                4                      r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668610           6718992                es     0x2b               43
  rbp 0x7ff64f117058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6685a0           6718880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4046000000000000
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff64f117050    0x00007ff64f1110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/38xb 0x7ff64f113000
0x7ff64f113000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x7ff64f113008 <__data_start__+8>:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x7ff64f113010 <Right>:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x7ff64f113018 <Right+8>:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x7ff64f113020 <Form>:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** `cmp` compares `ebx`, which holds `4`, with the number `4`. Secretly it subtracts: 4 − 4 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff64f11148b` and is now `0x7ff64f11148e`. The instruction is 3 bytes long (`83 fb 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 44, line 71: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff64f11148e <main.main_Next+34>:    jl     0x7ff64f11146c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64f111490     <main.main_Next+36>
  rbx 0x4                4                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668610           6718992                es     0x2b               43
  rbp 0x7ff64f117058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6685a0           6718880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4046000000000000
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff64f117050    0x00007ff64f1110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/38xb 0x7ff64f113000
0x7ff64f113000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x7ff64f113008 <__data_start__+8>:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x7ff64f113010 <Right>:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x7ff64f113018 <Right+8>:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x7ff64f113020 <Form>:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff64f11148e` and is now `0x7ff64f111490`. The instruction is 2 bytes long (`7c dc`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 44, line 72: `mov ecx, 10`

*load the letter*

```text
(gdb) x/i $rip
=> 0x7ff64f111490 <main.main_Next+36>:    mov    ecx,0xa
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64f111495     <main.main_Next+41>
  rbx 0x4                4                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
* rcx 0xa                10                     r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668610           6718992                es     0x2b               43
  rbp 0x7ff64f117058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6685a0           6718880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4046000000000000
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff64f117050    0x00007ff64f1110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/38xb 0x7ff64f113000
0x7ff64f113000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x7ff64f113008 <__data_start__+8>:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x7ff64f113010 <Right>:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x7ff64f113018 <Right+8>:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x7ff64f113020 <Form>:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** It puts the number 10 (in hex `0xa`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffdb0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0xa`. `rip` was `0x7ff64f111490` and is now `0x7ff64f111495`. The instruction is 5 bytes long (`b9 0a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 44, line 73: `call putchar`

*end the line*

```text
(gdb) x/i $rip
=> 0x7ff64f111495 <main.main_Next+41>:    call   0x7ff64f112790 <putchar>
(gdb) nexti
(gdb) info registers
* rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64f11149a     <main.main_Pop_Regi…
  rbx 0x4                4                    * r9  0x1                1                    * eflags 0x206              [ PF IF ]
* rcx 0x5ffe10           6290960              * r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668610           6718992                es     0x2b               43
  rbp 0x7ff64f117058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6685a0           6718880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4046000000000000
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff64f117050    0x00007ff64f1110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/38xb 0x7ff64f113000
0x7ff64f113000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x7ff64f113008 <__data_start__+8>:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x7ff64f113010 <Right>:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x7ff64f113018 <Right+8>:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x7ff64f113020 <Form>:    0x25    0x2e    0x30    0x66    0x20    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x80b0, 0x15fe, 0x7ffd, 0x0, 0xaaf0, 0x66, 0x0, 0x0}, v8_half = {0x80b0, 0x15fe, 0x7ffd, 0x0, 0xaaf0, 0x66, 0x0, 0x0}, v4_float = {0x15fe80b0, 0x7ffd, 0x66aaf0, 0x0}, v2_double = {0x7ffd15fe80b0, 0x66aaf0}, v16_int8 = {0xb0, 0x80, 0xfe, 0x15, 0xfd, 0x7f, 0x0, 0x0, 0xf0, 0xaa, 0x66, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x80b0, 0x15fe, 0x7ffd, 0x0, 0xaaf0, 0x66, 0x0, 0x0}, v4_int32 = {0x15fe80b0, 0x7ffd, 0x66aaf0, 0x0}, v2_int64 = {0x7ffd15fe80b0, 0x66aaf0}, uint128 = 0x66aaf000007ffd15fe80b0}
```

- **What:** It calls a function that we did not write: `putchar`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 10 (in hex `0xa`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0xa`. `rcx` was `0xa` and is now `0x5ffe10`. `r9` was `0x2042` and is now `0x1`. `r10` was `0x5ff880` and is now `0x7ffd15fe9e80`. `rip` was `0x7ff64f111495` and is now `0x7ff64f11149a`. The instruction is 5 bytes long (`e8 f6 12 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 41 of 44, line 75: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff64f11149a <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64f11149c     <main.main_Pop_Regi…
  rbx 0x4                4                      r9  0x1                1                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffe10           6290960                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668610           6718992                es     0x2b               43
  rbp 0x7ff64f117058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6685a0           6718880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4046000000000000
0x5ffe70:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe80:    0x00007ff64f117050    0x00007ff64f1110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/38xb 0x7ff64f113000
0x7ff64f113000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x7ff64f113008 <__data_start__+8>:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x7ff64f113010 <Right>:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x7ff64f113018 <Right+8>:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x7ff64f113020 <Form>:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 10 (in hex `0xa`).
- **Registers:**  `rax` was `0xa` and is now `0x0`. `rip` was `0x7ff64f11149a` and is now `0x7ff64f11149c`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 44, line 76: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff64f11149c <main.main_Pop_Registers+2>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64f1114a0     <main.main_Pop_Regi…
  rbx 0x4                4                      r9  0x1                1                    * eflags 0x202              [ IF ]
  rcx 0x5ffe10           6290960                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668610           6718992                es     0x2b               43
  rbp 0x7ff64f117058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x6685a0           6718880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff64f117050    0x00007ff64f1110c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff64f1114b0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/38xb 0x7ff64f113000
0x7ff64f113000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x7ff64f113008 <__data_start__+8>:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x7ff64f113010 <Right>:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x7ff64f113018 <Right+8>:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x7ff64f113020 <Form>:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 + 32 = 6291072 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe80`. `rip` was `0x7ff64f11149c` and is now `0x7ff64f1114a0`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 43 of 44, line 77: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff64f1114a0 <main.main_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64f1114a1     <main.main_Pop_Regi…
* rbx 0x7ff64f117050     140695865225296        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x5ffe10           6290960                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668610           6718992                es     0x2b               43
  rbp 0x7ff64f117058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x6685a0           6718880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff64f1110c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff64f1114b0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/38xb 0x7ff64f113000
0x7ff64f113000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x7ff64f113008 <__data_start__+8>:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x7ff64f113010 <Right>:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x7ff64f113018 <Right+8>:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x7ff64f113020 <Form>:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff64f117050`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0x4` and is now `0x7ff64f117050`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff64f1114a0` and is now `0x7ff64f1114a1`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `50 70 11 4f f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 44 of 44, line 78: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff64f1114a1 <main.main_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64f1110c9     <__tmainCRTStartup+…
  rbx 0x7ff64f117050     140695865225296        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x5ffe10           6290960                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x668610           6718992                es     0x2b               43
  rbp 0x7ff64f117058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x6685a0           6718880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff64f1114b0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/38xb 0x7ff64f113000
0x7ff64f113000 <__data_start__>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x7ff64f113008 <__data_start__+8>:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x7ff64f113010 <Right>:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x7ff64f113018 <Right+8>:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x7ff64f113020 <Form>:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff64f1110c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff64f1114a1` and is now `0x7ff64f1110c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 11 4f f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `race.asm`: the source code

```nasm
;
; FILE: race.asm
;
; DESCRIPTION:
; Adds a million numbers in two ways and measures.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern clock                                                    ; gives the time that was used
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

COUNT                         equ 1024*1024                     ; how many numbers
ROUNDS                        equ 200                           ; how often

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "one by one %.0f, four at once %.0f", 10, 0         ; both sums
Text_Time:
  db        "clock ticks: %d and %d", 10, 0                     ; both times

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
  alignb    16                                                  ; begin at a multiple of 16
Numbers:
  resd      COUNT                                               ; a million numbers
Sum_1:
  resd      1                                                   ; first sum
Sum_2:
  resd      1                                                   ; second sum

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Adds all numbers one by one.
;
; @details Each addition waits for the one before.
;
; @param   None
; @retval  xmm0  the sum
;
Add_Single:
.Add_Single_Start:
  lea       rax, [Numbers]                                      ; load address of the list
  xorps     xmm0, xmm0                                          ; nothing is added yet
  mov       r10d, COUNT                                         ; load the count
.Add_Single_Next:
  addss     xmm0, [rax]                                         ; add one number
  add       rax, 4                                              ; go to the next one
  dec       r10d                                                ; one number less
  jnz       .Add_Single_Next                                    ; repeat for all
  ret                                                           ; return to caller

;
; @brief   Adds always four numbers at once.
;
; @details At the end the four sums become one.
;
; @param   None
; @retval  xmm0  the sum
;
Add_Four:
.Add_Four_Start:
  lea       rax, [Numbers]                                      ; load address of the list
  xorps     xmm0, xmm0                                          ; four sums, all 0
  mov       r10d, COUNT/4                                       ; load the count of the groups
.Add_Four_Next:
  addps     xmm0, [rax]                                         ; add four numbers
  add       rax, 16                                             ; go to the next group
  dec       r10d                                                ; one group less
  jnz       .Add_Four_Next                                      ; repeat for all
.Add_Four_Collect:
  haddps    xmm0, xmm0                                          ; four sums become two
  haddps    xmm0, xmm0                                          ; two sums become one
  ret                                                           ; return to caller

;
; @brief   Compares both ways 200 times.
;
; @details The time is different on every computer, so only the sums are tested.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rax, [Numbers]                                      ; load address of the list
  xor       ecx, ecx                                            ; begin with number 0
.main_Fill:
  mov       dword [rax+rcx*4], __?float32?__(1.0)               ; store 1.0
  inc       ecx                                                 ; go to the next one
  cmp       ecx, COUNT                                          ; compare with the count
  jl        .main_Fill                                          ; repeat for all
.main_Single:
  call      clock                                               ; read the clock
  mov       ebx, eax                                            ; keep it
  mov       r12d, ROUNDS                                        ; load the rounds
.main_Single_Round:
  call      Add_Single                                          ; one by one
  dec       r12d                                                ; one round less
  jnz       .main_Single_Round                                  ; repeat for all
  movss     [Sum_1], xmm0                                       ; keep the sum
  call      clock                                               ; read the clock
  sub       eax, ebx                                            ; the time that has passed
  mov       r13d, eax                                           ; keep it
.main_Four:
  call      clock                                               ; read the clock
  mov       ebx, eax                                            ; keep it
  mov       r12d, ROUNDS                                        ; load the rounds
.main_Four_Round:
  call      Add_Four                                            ; four at once
  dec       r12d                                                ; one round less
  jnz       .main_Four_Round                                    ; repeat for all
  movss     [Sum_2], xmm0                                       ; keep the sum
  call      clock                                               ; read the clock
  sub       eax, ebx                                            ; the time that has passed
  mov       ebx, eax                                            ; keep it
.main_Show:
  cvtss2sd  xmm1, [Sum_1]                                       ; load the first sum
  movq      rdx, xmm1                                           ; Windows wants a copy
  cvtss2sd  xmm2, [Sum_2]                                       ; load the second sum
  movq      r8, xmm2                                            ; Windows wants a copy
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
  lea       rcx, [Text_Time]                                    ; load address of the line
  mov       edx, r13d                                           ; load the first time
  mov       r8d, ebx                                            ; load the second time
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                                         | **What it does**                                             |
| -------- | ------------------------------------------------ | ------------------------------------------------------------ |
| 12       | `default rel`                                    | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern clock`                                   | `clock` is not in this file. The linker finds it in a library. |
| 15       | `extern printf`                                  | `printf` is not in this file. The linker finds it in a library. |
| 17       | `global main`                                    | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 19       | `COUNT equ 1024*1024`                            | It gives a number a name: `COUNT` means `1024*1024` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 20       | `ROUNDS equ 200`                                 | It gives a number a name: `ROUNDS` means `200` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 26       | `section .data`                                  | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 27       | `Text:`                                          | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 28       | `db "one by one %.0f, four at once %.0f", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 29       | `Text_Time:`                                     | A name for the memory that follows. In the code, `Text_Time` is the address of its first byte, and `[Text_Time]` is what lies there. |
| 30       | `db "clock ticks: %d and %d", 10, 0`             | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 36       | `section .bss`                                   | From here on NASM reserves room in the part `.bss`. It holds data that is 0 at the start, and it takes no room in the file. |
| 37       | `alignb 16`                                      | It leaves bytes empty until the address is divisible by 16.  |
| 38       | `Numbers:`                                       | A name for the memory that follows. In the code, `Numbers` is the address of its first byte, and `[Numbers]` is what lies there. |
| 39       | `resd COUNT`                                     | It reserves room in memory: `COUNT` times 4 bytes. It is 0 when the program starts. |
| 40       | `Sum_1:`                                         | A name for the memory that follows. In the code, `Sum_1` is the address of its first byte, and `[Sum_1]` is what lies there. |
| 41       | `resd 1`                                         | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 42       | `Sum_2:`                                         | A name for the memory that follows. In the code, `Sum_2` is the address of its first byte, and `[Sum_2]` is what lies there. |
| 43       | `resd 1`                                         | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 49       | `section .text`                                  | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 59       | `Add_Single:`                                    | The function `Add_Single` begins here. What it does: Adds all numbers one by one. |
| 60       | `.Add_Single_Start:`                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Add_Single_Start`. |
| 61       | `lea rax, [Numbers]`                             | It works out the address of `Numbers` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 62       | `xorps xmm0, xmm0`                               | It compares `xmm0` with itself, bit by bit. Equal bits give 0, so all of `xmm0` becomes 0. That is 0.0 as a float. No flag changes. |
| 63       | `mov r10d, COUNT`                                | It puts the number `COUNT` (that is 1024\*1024) into `r10d`. The old number in `r10d` is gone. Writing to `r10d` sets the upper half of `r10` to 0. No flag changes. |
| 64       | `.Add_Single_Next:`                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Add_Single_Next`. |
| 65       | `addss xmm0, [rax]`                              | It adds the number in memory at the address in `rax` to `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 66       | `add rax, 4`                                     | It adds the number 4 to `rax` (8 bytes). The sum stays in `rax`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 67       | `dec r10d`                                       | It subtracts 1 from `r10d` (4 bytes). Writing to `r10d` sets the upper half of `r10` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 68       | `jnz .Add_Single_Next`                           | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Add_Single_Next`. If no, it simply goes on with the next line. |
| 69       | `ret`                                            | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 79       | `Add_Four:`                                      | The function `Add_Four` begins here. What it does: Adds always four numbers at once. |
| 80       | `.Add_Four_Start:`                               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Add_Four_Start`. |
| 81       | `lea rax, [Numbers]`                             | It works out the address of `Numbers` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 82       | `xorps xmm0, xmm0`                               | It compares `xmm0` with itself, bit by bit. Equal bits give 0, so all of `xmm0` becomes 0. That is 0.0 as a float. No flag changes. |
| 83       | `mov r10d, COUNT/4`                              | It puts the number `COUNT/4` into `r10d`. The old number in `r10d` is gone. Writing to `r10d` sets the upper half of `r10` to 0. No flag changes. |
| 84       | `.Add_Four_Next:`                                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Add_Four_Next`. |
| 85       | `addps xmm0, [rax]`                              | It adds the number in memory at the address in `rax` to `xmm0`. These are four pairs of floats at once. The result stays in `xmm0`. No flag changes. |
| 86       | `add rax, 16`                                    | It adds the number 16 to `rax` (8 bytes). The sum stays in `rax`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 87       | `dec r10d`                                       | It subtracts 1 from `r10d` (4 bytes). Writing to `r10d` sets the upper half of `r10` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 88       | `jnz .Add_Four_Next`                             | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Add_Four_Next`. If no, it simply goes on with the next line. |
| 89       | `.Add_Four_Collect:`                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Add_Four_Collect`. |
| 90       | `haddps xmm0, xmm0`                              | It adds neighbors: the floats of `xmm0` in pairs, and the floats of `xmm0` in pairs. The four sums stay in `xmm0`. No flag changes. |
| 91       | `haddps xmm0, xmm0`                              | It adds neighbors: the floats of `xmm0` in pairs, and the floats of `xmm0` in pairs. The four sums stay in `xmm0`. No flag changes. |
| 92       | `ret`                                            | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 102      | `main:`                                          | The function `main` begins here. What it does: Compares both ways 200 times. |
| 103      | `.main_Push_Registers:`                          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 104      | `push rbx`                                       | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 105      | `push r12`                                       | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 106      | `push r13`                                       | It puts the number in `r13` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 107      | `sub rsp, 32`                                    | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 108      | `lea rax, [Numbers]`                             | It works out the address of `Numbers` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 109      | `xor ecx, ecx`                                   | It compares `ecx` with itself, bit by bit. Equal bits give 0, so `ecx` becomes 0. This is the short way to write 0 into a register. Writing to `ecx` sets the upper half of `rcx` to 0. ZF becomes 1. |
| 110      | `.main_Fill:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Fill`. |
| 111      | `mov dword [rax+rcx*4], __?float32?__(1.0)`      | It copies the number `__?float32?__(1.0)` into the memory at the address in `rax` plus `rcx` times 4 (4 bytes). The old number there is gone. No flag changes. |
| 112      | `inc ecx`                                        | It adds 1 to `ecx` (4 bytes). Writing to `ecx` sets the upper half of `rcx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 113      | `cmp ecx, COUNT`                                 | It compares the number in `ecx` (4 bytes) with the number `COUNT` (that is 1024\*1024). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 114      | `jl .main_Fill`                                  | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.main_Fill`. If no, it simply goes on with the next line. |
| 115      | `.main_Single:`                                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Single`. |
| 116      | `call clock`                                     | It calls the function `clock`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `clock`. When `clock` is done, its `ret` comes back to the next line. What `clock` does: gives the time that was used. |
| 117      | `mov ebx, eax`                                   | It copies the number in `eax` into `ebx`. `eax` keeps its number, the old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 118      | `mov r12d, ROUNDS`                               | It puts the number `ROUNDS` (that is 200) into `r12d`. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 119      | `.main_Single_Round:`                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Single_Round`. |
| 120      | `call Add_Single`                                | It calls the function `Add_Single`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Single`. When `Add_Single` is done, its `ret` comes back to the next line. What `Add_Single` does: Adds all numbers one by one. |
| 121      | `dec r12d`                                       | It subtracts 1 from `r12d` (4 bytes). Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 122      | `jnz .main_Single_Round`                         | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Single_Round`. If no, it simply goes on with the next line. |
| 123      | `movss [Sum_1], xmm0`                            | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Sum_1`. No flag changes. |
| 124      | `call clock`                                     | It calls the function `clock`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `clock`. When `clock` is done, its `ret` comes back to the next line. What `clock` does: gives the time that was used. |
| 125      | `sub eax, ebx`                                   | It subtracts the number in `ebx` from `eax` (4 bytes). The difference stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 126      | `mov r13d, eax`                                  | It copies the number in `eax` into `r13d`. `eax` keeps its number, the old number in `r13d` is gone. Writing to `r13d` sets the upper half of `r13` to 0. No flag changes. |
| 127      | `.main_Four:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Four`. |
| 128      | `call clock`                                     | It calls the function `clock`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `clock`. When `clock` is done, its `ret` comes back to the next line. What `clock` does: gives the time that was used. |
| 129      | `mov ebx, eax`                                   | It copies the number in `eax` into `ebx`. `eax` keeps its number, the old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 130      | `mov r12d, ROUNDS`                               | It puts the number `ROUNDS` (that is 200) into `r12d`. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 131      | `.main_Four_Round:`                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Four_Round`. |
| 132      | `call Add_Four`                                  | It calls the function `Add_Four`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Four`. When `Add_Four` is done, its `ret` comes back to the next line. What `Add_Four` does: Adds always four numbers at once. |
| 133      | `dec r12d`                                       | It subtracts 1 from `r12d` (4 bytes). Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 134      | `jnz .main_Four_Round`                           | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Four_Round`. If no, it simply goes on with the next line. |
| 135      | `movss [Sum_2], xmm0`                            | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Sum_2`. No flag changes. |
| 136      | `call clock`                                     | It calls the function `clock`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `clock`. When `clock` is done, its `ret` comes back to the next line. What `clock` does: gives the time that was used. |
| 137      | `sub eax, ebx`                                   | It subtracts the number in `ebx` from `eax` (4 bytes). The difference stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 138      | `mov ebx, eax`                                   | It copies the number in `eax` into `ebx`. `eax` keeps its number, the old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 139      | `.main_Show:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Show`. |
| 140      | `cvtss2sd xmm1, [Sum_1]`                         | It makes a double from the float: it takes the number in memory at the place that is called `Sum_1` and puts the result into `xmm1`. No flag changes. |
| 141      | `movq rdx, xmm1`                                 | It copies 64 bits from `xmm1` into `rdx`, just as they are. Nothing is converted. No flag changes. |
| 142      | `cvtss2sd xmm2, [Sum_2]`                         | It makes a double from the float: it takes the number in memory at the place that is called `Sum_2` and puts the result into `xmm2`. No flag changes. |
| 143      | `movq r8, xmm2`                                  | It copies 64 bits from `xmm2` into `r8`, just as they are. Nothing is converted. No flag changes. |
| 144      | `lea rcx, [Text]`                                | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 145      | `call printf`                                    | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 146      | `lea rcx, [Text_Time]`                           | It works out the address of `Text_Time` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 147      | `mov edx, r13d`                                  | It copies the number in `r13d` into `edx`. `r13d` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 148      | `mov r8d, ebx`                                   | It copies the number in `ebx` into `r8d`. `ebx` keeps its number, the old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 149      | `call printf`                                    | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 150      | `.main_Pop_Registers:`                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 151      | `xor eax, eax`                                   | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 152      | `add rsp, 32`                                    | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 153      | `pop r13`                                        | It takes the top number from the stack and puts it into `r13`, then `rsp` becomes 8 larger. No flag changes. |
| 154      | `pop r12`                                        | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 155      | `pop rbx`                                        | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 156      | `ret`                                            | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `race` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK061
PS> nasm -f win64 race.asm
PS> gcc race.obj -o race.exe
PS> gdb -q .\race.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff652c21493 in main ()
(gdb) x/i $rip
=> 0x7ff652c21493 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 61 race
```

#### Step 1 of 84, line 104: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff652c21493 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff653027190     140695931351440        r8  0x6caff0           7122928              * rip    0x7ff652c21494     <main+1>
  rbx 0x7ff653027050     140695931351120        r9  0x6cd0e8           7131368                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xc6c64ed5957d     218555028444541        cs     0x33               51
  rdx 0x6c8840           7112768                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6c8840           7112768                es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff653027050    0x00007ff652c210c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff652c21550
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff653027050` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff652c21493` and is now `0x7ff652c21494`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `50 70 02 53 f6 7f 00 00`. As a number that is `0x7ff653027050`.

#### Step 2 of 84, line 105: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff652c21494 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff653027190     140695931351440        r8  0x6caff0           7122928              * rip    0x7ff652c21496     <main+3>
  rbx 0x7ff653027050     140695931351120        r9  0x6cd0e8           7131368                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xc6c64ed5957d     218555028444541        cs     0x33               51
  rdx 0x6c8840           7112768                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6c8840           7112768                es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff653027050
0x5ffe88:    0x00007ff652c210c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff652c21550    0x00000000005ffedc
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe80` becomes `0x5ffe78`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe78`. `rip` was `0x7ff652c21494` and is now `0x7ff652c21496`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe78`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 3 of 84, line 106: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff652c21496 <main+3>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0x7ff653027190     140695931351440        r8  0x6caff0           7122928              * rip    0x7ff652c21498     <main+5>
  rbx 0x7ff653027050     140695931351120        r9  0x6cd0e8           7131368                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xc6c64ed5957d     218555028444541        cs     0x33               51
  rdx 0x6c8840           7112768                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6c8840           7112768                es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe70           0x5ffe70               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe70:    0x00000000006c8840    0x0000000000000001
0x5ffe80:    0x00007ff653027050    0x00007ff652c210c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff652c21550
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe78` becomes `0x5ffe70`. Then the number 7112768 (in hex `0x6c8840`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe70`. `rip` was `0x7ff652c21496` and is now `0x7ff652c21498`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe70`, holds `40 88 6c 00 00 00 00 00`. As a number that is 7112768 (in hex `0x6c8840`).

#### Step 4 of 84, line 107: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff652c21498 <main+5>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff653027190     140695931351440        r8  0x6caff0           7122928              * rip    0x7ff652c2149c     <main+9>
  rbx 0x7ff653027050     140695931351120        r9  0x6cd0e8           7131368                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xc6c64ed5957d     218555028444541        cs     0x33               51
  rdx 0x6c8840           7112768                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6c8840           7112768                es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff653027050    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000006c8840    0x0000000000000001
0x5ffe80:    0x00007ff653027050    0x00007ff652c210c9
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291056 (in hex `0x5ffe70`). The processor calculates 6291056 − 32 = 6291024 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe70` and is now `0x5ffe50`. `rip` was `0x7ff652c21498` and is now `0x7ff652c2149c`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 5 of 84, line 108: `lea rax, [Numbers]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x7ff652c2149c <main+9>:    lea    rax,[rip+0x5b8d]        # 0x7ff652c27030 <Numbers>
(gdb) stepi
(gdb) info registers
* rax 0x7ff652c27030     140695927156784        r8  0x6caff0           7122928              * rip    0x7ff652c214a3     <main+16>
  rbx 0x7ff653027050     140695931351120        r9  0x6cd0e8           7131368                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xc6c64ed5957d     218555028444541        cs     0x33               51
  rdx 0x6c8840           7112768                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6c8840           7112768                es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff653027050    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000006c8840    0x0000000000000001
0x5ffe80:    0x00007ff653027050    0x00007ff652c210c9
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff652c27030` goes into `rax`.
- **Registers:**  `rax` was `0x7ff653027190` and is now `0x7ff652c27030`. `rip` was `0x7ff652c2149c` and is now `0x7ff652c214a3`. The instruction is 7 bytes long (`48 8d 05 8d 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 84, line 109: `xor ecx, ecx`

*begin with number 0*

```text
(gdb) x/i $rip
=> 0x7ff652c214a3 <main+16>:    xor    ecx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff652c27030     140695927156784        r8  0x6caff0           7122928              * rip    0x7ff652c214a5     <main.main_Fill>
  rbx 0x7ff653027050     140695931351120        r9  0x6cd0e8           7131368              * eflags 0x246              [ PF ZF IF ]
* rcx 0x0                0                      r10 0xc6c64ed5957d     218555028444541        cs     0x33               51
  rdx 0x6c8840           7112768                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6c8840           7112768                es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff653027050    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000006c8840    0x0000000000000001
0x5ffe80:    0x00007ff653027050    0x00007ff652c210c9
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ecx`. Before, it held `1`.
- **Registers:**  `rcx` was `0x1` and is now `0x0`. `rip` was `0x7ff652c214a3` and is now `0x7ff652c214a5`. The instruction is 2 bytes long (`31 c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 84, line 111: `mov dword [rax+rcx*4], __?float32?__(1.0)`

*store 1.0*

```text
(gdb) x/i $rip
=> 0x7ff652c214a5 <main.main_Fill>:    mov    DWORD PTR [rax+rcx*4],0x3f800000
(gdb) x/4xb 0x7ff652c27030
0x7ff652c27030 <Numbers>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff652c27030     140695927156784        r8  0x6caff0           7122928              * rip    0x7ff652c214ac     <main.main_Fill+7>
  rbx 0x7ff653027050     140695931351120        r9  0x6cd0e8           7131368                eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0xc6c64ed5957d     218555028444541        cs     0x33               51
  rdx 0x6c8840           7112768                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6c8840           7112768                es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff653027050    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000006c8840    0x0000000000000001
0x5ffe80:    0x00007ff653027050    0x00007ff652c210c9
(gdb) x/4xb 0x7ff652c27030
0x7ff652c27030 <Numbers>:    0x00    0x00    0x80    0x3f
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff652c27030` and `rcx` holds `0`. It calculates `rax+rcx*4` and gets `0x7ff652c27030`. It puts the number `0x3f800000` into the memory at `[rax+rcx*4]`. That fills 4 bytes. Before, the memory at `[rax+rcx*4]` held `0`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff652c214a5` and is now `0x7ff652c214ac`. The instruction is 7 bytes long (`c7 04 88 00 00 80 3f`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff652c27030` were `00 00 00 00` and are now `00 00 80 3f`. The lowest byte stands first. As a number that is `0x3f800000`.

#### Step 8 of 84, line 112: `inc ecx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff652c214ac <main.main_Fill+7>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff652c27030     140695927156784        r8  0x6caff0           7122928              * rip    0x7ff652c214ae     <main.main_Fill+9>
  rbx 0x7ff653027050     140695931351120        r9  0x6cd0e8           7131368              * eflags 0x202              [ IF ]
* rcx 0x1                1                      r10 0xc6c64ed5957d     218555028444541        cs     0x33               51
  rdx 0x6c8840           7112768                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6c8840           7112768                es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff653027050    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000006c8840    0x0000000000000001
0x5ffe80:    0x00007ff653027050    0x00007ff652c210c9
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** `ecx` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `rcx` was `0x0` and is now `0x1`. `rip` was `0x7ff652c214ac` and is now `0x7ff652c214ae`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 84, line 113: `cmp ecx, COUNT`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff652c214ae <main.main_Fill+9>:    cmp    ecx,0x100000
(gdb) stepi
(gdb) info registers
  rax 0x7ff652c27030     140695927156784        r8  0x6caff0           7122928              * rip    0x7ff652c214b4     <main.main_Fill+15>
  rbx 0x7ff653027050     140695931351120        r9  0x6cd0e8           7131368              * eflags 0x283              [ CF SF IF ]
  rcx 0x1                1                      r10 0xc6c64ed5957d     218555028444541        cs     0x33               51
  rdx 0x6c8840           7112768                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6c8840           7112768                es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff653027050    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000006c8840    0x0000000000000001
0x5ffe80:    0x00007ff653027050    0x00007ff652c210c9
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ecx`, which holds `1`, with the number 1048576 (in hex `0x100000`). Secretly it subtracts: 1 − 1048576 = -1048575. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff652c214ae` and is now `0x7ff652c214b4`. The instruction is 6 bytes long (`81 f9 00 00 10 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 84, line 114: `jl .main_Fill`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff652c214b4 <main.main_Fill+15>:    jl     0x7ff652c214a5 <main.main_Fill>
(gdb) stepi
(gdb) info registers
  rax 0x7ff652c27030     140695927156784        r8  0x6caff0           7122928              * rip    0x7ff652c214a5     <main.main_Fill>
  rbx 0x7ff653027050     140695931351120        r9  0x6cd0e8           7131368                eflags 0x283              [ CF SF IF ]
  rcx 0x1                1                      r10 0xc6c64ed5957d     218555028444541        cs     0x33               51
  rdx 0x6c8840           7112768                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6c8840           7112768                es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff653027050    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000006c8840    0x0000000000000001
0x5ffe80:    0x00007ff653027050    0x00007ff652c210c9
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Fill`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff652c214b4` and is now `0x7ff652c214a5`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 84, line 111: `mov dword [rax+rcx*4], __?float32?__(1.0)`

*store 1.0*

```text
(gdb) x/i $rip
=> 0x7ff652c214a5 <main.main_Fill>:    mov    DWORD PTR [rax+rcx*4],0x3f800000
(gdb) x/4xb 0x7ff652c27034
0x7ff652c27034 <Numbers+4>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff652c27030     140695927156784        r8  0x6caff0           7122928              * rip    0x7ff652c214ac     <main.main_Fill+7>
  rbx 0x7ff653027050     140695931351120        r9  0x6cd0e8           7131368                eflags 0x283              [ CF SF IF ]
  rcx 0x1                1                      r10 0xc6c64ed5957d     218555028444541        cs     0x33               51
  rdx 0x6c8840           7112768                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6c8840           7112768                es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff653027050    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000006c8840    0x0000000000000001
0x5ffe80:    0x00007ff653027050    0x00007ff652c210c9
(gdb) x/4xb 0x7ff652c27034
0x7ff652c27034 <Numbers+4>:    0x00    0x00    0x80    0x3f
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff652c27030` and `rcx` holds `1`. It calculates `rax+rcx*4` and gets `0x7ff652c27034`. It puts the number `0x3f800000` into the memory at `[rax+rcx*4]`. That fills 4 bytes. Before, the memory at `[rax+rcx*4]` held `0`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff652c214a5` and is now `0x7ff652c214ac`. The instruction is 7 bytes long (`c7 04 88 00 00 80 3f`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff652c27034` were `00 00 00 00` and are now `00 00 80 3f`. The lowest byte stands first. As a number that is `0x3f800000`.

#### Step 12 of 84, line 112: `inc ecx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff652c214ac <main.main_Fill+7>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff652c27030     140695927156784        r8  0x6caff0           7122928              * rip    0x7ff652c214ae     <main.main_Fill+9>
  rbx 0x7ff653027050     140695931351120        r9  0x6cd0e8           7131368              * eflags 0x203              [ CF IF ]
* rcx 0x2                2                      r10 0xc6c64ed5957d     218555028444541        cs     0x33               51
  rdx 0x6c8840           7112768                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6c8840           7112768                es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff653027050    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000006c8840    0x0000000000000001
0x5ffe80:    0x00007ff653027050    0x00007ff652c210c9
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** `ecx` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `rcx` was `0x1` and is now `0x2`. `rip` was `0x7ff652c214ac` and is now `0x7ff652c214ae`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 1. `inc` never touches it. Now: `CF=1` `PF=0` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 84, line 113: `cmp ecx, COUNT`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff652c214ae <main.main_Fill+9>:    cmp    ecx,0x100000
(gdb) stepi
(gdb) info registers
  rax 0x7ff652c27030     140695927156784        r8  0x6caff0           7122928              * rip    0x7ff652c214b4     <main.main_Fill+15>
  rbx 0x7ff653027050     140695931351120        r9  0x6cd0e8           7131368              * eflags 0x283              [ CF SF IF ]
  rcx 0x2                2                      r10 0xc6c64ed5957d     218555028444541        cs     0x33               51
  rdx 0x6c8840           7112768                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6c8840           7112768                es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff653027050    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000006c8840    0x0000000000000001
0x5ffe80:    0x00007ff653027050    0x00007ff652c210c9
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ecx`, which holds `2`, with the number 1048576 (in hex `0x100000`). Secretly it subtracts: 2 − 1048576 = -1048574. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff652c214ae` and is now `0x7ff652c214b4`. The instruction is 6 bytes long (`81 f9 00 00 10 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=1` `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 84, line 114: `jl .main_Fill`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff652c214b4 <main.main_Fill+15>:    jl     0x7ff652c214a5 <main.main_Fill>
(gdb) stepi
(gdb) info registers
  rax 0x7ff652c27030     140695927156784        r8  0x6caff0           7122928              * rip    0x7ff652c214a5     <main.main_Fill>
  rbx 0x7ff653027050     140695931351120        r9  0x6cd0e8           7131368                eflags 0x283              [ CF SF IF ]
  rcx 0x2                2                      r10 0xc6c64ed5957d     218555028444541        cs     0x33               51
  rdx 0x6c8840           7112768                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6c8840           7112768                es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff653027050    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000006c8840    0x0000000000000001
0x5ffe80:    0x00007ff653027050    0x00007ff652c210c9
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Fill`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff652c214b4` and is now `0x7ff652c214a5`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run.** The program would now repeat lines that you know. So we let it run by itself, up to the next new line. `tbreak` is a breakpoint that works only once:

```powershell
(gdb) tbreak *main+35
(gdb) continue
```

#### Step 15 of 84, line 116: `call clock`

*read the clock*

```text
(gdb) x/i $rip
=> 0x7ff652c214b6 <main.main_Single>:    call   0x7ff652c22800 <clock>
(gdb) nexti
(gdb) info registers
* rax 0x89e              2206                 * r8  0x989680           10000000             * rip    0x7ff652c214bb     <main.main_Single+5>
  rbx 0x7ff653027050     140695931351120      * r9  0x89e              2206                 * eflags 0x206              [ PF IF ]
* rcx 0x7d0              2000                 * r10 0x1                1                      cs     0x33               51
* rdx 0x1f88df           2066655              * r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6c8840           7112768                es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x000001cd1c16077d    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000006c8840    0x0000000000000001
0x5ffe80:    0x00007ff653027050    0x00007ff652c210c9
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `clock`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 2206 (in hex `0x89e`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff652c27030` and is now `0x89e`. `rcx` was `0x100000` and is now `0x7d0`. `rdx` was `0x6c8840` and is now `0x1f88df`. `r8` was `0x6caff0` and is now `0x989680`. `r9` was `0x6cd0e8` and is now `0x89e`. `r10` was `0xc6c64ed5957d` and is now `0x1`. `r11` was `0x5ffe88` and is now `0x5ac3750595`. `rip` was `0x7ff652c214b6` and is now `0x7ff652c214bb`. The instruction is 5 bytes long (`e8 45 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 16 of 84, line 117: `mov ebx, eax`

*keep it*

```text
(gdb) x/i $rip
=> 0x7ff652c214bb <main.main_Single+5>:    mov    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x89e              2206                   r8  0x989680           10000000             * rip    0x7ff652c214bd     <main.main_Single+7>
* rbx 0x89e              2206                   r9  0x89e              2206                   eflags 0x206              [ PF IF ]
  rcx 0x7d0              2000                   r10 0x1                1                      cs     0x33               51
  rdx 0x1f88df           2066655                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6c8840           7112768                es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x000001cd1c16077d    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000006c8840    0x0000000000000001
0x5ffe80:    0x00007ff653027050    0x00007ff652c210c9
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `ebx`. The number is 2206 (in hex `0x89e`). Before, `ebx` held `0x53027050`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x7ff653027050` and is now `0x89e`. `rip` was `0x7ff652c214bb` and is now `0x7ff652c214bd`. The instruction is 2 bytes long (`89 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 84, line 118: `mov r12d, ROUNDS`

*load the rounds*

```text
(gdb) x/i $rip
=> 0x7ff652c214bd <main.main_Single+7>:    mov    r12d,0xc8
(gdb) stepi
(gdb) info registers
  rax 0x89e              2206                   r8  0x989680           10000000             * rip    0x7ff652c214c3     <main.main_Single_R…
  rbx 0x89e              2206                   r9  0x89e              2206                   eflags 0x206              [ PF IF ]
  rcx 0x7d0              2000                   r10 0x1                1                      cs     0x33               51
  rdx 0x1f88df           2066655                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                    * r12 0xc8               200                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6c8840           7112768                es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x000001cd1c16077d    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000006c8840    0x0000000000000001
0x5ffe80:    0x00007ff653027050    0x00007ff652c210c9
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 200 (in hex `0xc8`) into `r12d`. That fills 4 bytes. Before, `r12d` held `1`. That old number is gone now. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x1` and is now `0xc8`. `rip` was `0x7ff652c214bd` and is now `0x7ff652c214c3`. The instruction is 6 bytes long (`41 bc c8 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 84, line 120: `call Add_Single`

*one by one*

```text
(gdb) x/i $rip
=> 0x7ff652c214c3 <main.main_Single_Round>:    call   0x7ff652c21450 <Add_Single.Add_Single_Start>
(gdb) stepi
(gdb) info registers
  rax 0x89e              2206                   r8  0x989680           10000000             * rip    0x7ff652c21450     <Add_Single.Add_Sin…
  rbx 0x89e              2206                   r9  0x89e              2206                   eflags 0x206              [ PF IF ]
  rcx 0x7d0              2000                   r10 0x1                1                      cs     0x33               51
  rdx 0x1f88df           2066655                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6c8840           7112768                es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff652c214c8    0x000001cd1c16077d
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000006c8840
0x5ffe78:    0x0000000000000001    0x00007ff653027050
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff652c214c8`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Add_Single`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff652c214c3` and is now `0x7ff652c21450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `c8 14 c2 52 f6 7f 00 00`. As a number that is `0x7ff652c214c8`.

#### Step 19 of 84, line 61: `lea rax, [Numbers]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x7ff652c21450 <Add_Single.Add_Single_Start>:    lea    rax,[rip+0x5bd9]        # 0x7ff652c27030 <Numbers>
(gdb) stepi
(gdb) info registers
* rax 0x7ff652c27030     140695927156784        r8  0x989680           10000000             * rip    0x7ff652c21457     <Add_Single.Add_Sin…
  rbx 0x89e              2206                   r9  0x89e              2206                   eflags 0x206              [ PF IF ]
  rcx 0x7d0              2000                   r10 0x1                1                      cs     0x33               51
  rdx 0x1f88df           2066655                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6c8840           7112768                es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff652c214c8    0x000001cd1c16077d
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000006c8840
0x5ffe78:    0x0000000000000001    0x00007ff653027050
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff652c27030` goes into `rax`.
- **Registers:**  `rax` was `0x89e` and is now `0x7ff652c27030`. `rip` was `0x7ff652c21450` and is now `0x7ff652c21457`. The instruction is 7 bytes long (`48 8d 05 d9 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 84, line 62: `xorps xmm0, xmm0`

*nothing is added yet*

```text
(gdb) x/i $rip
=> 0x7ff652c21457 <Add_Single.Add_Single_Start+7>:    xorps  xmm0,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x7ff652c27030     140695927156784        r8  0x989680           10000000             * rip    0x7ff652c2145a     <Add_Single.Add_Sin…
  rbx 0x89e              2206                   r9  0x89e              2206                   eflags 0x206              [ PF IF ]
  rcx 0x7d0              2000                   r10 0x1                1                      cs     0x33               51
  rdx 0x1f88df           2066655                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6c8840           7112768                es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff652c214c8    0x000001cd1c16077d
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000006c8840
0x5ffe78:    0x0000000000000001    0x00007ff653027050
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** A register `xor` itself is always 0. So all four floats in `xmm0` are 0 now.
- **Registers:**  `rip` was `0x7ff652c21457` and is now `0x7ff652c2145a`. The instruction is 3 bytes long (`0f 57 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 84, line 63: `mov r10d, COUNT`

*load the count*

```text
(gdb) x/i $rip
=> 0x7ff652c2145a <Add_Single.Add_Single_Start+10>:    mov    r10d,0x100000
(gdb) stepi
(gdb) info registers
  rax 0x7ff652c27030     140695927156784        r8  0x989680           10000000             * rip    0x7ff652c21460     <Add_Single.Add_Sin…
  rbx 0x89e              2206                   r9  0x89e              2206                   eflags 0x206              [ PF IF ]
  rcx 0x7d0              2000                 * r10 0x100000           1048576                cs     0x33               51
  rdx 0x1f88df           2066655                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6c8840           7112768                es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff652c214c8    0x000001cd1c16077d
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000006c8840
0x5ffe78:    0x0000000000000001    0x00007ff653027050
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 1048576 (in hex `0x100000`) into `r10d`. That fills 4 bytes. Before, `r10d` held `1`. That old number is gone now. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x1` and is now `0x100000`. `rip` was `0x7ff652c2145a` and is now `0x7ff652c21460`. The instruction is 6 bytes long (`41 ba 00 00 10 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 84, line 65: `addss xmm0, [rax]`

*add one number*

```text
(gdb) x/i $rip
=> 0x7ff652c21460 <Add_Single.Add_Single_Next>:    addss  xmm0,DWORD PTR [rax]
(gdb) x/4xb 0x7ff652c27030
0x7ff652c27030 <Numbers>:    0x00    0x00    0x80    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x7ff652c27030     140695927156784        r8  0x989680           10000000             * rip    0x7ff652c21464     <Add_Single.Add_Sin…
  rbx 0x89e              2206                   r9  0x89e              2206                   eflags 0x206              [ PF IF ]
  rcx 0x7d0              2000                   r10 0x100000           1048576                cs     0x33               51
  rdx 0x1f88df           2066655                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6c8840           7112768                es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff652c214c8    0x000001cd1c16077d
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000006c8840
0x5ffe78:    0x0000000000000001    0x00007ff653027050
(gdb) x/4xb 0x7ff652c27030
0x7ff652c27030 <Numbers>:    0x00    0x00    0x80    0x3f
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
```

- **What:** First the processor works out the address. `rax` holds `0x7ff652c27030`. That is the address: `0x7ff652c27030`. It calculates with the lowest float of each register: 0 + 1 = 1. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff652c21460` and is now `0x7ff652c21464`. The instruction is 4 bytes long (`f3 0f 58 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff652c27030`: `00 00 80 3f`. The lowest byte stands first. Reading does not change them. As a float that is 1.

#### Step 23 of 84, line 66: `add rax, 4`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff652c21464 <Add_Single.Add_Single_Next+4>:    add    rax,0x4
(gdb) stepi
(gdb) info registers
* rax 0x7ff652c27034     140695927156788        r8  0x989680           10000000             * rip    0x7ff652c21468     <Add_Single.Add_Sin…
  rbx 0x89e              2206                   r9  0x89e              2206                 * eflags 0x202              [ IF ]
  rcx 0x7d0              2000                   r10 0x100000           1048576                cs     0x33               51
  rdx 0x1f88df           2066655                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6c8840           7112768                es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff652c214c8    0x000001cd1c16077d
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000006c8840
0x5ffe78:    0x0000000000000001    0x00007ff653027050
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** `rax` held `0x7ff652c27030`. The processor calculates 0x7ff652c27030 + 4 = 0x7ff652c27034 and puts the result into `rax`.
- **Registers:**  `rax` was `0x7ff652c27030` and is now `0x7ff652c27034`. `rip` was `0x7ff652c21464` and is now `0x7ff652c21468`. The instruction is 4 bytes long (`48 83 c0 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 84, line 67: `dec r10d`

*one number less*

```text
(gdb) x/i $rip
=> 0x7ff652c21468 <Add_Single.Add_Single_Next+8>:    dec    r10d
(gdb) stepi
(gdb) info registers
  rax 0x7ff652c27034     140695927156788        r8  0x989680           10000000             * rip    0x7ff652c2146b     <Add_Single.Add_Sin…
  rbx 0x89e              2206                   r9  0x89e              2206                 * eflags 0x216              [ PF AF IF ]
  rcx 0x7d0              2000                 * r10 0xfffff            1048575                cs     0x33               51
  rdx 0x1f88df           2066655                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6c8840           7112768                es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff652c214c8    0x000001cd1c16077d
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000006c8840
0x5ffe78:    0x0000000000000001    0x00007ff653027050
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** `r10d` held 1048576 (in hex `0x100000`). `dec` subtracts 1, and now it holds 1048575 (in hex `0xfffff`).
- **Registers:**  `r10` was `0x100000` and is now `0xfffff`. `rip` was `0x7ff652c21468` and is now `0x7ff652c2146b`. The instruction is 3 bytes long (`41 ff ca`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 84, line 68: `jnz .Add_Single_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff652c2146b <Add_Single.Add_Single_Next+11>:    jne    0x7ff652c21460 <Add_Single.Add_Single_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff652c27034     140695927156788        r8  0x989680           10000000             * rip    0x7ff652c21460     <Add_Single.Add_Sin…
  rbx 0x89e              2206                   r9  0x89e              2206                   eflags 0x216              [ PF AF IF ]
  rcx 0x7d0              2000                   r10 0xfffff            1048575                cs     0x33               51
  rdx 0x1f88df           2066655                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6c8840           7112768                es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff652c214c8    0x000001cd1c16077d
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000006c8840
0x5ffe78:    0x0000000000000001    0x00007ff653027050
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Add_Single_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff652c2146b` and is now `0x7ff652c21460`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 84, line 65: `addss xmm0, [rax]`

*add one number*

```text
(gdb) x/i $rip
=> 0x7ff652c21460 <Add_Single.Add_Single_Next>:    addss  xmm0,DWORD PTR [rax]
(gdb) x/4xb 0x7ff652c27034
0x7ff652c27034 <Numbers+4>:    0x00    0x00    0x80    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x7ff652c27034     140695927156788        r8  0x989680           10000000             * rip    0x7ff652c21464     <Add_Single.Add_Sin…
  rbx 0x89e              2206                   r9  0x89e              2206                   eflags 0x216              [ PF AF IF ]
  rcx 0x7d0              2000                   r10 0xfffff            1048575                cs     0x33               51
  rdx 0x1f88df           2066655                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6c8840           7112768                es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff652c214c8    0x000001cd1c16077d
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000006c8840
0x5ffe78:    0x0000000000000001    0x00007ff653027050
(gdb) x/4xb 0x7ff652c27034
0x7ff652c27034 <Numbers+4>:    0x00    0x00    0x80    0x3f
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40000000, 0x0, 0x0, 0x0}, v2_double = {0x40000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40000000, 0x0, 0x0, 0x0}, v2_int64 = {0x40000000, 0x0}, uint128 = 0x40000000}
```

- **What:** First the processor works out the address. `rax` holds `0x7ff652c27034`. That is the address: `0x7ff652c27034`. It calculates with the lowest float of each register: 1 + 1 = 2. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff652c21460` and is now `0x7ff652c21464`. The instruction is 4 bytes long (`f3 0f 58 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff652c27034`: `00 00 80 3f`. The lowest byte stands first. Reading does not change them. As a float that is 1.

#### Step 27 of 84, line 66: `add rax, 4`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff652c21464 <Add_Single.Add_Single_Next+4>:    add    rax,0x4
(gdb) stepi
(gdb) info registers
* rax 0x7ff652c27038     140695927156792        r8  0x989680           10000000             * rip    0x7ff652c21468     <Add_Single.Add_Sin…
  rbx 0x89e              2206                   r9  0x89e              2206                 * eflags 0x202              [ IF ]
  rcx 0x7d0              2000                   r10 0xfffff            1048575                cs     0x33               51
  rdx 0x1f88df           2066655                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6c8840           7112768                es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff652c214c8    0x000001cd1c16077d
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000006c8840
0x5ffe78:    0x0000000000000001    0x00007ff653027050
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** `rax` held `0x7ff652c27034`. The processor calculates 0x7ff652c27034 + 4 = 0x7ff652c27038 and puts the result into `rax`.
- **Registers:**  `rax` was `0x7ff652c27034` and is now `0x7ff652c27038`. `rip` was `0x7ff652c21464` and is now `0x7ff652c21468`. The instruction is 4 bytes long (`48 83 c0 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 84, line 67: `dec r10d`

*one number less*

```text
(gdb) x/i $rip
=> 0x7ff652c21468 <Add_Single.Add_Single_Next+8>:    dec    r10d
(gdb) stepi
(gdb) info registers
  rax 0x7ff652c27038     140695927156792        r8  0x989680           10000000             * rip    0x7ff652c2146b     <Add_Single.Add_Sin…
  rbx 0x89e              2206                   r9  0x89e              2206                   eflags 0x202              [ IF ]
  rcx 0x7d0              2000                 * r10 0xffffe            1048574                cs     0x33               51
  rdx 0x1f88df           2066655                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6c8840           7112768                es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff652c214c8    0x000001cd1c16077d
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000006c8840
0x5ffe78:    0x0000000000000001    0x00007ff653027050
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** `r10d` held 1048575 (in hex `0xfffff`). `dec` subtracts 1, and now it holds 1048574 (in hex `0xffffe`).
- **Registers:**  `r10` was `0xfffff` and is now `0xffffe`. `rip` was `0x7ff652c21468` and is now `0x7ff652c2146b`. The instruction is 3 bytes long (`41 ff ca`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 84, line 68: `jnz .Add_Single_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff652c2146b <Add_Single.Add_Single_Next+11>:    jne    0x7ff652c21460 <Add_Single.Add_Single_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff652c27038     140695927156792        r8  0x989680           10000000             * rip    0x7ff652c21460     <Add_Single.Add_Sin…
  rbx 0x89e              2206                   r9  0x89e              2206                   eflags 0x202              [ IF ]
  rcx 0x7d0              2000                   r10 0xffffe            1048574                cs     0x33               51
  rdx 0x1f88df           2066655                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6c8840           7112768                es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff652c214c8    0x000001cd1c16077d
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000006c8840
0x5ffe78:    0x0000000000000001    0x00007ff653027050
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Add_Single_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff652c2146b` and is now `0x7ff652c21460`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run.** The program would now repeat lines that you know. So we let it run by itself, up to the next new line. `tbreak` is a breakpoint that works only once:

```powershell
(gdb) tbreak *main-38
(gdb) continue
```

#### Step 30 of 84, line 69: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff652c2146d <Add_Single.Add_Single_Next+13>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x7ff653027030     140695931351088        r8  0x989680           10000000             * rip    0x7ff652c214c8     <main.main_Single_R…
  rbx 0x89e              2206                   r9  0x89e              2206                   eflags 0x246              [ PF ZF IF ]
  rcx 0x7d0              2000                   r10 0x0                0                      cs     0x33               51
  rdx 0x1f88df           2066655                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6c8840           7112768                es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x000001cd1c16077d    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000006c8840    0x0000000000000001
0x5ffe80:    0x00007ff653027050    0x00007ff652c210c9
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff652c214c8`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff652c2146d` and is now `0x7ff652c214c8`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `c8 14 c2 52 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 31 of 84, line 121: `dec r12d`

*one round less*

```text
(gdb) x/i $rip
=> 0x7ff652c214c8 <main.main_Single_Round+5>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x7ff653027030     140695931351088        r8  0x989680           10000000             * rip    0x7ff652c214cb     <main.main_Single_R…
  rbx 0x89e              2206                   r9  0x89e              2206                 * eflags 0x202              [ IF ]
  rcx 0x7d0              2000                   r10 0x0                0                      cs     0x33               51
  rdx 0x1f88df           2066655                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                    * r12 0xc7               199                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6c8840           7112768                es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x000001cd1c16077d    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000006c8840    0x0000000000000001
0x5ffe80:    0x00007ff653027050    0x00007ff652c210c9
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** `r12d` held 200 (in hex `0xc8`). `dec` subtracts 1, and now it holds 199 (in hex `0xc7`).
- **Registers:**  `r12` was `0xc8` and is now `0xc7`. `rip` was `0x7ff652c214c8` and is now `0x7ff652c214cb`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 84, line 122: `jnz .main_Single_Round`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff652c214cb <main.main_Single_Round+8>:    jne    0x7ff652c214c3 <main.main_Single_Round>
(gdb) stepi
(gdb) info registers
  rax 0x7ff653027030     140695931351088        r8  0x989680           10000000             * rip    0x7ff652c214c3     <main.main_Single_R…
  rbx 0x89e              2206                   r9  0x89e              2206                   eflags 0x202              [ IF ]
  rcx 0x7d0              2000                   r10 0x0                0                      cs     0x33               51
  rdx 0x1f88df           2066655                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0xc7               199                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6c8840           7112768                es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x000001cd1c16077d    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000006c8840    0x0000000000000001
0x5ffe80:    0x00007ff653027050    0x00007ff652c210c9
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Single_Round`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff652c214cb` and is now `0x7ff652c214c3`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 84, line 120: `call Add_Single`

*one by one*

```text
(gdb) x/i $rip
=> 0x7ff652c214c3 <main.main_Single_Round>:    call   0x7ff652c21450 <Add_Single.Add_Single_Start>
(gdb) stepi
(gdb) info registers
  rax 0x7ff653027030     140695931351088        r8  0x989680           10000000             * rip    0x7ff652c21450     <Add_Single.Add_Sin…
  rbx 0x89e              2206                   r9  0x89e              2206                   eflags 0x202              [ IF ]
  rcx 0x7d0              2000                   r10 0x0                0                      cs     0x33               51
  rdx 0x1f88df           2066655                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0xc7               199                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6c8840           7112768                es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff652c214c8    0x000001cd1c16077d
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000006c8840
0x5ffe78:    0x0000000000000001    0x00007ff653027050
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff652c214c8`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Add_Single`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff652c214c3` and is now `0x7ff652c21450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `c8 14 c2 52 f6 7f 00 00`. As a number that is `0x7ff652c214c8`.

#### Step 34 of 84, line 61: `lea rax, [Numbers]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x7ff652c21450 <Add_Single.Add_Single_Start>:    lea    rax,[rip+0x5bd9]        # 0x7ff652c27030 <Numbers>
(gdb) stepi
(gdb) info registers
* rax 0x7ff652c27030     140695927156784        r8  0x989680           10000000             * rip    0x7ff652c21457     <Add_Single.Add_Sin…
  rbx 0x89e              2206                   r9  0x89e              2206                   eflags 0x202              [ IF ]
  rcx 0x7d0              2000                   r10 0x0                0                      cs     0x33               51
  rdx 0x1f88df           2066655                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0xc7               199                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6c8840           7112768                es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff652c214c8    0x000001cd1c16077d
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000006c8840
0x5ffe78:    0x0000000000000001    0x00007ff653027050
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff652c27030` goes into `rax`.
- **Registers:**  `rax` was `0x7ff653027030` and is now `0x7ff652c27030`. `rip` was `0x7ff652c21450` and is now `0x7ff652c21457`. The instruction is 7 bytes long (`48 8d 05 d9 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 84, line 62: `xorps xmm0, xmm0`

*nothing is added yet*

```text
(gdb) x/i $rip
=> 0x7ff652c21457 <Add_Single.Add_Single_Start+7>:    xorps  xmm0,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x7ff652c27030     140695927156784        r8  0x989680           10000000             * rip    0x7ff652c2145a     <Add_Single.Add_Sin…
  rbx 0x89e              2206                   r9  0x89e              2206                   eflags 0x202              [ IF ]
  rcx 0x7d0              2000                   r10 0x0                0                      cs     0x33               51
  rdx 0x1f88df           2066655                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0xc7               199                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6c8840           7112768                es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff652c214c8    0x000001cd1c16077d
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000006c8840
0x5ffe78:    0x0000000000000001    0x00007ff653027050
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** A register `xor` itself is always 0. So all four floats in `xmm0` are 0 now.
- **Registers:**  `rip` was `0x7ff652c21457` and is now `0x7ff652c2145a`. The instruction is 3 bytes long (`0f 57 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 84, line 63: `mov r10d, COUNT`

*load the count*

```text
(gdb) x/i $rip
=> 0x7ff652c2145a <Add_Single.Add_Single_Start+10>:    mov    r10d,0x100000
(gdb) stepi
(gdb) info registers
  rax 0x7ff652c27030     140695927156784        r8  0x989680           10000000             * rip    0x7ff652c21460     <Add_Single.Add_Sin…
  rbx 0x89e              2206                   r9  0x89e              2206                   eflags 0x202              [ IF ]
  rcx 0x7d0              2000                 * r10 0x100000           1048576                cs     0x33               51
  rdx 0x1f88df           2066655                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0xc7               199                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x6c8840           7112768                es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff652c214c8    0x000001cd1c16077d
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000006c8840
0x5ffe78:    0x0000000000000001    0x00007ff653027050
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 1048576 (in hex `0x100000`) into `r10d`. That fills 4 bytes. Before, `r10d` held `0`. That old number is gone now. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x0` and is now `0x100000`. `rip` was `0x7ff652c2145a` and is now `0x7ff652c21460`. The instruction is 6 bytes long (`41 ba 00 00 10 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run.** The program would now repeat lines that you know. So we let it run by itself, up to the next new line. `tbreak` is a breakpoint that works only once:

```powershell
(gdb) tbreak *main+58
(gdb) continue
```

#### Step 37 of 84, line 123: `movss [Sum_1], xmm0`

*keep the sum*

```text
(gdb) x/i $rip
=> 0x7ff652c214cd <main.main_Single_Round+10>:    movss  DWORD PTR [rip+0x405b5b],xmm0        # 0x7ff653027030 <Sum_1>
(gdb) x/4xb 0x7ff653027030
0x7ff653027030 <Sum_1>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff653027030     140695931351088        r8  0x989680           10000000             * rip    0x7ff652c214d5     <main.main_Single_R…
  rbx 0x89e              2206                   r9  0x89e              2206                   eflags 0x246              [ PF ZF IF ]
  rcx 0x7d0              2000                   r10 0x0                0                      cs     0x33               51
  rdx 0x1f88df           2066655                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6c8840           7112768                es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x000001cd1c16077d    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000006c8840    0x0000000000000001
0x5ffe80:    0x00007ff653027050    0x00007ff652c210c9
(gdb) x/4xb 0x7ff653027030
0x7ff653027030 <Sum_1>:    0x00    0x00    0x80    0x49
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4980, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4980, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x49800000, 0x0, 0x0, 0x0}, v2_double = {0x49800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x49, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4980, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x49800000, 0x0, 0x0, 0x0}, v2_int64 = {0x49800000, 0x0}, uint128 = 0x49800000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff653027030`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Sum_1]`. The number is 1048576.
- **Registers:**  `rip` was `0x7ff652c214cd` and is now `0x7ff652c214d5`. The instruction is 8 bytes long (`f3 0f 11 05 5b 5b 40 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff653027030` were `00 00 00 00` and are now `00 00 80 49`. The lowest byte stands first. As a float that is 1048576.

#### Step 38 of 84, line 124: `call clock`

*read the clock*

```text
(gdb) x/i $rip
=> 0x7ff652c214d5 <main.main_Single_Round+18>:    call   0x7ff652c22800 <clock>
(gdb) nexti
(gdb) info registers
* rax 0x99f              2463                   r8  0x989680           10000000             * rip    0x7ff652c214da     <main.main_Single_R…
  rbx 0x89e              2206                 * r9  0x99f              2463                 * eflags 0x206              [ PF IF ]
  rcx 0x7d0              2000                 * r10 0x1                1                      cs     0x33               51
* rdx 0x46b575           4633973                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6c8840           7112768                es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x000001cd1c3d3413    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000006c8840    0x0000000000000001
0x5ffe80:    0x00007ff653027050    0x00007ff652c210c9
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `clock`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 2463 (in hex `0x99f`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff653027030` and is now `0x99f`. `rdx` was `0x1f88df` and is now `0x46b575`. `r9` was `0x89e` and is now `0x99f`. `r10` was `0x0` and is now `0x1`. `rip` was `0x7ff652c214d5` and is now `0x7ff652c214da`. The instruction is 5 bytes long (`e8 26 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 39 of 84, line 125: `sub eax, ebx`

*the time that has passed*

```text
(gdb) x/i $rip
=> 0x7ff652c214da <main.main_Single_Round+23>:    sub    eax,ebx
(gdb) stepi
(gdb) info registers
* rax 0x101              257                    r8  0x989680           10000000             * rip    0x7ff652c214dc     <main.main_Single_R…
  rbx 0x89e              2206                   r9  0x99f              2463                 * eflags 0x202              [ IF ]
  rcx 0x7d0              2000                   r10 0x1                1                      cs     0x33               51
  rdx 0x46b575           4633973                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6c8840           7112768                es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x000001cd1c3d3413    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000006c8840    0x0000000000000001
0x5ffe80:    0x00007ff653027050    0x00007ff652c210c9
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** `eax` held 2463 (in hex `0x99f`). `ebx` holds 2206 (in hex `0x89e`). The processor calculates 2463 − 2206 = 257 and puts the result into `eax`.
- **Registers:**  `rax` was `0x99f` and is now `0x101`. `rip` was `0x7ff652c214da` and is now `0x7ff652c214dc`. The instruction is 2 bytes long (`29 d8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 84, line 126: `mov r13d, eax`

*keep it*

```text
(gdb) x/i $rip
=> 0x7ff652c214dc <main.main_Single_Round+25>:    mov    r13d,eax
(gdb) stepi
(gdb) info registers
  rax 0x101              257                    r8  0x989680           10000000             * rip    0x7ff652c214df     <main.main_Four>
  rbx 0x89e              2206                   r9  0x99f              2463                   eflags 0x202              [ IF ]
  rcx 0x7d0              2000                   r10 0x1                1                      cs     0x33               51
  rdx 0x46b575           4633973                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2d               45                   * r13 0x101              257                    es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x000001cd1c3d3413    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000006c8840    0x0000000000000001
0x5ffe80:    0x00007ff653027050    0x00007ff652c210c9
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r13d`. The number is 257 (in hex `0x101`). Before, `r13d` held `0x6c8840`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `r13d` is the lower half of `r13`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r13` was `0x6c8840` and is now `0x101`. `rip` was `0x7ff652c214dc` and is now `0x7ff652c214df`. The instruction is 3 bytes long (`41 89 c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 84, line 128: `call clock`

*read the clock*

```text
(gdb) x/i $rip
=> 0x7ff652c214df <main.main_Four>:    call   0x7ff652c22800 <clock>
(gdb) nexti
(gdb) info registers
* rax 0x9a5              2469                   r8  0x989680           10000000             * rip    0x7ff652c214e4     <main.main_Four+5>
  rbx 0x89e              2206                 * r9  0x9a5              2469                 * eflags 0x206              [ PF IF ]
  rcx 0x7d0              2000                   r10 0x1                1                      cs     0x33               51
* rdx 0x47ae04           4697604                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x101              257                    es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x000001cd1c3e2ca2    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000006c8840    0x0000000000000001
0x5ffe80:    0x00007ff653027050    0x00007ff652c210c9
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `clock`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 2469 (in hex `0x9a5`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x101` and is now `0x9a5`. `rdx` was `0x46b575` and is now `0x47ae04`. `r9` was `0x99f` and is now `0x9a5`. `rip` was `0x7ff652c214df` and is now `0x7ff652c214e4`. The instruction is 5 bytes long (`e8 1c 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 42 of 84, line 129: `mov ebx, eax`

*keep it*

```text
(gdb) x/i $rip
=> 0x7ff652c214e4 <main.main_Four+5>:    mov    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x9a5              2469                   r8  0x989680           10000000             * rip    0x7ff652c214e6     <main.main_Four+7>
* rbx 0x9a5              2469                   r9  0x9a5              2469                   eflags 0x206              [ PF IF ]
  rcx 0x7d0              2000                   r10 0x1                1                      cs     0x33               51
  rdx 0x47ae04           4697604                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x101              257                    es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x000001cd1c3e2ca2    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000006c8840    0x0000000000000001
0x5ffe80:    0x00007ff653027050    0x00007ff652c210c9
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `ebx`. The number is 2469 (in hex `0x9a5`). Before, `ebx` held 2206 (in hex `0x89e`). That old number is gone now. `eax` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x89e` and is now `0x9a5`. `rip` was `0x7ff652c214e4` and is now `0x7ff652c214e6`. The instruction is 2 bytes long (`89 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 84, line 130: `mov r12d, ROUNDS`

*load the rounds*

```text
(gdb) x/i $rip
=> 0x7ff652c214e6 <main.main_Four+7>:    mov    r12d,0xc8
(gdb) stepi
(gdb) info registers
  rax 0x9a5              2469                   r8  0x989680           10000000             * rip    0x7ff652c214ec     <main.main_Four_Rou…
  rbx 0x9a5              2469                   r9  0x9a5              2469                   eflags 0x206              [ PF IF ]
  rcx 0x7d0              2000                   r10 0x1                1                      cs     0x33               51
  rdx 0x47ae04           4697604                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                    * r12 0xc8               200                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x101              257                    es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x000001cd1c3e2ca2    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000006c8840    0x0000000000000001
0x5ffe80:    0x00007ff653027050    0x00007ff652c210c9
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 200 (in hex `0xc8`) into `r12d`. That fills 4 bytes. Before, `r12d` held `0`. That old number is gone now. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x0` and is now `0xc8`. `rip` was `0x7ff652c214e6` and is now `0x7ff652c214ec`. The instruction is 6 bytes long (`41 bc c8 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 84, line 132: `call Add_Four`

*four at once*

```text
(gdb) x/i $rip
=> 0x7ff652c214ec <main.main_Four_Round>:    call   0x7ff652c2146e <Add_Four.Add_Four_Start>
(gdb) stepi
(gdb) info registers
  rax 0x9a5              2469                   r8  0x989680           10000000             * rip    0x7ff652c2146e     <Add_Four.Add_Four_…
  rbx 0x9a5              2469                   r9  0x9a5              2469                   eflags 0x206              [ PF IF ]
  rcx 0x7d0              2000                   r10 0x1                1                      cs     0x33               51
  rdx 0x47ae04           4697604                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x101              257                    es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff652c214f1    0x000001cd1c3e2ca2
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000006c8840
0x5ffe78:    0x0000000000000001    0x00007ff653027050
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff652c214f1`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Add_Four`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff652c214ec` and is now `0x7ff652c2146e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `f1 14 c2 52 f6 7f 00 00`. As a number that is `0x7ff652c214f1`.

#### Step 45 of 84, line 81: `lea rax, [Numbers]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x7ff652c2146e <Add_Four.Add_Four_Start>:    lea    rax,[rip+0x5bbb]        # 0x7ff652c27030 <Numbers>
(gdb) stepi
(gdb) info registers
* rax 0x7ff652c27030     140695927156784        r8  0x989680           10000000             * rip    0x7ff652c21475     <Add_Four.Add_Four_…
  rbx 0x9a5              2469                   r9  0x9a5              2469                   eflags 0x206              [ PF IF ]
  rcx 0x7d0              2000                   r10 0x1                1                      cs     0x33               51
  rdx 0x47ae04           4697604                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x101              257                    es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff652c214f1    0x000001cd1c3e2ca2
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000006c8840
0x5ffe78:    0x0000000000000001    0x00007ff653027050
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff652c27030` goes into `rax`.
- **Registers:**  `rax` was `0x9a5` and is now `0x7ff652c27030`. `rip` was `0x7ff652c2146e` and is now `0x7ff652c21475`. The instruction is 7 bytes long (`48 8d 05 bb 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 84, line 82: `xorps xmm0, xmm0`

*four sums, all 0*

```text
(gdb) x/i $rip
=> 0x7ff652c21475 <Add_Four.Add_Four_Start+7>:    xorps  xmm0,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x7ff652c27030     140695927156784        r8  0x989680           10000000             * rip    0x7ff652c21478     <Add_Four.Add_Four_…
  rbx 0x9a5              2469                   r9  0x9a5              2469                   eflags 0x206              [ PF IF ]
  rcx 0x7d0              2000                   r10 0x1                1                      cs     0x33               51
  rdx 0x47ae04           4697604                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x101              257                    es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff652c214f1    0x000001cd1c3e2ca2
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000006c8840
0x5ffe78:    0x0000000000000001    0x00007ff653027050
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** A register `xor` itself is always 0. So all four floats in `xmm0` are 0 now.
- **Registers:**  `rip` was `0x7ff652c21475` and is now `0x7ff652c21478`. The instruction is 3 bytes long (`0f 57 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 84, line 83: `mov r10d, COUNT/4`

*load the count of the groups*

```text
(gdb) x/i $rip
=> 0x7ff652c21478 <Add_Four.Add_Four_Start+10>:    mov    r10d,0x40000
(gdb) stepi
(gdb) info registers
  rax 0x7ff652c27030     140695927156784        r8  0x989680           10000000             * rip    0x7ff652c2147e     <Add_Four.Add_Four_…
  rbx 0x9a5              2469                   r9  0x9a5              2469                   eflags 0x206              [ PF IF ]
  rcx 0x7d0              2000                 * r10 0x40000            262144                 cs     0x33               51
  rdx 0x47ae04           4697604                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x101              257                    es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff652c214f1    0x000001cd1c3e2ca2
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000006c8840
0x5ffe78:    0x0000000000000001    0x00007ff653027050
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 262144 (in hex `0x40000`) into `r10d`. That fills 4 bytes. Before, `r10d` held `1`. That old number is gone now. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x1` and is now `0x40000`. `rip` was `0x7ff652c21478` and is now `0x7ff652c2147e`. The instruction is 6 bytes long (`41 ba 00 00 04 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 84, line 85: `addps xmm0, [rax]`

*add four numbers*

```text
(gdb) x/i $rip
=> 0x7ff652c2147e <Add_Four.Add_Four_Next>:    addps  xmm0,XMMWORD PTR [rax]
(gdb) x/16xb 0x7ff652c27030
0x7ff652c27030 <Numbers>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x80    0x3f
0x7ff652c27038 <Numbers+8>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x80    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x7ff652c27030     140695927156784        r8  0x989680           10000000             * rip    0x7ff652c21481     <Add_Four.Add_Four_…
  rbx 0x9a5              2469                   r9  0x9a5              2469                   eflags 0x206              [ PF IF ]
  rcx 0x7d0              2000                   r10 0x40000            262144                 cs     0x33               51
  rdx 0x47ae04           4697604                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x101              257                    es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff652c214f1    0x000001cd1c3e2ca2
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000006c8840
0x5ffe78:    0x0000000000000001    0x00007ff653027050
(gdb) x/16xb 0x7ff652c27030
0x7ff652c27030 <Numbers>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x80    0x3f
0x7ff652c27038 <Numbers+8>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x80    0x3f
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x3f80, 0x0, 0x3f80, 0x0, 0x3f80}, v8_half = {0x0, 0x3f80, 0x0, 0x3f80, 0x0, 0x3f80, 0x0, 0x3f80}, v4_float = {0x3f800000, 0x3f800000, 0x3f800000, 0x3f800000}, v2_double = {0x3f8000003f800000, 0x3f8000003f800000}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x3f80, 0x0, 0x3f80, 0x0, 0x3f80, 0x0, 0x3f80}, v4_int32 = {0x3f800000, 0x3f800000, 0x3f800000, 0x3f800000}, v2_int64 = {0x3f8000003f800000, 0x3f8000003f800000}, uint128 = 0x3f8000003f8000003f8000003f800000}
```

- **What:** First the processor works out the address. `rax` holds `0x7ff652c27030`. That is the address: `0x7ff652c27030`. It works on four floats at once. Read each column from top to bottom: ` 0 0 0 0 first 1 1 1 1 second 1 1 1 1 result`
- **Registers:**  `rip` was `0x7ff652c2147e` and is now `0x7ff652c21481`. The instruction is 3 bytes long (`0f 58 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff652c27030`: `00 00 80 3f 00 00 80 3f 00 00 80 3f 00 00 80 3f`. The lowest byte stands first. Reading does not change them.

#### Step 49 of 84, line 86: `add rax, 16`

*go to the next group*

```text
(gdb) x/i $rip
=> 0x7ff652c21481 <Add_Four.Add_Four_Next+3>:    add    rax,0x10
(gdb) stepi
(gdb) info registers
* rax 0x7ff652c27040     140695927156800        r8  0x989680           10000000             * rip    0x7ff652c21485     <Add_Four.Add_Four_…
  rbx 0x9a5              2469                   r9  0x9a5              2469                 * eflags 0x202              [ IF ]
  rcx 0x7d0              2000                   r10 0x40000            262144                 cs     0x33               51
  rdx 0x47ae04           4697604                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x101              257                    es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff652c214f1    0x000001cd1c3e2ca2
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000006c8840
0x5ffe78:    0x0000000000000001    0x00007ff653027050
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** `rax` held `0x7ff652c27030`. The processor calculates 0x7ff652c27030 + 16 = 0x7ff652c27040 and puts the result into `rax`.
- **Registers:**  `rax` was `0x7ff652c27030` and is now `0x7ff652c27040`. `rip` was `0x7ff652c21481` and is now `0x7ff652c21485`. The instruction is 4 bytes long (`48 83 c0 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 84, line 87: `dec r10d`

*one group less*

```text
(gdb) x/i $rip
=> 0x7ff652c21485 <Add_Four.Add_Four_Next+7>:    dec    r10d
(gdb) stepi
(gdb) info registers
  rax 0x7ff652c27040     140695927156800        r8  0x989680           10000000             * rip    0x7ff652c21488     <Add_Four.Add_Four_…
  rbx 0x9a5              2469                   r9  0x9a5              2469                 * eflags 0x216              [ PF AF IF ]
  rcx 0x7d0              2000                 * r10 0x3ffff            262143                 cs     0x33               51
  rdx 0x47ae04           4697604                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x101              257                    es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff652c214f1    0x000001cd1c3e2ca2
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000006c8840
0x5ffe78:    0x0000000000000001    0x00007ff653027050
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** `r10d` held 262144 (in hex `0x40000`). `dec` subtracts 1, and now it holds 262143 (in hex `0x3ffff`).
- **Registers:**  `r10` was `0x40000` and is now `0x3ffff`. `rip` was `0x7ff652c21485` and is now `0x7ff652c21488`. The instruction is 3 bytes long (`41 ff ca`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 84, line 88: `jnz .Add_Four_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff652c21488 <Add_Four.Add_Four_Next+10>:    jne    0x7ff652c2147e <Add_Four.Add_Four_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff652c27040     140695927156800        r8  0x989680           10000000             * rip    0x7ff652c2147e     <Add_Four.Add_Four_…
  rbx 0x9a5              2469                   r9  0x9a5              2469                   eflags 0x216              [ PF AF IF ]
  rcx 0x7d0              2000                   r10 0x3ffff            262143                 cs     0x33               51
  rdx 0x47ae04           4697604                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x101              257                    es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff652c214f1    0x000001cd1c3e2ca2
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000006c8840
0x5ffe78:    0x0000000000000001    0x00007ff653027050
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Add_Four_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff652c21488` and is now `0x7ff652c2147e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 84, line 85: `addps xmm0, [rax]`

*add four numbers*

```text
(gdb) x/i $rip
=> 0x7ff652c2147e <Add_Four.Add_Four_Next>:    addps  xmm0,XMMWORD PTR [rax]
(gdb) x/16xb 0x7ff652c27040
0x7ff652c27040 <Numbers+16>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x80    0x3f
0x7ff652c27048 <Numbers+24>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x80    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x7ff652c27040     140695927156800        r8  0x989680           10000000             * rip    0x7ff652c21481     <Add_Four.Add_Four_…
  rbx 0x9a5              2469                   r9  0x9a5              2469                   eflags 0x216              [ PF AF IF ]
  rcx 0x7d0              2000                   r10 0x3ffff            262143                 cs     0x33               51
  rdx 0x47ae04           4697604                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x101              257                    es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff652c214f1    0x000001cd1c3e2ca2
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000006c8840
0x5ffe78:    0x0000000000000001    0x00007ff653027050
(gdb) x/16xb 0x7ff652c27040
0x7ff652c27040 <Numbers+16>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x80    0x3f
0x7ff652c27048 <Numbers+24>:    0x00    0x00    0x80    0x3f    0x00    0x00    0x80    0x3f
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4000, 0x0, 0x4000, 0x0, 0x4000, 0x0, 0x4000}, v8_half = {0x0, 0x4000, 0x0, 0x4000, 0x0, 0x4000, 0x0, 0x4000}, v4_float = {0x40000000, 0x40000000, 0x40000000, 0x40000000}, v2_double = {0x4000000040000000, 0x4000000040000000}, v16_int8 = {0x0, 0x0, 0x0, 0x40, 0x0, 0x0, 0x0, 0x40, 0x0, 0x0, 0x0, 0x40, 0x0, 0x0, 0x0, 0x40}, v8_int16 = {0x0, 0x4000, 0x0, 0x4000, 0x0, 0x4000, 0x0, 0x4000}, v4_int32 = {0x40000000, 0x40000000, 0x40000000, 0x40000000}, v2_int64 = {0x4000000040000000, 0x4000000040000000}, uint128 = 0x40000000400000004000000040000000}
```

- **What:** First the processor works out the address. `rax` holds `0x7ff652c27040`. That is the address: `0x7ff652c27040`. It works on four floats at once. Read each column from top to bottom: ` 1 1 1 1 first 1 1 1 1 second 2 2 2 2 result`
- **Registers:**  `rip` was `0x7ff652c2147e` and is now `0x7ff652c21481`. The instruction is 3 bytes long (`0f 58 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff652c27040`: `00 00 80 3f 00 00 80 3f 00 00 80 3f 00 00 80 3f`. The lowest byte stands first. Reading does not change them.

#### Step 53 of 84, line 86: `add rax, 16`

*go to the next group*

```text
(gdb) x/i $rip
=> 0x7ff652c21481 <Add_Four.Add_Four_Next+3>:    add    rax,0x10
(gdb) stepi
(gdb) info registers
* rax 0x7ff652c27050     140695927156816        r8  0x989680           10000000             * rip    0x7ff652c21485     <Add_Four.Add_Four_…
  rbx 0x9a5              2469                   r9  0x9a5              2469                 * eflags 0x206              [ PF IF ]
  rcx 0x7d0              2000                   r10 0x3ffff            262143                 cs     0x33               51
  rdx 0x47ae04           4697604                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x101              257                    es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff652c214f1    0x000001cd1c3e2ca2
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000006c8840
0x5ffe78:    0x0000000000000001    0x00007ff653027050
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** `rax` held `0x7ff652c27040`. The processor calculates 0x7ff652c27040 + 16 = 0x7ff652c27050 and puts the result into `rax`.
- **Registers:**  `rax` was `0x7ff652c27040` and is now `0x7ff652c27050`. `rip` was `0x7ff652c21481` and is now `0x7ff652c21485`. The instruction is 4 bytes long (`48 83 c0 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 84, line 87: `dec r10d`

*one group less*

```text
(gdb) x/i $rip
=> 0x7ff652c21485 <Add_Four.Add_Four_Next+7>:    dec    r10d
(gdb) stepi
(gdb) info registers
  rax 0x7ff652c27050     140695927156816        r8  0x989680           10000000             * rip    0x7ff652c21488     <Add_Four.Add_Four_…
  rbx 0x9a5              2469                   r9  0x9a5              2469                 * eflags 0x202              [ IF ]
  rcx 0x7d0              2000                 * r10 0x3fffe            262142                 cs     0x33               51
  rdx 0x47ae04           4697604                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x101              257                    es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff652c214f1    0x000001cd1c3e2ca2
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000006c8840
0x5ffe78:    0x0000000000000001    0x00007ff653027050
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** `r10d` held 262143 (in hex `0x3ffff`). `dec` subtracts 1, and now it holds 262142 (in hex `0x3fffe`).
- **Registers:**  `r10` was `0x3ffff` and is now `0x3fffe`. `rip` was `0x7ff652c21485` and is now `0x7ff652c21488`. The instruction is 3 bytes long (`41 ff ca`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 84, line 88: `jnz .Add_Four_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff652c21488 <Add_Four.Add_Four_Next+10>:    jne    0x7ff652c2147e <Add_Four.Add_Four_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff652c27050     140695927156816        r8  0x989680           10000000             * rip    0x7ff652c2147e     <Add_Four.Add_Four_…
  rbx 0x9a5              2469                   r9  0x9a5              2469                   eflags 0x202              [ IF ]
  rcx 0x7d0              2000                   r10 0x3fffe            262142                 cs     0x33               51
  rdx 0x47ae04           4697604                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x101              257                    es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff652c214f1    0x000001cd1c3e2ca2
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000006c8840
0x5ffe78:    0x0000000000000001    0x00007ff653027050
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Add_Four_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff652c21488` and is now `0x7ff652c2147e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run.** The program would now repeat lines that you know. So we let it run by itself, up to the next new line. `tbreak` is a breakpoint that works only once:

```powershell
(gdb) tbreak *main-9
(gdb) continue
```

#### Step 56 of 84, line 90: `haddps xmm0, xmm0`

*four sums become two*

```text
(gdb) x/i $rip
=> 0x7ff652c2148a <Add_Four.Add_Four_Collect>:    haddps xmm0,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x7ff653027030     140695931351088        r8  0x989680           10000000             * rip    0x7ff652c2148e     <Add_Four.Add_Four_…
  rbx 0x9a5              2469                   r9  0x9a5              2469                   eflags 0x246              [ PF ZF IF ]
  rcx 0x7d0              2000                   r10 0x0                0                      cs     0x33               51
  rdx 0x47ae04           4697604                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x101              257                    es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff652c214f1    0x000001cd1c3e2ca2
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000006c8840
0x5ffe78:    0x0000000000000001    0x00007ff653027050
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4900, 0x0, 0x4900, 0x0, 0x4900, 0x0, 0x4900}, v8_half = {0x0, 0x4900, 0x0, 0x4900, 0x0, 0x4900, 0x0, 0x4900}, v4_float = {0x49000000, 0x49000000, 0x49000000, 0x49000000}, v2_double = {0x4900000049000000, 0x4900000049000000}, v16_int8 = {0x0, 0x0, 0x0, 0x49, 0x0, 0x0, 0x0, 0x49, 0x0, 0x0, 0x0, 0x49, 0x0, 0x0, 0x0, 0x49}, v8_int16 = {0x0, 0x4900, 0x0, 0x4900, 0x0, 0x4900, 0x0, 0x4900}, v4_int32 = {0x49000000, 0x49000000, 0x49000000, 0x49000000}, v2_int64 = {0x4900000049000000, 0x4900000049000000}, uint128 = 0x49000000490000004900000049000000}
```

- **What:** It works on four floats at once. Read each column from top to bottom: ` 262144 262144 262144 262144 first 262144 262144 262144 262144 second 524288 524288 524288 524288 result`
- **Registers:**  `rip` was `0x7ff652c2148a` and is now `0x7ff652c2148e`. The instruction is 4 bytes long (`f2 0f 7c c0`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 84, line 91: `haddps xmm0, xmm0`

*two sums become one*

```text
(gdb) x/i $rip
=> 0x7ff652c2148e <Add_Four.Add_Four_Collect+4>:    haddps xmm0,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x7ff653027030     140695931351088        r8  0x989680           10000000             * rip    0x7ff652c21492     <Add_Four.Add_Four_…
  rbx 0x9a5              2469                   r9  0x9a5              2469                   eflags 0x246              [ PF ZF IF ]
  rcx 0x7d0              2000                   r10 0x0                0                      cs     0x33               51
  rdx 0x47ae04           4697604                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x101              257                    es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff652c214f1    0x000001cd1c3e2ca2
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000006c8840
0x5ffe78:    0x0000000000000001    0x00007ff653027050
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4980, 0x0, 0x4980, 0x0, 0x4980, 0x0, 0x4980}, v8_half = {0x0, 0x4980, 0x0, 0x4980, 0x0, 0x4980, 0x0, 0x4980}, v4_float = {0x49800000, 0x49800000, 0x49800000, 0x49800000}, v2_double = {0x4980000049800000, 0x4980000049800000}, v16_int8 = {0x0, 0x0, 0x80, 0x49, 0x0, 0x0, 0x80, 0x49, 0x0, 0x0, 0x80, 0x49, 0x0, 0x0, 0x80, 0x49}, v8_int16 = {0x0, 0x4980, 0x0, 0x4980, 0x0, 0x4980, 0x0, 0x4980}, v4_int32 = {0x49800000, 0x49800000, 0x49800000, 0x49800000}, v2_int64 = {0x4980000049800000, 0x4980000049800000}, uint128 = 0x49800000498000004980000049800000}
```

- **What:** It works on four floats at once. Read each column from top to bottom: ` 524288 524288 524288 524288 first 524288 524288 524288 524288 second 1048576 1048576 1048576 1048576 result`
- **Registers:**  `rip` was `0x7ff652c2148e` and is now `0x7ff652c21492`. The instruction is 4 bytes long (`f2 0f 7c c0`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 84, line 92: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff652c21492 <Add_Four.Add_Four_Collect+8>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x7ff653027030     140695931351088        r8  0x989680           10000000             * rip    0x7ff652c214f1     <main.main_Four_Rou…
  rbx 0x9a5              2469                   r9  0x9a5              2469                   eflags 0x246              [ PF ZF IF ]
  rcx 0x7d0              2000                   r10 0x0                0                      cs     0x33               51
  rdx 0x47ae04           4697604                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0xc8               200                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x101              257                    es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x000001cd1c3e2ca2    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000006c8840    0x0000000000000001
0x5ffe80:    0x00007ff653027050    0x00007ff652c210c9
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff652c214f1`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff652c21492` and is now `0x7ff652c214f1`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `f1 14 c2 52 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 59 of 84, line 133: `dec r12d`

*one round less*

```text
(gdb) x/i $rip
=> 0x7ff652c214f1 <main.main_Four_Round+5>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x7ff653027030     140695931351088        r8  0x989680           10000000             * rip    0x7ff652c214f4     <main.main_Four_Rou…
  rbx 0x9a5              2469                   r9  0x9a5              2469                 * eflags 0x202              [ IF ]
  rcx 0x7d0              2000                   r10 0x0                0                      cs     0x33               51
  rdx 0x47ae04           4697604                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                    * r12 0xc7               199                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x101              257                    es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x000001cd1c3e2ca2    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000006c8840    0x0000000000000001
0x5ffe80:    0x00007ff653027050    0x00007ff652c210c9
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** `r12d` held 200 (in hex `0xc8`). `dec` subtracts 1, and now it holds 199 (in hex `0xc7`).
- **Registers:**  `r12` was `0xc8` and is now `0xc7`. `rip` was `0x7ff652c214f1` and is now `0x7ff652c214f4`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 84, line 134: `jnz .main_Four_Round`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff652c214f4 <main.main_Four_Round+8>:    jne    0x7ff652c214ec <main.main_Four_Round>
(gdb) stepi
(gdb) info registers
  rax 0x7ff653027030     140695931351088        r8  0x989680           10000000             * rip    0x7ff652c214ec     <main.main_Four_Rou…
  rbx 0x9a5              2469                   r9  0x9a5              2469                   eflags 0x202              [ IF ]
  rcx 0x7d0              2000                   r10 0x0                0                      cs     0x33               51
  rdx 0x47ae04           4697604                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0xc7               199                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x101              257                    es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x000001cd1c3e2ca2    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000006c8840    0x0000000000000001
0x5ffe80:    0x00007ff653027050    0x00007ff652c210c9
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Four_Round`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff652c214f4` and is now `0x7ff652c214ec`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 84, line 132: `call Add_Four`

*four at once*

```text
(gdb) x/i $rip
=> 0x7ff652c214ec <main.main_Four_Round>:    call   0x7ff652c2146e <Add_Four.Add_Four_Start>
(gdb) stepi
(gdb) info registers
  rax 0x7ff653027030     140695931351088        r8  0x989680           10000000             * rip    0x7ff652c2146e     <Add_Four.Add_Four_…
  rbx 0x9a5              2469                   r9  0x9a5              2469                   eflags 0x202              [ IF ]
  rcx 0x7d0              2000                   r10 0x0                0                      cs     0x33               51
  rdx 0x47ae04           4697604                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0xc7               199                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x101              257                    es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff652c214f1    0x000001cd1c3e2ca2
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000006c8840
0x5ffe78:    0x0000000000000001    0x00007ff653027050
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff652c214f1`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Add_Four`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff652c214ec` and is now `0x7ff652c2146e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `f1 14 c2 52 f6 7f 00 00`. As a number that is `0x7ff652c214f1`.

#### Step 62 of 84, line 81: `lea rax, [Numbers]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x7ff652c2146e <Add_Four.Add_Four_Start>:    lea    rax,[rip+0x5bbb]        # 0x7ff652c27030 <Numbers>
(gdb) stepi
(gdb) info registers
* rax 0x7ff652c27030     140695927156784        r8  0x989680           10000000             * rip    0x7ff652c21475     <Add_Four.Add_Four_…
  rbx 0x9a5              2469                   r9  0x9a5              2469                   eflags 0x202              [ IF ]
  rcx 0x7d0              2000                   r10 0x0                0                      cs     0x33               51
  rdx 0x47ae04           4697604                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0xc7               199                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x101              257                    es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff652c214f1    0x000001cd1c3e2ca2
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000006c8840
0x5ffe78:    0x0000000000000001    0x00007ff653027050
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff652c27030` goes into `rax`.
- **Registers:**  `rax` was `0x7ff653027030` and is now `0x7ff652c27030`. `rip` was `0x7ff652c2146e` and is now `0x7ff652c21475`. The instruction is 7 bytes long (`48 8d 05 bb 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 84, line 82: `xorps xmm0, xmm0`

*four sums, all 0*

```text
(gdb) x/i $rip
=> 0x7ff652c21475 <Add_Four.Add_Four_Start+7>:    xorps  xmm0,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x7ff652c27030     140695927156784        r8  0x989680           10000000             * rip    0x7ff652c21478     <Add_Four.Add_Four_…
  rbx 0x9a5              2469                   r9  0x9a5              2469                   eflags 0x202              [ IF ]
  rcx 0x7d0              2000                   r10 0x0                0                      cs     0x33               51
  rdx 0x47ae04           4697604                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0xc7               199                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x101              257                    es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff652c214f1    0x000001cd1c3e2ca2
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000006c8840
0x5ffe78:    0x0000000000000001    0x00007ff653027050
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** A register `xor` itself is always 0. So all four floats in `xmm0` are 0 now.
- **Registers:**  `rip` was `0x7ff652c21475` and is now `0x7ff652c21478`. The instruction is 3 bytes long (`0f 57 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 84, line 83: `mov r10d, COUNT/4`

*load the count of the groups*

```text
(gdb) x/i $rip
=> 0x7ff652c21478 <Add_Four.Add_Four_Start+10>:    mov    r10d,0x40000
(gdb) stepi
(gdb) info registers
  rax 0x7ff652c27030     140695927156784        r8  0x989680           10000000             * rip    0x7ff652c2147e     <Add_Four.Add_Four_…
  rbx 0x9a5              2469                   r9  0x9a5              2469                   eflags 0x202              [ IF ]
  rcx 0x7d0              2000                 * r10 0x40000            262144                 cs     0x33               51
  rdx 0x47ae04           4697604                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0xc7               199                    ds     0x2b               43
  rdi 0x2d               45                     r13 0x101              257                    es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff652c214f1    0x000001cd1c3e2ca2
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000006c8840
0x5ffe78:    0x0000000000000001    0x00007ff653027050
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 262144 (in hex `0x40000`) into `r10d`. That fills 4 bytes. Before, `r10d` held `0`. That old number is gone now. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x0` and is now `0x40000`. `rip` was `0x7ff652c21478` and is now `0x7ff652c2147e`. The instruction is 6 bytes long (`41 ba 00 00 04 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run.** The program would now repeat lines that you know. So we let it run by itself, up to the next new line. `tbreak` is a breakpoint that works only once:

```powershell
(gdb) tbreak *main+99
(gdb) continue
```

#### Step 65 of 84, line 135: `movss [Sum_2], xmm0`

*keep the sum*

```text
(gdb) x/i $rip
=> 0x7ff652c214f6 <main.main_Four_Round+10>:    movss  DWORD PTR [rip+0x405b36],xmm0        # 0x7ff653027034 <Sum_2>
(gdb) x/4xb 0x7ff653027034
0x7ff653027034 <Sum_2>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff653027030     140695931351088        r8  0x989680           10000000             * rip    0x7ff652c214fe     <main.main_Four_Rou…
  rbx 0x9a5              2469                   r9  0x9a5              2469                   eflags 0x246              [ PF ZF IF ]
  rcx 0x7d0              2000                   r10 0x0                0                      cs     0x33               51
  rdx 0x47ae04           4697604                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x101              257                    es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x000001cd1c3e2ca2    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000006c8840    0x0000000000000001
0x5ffe80:    0x00007ff653027050    0x00007ff652c210c9
(gdb) x/4xb 0x7ff653027034
0x7ff653027034 <Sum_2>:    0x00    0x00    0x80    0x49
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4980, 0x0, 0x4980, 0x0, 0x4980, 0x0, 0x4980}, v8_half = {0x0, 0x4980, 0x0, 0x4980, 0x0, 0x4980, 0x0, 0x4980}, v4_float = {0x49800000, 0x49800000, 0x49800000, 0x49800000}, v2_double = {0x4980000049800000, 0x4980000049800000}, v16_int8 = {0x0, 0x0, 0x80, 0x49, 0x0, 0x0, 0x80, 0x49, 0x0, 0x0, 0x80, 0x49, 0x0, 0x0, 0x80, 0x49}, v8_int16 = {0x0, 0x4980, 0x0, 0x4980, 0x0, 0x4980, 0x0, 0x4980}, v4_int32 = {0x49800000, 0x49800000, 0x49800000, 0x49800000}, v2_int64 = {0x4980000049800000, 0x4980000049800000}, uint128 = 0x49800000498000004980000049800000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff653027034`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Sum_2]`. The number is 1048576.
- **Registers:**  `rip` was `0x7ff652c214f6` and is now `0x7ff652c214fe`. The instruction is 8 bytes long (`f3 0f 11 05 36 5b 40 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff653027034` were `00 00 00 00` and are now `00 00 80 49`. The lowest byte stands first. As a float that is 1048576.

#### Step 66 of 84, line 136: `call clock`

*read the clock*

```text
(gdb) x/i $rip
=> 0x7ff652c214fe <main.main_Four_Round+18>:    call   0x7ff652c22800 <clock>
(gdb) nexti
(gdb) info registers
* rax 0xa53              2643                   r8  0x989680           10000000             * rip    0x7ff652c21503     <main.main_Four_Rou…
  rbx 0x9a5              2469                 * r9  0xa53              2643                 * eflags 0x206              [ PF IF ]
  rcx 0x7d0              2000                 * r10 0x1                1                      cs     0x33               51
* rdx 0x622766           6432614                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x101              257                    es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x000001cd1c58a604    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000006c8840    0x0000000000000001
0x5ffe80:    0x00007ff653027050    0x00007ff652c210c9
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `clock`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 2643 (in hex `0xa53`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff653027030` and is now `0xa53`. `rdx` was `0x47ae04` and is now `0x622766`. `r9` was `0x9a5` and is now `0xa53`. `r10` was `0x0` and is now `0x1`. `rip` was `0x7ff652c214fe` and is now `0x7ff652c21503`. The instruction is 5 bytes long (`e8 fd 12 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 67 of 84, line 137: `sub eax, ebx`

*the time that has passed*

```text
(gdb) x/i $rip
=> 0x7ff652c21503 <main.main_Four_Round+23>:    sub    eax,ebx
(gdb) stepi
(gdb) info registers
* rax 0xae               174                    r8  0x989680           10000000             * rip    0x7ff652c21505     <main.main_Four_Rou…
  rbx 0x9a5              2469                   r9  0xa53              2643                 * eflags 0x212              [ AF IF ]
  rcx 0x7d0              2000                   r10 0x1                1                      cs     0x33               51
  rdx 0x622766           6432614                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x101              257                    es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x000001cd1c58a604    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000006c8840    0x0000000000000001
0x5ffe80:    0x00007ff653027050    0x00007ff652c210c9
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** `eax` held 2643 (in hex `0xa53`). `ebx` holds 2469 (in hex `0x9a5`). The processor calculates 2643 − 2469 = 174 and puts the result into `eax`.
- **Registers:**  `rax` was `0xa53` and is now `0xae`. `rip` was `0x7ff652c21503` and is now `0x7ff652c21505`. The instruction is 2 bytes long (`29 d8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 84, line 138: `mov ebx, eax`

*keep it*

```text
(gdb) x/i $rip
=> 0x7ff652c21505 <main.main_Four_Round+25>:    mov    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0xae               174                    r8  0x989680           10000000             * rip    0x7ff652c21507     <main.main_Show>
* rbx 0xae               174                    r9  0xa53              2643                   eflags 0x212              [ AF IF ]
  rcx 0x7d0              2000                   r10 0x1                1                      cs     0x33               51
  rdx 0x622766           6432614                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x101              257                    es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x000001cd1c58a604    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000006c8840    0x0000000000000001
0x5ffe80:    0x00007ff653027050    0x00007ff652c210c9
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `ebx`. The number is 174 (in hex `0xae`). Before, `ebx` held 2469 (in hex `0x9a5`). That old number is gone now. `eax` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x9a5` and is now `0xae`. `rip` was `0x7ff652c21505` and is now `0x7ff652c21507`. The instruction is 2 bytes long (`89 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 84, line 140: `cvtss2sd xmm1, [Sum_1]`

*load the first sum*

```text
(gdb) x/i $rip
=> 0x7ff652c21507 <main.main_Show>:    cvtss2sd xmm1,DWORD PTR [rip+0x405b21]        # 0x7ff653027030 <Sum_1>
(gdb) x/4xb 0x7ff653027030
0x7ff653027030 <Sum_1>:    0x00    0x00    0x80    0x49
(gdb) stepi
(gdb) info registers
  rax 0xae               174                    r8  0x989680           10000000             * rip    0x7ff652c2150f     <main.main_Show+8>
  rbx 0xae               174                    r9  0xa53              2643                   eflags 0x212              [ AF IF ]
  rcx 0x7d0              2000                   r10 0x1                1                      cs     0x33               51
  rdx 0x622766           6432614                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x101              257                    es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x000001cd1c58a604    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000006c8840    0x0000000000000001
0x5ffe80:    0x00007ff653027050    0x00007ff652c210c9
(gdb) x/4xb 0x7ff653027030
0x7ff653027030 <Sum_1>:    0x00    0x00    0x80    0x49
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4130, 0x505c, 0x6275, 0x696c, 0x5c63}, v8_half = {0x0, 0x0, 0x0, 0x4130, 0x505c, 0x6275, 0x696c, 0x5c63}, v4_float = {0x0, 0x41300000, 0x6275505c, 0x5c63696c}, v2_double = {0x4130000000000000, 0x5c63696c6275505c}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x30, 0x41, 0x5c, 0x50, 0x75, 0x62, 0x6c, 0x69, 0x63, 0x5c}, v8_int16 = {0x0, 0x0, 0x0, 0x4130, 0x505c, 0x6275, 0x696c, 0x5c63}, v4_int32 = {0x0, 0x41300000, 0x6275505c, 0x5c63696c}, v2_int64 = {0x4130000000000000, 0x5c63696c6275505c}, uint128 = 0x5c63696c6275505c4130000000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff653027030`. It makes a double (8 bytes) from the float 1048576. The result is 1048576. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff652c21507` and is now `0x7ff652c2150f`. The instruction is 8 bytes long (`f3 0f 5a 0d 21 5b 40 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff653027030`: `00 00 80 49`. The lowest byte stands first. Reading does not change them. As a float that is 1048576.

#### Step 70 of 84, line 141: `movq rdx, xmm1`

*Windows wants a copy*

```text
(gdb) x/i $rip
=> 0x7ff652c2150f <main.main_Show+8>:    movq   rdx,xmm1
(gdb) stepi
(gdb) info registers
  rax 0xae               174                    r8  0x989680           10000000             * rip    0x7ff652c21514     <main.main_Show+13>
  rbx 0xae               174                    r9  0xa53              2643                   eflags 0x212              [ AF IF ]
  rcx 0x7d0              2000                   r10 0x1                1                      cs     0x33               51
* rdx 0x4130000000000000 4697254411347427328    r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x101              257                    es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x000001cd1c58a604    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000006c8840    0x0000000000000001
0x5ffe80:    0x00007ff653027050    0x00007ff652c210c9
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4130, 0x505c, 0x6275, 0x696c, 0x5c63}, v8_half = {0x0, 0x0, 0x0, 0x4130, 0x505c, 0x6275, 0x696c, 0x5c63}, v4_float = {0x0, 0x41300000, 0x6275505c, 0x5c63696c}, v2_double = {0x4130000000000000, 0x5c63696c6275505c}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x30, 0x41, 0x5c, 0x50, 0x75, 0x62, 0x6c, 0x69, 0x63, 0x5c}, v8_int16 = {0x0, 0x0, 0x0, 0x4130, 0x505c, 0x6275, 0x696c, 0x5c63}, v4_int32 = {0x0, 0x41300000, 0x6275505c, 0x5c63696c}, v2_int64 = {0x4130000000000000, 0x5c63696c6275505c}, uint128 = 0x5c63696c6275505c4130000000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm1` into `rdx`: `0x4130000000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `rdx` was `0x622766` and is now `0x4130000000000000`. `rip` was `0x7ff652c2150f` and is now `0x7ff652c21514`. The instruction is 5 bytes long (`66 48 0f 7e ca`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 84, line 142: `cvtss2sd xmm2, [Sum_2]`

*load the second sum*

```text
(gdb) x/i $rip
=> 0x7ff652c21514 <main.main_Show+13>:    cvtss2sd xmm2,DWORD PTR [rip+0x405b18]        # 0x7ff653027034 <Sum_2>
(gdb) x/4xb 0x7ff653027034
0x7ff653027034 <Sum_2>:    0x00    0x00    0x80    0x49
(gdb) stepi
(gdb) info registers
  rax 0xae               174                    r8  0x989680           10000000             * rip    0x7ff652c2151c     <main.main_Show+21>
  rbx 0xae               174                    r9  0xa53              2643                   eflags 0x212              [ AF IF ]
  rcx 0x7d0              2000                   r10 0x1                1                      cs     0x33               51
  rdx 0x4130000000000000 4697254411347427328    r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x101              257                    es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x000001cd1c58a604    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000006c8840    0x0000000000000001
0x5ffe80:    0x00007ff653027050    0x00007ff652c210c9
(gdb) x/4xb 0x7ff653027034
0x7ff653027034 <Sum_2>:    0x00    0x00    0x80    0x49
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4130, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4130, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x41300000, 0x0, 0x0}, v2_double = {0x4130000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x30, 0x41, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4130, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x41300000, 0x0, 0x0}, v2_int64 = {0x4130000000000000, 0x0}, uint128 = 0x4130000000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff653027034`. It makes a double (8 bytes) from the float 1048576. The result is 1048576. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff652c21514` and is now `0x7ff652c2151c`. The instruction is 8 bytes long (`f3 0f 5a 15 18 5b 40 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff653027034`: `00 00 80 49`. The lowest byte stands first. Reading does not change them. As a float that is 1048576.

#### Step 72 of 84, line 143: `movq r8, xmm2`

*Windows wants a copy*

```text
(gdb) x/i $rip
=> 0x7ff652c2151c <main.main_Show+21>:    movq   r8,xmm2
(gdb) stepi
(gdb) info registers
  rax 0xae               174                  * r8  0x4130000000000000 4697254411347427328  * rip    0x7ff652c21521     <main.main_Show+26>
  rbx 0xae               174                    r9  0xa53              2643                   eflags 0x212              [ AF IF ]
  rcx 0x7d0              2000                   r10 0x1                1                      cs     0x33               51
  rdx 0x4130000000000000 4697254411347427328    r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x101              257                    es     0x2b               43
  rbp 0x7ff653027058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6cbe80           7126656                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x000001cd1c58a604    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000006c8840    0x0000000000000001
0x5ffe80:    0x00007ff653027050    0x00007ff652c210c9
(gdb) x/60xb 0x7ff652c23000
0x7ff652c23000 <__data_start__>:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x7ff652c23008 <__data_start__+8>:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x7ff652c23010 <__data_start__+16>:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x7ff652c23018 <__data_start__+24>:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x7ff652c23020 <__data_start__+32>:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x7ff652c23028 <Text_Time+4>:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x7ff652c23030 <Text_Time+12>:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x7ff652c23038 <Text_Time+20>:    0x25    0x64    0x0a    0x00
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4130, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4130, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x41300000, 0x0, 0x0}, v2_double = {0x4130000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x30, 0x41, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4130, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x41300000, 0x0, 0x0}, v2_int64 = {0x4130000000000000, 0x0}, uint128 = 0x4130000000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm2` into `r8`: `0x4130000000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `r8` was `0x989680` and is now `0x4130000000000000`. `rip` was `0x7ff652c2151c` and is now `0x7ff652c21521`. The instruction is 5 bytes long (`66 49 0f 7e d0`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 1 to 72 of the 84 steps of `race`.** You find all of them in the extra book [44-sse.pdf](../textbook/steps/44-sse.pdf).

The other steps follow in [Week 62a](../WEEK062/WEEK062a.md).

---

## More Programs

The extra book [44-sse.pdf](../textbook/steps/44-sse.pdf) shows the steps of the other programs of this chapter, too: `broken` (2), `dot` (12), `fixed` (11), `highest4` (15), `order` (12), `sparks` (264).

[Back to Week 61](WEEK061.md)
