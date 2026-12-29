# Week 65: Inside a Program File: The PE Format and the Linker

***

**LEGAL DISCLAIMER:**
The information, tools, and code provided in this repository and course are strictly for educational, research, and defensive purposes only.

You are explicitly prohibited from using any materials contained herein to access, test, modify, or exploit any device, network, or system that you do not own 100% or for which you do not have explicit, documented, and legally binding authorization to interact with.

By using this repository and course, you acknowledge and agree that:

1. Any illegal, unauthorized, or malicious use of this information is solely your responsibility.
2. The author(s) and contributor(s) of this repository and course shall not be held liable for any damages, legal repercussions, criminal charges, or unauthorized actions resulting from the use, misuse, or abuse of the contents herein.
3. You will comply with all applicable local, state, national, and international laws regarding cybersecurity and computer fraud.

**IF YOU DO NOT AGREE WITH THESE TERMS, DO NOT USE THIS REPOSITORY AND COURSE.**

***

## What You'll Learn This Week

By the end of this tutorial, you will be able to:

- Read the first bytes of a program
- Say what the linker does, byte by byte
- List the sections of your own program from inside
- Follow the way from the file to the first instruction

This week belongs to **Chapter 46: Inside a program file** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf).

## Review from Week 64

Last week was about *Threads: Locks, Deadlocks and Loading While the Game Goes On*. You should be able to explain these sentences in your own words:

- A lock lets only one thread through the door
- Always give the lock back
- The best lock is no lock
- Loading in the background keeps the game smooth

---

You have built many programs by now. But what is in such a file? Let us open one. There is no magic in it, only bytes. And at the end your program will read **itself**.

---

## Part 1: Three files

| **File**    | **Size**      | **What is in it**                            |
| ----------- | ------------- | -------------------------------------------- |
| `order.asm` | text          | what you have written                        |
| `order.obj` | 468 bytes     | your machine code, with holes                |
| `order.exe` | 135,943 bytes | everything that the system needs to start it |

The machine code of `main` has only 43 bytes. The rest is lists, names and start code. With `gcc -s` the names are left out, and the program has only 17,920 bytes.

---

## Part 2: The holes in the object file

NASM translates one file. It doesn’t know where the data will lie later, and it doesn’t know where `printf` is. So it leaves holes, and it writes a list: **here is a hole, and this name belongs into it.** An entry of this list is a relocation. The tool `objdump` belongs to GCC and shows both:

```powershell
PS> objdump -dr -M intel order.obj

   4:  0f b7 05 00 00 00 00    movzx  eax,WORD PTR [rip+0x0]
                7: IMAGE_REL_AMD64_REL32  .data
   b:  3d 4d 5a 00 00          cmp    eax,0x5a4d
  ...
  1f:  e8 00 00 00 00          call   24
                20: IMAGE_REL_AMD64_REL32  printf
```

You know `E8` from chapter 14: it is `call`, and four bytes with a distance follow. Here they are `00 00 00 00`. A hole! The line below says which name must go there. The linker puts all pieces one behind the other. Then every address is fixed, and it fills the holes:

```powershell
PS> objdump -d -M intel order.exe

   140001454:  0f b7 05 a5 1b 00 00    movzx  eax,WORD PTR [rip+0x1ba5]
   14000145b:  3d 4d 5a 00 00          cmp    eax,0x5a4d
   ...
   14000146f:  e8 4c 11 00 00          call   1400025c0 <printf>
```

Let us check the linker. The next instruction after `call` is at `0x14000146F` + 5 = `0x140001474`. The distance is `0x0000114C`. Together that is `0x1400025C0`, and there `printf` begins.

The other bytes are the same as before. This is all that linking is: **put pieces together, and calculate distances.**

---

## Part 3: The first bytes

