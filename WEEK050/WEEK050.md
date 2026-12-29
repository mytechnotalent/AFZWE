# Week 50: Pages: Virtual Memory and VirtualAlloc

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

- Explain what an address really is, down to the memory chip
- Cut an address into its five parts
- Ask the system for memory and give it back
- Write a function into memory while the program runs, and call it

This week belongs to **Chapter 37: Pages: asking Windows for memory** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf).

## Review from Week 49

Last week was about *Structs: Offsets, Padding and Data That Knows What to Do*. You should be able to explain these sentences in your own words:

- A field is a distance from the beginning
- Let NASM count the distances
- Empty bytes keep every field at an even address
- Order the fields from large to small
- An address of a function can stand in a struct

---

Until now all your data had its place before the program began, in `.data`, in `.bss` or on the stack. But how large is a level that the player chooses later? How many enemies will come? You need memory **while the program runs**. And memory doesn’t belong to you. It belongs to the system. So you have to ask.

To understand the question, you must learn a secret first.

---

## Part 1: The secret: your addresses are not real

Start two programs. In both of them a number lies at the address `0x7FF612345678`. One program writes 5 there, the other one writes 9. Then both read their number again. The first one finds 5, the second one finds 9. How can that be?

There are two different places in the memory chips. The addresses in your registers are only **names**. They are called virtual addresses. Between the processor’s instructions and the memory chips sits a part of the processor, the MMU, the memory management unit. It translates every address into a physical address, the real place on the chip. It does that for each single access, billions of times per second.

![Figure](img/WEEK050-FIG01.svg)

*The same address in two programs leads to two places.*

This has three great effects:

- **Protection.** No program can touch the memory of another one. It has no address for it.
- **Order.** The free places on the chip can be anywhere. For your program they look like one long piece.
- **More than there is.** The system can put pages that nobody uses onto the disk and bring them back when they are needed.

---

## Part 2: Pages

A table with an entry for every single byte would be larger than the memory itself. So memory is handled in pieces of 4,096 bytes. Such a piece is called a page. The table only says where each page lies. The place **inside** the page is not translated at all.

4,096 is 2 to the power of 12. So the last 12 bits of an address, three hex digits, are the place in the page. All other bits are the number of the page.

And even this table would be too large for all possible pages. So there is a tree of tables, four floors high. Each table has 512 entries, and 512 needs 9 bits:

![Figure](img/WEEK050-FIG02.svg)

*An address with 64 bits. Four times 9 bits choose an entry, 12 bits stay.*

**`WEEK050/parts.asm`**

```nasm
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
```

**`WEEK050/parts.asm`**

```nasm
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

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 parts.asm
PS> gcc parts.obj -o parts.exe
PS> .\parts.exe
table 4: entry 255
table 3: entry 472
table 2: entry 145
table 1: entry 325
place in the page: 1656
```

The processor takes entry 255 of the first table. There stands the address of the next table. In that one it takes entry 472, and so on. The last table gives the real address of the page. Then it adds 1,656. For **one** access to memory, four others would be necessary!

That would be terribly slow. So the processor keeps the last translations in a small, very fast memory, the TLB. Most of the time the answer is there already. This is one more reason to keep data together that you use together: many jumps between far places need many translations.

---

## Part 3: Asking for memory

On Windows the function is `VirtualAlloc`. It wants four things: an address (0 means *I don’t care*), the number of bytes, what to do, and what is allowed with the memory.

**`WEEK050/page.asm`**

```nasm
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
```

It returns the address of the first page. And with `VirtualFree` you give everything back. If there is no memory, `VirtualAlloc` gives 0. A careful program asks for that.

**`WEEK050/page.asm`**

```nasm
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

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 page.asm
PS> gcc page.obj -o page.exe
PS> .\page.exe
first 42, last 99, rest of the address 0
```

The rest of the address is 0, because a page always begins at a multiple of 4,096. In hex it ends with `000`. And the page is **empty**: all bytes are 0. The system must do that. Otherwise you could read what another program had left there, perhaps a password.

> **Stop and predict**
>
> You ask for 5,000 bytes. How many pages do you get?
>
> My answer: \_\_\_\_\_\_\_\_

Two pages, 8,192 bytes. There are no half pages.

> **Look deeper**
>
> There is one more rule on Windows: each call of `VirtualAlloc` begins at a multiple of 65,536. If you ask for one page, the 15 pages behind it stay without use, as addresses, not as memory. So nobody asks for single pages. You ask for a large piece and divide it yourself.

