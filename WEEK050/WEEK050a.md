# Week 50a: Every Line and Every Step in GDB

This is the second notebook of [Week 50](WEEK050.md), *Pages: Virtual Memory and VirtualAlloc*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `parts.asm`: the source code

```nasm
;
; FILE: parts.asm
;
; DESCRIPTION:
; Cuts an address into its five parts.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Address:
  dq        0x7FF612345678                                      ; address to cut
Text:
  db        "table %d: entry %3d", 10, 0                        ; line for one table
Text_Rest:
  db        "place in the page: %d", 10, 0                      ; last line

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Does what the processor does for every access.
;
; @details Four times 9 bits choose an entry. The last 12 bits stay.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rbx, [Address]                                      ; load the address
  shl       rbx, 16                                             ; throw the highest 16 bits away
  mov       r12d, 4                                             ; begin with table 4
.main_Next:
  mov       r8, rbx                                             ; copy the address
  shr       r8, 55                                              ; keep the highest 9 bits
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, r12d                                           ; load the number of the table
  call      printf                                              ; show it
  shl       rbx, 9                                              ; the next 9 bits come to the top
  dec       r12d                                                ; go to the next table
  jnz       .main_Next                                          ; repeat for all four
.main_Rest:
  lea       rcx, [Text_Rest]                                    ; load address of the line
  mov       rdx, rbx                                            ; copy what is left
  shr       rdx, 52                                             ; keep the last 12 bits
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                            | **What it does**                                             |
| -------- | ----------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                       | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`                     | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`                       | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 22       | `section .data`                     | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 23       | `Address:`                          | A name for the memory that follows. In the code, `Address` is the address of its first byte, and `[Address]` is what lies there. |
| 24       | `dq 0x7FF612345678`                 | It writes a number into memory. `dq` means 8 bytes for each number. |
| 25       | `Text:`                             | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 26       | `db "table %d: entry %3d", 10, 0`   | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 27       | `Text_Rest:`                        | A name for the memory that follows. In the code, `Text_Rest` is the address of its first byte, and `[Text_Rest]` is what lies there. |
| 28       | `db "place in the page: %d", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 34       | `section .text`                     | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 44       | `main:`                             | The function `main` begins here. What it does: Does what the processor does for every access. |
| 45       | `.main_Push_Registers:`             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 46       | `push rbx`                          | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 47       | `push r12`                          | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 48       | `sub rsp, 40`                       | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 49       | `mov rbx, [Address]`                | It goes to the memory at the place that is called `Address`, reads 8 bytes and copies them into `rbx`. The memory keeps its number. The old number in `rbx` is gone. No flag changes. |
| 50       | `shl rbx, 16`                       | It moves all bits of `rbx` 16 places to the left. Zeros come in at the right. That is the same as multiplying by 65536. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 51       | `mov r12d, 4`                       | It puts the number 4 into `r12d`. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 52       | `.main_Next:`                       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 53       | `mov r8, rbx`                       | It copies the number in `rbx` into `r8`. `rbx` keeps its number, the old number in `r8` is gone. No flag changes. |
| 54       | `shr r8, 55`                        | It moves all bits of `r8` 55 places to the right. Zeros come in at the left. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 55       | `lea rcx, [Text]`                   | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 56       | `mov edx, r12d`                     | It copies the number in `r12d` into `edx`. `r12d` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 57       | `call printf`                       | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 58       | `shl rbx, 9`                        | It moves all bits of `rbx` 9 places to the left. Zeros come in at the right. That is the same as multiplying by 512. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 59       | `dec r12d`                          | It subtracts 1 from `r12d` (4 bytes). Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 60       | `jnz .main_Next`                    | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 61       | `.main_Rest:`                       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Rest`. |
| 62       | `lea rcx, [Text_Rest]`              | It works out the address of `Text_Rest` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 63       | `mov rdx, rbx`                      | It copies the number in `rbx` into `rdx`. `rbx` keeps its number, the old number in `rdx` is gone. No flag changes. |
| 64       | `shr rdx, 52`                       | It moves all bits of `rdx` 52 places to the right. Zeros come in at the left. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 65       | `call printf`                       | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 66       | `.main_Pop_Registers:`              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 67       | `xor eax, eax`                      | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 68       | `add rsp, 40`                       | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 69       | `pop r12`                           | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 70       | `pop rbx`                           | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 71       | `ret`                               | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `parts` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK050
PS> nasm -f win64 parts.asm
PS> gcc parts.obj -o parts.exe
PS> gdb -q .\parts.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff746321450 in main ()
(gdb) x/i $rip
=> 0x7ff746321450 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 50 parts
```

#### Step 1 of 47, line 46: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff746321450 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff746327170     140700011360624        r8  0x7c71f0           8155632              * rip    0x7ff746321451     <main+1>
  rbx 0x7ff746327040     140700011360320        r9  0x7c3718           8140568                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xee3bb26b05ab     261940163839403        cs     0x33               51
  rdx 0x7bdef0           8118000                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff746327048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff746327040    0x00007ff7463210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7463214b0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/52xb 0x7ff746323000
0x7ff746323000 <__data_start__>:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x7ff746323008 <Text>:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x7ff746323010 <Text+8>:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x7ff746323018 <Text+16>:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x7ff746323020 <Text_Rest+3>:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x7ff746323028 <Text_Rest+11>:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x7ff746323030 <Text_Rest+19>:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff746327040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff746321450` and is now `0x7ff746321451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `40 70 32 46 f7 7f 00 00`. As a number that is `0x7ff746327040`.

#### Step 2 of 47, line 47: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff746321451 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff746327170     140700011360624        r8  0x7c71f0           8155632              * rip    0x7ff746321453     <main+3>
  rbx 0x7ff746327040     140700011360320        r9  0x7c3718           8140568                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xee3bb26b05ab     261940163839403        cs     0x33               51
  rdx 0x7bdef0           8118000                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff746327048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff746327040
0x5ffe88:    0x00007ff7463210c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7463214b0    0x00000000005ffedc
(gdb) x/52xb 0x7ff746323000
0x7ff746323000 <__data_start__>:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x7ff746323008 <Text>:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x7ff746323010 <Text+8>:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x7ff746323018 <Text+16>:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x7ff746323020 <Text_Rest+3>:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x7ff746323028 <Text_Rest+11>:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x7ff746323030 <Text_Rest+19>:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe80` becomes `0x5ffe78`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe78`. `rip` was `0x7ff746321451` and is now `0x7ff746321453`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe78`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 3 of 47, line 48: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff746321453 <main+3>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff746327170     140700011360624        r8  0x7c71f0           8155632              * rip    0x7ff746321457     <main+7>
  rbx 0x7ff746327040     140700011360320        r9  0x7c3718           8140568                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xee3bb26b05ab     261940163839403        cs     0x33               51
  rdx 0x7bdef0           8118000                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff746327048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff746327040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff746327040    0x00007ff7463210c9
(gdb) x/52xb 0x7ff746323000
0x7ff746323000 <__data_start__>:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x7ff746323008 <Text>:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x7ff746323010 <Text+8>:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x7ff746323018 <Text+16>:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x7ff746323020 <Text_Rest+3>:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x7ff746323028 <Text_Rest+11>:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x7ff746323030 <Text_Rest+19>:    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291064 (in hex `0x5ffe78`). The processor calculates 6291064 − 40 = 6291024 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe50`. `rip` was `0x7ff746321453` and is now `0x7ff746321457`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 47, line 49: `mov rbx, [Address]`

*load the address*

```text
(gdb) x/i $rip
=> 0x7ff746321457 <main+7>:    mov    rbx,QWORD PTR [rip+0x1ba2]        # 0x7ff746323000 <__data_start__>
(gdb) x/8xb 0x7ff746323000
0x7ff746323000 <__data_start__>:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff746327170     140700011360624        r8  0x7c71f0           8155632              * rip    0x7ff74632145e     <main+14>
* rbx 0x7ff612345678     140694844102264        r9  0x7c3718           8140568                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xee3bb26b05ab     261940163839403        cs     0x33               51
  rdx 0x7bdef0           8118000                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff746327048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff746327040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff746327040    0x00007ff7463210c9
(gdb) x/8xb 0x7ff746323000
0x7ff746323000 <__data_start__>:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
(gdb) x/52xb 0x7ff746323000
0x7ff746323000 <__data_start__>:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x7ff746323008 <Text>:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x7ff746323010 <Text+8>:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x7ff746323018 <Text+16>:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x7ff746323020 <Text_Rest+3>:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x7ff746323028 <Text_Rest+11>:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x7ff746323030 <Text_Rest+19>:    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff746323000`. That is the place that we call `Address`. It copies 8 bytes from the memory at `[Address]` into `rbx`. The number is `0x7ff612345678`. Before, `rbx` held `0x7ff746327040`. That old number is gone now. The memory at `[Address]` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x7ff746327040` and is now `0x7ff612345678`. `rip` was `0x7ff746321457` and is now `0x7ff74632145e`. The instruction is 7 bytes long (`48 8b 1d a2 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff746323000` (`Address`): `78 56 34 12 f6 7f 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x7ff612345678`.

#### Step 5 of 47, line 50: `shl rbx, 16`

*throw the highest 16 bits away*

```text
(gdb) x/i $rip
=> 0x7ff74632145e <main+14>:    shl    rbx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x7ff746327170     140700011360624        r8  0x7c71f0           8155632              * rip    0x7ff746321462     <main+18>
* rbx 0x7ff6123456780000 9220577303085973504    r9  0x7c3718           8140568                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xee3bb26b05ab     261940163839403        cs     0x33               51
  rdx 0x7bdef0           8118000                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff746327048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff746327040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff746327040    0x00007ff7463210c9
(gdb) x/52xb 0x7ff746323000
0x7ff746323000 <__data_start__>:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x7ff746323008 <Text>:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x7ff746323010 <Text+8>:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x7ff746323018 <Text+16>:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x7ff746323020 <Text_Rest+3>:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x7ff746323028 <Text_Rest+11>:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x7ff746323030 <Text_Rest+19>:    0x25    0x64    0x0a    0x00
```

- **What:** It moves all bits of `rbx` 16 places to the left. Zeros come in at the right side. Every place to the left doubles the number. `0000 0000 0000 0000 0111 1111 1111 0110 0001 0010 0011 0100 0101 0110 0111 1000 before = 0x7ff6123456780111 1111 1111 0110 0001 0010 0011 0100 0101 0110 0111 1000 0000 0000 0000 0000 after = 0x7ff6123456780000`
- **Registers:**  `rbx` was `0x7ff612345678` and is now `0x7ff6123456780000`. `rip` was `0x7ff74632145e` and is now `0x7ff746321462`. The instruction is 4 bytes long (`48 c1 e3 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 47, line 51: `mov r12d, 4`

*begin with table 4*