```powershell
PS> Format-Hex order.exe

0000000000000000 4D 5A 90 00 03 00 00 00 04 00 00 00 FF FF 00 00
0000000000000010 B8 00 00 00 00 00 00 00 40 00 00 00 00 00 00 00
0000000000000020 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
0000000000000030 00 00 00 00 00 00 00 00 00 00 00 00 80 00 00 00
0000000000000040 0E 1F BA 0E 00 B4 09 CD 21 B8 01 4C CD 21 54 68
0000000000000050 69 73 20 70 72 6F 67 72 61 6D 20 63 61 6E 6E 6F
0000000000000060 74 20 62 65 20 72 75 6E 20 69 6E 20 44 4F 53 20
0000000000000070 6D 6F 64 65 2E 0D 0D 0A 24 00 00 00 00 00 00 00
0000000000000080 50 45 00 00 64 86 13 00 C5 AD 30 6B 00 80 01 00
```

(`Format-Hex` also shows the letters on the right. They are left out here.) Every program for Windows begins with `4D 5A`, the letters `MZ`. These are the initials of Mark Zbikowski, who worked on DOS at Microsoft. Then comes a tiny program for DOS, which only says that it can’t run in DOS. It is still there today, in every single file, after more than 30 years.

At place `0x3C` stands a number: `80 00 00 00`, so `0x80`. There the real header begins, with `PE`, *portable executable*. Behind it comes `64 86`. Read it from right to left: `8664`, the number for x64 processors. And `13 00` is `0x13`: 19 sections.

The program `header` reads its own file and looks at exactly these places. `GetModuleFileNameA` tells it where the file lies.

**`WEEK065/header.asm`**

```nasm
  call      Load_Myself                                         ; read the file
  lea       rbx, [Bytes]                                        ; load address of the bytes
  mov       r10d, [rbx+0x3C]                                    ; place of the header
  add       r10, rbx                                            ; address of the header
  movzx     edx, byte [rbx]                                     ; load the letter M
  movzx     r8d, byte [rbx+1]                                   ; load the letter Z
  movzx     r9d, byte [r10]                                     ; load the letter P
  movzx     eax, byte [r10+1]                                   ; load the letter E
  mov       [rsp+32], rax                                       ; place 5
  movzx     eax, word [r10+4]                                   ; load the kind of processor
  mov       [rsp+40], rax                                       ; place 6
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
```

**`WEEK065/header.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern fclose                                                   ; closes a file
extern fopen                                                    ; opens a file
extern fread                                                    ; reads bytes from a file
extern GetModuleFileNameA                                       ; gives the name of our own file
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

MOST                          equ 4096                          ; how much of the file we read

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Mode_Read:
  db        "rb", 0                                             ; read bytes
Text:
  db        "%c%c, %c%c, machine %04X", 10, 0                   ; line

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Bytes:
  resb      MOST                                                ; the beginning of the file
Path:
  resb      260                                                 ; name of the file

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Reads the beginning of its own file.
;
; @details The system knows where the file lies.
;
; @param   None
; @retval  eax  how many bytes were read
;
Load_Myself:
.Load_Myself_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  xor       ecx, ecx                                            ; place 1: 0 means this program
  lea       rdx, [Path]                                         ; place 2: room for the name
  mov       r8d, 260                                            ; place 3: size of the room
  call      GetModuleFileNameA                                  ; ask Windows
  lea       rcx, [Path]                                         ; load address of the name
  lea       rdx, [Mode_Read]                                    ; load address of the way
  call      fopen                                               ; open the file
  mov       rbx, rax                                            ; keep the file
  lea       rcx, [Bytes]                                        ; place 1: address in memory
  mov       edx, 1                                              ; place 2: bytes of one thing
  mov       r8d, MOST                                           ; place 3: how many things
  mov       r9, rbx                                             ; place 4: the file
  call      fread                                               ; read the beginning
  mov       rcx, rbx                                            ; load the file
  call      fclose                                              ; close it
.Load_Myself_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Shows the first signs of its own file.
;
; @details These bytes tell the system what kind of file it is.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 48                                             ; 32 bytes and places 5 and 6
  call      Load_Myself                                         ; read the file
  lea       rbx, [Bytes]                                        ; load address of the bytes
  mov       r10d, [rbx+0x3C]                                    ; place of the header
  add       r10, rbx                                            ; address of the header
  movzx     edx, byte [rbx]                                     ; load the letter M
  movzx     r8d, byte [rbx+1]                                   ; load the letter Z
  movzx     r9d, byte [r10]                                     ; load the letter P
  movzx     eax, byte [r10+1]                                   ; load the letter E
  mov       [rsp+32], rax                                       ; place 5
  movzx     eax, word [r10+4]                                   ; load the kind of processor
  mov       [rsp+40], rax                                       ; place 6
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 48                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 header.asm
PS> gcc header.obj -o header.exe
PS> .\header.exe
MZ, PE, machine 8664
```