---

## Part 4: What is allowed

In the table each page has some more bits: may it be read? May it be written? May the processor run it as code? This is where the *Access violation* comes from. The processor finds a page without an entry, or with the wrong rights. It stops the instruction and calls the kernel. And the kernel ends the program.

**`WEEK050/readonly.asm`**

```nasm
  mov       dword [rbx], 7                                      ; this is allowed
  mov       rcx, rbx                                            ; load the address
  mov       edx, READ_ONLY                                      ; only reading from now on
  call      Set_Rights                                          ; change the page
  mov       eax, [rbx]                                          ; reading is allowed
  mov       dword [rbx], 8                                      ; this is not allowed
```

The last line crashes. Reading was fine, writing was not. The same happens if you write into `.text`, or into a text that a C program stores as a constant.

> **Look deeper**
>
> The kernel can also use such a stop for something good. When you ask for a gigabyte, the system says yes at once, but it doesn’t take any memory yet. Only when you touch a page for the first time, the processor finds no entry, the kernel takes a real page, clears it, writes the entry, and lets the instruction run again. Your program notices nothing. This is called a *page fault*, and most of them are completely normal.

---

## Part 5: A program that writes a program

In chapter 14 you learned that code is only bytes. `B8 2A 00 00 00` is `mov eax, 42`, and `C3` is `ret`. Now you can prove it. Take a page, copy these six bytes into it, and jump there:

**`WEEK050/code42.asm`**

```nasm
Machine_Code:
  db        0xB8, 42, 0, 0, 0                                   ; mov eax, 42
  db        0xC3                                                ; ret
```

```nasm
  mov       eax, [Machine_Code]                                 ; load the first four bytes
  mov       [rbx], eax                                          ; copy them
  mov       ax, [Machine_Code+4]                                ; load the last two bytes
  mov       [rbx+4], ax                                         ; copy them
  mov       rcx, rbx                                            ; load the address
  mov       edx, READ_EXECUTE                                   ; it may run now
  call      Set_Rights                                          ; change the page
  call      rbx                                                 ; run the bytes
```

**`WEEK050/code42.asm`**

```nasm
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

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 code42.asm
PS> gcc code42.obj -o code42.exe
PS> .\code42.exe
the new function says 42
```

There is no function in your source code that returns 42. It was born while the program ran.

Between the copy and the call, the program changes the rights of the page: first writing, then running, and **never both at the same time**. That is a rule for good programs. If somebody manages to write strange bytes into your data, for example with a buffer overflow, the processor refuses to run them.

This is not a toy. Your browser does it all day. It translates the programs of web pages into machine code and runs it at once. This is called a JIT compiler, from *just in time*.

---

## Part 6: The code of this lesson

**`WEEK050/page.asm`**

```nasm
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

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

> **Try it**
>
> 1. Ask for 100 pages. Write into the last byte of the last page.
> 2. Change the 42 in `Machine_Code`. Then try to write `lea eax, [rcx+rcx]` as bytes. NASM helps: build a small file with this line and look into it with `objdump -d -M intel`.
> 3. Use `gdb` with `code42`. Stop at `call rbx`, and look at the new function with `x/2i $rbx`.

---

## Part 7: Common mistakes

- **Too small and too large.** For 12 bytes a whole page is a waste. For small things there is the heap, which comes in the next chapter.
- **Memory is used after it was given back.** The page has no entry any more, and the program crashes.
- **The address from the system gets lost.** Then nobody can give the memory back.
- **The answer is not checked.** A system can say no.

See every line of the programs of this chapter at work in [WEEK050a.md](WEEK050a.md).

---

## Part 8: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Cut the address

Write the last 12 bits of each address in hex, and say if both addresses of a row lie in the same page.

| **Addresses**           | **Places in the page** | **The same page?** |
| ----------------------- | ---------------------- | ------------------ |
| `0x5000` and `0x5FFF`   |                        |                    |
| `0x5FFF` and `0x6000`   |                        |                    |
| `0x12345` and `0x12800` |                        |                    |

### 2. How many pages?

| **Bytes** | **Pages** | **Empty bytes** |
| --------- | --------- | --------------- |
| 1         |           |                 |
| 4,096     |           |                 |
| 4,097     |           |                 |
| 10,000    |           |                 |

### 3. Put the lines in order

The program uses the second one of two pages. Why is the answer 5, although nobody stored a number there before?

```nasm
[  ]  add       rbx, PAGE
[  ]  call      Get_Pages
[  ]  add       dword [rbx], 5
[  ]  mov       ecx, 2*PAGE
[  ]  mov       rbx, rax
```

### 4. Be the repair shop

The program should show 3. It crashes. Which line is right, but at the wrong place?

**`WEEK050/broken.asm`**

```nasm
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ecx, PAGE                                           ; load the size of one page
  call      Get_Pages                                           ; ask for it
  mov       rbx, rax                                            ; keep the address
  mov       dword [rbx], 3                                      ; store the number
  mov       rcx, rbx                                            ; load the address
  mov       edx, PAGE                                           ; load the size
  call      Free_Pages                                          ; give the page back
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, [rbx]                                          ; load the number
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