```text
(gdb) x/i $rip
=> 0x7ff746321462 <main+18>:    mov    r12d,0x4
(gdb) stepi
(gdb) info registers
  rax 0x7ff746327170     140700011360624        r8  0x7c71f0           8155632              * rip    0x7ff746321468     <main.main_Next>
  rbx 0x7ff6123456780000 9220577303085973504    r9  0x7c3718           8140568                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xee3bb26b05ab     261940163839403        cs     0x33               51
  rdx 0x7bdef0           8118000                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                    * r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff746327048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff746327040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff746327040    0x00007ff7463210c9
(gdb) x/52xb 0x7ff746323000
0x7ff746323000 <__data_start__>:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x7ff746323008 <Text>:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x7ff746323010 <Text+8>:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x7ff746323018 <Text+16>:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x7ff746323020 <Text_Rest+3>:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x7ff746323028 <Text_Rest+11>:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x7ff746323030 <Text_Rest+19>:    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `4` into `r12d`. That fills 4 bytes. Before, `r12d` held `1`. That old number is gone now. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x1` and is now `0x4`. `rip` was `0x7ff746321462` and is now `0x7ff746321468`. The instruction is 6 bytes long (`41 bc 04 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 47, line 53: `mov r8, rbx`

*copy the address*

```text
(gdb) x/i $rip
=> 0x7ff746321468 <main.main_Next>:    mov    r8,rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff746327170     140700011360624      * r8  0x7ff6123456780000 9220577303085973504  * rip    0x7ff74632146b     <main.main_Next+3>
  rbx 0x7ff6123456780000 9220577303085973504    r9  0x7c3718           8140568                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xee3bb26b05ab     261940163839403        cs     0x33               51
  rdx 0x7bdef0           8118000                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff746327048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff746327040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff746327040    0x00007ff7463210c9
(gdb) x/52xb 0x7ff746323000
0x7ff746323000 <__data_start__>:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x7ff746323008 <Text>:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x7ff746323010 <Text+8>:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x7ff746323018 <Text+16>:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x7ff746323020 <Text_Rest+3>:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x7ff746323028 <Text_Rest+11>:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x7ff746323030 <Text_Rest+19>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `r8`. The number is `0x7ff6123456780000`. Before, `r8` held `0x7c71f0`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `r8` was `0x7c71f0` and is now `0x7ff6123456780000`. `rip` was `0x7ff746321468` and is now `0x7ff74632146b`. The instruction is 3 bytes long (`49 89 d8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 47, line 54: `shr r8, 55`

*keep the highest 9 bits*

```text
(gdb) x/i $rip
=> 0x7ff74632146b <main.main_Next+3>:    shr    r8,0x37
(gdb) stepi
(gdb) info registers
  rax 0x7ff746327170     140700011360624      * r8  0xff               255                  * rip    0x7ff74632146f     <main.main_Next+7>
  rbx 0x7ff6123456780000 9220577303085973504    r9  0x7c3718           8140568              * eflags 0x207              [ CF PF IF ]
  rcx 0x1                1                      r10 0xee3bb26b05ab     261940163839403        cs     0x33               51
  rdx 0x7bdef0           8118000                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff746327048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff746327040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff746327040    0x00007ff7463210c9
(gdb) x/52xb 0x7ff746323000
0x7ff746323000 <__data_start__>:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x7ff746323008 <Text>:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x7ff746323010 <Text+8>:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x7ff746323018 <Text+16>:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x7ff746323020 <Text_Rest+3>:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x7ff746323028 <Text_Rest+11>:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x7ff746323030 <Text_Rest+19>:    0x25    0x64    0x0a    0x00
```

- **What:** It moves all bits of `r8` 55 places to the right. Zeros come in at the left side. Every place to the right halves the number. `0111 1111 1111 0110 0001 0010 0011 0100 0101 0110 0111 1000 0000 0000 0000 0000 before = 0x7ff61234567800000000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 1111 1111 after = 255`
- **Registers:**  `r8` was `0x7ff6123456780000` and is now `0xff`. `rip` was `0x7ff74632146b` and is now `0x7ff74632146f`. The instruction is 4 bytes long (`49 c1 e8 37`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 1, because the last bit that fell out was 1. It was 0 before. Now: **`CF=1`** `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 47, line 55: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff74632146f <main.main_Next+7>:    lea    rcx,[rip+0x1b92]        # 0x7ff746323008 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x7ff746327170     140700011360624        r8  0xff               255                  * rip    0x7ff746321476     <main.main_Next+14>
  rbx 0x7ff6123456780000 9220577303085973504    r9  0x7c3718           8140568                eflags 0x207              [ CF PF IF ]
* rcx 0x7ff746323008     140700011343880        r10 0xee3bb26b05ab     261940163839403        cs     0x33               51
  rdx 0x7bdef0           8118000                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff746327048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff746327040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff746327040    0x00007ff7463210c9
(gdb) x/52xb 0x7ff746323000
0x7ff746323000 <__data_start__>:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x7ff746323008 <Text>:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x7ff746323010 <Text+8>:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x7ff746323018 <Text+16>:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x7ff746323020 <Text_Rest+3>:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x7ff746323028 <Text_Rest+11>:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x7ff746323030 <Text_Rest+19>:    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff746323008` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff746323008`. `rip` was `0x7ff74632146f` and is now `0x7ff746321476`. The instruction is 7 bytes long (`48 8d 0d 92 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 47, line 56: `mov edx, r12d`

*load the number of the table*

```text
(gdb) x/i $rip
=> 0x7ff746321476 <main.main_Next+14>:    mov    edx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x7ff746327170     140700011360624        r8  0xff               255                  * rip    0x7ff746321479     <main.main_Next+17>
  rbx 0x7ff6123456780000 9220577303085973504    r9  0x7c3718           8140568                eflags 0x207              [ CF PF IF ]
  rcx 0x7ff746323008     140700011343880        r10 0xee3bb26b05ab     261940163839403        cs     0x33               51
* rdx 0x4                4                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff746327048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff746327040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff746327040    0x00007ff7463210c9
(gdb) x/52xb 0x7ff746323000
0x7ff746323000 <__data_start__>:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x7ff746323008 <Text>:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x7ff746323010 <Text+8>:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x7ff746323018 <Text+16>:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x7ff746323020 <Text_Rest+3>:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x7ff746323028 <Text_Rest+11>:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x7ff746323030 <Text_Rest+19>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `edx`. The number is `4`. Before, `edx` held `0x7bdef0`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x7bdef0` and is now `0x4`. `rip` was `0x7ff746321476` and is now `0x7ff746321479`. The instruction is 3 bytes long (`44 89 e2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 47, line 57: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff746321479 <main.main_Next+17>:    call   0x7ff746322600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x13               19                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff74632147e     <main.main_Next+22>
  rbx 0x7ff6123456780000 9220577303085973504  * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6d           6290029                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff746327048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff746327040    0x0000000000000004
0x5ffe60:    0x00000000000000ff    0x00000000007c3718
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff746327040    0x00007ff7463210c9
(gdb) x/52xb 0x7ff746323000
0x7ff746323000 <__data_start__>:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x7ff746323008 <Text>:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x7ff746323010 <Text+8>:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x7ff746323018 <Text+16>:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x7ff746323020 <Text_Rest+3>:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x7ff746323028 <Text_Rest+11>:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x7ff746323030 <Text_Rest+19>:    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 19 (in hex `0x13`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff746327170` and is now `0x13`. `rcx` was `0x7ff746323008` and is now `0x5ffda0`. `rdx` was `0x4` and is now `0x10000`. `r8` was `0xff` and is now `0x7ffffffffffffffc`. `r9` was `0x7c3718` and is now `0x2042`. `r10` was `0xee3bb26b05ab` and is now `0x5ffa6d`. `r11` was `0x5ffe88` and is now `0x5ffca0`. `rip` was `0x7ff746321479` and is now `0x7ff74632147e`. The instruction is 5 bytes long (`e8 82 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 12 of 47, line 58: `shl rbx, 9`

*the next 9 bits come to the top*

```text
(gdb) x/i $rip
=> 0x7ff74632147e <main.main_Next+22>:    shl    rbx,0x9
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff746321482     <main.main_Next+26>
* rbx 0xec2468acf0000000 -1430903689626779648   r9  0x2042             8258                 * eflags 0xa87              [ CF PF SF IF OF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff746327048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff746327040    0x0000000000000004
0x5ffe60:    0x00000000000000ff    0x00000000007c3718
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff746327040    0x00007ff7463210c9
(gdb) x/52xb 0x7ff746323000
0x7ff746323000 <__data_start__>:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x7ff746323008 <Text>:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x7ff746323010 <Text+8>:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x7ff746323018 <Text+16>:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x7ff746323020 <Text_Rest+3>:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x7ff746323028 <Text_Rest+11>:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x7ff746323030 <Text_Rest+19>:    0x25    0x64    0x0a    0x00
```

- **What:** It moves all bits of `rbx` 9 places to the left. Zeros come in at the right side. Every place to the left doubles the number. `0111 1111 1111 0110 0001 0010 0011 0100 0101 0110 0111 1000 0000 0000 0000 0000 before = 0x7ff61234567800001110 1100 0010 0100 0110 1000 1010 1100 1111 0000 0000 0000 0000 0000 0000 0000 after = 0xec2468acf0000000`
- **Registers:**  `rbx` was `0x7ff6123456780000` and is now `0xec2468acf0000000`. `rip` was `0x7ff74632147e` and is now `0x7ff746321482`. The instruction is 4 bytes long (`48 c1 e3 09`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because the last bit that fell out was 1. It was 0 before. Now: **`CF=1`** `PF=1` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` **`OF=1`**
- **Memory:** This step does not touch the memory.

#### Step 13 of 47, line 59: `dec r12d`

*go to the next table*

```text
(gdb) x/i $rip
=> 0x7ff746321482 <main.main_Next+26>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff746321485     <main.main_Next+29>
  rbx 0xec2468acf0000000 -1430903689626779648   r9  0x2042             8258                 * eflags 0x207              [ CF PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff746327048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff746327040    0x0000000000000004
0x5ffe60:    0x00000000000000ff    0x00000000007c3718
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff746327040    0x00007ff7463210c9
(gdb) x/52xb 0x7ff746323000
0x7ff746323000 <__data_start__>:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x7ff746323008 <Text>:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x7ff746323010 <Text+8>:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x7ff746323018 <Text+16>:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x7ff746323020 <Text_Rest+3>:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x7ff746323028 <Text_Rest+11>:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x7ff746323030 <Text_Rest+19>:    0x25    0x64    0x0a    0x00
```

- **What:** `r12d` held `4`. `dec` subtracts 1, and now it holds `3`.
- **Registers:**  `r12` was `0x4` and is now `0x3`. `rip` was `0x7ff746321482` and is now `0x7ff746321485`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `OF` = 0, because with a sign the result fitted. It was 1 before. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 1. `dec` never touches it. Now: `CF=1` `PF=1` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` **`OF=0`**
- **Memory:** This step does not touch the memory.

#### Step 14 of 47, line 60: `jnz .main_Next`

*repeat for all four*

```text
(gdb) x/i $rip
=> 0x7ff746321485 <main.main_Next+29>:    jne    0x7ff746321468 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff746321468     <main.main_Next>
  rbx 0xec2468acf0000000 -1430903689626779648   r9  0x2042             8258                   eflags 0x207              [ CF PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff746327048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff746327040    0x0000000000000004
0x5ffe60:    0x00000000000000ff    0x00000000007c3718
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff746327040    0x00007ff7463210c9
(gdb) x/52xb 0x7ff746323000
0x7ff746323000 <__data_start__>:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x7ff746323008 <Text>:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x7ff746323010 <Text+8>:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x7ff746323018 <Text+16>:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x7ff746323020 <Text_Rest+3>:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x7ff746323028 <Text_Rest+11>:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x7ff746323030 <Text_Rest+19>:    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff746321485` and is now `0x7ff746321468`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 47, line 53: `mov r8, rbx`

*copy the address*

```text
(gdb) x/i $rip
=> 0x7ff746321468 <main.main_Next>:    mov    r8,rbx
(gdb) stepi
(gdb) info registers
  rax 0x13               19                   * r8  0xec2468acf0000000 -1430903689626779648 * rip    0x7ff74632146b     <main.main_Next+3>
  rbx 0xec2468acf0000000 -1430903689626779648   r9  0x2042             8258                   eflags 0x207              [ CF PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff746327048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff746327040    0x0000000000000004
0x5ffe60:    0x00000000000000ff    0x00000000007c3718
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff746327040    0x00007ff7463210c9
(gdb) x/52xb 0x7ff746323000
0x7ff746323000 <__data_start__>:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x7ff746323008 <Text>:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x7ff746323010 <Text+8>:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x7ff746323018 <Text+16>:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x7ff746323020 <Text_Rest+3>:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x7ff746323028 <Text_Rest+11>:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x7ff746323030 <Text_Rest+19>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `r8`. The number is `0xec2468acf0000000`. Before, `r8` held `0x7ffffffffffffffc`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0xec2468acf0000000`. `rip` was `0x7ff746321468` and is now `0x7ff74632146b`. The instruction is 3 bytes long (`49 89 d8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 47, line 54: `shr r8, 55`

*keep the highest 9 bits*

```text
(gdb) x/i $rip
=> 0x7ff74632146b <main.main_Next+3>:    shr    r8,0x37
(gdb) stepi
(gdb) info registers
  rax 0x13               19                   * r8  0x1d8              472                  * rip    0x7ff74632146f     <main.main_Next+7>
  rbx 0xec2468acf0000000 -1430903689626779648   r9  0x2042             8258                 * eflags 0xa06              [ PF IF OF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff746327048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff746327040    0x0000000000000004
0x5ffe60:    0x00000000000000ff    0x00000000007c3718
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff746327040    0x00007ff7463210c9
(gdb) x/52xb 0x7ff746323000
0x7ff746323000 <__data_start__>:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x7ff746323008 <Text>:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x7ff746323010 <Text+8>:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x7ff746323018 <Text+16>:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x7ff746323020 <Text_Rest+3>:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x7ff746323028 <Text_Rest+11>:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x7ff746323030 <Text_Rest+19>:    0x25    0x64    0x0a    0x00
```

- **What:** It moves all bits of `r8` 55 places to the right. Zeros come in at the left side. Every place to the right halves the number. `1110 1100 0010 0100 0110 1000 1010 1100 1111 0000 0000 0000 0000 0000 0000 0000 before = 0xec2468acf00000000000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0001 1101 1000 after = 472`
- **Registers:**  `r8` was `0xec2468acf0000000` and is now `0x1d8`. `rip` was `0x7ff74632146b` and is now `0x7ff74632146f`. The instruction is 4 bytes long (`49 c1 e8 37`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. It was 1 before. Now: **`CF=0`** `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` **`OF=1`**
- **Memory:** This step does not touch the memory.

#### Step 17 of 47, line 55: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff74632146f <main.main_Next+7>:    lea    rcx,[rip+0x1b92]        # 0x7ff746323008 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x1d8              472                  * rip    0x7ff746321476     <main.main_Next+14>
  rbx 0xec2468acf0000000 -1430903689626779648   r9  0x2042             8258                   eflags 0xa06              [ PF IF OF ]
* rcx 0x7ff746323008     140700011343880        r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff746327048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff746327040    0x0000000000000004
0x5ffe60:    0x00000000000000ff    0x00000000007c3718
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff746327040    0x00007ff7463210c9
(gdb) x/52xb 0x7ff746323000
0x7ff746323000 <__data_start__>:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x7ff746323008 <Text>:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x7ff746323010 <Text+8>:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x7ff746323018 <Text+16>:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x7ff746323020 <Text_Rest+3>:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x7ff746323028 <Text_Rest+11>:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x7ff746323030 <Text_Rest+19>:    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff746323008` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff746323008`. `rip` was `0x7ff74632146f` and is now `0x7ff746321476`. The instruction is 7 bytes long (`48 8d 0d 92 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=1`
- **Memory:** This step does not touch the memory.

#### Step 18 of 47, line 56: `mov edx, r12d`

*load the number of the table*

```text
(gdb) x/i $rip
=> 0x7ff746321476 <main.main_Next+14>:    mov    edx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x1d8              472                  * rip    0x7ff746321479     <main.main_Next+17>
  rbx 0xec2468acf0000000 -1430903689626779648   r9  0x2042             8258                   eflags 0xa06              [ PF IF OF ]
  rcx 0x7ff746323008     140700011343880        r10 0x5ffa6d           6290029                cs     0x33               51
* rdx 0x3                3                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff746327048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff746327040    0x0000000000000004
0x5ffe60:    0x00000000000000ff    0x00000000007c3718
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff746327040    0x00007ff7463210c9
(gdb) x/52xb 0x7ff746323000
0x7ff746323000 <__data_start__>:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x7ff746323008 <Text>:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x7ff746323010 <Text+8>:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x7ff746323018 <Text+16>:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x7ff746323020 <Text_Rest+3>:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x7ff746323028 <Text_Rest+11>:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x7ff746323030 <Text_Rest+19>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `edx`. The number is `3`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `r12d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x3`. `rip` was `0x7ff746321476` and is now `0x7ff746321479`. The instruction is 3 bytes long (`44 89 e2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=1`
- **Memory:** This step does not touch the memory.

#### Step 19 of 47, line 57: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff746321479 <main.main_Next+17>:    call   0x7ff746322600 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x13               19                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff74632147e     <main.main_Next+22>
  rbx 0xec2468acf0000000 -1430903689626779648   r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff746327048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff746327040    0x0000000000000003
0x5ffe60:    0x00000000000001d8    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff746327040    0x00007ff7463210c9
(gdb) x/52xb 0x7ff746323000
0x7ff746323000 <__data_start__>:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x7ff746323008 <Text>:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x7ff746323010 <Text+8>:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x7ff746323018 <Text+16>:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x7ff746323020 <Text_Rest+3>:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x7ff746323028 <Text_Rest+11>:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x7ff746323030 <Text_Rest+19>:    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 19 (in hex `0x13`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff746323008` and is now `0x5ffda0`. `rdx` was `0x3` and is now `0x10000`. `r8` was `0x1d8` and is now `0x7ffffffffffffffc`. `rip` was `0x7ff746321479` and is now `0x7ff74632147e`. The instruction is 5 bytes long (`e8 82 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` **`OF=0`**
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 20 of 47, line 58: `shl rbx, 9`

*the next 9 bits come to the top*

```text
(gdb) x/i $rip
=> 0x7ff74632147e <main.main_Next+22>:    shl    rbx,0x9
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff746321482     <main.main_Next+26>
* rbx 0x48d159e000000000 5247073859470884864    r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff746327048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff746327040    0x0000000000000003
0x5ffe60:    0x00000000000001d8    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff746327040    0x00007ff7463210c9
(gdb) x/52xb 0x7ff746323000
0x7ff746323000 <__data_start__>:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x7ff746323008 <Text>:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x7ff746323010 <Text+8>:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x7ff746323018 <Text+16>:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x7ff746323020 <Text_Rest+3>:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x7ff746323028 <Text_Rest+11>:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x7ff746323030 <Text_Rest+19>:    0x25    0x64    0x0a    0x00
```

- **What:** It moves all bits of `rbx` 9 places to the left. Zeros come in at the right side. Every place to the left doubles the number. `1110 1100 0010 0100 0110 1000 1010 1100 1111 0000 0000 0000 0000 0000 0000 0000 before = 0xec2468acf00000000100 1000 1101 0001 0101 1001 1110 0000 0000 0000 0000 0000 0000 0000 0000 0000 after = 0x48d159e000000000`
- **Registers:**  `rbx` was `0xec2468acf0000000` and is now `0x48d159e000000000`. `rip` was `0x7ff74632147e` and is now `0x7ff746321482`. The instruction is 4 bytes long (`48 c1 e3 09`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 47, line 59: `dec r12d`

*go to the next table*

```text
(gdb) x/i $rip
=> 0x7ff746321482 <main.main_Next+26>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff746321485     <main.main_Next+29>
  rbx 0x48d159e000000000 5247073859470884864    r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff746327048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff746327040    0x0000000000000003
0x5ffe60:    0x00000000000001d8    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff746327040    0x00007ff7463210c9
(gdb) x/52xb 0x7ff746323000
0x7ff746323000 <__data_start__>:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x7ff746323008 <Text>:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x7ff746323010 <Text+8>:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x7ff746323018 <Text+16>:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x7ff746323020 <Text_Rest+3>:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x7ff746323028 <Text_Rest+11>:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x7ff746323030 <Text_Rest+19>:    0x25    0x64    0x0a    0x00
```

- **What:** `r12d` held `3`. `dec` subtracts 1, and now it holds `2`.
- **Registers:**  `r12` was `0x3` and is now `0x2`. `rip` was `0x7ff746321482` and is now `0x7ff746321485`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 47, line 60: `jnz .main_Next`

*repeat for all four*

```text
(gdb) x/i $rip
=> 0x7ff746321485 <main.main_Next+29>:    jne    0x7ff746321468 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff746321468     <main.main_Next>
  rbx 0x48d159e000000000 5247073859470884864    r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff746327048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff746327040    0x0000000000000003
0x5ffe60:    0x00000000000001d8    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff746327040    0x00007ff7463210c9
(gdb) x/52xb 0x7ff746323000
0x7ff746323000 <__data_start__>:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x7ff746323008 <Text>:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x7ff746323010 <Text+8>:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x7ff746323018 <Text+16>:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x7ff746323020 <Text_Rest+3>:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x7ff746323028 <Text_Rest+11>:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x7ff746323030 <Text_Rest+19>:    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff746321485` and is now `0x7ff746321468`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 47, line 53: `mov r8, rbx`

*copy the address*

```text
(gdb) x/i $rip
=> 0x7ff746321468 <main.main_Next>:    mov    r8,rbx
(gdb) stepi
(gdb) info registers
  rax 0x13               19                   * r8  0x48d159e000000000 5247073859470884864  * rip    0x7ff74632146b     <main.main_Next+3>
  rbx 0x48d159e000000000 5247073859470884864    r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff746327048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff746327040    0x0000000000000003
0x5ffe60:    0x00000000000001d8    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff746327040    0x00007ff7463210c9
(gdb) x/52xb 0x7ff746323000
0x7ff746323000 <__data_start__>:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x7ff746323008 <Text>:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x7ff746323010 <Text+8>:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x7ff746323018 <Text+16>:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x7ff746323020 <Text_Rest+3>:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x7ff746323028 <Text_Rest+11>:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x7ff746323030 <Text_Rest+19>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `r8`. The number is `0x48d159e000000000`. Before, `r8` held `0x7ffffffffffffffc`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x48d159e000000000`. `rip` was `0x7ff746321468` and is now `0x7ff74632146b`. The instruction is 3 bytes long (`49 89 d8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 47, line 54: `shr r8, 55`

*keep the highest 9 bits*

```text
(gdb) x/i $rip
=> 0x7ff74632146b <main.main_Next+3>:    shr    r8,0x37
(gdb) stepi
(gdb) info registers
  rax 0x13               19                   * r8  0x91               145                  * rip    0x7ff74632146f     <main.main_Next+7>
  rbx 0x48d159e000000000 5247073859470884864    r9  0x2042             8258                 * eflags 0x203              [ CF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff746327048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff746327040    0x0000000000000003
0x5ffe60:    0x00000000000001d8    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff746327040    0x00007ff7463210c9
(gdb) x/52xb 0x7ff746323000
0x7ff746323000 <__data_start__>:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x7ff746323008 <Text>:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x7ff746323010 <Text+8>:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x7ff746323018 <Text+16>:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x7ff746323020 <Text_Rest+3>:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x7ff746323028 <Text_Rest+11>:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x7ff746323030 <Text_Rest+19>:    0x25    0x64    0x0a    0x00
```

- **What:** It moves all bits of `r8` 55 places to the right. Zeros come in at the left side. Every place to the right halves the number. `0100 1000 1101 0001 0101 1001 1110 0000 0000 0000 0000 0000 0000 0000 0000 0000 before = 0x48d159e0000000000000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 1001 0001 after = 145`
- **Registers:**  `r8` was `0x48d159e000000000` and is now `0x91`. `rip` was `0x7ff74632146b` and is now `0x7ff74632146f`. The instruction is 4 bytes long (`49 c1 e8 37`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 1, because the last bit that fell out was 1. It was 0 before. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 47, line 55: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff74632146f <main.main_Next+7>:    lea    rcx,[rip+0x1b92]        # 0x7ff746323008 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x91               145                  * rip    0x7ff746321476     <main.main_Next+14>
  rbx 0x48d159e000000000 5247073859470884864    r9  0x2042             8258                   eflags 0x203              [ CF IF ]
* rcx 0x7ff746323008     140700011343880        r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff746327048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff746327040    0x0000000000000003
0x5ffe60:    0x00000000000001d8    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff746327040    0x00007ff7463210c9
(gdb) x/52xb 0x7ff746323000
0x7ff746323000 <__data_start__>:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x7ff746323008 <Text>:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x7ff746323010 <Text+8>:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x7ff746323018 <Text+16>:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x7ff746323020 <Text_Rest+3>:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x7ff746323028 <Text_Rest+11>:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x7ff746323030 <Text_Rest+19>:    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff746323008` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff746323008`. `rip` was `0x7ff74632146f` and is now `0x7ff746321476`. The instruction is 7 bytes long (`48 8d 0d 92 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 47, line 56: `mov edx, r12d`

*load the number of the table*

```text
(gdb) x/i $rip
=> 0x7ff746321476 <main.main_Next+14>:    mov    edx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x91               145                  * rip    0x7ff746321479     <main.main_Next+17>
  rbx 0x48d159e000000000 5247073859470884864    r9  0x2042             8258                   eflags 0x203              [ CF IF ]
  rcx 0x7ff746323008     140700011343880        r10 0x5ffa6d           6290029                cs     0x33               51
* rdx 0x2                2                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff746327048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff746327040    0x0000000000000003
0x5ffe60:    0x00000000000001d8    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff746327040    0x00007ff7463210c9
(gdb) x/52xb 0x7ff746323000
0x7ff746323000 <__data_start__>:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x7ff746323008 <Text>:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x7ff746323010 <Text+8>:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x7ff746323018 <Text+16>:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x7ff746323020 <Text_Rest+3>:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x7ff746323028 <Text_Rest+11>:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x7ff746323030 <Text_Rest+19>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `edx`. The number is `2`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `r12d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x2`. `rip` was `0x7ff746321476` and is now `0x7ff746321479`. The instruction is 3 bytes long (`44 89 e2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 47, line 57: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff746321479 <main.main_Next+17>:    call   0x7ff746322600 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x13               19                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff74632147e     <main.main_Next+22>
  rbx 0x48d159e000000000 5247073859470884864    r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff746327048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff746327040    0x0000000000000002
0x5ffe60:    0x0000000000000091    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff746327040    0x00007ff7463210c9
(gdb) x/52xb 0x7ff746323000
0x7ff746323000 <__data_start__>:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x7ff746323008 <Text>:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x7ff746323010 <Text+8>:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x7ff746323018 <Text+16>:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x7ff746323020 <Text_Rest+3>:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x7ff746323028 <Text_Rest+11>:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x7ff746323030 <Text_Rest+19>:    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 19 (in hex `0x13`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff746323008` and is now `0x5ffda0`. `rdx` was `0x2` and is now `0x10000`. `r8` was `0x91` and is now `0x7ffffffffffffffc`. `rip` was `0x7ff746321479` and is now `0x7ff74632147e`. The instruction is 5 bytes long (`e8 82 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 28 of 47, line 58: `shl rbx, 9`

*the next 9 bits come to the top*

```text
(gdb) x/i $rip
=> 0x7ff74632147e <main.main_Next+22>:    shl    rbx,0x9
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff746321482     <main.main_Next+26>
* rbx 0xa2b3c00000000000 -6722818712501485568   r9  0x2042             8258                 * eflags 0xa87              [ CF PF SF IF OF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff746327048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff746327040    0x0000000000000002
0x5ffe60:    0x0000000000000091    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff746327040    0x00007ff7463210c9
(gdb) x/52xb 0x7ff746323000
0x7ff746323000 <__data_start__>:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x7ff746323008 <Text>:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x7ff746323010 <Text+8>:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x7ff746323018 <Text+16>:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x7ff746323020 <Text_Rest+3>:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x7ff746323028 <Text_Rest+11>:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x7ff746323030 <Text_Rest+19>:    0x25    0x64    0x0a    0x00
```

- **What:** It moves all bits of `rbx` 9 places to the left. Zeros come in at the right side. Every place to the left doubles the number. `0100 1000 1101 0001 0101 1001 1110 0000 0000 0000 0000 0000 0000 0000 0000 0000 before = 0x48d159e0000000001010 0010 1011 0011 1100 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 after = 0xa2b3c00000000000`
- **Registers:**  `rbx` was `0x48d159e000000000` and is now `0xa2b3c00000000000`. `rip` was `0x7ff74632147e` and is now `0x7ff746321482`. The instruction is 4 bytes long (`48 c1 e3 09`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because the last bit that fell out was 1. It was 0 before. Now: **`CF=1`** `PF=1` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` **`OF=1`**
- **Memory:** This step does not touch the memory.

#### Step 29 of 47, line 59: `dec r12d`

*go to the next table*

```text
(gdb) x/i $rip
=> 0x7ff746321482 <main.main_Next+26>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff746321485     <main.main_Next+29>
  rbx 0xa2b3c00000000000 -6722818712501485568   r9  0x2042             8258                 * eflags 0x203              [ CF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff746327048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff746327040    0x0000000000000002
0x5ffe60:    0x0000000000000091    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff746327040    0x00007ff7463210c9
(gdb) x/52xb 0x7ff746323000
0x7ff746323000 <__data_start__>:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x7ff746323008 <Text>:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x7ff746323010 <Text+8>:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x7ff746323018 <Text+16>:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x7ff746323020 <Text_Rest+3>:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x7ff746323028 <Text_Rest+11>:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x7ff746323030 <Text_Rest+19>:    0x25    0x64    0x0a    0x00
```

- **What:** `r12d` held `2`. `dec` subtracts 1, and now it holds `1`.
- **Registers:**  `r12` was `0x2` and is now `0x1`. `rip` was `0x7ff746321482` and is now `0x7ff746321485`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `OF` = 0, because with a sign the result fitted. It was 1 before. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 1. `dec` never touches it. Now: `CF=1` **`PF=0`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` **`OF=0`**
- **Memory:** This step does not touch the memory.

#### Step 30 of 47, line 60: `jnz .main_Next`

*repeat for all four*

```text
(gdb) x/i $rip
=> 0x7ff746321485 <main.main_Next+29>:    jne    0x7ff746321468 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff746321468     <main.main_Next>
  rbx 0xa2b3c00000000000 -6722818712501485568   r9  0x2042             8258                   eflags 0x203              [ CF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff746327048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff746327040    0x0000000000000002
0x5ffe60:    0x0000000000000091    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff746327040    0x00007ff7463210c9
(gdb) x/52xb 0x7ff746323000
0x7ff746323000 <__data_start__>:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x7ff746323008 <Text>:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x7ff746323010 <Text+8>:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x7ff746323018 <Text+16>:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x7ff746323020 <Text_Rest+3>:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x7ff746323028 <Text_Rest+11>:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x7ff746323030 <Text_Rest+19>:    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff746321485` and is now `0x7ff746321468`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 47, line 53: `mov r8, rbx`

*copy the address*

```text
(gdb) x/i $rip
=> 0x7ff746321468 <main.main_Next>:    mov    r8,rbx
(gdb) stepi
(gdb) info registers
  rax 0x13               19                   * r8  0xa2b3c00000000000 -6722818712501485568 * rip    0x7ff74632146b     <main.main_Next+3>
  rbx 0xa2b3c00000000000 -6722818712501485568   r9  0x2042             8258                   eflags 0x203              [ CF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff746327048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff746327040    0x0000000000000002
0x5ffe60:    0x0000000000000091    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff746327040    0x00007ff7463210c9
(gdb) x/52xb 0x7ff746323000
0x7ff746323000 <__data_start__>:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x7ff746323008 <Text>:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x7ff746323010 <Text+8>:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x7ff746323018 <Text+16>:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x7ff746323020 <Text_Rest+3>:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x7ff746323028 <Text_Rest+11>:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x7ff746323030 <Text_Rest+19>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `r8`. The number is `0xa2b3c00000000000`. Before, `r8` held `0x7ffffffffffffffc`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0xa2b3c00000000000`. `rip` was `0x7ff746321468` and is now `0x7ff74632146b`. The instruction is 3 bytes long (`49 89 d8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 47, line 54: `shr r8, 55`

*keep the highest 9 bits*

```text
(gdb) x/i $rip
=> 0x7ff74632146b <main.main_Next+3>:    shr    r8,0x37
(gdb) stepi
(gdb) info registers
  rax 0x13               19                   * r8  0x145              325                  * rip    0x7ff74632146f     <main.main_Next+7>
  rbx 0xa2b3c00000000000 -6722818712501485568   r9  0x2042             8258                 * eflags 0xa02              [ IF OF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff746327048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff746327040    0x0000000000000002
0x5ffe60:    0x0000000000000091    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff746327040    0x00007ff7463210c9
(gdb) x/52xb 0x7ff746323000
0x7ff746323000 <__data_start__>:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x7ff746323008 <Text>:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x7ff746323010 <Text+8>:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x7ff746323018 <Text+16>:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x7ff746323020 <Text_Rest+3>:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x7ff746323028 <Text_Rest+11>:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x7ff746323030 <Text_Rest+19>:    0x25    0x64    0x0a    0x00
```

- **What:** It moves all bits of `r8` 55 places to the right. Zeros come in at the left side. Every place to the right halves the number. `1010 0010 1011 0011 1100 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 before = 0xa2b3c000000000000000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0001 0100 0101 after = 325`
- **Registers:**  `r8` was `0xa2b3c00000000000` and is now `0x145`. `rip` was `0x7ff74632146b` and is now `0x7ff74632146f`. The instruction is 4 bytes long (`49 c1 e8 37`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. It was 1 before. Now: **`CF=0`** `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` **`OF=1`**
- **Memory:** This step does not touch the memory.

#### Step 33 of 47, line 55: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff74632146f <main.main_Next+7>:    lea    rcx,[rip+0x1b92]        # 0x7ff746323008 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x145              325                  * rip    0x7ff746321476     <main.main_Next+14>
  rbx 0xa2b3c00000000000 -6722818712501485568   r9  0x2042             8258                   eflags 0xa02              [ IF OF ]
* rcx 0x7ff746323008     140700011343880        r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff746327048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff746327040    0x0000000000000002
0x5ffe60:    0x0000000000000091    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff746327040    0x00007ff7463210c9
(gdb) x/52xb 0x7ff746323000
0x7ff746323000 <__data_start__>:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x7ff746323008 <Text>:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x7ff746323010 <Text+8>:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x7ff746323018 <Text+16>:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x7ff746323020 <Text_Rest+3>:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x7ff746323028 <Text_Rest+11>:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x7ff746323030 <Text_Rest+19>:    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff746323008` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff746323008`. `rip` was `0x7ff74632146f` and is now `0x7ff746321476`. The instruction is 7 bytes long (`48 8d 0d 92 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=1`
- **Memory:** This step does not touch the memory.

#### Step 34 of 47, line 56: `mov edx, r12d`

*load the number of the table*

```text
(gdb) x/i $rip
=> 0x7ff746321476 <main.main_Next+14>:    mov    edx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x145              325                  * rip    0x7ff746321479     <main.main_Next+17>
  rbx 0xa2b3c00000000000 -6722818712501485568   r9  0x2042             8258                   eflags 0xa02              [ IF OF ]
  rcx 0x7ff746323008     140700011343880        r10 0x5ffa6d           6290029                cs     0x33               51
* rdx 0x1                1                      r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff746327048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff746327040    0x0000000000000002
0x5ffe60:    0x0000000000000091    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff746327040    0x00007ff7463210c9
(gdb) x/52xb 0x7ff746323000
0x7ff746323000 <__data_start__>:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x7ff746323008 <Text>:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x7ff746323010 <Text+8>:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x7ff746323018 <Text+16>:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x7ff746323020 <Text_Rest+3>:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x7ff746323028 <Text_Rest+11>:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x7ff746323030 <Text_Rest+19>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `edx`. The number is `1`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `r12d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x1`. `rip` was `0x7ff746321476` and is now `0x7ff746321479`. The instruction is 3 bytes long (`44 89 e2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=1`
- **Memory:** This step does not touch the memory.

#### Step 35 of 47, line 57: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff746321479 <main.main_Next+17>:    call   0x7ff746322600 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x13               19                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff74632147e     <main.main_Next+22>
  rbx 0xa2b3c00000000000 -6722818712501485568   r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff746327048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff746327040    0x0000000000000001
0x5ffe60:    0x0000000000000145    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff746327040    0x00007ff7463210c9
(gdb) x/52xb 0x7ff746323000
0x7ff746323000 <__data_start__>:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x7ff746323008 <Text>:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x7ff746323010 <Text+8>:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x7ff746323018 <Text+16>:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x7ff746323020 <Text_Rest+3>:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x7ff746323028 <Text_Rest+11>:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x7ff746323030 <Text_Rest+19>:    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 19 (in hex `0x13`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff746323008` and is now `0x5ffda0`. `rdx` was `0x1` and is now `0x10000`. `r8` was `0x145` and is now `0x7ffffffffffffffc`. `rip` was `0x7ff746321479` and is now `0x7ff74632147e`. The instruction is 5 bytes long (`e8 82 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` **`OF=0`**
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 36 of 47, line 58: `shl rbx, 9`

*the next 9 bits come to the top*

```text
(gdb) x/i $rip
=> 0x7ff74632147e <main.main_Next+22>:    shl    rbx,0x9
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff746321482     <main.main_Next+26>
* rbx 0x6780000000000000 7457960982925541376    r9  0x2042             8258                 * eflags 0xa07              [ CF PF IF OF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff746327048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff746327040    0x0000000000000001
0x5ffe60:    0x0000000000000145    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff746327040    0x00007ff7463210c9
(gdb) x/52xb 0x7ff746323000
0x7ff746323000 <__data_start__>:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x7ff746323008 <Text>:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x7ff746323010 <Text+8>:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x7ff746323018 <Text+16>:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x7ff746323020 <Text_Rest+3>:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x7ff746323028 <Text_Rest+11>:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x7ff746323030 <Text_Rest+19>:    0x25    0x64    0x0a    0x00
```

- **What:** It moves all bits of `rbx` 9 places to the left. Zeros come in at the right side. Every place to the left doubles the number. `1010 0010 1011 0011 1100 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 before = 0xa2b3c000000000000110 0111 1000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 after = 0x6780000000000000`
- **Registers:**  `rbx` was `0xa2b3c00000000000` and is now `0x6780000000000000`. `rip` was `0x7ff74632147e` and is now `0x7ff746321482`. The instruction is 4 bytes long (`48 c1 e3 09`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 1, because the last bit that fell out was 1. It was 0 before. Now: **`CF=1`** `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` **`OF=1`**
- **Memory:** This step does not touch the memory.

#### Step 37 of 47, line 59: `dec r12d`

*go to the next table*

```text
(gdb) x/i $rip
=> 0x7ff746321482 <main.main_Next+26>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff746321485     <main.main_Next+29>
  rbx 0x6780000000000000 7457960982925541376    r9  0x2042             8258                 * eflags 0x247              [ CF PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff746327048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff746327040    0x0000000000000001
0x5ffe60:    0x0000000000000145    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff746327040    0x00007ff7463210c9
(gdb) x/52xb 0x7ff746323000
0x7ff746323000 <__data_start__>:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x7ff746323008 <Text>:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x7ff746323010 <Text+8>:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x7ff746323018 <Text+16>:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x7ff746323020 <Text_Rest+3>:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x7ff746323028 <Text_Rest+11>:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x7ff746323030 <Text_Rest+19>:    0x25    0x64    0x0a    0x00
```

- **What:** `r12d` held `1`. `dec` subtracts 1, and now it holds `0`.
- **Registers:**  `r12` was `0x1` and is now `0x0`. `rip` was `0x7ff746321482` and is now `0x7ff746321485`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. It was 1 before. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 1. `dec` never touches it. Now: `CF=1` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` **`OF=0`**
- **Memory:** This step does not touch the memory.

#### Step 38 of 47, line 60: `jnz .main_Next`

*repeat for all four*

```text
(gdb) x/i $rip
=> 0x7ff746321485 <main.main_Next+29>:    jne    0x7ff746321468 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff746321487     <main.main_Rest>
  rbx 0x6780000000000000 7457960982925541376    r9  0x2042             8258                   eflags 0x247              [ CF PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff746327048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff746327040    0x0000000000000001
0x5ffe60:    0x0000000000000145    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff746327040    0x00007ff7463210c9
(gdb) x/52xb 0x7ff746323000
0x7ff746323000 <__data_start__>:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x7ff746323008 <Text>:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x7ff746323010 <Text+8>:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x7ff746323018 <Text+16>:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x7ff746323020 <Text_Rest+3>:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x7ff746323028 <Text_Rest+11>:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x7ff746323030 <Text_Rest+19>:    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff746321485` and is now `0x7ff746321487`. The instruction is 2 bytes long (`75 e1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 47, line 62: `lea rcx, [Text_Rest]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff746321487 <main.main_Rest>:    lea    rcx,[rip+0x1b8f]        # 0x7ff74632301d <Text_Rest>
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff74632148e     <main.main_Rest+7>
  rbx 0x6780000000000000 7457960982925541376    r9  0x2042             8258                   eflags 0x247              [ CF PF ZF IF ]
* rcx 0x7ff74632301d     140700011343901        r10 0x5ffa6d           6290029                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff746327048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff746327040    0x0000000000000001
0x5ffe60:    0x0000000000000145    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff746327040    0x00007ff7463210c9
(gdb) x/52xb 0x7ff746323000
0x7ff746323000 <__data_start__>:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x7ff746323008 <Text>:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x7ff746323010 <Text+8>:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x7ff746323018 <Text+16>:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x7ff746323020 <Text_Rest+3>:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x7ff746323028 <Text_Rest+11>:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x7ff746323030 <Text_Rest+19>:    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff74632301d` goes into `rcx`. This is the address of `Text_Rest`.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff74632301d`. `rip` was `0x7ff746321487` and is now `0x7ff74632148e`. The instruction is 7 bytes long (`48 8d 0d 8f 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 47, line 63: `mov rdx, rbx`

*copy what is left*

```text
(gdb) x/i $rip
=> 0x7ff74632148e <main.main_Rest+7>:    mov    rdx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff746321491     <main.main_Rest+10>
  rbx 0x6780000000000000 7457960982925541376    r9  0x2042             8258                   eflags 0x247              [ CF PF ZF IF ]
  rcx 0x7ff74632301d     140700011343901        r10 0x5ffa6d           6290029                cs     0x33               51
* rdx 0x6780000000000000 7457960982925541376    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff746327048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff746327040    0x0000000000000001
0x5ffe60:    0x0000000000000145    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff746327040    0x00007ff7463210c9
(gdb) x/52xb 0x7ff746323000
0x7ff746323000 <__data_start__>:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x7ff746323008 <Text>:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x7ff746323010 <Text+8>:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x7ff746323018 <Text+16>:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x7ff746323020 <Text_Rest+3>:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x7ff746323028 <Text_Rest+11>:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x7ff746323030 <Text_Rest+19>:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rdx`. The number is `0x6780000000000000`. Before, `rdx` held 65536 (in hex `0x10000`). That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x10000` and is now `0x6780000000000000`. `rip` was `0x7ff74632148e` and is now `0x7ff746321491`. The instruction is 3 bytes long (`48 89 da`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 47, line 64: `shr rdx, 52`

*keep the last 12 bits*

```text
(gdb) x/i $rip
=> 0x7ff746321491 <main.main_Rest+10>:    shr    rdx,0x34
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff746321495     <main.main_Rest+14>
  rbx 0x6780000000000000 7457960982925541376    r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x7ff74632301d     140700011343901        r10 0x5ffa6d           6290029                cs     0x33               51
* rdx 0x678              1656                   r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff746327048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff746327040    0x0000000000000001
0x5ffe60:    0x0000000000000145    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff746327040    0x00007ff7463210c9
(gdb) x/52xb 0x7ff746323000
0x7ff746323000 <__data_start__>:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x7ff746323008 <Text>:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x7ff746323010 <Text+8>:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x7ff746323018 <Text+16>:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x7ff746323020 <Text_Rest+3>:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x7ff746323028 <Text_Rest+11>:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x7ff746323030 <Text_Rest+19>:    0x25    0x64    0x0a    0x00
```

- **What:** It moves all bits of `rdx` 52 places to the right. Zeros come in at the left side. Every place to the right halves the number. `0110 0111 1000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 before = 0x67800000000000000000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0110 0111 1000 after = 1656`
- **Registers:**  `rdx` was `0x6780000000000000` and is now `0x678`. `rip` was `0x7ff746321491` and is now `0x7ff746321495`. The instruction is 4 bytes long (`48 c1 ea 34`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. It was 1 before. Now: **`CF=0`** `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 47, line 65: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff746321495 <main.main_Rest+14>:    call   0x7ff746322600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff74632149a     <main.main_Pop_Regi…
  rbx 0x6780000000000000 7457960982925541376    r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6c           6290028                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff746327048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff746327040    0x0000000000000678
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff746327040    0x00007ff7463210c9
(gdb) x/52xb 0x7ff746323000
0x7ff746323000 <__data_start__>:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x7ff746323008 <Text>:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x7ff746323010 <Text+8>:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x7ff746323018 <Text+16>:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x7ff746323020 <Text_Rest+3>:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x7ff746323028 <Text_Rest+11>:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x7ff746323030 <Text_Rest+19>:    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x13` and is now `0x18`. `rcx` was `0x7ff74632301d` and is now `0x5ffda0`. `rdx` was `0x678` and is now `0x10000`. `r10` was `0x5ffa6d` and is now `0x5ffa6c`. `rip` was `0x7ff746321495` and is now `0x7ff74632149a`. The instruction is 5 bytes long (`e8 66 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 43 of 47, line 67: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff74632149a <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff74632149c     <main.main_Pop_Regi…
  rbx 0x6780000000000000 7457960982925541376    r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff746327048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff746327040    0x0000000000000678
0x5ffe60:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff746327040    0x00007ff7463210c9
(gdb) x/52xb 0x7ff746323000
0x7ff746323000 <__data_start__>:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x7ff746323008 <Text>:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x7ff746323010 <Text+8>:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x7ff746323018 <Text+16>:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x7ff746323020 <Text_Rest+3>:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x7ff746323028 <Text_Rest+11>:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x7ff746323030 <Text_Rest+19>:    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 24 (in hex `0x18`).
- **Registers:**  `rax` was `0x18` and is now `0x0`. `rip` was `0x7ff74632149a` and is now `0x7ff74632149c`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 47, line 68: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff74632149c <main.main_Pop_Registers+2>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7463214a0     <main.main_Pop_Regi…
  rbx 0x6780000000000000 7457960982925541376    r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff746327048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff746327040
0x5ffe88:    0x00007ff7463210c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7463214b0    0x00000000005ffedc
(gdb) x/52xb 0x7ff746323000
0x7ff746323000 <__data_start__>:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x7ff746323008 <Text>:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x7ff746323010 <Text+8>:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x7ff746323018 <Text+16>:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x7ff746323020 <Text_Rest+3>:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x7ff746323028 <Text_Rest+11>:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x7ff746323030 <Text_Rest+19>:    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 + 40 = 6291064 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe78`. `rip` was `0x7ff74632149c` and is now `0x7ff7463214a0`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 45 of 47, line 69: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7463214a0 <main.main_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7463214a2     <main.main_Pop_Regi…
  rbx 0x6780000000000000 7457960982925541376    r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff746327048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff746327040    0x00007ff7463210c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7463214b0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/52xb 0x7ff746323000
0x7ff746323000 <__data_start__>:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x7ff746323008 <Text>:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x7ff746323010 <Text+8>:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x7ff746323018 <Text+16>:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x7ff746323020 <Text_Rest+3>:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x7ff746323028 <Text_Rest+11>:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x7ff746323030 <Text_Rest+19>:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe78` becomes `0x5ffe80`.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe80`. `r12` was `0x0` and is now `0x1`. `rip` was `0x7ff7463214a0` and is now `0x7ff7463214a2`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe78`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 46 of 47, line 70: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7463214a2 <main.main_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7463214a3     <main.main_Pop_Regi…
* rbx 0x7ff746327040     140700011360320        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff746327048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7463210c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7463214b0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/52xb 0x7ff746323000
0x7ff746323000 <__data_start__>:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x7ff746323008 <Text>:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x7ff746323010 <Text+8>:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x7ff746323018 <Text+16>:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x7ff746323020 <Text_Rest+3>:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x7ff746323028 <Text_Rest+11>:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x7ff746323030 <Text_Rest+19>:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff746327040`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0x6780000000000000` and is now `0x7ff746327040`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff7463214a2` and is now `0x7ff7463214a3`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `40 70 32 46 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 47 of 47, line 71: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff7463214a3 <main.main_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7463210c9     <__tmainCRTStartup+…
  rbx 0x7ff746327040     140700011360320        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6c           6290028                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x7bdef0           8118000                es     0x2b               43
  rbp 0x7ff746327048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x7bde70           8117872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7463214b0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/52xb 0x7ff746323000
0x7ff746323000 <__data_start__>:    0x78    0x56    0x34    0x12    0xf6    0x7f    0x00    0x00
0x7ff746323008 <Text>:    0x74    0x61    0x62    0x6c    0x65    0x20    0x25    0x64
0x7ff746323010 <Text+8>:    0x3a    0x20    0x65    0x6e    0x74    0x72    0x79    0x20
0x7ff746323018 <Text+16>:    0x25    0x33    0x64    0x0a    0x00    0x70    0x6c    0x61
0x7ff746323020 <Text_Rest+3>:    0x63    0x65    0x20    0x69    0x6e    0x20    0x74    0x68
0x7ff746323028 <Text_Rest+11>:    0x65    0x20    0x70    0x61    0x67    0x65    0x3a    0x20
0x7ff746323030 <Text_Rest+19>:    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7463210c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff7463214a3` and is now `0x7ff7463210c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 32 46 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `page.asm`: the source code

```nasm
;
; FILE: page.asm
;
; DESCRIPTION:
; Asks the system for memory and gives it back.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen
extern VirtualAlloc                                             ; gives pages of memory
extern VirtualFree                                              ; gives pages back

global main                                                     ; let the linker see main

PAGE                          equ 4096                          ; bytes of one page
RESERVE_COMMIT                equ 0x3000                        ; take addresses and memory at once
RELEASE                       equ 0x8000                        ; give everything back
READ_WRITE                    equ 0x04                          ; reading and writing are allowed

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "first %d, last %d, rest of the address %d", 10, 0  ; line

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Asks the system for memory.
;
; @details The memory is empty: every byte is 0.
;
; @param   ecx  how many bytes
; @retval  rax  address of the first page
;
Get_Pages:
.Get_Pages_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       edx, ecx                                            ; place 2: how many bytes
  xor       ecx, ecx                                            ; place 1: any address is good
  mov       r8d, RESERVE_COMMIT                                 ; place 3: what to do
  mov       r9d, READ_WRITE                                     ; place 4: what is allowed
  call      VirtualAlloc                                        ; ask Windows
.Get_Pages_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Gives pages back to the system.
;
; @details After that the addresses belong to nobody.
;
; @param   rcx  address of the first page
; @param   edx  how many bytes
; @retval  None
;
Free_Pages:
.Free_Pages_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  xor       edx, edx                                            ; place 2: 0 means everything
  mov       r8d, RELEASE                                        ; place 3: what to do
  call      VirtualFree                                         ; tell Windows
.Free_Pages_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Uses one page.
;
; @details An address of a page always ends with 000 in hex.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ecx, PAGE                                           ; load the size of one page
  call      Get_Pages                                           ; ask for it
  mov       rbx, rax                                            ; keep the address
  mov       dword [rbx], 42                                     ; use the first four bytes
  mov       dword [rbx+PAGE-4], 99                              ; use the last four bytes
  mov       r9d, ebx                                            ; load the lower half of it
  and       r9d, PAGE-1                                         ; keep the lowest 12 bits
  mov       edx, [rbx]                                          ; load the first number
  mov       r8d, [rbx+PAGE-4]                                   ; load the last number
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
  mov       rcx, rbx                                            ; load the address
  mov       edx, PAGE                                           ; load the size
  call      Free_Pages                                          ; give it back
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                                                | **What it does**                                             |
| -------- | ------------------------------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                                           | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`                                         | `printf` is not in this file. The linker finds it in a library. |
| 15       | `extern VirtualAlloc`                                   | `VirtualAlloc` is not in this file. The linker finds it in a library. |
| 16       | `extern VirtualFree`                                    | `VirtualFree` is not in this file. The linker finds it in a library. |
| 18       | `global main`                                           | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 20       | `PAGE equ 4096`                                         | It gives a number a name: `PAGE` means `4096` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 21       | `RESERVE_COMMIT equ 0x3000`                             | It gives a number a name: `RESERVE_COMMIT` means `0x3000` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 22       | `RELEASE equ 0x8000`                                    | It gives a number a name: `RELEASE` means `0x8000` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 23       | `READ_WRITE equ 0x04`                                   | It gives a number a name: `READ_WRITE` means `0x04` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 29       | `section .data`                                         | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 30       | `Text:`                                                 | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 31       | `db "first %d, last %d, rest of the address %d", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 37       | `section .text`                                         | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 47       | `Get_Pages:`                                            | The function `Get_Pages` begins here. What it does: Asks the system for memory. |
| 48       | `.Get_Pages_Push_Registers:`                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Get_Pages_Push_Registers`. |
| 49       | `sub rsp, 40`                                           | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 50       | `mov edx, ecx`                                          | It copies the number in `ecx` into `edx`. `ecx` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 51       | `xor ecx, ecx`                                          | It compares `ecx` with itself, bit by bit. Equal bits give 0, so `ecx` becomes 0. This is the short way to write 0 into a register. Writing to `ecx` sets the upper half of `rcx` to 0. ZF becomes 1. |
| 52       | `mov r8d, RESERVE_COMMIT`                               | It puts the number `RESERVE_COMMIT` (that is 0x3000) into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 53       | `mov r9d, READ_WRITE`                                   | It puts the number `READ_WRITE` (that is 0x04) into `r9d`. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 54       | `call VirtualAlloc`                                     | It calls the function `VirtualAlloc`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `VirtualAlloc`. When `VirtualAlloc` is done, its `ret` comes back to the next line. What `VirtualAlloc` does: gives pages of memory. |
| 55       | `.Get_Pages_Pop_Registers:`                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Get_Pages_Pop_Registers`. |
| 56       | `add rsp, 40`                                           | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 57       | `ret`                                                   | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 68       | `Free_Pages:`                                           | The function `Free_Pages` begins here. What it does: Gives pages back to the system. |
| 69       | `.Free_Pages_Push_Registers:`                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Free_Pages_Push_Registers`. |
| 70       | `sub rsp, 40`                                           | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 71       | `xor edx, edx`                                          | It compares `edx` with itself, bit by bit. Equal bits give 0, so `edx` becomes 0. This is the short way to write 0 into a register. Writing to `edx` sets the upper half of `rdx` to 0. ZF becomes 1. |
| 72       | `mov r8d, RELEASE`                                      | It puts the number `RELEASE` (that is 0x8000) into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 73       | `call VirtualFree`                                      | It calls the function `VirtualFree`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `VirtualFree`. When `VirtualFree` is done, its `ret` comes back to the next line. What `VirtualFree` does: gives pages back. |
| 74       | `.Free_Pages_Pop_Registers:`                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Free_Pages_Pop_Registers`. |
| 75       | `add rsp, 40`                                           | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 76       | `ret`                                                   | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 86       | `main:`                                                 | The function `main` begins here. What it does: Uses one page. |
| 87       | `.main_Push_Registers:`                                 | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 88       | `push rbx`                                              | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 89       | `sub rsp, 32`                                           | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 90       | `mov ecx, PAGE`                                         | It puts the number `PAGE` (that is 4096) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 91       | `call Get_Pages`                                        | It calls the function `Get_Pages`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Get_Pages`. When `Get_Pages` is done, its `ret` comes back to the next line. What `Get_Pages` does: Asks the system for memory. |
| 92       | `mov rbx, rax`                                          | It copies the number in `rax` into `rbx`. `rax` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 93       | `mov dword [rbx], 42`                                   | It copies the number 42 into the memory at the address in `rbx` (4 bytes). The old number there is gone. No flag changes. |
| 94       | `mov dword [rbx+PAGE-4], 99`                            | It copies the number 99 into the memory at the address in `rbx` plus `PAGE` (that is 4096) minus 4 (4 bytes). The old number there is gone. No flag changes. |
| 95       | `mov r9d, ebx`                                          | It copies the number in `ebx` into `r9d`. `ebx` keeps its number, the old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 96       | `and r9d, PAGE-1`                                       | It keeps the bits of `r9d` where the number `PAGE-1` also has a 1, and sets all others to 0. Writing to `r9d` sets the upper half of `r9` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 97       | `mov edx, [rbx]`                                        | It goes to the memory at the address in `rbx`, reads 4 bytes and copies them into `edx`. The memory keeps its number. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 98       | `mov r8d, [rbx+PAGE-4]`                                 | It goes to the memory at the address in `rbx` plus `PAGE` (that is 4096) minus 4, reads 4 bytes and copies them into `r8d`. The memory keeps its number. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 99       | `lea rcx, [Text]`                                       | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 100      | `call printf`                                           | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 101      | `mov rcx, rbx`                                          | It copies the number in `rbx` into `rcx`. `rbx` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 102      | `mov edx, PAGE`                                         | It puts the number `PAGE` (that is 4096) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 103      | `call Free_Pages`                                       | It calls the function `Free_Pages`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Free_Pages`. When `Free_Pages` is done, its `ret` comes back to the next line. What `Free_Pages` does: Gives pages back to the system. |
| 104      | `.main_Pop_Registers:`                                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 105      | `xor eax, eax`                                          | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 106      | `add rsp, 32`                                           | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 107      | `pop rbx`                                               | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 108      | `ret`                                                   | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `page` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK050
PS> nasm -f win64 page.asm
PS> gcc page.obj -o page.exe
PS> gdb -q .\page.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff7b25f1484 in main ()
(gdb) x/i $rip
=> 0x7ff7b25f1484 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 50 page
```

#### Step 1 of 34, line 88: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b25f1484 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7b25f7170     140701826249072        r8  0x7a6d60           8023392              * rip    0x7ff7b25f1485     <main+1>
  rbx 0x7ff7b25f7040     140701826248768        r9  0x7a2dd8           8007128                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xf4b9d9b5fba8     269079058709416        cs     0x33               51
  rdx 0x79ded0           7986896                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x79ded0           7986896                es     0x2b               43
  rbp 0x7ff7b25f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x79de50           7986768                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7b25f7040    0x00007ff7b25f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7b25f14e0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/43xb 0x7ff7b25f3000
0x7ff7b25f3000 <__data_start__>:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x7ff7b25f3008 <__data_start__+8>:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x7ff7b25f3010 <__data_start__+16>:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x7ff7b25f3018 <__data_start__+24>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x7ff7b25f3020 <__data_start__+32>:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x7ff7b25f3028 <__data_start__+40>:    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff7b25f7040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff7b25f1484` and is now `0x7ff7b25f1485`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `40 70 5f b2 f7 7f 00 00`. As a number that is `0x7ff7b25f7040`.

#### Step 2 of 34, line 89: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b25f1485 <main+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff7b25f7170     140701826249072        r8  0x7a6d60           8023392              * rip    0x7ff7b25f1489     <main+5>
  rbx 0x7ff7b25f7040     140701826248768        r9  0x7a2dd8           8007128                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xf4b9d9b5fba8     269079058709416        cs     0x33               51
  rdx 0x79ded0           7986896                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x79ded0           7986896                es     0x2b               43
  rbp 0x7ff7b25f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x79de50           7986768                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7b25f7040
0x5ffe80:    0x00007ff7b25f7040    0x00007ff7b25f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/43xb 0x7ff7b25f3000
0x7ff7b25f3000 <__data_start__>:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x7ff7b25f3008 <__data_start__+8>:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x7ff7b25f3010 <__data_start__+16>:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x7ff7b25f3018 <__data_start__+24>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x7ff7b25f3020 <__data_start__+32>:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x7ff7b25f3028 <__data_start__+40>:    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291072 (in hex `0x5ffe80`). The processor calculates 6291072 − 32 = 6291040 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe60`. `rip` was `0x7ff7b25f1485` and is now `0x7ff7b25f1489`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 3 of 34, line 90: `mov ecx, PAGE`

*load the size of one page*

```text
(gdb) x/i $rip
=> 0x7ff7b25f1489 <main+5>:    mov    ecx,0x1000
(gdb) stepi
(gdb) info registers
  rax 0x7ff7b25f7170     140701826249072        r8  0x7a6d60           8023392              * rip    0x7ff7b25f148e     <main+10>
  rbx 0x7ff7b25f7040     140701826248768        r9  0x7a2dd8           8007128                eflags 0x206              [ PF IF ]
* rcx 0x1000             4096                   r10 0xf4b9d9b5fba8     269079058709416        cs     0x33               51
  rdx 0x79ded0           7986896                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x79ded0           7986896                es     0x2b               43
  rbp 0x7ff7b25f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x79de50           7986768                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7b25f7040
0x5ffe80:    0x00007ff7b25f7040    0x00007ff7b25f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/43xb 0x7ff7b25f3000
0x7ff7b25f3000 <__data_start__>:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x7ff7b25f3008 <__data_start__+8>:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x7ff7b25f3010 <__data_start__+16>:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x7ff7b25f3018 <__data_start__+24>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x7ff7b25f3020 <__data_start__+32>:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x7ff7b25f3028 <__data_start__+40>:    0x64    0x0a    0x00
```

- **What:** It puts the number 4096 (in hex `0x1000`) into `ecx`. That fills 4 bytes. Before, `ecx` held `1`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1` and is now `0x1000`. `rip` was `0x7ff7b25f1489` and is now `0x7ff7b25f148e`. The instruction is 5 bytes long (`b9 00 10 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 34, line 91: `call Get_Pages`

*ask for it*

```text
(gdb) x/i $rip
=> 0x7ff7b25f148e <main+10>:    call   0x7ff7b25f1450 <Get_Pages.Get_Pages_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7b25f7170     140701826249072        r8  0x7a6d60           8023392              * rip    0x7ff7b25f1450     <Get_Pages.Get_Page…
  rbx 0x7ff7b25f7040     140701826248768        r9  0x7a2dd8           8007128                eflags 0x206              [ PF IF ]
  rcx 0x1000             4096                   r10 0xf4b9d9b5fba8     269079058709416        cs     0x33               51
  rdx 0x79ded0           7986896                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x79ded0           7986896                es     0x2b               43
  rbp 0x7ff7b25f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x79de50           7986768                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7b25f1493    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7b25f7040    0x00007ff7b25f7040
0x5ffe88:    0x00007ff7b25f10c9    0x00007ff700000002
(gdb) x/43xb 0x7ff7b25f3000
0x7ff7b25f3000 <__data_start__>:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x7ff7b25f3008 <__data_start__+8>:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x7ff7b25f3010 <__data_start__+16>:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x7ff7b25f3018 <__data_start__+24>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x7ff7b25f3020 <__data_start__+32>:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x7ff7b25f3028 <__data_start__+40>:    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7b25f1493`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Get_Pages`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff7b25f148e` and is now `0x7ff7b25f1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `93 14 5f b2 f7 7f 00 00`. As a number that is `0x7ff7b25f1493`.

#### Step 5 of 34, line 49: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b25f1450 <Get_Pages.Get_Pages_Push_Registers>:    sub    rsp,0x28
(gdb) stepi
[New Thread 17344.0x2af0]
(gdb) info registers
  rax 0x7ff7b25f7170     140701826249072        r8  0x7a6d60           8023392              * rip    0x7ff7b25f1454     <Get_Pages.Get_Page…
  rbx 0x7ff7b25f7040     140701826248768        r9  0x7a2dd8           8007128                eflags 0x206              [ PF IF ]
  rcx 0x1000             4096                   r10 0xf4b9d9b5fba8     269079058709416        cs     0x33               51
  rdx 0x79ded0           7986896                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x79ded0           7986896                es     0x2b               43
  rbp 0x7ff7b25f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe30           0x5ffe30               r15 0x79de50           7986768                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b25f7040    0x00007ff7b25f1493
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/43xb 0x7ff7b25f3000
0x7ff7b25f3000 <__data_start__>:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x7ff7b25f3008 <__data_start__+8>:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x7ff7b25f3010 <__data_start__+16>:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x7ff7b25f3018 <__data_start__+24>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x7ff7b25f3020 <__data_start__+32>:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x7ff7b25f3028 <__data_start__+40>:    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291032 (in hex `0x5ffe58`). The processor calculates 6291032 − 40 = 6290992 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe30`. `rip` was `0x7ff7b25f1450` and is now `0x7ff7b25f1454`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 6 of 34, line 50: `mov edx, ecx`

*place 2: how many bytes*

```text
(gdb) x/i $rip
=> 0x7ff7b25f1454 <Get_Pages.Get_Pages_Push_Registers+4>:    mov    edx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7b25f7170     140701826249072        r8  0x7a6d60           8023392              * rip    0x7ff7b25f1456     <Get_Pages.Get_Page…
  rbx 0x7ff7b25f7040     140701826248768        r9  0x7a2dd8           8007128                eflags 0x206              [ PF IF ]
  rcx 0x1000             4096                   r10 0xf4b9d9b5fba8     269079058709416        cs     0x33               51
* rdx 0x1000             4096                   r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x79ded0           7986896                es     0x2b               43
  rbp 0x7ff7b25f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x79de50           7986768                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b25f7040    0x00007ff7b25f1493
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/43xb 0x7ff7b25f3000
0x7ff7b25f3000 <__data_start__>:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x7ff7b25f3008 <__data_start__+8>:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x7ff7b25f3010 <__data_start__+16>:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x7ff7b25f3018 <__data_start__+24>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x7ff7b25f3020 <__data_start__+32>:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x7ff7b25f3028 <__data_start__+40>:    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ecx` into `edx`. The number is 4096 (in hex `0x1000`). Before, `edx` held `0x79ded0`. That old number is gone now. `ecx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x79ded0` and is now `0x1000`. `rip` was `0x7ff7b25f1454` and is now `0x7ff7b25f1456`. The instruction is 2 bytes long (`89 ca`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 34, line 51: `xor ecx, ecx`

*place 1: any address is good*

```text
(gdb) x/i $rip
=> 0x7ff7b25f1456 <Get_Pages.Get_Pages_Push_Registers+6>:    xor    ecx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7b25f7170     140701826249072        r8  0x7a6d60           8023392              * rip    0x7ff7b25f1458     <Get_Pages.Get_Page…
  rbx 0x7ff7b25f7040     140701826248768        r9  0x7a2dd8           8007128              * eflags 0x246              [ PF ZF IF ]
* rcx 0x0                0                      r10 0xf4b9d9b5fba8     269079058709416        cs     0x33               51
  rdx 0x1000             4096                   r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x79ded0           7986896                es     0x2b               43
  rbp 0x7ff7b25f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x79de50           7986768                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b25f7040    0x00007ff7b25f1493
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/43xb 0x7ff7b25f3000
0x7ff7b25f3000 <__data_start__>:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x7ff7b25f3008 <__data_start__+8>:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x7ff7b25f3010 <__data_start__+16>:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x7ff7b25f3018 <__data_start__+24>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x7ff7b25f3020 <__data_start__+32>:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x7ff7b25f3028 <__data_start__+40>:    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ecx`. Before, it held 4096 (in hex `0x1000`).
- **Registers:**  `rcx` was `0x1000` and is now `0x0`. `rip` was `0x7ff7b25f1456` and is now `0x7ff7b25f1458`. The instruction is 2 bytes long (`31 c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 34, line 52: `mov r8d, RESERVE_COMMIT`

*place 3: what to do*

```text
(gdb) x/i $rip
=> 0x7ff7b25f1458 <Get_Pages.Get_Pages_Push_Registers+8>:    mov    r8d,0x3000
(gdb) stepi
(gdb) info registers
  rax 0x7ff7b25f7170     140701826249072      * r8  0x3000             12288                * rip    0x7ff7b25f145e     <Get_Pages.Get_Page…
  rbx 0x7ff7b25f7040     140701826248768        r9  0x7a2dd8           8007128                eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0xf4b9d9b5fba8     269079058709416        cs     0x33               51
  rdx 0x1000             4096                   r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x79ded0           7986896                es     0x2b               43
  rbp 0x7ff7b25f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x79de50           7986768                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b25f7040    0x00007ff7b25f1493
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/43xb 0x7ff7b25f3000
0x7ff7b25f3000 <__data_start__>:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x7ff7b25f3008 <__data_start__+8>:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x7ff7b25f3010 <__data_start__+16>:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x7ff7b25f3018 <__data_start__+24>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x7ff7b25f3020 <__data_start__+32>:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x7ff7b25f3028 <__data_start__+40>:    0x64    0x0a    0x00
```

- **What:** It puts the number 12288 (in hex `0x3000`) into `r8d`. That fills 4 bytes. Before, `r8d` held `0x7a6d60`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7a6d60` and is now `0x3000`. `rip` was `0x7ff7b25f1458` and is now `0x7ff7b25f145e`. The instruction is 6 bytes long (`41 b8 00 30 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 34, line 53: `mov r9d, READ_WRITE`

*place 4: what is allowed*

```text
(gdb) x/i $rip
=> 0x7ff7b25f145e <Get_Pages.Get_Pages_Push_Registers+14>:    mov    r9d,0x4
(gdb) stepi
(gdb) info registers
  rax 0x7ff7b25f7170     140701826249072        r8  0x3000             12288                * rip    0x7ff7b25f1464     <Get_Pages.Get_Page…
  rbx 0x7ff7b25f7040     140701826248768      * r9  0x4                4                      eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0xf4b9d9b5fba8     269079058709416        cs     0x33               51
  rdx 0x1000             4096                   r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x79ded0           7986896                es     0x2b               43
  rbp 0x7ff7b25f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x79de50           7986768                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b25f7040    0x00007ff7b25f1493
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/43xb 0x7ff7b25f3000
0x7ff7b25f3000 <__data_start__>:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x7ff7b25f3008 <__data_start__+8>:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x7ff7b25f3010 <__data_start__+16>:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x7ff7b25f3018 <__data_start__+24>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x7ff7b25f3020 <__data_start__+32>:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x7ff7b25f3028 <__data_start__+40>:    0x64    0x0a    0x00
```

- **What:** It puts the number `4` into `r9d`. That fills 4 bytes. Before, `r9d` held `0x7a2dd8`. That old number is gone now. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x7a2dd8` and is now `0x4`. `rip` was `0x7ff7b25f145e` and is now `0x7ff7b25f1464`. The instruction is 6 bytes long (`41 b9 04 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 34, line 54: `call VirtualAlloc`

*ask Windows*

```text
(gdb) x/i $rip
=> 0x7ff7b25f1464 <Get_Pages.Get_Pages_Push_Registers+20>:    call   0x7ff7b25f2898 <VirtualAlloc>
(gdb) nexti
(gdb) info registers
* rax 0x190000           1638400              * r8  0x5ffde8           6290920              * rip    0x7ff7b25f1469     <Get_Pages.Get_Page…
  rbx 0x7ff7b25f7040     140701826248768      * r9  0x0                0                    * eflags 0x206              [ PF IF ]
* rcx 0x7ffd189766f4     140725016028916      * r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x79ded0           7986896                es     0x2b               43
  rbp 0x7ff7b25f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x79de50           7986768                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000190000    0x0000000000001000
0x5ffe40:    0x000000000000003d    0x00007ffd15f29327
0x5ffe50:    0x00007ff7b25f7040    0x00007ff7b25f1493
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/43xb 0x7ff7b25f3000
0x7ff7b25f3000 <__data_start__>:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x7ff7b25f3008 <__data_start__+8>:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x7ff7b25f3010 <__data_start__+16>:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x7ff7b25f3018 <__data_start__+24>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x7ff7b25f3020 <__data_start__+32>:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x7ff7b25f3028 <__data_start__+40>:    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `VirtualAlloc`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 1638400 (in hex `0x190000`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff7b25f7170` and is now `0x190000`. `rcx` was `0x0` and is now `0x7ffd189766f4`. `rdx` was `0x1000` and is now `0x0`. `r8` was `0x3000` and is now `0x5ffde8`. `r9` was `0x4` and is now `0x0`. `r10` was `0xf4b9d9b5fba8` and is now `0x0`. `r11` was `0x5ffe88` and is now `0x246`. `rip` was `0x7ff7b25f1464` and is now `0x7ff7b25f1469`. The instruction is 5 bytes long (`e8 2f 14 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 11 of 34, line 56: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b25f1469 <Get_Pages.Get_Pages_Pop_Registers>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x190000           1638400                r8  0x5ffde8           6290920              * rip    0x7ff7b25f146d     <Get_Pages.Get_Page…
  rbx 0x7ff7b25f7040     140701826248768        r9  0x0                0                    * eflags 0x202              [ IF ]
  rcx 0x7ffd189766f4     140725016028916        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x79ded0           7986896                es     0x2b               43
  rbp 0x7ff7b25f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x79de50           7986768                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7b25f1493    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7b25f7040    0x00007ff7b25f7040
0x5ffe88:    0x00007ff7b25f10c9    0x00007ff700000002
(gdb) x/43xb 0x7ff7b25f3000
0x7ff7b25f3000 <__data_start__>:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x7ff7b25f3008 <__data_start__+8>:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x7ff7b25f3010 <__data_start__+16>:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x7ff7b25f3018 <__data_start__+24>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x7ff7b25f3020 <__data_start__+32>:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x7ff7b25f3028 <__data_start__+40>:    0x64    0x0a    0x00
```

- **What:** `rsp` held 6290992 (in hex `0x5ffe30`). The processor calculates 6290992 + 40 = 6291032 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe30` and is now `0x5ffe58`. `rip` was `0x7ff7b25f1469` and is now `0x7ff7b25f146d`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 12 of 34, line 57: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7b25f146d <Get_Pages.Get_Pages_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x190000           1638400                r8  0x5ffde8           6290920              * rip    0x7ff7b25f1493     <main+15>
  rbx 0x7ff7b25f7040     140701826248768        r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ffd189766f4     140725016028916        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x79ded0           7986896                es     0x2b               43
  rbp 0x7ff7b25f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x79de50           7986768                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7b25f7040
0x5ffe80:    0x00007ff7b25f7040    0x00007ff7b25f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/43xb 0x7ff7b25f3000
0x7ff7b25f3000 <__data_start__>:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x7ff7b25f3008 <__data_start__+8>:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x7ff7b25f3010 <__data_start__+16>:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x7ff7b25f3018 <__data_start__+24>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x7ff7b25f3020 <__data_start__+32>:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x7ff7b25f3028 <__data_start__+40>:    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7b25f1493`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff7b25f146d` and is now `0x7ff7b25f1493`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `93 14 5f b2 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 13 of 34, line 92: `mov rbx, rax`

*keep the address*

```text
(gdb) x/i $rip
=> 0x7ff7b25f1493 <main+15>:    mov    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x190000           1638400                r8  0x5ffde8           6290920              * rip    0x7ff7b25f1496     <main+18>
* rbx 0x190000           1638400                r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ffd189766f4     140725016028916        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x79ded0           7986896                es     0x2b               43
  rbp 0x7ff7b25f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x79de50           7986768                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7b25f7040
0x5ffe80:    0x00007ff7b25f7040    0x00007ff7b25f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/43xb 0x7ff7b25f3000
0x7ff7b25f3000 <__data_start__>:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x7ff7b25f3008 <__data_start__+8>:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x7ff7b25f3010 <__data_start__+16>:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x7ff7b25f3018 <__data_start__+24>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x7ff7b25f3020 <__data_start__+32>:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x7ff7b25f3028 <__data_start__+40>:    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rax` into `rbx`. The number is 1638400 (in hex `0x190000`). Before, `rbx` held `0x7ff7b25f7040`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x7ff7b25f7040` and is now `0x190000`. `rip` was `0x7ff7b25f1493` and is now `0x7ff7b25f1496`. The instruction is 3 bytes long (`48 89 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 34, line 93: `mov dword [rbx], 42`

*use the first four bytes*

```text
(gdb) x/i $rip
=> 0x7ff7b25f1496 <main+18>:    mov    DWORD PTR [rbx],0x2a
(gdb) x/4xb 0x190000
0x190000:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x190000           1638400                r8  0x5ffde8           6290920              * rip    0x7ff7b25f149c     <main+24>
  rbx 0x190000           1638400                r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ffd189766f4     140725016028916        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x79ded0           7986896                es     0x2b               43
  rbp 0x7ff7b25f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x79de50           7986768                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7b25f7040
0x5ffe80:    0x00007ff7b25f7040    0x00007ff7b25f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x190000
0x190000:    0x2a    0x00    0x00    0x00
(gdb) x/43xb 0x7ff7b25f3000
0x7ff7b25f3000 <__data_start__>:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x7ff7b25f3008 <__data_start__+8>:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x7ff7b25f3010 <__data_start__+16>:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x7ff7b25f3018 <__data_start__+24>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x7ff7b25f3020 <__data_start__+32>:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x7ff7b25f3028 <__data_start__+40>:    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds 1638400 (in hex `0x190000`). That is the address: `0x190000`. It puts the number 42 (in hex `0x2a`) into the memory at `[rbx]`. That fills 4 bytes. Before, the memory at `[rbx]` held `0`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff7b25f1496` and is now `0x7ff7b25f149c`. The instruction is 6 bytes long (`c7 03 2a 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x190000` were `00 00 00 00` and are now `2a 00 00 00`. The lowest byte stands first. As a number that is 42 (in hex `0x2a`).

#### Step 15 of 34, line 94: `mov dword [rbx+PAGE-4], 99`

*use the last four bytes*

```text
(gdb) x/i $rip
=> 0x7ff7b25f149c <main+24>:    mov    DWORD PTR [rbx+0xffc],0x63
(gdb) x/4xb 0x190ffc
0x190ffc:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x190000           1638400                r8  0x5ffde8           6290920              * rip    0x7ff7b25f14a6     <main+34>
  rbx 0x190000           1638400                r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ffd189766f4     140725016028916        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x79ded0           7986896                es     0x2b               43
  rbp 0x7ff7b25f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x79de50           7986768                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7b25f7040
0x5ffe80:    0x00007ff7b25f7040    0x00007ff7b25f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x190ffc
0x190ffc:    0x63    0x00    0x00    0x00
(gdb) x/43xb 0x7ff7b25f3000
0x7ff7b25f3000 <__data_start__>:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x7ff7b25f3008 <__data_start__+8>:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x7ff7b25f3010 <__data_start__+16>:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x7ff7b25f3018 <__data_start__+24>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x7ff7b25f3020 <__data_start__+32>:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x7ff7b25f3028 <__data_start__+40>:    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds 1638400 (in hex `0x190000`). It calculates `rbx+0xffc` and gets `0x190ffc`. It puts the number 99 (in hex `0x63`) into the memory at `[rbx+PAGE-4]`. That fills 4 bytes. Before, the memory at `[rbx+PAGE-4]` held `0`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff7b25f149c` and is now `0x7ff7b25f14a6`. The instruction is 10 bytes long (`c7 83 fc 0f 00 00 63 00 00 00`), so the next one begins 10 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x190ffc` were `00 00 00 00` and are now `63 00 00 00`. The lowest byte stands first. As a number that is 99 (in hex `0x63`).

#### Step 16 of 34, line 95: `mov r9d, ebx`

*load the lower half of it*

```text
(gdb) x/i $rip
=> 0x7ff7b25f14a6 <main+34>:    mov    r9d,ebx
(gdb) stepi
(gdb) info registers
  rax 0x190000           1638400                r8  0x5ffde8           6290920              * rip    0x7ff7b25f14a9     <main+37>
  rbx 0x190000           1638400              * r9  0x190000           1638400                eflags 0x202              [ IF ]
  rcx 0x7ffd189766f4     140725016028916        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x79ded0           7986896                es     0x2b               43
  rbp 0x7ff7b25f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x79de50           7986768                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7b25f7040
0x5ffe80:    0x00007ff7b25f7040    0x00007ff7b25f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/43xb 0x7ff7b25f3000
0x7ff7b25f3000 <__data_start__>:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x7ff7b25f3008 <__data_start__+8>:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x7ff7b25f3010 <__data_start__+16>:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x7ff7b25f3018 <__data_start__+24>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x7ff7b25f3020 <__data_start__+32>:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x7ff7b25f3028 <__data_start__+40>:    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `r9d`. The number is 1638400 (in hex `0x190000`). Before, `r9d` held `0`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x0` and is now `0x190000`. `rip` was `0x7ff7b25f14a6` and is now `0x7ff7b25f14a9`. The instruction is 3 bytes long (`41 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 34, line 96: `and r9d, PAGE-1`

*keep the lowest 12 bits*

```text
(gdb) x/i $rip
=> 0x7ff7b25f14a9 <main+37>:    and    r9d,0xfff
(gdb) stepi
(gdb) info registers
  rax 0x190000           1638400                r8  0x5ffde8           6290920              * rip    0x7ff7b25f14b0     <main+44>
  rbx 0x190000           1638400              * r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x7ffd189766f4     140725016028916        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x79ded0           7986896                es     0x2b               43
  rbp 0x7ff7b25f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x79de50           7986768                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7b25f7040
0x5ffe80:    0x00007ff7b25f7040    0x00007ff7b25f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/43xb 0x7ff7b25f3000
0x7ff7b25f3000 <__data_start__>:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x7ff7b25f3008 <__data_start__+8>:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x7ff7b25f3010 <__data_start__+16>:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x7ff7b25f3018 <__data_start__+24>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x7ff7b25f3020 <__data_start__+32>:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x7ff7b25f3028 <__data_start__+40>:    0x64    0x0a    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0001 1001 0000 0000 0000 0000 first0000 0000 0000 0000 0000 1111 1111 1111 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `r9` was `0x190000` and is now `0x0`. `rip` was `0x7ff7b25f14a9` and is now `0x7ff7b25f14b0`. The instruction is 7 bytes long (`41 81 e1 ff 0f 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 34, line 97: `mov edx, [rbx]`

*load the first number*

```text
(gdb) x/i $rip
=> 0x7ff7b25f14b0 <main+44>:    mov    edx,DWORD PTR [rbx]
(gdb) x/4xb 0x190000
0x190000:    0x2a    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x190000           1638400                r8  0x5ffde8           6290920              * rip    0x7ff7b25f14b2     <main+46>
  rbx 0x190000           1638400                r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x7ffd189766f4     140725016028916        r10 0x0                0                      cs     0x33               51
* rdx 0x2a               42                     r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x79ded0           7986896                es     0x2b               43
  rbp 0x7ff7b25f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x79de50           7986768                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7b25f7040
0x5ffe80:    0x00007ff7b25f7040    0x00007ff7b25f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x190000
0x190000:    0x2a    0x00    0x00    0x00
(gdb) x/43xb 0x7ff7b25f3000
0x7ff7b25f3000 <__data_start__>:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x7ff7b25f3008 <__data_start__+8>:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x7ff7b25f3010 <__data_start__+16>:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x7ff7b25f3018 <__data_start__+24>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x7ff7b25f3020 <__data_start__+32>:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x7ff7b25f3028 <__data_start__+40>:    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds 1638400 (in hex `0x190000`). That is the address: `0x190000`. It copies 4 bytes from the memory at `[rbx]` into `edx`. The number is 42 (in hex `0x2a`). Before, `edx` held `0`. That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x2a`. `rip` was `0x7ff7b25f14b0` and is now `0x7ff7b25f14b2`. The instruction is 2 bytes long (`8b 13`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x190000`: `2a 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 42 (in hex `0x2a`).

#### Step 19 of 34, line 98: `mov r8d, [rbx+PAGE-4]`

*load the last number*

```text
(gdb) x/i $rip
=> 0x7ff7b25f14b2 <main+46>:    mov    r8d,DWORD PTR [rbx+0xffc]
(gdb) x/4xb 0x190ffc
0x190ffc:    0x63    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x190000           1638400              * r8  0x63               99                   * rip    0x7ff7b25f14b9     <main+53>
  rbx 0x190000           1638400                r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x7ffd189766f4     140725016028916        r10 0x0                0                      cs     0x33               51
  rdx 0x2a               42                     r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x79ded0           7986896                es     0x2b               43
  rbp 0x7ff7b25f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x79de50           7986768                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7b25f7040
0x5ffe80:    0x00007ff7b25f7040    0x00007ff7b25f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/4xb 0x190ffc
0x190ffc:    0x63    0x00    0x00    0x00
(gdb) x/43xb 0x7ff7b25f3000
0x7ff7b25f3000 <__data_start__>:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x7ff7b25f3008 <__data_start__+8>:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x7ff7b25f3010 <__data_start__+16>:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x7ff7b25f3018 <__data_start__+24>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x7ff7b25f3020 <__data_start__+32>:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x7ff7b25f3028 <__data_start__+40>:    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds 1638400 (in hex `0x190000`). It calculates `rbx+0xffc` and gets `0x190ffc`. It copies 4 bytes from the memory at `[rbx+PAGE-4]` into `r8d`. The number is 99 (in hex `0x63`). Before, `r8d` held `0x5ffde8`. That old number is gone now. The memory at `[rbx+PAGE-4]` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x5ffde8` and is now `0x63`. `rip` was `0x7ff7b25f14b2` and is now `0x7ff7b25f14b9`. The instruction is 7 bytes long (`44 8b 83 fc 0f 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x190ffc`: `63 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 99 (in hex `0x63`).

#### Step 20 of 34, line 99: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7b25f14b9 <main+53>:    lea    rcx,[rip+0x1b40]        # 0x7ff7b25f3000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x190000           1638400                r8  0x63               99                   * rip    0x7ff7b25f14c0     <main+60>
  rbx 0x190000           1638400                r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
* rcx 0x7ff7b25f3000     140701826232320        r10 0x0                0                      cs     0x33               51
  rdx 0x2a               42                     r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x79ded0           7986896                es     0x2b               43
  rbp 0x7ff7b25f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x79de50           7986768                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7b25f7040
0x5ffe80:    0x00007ff7b25f7040    0x00007ff7b25f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/43xb 0x7ff7b25f3000
0x7ff7b25f3000 <__data_start__>:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x7ff7b25f3008 <__data_start__+8>:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x7ff7b25f3010 <__data_start__+16>:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x7ff7b25f3018 <__data_start__+24>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x7ff7b25f3020 <__data_start__+32>:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x7ff7b25f3028 <__data_start__+40>:    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7b25f3000` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x7ffd189766f4` and is now `0x7ff7b25f3000`. `rip` was `0x7ff7b25f14b9` and is now `0x7ff7b25f14c0`. The instruction is 7 bytes long (`48 8d 0d 40 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 34, line 100: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7b25f14c0 <main+60>:    call   0x7ff7b25f2620 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x29               41                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b25f14c5     <main+65>
  rbx 0x190000           1638400              * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x79ded0           7986896                es     0x2b               43
  rbp 0x7ff7b25f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x79de50           7986768                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000002a
0x5ffe70:    0x0000000000000063    0x0000000000000000
0x5ffe80:    0x00007ff7b25f7040    0x00007ff7b25f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/43xb 0x7ff7b25f3000
0x7ff7b25f3000 <__data_start__>:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x7ff7b25f3008 <__data_start__+8>:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x7ff7b25f3010 <__data_start__+16>:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x7ff7b25f3018 <__data_start__+24>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x7ff7b25f3020 <__data_start__+32>:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x7ff7b25f3028 <__data_start__+40>:    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 41 (in hex `0x29`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x190000` and is now `0x29`. `rcx` was `0x7ff7b25f3000` and is now `0x5ffdb0`. `rdx` was `0x2a` and is now `0x10000`. `r8` was `0x63` and is now `0x7ffffffffffffffc`. `r9` was `0x0` and is now `0x2042`. `r10` was `0x0` and is now `0x5ffa7f`. `r11` was `0x246` and is now `0x5ffcb0`. `rip` was `0x7ff7b25f14c0` and is now `0x7ff7b25f14c5`. The instruction is 5 bytes long (`e8 5b 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 22 of 34, line 101: `mov rcx, rbx`

*load the address*

```text
(gdb) x/i $rip
=> 0x7ff7b25f14c5 <main+65>:    mov    rcx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x29               41                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b25f14c8     <main+68>
  rbx 0x190000           1638400                r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x190000           1638400                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x79ded0           7986896                es     0x2b               43
  rbp 0x7ff7b25f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x79de50           7986768                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000002a
0x5ffe70:    0x0000000000000063    0x0000000000000000
0x5ffe80:    0x00007ff7b25f7040    0x00007ff7b25f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/43xb 0x7ff7b25f3000
0x7ff7b25f3000 <__data_start__>:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x7ff7b25f3008 <__data_start__+8>:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x7ff7b25f3010 <__data_start__+16>:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x7ff7b25f3018 <__data_start__+24>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x7ff7b25f3020 <__data_start__+32>:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x7ff7b25f3028 <__data_start__+40>:    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rcx`. The number is 1638400 (in hex `0x190000`). Before, `rcx` held `0x5ffdb0`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x190000`. `rip` was `0x7ff7b25f14c5` and is now `0x7ff7b25f14c8`. The instruction is 3 bytes long (`48 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 34, line 102: `mov edx, PAGE`

*load the size*

```text
(gdb) x/i $rip
=> 0x7ff7b25f14c8 <main+68>:    mov    edx,0x1000
(gdb) stepi
(gdb) info registers
  rax 0x29               41                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b25f14cd     <main+73>
  rbx 0x190000           1638400                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x190000           1638400                r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x1000             4096                   r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x79ded0           7986896                es     0x2b               43
  rbp 0x7ff7b25f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x79de50           7986768                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000002a
0x5ffe70:    0x0000000000000063    0x0000000000000000
0x5ffe80:    0x00007ff7b25f7040    0x00007ff7b25f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/43xb 0x7ff7b25f3000
0x7ff7b25f3000 <__data_start__>:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x7ff7b25f3008 <__data_start__+8>:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x7ff7b25f3010 <__data_start__+16>:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x7ff7b25f3018 <__data_start__+24>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x7ff7b25f3020 <__data_start__+32>:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x7ff7b25f3028 <__data_start__+40>:    0x64    0x0a    0x00
```

- **What:** It puts the number 4096 (in hex `0x1000`) into `edx`. That fills 4 bytes. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x1000`. `rip` was `0x7ff7b25f14c8` and is now `0x7ff7b25f14cd`. The instruction is 5 bytes long (`ba 00 10 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 34, line 103: `call Free_Pages`

*give it back*

```text
(gdb) x/i $rip
=> 0x7ff7b25f14cd <main+73>:    call   0x7ff7b25f146e <Free_Pages.Free_Pages_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x29               41                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b25f146e     <Free_Pages.Free_Pa…
  rbx 0x190000           1638400                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x190000           1638400                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x1000             4096                   r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x79ded0           7986896                es     0x2b               43
  rbp 0x7ff7b25f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x79de50           7986768                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7b25f14d2    0x00007ffd15fe9e20
0x5ffe68:    0x000000000000002a    0x0000000000000063
0x5ffe78:    0x0000000000000000    0x00007ff7b25f7040
0x5ffe88:    0x00007ff7b25f10c9    0x00007ff700000002
(gdb) x/43xb 0x7ff7b25f3000
0x7ff7b25f3000 <__data_start__>:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x7ff7b25f3008 <__data_start__+8>:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x7ff7b25f3010 <__data_start__+16>:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x7ff7b25f3018 <__data_start__+24>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x7ff7b25f3020 <__data_start__+32>:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x7ff7b25f3028 <__data_start__+40>:    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7b25f14d2`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Free_Pages`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff7b25f14cd` and is now `0x7ff7b25f146e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `d2 14 5f b2 f7 7f 00 00`. As a number that is `0x7ff7b25f14d2`.

#### Step 25 of 34, line 70: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b25f146e <Free_Pages.Free_Pages_Push_Registers>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x29               41                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b25f1472     <Free_Pages.Free_Pa…
  rbx 0x190000           1638400                r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x190000           1638400                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x1000             4096                   r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x79ded0           7986896                es     0x2b               43
  rbp 0x7ff7b25f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe30           0x5ffe30               r15 0x79de50           7986768                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000190000    0x00000000005ffe68
0x5ffe40:    0x0000000000190000    0x0000000000000001
0x5ffe50:    0x000000000000003d    0x00007ff7b25f14d2
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000002a
(gdb) x/43xb 0x7ff7b25f3000
0x7ff7b25f3000 <__data_start__>:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x7ff7b25f3008 <__data_start__+8>:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x7ff7b25f3010 <__data_start__+16>:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x7ff7b25f3018 <__data_start__+24>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x7ff7b25f3020 <__data_start__+32>:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x7ff7b25f3028 <__data_start__+40>:    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291032 (in hex `0x5ffe58`). The processor calculates 6291032 − 40 = 6290992 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe30`. `rip` was `0x7ff7b25f146e` and is now `0x7ff7b25f1472`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 26 of 34, line 71: `xor edx, edx`

*place 2: 0 means everything*

```text
(gdb) x/i $rip
=> 0x7ff7b25f1472 <Free_Pages.Free_Pages_Push_Registers+4>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x29               41                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b25f1474     <Free_Pages.Free_Pa…
  rbx 0x190000           1638400                r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x190000           1638400                r10 0x5ffa7f           6290047                cs     0x33               51
* rdx 0x0                0                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x79ded0           7986896                es     0x2b               43
  rbp 0x7ff7b25f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x79de50           7986768                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000190000    0x00000000005ffe68
0x5ffe40:    0x0000000000190000    0x0000000000000001
0x5ffe50:    0x000000000000003d    0x00007ff7b25f14d2
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000002a
(gdb) x/43xb 0x7ff7b25f3000
0x7ff7b25f3000 <__data_start__>:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x7ff7b25f3008 <__data_start__+8>:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x7ff7b25f3010 <__data_start__+16>:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x7ff7b25f3018 <__data_start__+24>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x7ff7b25f3020 <__data_start__+32>:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x7ff7b25f3028 <__data_start__+40>:    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held 4096 (in hex `0x1000`).
- **Registers:**  `rdx` was `0x1000` and is now `0x0`. `rip` was `0x7ff7b25f1472` and is now `0x7ff7b25f1474`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 34, line 72: `mov r8d, RELEASE`

*place 3: what to do*

```text
(gdb) x/i $rip
=> 0x7ff7b25f1474 <Free_Pages.Free_Pages_Push_Registers+6>:    mov    r8d,0x8000
(gdb) stepi
(gdb) info registers
  rax 0x29               41                   * r8  0x8000             32768                * rip    0x7ff7b25f147a     <Free_Pages.Free_Pa…
  rbx 0x190000           1638400                r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x190000           1638400                r10 0x5ffa7f           6290047                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x79ded0           7986896                es     0x2b               43
  rbp 0x7ff7b25f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x79de50           7986768                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000190000    0x00000000005ffe68
0x5ffe40:    0x0000000000190000    0x0000000000000001
0x5ffe50:    0x000000000000003d    0x00007ff7b25f14d2
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000002a
(gdb) x/43xb 0x7ff7b25f3000
0x7ff7b25f3000 <__data_start__>:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x7ff7b25f3008 <__data_start__+8>:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x7ff7b25f3010 <__data_start__+16>:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x7ff7b25f3018 <__data_start__+24>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x7ff7b25f3020 <__data_start__+32>:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x7ff7b25f3028 <__data_start__+40>:    0x64    0x0a    0x00
```

- **What:** It puts the number 32768 (in hex `0x8000`) into `r8d`. That fills 4 bytes. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x8000`. `rip` was `0x7ff7b25f1474` and is now `0x7ff7b25f147a`. The instruction is 6 bytes long (`41 b8 00 80 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 34, line 73: `call VirtualFree`

*tell Windows*

```text
(gdb) x/i $rip
=> 0x7ff7b25f147a <Free_Pages.Free_Pages_Push_Registers+12>:    call   0x7ff7b25f2890 <VirtualFree>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x5ffdf8           6290936              * rip    0x7ff7b25f147f     <Free_Pages.Free_Pa…
  rbx 0x190000           1638400              * r9  0x0                0                    * eflags 0x202              [ IF ]
* rcx 0x7ffd189767b4     140725016029108      * r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x79ded0           7986896                es     0x2b               43
  rbp 0x7ff7b25f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x79de50           7986768                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000001000    0x0000000000190000
0x5ffe40:    0x0000000000190000    0x0000000000000001
0x5ffe50:    0x000000000000003d    0x00007ff7b25f14d2
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000002a
(gdb) x/43xb 0x7ff7b25f3000
0x7ff7b25f3000 <__data_start__>:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x7ff7b25f3008 <__data_start__+8>:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x7ff7b25f3010 <__data_start__+16>:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x7ff7b25f3018 <__data_start__+24>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x7ff7b25f3020 <__data_start__+32>:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x7ff7b25f3028 <__data_start__+40>:    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `VirtualFree`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x29` and is now `0x1`. `rcx` was `0x190000` and is now `0x7ffd189767b4`. `r8` was `0x8000` and is now `0x5ffdf8`. `r9` was `0x2042` and is now `0x0`. `r10` was `0x5ffa7f` and is now `0x0`. `r11` was `0x5ffcb0` and is now `0x246`. `rip` was `0x7ff7b25f147a` and is now `0x7ff7b25f147f`. The instruction is 5 bytes long (`e8 11 14 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 29 of 34, line 75: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b25f147f <Free_Pages.Free_Pages_Pop_Registers>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffdf8           6290936              * rip    0x7ff7b25f1483     <Free_Pages.Free_Pa…
  rbx 0x190000           1638400                r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ffd189767b4     140725016029108        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x79ded0           7986896                es     0x2b               43
  rbp 0x7ff7b25f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x79de50           7986768                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7b25f14d2    0x00007ffd15fe9e20
0x5ffe68:    0x000000000000002a    0x0000000000000063
0x5ffe78:    0x0000000000000000    0x00007ff7b25f7040
0x5ffe88:    0x00007ff7b25f10c9    0x00007ff700000002
(gdb) x/43xb 0x7ff7b25f3000
0x7ff7b25f3000 <__data_start__>:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x7ff7b25f3008 <__data_start__+8>:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x7ff7b25f3010 <__data_start__+16>:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x7ff7b25f3018 <__data_start__+24>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x7ff7b25f3020 <__data_start__+32>:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x7ff7b25f3028 <__data_start__+40>:    0x64    0x0a    0x00
```

- **What:** `rsp` held 6290992 (in hex `0x5ffe30`). The processor calculates 6290992 + 40 = 6291032 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe30` and is now `0x5ffe58`. `rip` was `0x7ff7b25f147f` and is now `0x7ff7b25f1483`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 30 of 34, line 76: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7b25f1483 <Free_Pages.Free_Pages_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffdf8           6290936              * rip    0x7ff7b25f14d2     <main.main_Pop_Regi…
  rbx 0x190000           1638400                r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ffd189767b4     140725016029108        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x79ded0           7986896                es     0x2b               43
  rbp 0x7ff7b25f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x79de50           7986768                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000002a
0x5ffe70:    0x0000000000000063    0x0000000000000000
0x5ffe80:    0x00007ff7b25f7040    0x00007ff7b25f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/43xb 0x7ff7b25f3000
0x7ff7b25f3000 <__data_start__>:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x7ff7b25f3008 <__data_start__+8>:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x7ff7b25f3010 <__data_start__+16>:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x7ff7b25f3018 <__data_start__+24>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x7ff7b25f3020 <__data_start__+32>:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x7ff7b25f3028 <__data_start__+40>:    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7b25f14d2`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff7b25f1483` and is now `0x7ff7b25f14d2`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `d2 14 5f b2 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 31 of 34, line 105: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff7b25f14d2 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x5ffdf8           6290936              * rip    0x7ff7b25f14d4     <main.main_Pop_Regi…
  rbx 0x190000           1638400                r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x7ffd189767b4     140725016029108        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x79ded0           7986896                es     0x2b               43
  rbp 0x7ff7b25f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x79de50           7986768                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000002a
0x5ffe70:    0x0000000000000063    0x0000000000000000
0x5ffe80:    0x00007ff7b25f7040    0x00007ff7b25f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/43xb 0x7ff7b25f3000
0x7ff7b25f3000 <__data_start__>:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x7ff7b25f3008 <__data_start__+8>:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x7ff7b25f3010 <__data_start__+16>:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x7ff7b25f3018 <__data_start__+24>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x7ff7b25f3020 <__data_start__+32>:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x7ff7b25f3028 <__data_start__+40>:    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `1`.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x7ff7b25f14d2` and is now `0x7ff7b25f14d4`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 34, line 106: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b25f14d4 <main.main_Pop_Registers+2>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x5ffdf8           6290936              * rip    0x7ff7b25f14d8     <main.main_Pop_Regi…
  rbx 0x190000           1638400                r9  0x0                0                    * eflags 0x202              [ IF ]
  rcx 0x7ffd189767b4     140725016029108        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x79ded0           7986896                es     0x2b               43
  rbp 0x7ff7b25f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x79de50           7986768                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff7b25f7040    0x00007ff7b25f10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7b25f14e0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/43xb 0x7ff7b25f3000
0x7ff7b25f3000 <__data_start__>:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x7ff7b25f3008 <__data_start__+8>:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x7ff7b25f3010 <__data_start__+16>:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x7ff7b25f3018 <__data_start__+24>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x7ff7b25f3020 <__data_start__+32>:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x7ff7b25f3028 <__data_start__+40>:    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291040 (in hex `0x5ffe60`). The processor calculates 6291040 + 32 = 6291072 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe80`. `rip` was `0x7ff7b25f14d4` and is now `0x7ff7b25f14d8`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 33 of 34, line 107: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7b25f14d8 <main.main_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x5ffdf8           6290936              * rip    0x7ff7b25f14d9     <main.main_Pop_Regi…
* rbx 0x7ff7b25f7040     140701826248768        r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ffd189767b4     140725016029108        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x79ded0           7986896                es     0x2b               43
  rbp 0x7ff7b25f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x79de50           7986768                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7b25f10c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7b25f14e0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/43xb 0x7ff7b25f3000
0x7ff7b25f3000 <__data_start__>:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x7ff7b25f3008 <__data_start__+8>:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x7ff7b25f3010 <__data_start__+16>:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x7ff7b25f3018 <__data_start__+24>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x7ff7b25f3020 <__data_start__+32>:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x7ff7b25f3028 <__data_start__+40>:    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff7b25f7040`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0x190000` and is now `0x7ff7b25f7040`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff7b25f14d8` and is now `0x7ff7b25f14d9`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `40 70 5f b2 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 34 of 34, line 108: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff7b25f14d9 <main.main_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x5ffdf8           6290936              * rip    0x7ff7b25f10c9     <__tmainCRTStartup+…
  rbx 0x7ff7b25f7040     140701826248768        r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ffd189767b4     140725016029108        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x79ded0           7986896                es     0x2b               43
  rbp 0x7ff7b25f7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x79de50           7986768                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7b25f14e0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/43xb 0x7ff7b25f3000
0x7ff7b25f3000 <__data_start__>:    0x66    0x69    0x72    0x73    0x74    0x20    0x25    0x64
0x7ff7b25f3008 <__data_start__+8>:    0x2c    0x20    0x6c    0x61    0x73    0x74    0x20    0x25
0x7ff7b25f3010 <__data_start__+16>:    0x64    0x2c    0x20    0x72    0x65    0x73    0x74    0x20
0x7ff7b25f3018 <__data_start__+24>:    0x6f    0x66    0x20    0x74    0x68    0x65    0x20    0x61
0x7ff7b25f3020 <__data_start__+32>:    0x64    0x64    0x72    0x65    0x73    0x73    0x20    0x25
0x7ff7b25f3028 <__data_start__+40>:    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7b25f10c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff7b25f14d9` and is now `0x7ff7b25f10c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 5f b2 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `readonly.asm`: the source code

```nasm
;
; FILE: readonly.asm
;
; DESCRIPTION:
; Writes into a page that may only be read.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen
extern VirtualAlloc                                             ; gives pages of memory
extern VirtualProtect                                           ; changes what is allowed

global main                                                     ; let the linker see main

PAGE                          equ 4096                          ; bytes of one page
RESERVE_COMMIT                equ 0x3000                        ; take addresses and memory at once
READ_ONLY                     equ 0x02                          ; only reading is allowed
READ_WRITE                    equ 0x04                          ; reading and writing are allowed

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "The number is %d.", 10, 0                          ; line that never appears

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Old_Rights:
  resd      1                                                   ; what was allowed before

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Asks the system for memory.
;
; @details The memory is empty: every byte is 0.
;
; @param   ecx  how many bytes
; @retval  rax  address of the first page
;
Get_Pages:
.Get_Pages_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       edx, ecx                                            ; place 2: how many bytes
  xor       ecx, ecx                                            ; place 1: any address is good
  mov       r8d, RESERVE_COMMIT                                 ; place 3: what to do
  mov       r9d, READ_WRITE                                     ; place 4: what is allowed
  call      VirtualAlloc                                        ; ask Windows
.Get_Pages_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Changes what is allowed with one page.
;
; @details From now on the processor checks every access.
;
; @param   rcx  address of the page
; @param   edx  what is allowed
; @retval  None
;
Set_Rights:
.Set_Rights_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       r8d, edx                                            ; place 3: what is allowed
  mov       edx, PAGE                                           ; place 2: how many bytes
  lea       r9, [Old_Rights]                                    ; place 4: room for the old rights
  call      VirtualProtect                                      ; tell Windows
.Set_Rights_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Crashes on purpose.
;
; @details Reading works, writing does not.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ecx, PAGE                                           ; load the size of one page
  call      Get_Pages                                           ; ask for it
  mov       rbx, rax                                            ; keep the address
  mov       dword [rbx], 7                                      ; this is allowed
  mov       rcx, rbx                                            ; load the address
  mov       edx, READ_ONLY                                      ; only reading from now on
  call      Set_Rights                                          ; change the page
  mov       eax, [rbx]                                          ; reading is allowed
  mov       dword [rbx], 8                                      ; this is not allowed
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, [rbx]                                          ; load the number
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                        | **What it does**                                             |
| -------- | ------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                   | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`                 | `printf` is not in this file. The linker finds it in a library. |
| 15       | `extern VirtualAlloc`           | `VirtualAlloc` is not in this file. The linker finds it in a library. |
| 16       | `extern VirtualProtect`         | `VirtualProtect` is not in this file. The linker finds it in a library. |
| 18       | `global main`                   | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 20       | `PAGE equ 4096`                 | It gives a number a name: `PAGE` means `4096` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 21       | `RESERVE_COMMIT equ 0x3000`     | It gives a number a name: `RESERVE_COMMIT` means `0x3000` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 22       | `READ_ONLY equ 0x02`            | It gives a number a name: `READ_ONLY` means `0x02` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 23       | `READ_WRITE equ 0x04`           | It gives a number a name: `READ_WRITE` means `0x04` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 29       | `section .data`                 | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 30       | `Text:`                         | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 31       | `db "The number is %d.", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 37       | `section .bss`                  | From here on NASM reserves room in the part `.bss`. It holds data that is 0 at the start, and it takes no room in the file. |
| 38       | `Old_Rights:`                   | A name for the memory that follows. In the code, `Old_Rights` is the address of its first byte, and `[Old_Rights]` is what lies there. |
| 39       | `resd 1`                        | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 45       | `section .text`                 | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 55       | `Get_Pages:`                    | The function `Get_Pages` begins here. What it does: Asks the system for memory. |
| 56       | `.Get_Pages_Push_Registers:`    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Get_Pages_Push_Registers`. |
| 57       | `sub rsp, 40`                   | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 58       | `mov edx, ecx`                  | It copies the number in `ecx` into `edx`. `ecx` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 59       | `xor ecx, ecx`                  | It compares `ecx` with itself, bit by bit. Equal bits give 0, so `ecx` becomes 0. This is the short way to write 0 into a register. Writing to `ecx` sets the upper half of `rcx` to 0. ZF becomes 1. |
| 60       | `mov r8d, RESERVE_COMMIT`       | It puts the number `RESERVE_COMMIT` (that is 0x3000) into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 61       | `mov r9d, READ_WRITE`           | It puts the number `READ_WRITE` (that is 0x04) into `r9d`. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 62       | `call VirtualAlloc`             | It calls the function `VirtualAlloc`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `VirtualAlloc`. When `VirtualAlloc` is done, its `ret` comes back to the next line. What `VirtualAlloc` does: gives pages of memory. |
| 63       | `.Get_Pages_Pop_Registers:`     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Get_Pages_Pop_Registers`. |
| 64       | `add rsp, 40`                   | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 65       | `ret`                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 76       | `Set_Rights:`                   | The function `Set_Rights` begins here. What it does: Changes what is allowed with one page. |
| 77       | `.Set_Rights_Push_Registers:`   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Set_Rights_Push_Registers`. |
| 78       | `sub rsp, 40`                   | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 79       | `mov r8d, edx`                  | It copies the number in `edx` into `r8d`. `edx` keeps its number, the old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 80       | `mov edx, PAGE`                 | It puts the number `PAGE` (that is 4096) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 81       | `lea r9, [Old_Rights]`          | It works out the address of `Old_Rights` and puts this address into `r9`. It only calculates: it does not read the memory. No flag changes. |
| 82       | `call VirtualProtect`           | It calls the function `VirtualProtect`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `VirtualProtect`. When `VirtualProtect` is done, its `ret` comes back to the next line. What `VirtualProtect` does: changes what is allowed. |
| 83       | `.Set_Rights_Pop_Registers:`    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Set_Rights_Pop_Registers`. |
| 84       | `add rsp, 40`                   | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 85       | `ret`                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 95       | `main:`                         | The function `main` begins here. What it does: Crashes on purpose. |
| 96       | `.main_Push_Registers:`         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 97       | `push rbx`                      | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 98       | `sub rsp, 32`                   | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 99       | `mov ecx, PAGE`                 | It puts the number `PAGE` (that is 4096) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 100      | `call Get_Pages`                | It calls the function `Get_Pages`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Get_Pages`. When `Get_Pages` is done, its `ret` comes back to the next line. What `Get_Pages` does: Asks the system for memory. |
| 101      | `mov rbx, rax`                  | It copies the number in `rax` into `rbx`. `rax` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 102      | `mov dword [rbx], 7`            | It copies the number 7 into the memory at the address in `rbx` (4 bytes). The old number there is gone. No flag changes. |
| 103      | `mov rcx, rbx`                  | It copies the number in `rbx` into `rcx`. `rbx` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 104      | `mov edx, READ_ONLY`            | It puts the number `READ_ONLY` (that is 0x02) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 105      | `call Set_Rights`               | It calls the function `Set_Rights`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Set_Rights`. When `Set_Rights` is done, its `ret` comes back to the next line. What `Set_Rights` does: Changes what is allowed with one page. |
| 106      | `mov eax, [rbx]`                | It goes to the memory at the address in `rbx`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 107      | `mov dword [rbx], 8`            | It copies the number 8 into the memory at the address in `rbx` (4 bytes). The old number there is gone. No flag changes. |
| 108      | `lea rcx, [Text]`               | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 109      | `mov edx, [rbx]`                | It goes to the memory at the address in `rbx`, reads 4 bytes and copies them into `edx`. The memory keeps its number. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 110      | `call printf`                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 111      | `.main_Pop_Registers:`          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 112      | `xor eax, eax`                  | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 113      | `add rsp, 32`                   | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 114      | `pop rbx`                       | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 115      | `ret`                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `readonly` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK050
PS> nasm -f win64 readonly.asm
PS> gcc readonly.obj -o readonly.exe
PS> gdb -q .\readonly.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff62467148b in main ()
(gdb) x/i $rip
=> 0x7ff62467148b <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 50 readonly
```

#### Step 1 of 26, line 97: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff62467148b <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff624677190     140695149441424        r8  0x6dbd00           7191808              * rip    0x7ff62467148c     <main+1>
  rbx 0x7ff624677050     140695149441104        r9  0x6dd008           7196680                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x86b08585a341     148092712493889        cs     0x33               51
  rdx 0x6dbcc0           7191744                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x31               49                     r13 0x6dbcc0           7191744                es     0x2b               43
  rbp 0x7ff624677058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x6dbc40           7191616                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff624677050    0x00007ff6246710c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6246714d0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/19xb 0x7ff624673000
0x7ff624673000 <__data_start__>:    0x54    0x68    0x65    0x20    0x6e    0x75    0x6d    0x62
0x7ff624673008 <__data_start__+8>:    0x65    0x72    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff624673010 <__data_start__+16>:    0x2e    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff624677050` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff62467148b` and is now `0x7ff62467148c`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `50 70 67 24 f6 7f 00 00`. As a number that is `0x7ff624677050`.

#### Step 2 of 26, line 98: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff62467148c <main+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff624677190     140695149441424        r8  0x6dbd00           7191808              * rip    0x7ff624671490     <main+5>
  rbx 0x7ff624677050     140695149441104        r9  0x6dd008           7196680                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x86b08585a341     148092712493889        cs     0x33               51
  rdx 0x6dbcc0           7191744                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x31               49                     r13 0x6dbcc0           7191744                es     0x2b               43
  rbp 0x7ff624677058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x6dbc40           7191616                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff624677050
0x5ffe80:    0x00007ff624677050    0x00007ff6246710c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/19xb 0x7ff624673000
0x7ff624673000 <__data_start__>:    0x54    0x68    0x65    0x20    0x6e    0x75    0x6d    0x62
0x7ff624673008 <__data_start__+8>:    0x65    0x72    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff624673010 <__data_start__+16>:    0x2e    0x0a    0x00
```

- **What:** `rsp` held 6291072 (in hex `0x5ffe80`). The processor calculates 6291072 − 32 = 6291040 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe60`. `rip` was `0x7ff62467148c` and is now `0x7ff624671490`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 3 of 26, line 99: `mov ecx, PAGE`

*load the size of one page*

```text
(gdb) x/i $rip
=> 0x7ff624671490 <main+5>:    mov    ecx,0x1000
(gdb) stepi
(gdb) info registers
  rax 0x7ff624677190     140695149441424        r8  0x6dbd00           7191808              * rip    0x7ff624671495     <main+10>
  rbx 0x7ff624677050     140695149441104        r9  0x6dd008           7196680                eflags 0x206              [ PF IF ]
* rcx 0x1000             4096                   r10 0x86b08585a341     148092712493889        cs     0x33               51
  rdx 0x6dbcc0           7191744                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x31               49                     r13 0x6dbcc0           7191744                es     0x2b               43
  rbp 0x7ff624677058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6dbc40           7191616                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff624677050
0x5ffe80:    0x00007ff624677050    0x00007ff6246710c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/19xb 0x7ff624673000
0x7ff624673000 <__data_start__>:    0x54    0x68    0x65    0x20    0x6e    0x75    0x6d    0x62
0x7ff624673008 <__data_start__+8>:    0x65    0x72    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff624673010 <__data_start__+16>:    0x2e    0x0a    0x00
```

- **What:** It puts the number 4096 (in hex `0x1000`) into `ecx`. That fills 4 bytes. Before, `ecx` held `1`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1` and is now `0x1000`. `rip` was `0x7ff624671490` and is now `0x7ff624671495`. The instruction is 5 bytes long (`b9 00 10 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 26, line 100: `call Get_Pages`

*ask for it*

```text
(gdb) x/i $rip
=> 0x7ff624671495 <main+10>:    call   0x7ff624671450 <Get_Pages.Get_Pages_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ff624677190     140695149441424        r8  0x6dbd00           7191808              * rip    0x7ff624671450     <Get_Pages.Get_Page…
  rbx 0x7ff624677050     140695149441104        r9  0x6dd008           7196680                eflags 0x206              [ PF IF ]
  rcx 0x1000             4096                   r10 0x86b08585a341     148092712493889        cs     0x33               51
  rdx 0x6dbcc0           7191744                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x31               49                     r13 0x6dbcc0           7191744                es     0x2b               43
  rbp 0x7ff624677058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x6dbc40           7191616                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff62467149a    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff624677050    0x00007ff624677050
0x5ffe88:    0x00007ff6246710c9    0x00007ff600000002
(gdb) x/19xb 0x7ff624673000
0x7ff624673000 <__data_start__>:    0x54    0x68    0x65    0x20    0x6e    0x75    0x6d    0x62
0x7ff624673008 <__data_start__+8>:    0x65    0x72    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff624673010 <__data_start__+16>:    0x2e    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff62467149a`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Get_Pages`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff624671495` and is now `0x7ff624671450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `9a 14 67 24 f6 7f 00 00`. As a number that is `0x7ff62467149a`.

#### Step 5 of 26, line 57: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff624671450 <Get_Pages.Get_Pages_Push_Registers>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff624677190     140695149441424        r8  0x6dbd00           7191808              * rip    0x7ff624671454     <Get_Pages.Get_Page…
  rbx 0x7ff624677050     140695149441104        r9  0x6dd008           7196680                eflags 0x206              [ PF IF ]
  rcx 0x1000             4096                   r10 0x86b08585a341     148092712493889        cs     0x33               51
  rdx 0x6dbcc0           7191744                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x31               49                     r13 0x6dbcc0           7191744                es     0x2b               43
  rbp 0x7ff624677058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe30           0x5ffe30               r15 0x6dbc40           7191616                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x0000000000000031    0x00007ffd15f29327
0x5ffe50:    0x00007ff624677050    0x00007ff62467149a
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/19xb 0x7ff624673000
0x7ff624673000 <__data_start__>:    0x54    0x68    0x65    0x20    0x6e    0x75    0x6d    0x62
0x7ff624673008 <__data_start__+8>:    0x65    0x72    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff624673010 <__data_start__+16>:    0x2e    0x0a    0x00
```

- **What:** `rsp` held 6291032 (in hex `0x5ffe58`). The processor calculates 6291032 − 40 = 6290992 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe30`. `rip` was `0x7ff624671450` and is now `0x7ff624671454`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 6 of 26, line 58: `mov edx, ecx`

*place 2: how many bytes*

```text
(gdb) x/i $rip
=> 0x7ff624671454 <Get_Pages.Get_Pages_Push_Registers+4>:    mov    edx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff624677190     140695149441424        r8  0x6dbd00           7191808              * rip    0x7ff624671456     <Get_Pages.Get_Page…
  rbx 0x7ff624677050     140695149441104        r9  0x6dd008           7196680                eflags 0x206              [ PF IF ]
  rcx 0x1000             4096                   r10 0x86b08585a341     148092712493889        cs     0x33               51
* rdx 0x1000             4096                   r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x31               49                     r13 0x6dbcc0           7191744                es     0x2b               43
  rbp 0x7ff624677058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x6dbc40           7191616                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x0000000000000031    0x00007ffd15f29327
0x5ffe50:    0x00007ff624677050    0x00007ff62467149a
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/19xb 0x7ff624673000
0x7ff624673000 <__data_start__>:    0x54    0x68    0x65    0x20    0x6e    0x75    0x6d    0x62
0x7ff624673008 <__data_start__+8>:    0x65    0x72    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff624673010 <__data_start__+16>:    0x2e    0x0a    0x00
```

- **What:** It copies 4 bytes from `ecx` into `edx`. The number is 4096 (in hex `0x1000`). Before, `edx` held `0x6dbcc0`. That old number is gone now. `ecx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x6dbcc0` and is now `0x1000`. `rip` was `0x7ff624671454` and is now `0x7ff624671456`. The instruction is 2 bytes long (`89 ca`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 26, line 59: `xor ecx, ecx`

*place 1: any address is good*

```text
(gdb) x/i $rip
=> 0x7ff624671456 <Get_Pages.Get_Pages_Push_Registers+6>:    xor    ecx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff624677190     140695149441424        r8  0x6dbd00           7191808              * rip    0x7ff624671458     <Get_Pages.Get_Page…
  rbx 0x7ff624677050     140695149441104        r9  0x6dd008           7196680              * eflags 0x246              [ PF ZF IF ]
* rcx 0x0                0                      r10 0x86b08585a341     148092712493889        cs     0x33               51
  rdx 0x1000             4096                   r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x31               49                     r13 0x6dbcc0           7191744                es     0x2b               43
  rbp 0x7ff624677058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x6dbc40           7191616                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x0000000000000031    0x00007ffd15f29327
0x5ffe50:    0x00007ff624677050    0x00007ff62467149a
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/19xb 0x7ff624673000
0x7ff624673000 <__data_start__>:    0x54    0x68    0x65    0x20    0x6e    0x75    0x6d    0x62
0x7ff624673008 <__data_start__+8>:    0x65    0x72    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff624673010 <__data_start__+16>:    0x2e    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ecx`. Before, it held 4096 (in hex `0x1000`).
- **Registers:**  `rcx` was `0x1000` and is now `0x0`. `rip` was `0x7ff624671456` and is now `0x7ff624671458`. The instruction is 2 bytes long (`31 c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 26, line 60: `mov r8d, RESERVE_COMMIT`

*place 3: what to do*

```text
(gdb) x/i $rip
=> 0x7ff624671458 <Get_Pages.Get_Pages_Push_Registers+8>:    mov    r8d,0x3000
(gdb) stepi
(gdb) info registers
  rax 0x7ff624677190     140695149441424      * r8  0x3000             12288                * rip    0x7ff62467145e     <Get_Pages.Get_Page…
  rbx 0x7ff624677050     140695149441104        r9  0x6dd008           7196680                eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x86b08585a341     148092712493889        cs     0x33               51
  rdx 0x1000             4096                   r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x31               49                     r13 0x6dbcc0           7191744                es     0x2b               43
  rbp 0x7ff624677058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x6dbc40           7191616                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x0000000000000031    0x00007ffd15f29327
0x5ffe50:    0x00007ff624677050    0x00007ff62467149a
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/19xb 0x7ff624673000
0x7ff624673000 <__data_start__>:    0x54    0x68    0x65    0x20    0x6e    0x75    0x6d    0x62
0x7ff624673008 <__data_start__+8>:    0x65    0x72    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff624673010 <__data_start__+16>:    0x2e    0x0a    0x00
```

- **What:** It puts the number 12288 (in hex `0x3000`) into `r8d`. That fills 4 bytes. Before, `r8d` held `0x6dbd00`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x6dbd00` and is now `0x3000`. `rip` was `0x7ff624671458` and is now `0x7ff62467145e`. The instruction is 6 bytes long (`41 b8 00 30 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 26, line 61: `mov r9d, READ_WRITE`

*place 4: what is allowed*

```text
(gdb) x/i $rip
=> 0x7ff62467145e <Get_Pages.Get_Pages_Push_Registers+14>:    mov    r9d,0x4
(gdb) stepi
(gdb) info registers
  rax 0x7ff624677190     140695149441424        r8  0x3000             12288                * rip    0x7ff624671464     <Get_Pages.Get_Page…
  rbx 0x7ff624677050     140695149441104      * r9  0x4                4                      eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x86b08585a341     148092712493889        cs     0x33               51
  rdx 0x1000             4096                   r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x31               49                     r13 0x6dbcc0           7191744                es     0x2b               43
  rbp 0x7ff624677058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x6dbc40           7191616                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x0000000000000031    0x00007ffd15f29327
0x5ffe50:    0x00007ff624677050    0x00007ff62467149a
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/19xb 0x7ff624673000
0x7ff624673000 <__data_start__>:    0x54    0x68    0x65    0x20    0x6e    0x75    0x6d    0x62
0x7ff624673008 <__data_start__+8>:    0x65    0x72    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff624673010 <__data_start__+16>:    0x2e    0x0a    0x00
```

- **What:** It puts the number `4` into `r9d`. That fills 4 bytes. Before, `r9d` held `0x6dd008`. That old number is gone now. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x6dd008` and is now `0x4`. `rip` was `0x7ff62467145e` and is now `0x7ff624671464`. The instruction is 6 bytes long (`41 b9 04 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 26, line 62: `call VirtualAlloc`

*ask Windows*

```text
(gdb) x/i $rip
=> 0x7ff624671464 <Get_Pages.Get_Pages_Push_Registers+20>:    call   0x7ff624672890 <VirtualAlloc>
(gdb) nexti
(gdb) info registers
* rax 0x190000           1638400              * r8  0x5ffde8           6290920              * rip    0x7ff624671469     <Get_Pages.Get_Page…
  rbx 0x7ff624677050     140695149441104      * r9  0x0                0                    * eflags 0x206              [ PF IF ]
* rcx 0x7ffd189766f4     140725016028916      * r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x31               49                     r13 0x6dbcc0           7191744                es     0x2b               43
  rbp 0x7ff624677058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x6dbc40           7191616                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000190000    0x0000000000001000
0x5ffe40:    0x0000000000000031    0x00007ffd15f29327
0x5ffe50:    0x00007ff624677050    0x00007ff62467149a
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/19xb 0x7ff624673000
0x7ff624673000 <__data_start__>:    0x54    0x68    0x65    0x20    0x6e    0x75    0x6d    0x62
0x7ff624673008 <__data_start__+8>:    0x65    0x72    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff624673010 <__data_start__+16>:    0x2e    0x0a    0x00
```

- **What:** It calls a function that we did not write: `VirtualAlloc`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 1638400 (in hex `0x190000`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff624677190` and is now `0x190000`. `rcx` was `0x0` and is now `0x7ffd189766f4`. `rdx` was `0x1000` and is now `0x0`. `r8` was `0x3000` and is now `0x5ffde8`. `r9` was `0x4` and is now `0x0`. `r10` was `0x86b08585a341` and is now `0x0`. `r11` was `0x5ffe88` and is now `0x246`. `rip` was `0x7ff624671464` and is now `0x7ff624671469`. The instruction is 5 bytes long (`e8 27 14 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 11 of 26, line 64: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff624671469 <Get_Pages.Get_Pages_Pop_Registers>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x190000           1638400                r8  0x5ffde8           6290920              * rip    0x7ff62467146d     <Get_Pages.Get_Page…
  rbx 0x7ff624677050     140695149441104        r9  0x0                0                    * eflags 0x202              [ IF ]
  rcx 0x7ffd189766f4     140725016028916        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x31               49                     r13 0x6dbcc0           7191744                es     0x2b               43
  rbp 0x7ff624677058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x6dbc40           7191616                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff62467149a    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff624677050    0x00007ff624677050
0x5ffe88:    0x00007ff6246710c9    0x00007ff600000002
(gdb) x/19xb 0x7ff624673000
0x7ff624673000 <__data_start__>:    0x54    0x68    0x65    0x20    0x6e    0x75    0x6d    0x62
0x7ff624673008 <__data_start__+8>:    0x65    0x72    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff624673010 <__data_start__+16>:    0x2e    0x0a    0x00
```

- **What:** `rsp` held 6290992 (in hex `0x5ffe30`). The processor calculates 6290992 + 40 = 6291032 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe30` and is now `0x5ffe58`. `rip` was `0x7ff624671469` and is now `0x7ff62467146d`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 12 of 26, line 65: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff62467146d <Get_Pages.Get_Pages_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x190000           1638400                r8  0x5ffde8           6290920              * rip    0x7ff62467149a     <main+15>
  rbx 0x7ff624677050     140695149441104        r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ffd189766f4     140725016028916        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x31               49                     r13 0x6dbcc0           7191744                es     0x2b               43
  rbp 0x7ff624677058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x6dbc40           7191616                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff624677050
0x5ffe80:    0x00007ff624677050    0x00007ff6246710c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/19xb 0x7ff624673000
0x7ff624673000 <__data_start__>:    0x54    0x68    0x65    0x20    0x6e    0x75    0x6d    0x62
0x7ff624673008 <__data_start__+8>:    0x65    0x72    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff624673010 <__data_start__+16>:    0x2e    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff62467149a`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff62467146d` and is now `0x7ff62467149a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `9a 14 67 24 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 13 of 26, line 101: `mov rbx, rax`

*keep the address*

```text
(gdb) x/i $rip
=> 0x7ff62467149a <main+15>:    mov    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x190000           1638400                r8  0x5ffde8           6290920              * rip    0x7ff62467149d     <main+18>
* rbx 0x190000           1638400                r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ffd189766f4     140725016028916        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x31               49                     r13 0x6dbcc0           7191744                es     0x2b               43
  rbp 0x7ff624677058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6dbc40           7191616                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff624677050
0x5ffe80:    0x00007ff624677050    0x00007ff6246710c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/19xb 0x7ff624673000
0x7ff624673000 <__data_start__>:    0x54    0x68    0x65    0x20    0x6e    0x75    0x6d    0x62
0x7ff624673008 <__data_start__+8>:    0x65    0x72    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff624673010 <__data_start__+16>:    0x2e    0x0a    0x00
```

- **What:** It copies 8 bytes from `rax` into `rbx`. The number is 1638400 (in hex `0x190000`). Before, `rbx` held `0x7ff624677050`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x7ff624677050` and is now `0x190000`. `rip` was `0x7ff62467149a` and is now `0x7ff62467149d`. The instruction is 3 bytes long (`48 89 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 26, line 102: `mov dword [rbx], 7`

*this is allowed*

```text
(gdb) x/i $rip
=> 0x7ff62467149d <main+18>:    mov    DWORD PTR [rbx],0x7
(gdb) x/4xb 0x190000
0x190000:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x190000           1638400                r8  0x5ffde8           6290920              * rip    0x7ff6246714a3     <main+24>
  rbx 0x190000           1638400                r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ffd189766f4     140725016028916        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x31               49                     r13 0x6dbcc0           7191744                es     0x2b               43
  rbp 0x7ff624677058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6dbc40           7191616                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff624677050
0x5ffe80:    0x00007ff624677050    0x00007ff6246710c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x190000
0x190000:    0x07    0x00    0x00    0x00
(gdb) x/19xb 0x7ff624673000
0x7ff624673000 <__data_start__>:    0x54    0x68    0x65    0x20    0x6e    0x75    0x6d    0x62
0x7ff624673008 <__data_start__+8>:    0x65    0x72    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff624673010 <__data_start__+16>:    0x2e    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds 1638400 (in hex `0x190000`). That is the address: `0x190000`. It puts the number `7` into the memory at `[rbx]`. That fills 4 bytes. Before, the memory at `[rbx]` held `0`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff62467149d` and is now `0x7ff6246714a3`. The instruction is 6 bytes long (`c7 03 07 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x190000` were `00 00 00 00` and are now `07 00 00 00`. The lowest byte stands first. As a number that is `7`.

#### Step 15 of 26, line 103: `mov rcx, rbx`

*load the address*

```text
(gdb) x/i $rip
=> 0x7ff6246714a3 <main+24>:    mov    rcx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x190000           1638400                r8  0x5ffde8           6290920              * rip    0x7ff6246714a6     <main+27>
  rbx 0x190000           1638400                r9  0x0                0                      eflags 0x202              [ IF ]
* rcx 0x190000           1638400                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x31               49                     r13 0x6dbcc0           7191744                es     0x2b               43
  rbp 0x7ff624677058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6dbc40           7191616                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff624677050
0x5ffe80:    0x00007ff624677050    0x00007ff6246710c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/19xb 0x7ff624673000
0x7ff624673000 <__data_start__>:    0x54    0x68    0x65    0x20    0x6e    0x75    0x6d    0x62
0x7ff624673008 <__data_start__+8>:    0x65    0x72    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff624673010 <__data_start__+16>:    0x2e    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rcx`. The number is 1638400 (in hex `0x190000`). Before, `rcx` held `0x7ffd189766f4`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x7ffd189766f4` and is now `0x190000`. `rip` was `0x7ff6246714a3` and is now `0x7ff6246714a6`. The instruction is 3 bytes long (`48 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 26, line 104: `mov edx, READ_ONLY`

*only reading from now on*

```text
(gdb) x/i $rip
=> 0x7ff6246714a6 <main+27>:    mov    edx,0x2
(gdb) stepi
(gdb) info registers
  rax 0x190000           1638400                r8  0x5ffde8           6290920              * rip    0x7ff6246714ab     <main+32>
  rbx 0x190000           1638400                r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x190000           1638400                r10 0x0                0                      cs     0x33               51
* rdx 0x2                2                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x31               49                     r13 0x6dbcc0           7191744                es     0x2b               43
  rbp 0x7ff624677058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6dbc40           7191616                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff624677050
0x5ffe80:    0x00007ff624677050    0x00007ff6246710c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/19xb 0x7ff624673000
0x7ff624673000 <__data_start__>:    0x54    0x68    0x65    0x20    0x6e    0x75    0x6d    0x62
0x7ff624673008 <__data_start__+8>:    0x65    0x72    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff624673010 <__data_start__+16>:    0x2e    0x0a    0x00
```

- **What:** It puts the number `2` into `edx`. That fills 4 bytes. Before, `edx` held `0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x2`. `rip` was `0x7ff6246714a6` and is now `0x7ff6246714ab`. The instruction is 5 bytes long (`ba 02 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 26, line 105: `call Set_Rights`

*change the page*

```text
(gdb) x/i $rip
=> 0x7ff6246714ab <main+32>:    call   0x7ff62467146e <Set_Rights.Set_Rights_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x190000           1638400                r8  0x5ffde8           6290920              * rip    0x7ff62467146e     <Set_Rights.Set_Rig…
  rbx 0x190000           1638400                r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x190000           1638400                r10 0x0                0                      cs     0x33               51
  rdx 0x2                2                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x31               49                     r13 0x6dbcc0           7191744                es     0x2b               43
  rbp 0x7ff624677058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x6dbc40           7191616                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6246714b0    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff624677050    0x00007ff624677050
0x5ffe88:    0x00007ff6246710c9    0x00007ff600000002
(gdb) x/19xb 0x7ff624673000
0x7ff624673000 <__data_start__>:    0x54    0x68    0x65    0x20    0x6e    0x75    0x6d    0x62
0x7ff624673008 <__data_start__+8>:    0x65    0x72    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff624673010 <__data_start__+16>:    0x2e    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6246714b0`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Set_Rights`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff6246714ab` and is now `0x7ff62467146e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `b0 14 67 24 f6 7f 00 00`. As a number that is `0x7ff6246714b0`.

#### Step 18 of 26, line 78: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff62467146e <Set_Rights.Set_Rights_Push_Registers>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x190000           1638400                r8  0x5ffde8           6290920              * rip    0x7ff624671472     <Set_Rights.Set_Rig…
  rbx 0x190000           1638400                r9  0x0                0                    * eflags 0x206              [ PF IF ]
  rcx 0x190000           1638400                r10 0x0                0                      cs     0x33               51
  rdx 0x2                2                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x31               49                     r13 0x6dbcc0           7191744                es     0x2b               43
  rbp 0x7ff624677058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe30           0x5ffe30               r15 0x6dbc40           7191616                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000190000    0x0000000000001000
0x5ffe40:    0x0000000000000031    0x00007ffd15f29327
0x5ffe50:    0x00007ff624677050    0x00007ff6246714b0
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/19xb 0x7ff624673000
0x7ff624673000 <__data_start__>:    0x54    0x68    0x65    0x20    0x6e    0x75    0x6d    0x62
0x7ff624673008 <__data_start__+8>:    0x65    0x72    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff624673010 <__data_start__+16>:    0x2e    0x0a    0x00
```

- **What:** `rsp` held 6291032 (in hex `0x5ffe58`). The processor calculates 6291032 − 40 = 6290992 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe30`. `rip` was `0x7ff62467146e` and is now `0x7ff624671472`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 19 of 26, line 79: `mov r8d, edx`

*place 3: what is allowed*

```text
(gdb) x/i $rip
=> 0x7ff624671472 <Set_Rights.Set_Rights_Push_Registers+4>:    mov    r8d,edx
(gdb) stepi
(gdb) info registers
  rax 0x190000           1638400              * r8  0x2                2                    * rip    0x7ff624671475     <Set_Rights.Set_Rig…
  rbx 0x190000           1638400                r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x190000           1638400                r10 0x0                0                      cs     0x33               51
  rdx 0x2                2                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x31               49                     r13 0x6dbcc0           7191744                es     0x2b               43
  rbp 0x7ff624677058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x6dbc40           7191616                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000190000    0x0000000000001000
0x5ffe40:    0x0000000000000031    0x00007ffd15f29327
0x5ffe50:    0x00007ff624677050    0x00007ff6246714b0
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/19xb 0x7ff624673000
0x7ff624673000 <__data_start__>:    0x54    0x68    0x65    0x20    0x6e    0x75    0x6d    0x62
0x7ff624673008 <__data_start__+8>:    0x65    0x72    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff624673010 <__data_start__+16>:    0x2e    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `r8d`. The number is `2`. Before, `r8d` held `0x5ffde8`. That old number is gone now. `edx` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x5ffde8` and is now `0x2`. `rip` was `0x7ff624671472` and is now `0x7ff624671475`. The instruction is 3 bytes long (`41 89 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 26, line 80: `mov edx, PAGE`

*place 2: how many bytes*

```text
(gdb) x/i $rip
=> 0x7ff624671475 <Set_Rights.Set_Rights_Push_Registers+7>:    mov    edx,0x1000
(gdb) stepi
(gdb) info registers
  rax 0x190000           1638400                r8  0x2                2                    * rip    0x7ff62467147a     <Set_Rights.Set_Rig…
  rbx 0x190000           1638400                r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x190000           1638400                r10 0x0                0                      cs     0x33               51
* rdx 0x1000             4096                   r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x31               49                     r13 0x6dbcc0           7191744                es     0x2b               43
  rbp 0x7ff624677058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x6dbc40           7191616                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000190000    0x0000000000001000
0x5ffe40:    0x0000000000000031    0x00007ffd15f29327
0x5ffe50:    0x00007ff624677050    0x00007ff6246714b0
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/19xb 0x7ff624673000
0x7ff624673000 <__data_start__>:    0x54    0x68    0x65    0x20    0x6e    0x75    0x6d    0x62
0x7ff624673008 <__data_start__+8>:    0x65    0x72    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff624673010 <__data_start__+16>:    0x2e    0x0a    0x00
```

- **What:** It puts the number 4096 (in hex `0x1000`) into `edx`. That fills 4 bytes. Before, `edx` held `2`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x2` and is now `0x1000`. `rip` was `0x7ff624671475` and is now `0x7ff62467147a`. The instruction is 5 bytes long (`ba 00 10 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 26, line 81: `lea r9, [Old_Rights]`

*place 4: room for the old rights*

```text
(gdb) x/i $rip
=> 0x7ff62467147a <Set_Rights.Set_Rights_Push_Registers+12>:    lea    r9,[rip+0x5baf]        # 0x7ff624677030 <Old_Rights>
(gdb) stepi
(gdb) info registers
  rax 0x190000           1638400                r8  0x2                2                    * rip    0x7ff624671481     <Set_Rights.Set_Rig…
  rbx 0x190000           1638400              * r9  0x7ff624677030     140695149441072        eflags 0x206              [ PF IF ]
  rcx 0x190000           1638400                r10 0x0                0                      cs     0x33               51
  rdx 0x1000             4096                   r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x31               49                     r13 0x6dbcc0           7191744                es     0x2b               43
  rbp 0x7ff624677058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x6dbc40           7191616                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000190000    0x0000000000001000
0x5ffe40:    0x0000000000000031    0x00007ffd15f29327
0x5ffe50:    0x00007ff624677050    0x00007ff6246714b0
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/19xb 0x7ff624673000
0x7ff624673000 <__data_start__>:    0x54    0x68    0x65    0x20    0x6e    0x75    0x6d    0x62
0x7ff624673008 <__data_start__+8>:    0x65    0x72    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff624673010 <__data_start__+16>:    0x2e    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff624677030` goes into `r9`.
- **Registers:**  `r9` was `0x0` and is now `0x7ff624677030`. `rip` was `0x7ff62467147a` and is now `0x7ff624671481`. The instruction is 7 bytes long (`4c 8d 0d af 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 26, line 82: `call VirtualProtect`

*tell Windows*

```text
(gdb) x/i $rip
=> 0x7ff624671481 <Set_Rights.Set_Rights_Push_Registers+19>:    call   0x7ff624672888 <VirtualProtect>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x5ffde8           6290920              * rip    0x7ff624671486     <Set_Rights.Set_Rig…
  rbx 0x190000           1638400              * r9  0x0                0                    * eflags 0x202              [ IF ]
* rcx 0x7ffd18976df4     140725016030708        r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x31               49                     r13 0x6dbcc0           7191744                es     0x2b               43
  rbp 0x7ff624677058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x6dbc40           7191616                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000001000    0x0000000000190000
0x5ffe40:    0x0000000000190000    0x0000000000000001
0x5ffe50:    0x00007ff624677050    0x00007ff6246714b0
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/19xb 0x7ff624673000
0x7ff624673000 <__data_start__>:    0x54    0x68    0x65    0x20    0x6e    0x75    0x6d    0x62
0x7ff624673008 <__data_start__+8>:    0x65    0x72    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff624673010 <__data_start__+16>:    0x2e    0x0a    0x00
```

- **What:** It calls a function that we did not write: `VirtualProtect`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x190000` and is now `0x1`. `rcx` was `0x190000` and is now `0x7ffd18976df4`. `rdx` was `0x1000` and is now `0x0`. `r8` was `0x2` and is now `0x5ffde8`. `r9` was `0x7ff624677030` and is now `0x0`. `rip` was `0x7ff624671481` and is now `0x7ff624671486`. The instruction is 5 bytes long (`e8 02 14 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 23 of 26, line 84: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff624671486 <Set_Rights.Set_Rights_Pop_Registers>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff62467148a     <Set_Rights.Set_Rig…
  rbx 0x190000           1638400                r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ffd18976df4     140725016030708        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x31               49                     r13 0x6dbcc0           7191744                es     0x2b               43
  rbp 0x7ff624677058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x6dbc40           7191616                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6246714b0    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff624677050    0x00007ff624677050
0x5ffe88:    0x00007ff6246710c9    0x00007ff600000002
(gdb) x/19xb 0x7ff624673000
0x7ff624673000 <__data_start__>:    0x54    0x68    0x65    0x20    0x6e    0x75    0x6d    0x62
0x7ff624673008 <__data_start__+8>:    0x65    0x72    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff624673010 <__data_start__+16>:    0x2e    0x0a    0x00
```

- **What:** `rsp` held 6290992 (in hex `0x5ffe30`). The processor calculates 6290992 + 40 = 6291032 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe30` and is now `0x5ffe58`. `rip` was `0x7ff624671486` and is now `0x7ff62467148a`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 24 of 26, line 85: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff62467148a <Set_Rights.Set_Rights_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff6246714b0     <main+37>
  rbx 0x190000           1638400                r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ffd18976df4     140725016030708        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x31               49                     r13 0x6dbcc0           7191744                es     0x2b               43
  rbp 0x7ff624677058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x6dbc40           7191616                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff624677050
0x5ffe80:    0x00007ff624677050    0x00007ff6246710c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/19xb 0x7ff624673000
0x7ff624673000 <__data_start__>:    0x54    0x68    0x65    0x20    0x6e    0x75    0x6d    0x62
0x7ff624673008 <__data_start__+8>:    0x65    0x72    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff624673010 <__data_start__+16>:    0x2e    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6246714b0`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff62467148a` and is now `0x7ff6246714b0`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `b0 14 67 24 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 25 of 26, line 106: `mov eax, [rbx]`

*reading is allowed*

```text
(gdb) x/i $rip
=> 0x7ff6246714b0 <main+37>:    mov    eax,DWORD PTR [rbx]
(gdb) x/4xb 0x190000
0x190000:    0x07    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x7                7                      r8  0x5ffde8           6290920              * rip    0x7ff6246714b2     <main+39>
  rbx 0x190000           1638400                r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ffd18976df4     140725016030708        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x31               49                     r13 0x6dbcc0           7191744                es     0x2b               43
  rbp 0x7ff624677058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6dbc40           7191616                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff624677050
0x5ffe80:    0x00007ff624677050    0x00007ff6246710c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x190000
0x190000:    0x07    0x00    0x00    0x00
(gdb) x/19xb 0x7ff624673000
0x7ff624673000 <__data_start__>:    0x54    0x68    0x65    0x20    0x6e    0x75    0x6d    0x62
0x7ff624673008 <__data_start__+8>:    0x65    0x72    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff624673010 <__data_start__+16>:    0x2e    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds 1638400 (in hex `0x190000`). That is the address: `0x190000`. It copies 4 bytes from the memory at `[rbx]` into `eax`. The number is `7`. Before, `eax` held `1`. That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x1` and is now `0x7`. `rip` was `0x7ff6246714b0` and is now `0x7ff6246714b2`. The instruction is 2 bytes long (`8b 03`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x190000`: `07 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `7`.

#### Step 26 of 26, line 107: `mov dword [rbx], 8`

*this is not allowed*

```text
(gdb) x/i $rip
=> 0x7ff6246714b2 <main+39>:    mov    DWORD PTR [rbx],0x8
(gdb) x/4xb 0x190000
0x190000:    0x07    0x00    0x00    0x00
(gdb) stepi
(gdb) info program
Last stopped for thread 1 (Thread 23644.0x3aa8).
    Using the running image of child process 23644.
Program stopped at 0x7ff6246714b2.
It stopped with signal SIGSEGV, Segmentation fault.
(gdb) info registers
  rax 0x7                7                      r8  0x5ffde8           6290920                rip    0x7ff6246714b2     <main+39>
  rbx 0x190000           1638400                r9  0x0                0                    * eflags 0x10302            [ TF IF RF ]
  rcx 0x7ffd18976df4     140725016030708        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x31               49                     r13 0x6dbcc0           7191744                es     0x2b               43
  rbp 0x7ff624677058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x6dbc40           7191616                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff624677050
0x5ffe80:    0x00007ff624677050    0x00007ff6246710c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x190000
0x190000:    0x07    0x00    0x00    0x00
(gdb) x/19xb 0x7ff624673000
0x7ff624673000 <__data_start__>:    0x54    0x68    0x65    0x20    0x6e    0x75    0x6d    0x62
0x7ff624673008 <__data_start__+8>:    0x65    0x72    0x20    0x69    0x73    0x20    0x25    0x64
0x7ff624673010 <__data_start__+16>:    0x2e    0x0a    0x00
```

- **What:** The instruction wants the memory at `0x190000`. **The program crashes here.** The processor cannot do this step. The program has touched memory in a way that is not allowed. Windows calls that an access violation, `0xc0000005`. `gdb` calls it `SIGSEGV`. The registers keep their numbers, and `rip` still points to this instruction. Compare this step with the text of the lesson: the mistake is on purpose.
- **Registers:**  `rip` is still `0x7ff6246714b2`. It still points to the same instruction. All other registers keep their numbers.
- **Flags:** No flag changes, because the step was not done. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step was not done. No byte in memory has changed.

This was the last step.

**7 lines did not run.** The program crashes before it comes there. You find the words for each line above:

`108` `lea rcx, [Text]`<br>`109` `mov edx, [rbx]`<br>`110` `call printf`<br>`112` `xor eax, eax`<br>`113` `add rsp, 32`<br>`114` `pop rbx`<br>`115` `ret`

---

## `code42.asm`: the source code

```nasm
;
; FILE: code42.asm
;
; DESCRIPTION:
; Writes a function byte by byte, and runs it.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen
extern VirtualAlloc                                             ; gives pages of memory
extern VirtualFree                                              ; gives pages back
extern VirtualProtect                                           ; changes what is allowed

global main                                                     ; let the linker see main

PAGE                          equ 4096                          ; bytes of one page
RESERVE_COMMIT                equ 0x3000                        ; take addresses and memory at once
RELEASE                       equ 0x8000                        ; give everything back
READ_WRITE                    equ 0x04                          ; reading and writing are allowed
READ_EXECUTE                  equ 0x20                          ; reading and running are allowed

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Machine_Code:
  db        0xB8, 42, 0, 0, 0                                   ; mov eax, 42
  db        0xC3                                                ; ret
Text:
  db        "the new function says %d", 10, 0                   ; line for the result

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Old_Rights:
  resd      1                                                   ; what was allowed before

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Asks the system for memory.
;
; @details The memory is empty: every byte is 0.
;
; @param   ecx  how many bytes
; @retval  rax  address of the first page
;
Get_Pages:
.Get_Pages_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       edx, ecx                                            ; place 2: how many bytes
  xor       ecx, ecx                                            ; place 1: any address is good
  mov       r8d, RESERVE_COMMIT                                 ; place 3: what to do
  mov       r9d, READ_WRITE                                     ; place 4: what is allowed
  call      VirtualAlloc                                        ; ask Windows
.Get_Pages_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Changes what is allowed with one page.
;
; @details From now on the processor checks every access.
;
; @param   rcx  address of the page
; @param   edx  what is allowed
; @retval  None
;
Set_Rights:
.Set_Rights_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       r8d, edx                                            ; place 3: what is allowed
  mov       edx, PAGE                                           ; place 2: how many bytes
  lea       r9, [Old_Rights]                                    ; place 4: room for the old rights
  call      VirtualProtect                                      ; tell Windows
.Set_Rights_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Gives pages back to the system.
;
; @details After that the addresses belong to nobody.
;
; @param   rcx  address of the first page
; @param   edx  how many bytes
; @retval  None
;
Free_Pages:
.Free_Pages_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  xor       edx, edx                                            ; place 2: 0 means everything
  mov       r8d, RELEASE                                        ; place 3: what to do
  call      VirtualFree                                         ; tell Windows
.Free_Pages_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Copies six bytes into a page and calls them.
;
; @details First the page can be written, then it can be run. Never both.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ecx, PAGE                                           ; load the size of one page
  call      Get_Pages                                           ; ask for it
  mov       rbx, rax                                            ; keep the address
  mov       eax, [Machine_Code]                                 ; load the first four bytes
  mov       [rbx], eax                                          ; copy them
  mov       ax, [Machine_Code+4]                                ; load the last two bytes
  mov       [rbx+4], ax                                         ; copy them
  mov       rcx, rbx                                            ; load the address
  mov       edx, READ_EXECUTE                                   ; it may run now
  call      Set_Rights                                          ; change the page
  call      rbx                                                 ; run the bytes
  mov       edx, eax                                            ; load the answer
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
  mov       rcx, rbx                                            ; load the address
  mov       edx, PAGE                                           ; load the size
  call      Free_Pages                                          ; give it back
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                               | **What it does**                                             |
| -------- | -------------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                          | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`                        | `printf` is not in this file. The linker finds it in a library. |
| 15       | `extern VirtualAlloc`                  | `VirtualAlloc` is not in this file. The linker finds it in a library. |
| 16       | `extern VirtualFree`                   | `VirtualFree` is not in this file. The linker finds it in a library. |
| 17       | `extern VirtualProtect`                | `VirtualProtect` is not in this file. The linker finds it in a library. |
| 19       | `global main`                          | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 21       | `PAGE equ 4096`                        | It gives a number a name: `PAGE` means `4096` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 22       | `RESERVE_COMMIT equ 0x3000`            | It gives a number a name: `RESERVE_COMMIT` means `0x3000` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 23       | `RELEASE equ 0x8000`                   | It gives a number a name: `RELEASE` means `0x8000` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 24       | `READ_WRITE equ 0x04`                  | It gives a number a name: `READ_WRITE` means `0x04` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 25       | `READ_EXECUTE equ 0x20`                | It gives a number a name: `READ_EXECUTE` means `0x20` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 31       | `section .data`                        | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 32       | `Machine_Code:`                        | A name for the memory that follows. In the code, `Machine_Code` is the address of its first byte, and `[Machine_Code]` is what lies there. |
| 33       | `db 0xB8, 42, 0, 0, 0`                 | It writes 5 numbers into memory. `db` means 1 byte for each number. |
| 34       | `db 0xC3`                              | It writes a number into memory. `db` means 1 byte for each number. |
| 35       | `Text:`                                | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 36       | `db "the new function says %d", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 42       | `section .bss`                         | From here on NASM reserves room in the part `.bss`. It holds data that is 0 at the start, and it takes no room in the file. |
| 43       | `Old_Rights:`                          | A name for the memory that follows. In the code, `Old_Rights` is the address of its first byte, and `[Old_Rights]` is what lies there. |
| 44       | `resd 1`                               | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 50       | `section .text`                        | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 60       | `Get_Pages:`                           | The function `Get_Pages` begins here. What it does: Asks the system for memory. |
| 61       | `.Get_Pages_Push_Registers:`           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Get_Pages_Push_Registers`. |
| 62       | `sub rsp, 40`                          | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 63       | `mov edx, ecx`                         | It copies the number in `ecx` into `edx`. `ecx` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 64       | `xor ecx, ecx`                         | It compares `ecx` with itself, bit by bit. Equal bits give 0, so `ecx` becomes 0. This is the short way to write 0 into a register. Writing to `ecx` sets the upper half of `rcx` to 0. ZF becomes 1. |
| 65       | `mov r8d, RESERVE_COMMIT`              | It puts the number `RESERVE_COMMIT` (that is 0x3000) into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 66       | `mov r9d, READ_WRITE`                  | It puts the number `READ_WRITE` (that is 0x04) into `r9d`. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 67       | `call VirtualAlloc`                    | It calls the function `VirtualAlloc`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `VirtualAlloc`. When `VirtualAlloc` is done, its `ret` comes back to the next line. What `VirtualAlloc` does: gives pages of memory. |
| 68       | `.Get_Pages_Pop_Registers:`            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Get_Pages_Pop_Registers`. |
| 69       | `add rsp, 40`                          | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 70       | `ret`                                  | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 81       | `Set_Rights:`                          | The function `Set_Rights` begins here. What it does: Changes what is allowed with one page. |
| 82       | `.Set_Rights_Push_Registers:`          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Set_Rights_Push_Registers`. |
| 83       | `sub rsp, 40`                          | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 84       | `mov r8d, edx`                         | It copies the number in `edx` into `r8d`. `edx` keeps its number, the old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 85       | `mov edx, PAGE`                        | It puts the number `PAGE` (that is 4096) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 86       | `lea r9, [Old_Rights]`                 | It works out the address of `Old_Rights` and puts this address into `r9`. It only calculates: it does not read the memory. No flag changes. |
| 87       | `call VirtualProtect`                  | It calls the function `VirtualProtect`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `VirtualProtect`. When `VirtualProtect` is done, its `ret` comes back to the next line. What `VirtualProtect` does: changes what is allowed. |
| 88       | `.Set_Rights_Pop_Registers:`           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Set_Rights_Pop_Registers`. |
| 89       | `add rsp, 40`                          | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 90       | `ret`                                  | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 101      | `Free_Pages:`                          | The function `Free_Pages` begins here. What it does: Gives pages back to the system. |
| 102      | `.Free_Pages_Push_Registers:`          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Free_Pages_Push_Registers`. |
| 103      | `sub rsp, 40`                          | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 104      | `xor edx, edx`                         | It compares `edx` with itself, bit by bit. Equal bits give 0, so `edx` becomes 0. This is the short way to write 0 into a register. Writing to `edx` sets the upper half of `rdx` to 0. ZF becomes 1. |
| 105      | `mov r8d, RELEASE`                     | It puts the number `RELEASE` (that is 0x8000) into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 106      | `call VirtualFree`                     | It calls the function `VirtualFree`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `VirtualFree`. When `VirtualFree` is done, its `ret` comes back to the next line. What `VirtualFree` does: gives pages back. |
| 107      | `.Free_Pages_Pop_Registers:`           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Free_Pages_Pop_Registers`. |
| 108      | `add rsp, 40`                          | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 109      | `ret`                                  | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 119      | `main:`                                | The function `main` begins here. What it does: Copies six bytes into a page and calls them. |
| 120      | `.main_Push_Registers:`                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 121      | `push rbx`                             | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 122      | `sub rsp, 32`                          | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 123      | `mov ecx, PAGE`                        | It puts the number `PAGE` (that is 4096) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 124      | `call Get_Pages`                       | It calls the function `Get_Pages`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Get_Pages`. When `Get_Pages` is done, its `ret` comes back to the next line. What `Get_Pages` does: Asks the system for memory. |
| 125      | `mov rbx, rax`                         | It copies the number in `rax` into `rbx`. `rax` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 126      | `mov eax, [Machine_Code]`              | It goes to the memory at the place that is called `Machine_Code`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 127      | `mov [rbx], eax`                       | It copies the number in `eax` into the memory at the address in `rbx` (4 bytes). The old number there is gone. No flag changes. |
| 128      | `mov ax, [Machine_Code+4]`             | It goes to the memory at the address of `Machine_Code` plus 4, reads 2 bytes and copies them into `ax`. The memory keeps its number. The old number in `ax` is gone. No flag changes. |
| 129      | `mov [rbx+4], ax`                      | It copies the number in `ax` into the memory at the address in `rbx` plus 4 (2 bytes). The old number there is gone. No flag changes. |
| 130      | `mov rcx, rbx`                         | It copies the number in `rbx` into `rcx`. `rbx` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 131      | `mov edx, READ_EXECUTE`                | It puts the number `READ_EXECUTE` (that is 0x20) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 132      | `call Set_Rights`                      | It calls the function `Set_Rights`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Set_Rights`. When `Set_Rights` is done, its `ret` comes back to the next line. What `Set_Rights` does: Changes what is allowed with one page. |
| 133      | `call rbx`                             | It calls the function whose address is in `rbx`.             |
| 134      | `mov edx, eax`                         | It copies the number in `eax` into `edx`. `eax` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 135      | `lea rcx, [Text]`                      | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 136      | `call printf`                          | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 137      | `mov rcx, rbx`                         | It copies the number in `rbx` into `rcx`. `rbx` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 138      | `mov edx, PAGE`                        | It puts the number `PAGE` (that is 4096) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 139      | `call Free_Pages`                      | It calls the function `Free_Pages`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Free_Pages`. When `Free_Pages` is done, its `ret` comes back to the next line. What `Free_Pages` does: Gives pages back to the system. |
| 140      | `.main_Pop_Registers:`                 | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 141      | `xor eax, eax`                         | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 142      | `add rsp, 32`                          | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 143      | `pop rbx`                              | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 144      | `ret`                                  | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `code42` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK050
PS> nasm -f win64 code42.asm
PS> gcc code42.obj -o code42.exe
PS> gdb -q .\code42.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff6dc4414a1 in main ()
(gdb) x/i $rip
=> 0x7ff6dc4414a1 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 50 code42
```

#### Step 1 of 44, line 121: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6dc4414a1 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff6dc447190     140698234155408        r8  0x116da0           1142176              * rip    0x7ff6dc4414a2     <main+1>
  rbx 0x7ff6dc447050     140698234155088        r9  0x112e48           1125960                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xe8f27ad46bc2     256128140471234        cs     0x33               51
  rdx 0x10df00           1105664                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10df00           1105664                es     0x2b               43
  rbp 0x7ff6dc447058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x10de80           1105536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff6dc447050    0x00007ff6dc4410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6dc441500
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/32xb 0x7ff6dc443000
0x7ff6dc443000 <__data_start__>:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x7ff6dc443008 <Text+2>:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x7ff6dc443010 <Text+10>:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x7ff6dc443018 <Text+18>:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff6dc447050` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff6dc4414a1` and is now `0x7ff6dc4414a2`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `50 70 44 dc f6 7f 00 00`. As a number that is `0x7ff6dc447050`.

#### Step 2 of 44, line 122: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6dc4414a2 <main+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff6dc447190     140698234155408        r8  0x116da0           1142176              * rip    0x7ff6dc4414a6     <main+5>
  rbx 0x7ff6dc447050     140698234155088        r9  0x112e48           1125960                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xe8f27ad46bc2     256128140471234        cs     0x33               51
  rdx 0x10df00           1105664                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10df00           1105664                es     0x2b               43
  rbp 0x7ff6dc447058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x10de80           1105536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6dc447050
0x5ffe80:    0x00007ff6dc447050    0x00007ff6dc4410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/32xb 0x7ff6dc443000
0x7ff6dc443000 <__data_start__>:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x7ff6dc443008 <Text+2>:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x7ff6dc443010 <Text+10>:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x7ff6dc443018 <Text+18>:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291072 (in hex `0x5ffe80`). The processor calculates 6291072 − 32 = 6291040 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe60`. `rip` was `0x7ff6dc4414a2` and is now `0x7ff6dc4414a6`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 3 of 44, line 123: `mov ecx, PAGE`

*load the size of one page*

```text
(gdb) x/i $rip
=> 0x7ff6dc4414a6 <main+5>:    mov    ecx,0x1000
(gdb) stepi
[New Thread 7076.0x2244]
(gdb) info registers
  rax 0x7ff6dc447190     140698234155408        r8  0x116da0           1142176              * rip    0x7ff6dc4414ab     <main+10>
  rbx 0x7ff6dc447050     140698234155088        r9  0x112e48           1125960                eflags 0x206              [ PF IF ]
* rcx 0x1000             4096                   r10 0xe8f27ad46bc2     256128140471234        cs     0x33               51
  rdx 0x10df00           1105664                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10df00           1105664                es     0x2b               43
  rbp 0x7ff6dc447058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x10de80           1105536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6dc447050
0x5ffe80:    0x00007ff6dc447050    0x00007ff6dc4410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/32xb 0x7ff6dc443000
0x7ff6dc443000 <__data_start__>:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x7ff6dc443008 <Text+2>:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x7ff6dc443010 <Text+10>:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x7ff6dc443018 <Text+18>:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 4096 (in hex `0x1000`) into `ecx`. That fills 4 bytes. Before, `ecx` held `1`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1` and is now `0x1000`. `rip` was `0x7ff6dc4414a6` and is now `0x7ff6dc4414ab`. The instruction is 5 bytes long (`b9 00 10 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 44, line 124: `call Get_Pages`

*ask for it*

```text
(gdb) x/i $rip
=> 0x7ff6dc4414ab <main+10>:    call   0x7ff6dc441450 <Get_Pages.Get_Pages_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6dc447190     140698234155408        r8  0x116da0           1142176              * rip    0x7ff6dc441450     <Get_Pages.Get_Page…
  rbx 0x7ff6dc447050     140698234155088        r9  0x112e48           1125960                eflags 0x206              [ PF IF ]
  rcx 0x1000             4096                   r10 0xe8f27ad46bc2     256128140471234        cs     0x33               51
  rdx 0x10df00           1105664                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10df00           1105664                es     0x2b               43
  rbp 0x7ff6dc447058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x10de80           1105536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6dc4414b0    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6dc447050    0x00007ff6dc447050
0x5ffe88:    0x00007ff6dc4410c9    0x00007ff600000002
(gdb) x/32xb 0x7ff6dc443000
0x7ff6dc443000 <__data_start__>:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x7ff6dc443008 <Text+2>:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x7ff6dc443010 <Text+10>:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x7ff6dc443018 <Text+18>:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6dc4414b0`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Get_Pages`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff6dc4414ab` and is now `0x7ff6dc441450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `b0 14 44 dc f6 7f 00 00`. As a number that is `0x7ff6dc4414b0`.

#### Step 5 of 44, line 62: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6dc441450 <Get_Pages.Get_Pages_Push_Registers>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff6dc447190     140698234155408        r8  0x116da0           1142176              * rip    0x7ff6dc441454     <Get_Pages.Get_Page…
  rbx 0x7ff6dc447050     140698234155088        r9  0x112e48           1125960                eflags 0x206              [ PF IF ]
  rcx 0x1000             4096                   r10 0xe8f27ad46bc2     256128140471234        cs     0x33               51
  rdx 0x10df00           1105664                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10df00           1105664                es     0x2b               43
  rbp 0x7ff6dc447058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe30           0x5ffe30               r15 0x10de80           1105536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003f    0x00007ffd15f29327
0x5ffe50:    0x00007ff6dc447050    0x00007ff6dc4414b0
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/32xb 0x7ff6dc443000
0x7ff6dc443000 <__data_start__>:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x7ff6dc443008 <Text+2>:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x7ff6dc443010 <Text+10>:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x7ff6dc443018 <Text+18>:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291032 (in hex `0x5ffe58`). The processor calculates 6291032 − 40 = 6290992 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe30`. `rip` was `0x7ff6dc441450` and is now `0x7ff6dc441454`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 6 of 44, line 63: `mov edx, ecx`

*place 2: how many bytes*

```text
(gdb) x/i $rip
=> 0x7ff6dc441454 <Get_Pages.Get_Pages_Push_Registers+4>:    mov    edx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff6dc447190     140698234155408        r8  0x116da0           1142176              * rip    0x7ff6dc441456     <Get_Pages.Get_Page…
  rbx 0x7ff6dc447050     140698234155088        r9  0x112e48           1125960                eflags 0x206              [ PF IF ]
  rcx 0x1000             4096                   r10 0xe8f27ad46bc2     256128140471234        cs     0x33               51
* rdx 0x1000             4096                   r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10df00           1105664                es     0x2b               43
  rbp 0x7ff6dc447058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x10de80           1105536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003f    0x00007ffd15f29327
0x5ffe50:    0x00007ff6dc447050    0x00007ff6dc4414b0
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/32xb 0x7ff6dc443000
0x7ff6dc443000 <__data_start__>:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x7ff6dc443008 <Text+2>:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x7ff6dc443010 <Text+10>:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x7ff6dc443018 <Text+18>:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ecx` into `edx`. The number is 4096 (in hex `0x1000`). Before, `edx` held `0x10df00`. That old number is gone now. `ecx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10df00` and is now `0x1000`. `rip` was `0x7ff6dc441454` and is now `0x7ff6dc441456`. The instruction is 2 bytes long (`89 ca`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 44, line 64: `xor ecx, ecx`

*place 1: any address is good*

```text
(gdb) x/i $rip
=> 0x7ff6dc441456 <Get_Pages.Get_Pages_Push_Registers+6>:    xor    ecx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff6dc447190     140698234155408        r8  0x116da0           1142176              * rip    0x7ff6dc441458     <Get_Pages.Get_Page…
  rbx 0x7ff6dc447050     140698234155088        r9  0x112e48           1125960              * eflags 0x246              [ PF ZF IF ]
* rcx 0x0                0                      r10 0xe8f27ad46bc2     256128140471234        cs     0x33               51
  rdx 0x1000             4096                   r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10df00           1105664                es     0x2b               43
  rbp 0x7ff6dc447058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x10de80           1105536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003f    0x00007ffd15f29327
0x5ffe50:    0x00007ff6dc447050    0x00007ff6dc4414b0
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/32xb 0x7ff6dc443000
0x7ff6dc443000 <__data_start__>:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x7ff6dc443008 <Text+2>:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x7ff6dc443010 <Text+10>:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x7ff6dc443018 <Text+18>:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ecx`. Before, it held 4096 (in hex `0x1000`).
- **Registers:**  `rcx` was `0x1000` and is now `0x0`. `rip` was `0x7ff6dc441456` and is now `0x7ff6dc441458`. The instruction is 2 bytes long (`31 c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 44, line 65: `mov r8d, RESERVE_COMMIT`

*place 3: what to do*

```text
(gdb) x/i $rip
=> 0x7ff6dc441458 <Get_Pages.Get_Pages_Push_Registers+8>:    mov    r8d,0x3000
(gdb) stepi
(gdb) info registers
  rax 0x7ff6dc447190     140698234155408      * r8  0x3000             12288                * rip    0x7ff6dc44145e     <Get_Pages.Get_Page…
  rbx 0x7ff6dc447050     140698234155088        r9  0x112e48           1125960                eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0xe8f27ad46bc2     256128140471234        cs     0x33               51
  rdx 0x1000             4096                   r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10df00           1105664                es     0x2b               43
  rbp 0x7ff6dc447058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x10de80           1105536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003f    0x00007ffd15f29327
0x5ffe50:    0x00007ff6dc447050    0x00007ff6dc4414b0
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/32xb 0x7ff6dc443000
0x7ff6dc443000 <__data_start__>:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x7ff6dc443008 <Text+2>:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x7ff6dc443010 <Text+10>:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x7ff6dc443018 <Text+18>:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 12288 (in hex `0x3000`) into `r8d`. That fills 4 bytes. Before, `r8d` held `0x116da0`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x116da0` and is now `0x3000`. `rip` was `0x7ff6dc441458` and is now `0x7ff6dc44145e`. The instruction is 6 bytes long (`41 b8 00 30 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 44, line 66: `mov r9d, READ_WRITE`

*place 4: what is allowed*

```text
(gdb) x/i $rip
=> 0x7ff6dc44145e <Get_Pages.Get_Pages_Push_Registers+14>:    mov    r9d,0x4
(gdb) stepi
(gdb) info registers
  rax 0x7ff6dc447190     140698234155408        r8  0x3000             12288                * rip    0x7ff6dc441464     <Get_Pages.Get_Page…
  rbx 0x7ff6dc447050     140698234155088      * r9  0x4                4                      eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0xe8f27ad46bc2     256128140471234        cs     0x33               51
  rdx 0x1000             4096                   r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10df00           1105664                es     0x2b               43
  rbp 0x7ff6dc447058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x10de80           1105536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003f    0x00007ffd15f29327
0x5ffe50:    0x00007ff6dc447050    0x00007ff6dc4414b0
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/32xb 0x7ff6dc443000
0x7ff6dc443000 <__data_start__>:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x7ff6dc443008 <Text+2>:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x7ff6dc443010 <Text+10>:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x7ff6dc443018 <Text+18>:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `4` into `r9d`. That fills 4 bytes. Before, `r9d` held `0x112e48`. That old number is gone now. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x112e48` and is now `0x4`. `rip` was `0x7ff6dc44145e` and is now `0x7ff6dc441464`. The instruction is 6 bytes long (`41 b9 04 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 44, line 67: `call VirtualAlloc`

*ask Windows*

```text
(gdb) x/i $rip
=> 0x7ff6dc441464 <Get_Pages.Get_Pages_Push_Registers+20>:    call   0x7ff6dc4428b8 <VirtualAlloc>
(gdb) nexti
(gdb) info registers
* rax 0x970000           9895936              * r8  0x5ffde8           6290920              * rip    0x7ff6dc441469     <Get_Pages.Get_Page…
  rbx 0x7ff6dc447050     140698234155088      * r9  0x0                0                    * eflags 0x206              [ PF IF ]
* rcx 0x7ffd189766f4     140725016028916      * r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10df00           1105664                es     0x2b               43
  rbp 0x7ff6dc447058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x10de80           1105536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000970000    0x0000000000001000
0x5ffe40:    0x000000000000003f    0x00007ffd15f29327
0x5ffe50:    0x00007ff6dc447050    0x00007ff6dc4414b0
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/32xb 0x7ff6dc443000
0x7ff6dc443000 <__data_start__>:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x7ff6dc443008 <Text+2>:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x7ff6dc443010 <Text+10>:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x7ff6dc443018 <Text+18>:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `VirtualAlloc`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 9895936 (in hex `0x970000`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff6dc447190` and is now `0x970000`. `rcx` was `0x0` and is now `0x7ffd189766f4`. `rdx` was `0x1000` and is now `0x0`. `r8` was `0x3000` and is now `0x5ffde8`. `r9` was `0x4` and is now `0x0`. `r10` was `0xe8f27ad46bc2` and is now `0x0`. `r11` was `0x5ffe88` and is now `0x246`. `rip` was `0x7ff6dc441464` and is now `0x7ff6dc441469`. The instruction is 5 bytes long (`e8 4f 14 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 11 of 44, line 69: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6dc441469 <Get_Pages.Get_Pages_Pop_Registers>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x970000           9895936                r8  0x5ffde8           6290920              * rip    0x7ff6dc44146d     <Get_Pages.Get_Page…
  rbx 0x7ff6dc447050     140698234155088        r9  0x0                0                    * eflags 0x202              [ IF ]
  rcx 0x7ffd189766f4     140725016028916        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10df00           1105664                es     0x2b               43
  rbp 0x7ff6dc447058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x10de80           1105536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6dc4414b0    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6dc447050    0x00007ff6dc447050
0x5ffe88:    0x00007ff6dc4410c9    0x00007ff600000002
(gdb) x/32xb 0x7ff6dc443000
0x7ff6dc443000 <__data_start__>:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x7ff6dc443008 <Text+2>:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x7ff6dc443010 <Text+10>:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x7ff6dc443018 <Text+18>:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6290992 (in hex `0x5ffe30`). The processor calculates 6290992 + 40 = 6291032 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe30` and is now `0x5ffe58`. `rip` was `0x7ff6dc441469` and is now `0x7ff6dc44146d`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 12 of 44, line 70: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff6dc44146d <Get_Pages.Get_Pages_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x970000           9895936                r8  0x5ffde8           6290920              * rip    0x7ff6dc4414b0     <main+15>
  rbx 0x7ff6dc447050     140698234155088        r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ffd189766f4     140725016028916        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10df00           1105664                es     0x2b               43
  rbp 0x7ff6dc447058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x10de80           1105536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6dc447050
0x5ffe80:    0x00007ff6dc447050    0x00007ff6dc4410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/32xb 0x7ff6dc443000
0x7ff6dc443000 <__data_start__>:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x7ff6dc443008 <Text+2>:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x7ff6dc443010 <Text+10>:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x7ff6dc443018 <Text+18>:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6dc4414b0`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff6dc44146d` and is now `0x7ff6dc4414b0`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `b0 14 44 dc f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 13 of 44, line 125: `mov rbx, rax`

*keep the address*

```text
(gdb) x/i $rip
=> 0x7ff6dc4414b0 <main+15>:    mov    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x970000           9895936                r8  0x5ffde8           6290920              * rip    0x7ff6dc4414b3     <main+18>
* rbx 0x970000           9895936                r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ffd189766f4     140725016028916        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10df00           1105664                es     0x2b               43
  rbp 0x7ff6dc447058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x10de80           1105536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6dc447050
0x5ffe80:    0x00007ff6dc447050    0x00007ff6dc4410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/32xb 0x7ff6dc443000
0x7ff6dc443000 <__data_start__>:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x7ff6dc443008 <Text+2>:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x7ff6dc443010 <Text+10>:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x7ff6dc443018 <Text+18>:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rax` into `rbx`. The number is 9895936 (in hex `0x970000`). Before, `rbx` held `0x7ff6dc447050`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x7ff6dc447050` and is now `0x970000`. `rip` was `0x7ff6dc4414b0` and is now `0x7ff6dc4414b3`. The instruction is 3 bytes long (`48 89 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 44, line 126: `mov eax, [Machine_Code]`

*load the first four bytes*

```text
(gdb) x/i $rip
=> 0x7ff6dc4414b3 <main+18>:    mov    eax,DWORD PTR [rip+0x1b47]        # 0x7ff6dc443000 <__data_start__>
(gdb) x/4xb 0x7ff6dc443000
0x7ff6dc443000 <__data_start__>:    0xb8    0x2a    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x2ab8             10936                  r8  0x5ffde8           6290920              * rip    0x7ff6dc4414b9     <main+24>
  rbx 0x970000           9895936                r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ffd189766f4     140725016028916        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10df00           1105664                es     0x2b               43
  rbp 0x7ff6dc447058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x10de80           1105536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6dc447050
0x5ffe80:    0x00007ff6dc447050    0x00007ff6dc4410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6dc443000
0x7ff6dc443000 <__data_start__>:    0xb8    0x2a    0x00    0x00
(gdb) x/32xb 0x7ff6dc443000
0x7ff6dc443000 <__data_start__>:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x7ff6dc443008 <Text+2>:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x7ff6dc443010 <Text+10>:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x7ff6dc443018 <Text+18>:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6dc443000`. That is the place that we call `Machine_Code`. It copies 4 bytes from the memory at `[Machine_Code]` into `eax`. The number is 10936 (in hex `0x2ab8`). Before, `eax` held `0x970000`. That old number is gone now. The memory at `[Machine_Code]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x970000` and is now `0x2ab8`. `rip` was `0x7ff6dc4414b3` and is now `0x7ff6dc4414b9`. The instruction is 6 bytes long (`8b 05 47 1b 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6dc443000` (`Machine_Code`): `b8 2a 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 10936 (in hex `0x2ab8`).

#### Step 15 of 44, line 127: `mov [rbx], eax`

*copy them*

```text
(gdb) x/i $rip
=> 0x7ff6dc4414b9 <main+24>:    mov    DWORD PTR [rbx],eax
(gdb) x/4xb 0x970000
0x970000:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x2ab8             10936                  r8  0x5ffde8           6290920              * rip    0x7ff6dc4414bb     <main+26>
  rbx 0x970000           9895936                r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ffd189766f4     140725016028916        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10df00           1105664                es     0x2b               43
  rbp 0x7ff6dc447058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x10de80           1105536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6dc447050
0x5ffe80:    0x00007ff6dc447050    0x00007ff6dc4410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x970000
0x970000:    0xb8    0x2a    0x00    0x00
(gdb) x/32xb 0x7ff6dc443000
0x7ff6dc443000 <__data_start__>:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x7ff6dc443008 <Text+2>:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x7ff6dc443010 <Text+10>:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x7ff6dc443018 <Text+18>:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds 9895936 (in hex `0x970000`). That is the address: `0x970000`. It copies 4 bytes from `eax` into the memory at `[rbx]`. The number is 10936 (in hex `0x2ab8`). Before, the memory at `[rbx]` held `0`. That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff6dc4414b9` and is now `0x7ff6dc4414bb`. The instruction is 2 bytes long (`89 03`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x970000` were `00 00 00 00` and are now `b8 2a 00 00`. The lowest byte stands first. As a number that is 10936 (in hex `0x2ab8`).

#### Step 16 of 44, line 128: `mov ax, [Machine_Code+4]`

*load the last two bytes*

```text
(gdb) x/i $rip
=> 0x7ff6dc4414bb <main+26>:    mov    ax,WORD PTR [rip+0x1b42]        # 0x7ff6dc443004 <__data_start__+4>
(gdb) x/2xb 0x7ff6dc443004
0x7ff6dc443004 <__data_start__+4>:    0x00    0xc3
(gdb) stepi
(gdb) info registers
* rax 0xc300             49920                  r8  0x5ffde8           6290920              * rip    0x7ff6dc4414c2     <main+33>
  rbx 0x970000           9895936                r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ffd189766f4     140725016028916        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10df00           1105664                es     0x2b               43
  rbp 0x7ff6dc447058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x10de80           1105536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6dc447050
0x5ffe80:    0x00007ff6dc447050    0x00007ff6dc4410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/2xb 0x7ff6dc443004
0x7ff6dc443004 <__data_start__+4>:    0x00    0xc3
(gdb) x/32xb 0x7ff6dc443000
0x7ff6dc443000 <__data_start__>:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x7ff6dc443008 <Text+2>:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x7ff6dc443010 <Text+10>:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x7ff6dc443018 <Text+18>:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6dc443004`. That is the place that we call `Machine_Code+4`. It copies 2 bytes from the memory at `[Machine_Code+4]` into `ax`. The number is `0xc300` (with a sign that is -15616). Before, `ax` held 10936 (in hex `0x2ab8`). That old number is gone now. The memory at `[Machine_Code+4]` still holds its number, because `mov` only copies. `ax` is only 2 bytes of `rax`. The other bytes of `rax` stay as they were.
- **Registers:**  `rax` was `0x2ab8` and is now `0xc300`. `rip` was `0x7ff6dc4414bb` and is now `0x7ff6dc4414c2`. The instruction is 7 bytes long (`66 8b 05 42 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6dc443004` (`Machine_Code+4`): `00 c3`. The lowest byte stands first. Reading does not change them. As a number that is `0xc300` (with a sign that is -15616).

#### Step 17 of 44, line 129: `mov [rbx+4], ax`

*copy them*

```text
(gdb) x/i $rip
=> 0x7ff6dc4414c2 <main+33>:    mov    WORD PTR [rbx+0x4],ax
(gdb) x/2xb 0x970004
0x970004:    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0xc300             49920                  r8  0x5ffde8           6290920              * rip    0x7ff6dc4414c6     <main+37>
  rbx 0x970000           9895936                r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ffd189766f4     140725016028916        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10df00           1105664                es     0x2b               43
  rbp 0x7ff6dc447058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x10de80           1105536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6dc447050
0x5ffe80:    0x00007ff6dc447050    0x00007ff6dc4410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/2xb 0x970004
0x970004:    0x00    0xc3
(gdb) x/32xb 0x7ff6dc443000
0x7ff6dc443000 <__data_start__>:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x7ff6dc443008 <Text+2>:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x7ff6dc443010 <Text+10>:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x7ff6dc443018 <Text+18>:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds 9895936 (in hex `0x970000`). It calculates `rbx+0x4` and gets `0x970004`. It copies 2 bytes from `ax` into the memory at `[rbx+4]`. The number is `0xc300` (with a sign that is -15616). Before, the memory at `[rbx+4]` held `0`. That old number is gone now. `ax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff6dc4414c2` and is now `0x7ff6dc4414c6`. The instruction is 4 bytes long (`66 89 43 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x970004` were `00 00` and are now `00 c3`. The lowest byte stands first. As a number that is `0xc300` (with a sign that is -15616).

#### Step 18 of 44, line 130: `mov rcx, rbx`

*load the address*

```text
(gdb) x/i $rip
=> 0x7ff6dc4414c6 <main+37>:    mov    rcx,rbx
(gdb) stepi
(gdb) info registers
  rax 0xc300             49920                  r8  0x5ffde8           6290920              * rip    0x7ff6dc4414c9     <main+40>
  rbx 0x970000           9895936                r9  0x0                0                      eflags 0x202              [ IF ]
* rcx 0x970000           9895936                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10df00           1105664                es     0x2b               43
  rbp 0x7ff6dc447058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x10de80           1105536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6dc447050
0x5ffe80:    0x00007ff6dc447050    0x00007ff6dc4410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/32xb 0x7ff6dc443000
0x7ff6dc443000 <__data_start__>:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x7ff6dc443008 <Text+2>:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x7ff6dc443010 <Text+10>:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x7ff6dc443018 <Text+18>:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rcx`. The number is 9895936 (in hex `0x970000`). Before, `rcx` held `0x7ffd189766f4`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x7ffd189766f4` and is now `0x970000`. `rip` was `0x7ff6dc4414c6` and is now `0x7ff6dc4414c9`. The instruction is 3 bytes long (`48 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 44, line 131: `mov edx, READ_EXECUTE`

*it may run now*

```text
(gdb) x/i $rip
=> 0x7ff6dc4414c9 <main+40>:    mov    edx,0x20
(gdb) stepi
(gdb) info registers
  rax 0xc300             49920                  r8  0x5ffde8           6290920              * rip    0x7ff6dc4414ce     <main+45>
  rbx 0x970000           9895936                r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x970000           9895936                r10 0x0                0                      cs     0x33               51
* rdx 0x20               32                     r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10df00           1105664                es     0x2b               43
  rbp 0x7ff6dc447058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x10de80           1105536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6dc447050
0x5ffe80:    0x00007ff6dc447050    0x00007ff6dc4410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/32xb 0x7ff6dc443000
0x7ff6dc443000 <__data_start__>:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x7ff6dc443008 <Text+2>:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x7ff6dc443010 <Text+10>:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x7ff6dc443018 <Text+18>:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 32 (in hex `0x20`) into `edx`. That fills 4 bytes. Before, `edx` held `0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x20`. `rip` was `0x7ff6dc4414c9` and is now `0x7ff6dc4414ce`. The instruction is 5 bytes long (`ba 20 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 44, line 132: `call Set_Rights`

*change the page*

```text
(gdb) x/i $rip
=> 0x7ff6dc4414ce <main+45>:    call   0x7ff6dc44146e <Set_Rights.Set_Rights_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0xc300             49920                  r8  0x5ffde8           6290920              * rip    0x7ff6dc44146e     <Set_Rights.Set_Rig…
  rbx 0x970000           9895936                r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x970000           9895936                r10 0x0                0                      cs     0x33               51
  rdx 0x20               32                     r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10df00           1105664                es     0x2b               43
  rbp 0x7ff6dc447058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x10de80           1105536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6dc4414d3    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6dc447050    0x00007ff6dc447050
0x5ffe88:    0x00007ff6dc4410c9    0x00007ff600000002
(gdb) x/32xb 0x7ff6dc443000
0x7ff6dc443000 <__data_start__>:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x7ff6dc443008 <Text+2>:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x7ff6dc443010 <Text+10>:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x7ff6dc443018 <Text+18>:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6dc4414d3`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Set_Rights`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff6dc4414ce` and is now `0x7ff6dc44146e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `d3 14 44 dc f6 7f 00 00`. As a number that is `0x7ff6dc4414d3`.

#### Step 21 of 44, line 83: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6dc44146e <Set_Rights.Set_Rights_Push_Registers>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0xc300             49920                  r8  0x5ffde8           6290920              * rip    0x7ff6dc441472     <Set_Rights.Set_Rig…
  rbx 0x970000           9895936                r9  0x0                0                    * eflags 0x206              [ PF IF ]
  rcx 0x970000           9895936                r10 0x0                0                      cs     0x33               51
  rdx 0x20               32                     r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10df00           1105664                es     0x2b               43
  rbp 0x7ff6dc447058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe30           0x5ffe30               r15 0x10de80           1105536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000970000    0x0000000000001000
0x5ffe40:    0x000000000000003f    0x00007ffd15f29327
0x5ffe50:    0x00007ff6dc447050    0x00007ff6dc4414d3
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/32xb 0x7ff6dc443000
0x7ff6dc443000 <__data_start__>:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x7ff6dc443008 <Text+2>:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x7ff6dc443010 <Text+10>:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x7ff6dc443018 <Text+18>:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291032 (in hex `0x5ffe58`). The processor calculates 6291032 − 40 = 6290992 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe30`. `rip` was `0x7ff6dc44146e` and is now `0x7ff6dc441472`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 22 of 44, line 84: `mov r8d, edx`

*place 3: what is allowed*

```text
(gdb) x/i $rip
=> 0x7ff6dc441472 <Set_Rights.Set_Rights_Push_Registers+4>:    mov    r8d,edx
(gdb) stepi
(gdb) info registers
  rax 0xc300             49920                * r8  0x20               32                   * rip    0x7ff6dc441475     <Set_Rights.Set_Rig…
  rbx 0x970000           9895936                r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x970000           9895936                r10 0x0                0                      cs     0x33               51
  rdx 0x20               32                     r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10df00           1105664                es     0x2b               43
  rbp 0x7ff6dc447058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x10de80           1105536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000970000    0x0000000000001000
0x5ffe40:    0x000000000000003f    0x00007ffd15f29327
0x5ffe50:    0x00007ff6dc447050    0x00007ff6dc4414d3
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/32xb 0x7ff6dc443000
0x7ff6dc443000 <__data_start__>:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x7ff6dc443008 <Text+2>:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x7ff6dc443010 <Text+10>:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x7ff6dc443018 <Text+18>:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `edx` into `r8d`. The number is 32 (in hex `0x20`). Before, `r8d` held `0x5ffde8`. That old number is gone now. `edx` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x5ffde8` and is now `0x20`. `rip` was `0x7ff6dc441472` and is now `0x7ff6dc441475`. The instruction is 3 bytes long (`41 89 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 44, line 85: `mov edx, PAGE`

*place 2: how many bytes*

```text
(gdb) x/i $rip
=> 0x7ff6dc441475 <Set_Rights.Set_Rights_Push_Registers+7>:    mov    edx,0x1000
(gdb) stepi
(gdb) info registers
  rax 0xc300             49920                  r8  0x20               32                   * rip    0x7ff6dc44147a     <Set_Rights.Set_Rig…
  rbx 0x970000           9895936                r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x970000           9895936                r10 0x0                0                      cs     0x33               51
* rdx 0x1000             4096                   r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10df00           1105664                es     0x2b               43
  rbp 0x7ff6dc447058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x10de80           1105536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000970000    0x0000000000001000
0x5ffe40:    0x000000000000003f    0x00007ffd15f29327
0x5ffe50:    0x00007ff6dc447050    0x00007ff6dc4414d3
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/32xb 0x7ff6dc443000
0x7ff6dc443000 <__data_start__>:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x7ff6dc443008 <Text+2>:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x7ff6dc443010 <Text+10>:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x7ff6dc443018 <Text+18>:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 4096 (in hex `0x1000`) into `edx`. That fills 4 bytes. Before, `edx` held 32 (in hex `0x20`). That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x20` and is now `0x1000`. `rip` was `0x7ff6dc441475` and is now `0x7ff6dc44147a`. The instruction is 5 bytes long (`ba 00 10 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 44, line 86: `lea r9, [Old_Rights]`

*place 4: room for the old rights*

```text
(gdb) x/i $rip
=> 0x7ff6dc44147a <Set_Rights.Set_Rights_Push_Registers+12>:    lea    r9,[rip+0x5baf]        # 0x7ff6dc447030 <Old_Rights>
(gdb) stepi
(gdb) info registers
  rax 0xc300             49920                  r8  0x20               32                   * rip    0x7ff6dc441481     <Set_Rights.Set_Rig…
  rbx 0x970000           9895936              * r9  0x7ff6dc447030     140698234155056        eflags 0x206              [ PF IF ]
  rcx 0x970000           9895936                r10 0x0                0                      cs     0x33               51
  rdx 0x1000             4096                   r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10df00           1105664                es     0x2b               43
  rbp 0x7ff6dc447058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x10de80           1105536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000970000    0x0000000000001000
0x5ffe40:    0x000000000000003f    0x00007ffd15f29327
0x5ffe50:    0x00007ff6dc447050    0x00007ff6dc4414d3
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/32xb 0x7ff6dc443000
0x7ff6dc443000 <__data_start__>:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x7ff6dc443008 <Text+2>:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x7ff6dc443010 <Text+10>:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x7ff6dc443018 <Text+18>:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6dc447030` goes into `r9`.
- **Registers:**  `r9` was `0x0` and is now `0x7ff6dc447030`. `rip` was `0x7ff6dc44147a` and is now `0x7ff6dc441481`. The instruction is 7 bytes long (`4c 8d 0d af 5b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 44, line 87: `call VirtualProtect`

*tell Windows*

```text
(gdb) x/i $rip
=> 0x7ff6dc441481 <Set_Rights.Set_Rights_Push_Registers+19>:    call   0x7ff6dc4428a8 <VirtualProtect>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x5ffde8           6290920              * rip    0x7ff6dc441486     <Set_Rights.Set_Rig…
  rbx 0x970000           9895936              * r9  0x0                0                    * eflags 0x202              [ IF ]
* rcx 0x7ffd18976df4     140725016030708        r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10df00           1105664                es     0x2b               43
  rbp 0x7ff6dc447058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x10de80           1105536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000001000    0x0000000000970000
0x5ffe40:    0x0000000000970000    0x0000000000000001
0x5ffe50:    0x00007ff6dc447050    0x00007ff6dc4414d3
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
(gdb) x/32xb 0x7ff6dc443000
0x7ff6dc443000 <__data_start__>:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x7ff6dc443008 <Text+2>:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x7ff6dc443010 <Text+10>:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x7ff6dc443018 <Text+18>:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `VirtualProtect`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xc300` and is now `0x1`. `rcx` was `0x970000` and is now `0x7ffd18976df4`. `rdx` was `0x1000` and is now `0x0`. `r8` was `0x20` and is now `0x5ffde8`. `r9` was `0x7ff6dc447030` and is now `0x0`. `rip` was `0x7ff6dc441481` and is now `0x7ff6dc441486`. The instruction is 5 bytes long (`e8 22 14 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 26 of 44, line 89: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6dc441486 <Set_Rights.Set_Rights_Pop_Registers>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff6dc44148a     <Set_Rights.Set_Rig…
  rbx 0x970000           9895936                r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ffd18976df4     140725016030708        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10df00           1105664                es     0x2b               43
  rbp 0x7ff6dc447058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x10de80           1105536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6dc4414d3    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6dc447050    0x00007ff6dc447050
0x5ffe88:    0x00007ff6dc4410c9    0x00007ff600000002
(gdb) x/32xb 0x7ff6dc443000
0x7ff6dc443000 <__data_start__>:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x7ff6dc443008 <Text+2>:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x7ff6dc443010 <Text+10>:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x7ff6dc443018 <Text+18>:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6290992 (in hex `0x5ffe30`). The processor calculates 6290992 + 40 = 6291032 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe30` and is now `0x5ffe58`. `rip` was `0x7ff6dc441486` and is now `0x7ff6dc44148a`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 27 of 44, line 90: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff6dc44148a <Set_Rights.Set_Rights_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffde8           6290920              * rip    0x7ff6dc4414d3     <main+50>
  rbx 0x970000           9895936                r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ffd18976df4     140725016030708        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10df00           1105664                es     0x2b               43
  rbp 0x7ff6dc447058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x10de80           1105536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6dc447050
0x5ffe80:    0x00007ff6dc447050    0x00007ff6dc4410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/32xb 0x7ff6dc443000
0x7ff6dc443000 <__data_start__>:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x7ff6dc443008 <Text+2>:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x7ff6dc443010 <Text+10>:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x7ff6dc443018 <Text+18>:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6dc4414d3`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff6dc44148a` and is now `0x7ff6dc4414d3`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `d3 14 44 dc f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 28 of 44, line 133: `call rbx`

*run the bytes*

```text
(gdb) x/i $rip
=> 0x7ff6dc4414d3 <main+50>:    call   rbx
(gdb) nexti
(gdb) info registers
* rax 0x2a               42                     r8  0x5ffde8           6290920              * rip    0x7ff6dc4414d5     <main+52>
  rbx 0x970000           9895936                r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ffd18976df4     140725016030708        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10df00           1105664                es     0x2b               43
  rbp 0x7ff6dc447058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x10de80           1105536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6dc447050
0x5ffe80:    0x00007ff6dc447050    0x00007ff6dc4410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/32xb 0x7ff6dc443000
0x7ff6dc443000 <__data_start__>:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x7ff6dc443008 <Text+2>:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x7ff6dc443010 <Text+10>:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x7ff6dc443018 <Text+18>:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `rbx`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 42 (in hex `0x2a`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x2a`. `rip` was `0x7ff6dc4414d3` and is now `0x7ff6dc4414d5`. The instruction is 2 bytes long (`ff d3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 29 of 44, line 134: `mov edx, eax`

*load the answer*

```text
(gdb) x/i $rip
=> 0x7ff6dc4414d5 <main+52>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x2a               42                     r8  0x5ffde8           6290920              * rip    0x7ff6dc4414d7     <main+54>
  rbx 0x970000           9895936                r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ffd18976df4     140725016030708        r10 0x0                0                      cs     0x33               51
* rdx 0x2a               42                     r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10df00           1105664                es     0x2b               43
  rbp 0x7ff6dc447058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x10de80           1105536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6dc447050
0x5ffe80:    0x00007ff6dc447050    0x00007ff6dc4410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/32xb 0x7ff6dc443000
0x7ff6dc443000 <__data_start__>:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x7ff6dc443008 <Text+2>:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x7ff6dc443010 <Text+10>:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x7ff6dc443018 <Text+18>:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is 42 (in hex `0x2a`). Before, `edx` held `0`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x2a`. `rip` was `0x7ff6dc4414d5` and is now `0x7ff6dc4414d7`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 44, line 135: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6dc4414d7 <main+54>:    lea    rcx,[rip+0x1b28]        # 0x7ff6dc443006 <Text>
(gdb) stepi
(gdb) info registers
  rax 0x2a               42                     r8  0x5ffde8           6290920              * rip    0x7ff6dc4414de     <main+61>
  rbx 0x970000           9895936                r9  0x0                0                      eflags 0x202              [ IF ]
* rcx 0x7ff6dc443006     140698234138630        r10 0x0                0                      cs     0x33               51
  rdx 0x2a               42                     r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10df00           1105664                es     0x2b               43
  rbp 0x7ff6dc447058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x10de80           1105536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6dc447050
0x5ffe80:    0x00007ff6dc447050    0x00007ff6dc4410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/32xb 0x7ff6dc443000
0x7ff6dc443000 <__data_start__>:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x7ff6dc443008 <Text+2>:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x7ff6dc443010 <Text+10>:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x7ff6dc443018 <Text+18>:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6dc443006` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x7ffd18976df4` and is now `0x7ff6dc443006`. `rip` was `0x7ff6dc4414d7` and is now `0x7ff6dc4414de`. The instruction is 7 bytes long (`48 8d 0d 28 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 44, line 136: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6dc4414de <main+61>:    call   0x7ff6dc442640 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x19               25                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dc4414e3     <main+66>
  rbx 0x970000           9895936              * r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10df00           1105664                es     0x2b               43
  rbp 0x7ff6dc447058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x10de80           1105536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000002a
0x5ffe70:    0x00000000005ffde8    0x0000000000000000
0x5ffe80:    0x00007ff6dc447050    0x00007ff6dc4410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/32xb 0x7ff6dc443000
0x7ff6dc443000 <__data_start__>:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x7ff6dc443008 <Text+2>:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x7ff6dc443010 <Text+10>:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x7ff6dc443018 <Text+18>:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 25 (in hex `0x19`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x2a` and is now `0x19`. `rcx` was `0x7ff6dc443006` and is now `0x5ffdb0`. `rdx` was `0x2a` and is now `0x10000`. `r8` was `0x5ffde8` and is now `0x7ffffffffffffffc`. `r9` was `0x0` and is now `0x2042`. `r10` was `0x0` and is now `0x5ffa7e`. `r11` was `0x246` and is now `0x5ffcb0`. `rip` was `0x7ff6dc4414de` and is now `0x7ff6dc4414e3`. The instruction is 5 bytes long (`e8 5d 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 32 of 44, line 137: `mov rcx, rbx`

*load the address*

```text
(gdb) x/i $rip
=> 0x7ff6dc4414e3 <main+66>:    mov    rcx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x19               25                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dc4414e6     <main+69>
  rbx 0x970000           9895936                r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x970000           9895936                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10df00           1105664                es     0x2b               43
  rbp 0x7ff6dc447058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x10de80           1105536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000002a
0x5ffe70:    0x00000000005ffde8    0x0000000000000000
0x5ffe80:    0x00007ff6dc447050    0x00007ff6dc4410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/32xb 0x7ff6dc443000
0x7ff6dc443000 <__data_start__>:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x7ff6dc443008 <Text+2>:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x7ff6dc443010 <Text+10>:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x7ff6dc443018 <Text+18>:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rcx`. The number is 9895936 (in hex `0x970000`). Before, `rcx` held `0x5ffdb0`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x970000`. `rip` was `0x7ff6dc4414e3` and is now `0x7ff6dc4414e6`. The instruction is 3 bytes long (`48 89 d9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 44, line 138: `mov edx, PAGE`

*load the size*

```text
(gdb) x/i $rip
=> 0x7ff6dc4414e6 <main+69>:    mov    edx,0x1000
(gdb) stepi
(gdb) info registers
  rax 0x19               25                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dc4414eb     <main+74>
  rbx 0x970000           9895936                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x970000           9895936                r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x1000             4096                   r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10df00           1105664                es     0x2b               43
  rbp 0x7ff6dc447058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x10de80           1105536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000002a
0x5ffe70:    0x00000000005ffde8    0x0000000000000000
0x5ffe80:    0x00007ff6dc447050    0x00007ff6dc4410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/32xb 0x7ff6dc443000
0x7ff6dc443000 <__data_start__>:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x7ff6dc443008 <Text+2>:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x7ff6dc443010 <Text+10>:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x7ff6dc443018 <Text+18>:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 4096 (in hex `0x1000`) into `edx`. That fills 4 bytes. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x1000`. `rip` was `0x7ff6dc4414e6` and is now `0x7ff6dc4414eb`. The instruction is 5 bytes long (`ba 00 10 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 44, line 139: `call Free_Pages`

*give it back*

```text
(gdb) x/i $rip
=> 0x7ff6dc4414eb <main+74>:    call   0x7ff6dc44148b <Free_Pages.Free_Pages_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x19               25                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dc44148b     <Free_Pages.Free_Pa…
  rbx 0x970000           9895936                r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x970000           9895936                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x1000             4096                   r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10df00           1105664                es     0x2b               43
  rbp 0x7ff6dc447058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x10de80           1105536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6dc4414f0    0x00007ffd15fe9e20
0x5ffe68:    0x000000000000002a    0x00000000005ffde8
0x5ffe78:    0x0000000000000000    0x00007ff6dc447050
0x5ffe88:    0x00007ff6dc4410c9    0x00007ff600000002
(gdb) x/32xb 0x7ff6dc443000
0x7ff6dc443000 <__data_start__>:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x7ff6dc443008 <Text+2>:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x7ff6dc443010 <Text+10>:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x7ff6dc443018 <Text+18>:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6dc4414f0`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Free_Pages`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff6dc4414eb` and is now `0x7ff6dc44148b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `f0 14 44 dc f6 7f 00 00`. As a number that is `0x7ff6dc4414f0`.

#### Step 35 of 44, line 103: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6dc44148b <Free_Pages.Free_Pages_Push_Registers>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x19               25                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dc44148f     <Free_Pages.Free_Pa…
  rbx 0x970000           9895936                r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x970000           9895936                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x1000             4096                   r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10df00           1105664                es     0x2b               43
  rbp 0x7ff6dc447058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe30           0x5ffe30               r15 0x10de80           1105536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000001000    0x00000000005ffe68
0x5ffe40:    0x0000000000970000    0x0000000000000001
0x5ffe50:    0x000000000000003f    0x00007ff6dc4414f0
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000002a
(gdb) x/32xb 0x7ff6dc443000
0x7ff6dc443000 <__data_start__>:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x7ff6dc443008 <Text+2>:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x7ff6dc443010 <Text+10>:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x7ff6dc443018 <Text+18>:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291032 (in hex `0x5ffe58`). The processor calculates 6291032 − 40 = 6290992 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe30`. `rip` was `0x7ff6dc44148b` and is now `0x7ff6dc44148f`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 36 of 44, line 104: `xor edx, edx`

*place 2: 0 means everything*

```text
(gdb) x/i $rip
=> 0x7ff6dc44148f <Free_Pages.Free_Pages_Push_Registers+4>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x19               25                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dc441491     <Free_Pages.Free_Pa…
  rbx 0x970000           9895936                r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x970000           9895936                r10 0x5ffa7e           6290046                cs     0x33               51
* rdx 0x0                0                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10df00           1105664                es     0x2b               43
  rbp 0x7ff6dc447058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x10de80           1105536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000001000    0x00000000005ffe68
0x5ffe40:    0x0000000000970000    0x0000000000000001
0x5ffe50:    0x000000000000003f    0x00007ff6dc4414f0
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000002a
(gdb) x/32xb 0x7ff6dc443000
0x7ff6dc443000 <__data_start__>:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x7ff6dc443008 <Text+2>:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x7ff6dc443010 <Text+10>:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x7ff6dc443018 <Text+18>:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held 4096 (in hex `0x1000`).
- **Registers:**  `rdx` was `0x1000` and is now `0x0`. `rip` was `0x7ff6dc44148f` and is now `0x7ff6dc441491`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 44, line 105: `mov r8d, RELEASE`

*place 3: what to do*

```text
(gdb) x/i $rip
=> 0x7ff6dc441491 <Free_Pages.Free_Pages_Push_Registers+6>:    mov    r8d,0x8000
(gdb) stepi
(gdb) info registers
  rax 0x19               25                   * r8  0x8000             32768                * rip    0x7ff6dc441497     <Free_Pages.Free_Pa…
  rbx 0x970000           9895936                r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x970000           9895936                r10 0x5ffa7e           6290046                cs     0x33               51
  rdx 0x0                0                      r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10df00           1105664                es     0x2b               43
  rbp 0x7ff6dc447058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x10de80           1105536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000001000    0x00000000005ffe68
0x5ffe40:    0x0000000000970000    0x0000000000000001
0x5ffe50:    0x000000000000003f    0x00007ff6dc4414f0
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000002a
(gdb) x/32xb 0x7ff6dc443000
0x7ff6dc443000 <__data_start__>:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x7ff6dc443008 <Text+2>:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x7ff6dc443010 <Text+10>:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x7ff6dc443018 <Text+18>:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 32768 (in hex `0x8000`) into `r8d`. That fills 4 bytes. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x8000`. `rip` was `0x7ff6dc441491` and is now `0x7ff6dc441497`. The instruction is 6 bytes long (`41 b8 00 80 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 44, line 106: `call VirtualFree`

*tell Windows*

```text
(gdb) x/i $rip
=> 0x7ff6dc441497 <Free_Pages.Free_Pages_Push_Registers+12>:    call   0x7ff6dc4428b0 <VirtualFree>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x5ffdf8           6290936              * rip    0x7ff6dc44149c     <Free_Pages.Free_Pa…
  rbx 0x970000           9895936              * r9  0x0                0                    * eflags 0x202              [ IF ]
* rcx 0x7ffd189767b4     140725016029108      * r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10df00           1105664                es     0x2b               43
  rbp 0x7ff6dc447058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x10de80           1105536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x0000000000001000    0x0000000000970000
0x5ffe40:    0x0000000000970000    0x0000000000000001
0x5ffe50:    0x000000000000003f    0x00007ff6dc4414f0
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000002a
(gdb) x/32xb 0x7ff6dc443000
0x7ff6dc443000 <__data_start__>:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x7ff6dc443008 <Text+2>:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x7ff6dc443010 <Text+10>:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x7ff6dc443018 <Text+18>:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `VirtualFree`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x19` and is now `0x1`. `rcx` was `0x970000` and is now `0x7ffd189767b4`. `r8` was `0x8000` and is now `0x5ffdf8`. `r9` was `0x2042` and is now `0x0`. `r10` was `0x5ffa7e` and is now `0x0`. `r11` was `0x5ffcb0` and is now `0x246`. `rip` was `0x7ff6dc441497` and is now `0x7ff6dc44149c`. The instruction is 5 bytes long (`e8 14 14 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 39 of 44, line 108: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6dc44149c <Free_Pages.Free_Pages_Pop_Registers>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffdf8           6290936              * rip    0x7ff6dc4414a0     <Free_Pages.Free_Pa…
  rbx 0x970000           9895936                r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ffd189767b4     140725016029108        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10df00           1105664                es     0x2b               43
  rbp 0x7ff6dc447058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x10de80           1105536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6dc4414f0    0x00007ffd15fe9e20
0x5ffe68:    0x000000000000002a    0x00000000005ffde8
0x5ffe78:    0x0000000000000000    0x00007ff6dc447050
0x5ffe88:    0x00007ff6dc4410c9    0x00007ff600000002
(gdb) x/32xb 0x7ff6dc443000
0x7ff6dc443000 <__data_start__>:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x7ff6dc443008 <Text+2>:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x7ff6dc443010 <Text+10>:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x7ff6dc443018 <Text+18>:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6290992 (in hex `0x5ffe30`). The processor calculates 6290992 + 40 = 6291032 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe30` and is now `0x5ffe58`. `rip` was `0x7ff6dc44149c` and is now `0x7ff6dc4414a0`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 40 of 44, line 109: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff6dc4414a0 <Free_Pages.Free_Pages_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x5ffdf8           6290936              * rip    0x7ff6dc4414f0     <main.main_Pop_Regi…
  rbx 0x970000           9895936                r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ffd189767b4     140725016029108        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x10df00           1105664                es     0x2b               43
  rbp 0x7ff6dc447058     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x10de80           1105536                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x000000000000002a
0x5ffe70:    0x00000000005ffde8    0x0000000000000000
0x5ffe80:    0x00007ff6dc447050    0x00007ff6dc4410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/32xb 0x7ff6dc443000
0x7ff6dc443000 <__data_start__>:    0xb8    0x2a    0x00    0x00    0x00    0xc3    0x74    0x68
0x7ff6dc443008 <Text+2>:    0x65    0x20    0x6e    0x65    0x77    0x20    0x66    0x75
0x7ff6dc443010 <Text+10>:    0x6e    0x63    0x74    0x69    0x6f    0x6e    0x20    0x73
0x7ff6dc443018 <Text+18>:    0x61    0x79    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6dc4414f0`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff6dc4414a0` and is now `0x7ff6dc4414f0`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `f0 14 44 dc f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

**This page shows the steps 1 to 40 of the 44 steps of `code42`.** You find all of them in the extra book [37-pages.pdf](../textbook/steps/37-pages.pdf).

---

## More Programs

The extra book [37-pages.pdf](../textbook/steps/37-pages.pdf) shows the steps of the other programs of this chapter, too: `broken` (25), `canvas` (185), `fixed` (30), `order` (22), `pages` (13), `plusone` (43).

[Back to Week 50](WEEK050.md)