---

## Part 4: The list of parts

Behind the header comes the list of sections. Each entry is a struct with 40 bytes. The first 8 are the name, at place 16 stands the size in the file. So our program can walk through the list:

**`WEEK065/sections.asm`**

```nasm
.main_Next:
  lea       rcx, [Text]                                         ; load address of the line
  mov       rdx, rbx                                            ; the name is the first field
  mov       r8d, [rbx+16]                                       ; load the size in the file
  call      printf                                              ; show it
  add       rbx, 40                                             ; every entry has 40 bytes
  dec       r12d                                                ; one entry less
  jnz       .main_Next                                          ; repeat for all
```

**`WEEK065/sections.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern fclose                                                   ; closes a file
extern fopen                                                    ; opens a file
extern fread                                                    ; reads bytes from a file
extern GetModuleFileNameA                                       ; gives the name of our own file
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

MOST                          equ 4096                          ; how much of the file we read

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Mode_Read:
  db        "rb", 0                                             ; read bytes
Text:
  db        "%-8.8s %6d bytes", 10, 0                           ; line for one section

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Bytes:
  resb      MOST                                                ; the beginning of the file
Path:
  resb      260                                                 ; name of the file

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Reads the beginning of its own file.
;
; @details The system knows where the file lies.
;
; @param   None
; @retval  eax  how many bytes were read
;
Load_Myself:
.Load_Myself_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  xor       ecx, ecx                                            ; place 1: 0 means this program
  lea       rdx, [Path]                                         ; place 2: room for the name
  mov       r8d, 260                                            ; place 3: size of the room
  call      GetModuleFileNameA                                  ; ask Windows
  lea       rcx, [Path]                                         ; load address of the name
  lea       rdx, [Mode_Read]                                    ; load address of the way
  call      fopen                                               ; open the file
  mov       rbx, rax                                            ; keep the file
  lea       rcx, [Bytes]                                        ; place 1: address in memory
  mov       edx, 1                                              ; place 2: bytes of one thing
  mov       r8d, MOST                                           ; place 3: how many things
  mov       r9, rbx                                             ; place 4: the file
  call      fread                                               ; read the beginning
  mov       rcx, rbx                                            ; load the file
  call      fclose                                              ; close it
.Load_Myself_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Walks through the list of sections or segments.
;
; @details Every entry is a struct with a fixed size.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  call      Load_Myself                                         ; read the file
  lea       rbx, [Bytes]                                        ; load address of the bytes
  mov       eax, [rbx+0x3C]                                     ; place of the header
  add       rbx, rax                                            ; go to the header
  movzx     r12d, word [rbx+6]                                  ; load the number of sections
  movzx     eax, word [rbx+20]                                  ; size of the second header
  lea       rbx, [rbx+rax+24]                                   ; the list begins behind it
.main_Next:
  lea       rcx, [Text]                                         ; load address of the line
  mov       rdx, rbx                                            ; the name is the first field
  mov       r8d, [rbx+16]                                       ; load the size in the file
  call      printf                                              ; show it
  add       rbx, 40                                             ; every entry has 40 bytes
  dec       r12d                                                ; one entry less
  jnz       .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 sections.asm
PS> gcc sections.obj -o sections.exe
PS> .\sections.exe
.text      6656 bytes
.data       512 bytes
.rdata     3072 bytes
.pdata     1024 bytes
.xdata      512 bytes
.bss          0 bytes
.idata     2560 bytes
.tls        512 bytes
.rsrc      1536 bytes
.reloc      512 bytes
/4         1536 bytes
/19       45056 bytes
...
```

