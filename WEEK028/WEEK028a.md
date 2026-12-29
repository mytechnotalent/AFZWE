# Week 28a: Every Line and Every Step in GDB

This is the second notebook of [Week 28](WEEK028.md), *Bits: and, or, xor, not and Masks*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `keys.asm`: the source code

```nasm
;
; FILE: keys.asm
;
; DESCRIPTION:
; Keeps the keys of a player in single bits.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

KEY_BLUE                      equ 1                             ; bit 0
KEY_YELLOW                    equ 2                             ; bit 1
KEY_RED                       equ 4                             ; bit 2

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "keys %d  red %d", 10, 0                            ; line for the bits

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Sets, tests and clears bits.
;
; @details One number holds all keys.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  xor       ebx, ebx                                            ; no keys at the start
.main_Take:
  or        ebx, KEY_BLUE                                       ; take the blue key
  or        ebx, KEY_RED                                        ; take the red key
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, ebx                                            ; load all keys
  xor       r8d, r8d                                            ; begin with no
  test      ebx, KEY_RED                                        ; is the red bit set?
  setnz     r8b                                                 ; yes, make it 1
  call      printf                                              ; show it
.main_Lose:
  and       ebx, ~KEY_RED                                       ; lose the red key
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, ebx                                            ; load all keys
  xor       r8d, r8d                                            ; begin with no
  test      ebx, KEY_RED                                        ; is the red bit set?
  setnz     r8b                                                 ; yes, make it 1
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                     | **What it does**                                             |
| -------- | ---------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`              | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`                | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 18       | `KEY_BLUE equ 1`             | It gives a number a name: `KEY_BLUE` means `1` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 19       | `KEY_YELLOW equ 2`           | It gives a number a name: `KEY_YELLOW` means `2` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 20       | `KEY_RED equ 4`              | It gives a number a name: `KEY_RED` means `4` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 26       | `section .data`              | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 27       | `Text:`                      | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 28       | `db "keys %d red %d", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 34       | `section .text`              | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 44       | `main:`                      | The function `main` begins here. What it does: Sets, tests and clears bits. |
| 45       | `.main_Push_Registers:`      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 46       | `push rbx`                   | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 47       | `sub rsp, 32`                | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 48       | `xor ebx, ebx`               | It compares `ebx` with itself, bit by bit. Equal bits give 0, so `ebx` becomes 0. This is the short way to write 0 into a register. Writing to `ebx` sets the upper half of `rbx` to 0. ZF becomes 1. |
| 49       | `.main_Take:`                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Take`. |
| 50       | `or ebx, KEY_BLUE`           | It sets every bit of `ebx` to 1 where the number `KEY_BLUE` (that is 1) has a 1, and leaves the others alone. Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 51       | `or ebx, KEY_RED`            | It sets every bit of `ebx` to 1 where the number `KEY_RED` (that is 4) has a 1, and leaves the others alone. Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 52       | `lea rcx, [Text]`            | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 53       | `mov edx, ebx`               | It copies the number in `ebx` into `edx`. `ebx` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 54       | `xor r8d, r8d`               | It compares `r8d` with itself, bit by bit. Equal bits give 0, so `r8d` becomes 0. This is the short way to write 0 into a register. Writing to `r8d` sets the upper half of `r8` to 0. ZF becomes 1. |
| 55       | `test ebx, KEY_RED`          | It looks at the bits of `ebx` where the number `KEY_RED` (that is 4) has a 1, and changes nothing but the flags. ZF becomes 1 if all of these bits are 0. |
| 56       | `setnz r8b`                  | It writes 1 into `r8b` if the result was not 0 (ZF is 0), and 0 if not. No flag changes. |
| 57       | `call printf`                | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 58       | `.main_Lose:`                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Lose`. |
| 59       | `and ebx, ~KEY_RED`          | It keeps the bits of `ebx` where the number `~KEY_RED` also has a 1, and sets all others to 0. Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 60       | `lea rcx, [Text]`            | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 61       | `mov edx, ebx`               | It copies the number in `ebx` into `edx`. `ebx` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 62       | `xor r8d, r8d`               | It compares `r8d` with itself, bit by bit. Equal bits give 0, so `r8d` becomes 0. This is the short way to write 0 into a register. Writing to `r8d` sets the upper half of `r8` to 0. ZF becomes 1. |
| 63       | `test ebx, KEY_RED`          | It looks at the bits of `ebx` where the number `KEY_RED` (that is 4) has a 1, and changes nothing but the flags. ZF becomes 1 if all of these bits are 0. |
| 64       | `setnz r8b`                  | It writes 1 into `r8b` if the result was not 0 (ZF is 0), and 0 if not. No flag changes. |
| 65       | `call printf`                | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 66       | `.main_Pop_Registers:`       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 67       | `xor eax, eax`               | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 68       | `add rsp, 32`                | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 69       | `pop rbx`                    | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 70       | `ret`                        | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `keys` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK028
PS> nasm -f win64 keys.asm
PS> gcc keys.obj -o keys.exe
PS> gdb -q .\keys.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff632441450 in main ()
(gdb) x/i $rip
=> 0x7ff632441450 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 28 keys
```

#### Step 1 of 22, line 46: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff632441450 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff632447170     140695382028656        r8  0x717190           7434640              * rip    0x7ff632441451     <main+1>
  rbx 0x7ff632447040     140695382028352        r9  0x713618           7419416                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xf58558f95e0e     269953072193038        cs     0x33               51
  rdx 0x70af90           7384976                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x70af90           7384976                es     0x2b               43
  rbp 0x7ff632447048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x70de40           7396928                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff632447040    0x00007ff6324410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6324414a0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/17xb 0x7ff632443000
0x7ff632443000 <__data_start__>:    0x6b    0x65    0x79    0x73    0x20    0x25    0x64    0x20
0x7ff632443008 <__data_start__+8>:    0x20    0x72    0x65    0x64    0x20    0x25    0x64    0x0a
0x7ff632443010 <__data_start__+16>:    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff632447040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff632441450` and is now `0x7ff632441451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `40 70 44 32 f6 7f 00 00`. As a number that is `0x7ff632447040`.

#### Step 2 of 22, line 47: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff632441451 <main+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff632447170     140695382028656        r8  0x717190           7434640              * rip    0x7ff632441455     <main+5>
  rbx 0x7ff632447040     140695382028352        r9  0x713618           7419416                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xf58558f95e0e     269953072193038        cs     0x33               51
  rdx 0x70af90           7384976                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x70af90           7384976                es     0x2b               43
  rbp 0x7ff632447048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x70de40           7396928                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff632447040
0x5ffe80:    0x00007ff632447040    0x00007ff6324410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/17xb 0x7ff632443000
0x7ff632443000 <__data_start__>:    0x6b    0x65    0x79    0x73    0x20    0x25    0x64    0x20
0x7ff632443008 <__data_start__+8>:    0x20    0x72    0x65    0x64    0x20    0x25    0x64    0x0a
0x7ff632443010 <__data_start__+16>:    0x00
```