### 5. A picture

Write `pages.asm`. An old screen has 320 × 200 points, and each point needs 4 bytes. How many bytes is that, how many pages, and how many bytes stay empty? Round up with `add` and `shr`, and without a division.

### 6. Your own function

Write the bytes of a function that returns its first parameter plus 1. First think which instructions you need. Then let NASM tell you the bytes. Test them in `plusone.asm`, which you make from `code42.asm`.

### 7. For the game

Your 3D engine will draw its picture into a large piece of memory before it shows it. Such a piece is called a *framebuffer*. Make a small one: take a page from the system, fill 4 rows of 8 places with points, end every row with the byte 10, draw a box of four `#` into it, and show everything with a **single** call of `puts`. The finished program is `canvas.asm`. Why is it better to show the whole picture at once?

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 9: Review

1. What does the MMU do?
2. How large is a page?
3. Which bits of an address are never translated?
4. What is the TLB good for?
5. Why is new memory always empty?
6. Why should a page never be writable and runnable at once?
7. *Chapter 14:* Which byte is `ret`?
8. *Chapter 4:* How many bits are three hex digits?
9. *Chapter 11:* Who decides which program gets memory?

---

## Part 10: The Programs of This Week

All programs of this chapter lie in the folder `WEEK050`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK050
```

| Program | What it does |
| --- | --- |
| [broken.asm](broken.asm) | Exercise: this program has a mistake. Find it. |
| [canvas.asm](canvas.asm) | Solution: a picture made of letters in its own page. *(solution of an exercise)* |
| [code42.asm](code42.asm) | Writes a function byte by byte, and runs it. |
| [fixed.asm](fixed.asm) | Solution: the repaired program. *(solution of an exercise)* |
| [order.asm](order.asm) | Exercise: the lines of this program are mixed in the book. *(solution of an exercise)* |
| [page.asm](page.asm) | Asks the system for memory and gives it back. |
| [pages.asm](pages.asm) | Solution: how many pages does a picture need? *(solution of an exercise)* |
| [parts.asm](parts.asm) | Cuts an address into its five parts. |
| [plusone.asm](plusone.asm) | Writes a function that adds 1, byte by byte, and calls it. *(solution of an exercise)* |
| [readonly.asm](readonly.asm) | Writes into a page that may only be read. |

Build a program and run it like this:

```powershell
PS> nasm -f win64 broken.asm
PS> gcc broken.obj -o broken.exe
PS> .\broken.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK050a.md](WEEK050a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [37-pages.pdf](../textbook/steps/37-pages.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. Your addresses are virtual.
2. A page has 4,096 bytes.
3. Every page has rights: read, write, execute.
4. `VirtualAlloc` gives you pages, `VirtualFree` takes them back.
5. A forbidden access ends the program.

---

## Glossary

|                      |                                                      |
| -------------------- | ---------------------------------------------------- |
| **virtual address**  | The address that a program uses.                     |
| **physical address** | The real place on the memory chip.                   |
| **MMU**              | The part of the processor that translates addresses. |
| **page**             | A piece of memory with 4,096 bytes.                  |
| **TLB**              | A small memory for the last translations.            |
| **framebuffer**      | Memory that holds a whole picture.                   |

---

## Additional Resources

- [Slides of this week](WEEK050-SLIDES.pdf)
- [Every step in GDB](WEEK050a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/37-pages.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 49](../WEEK049/WEEK049.md) | [All weeks](../README.md#syllabus) | [Week 51](../WEEK051/WEEK051.md)