| **Section**        | **What is in it**                                           |
| ------------------ | ----------------------------------------------------------- |
| `.text`            | machine code: yours, and the start code of the library      |
| `.data`            | data that you may change                                    |
| `.rdata`           | data that can only be read                                  |
| `.bss`             | 0 bytes in the file! Only its size is written down.         |
| `.idata`           | which functions we need from which files of Windows         |
| `.pdata`, `.xdata` | how to walk back through the stack after a crash            |
| `.tls`             | data that each thread has for itself                        |
| `.rsrc`            | resources, for example the icon                             |
| `.reloc`           | what must be changed if the program lies at another address |
| `/4`, `/19` …      | notes for the debugger. `gcc -s` leaves them out.           |

All sizes can be divided by 512, because the parts are filled up to whole blocks.

---

## Part 5: From the file to main

What happens after you press Enter?

1. The system opens the file and checks the first bytes.
2. It makes a new, empty address space with its own page tables.
3. It maps the parts of the file into it, each one with its own rights. Nothing is read yet. A page is loaded when somebody touches it for the first time.
4. It picks **a random address** for all this. An attacker should not know where anything lies. Because all our distances count from `rip`, the code works at every address. That is why `default rel` stands in every file of this book.
5. It looks at the list of libraries, `KERNEL32.dll` and some others with the name `api-ms-win-crt`, and maps them, too. The address of `printf` is written into a table in our program.
6. It makes the first thread with a stack, and jumps to the entry point. This is not `main`! It is the start code of the library. It prepares everything and calls `main`.
7. `main` returns with 0 in `eax`. The start code gives this number to the system. The system takes all pages back.

You have now seen every step from the text in your editor to the last byte in memory. There is nothing hidden left.

---

## Part 6: Code is data

`.text` may be read, not only run. So a program can look at its own machine code:

**`WEEK065/myself.asm`**

```nasm
.main_Next:
  lea       rax, [Triple]                                       ; load address of the function
  lea       rcx, [Form]                                         ; load address of the line
  movzx     edx, byte [rax+rbx]                                 ; load one byte of code
  call      printf                                              ; show it
  inc       ebx                                                 ; go to the next byte
  cmp       ebx, Triple_End-Triple                              ; compare with its size
  jl        .main_Next                                          ; repeat for all
```

**`WEEK065/myself.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen
extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Form:
  db        "%02X ", 0                                          ; one byte

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Multiplies a number by 3.
;
; @details It is never called. We only read it.
;
; @param   ecx  the number
; @retval  eax  three times the number
;
Triple:
.Triple_Calculate:
  lea       eax, [rcx+rcx*2]                                    ; one time and two times
  ret                                                           ; return to caller
Triple_End:

;
; @brief   Reads code as if it were data.
;
; @details Reading is allowed in .text, writing is not.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  xor       ebx, ebx                                            ; begin with byte 0
.main_Next:
  lea       rax, [Triple]                                       ; load address of the function
  lea       rcx, [Form]                                         ; load address of the line
  movzx     edx, byte [rax+rbx]                                 ; load one byte of code
  call      printf                                              ; show it
  inc       ebx                                                 ; go to the next byte
  cmp       ebx, Triple_End-Triple                              ; compare with its size
  jl        .main_Next                                          ; repeat for all
  mov       ecx, 10                                             ; load the letter
  call      putchar                                             ; end the line
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 myself.asm
PS> gcc myself.obj -o myself.exe
PS> .\myself.exe
8D 04 49 C3
```