- **What:** `rsp` held 6291072 (in hex `0x5ffe80`). The processor calculates 6291072 − 32 = 6291040 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe60`. `rip` was `0x7ff632441451` and is now `0x7ff632441455`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 3 of 22, line 48: `xor ebx, ebx`

*no keys at the start*

```text
(gdb) x/i $rip
=> 0x7ff632441455 <main+5>:    xor    ebx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x7ff632447170     140695382028656        r8  0x717190           7434640              * rip    0x7ff632441457     <main.main_Take>
* rbx 0x0                0                      r9  0x713618           7419416              * eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0xf58558f95e0e     269953072193038        cs     0x33               51
  rdx 0x70af90           7384976                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x70af90           7384976                es     0x2b               43
  rbp 0x7ff632447048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de40           7396928                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff632447040
0x5ffe80:    0x00007ff632447040    0x00007ff6324410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/17xb 0x7ff632443000
0x7ff632443000 <__data_start__>:    0x6b    0x65    0x79    0x73    0x20    0x25    0x64    0x20
0x7ff632443008 <__data_start__+8>:    0x20    0x72    0x65    0x64    0x20    0x25    0x64    0x0a
0x7ff632443010 <__data_start__+16>:    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ebx`. Before, it held 843345984 (in hex `0x32447040`).
- **Registers:**  `rbx` was `0x7ff632447040` and is now `0x0`. `rip` was `0x7ff632441455` and is now `0x7ff632441457`. The instruction is 2 bytes long (`31 db`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 22, line 50: `or ebx, KEY_BLUE`

*take the blue key*

```text
(gdb) x/i $rip
=> 0x7ff632441457 <main.main_Take>:    or     ebx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x7ff632447170     140695382028656        r8  0x717190           7434640              * rip    0x7ff63244145a     <main.main_Take+3>
* rbx 0x1                1                      r9  0x713618           7419416              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0xf58558f95e0e     269953072193038        cs     0x33               51
  rdx 0x70af90           7384976                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x70af90           7384976                es     0x2b               43
  rbp 0x7ff632447048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de40           7396928                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff632447040