`8D` is `lea`, and `C3` is `ret`. The loop runs `Triple_End - Triple` times. The names are addresses, and their difference is the size of the function.

---

## Part 7: The code of this lesson

**`WEEK065/header.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern fclose                                                   ; closes a file
extern fopen                                                    ; opens a file
extern fread                                                    ; reads bytes from a file
extern GetModuleFileNameA                                       ; gives the name of our own file
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

MOST                          equ 4096                          ; how much of the file we read

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Mode_Read:
  db        "rb", 0                                             ; read bytes
Text:
  db        "%c%c, %c%c, machine %04X", 10, 0                   ; line

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Bytes:
  resb      MOST                                                ; the beginning of the file
Path:
  resb      260                                                 ; name of the file

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Reads the beginning of its own file.
;
; @details The system knows where the file lies.
;
; @param   None
; @retval  eax  how many bytes were read
;
Load_Myself:
.Load_Myself_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  xor       ecx, ecx                                            ; place 1: 0 means this program
  lea       rdx, [Path]                                         ; place 2: room for the name
  mov       r8d, 260                                            ; place 3: size of the room
  call      GetModuleFileNameA                                  ; ask Windows
  lea       rcx, [Path]                                         ; load address of the name
  lea       rdx, [Mode_Read]                                    ; load address of the way
  call      fopen                                               ; open the file
  mov       rbx, rax                                            ; keep the file
  lea       rcx, [Bytes]                                        ; place 1: address in memory
  mov       edx, 1                                              ; place 2: bytes of one thing
  mov       r8d, MOST                                           ; place 3: how many things
  mov       r9, rbx                                             ; place 4: the file
  call      fread                                               ; read the beginning
  mov       rcx, rbx                                            ; load the file
  call      fclose                                              ; close it
.Load_Myself_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Shows the first signs of its own file.
;
; @details These bytes tell the system what kind of file it is.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 48                                             ; 32 bytes and places 5 and 6
  call      Load_Myself                                         ; read the file
  lea       rbx, [Bytes]                                        ; load address of the bytes
  mov       r10d, [rbx+0x3C]                                    ; place of the header
  add       r10, rbx                                            ; address of the header
  movzx     edx, byte [rbx]                                     ; load the letter M
  movzx     r8d, byte [rbx+1]                                   ; load the letter Z
  movzx     r9d, byte [r10]                                     ; load the letter P
  movzx     eax, byte [r10+1]                                   ; load the letter E
  mov       [rsp+32], rax                                       ; place 5
  movzx     eax, word [r10+4]                                   ; load the kind of processor
  mov       [rsp+40], rax                                       ; place 6
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 48                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

> **Try it**
>
> 1. Look at the first bytes of other programs with `hexdump` from chapter 40.
> 2. Put `times 10000 db 1` into `.data` of a program, and then `resb 10000` into `.bss`. How does the size of the file change each time?
> 3. Build a program with and without `-s` and compare the sizes. Where did the bytes go?

---

## Part 8: Common mistakes

- **`undefined reference to`.** The linker has a relocation with this name, but no file has the name. Often it is a typing mistake, or a library is missing.
- **`multiple definition of`.** Two files have the same public name.
- **Letters compared in the wrong order.** The first letter is in the lowest byte.
- **A place in the file is taken for an address in memory.** The two are different. The table of parts holds both.

See every line of the programs of this chapter at work in [WEEK065a.md](WEEK065a.md).

---

## Part 9: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Fill the hole

A `call` lies at `0x1200`. Its bytes are `E8 00 00 00 00`. The function lies at `0x1500`. Which four bytes does the linker write? Remember the length of the instruction.

### 2. Read a header

At place `0x3C` of a file stands `F0 00 00 00`. Where does the header begin? There you find `50 45 00 00 64 86 06 00`. What does each part mean?

### 3. Put the lines in order

The answer should be 1 if the first two bytes are `MZ`.

```nasm
[  ]  sete      al
[  ]  movzx     eax, word [Magic]
[  ]  movzx     eax, al
[  ]  cmp       eax, 0x5A4D
```

### 4. Be the repair shop

The file really begins with `MZ`, but the program says 0. Why?

**`WEEK065/broken.asm`**

```nasm
  xor       r10d, r10d                                          ; expect no
  cmp       word [Magic], 0x4D5A                                ; compare with MZ
  jne       .main_Show                                          ; it is something else
  mov       r10d, 1                                             ; yes, it is one