0x5ffe80:    0x00007ff632447040    0x00007ff6324410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/17xb 0x7ff632443000
0x7ff632443000 <__data_start__>:    0x6b    0x65    0x79    0x73    0x20    0x25    0x64    0x20
0x7ff632443008 <__data_start__+8>:    0x20    0x72    0x65    0x64    0x20    0x25    0x64    0x0a
0x7ff632443010 <__data_start__+16>:    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if at least one of both bits is 1. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rbx` was `0x0` and is now `0x1`. `rip` was `0x7ff632441457` and is now `0x7ff63244145a`. The instruction is 3 bytes long (`83 cb 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 22, line 51: `or ebx, KEY_RED`

*take the red key*

```text
(gdb) x/i $rip
=> 0x7ff63244145a <main.main_Take+3>:    or     ebx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x7ff632447170     140695382028656        r8  0x717190           7434640              * rip    0x7ff63244145d     <main.main_Take+6>
* rbx 0x5                5                      r9  0x713618           7419416              * eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xf58558f95e0e     269953072193038        cs     0x33               51
  rdx 0x70af90           7384976                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x70af90           7384976                es     0x2b               43
  rbp 0x7ff632447048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de40           7396928                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff632447040
0x5ffe80:    0x00007ff632447040    0x00007ff6324410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/17xb 0x7ff632443000
0x7ff632443000 <__data_start__>:    0x6b    0x65    0x79    0x73    0x20    0x25    0x64    0x20
0x7ff632443008 <__data_start__+8>:    0x20    0x72    0x65    0x64    0x20    0x25    0x64    0x0a
0x7ff632443010 <__data_start__+16>:    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if at least one of both bits is 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0100 second0000 0000 0000 0000 0000 0000 0000 0101 result = 5`
- **Registers:**  `rbx` was `0x1` and is now `0x5`. `rip` was `0x7ff63244145a` and is now `0x7ff63244145d`. The instruction is 3 bytes long (`83 cb 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 22, line 52: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff63244145d <main.main_Take+6>:    lea    rcx,[rip+0x1b9c]        # 0x7ff632443000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff632447170     140695382028656        r8  0x717190           7434640              * rip    0x7ff632441464     <main.main_Take+13>
  rbx 0x5                5                      r9  0x713618           7419416                eflags 0x206              [ PF IF ]
* rcx 0x7ff632443000     140695382011904        r10 0xf58558f95e0e     269953072193038        cs     0x33               51
  rdx 0x70af90           7384976                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x70af90           7384976                es     0x2b               43
  rbp 0x7ff632447048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de40           7396928                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff632447040
0x5ffe80:    0x00007ff632447040    0x00007ff6324410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/17xb 0x7ff632443000
0x7ff632443000 <__data_start__>:    0x6b    0x65    0x79    0x73    0x20    0x25    0x64    0x20
0x7ff632443008 <__data_start__+8>:    0x20    0x72    0x65    0x64    0x20    0x25    0x64    0x0a
0x7ff632443010 <__data_start__+16>:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff632443000` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff632443000`. `rip` was `0x7ff63244145d` and is now `0x7ff632441464`. The instruction is 7 bytes long (`48 8d 0d 9c 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 22, line 53: `mov edx, ebx`

*load all keys*

```text
(gdb) x/i $rip
=> 0x7ff632441464 <main.main_Take+13>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x7ff632447170     140695382028656        r8  0x717190           7434640              * rip    0x7ff632441466     <main.main_Take+15>
  rbx 0x5                5                      r9  0x713618           7419416                eflags 0x206              [ PF IF ]
  rcx 0x7ff632443000     140695382011904        r10 0xf58558f95e0e     269953072193038        cs     0x33               51
* rdx 0x5                5                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x70af90           7384976                es     0x2b               43
  rbp 0x7ff632447048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de40           7396928                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff632447040
0x5ffe80:    0x00007ff632447040    0x00007ff6324410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/17xb 0x7ff632443000
0x7ff632443000 <__data_start__>:    0x6b    0x65    0x79    0x73    0x20    0x25    0x64    0x20
0x7ff632443008 <__data_start__+8>:    0x20    0x72    0x65    0x64    0x20    0x25    0x64    0x0a
0x7ff632443010 <__data_start__+16>:    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is `5`. Before, `edx` held `0x70af90`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x70af90` and is now `0x5`. `rip` was `0x7ff632441464` and is now `0x7ff632441466`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 22, line 54: `xor r8d, r8d`

*begin with no*

```text
(gdb) x/i $rip
=> 0x7ff632441466 <main.main_Take+15>:    xor    r8d,r8d
(gdb) stepi
(gdb) info registers
  rax 0x7ff632447170     140695382028656      * r8  0x0                0                    * rip    0x7ff632441469     <main.main_Take+18>
  rbx 0x5                5                      r9  0x713618           7419416              * eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff632443000     140695382011904        r10 0xf58558f95e0e     269953072193038        cs     0x33               51
  rdx 0x5                5                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x70af90           7384976                es     0x2b               43
  rbp 0x7ff632447048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de40           7396928                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff632447040
0x5ffe80:    0x00007ff632447040    0x00007ff6324410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/17xb 0x7ff632443000
0x7ff632443000 <__data_start__>:    0x6b    0x65    0x79    0x73    0x20    0x25    0x64    0x20
0x7ff632443008 <__data_start__+8>:    0x20    0x72    0x65    0x64    0x20    0x25    0x64    0x0a
0x7ff632443010 <__data_start__+16>:    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `r8d`. Before, it held 7434640 (in hex `0x717190`).
- **Registers:**  `r8` was `0x717190` and is now `0x0`. `rip` was `0x7ff632441466` and is now `0x7ff632441469`. The instruction is 3 bytes long (`45 31 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 22, line 55: `test ebx, KEY_RED`

*is the red bit set?*

```text
(gdb) x/i $rip
=> 0x7ff632441469 <main.main_Take+18>:    test   ebx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x7ff632447170     140695382028656        r8  0x0                0                    * rip    0x7ff63244146f     <main.main_Take+24>
  rbx 0x5                5                      r9  0x713618           7419416              * eflags 0x202              [ IF ]
  rcx 0x7ff632443000     140695382011904        r10 0xf58558f95e0e     269953072193038        cs     0x33               51
  rdx 0x5                5                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x70af90           7384976                es     0x2b               43
  rbp 0x7ff632447048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de40           7396928                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff632447040
0x5ffe80:    0x00007ff632447040    0x00007ff6324410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/17xb 0x7ff632443000
0x7ff632443000 <__data_start__>:    0x6b    0x65    0x79    0x73    0x20    0x25    0x64    0x20
0x7ff632443008 <__data_start__+8>:    0x20    0x72    0x65    0x64    0x20    0x25    0x64    0x0a
0x7ff632443010 <__data_start__+16>:    0x00
```

- **What:** It works on each pair of bits. It is an `and`, but the result is thrown away and only the flags stay. `0000 0000 0000 0000 0000 0000 0000 0101 first0000 0000 0000 0000 0000 0000 0000 0100 second0000 0000 0000 0000 0000 0000 0000 0100 result = 4`
- **Registers:**  `rip` was `0x7ff632441469` and is now `0x7ff63244146f`. The instruction is 6 bytes long (`f7 c3 04 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 22, line 56: `setnz r8b`

*yes, make it 1*

```text
(gdb) x/i $rip
=> 0x7ff63244146f <main.main_Take+24>:    setne  r8b
(gdb) stepi
(gdb) info registers
  rax 0x7ff632447170     140695382028656      * r8  0x1                1                    * rip    0x7ff632441473     <main.main_Take+28>
  rbx 0x5                5                      r9  0x713618           7419416                eflags 0x202              [ IF ]
  rcx 0x7ff632443000     140695382011904        r10 0xf58558f95e0e     269953072193038        cs     0x33               51
  rdx 0x5                5                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x70af90           7384976                es     0x2b               43
  rbp 0x7ff632447048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de40           7396928                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff632447040
0x5ffe80:    0x00007ff632447040    0x00007ff6324410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/17xb 0x7ff632443000
0x7ff632443000 <__data_start__>:    0x6b    0x65    0x79    0x73    0x20    0x25    0x64    0x20
0x7ff632443008 <__data_start__+8>:    0x20    0x72    0x65    0x64    0x20    0x25    0x64    0x0a
0x7ff632443010 <__data_start__+16>:    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. The answer is yes, so `r8b` becomes 1.
- **Registers:**  `r8` was `0x0` and is now `0x1`. `rip` was `0x7ff63244146f` and is now `0x7ff632441473`. The instruction is 4 bytes long (`41 0f 95 c0`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 22, line 57: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff632441473 <main.main_Take+28>:    call   0x7ff6324425e0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0xe                14                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff632441478     <main.main_Lose>
  rbx 0x5                5                    * r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x70af90           7384976                es     0x2b               43
  rbp 0x7ff632447048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de40           7396928                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000005
0x5ffe70:    0x0000000000000001    0x0000000000713618
0x5ffe80:    0x00007ff632447040    0x00007ff6324410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/17xb 0x7ff632443000
0x7ff632443000 <__data_start__>:    0x6b    0x65    0x79    0x73    0x20    0x25    0x64    0x20
0x7ff632443008 <__data_start__+8>:    0x20    0x72    0x65    0x64    0x20    0x25    0x64    0x0a
0x7ff632443010 <__data_start__+16>:    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 14 (in hex `0xe`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff632447170` and is now `0xe`. `rcx` was `0x7ff632443000` and is now `0x5ffdb0`. `rdx` was `0x5` and is now `0x10000`. `r8` was `0x1` and is now `0x7ffffffffffffffc`. `r9` was `0x713618` and is now `0x2042`. `r10` was `0xf58558f95e0e` and is now `0x5ffa7f`. `r11` was `0x5ffe88` and is now `0x5ffcb0`. `rip` was `0x7ff632441473` and is now `0x7ff632441478`. The instruction is 5 bytes long (`e8 68 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 12 of 22, line 59: `and ebx, ~KEY_RED`

*lose the red key*

```text
(gdb) x/i $rip
=> 0x7ff632441478 <main.main_Lose>:    and    ebx,0xfffffffb
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff63244147b     <main.main_Lose+3>
* rbx 0x1                1                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x70af90           7384976                es     0x2b               43
  rbp 0x7ff632447048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de40           7396928                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000005
0x5ffe70:    0x0000000000000001    0x0000000000713618
0x5ffe80:    0x00007ff632447040    0x00007ff6324410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/17xb 0x7ff632443000
0x7ff632443000 <__data_start__>:    0x6b    0x65    0x79    0x73    0x20    0x25    0x64    0x20
0x7ff632443008 <__data_start__+8>:    0x20    0x72    0x65    0x64    0x20    0x25    0x64    0x0a
0x7ff632443010 <__data_start__+16>:    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0101 first1111 1111 1111 1111 1111 1111 1111 1011 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rbx` was `0x5` and is now `0x1`. `rip` was `0x7ff632441478` and is now `0x7ff63244147b`. The instruction is 3 bytes long (`83 e3 fb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 22, line 60: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff63244147b <main.main_Lose+3>:    lea    rcx,[rip+0x1b7e]        # 0x7ff632443000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff632441482     <main.main_Lose+10>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff632443000     140695382011904        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x70af90           7384976                es     0x2b               43
  rbp 0x7ff632447048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de40           7396928                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000005
0x5ffe70:    0x0000000000000001    0x0000000000713618
0x5ffe80:    0x00007ff632447040    0x00007ff6324410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/17xb 0x7ff632443000
0x7ff632443000 <__data_start__>:    0x6b    0x65    0x79    0x73    0x20    0x25    0x64    0x20
0x7ff632443008 <__data_start__+8>:    0x20    0x72    0x65    0x64    0x20    0x25    0x64    0x0a
0x7ff632443010 <__data_start__+16>:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff632443000` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff632443000`. `rip` was `0x7ff63244147b` and is now `0x7ff632441482`. The instruction is 7 bytes long (`48 8d 0d 7e 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 22, line 61: `mov edx, ebx`

*load all keys*

```text
(gdb) x/i $rip
=> 0x7ff632441482 <main.main_Lose+10>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff632441484     <main.main_Lose+12>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff632443000     140695382011904        r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x1                1                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x70af90           7384976                es     0x2b               43
  rbp 0x7ff632447048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de40           7396928                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000005
0x5ffe70:    0x0000000000000001    0x0000000000713618
0x5ffe80:    0x00007ff632447040    0x00007ff6324410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/17xb 0x7ff632443000
0x7ff632443000 <__data_start__>:    0x6b    0x65    0x79    0x73    0x20    0x25    0x64    0x20
0x7ff632443008 <__data_start__+8>:    0x20    0x72    0x65    0x64    0x20    0x25    0x64    0x0a
0x7ff632443010 <__data_start__+16>:    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is `1`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x1`. `rip` was `0x7ff632441482` and is now `0x7ff632441484`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 22, line 62: `xor r8d, r8d`

*begin with no*

```text
(gdb) x/i $rip
=> 0x7ff632441484 <main.main_Lose+12>:    xor    r8d,r8d
(gdb) stepi
(gdb) info registers
  rax 0xe                14                   * r8  0x0                0                    * rip    0x7ff632441487     <main.main_Lose+15>
  rbx 0x1                1                      r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff632443000     140695382011904        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x70af90           7384976                es     0x2b               43
  rbp 0x7ff632447048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de40           7396928                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000005
0x5ffe70:    0x0000000000000001    0x0000000000713618
0x5ffe80:    0x00007ff632447040    0x00007ff6324410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/17xb 0x7ff632443000
0x7ff632443000 <__data_start__>:    0x6b    0x65    0x79    0x73    0x20    0x25    0x64    0x20
0x7ff632443008 <__data_start__+8>:    0x20    0x72    0x65    0x64    0x20    0x25    0x64    0x0a
0x7ff632443010 <__data_start__+16>:    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `r8d`. Before, it held `0xfffffffc` (with a sign that is -4).
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x0`. `rip` was `0x7ff632441484` and is now `0x7ff632441487`. The instruction is 3 bytes long (`45 31 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 22, line 63: `test ebx, KEY_RED`

*is the red bit set?*

```text
(gdb) x/i $rip
=> 0x7ff632441487 <main.main_Lose+15>:    test   ebx,0x4
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r8  0x0                0                    * rip    0x7ff63244148d     <main.main_Lose+21>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff632443000     140695382011904        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x70af90           7384976                es     0x2b               43
  rbp 0x7ff632447048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de40           7396928                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000005
0x5ffe70:    0x0000000000000001    0x0000000000713618
0x5ffe80:    0x00007ff632447040    0x00007ff6324410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/17xb 0x7ff632443000
0x7ff632443000 <__data_start__>:    0x6b    0x65    0x79    0x73    0x20    0x25    0x64    0x20
0x7ff632443008 <__data_start__+8>:    0x20    0x72    0x65    0x64    0x20    0x25    0x64    0x0a
0x7ff632443010 <__data_start__+16>:    0x00
```

- **What:** It works on each pair of bits. It is an `and`, but the result is thrown away and only the flags stay. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0100 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x7ff632441487` and is now `0x7ff63244148d`. The instruction is 6 bytes long (`f7 c3 04 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 22, line 64: `setnz r8b`

*yes, make it 1*

```text
(gdb) x/i $rip
=> 0x7ff63244148d <main.main_Lose+21>:    setne  r8b
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r8  0x0                0                    * rip    0x7ff632441491     <main.main_Lose+25>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff632443000     140695382011904        r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x1                1                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x70af90           7384976                es     0x2b               43
  rbp 0x7ff632447048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de40           7396928                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000005
0x5ffe70:    0x0000000000000001    0x0000000000713618
0x5ffe80:    0x00007ff632447040    0x00007ff6324410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/17xb 0x7ff632443000
0x7ff632443000 <__data_start__>:    0x6b    0x65    0x79    0x73    0x20    0x25    0x64    0x20
0x7ff632443008 <__data_start__+8>:    0x20    0x72    0x65    0x64    0x20    0x25    0x64    0x0a
0x7ff632443010 <__data_start__+16>:    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. The answer is no, so `r8b` becomes 0.
- **Registers:**  `rip` was `0x7ff63244148d` and is now `0x7ff632441491`. The instruction is 4 bytes long (`41 0f 95 c0`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 22, line 65: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff632441491 <main.main_Lose+25>:    call   0x7ff6324425e0 <printf>
(gdb) nexti
(gdb) info registers
  rax 0xe                14                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff632441496     <main.main_Pop_Regi…
  rbx 0x1                1                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x70af90           7384976                es     0x2b               43
  rbp 0x7ff632447048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de40           7396928                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000001
0x5ffe70:    0x0000000000000000    0x0000000000002042
0x5ffe80:    0x00007ff632447040    0x00007ff6324410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/17xb 0x7ff632443000
0x7ff632443000 <__data_start__>:    0x6b    0x65    0x79    0x73    0x20    0x25    0x64    0x20
0x7ff632443008 <__data_start__+8>:    0x20    0x72    0x65    0x64    0x20    0x25    0x64    0x0a
0x7ff632443010 <__data_start__+16>:    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 14 (in hex `0xe`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff632443000` and is now `0x5ffdb0`. `rdx` was `0x1` and is now `0x10000`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `rip` was `0x7ff632441491` and is now `0x7ff632441496`. The instruction is 5 bytes long (`e8 4a 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 19 of 22, line 67: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff632441496 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff632441498     <main.main_Pop_Regi…
  rbx 0x1                1                      r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x70af90           7384976                es     0x2b               43
  rbp 0x7ff632447048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x70de40           7396928                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000001
0x5ffe70:    0x0000000000000000    0x0000000000002042
0x5ffe80:    0x00007ff632447040    0x00007ff6324410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/17xb 0x7ff632443000
0x7ff632443000 <__data_start__>:    0x6b    0x65    0x79    0x73    0x20    0x25    0x64    0x20
0x7ff632443008 <__data_start__+8>:    0x20    0x72    0x65    0x64    0x20    0x25    0x64    0x0a
0x7ff632443010 <__data_start__+16>:    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 14 (in hex `0xe`).
- **Registers:**  `rax` was `0xe` and is now `0x0`. `rip` was `0x7ff632441496` and is now `0x7ff632441498`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 22, line 68: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff632441498 <main.main_Pop_Registers+2>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff63244149c     <main.main_Pop_Regi…
  rbx 0x1                1                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x70af90           7384976                es     0x2b               43
  rbp 0x7ff632447048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x70de40           7396928                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff632447040    0x00007ff6324410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6324414a0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/17xb 0x7ff632443000
0x7ff632443000 <__data_start__>:    0x6b    0x65    0x79    0x73    0x20    0x25    0x64    0x20
0x7ff632443008 <__data_start__+8>:    0x20    0x72    0x65    0x64    0x20    0x25    0x64    0x0a
0x7ff632443010 <__data_start__+16>:    0x00
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 + 32 = 6291072 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe80`. `rip` was `0x7ff632441498` and is now `0x7ff63244149c`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 21 of 22, line 69: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff63244149c <main.main_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff63244149d     <main.main_Pop_Regi…
* rbx 0x7ff632447040     140695382028352        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x70af90           7384976                es     0x2b               43
  rbp 0x7ff632447048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x70de40           7396928                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff6324410c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6324414a0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/17xb 0x7ff632443000
0x7ff632443000 <__data_start__>:    0x6b    0x65    0x79    0x73    0x20    0x25    0x64    0x20
0x7ff632443008 <__data_start__+8>:    0x20    0x72    0x65    0x64    0x20    0x25    0x64    0x0a
0x7ff632443010 <__data_start__+16>:    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff632447040`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0x1` and is now `0x7ff632447040`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff63244149c` and is now `0x7ff63244149d`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `40 70 44 32 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 22 of 22, line 70: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff63244149d <main.main_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6324410c9     <__tmainCRTStartup+…
  rbx 0x7ff632447040     140695382028352        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x70af90           7384976                es     0x2b               43
  rbp 0x7ff632447048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x70de40           7396928                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6324414a0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/17xb 0x7ff632443000
0x7ff632443000 <__data_start__>:    0x6b    0x65    0x79    0x73    0x20    0x25    0x64    0x20
0x7ff632443008 <__data_start__+8>:    0x20    0x72    0x65    0x64    0x20    0x25    0x64    0x0a
0x7ff632443010 <__data_start__+16>:    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6324410c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff63244149d` and is now `0x7ff6324410c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 44 32 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `color.asm`: the source code

```nasm
;
; FILE: color.asm
;
; DESCRIPTION:
; Puts a color together and takes it apart again.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

RED                           equ 0x3D                          ; how much red
GREEN                         equ 0xFF                          ; how much green
BLUE                          equ 0x8B                          ; how much blue

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Color:
  db        "color %06X", 10, 0                                 ; line for the whole color
Text_Green:
  db        "green %02X", 10, 0                                 ; line for one part
Text_Dark:
  db        "dark  %06X", 10, 0                                 ; line for the darker color

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Packs three bytes into one number.
;
; @details Shifts move the parts, or joins them, and and takes one out.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
.main_Pack:
  mov       ebx, RED                                            ; load red
  shl       ebx, 8                                              ; make room for green
  or        ebx, GREEN                                          ; put green in
  shl       ebx, 8                                              ; make room for blue
  or        ebx, BLUE                                           ; put blue in
  lea       rcx, [Text_Color]                                   ; load address of the line
  mov       edx, ebx                                            ; load the color
  call      printf                                              ; show it
.main_Unpack:
  lea       rcx, [Text_Green]                                   ; load address of the line
  mov       edx, ebx                                            ; copy the color
  shr       edx, 8                                              ; move green to the right
  and       edx, 0xFF                                           ; keep only green
  call      printf                                              ; show it
.main_Dark:
  lea       rcx, [Text_Dark]                                    ; load address of the line
  mov       edx, ebx                                            ; copy the color
  shr       edx, 1                                              ; halve everything
  and       edx, 0x7F7F7F                                       ; remove bits from the neighbor
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                 | **What it does**                                             |
| -------- | ------------------------ | ------------------------------------------------------------ |
| 12       | `default rel`            | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`          | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`            | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 18       | `RED equ 0x3D`           | It gives a number a name: `RED` means `0x3D` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 19       | `GREEN equ 0xFF`         | It gives a number a name: `GREEN` means `0xFF` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 20       | `BLUE equ 0x8B`          | It gives a number a name: `BLUE` means `0x8B` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 26       | `section .data`          | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 27       | `Text_Color:`            | A name for the memory that follows. In the code, `Text_Color` is the address of its first byte, and `[Text_Color]` is what lies there. |
| 28       | `db "color %06X", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 29       | `Text_Green:`            | A name for the memory that follows. In the code, `Text_Green` is the address of its first byte, and `[Text_Green]` is what lies there. |
| 30       | `db "green %02X", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 31       | `Text_Dark:`             | A name for the memory that follows. In the code, `Text_Dark` is the address of its first byte, and `[Text_Dark]` is what lies there. |
| 32       | `db "dark %06X", 10, 0`  | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 38       | `section .text`          | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 48       | `main:`                  | The function `main` begins here. What it does: Packs three bytes into one number. |
| 49       | `.main_Push_Registers:`  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 50       | `push rbx`               | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 51       | `sub rsp, 32`            | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 52       | `.main_Pack:`            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pack`. |
| 53       | `mov ebx, RED`           | It puts the number `RED` (that is 0x3D) into `ebx`. The old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 54       | `shl ebx, 8`             | It moves all bits of `ebx` 8 places to the left. Zeros come in at the right. That is the same as multiplying by 256. Writing to `ebx` sets the upper half of `rbx` to 0. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 55       | `or ebx, GREEN`          | It sets every bit of `ebx` to 1 where the number `GREEN` (that is 0xFF) has a 1, and leaves the others alone. Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 56       | `shl ebx, 8`             | It moves all bits of `ebx` 8 places to the left. Zeros come in at the right. That is the same as multiplying by 256. Writing to `ebx` sets the upper half of `rbx` to 0. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 57       | `or ebx, BLUE`           | It sets every bit of `ebx` to 1 where the number `BLUE` (that is 0x8B) has a 1, and leaves the others alone. Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 58       | `lea rcx, [Text_Color]`  | It works out the address of `Text_Color` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 59       | `mov edx, ebx`           | It copies the number in `ebx` into `edx`. `ebx` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 60       | `call printf`            | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 61       | `.main_Unpack:`          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Unpack`. |
| 62       | `lea rcx, [Text_Green]`  | It works out the address of `Text_Green` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 63       | `mov edx, ebx`           | It copies the number in `ebx` into `edx`. `ebx` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 64       | `shr edx, 8`             | It moves all bits of `edx` 8 places to the right. Zeros come in at the left. That is the same as dividing by 256, and the rest is lost. Writing to `edx` sets the upper half of `rdx` to 0. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 65       | `and edx, 0xFF`          | It keeps the bits of `edx` where the number `0xFF` (255) also has a 1, and sets all others to 0. Writing to `edx` sets the upper half of `rdx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 66       | `call printf`            | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 67       | `.main_Dark:`            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Dark`. |
| 68       | `lea rcx, [Text_Dark]`   | It works out the address of `Text_Dark` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 69       | `mov edx, ebx`           | It copies the number in `ebx` into `edx`. `ebx` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 70       | `shr edx, 1`             | It moves all bits of `edx` 1 place to the right. Zeros come in at the left. That is the same as dividing by 2, and the rest is lost. Writing to `edx` sets the upper half of `rdx` to 0. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 71       | `and edx, 0x7F7F7F`      | It keeps the bits of `edx` where the number `0x7F7F7F` (8355711) also has a 1, and sets all others to 0. Writing to `edx` sets the upper half of `rdx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 72       | `call printf`            | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 73       | `.main_Pop_Registers:`   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 74       | `xor eax, eax`           | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 75       | `add rsp, 32`            | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 76       | `pop rbx`                | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 77       | `ret`                    | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `color` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK028
PS> nasm -f win64 color.asm
PS> gcc color.obj -o color.exe
PS> gdb -q .\color.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff7a1411450 in main ()
(gdb) x/i $rip
=> 0x7ff7a1411450 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 28 color
```

The other steps follow in [Week 29a](../WEEK029/WEEK029a.md).

---

## More Programs

The extra book [21-bits.pdf](../textbook/steps/21-bits.pdf) shows the steps of the other programs of this chapter, too: `broken` (3), `fixed` (3), `gaps` (4), `order` (4), `pack` (15), `passable` (6), `switches` (6), `trace` (8).

[Back to Week 28](WEEK028.md)