```

### 5. Which section?

Where does it belong: the text `"Game over"`, a picture buffer with 8 MB, the function `Move`, the number of points? And how many bytes does each one need in the file, if the texts and numbers are small and the function has 60 bytes?

### 6. Read the machine code

What does `Triple` do in the bytes `8D 04 49`? Write the last byte in binary and cut it into 2, 3 and 3 bits. They are the factor, the register that is multiplied, and the register that is added.

### 7. What kind of file is it?

Write `kind.asm` with a table of beginnings: `MZ` and `90 00`, `7F` and `ELF`, `89` and `PNG`, `PWAD`. A function gets the first four bytes and returns the address of a name, or “unknown”. Test it with five beginnings.

### 8. For the game

FighterVex asks each file if it is a WAD before it loads it. Which four letters are allowed at the beginning? What should the program do if somebody gives it a picture by mistake? Write down three more checks that are good before you believe a number from a file.

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 10: Review

1. What is a relocation?
2. What do the first two or four bytes of a program tell the system?
3. Why does `.bss` need no room in the file?
4. What is the entry point?
5. Why does the system choose a random address?
6. Who calls `main`?
7. *Chapter 14:* From where does the distance of a `call` count?
8. *Chapter 37:* Why may no page be written and run?
9. *Chapter 36:* How do you go to the next entry of a list of structs?

---

## Part 11: The Programs of This Week

All programs of this chapter lie in the folder `WEEK065`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK065
```

| Program | What it does |
| --- | --- |
| [broken.asm](broken.asm) | Exercise: this program has a mistake. Find it. |
| [fixed.asm](fixed.asm) | Solution: the repaired program. *(solution of an exercise)* |
| [header.asm](header.asm) | A program that looks at its own file. |
| [kind.asm](kind.asm) | Solution: what kind of file is it? *(solution of an exercise)* |
| [myself.asm](myself.asm) | Shows the machine code of one of its functions. |
| [order.asm](order.asm) | Exercise: the lines of this program are mixed in the book. *(solution of an exercise)* |
| [sections.asm](sections.asm) | Lists the sections of its own file. |

Build a program and run it like this:

```powershell
PS> nasm -f win64 broken.asm
PS> gcc broken.obj -o broken.exe
PS> .\broken.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK065a.md](WEEK065a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [46-exe.pdf](../textbook/steps/46-exe.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. An object file has holes that the linker fills.
2. A Windows program begins with MZ.
3. The header lists all sections.
4. Windows maps the file into memory and starts it at the entry point.
5. Code is data that may be executed.

---

## Glossary

|                 |                                                        |
| --------------- | ------------------------------------------------------ |
| **relocation**  | A note for the linker: this hole needs that address.   |
| **header**      | A struct at the beginning of a file that describes it. |
| **PE**          | The format of programs for Windows.                    |
| **entry point** | The address of the first instruction of a program.     |
| **library**     | A file with ready-made functions.                      |

---

## Additional Resources

- [Slides of this week](WEEK065-SLIDES.pdf)
- [Every step in GDB](WEEK065a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/46-exe.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 64](../WEEK064/WEEK064.md) | [All weeks](../README.md#syllabus) | [Week 66](../WEEK066/WEEK066.md)
