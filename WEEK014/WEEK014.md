# Week 14: Windows, Memory and Your Program: The Stack, the Heap and Threads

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

- Say what an operating system does and how a program asks it for something
- Turn an address of your program into a real place in memory
- Say what lies in the sections, on the stack and on the heap
- Follow `push`, `pop`, `call` and `ret` in memory

This week belongs to **Chapter 11: Windows, memory and your program** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the second half of the chapter.

## Review from Week 13

Last week was about *Windows, Memory and Your Program: Kernel, Processes and Virtual Memory*. You should be able to explain these sentences in your own words:

- The kernel may do everything, your program may not
- A program asks the kernel for a service with a system `call`
- Many programs share the processors in small slices of time
- Every program has its own virtual memory

---

## Part 1: The map of a program

What does a process have in its memory? Several areas, and each has its own purpose:

![Figure](img/WEEK014-FIG01.svg)

*The areas of one real process. Low addresses are at the top. The empty parts are far larger than they look.*

The three green areas come from your program file. They are called sections:

|         |                                                              |
| ------- | ------------------------------------------------------------ |
| `.text` | The instructions. The pages may be read and run, but not written. So a mistake can’t destroy your code. |
| `.data` | Data with a value at the start, for example the words of a message. It lies in the file, byte by byte. |
| `.bss`  | Data that is 0 at the start. The file only says how many bytes are needed. A million zeros cost no space in the file. |

All three have a fixed size. It is decided when you build the program. But a program often doesn’t know in advance how much it will need. That is why there are two more areas, the stack and the heap. They are completely different, and you should know both of them well.

---

## Part 2: The stack

A stack is a pile. Think of plates. You put a plate on top, and you take the top one first. What came last goes first.

The stack of your program is an ordinary piece of memory. The only special thing is a register, `rsp`. It always holds the address of the top. That is all. There is no box in the hardware called “stack”. There is memory, and there is one number that points into it.

And one thing surprises everybody: **the stack grows down**, to smaller addresses. Putting something on it makes `rsp` smaller.

Two instructions work with it:

- `push rax` subtracts 8 from `rsp`, and then writes the 8 bytes of `rax` to the address in `rsp`.
- `pop rax` reads 8 bytes from the address in `rsp` into `rax`, and then adds 8 to `rsp`.

> **Stop and predict**
>
> `rsp` is `0x2000`, `rax` is 5 and `rcx` is 9. What do `rdx` and `rbx` hold at the end? And `rsp`?
>
> ```nasm
>   push      rax
>   push      rcx
>   pop       rdx
>   pop       rbx
> ```
>
> My answer: \_\_\_\_\_\_\_\_

![Figure](img/WEEK014-FIG02.svg)

*The stack after each line. The red cell is the one that `rsp` points at.*

`rdx` is 9 and `rbx` is 5. `rsp` is `0x2000` again.

Look at the last picture very carefully. The 9 and the 5 are **still there**. `pop` does not delete anything. It only moves `rsp`. But everything below `rsp` counts as free, and the next `push` will write over it. So never use what lies below `rsp`.

### What the stack is really for

Now the most important use. A function is called from many places. When it is finished, how does the processor know where to go back? It writes the address on the stack.

- `call Name` pushes the address of the instruction **behind** the call, and then puts the address of `Name` into `rip`.
- `ret` pops 8 bytes into `rip`.

Here is a real case. The `call` lies at `0x1020` and has five bytes, so the next instruction lies at `0x1025`:

| **Step**           | **rip after** | **rsp after** | **On top of the stack** |
| ------------------ | ------------- | ------------- | ----------------------- |
| before the call    | `0x1020`      | `0x2000`      | something older         |
| `call Name`        | `0x1100`      | `0x1FF8`      | `0x1025`, the way back  |
| the function works | …             | `0x1FF8`      | `0x1025`                |
| `ret`              | `0x1025`      | `0x2000`      | something older         |

If the function calls another function, that one puts its own way back on top. The pile grows with each call and shrinks with each return. The last call is always the first to end. That is why a pile is exactly the right thing.

Now you can also see what happens when a function pushes something and forgets to pop it. Then `ret` finds the wrong number on top, puts it into `rip`, and the processor runs into nowhere. `ret` can’t know better. It takes what lies there.

### Room for a function

A function often needs a few bytes only for itself. It takes them from the stack by making `rsp` smaller, and gives them back at the end:

```nasm
  sub       rsp, 40                                             ; reserve space on the stack
  add       rsp, 40                                             ; release the stack
```

You have seen such lines in many of our programs. The space costs one subtraction. It is the cheapest memory there is, and it is almost always in the cache. But it only lives until the function ends.

### How large is it?

The stack of our programs has 2 MB. The number stands in the program file, and the linker put it there. Windows gives real pages only when they are needed. Below the last used page lies a *guard page*. The first touch of it causes a page fault. Windows then adds this page to the stack and makes the next one the guard.

If the stack is full, because a function calls itself without end, for example, your program is ended. This is the famous stack overflow.

---

## Part 3: The heap

The stack has one strict rule: what came last goes first. But a game does not work like that. An enemy appears, a door opens, another enemy appears, the first one disappears. Things come and go in any order, and some are large.

For this there is the heap. It is a big area in which you can ask for a piece of any size, at any time, and give it back at any time.

The word means a disorderly pile, and that is right. The hardware knows nothing about it. There is no register for it. The heap is managed by a program, the allocator, which keeps notes about which pieces are used.

On Windows you call `HeapAlloc` with the number of bytes. It gives you the address of the piece in `rax`. With `HeapFree` you give it back.

### What the allocator does

Let us watch it. The heap has 160 bytes here. Each letter is a piece in use:

![Figure](img/WEEK014-FIG03.svg)

> **Stop and predict**
>
> 16 + 32 = 48 bytes are free now. Can E get 48 bytes?
>
> My answer: \_\_\_\_\_\_\_\_

No! A piece must lie in one row, and the largest free piece has only 32 bytes. This is called fragmentation. The heap is like a parking lot: there is space for a bus, but it is spread over two gaps.

Could the allocator push C a little to the left? No. Your program knows the address of C and has perhaps stored it in ten places. Nobody can find and change all of them.

The allocator needs its notes somewhere. Often it writes them directly before each piece: how long is it, is it free? These bytes belong to it and not to you. If you write one byte too far, you destroy the notes of the next piece. The program then crashes much later, at a completely different place. Such mistakes are among the hardest to find.

If the heap gets too small, the allocator asks the kernel for more pages. On Windows that is the function `VirtualAlloc`. So there are two steps: the kernel gives out whole pages, and the allocator cuts them into pieces. In chapter 39 you will write one yourself.

### The three mistakes with the heap

- **Never giving it back.** Your program needs more and more memory. This is a memory leak. At the end of the program Windows takes back everything, but a game can run for hours.
- **Using it after giving it back.** The address still works, but perhaps somebody else lives there now.
- **Giving it back twice.** The notes of the allocator get mixed up.

---

## Part 4: Which memory for what?

|                        | **Register**            | **`.data`, `.bss`**     | **Stack**                | **Heap**               |
| ---------------------- | ----------------------- | ----------------------- | ------------------------ | ---------------------- |
| **how much**           | 16 numbers              | fixed when you build    | a few MB                 | many GB                |
| **how long**           | until you overwrite it  | as long as the program  | until the function ends  | until you free it      |
| **who manages it**     | you                     | the linker              | `rsp`                    | the allocator          |
| **cost of getting it** | nothing                 | nothing                 | one `sub`                | a function call        |
| **good for**           | what you need right now | tables, texts, settings | ways back, small helpers | maps, pictures, sounds |

Stack and heap lie in the same kind of memory, in the same chips. One is not made of faster parts. The stack is only often faster because it uses the same few addresses again and again, so they are in the cache.

---

## Part 5: Threads

A process can have several workers. Each one is called a thread. Each thread has its own registers, its own `rip` and its own stack. But all of them share the code, the data and the heap.

That is practical, because they can work on the same things. It is dangerous for the same reason. If two threads change the same number at the same time, one change can be lost. In chapter 45 we will do exactly that, on purpose, and then repair it.

---

## Part 6: The code of this lesson

Enough theory. This program shows five addresses of itself: its code, its data, its empty room, a piece of heap, and the top of the stack.

**`WEEK014/where.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern GetProcessHeap                                           ; gives the heap of the program
extern HeapAlloc                                                ; gets memory from a heap
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

HEAP_BYTES                    equ 64                            ; bytes that we want from the heap

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Code:
  db        "code   %p", 10, 0                                  ; line for the code
Text_Data:
  db        "data   %p", 10, 0                                  ; line for the data
Text_Room:
  db        "room   %p", 10, 0                                  ; line for the empty room
Text_Heap:
  db        "heap   %p", 10, 0                                  ; line for the heap
Text_Stack:
  db        "stack  %p", 10, 0                                  ; line for the stack

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Room:
  resb      16                                                  ; 16 bytes

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows five addresses.
;
; @details One line for the code, the data, the empty room, the heap and the stack.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
.main_Code:
  lea       rcx, [Text_Code]                                    ; load address of the line
  lea       rdx, [main]                                         ; load address of the code
  call      printf                                              ; show it
.main_Data:
  lea       rcx, [Text_Data]                                    ; load address of the line
  lea       rdx, [Text_Code]                                    ; load address of the data
  call      printf                                              ; show it
.main_Room:
  lea       rcx, [Text_Room]                                    ; load address of the line
  lea       rdx, [Room]                                         ; load address of the empty room
  call      printf                                              ; show it
.main_Heap:
  call      GetProcessHeap                                      ; ask Windows for the heap
  mov       rcx, rax                                            ; load the heap
  xor       edx, edx                                            ; load no special wishes
  mov       r8d, HEAP_BYTES                                     ; load the number of bytes
  call      HeapAlloc                                           ; get them
  lea       rcx, [Text_Heap]                                    ; load address of the line
  mov       rdx, rax                                            ; load address of the new bytes
  call      printf                                              ; show it
.main_Stack:
  lea       rcx, [Text_Stack]                                   ; load address of the line
  mov       rdx, rsp                                            ; load address of the stack top
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

> **Not explained yet**
>
> - `sub`: subtracts (chapter 15)
> - `lea`: calculates an address (chapter 19)
> - `call`: goes to a function (chapter 25)
> - `mov`: copies a number (chapter 12)
> - `xor`: turns bits around, or makes a register 0 (chapter 21)
> - `add`: adds (chapter 15)
> - `ret`: goes back from a function (chapter 12)

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 where.asm
PS> gcc where.obj -o where.exe
PS> .\where.exe
code   00007FF671AF1450
data   00007FF671AF3000
room   00007FF671AF7030
heap   000001FA350485F0
stack  000000E675BFF690
PS> .\where.exe
code   00007FF671AF1450
data   00007FF671AF3000
room   00007FF671AF7030
heap   0000024AC0558050
stack  000000B1BC1FFCE0
```

You can discover a lot here:

- Code, data and room are close to each other, because they come from the same file. They lie in different pages, because each has other rights.
- Heap and stack are far away from each other.
- In the second run the heap and the stack have moved, but the code has not. Windows chooses the place of a program file once and usually keeps it until the computer is started again.

They move on purpose. An attacker who wants to misuse a mistake in your program must know where things lie. If they lie somewhere else each time, that is much harder. This is called ASLR.

**`WEEK014/where.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern GetProcessHeap                                           ; gives the heap of the program
extern HeapAlloc                                                ; gets memory from a heap
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

HEAP_BYTES                    equ 64                            ; bytes that we want from the heap

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Code:
  db        "code   %p", 10, 0                                  ; line for the code
Text_Data:
  db        "data   %p", 10, 0                                  ; line for the data
Text_Room:
  db        "room   %p", 10, 0                                  ; line for the empty room
Text_Heap:
  db        "heap   %p", 10, 0                                  ; line for the heap
Text_Stack:
  db        "stack  %p", 10, 0                                  ; line for the stack

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Room:
  resb      16                                                  ; 16 bytes

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows five addresses.
;
; @details One line for the code, the data, the empty room, the heap and the stack.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
.main_Code:
  lea       rcx, [Text_Code]                                    ; load address of the line
  lea       rdx, [main]                                         ; load address of the code
  call      printf                                              ; show it
.main_Data:
  lea       rcx, [Text_Data]                                    ; load address of the line
  lea       rdx, [Text_Code]                                    ; load address of the data
  call      printf                                              ; show it
.main_Room:
  lea       rcx, [Text_Room]                                    ; load address of the line
  lea       rdx, [Room]                                         ; load address of the empty room
  call      printf                                              ; show it
.main_Heap:
  call      GetProcessHeap                                      ; ask Windows for the heap
  mov       rcx, rax                                            ; load the heap
  xor       edx, edx                                            ; load no special wishes
  mov       r8d, HEAP_BYTES                                     ; load the number of bytes
  call      HeapAlloc                                           ; get them
  lea       rcx, [Text_Heap]                                    ; load address of the line
  mov       rdx, rax                                            ; load address of the new bytes
  call      printf                                              ; show it
.main_Stack:
  lea       rcx, [Text_Stack]                                   ; load address of the line
  mov       rdx, rsp                                            ; load address of the stack top
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

> **Not explained yet**
>
> - `sub`: subtracts (chapter 15)
> - `lea`: calculates an address (chapter 19)
> - `call`: goes to a function (chapter 25)
> - `mov`: copies a number (chapter 12)
> - `xor`: turns bits around, or makes a register 0 (chapter 21)
> - `add`: adds (chapter 15)
> - `ret`: goes back from a function (chapter 12)

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

> **Try it**
>
> Run the program five times and write down the address of the stack. Which digits change, and which ones never do?
>
> Then take your own address of the code. Write it in binary, cut it into 9, 9, 9, 9 and 12 bits, and find the numbers for the four tables.

---

## Part 7: Common mistakes

- **“The stack is above the heap” or the other way around.** That depends on the system. In our run on Windows the stack has the smallest addresses. In many books it has the largest.
- **“`pop` deletes the number.”** It only moves `rsp`.
- **“Memory that I free is empty.”** The old bytes stay until somebody writes there.
- **“Address `0x20000` is a place in the chip.”** It is a virtual address. Only the tables know the real place.

See every line of the programs of this chapter at work in [WEEK014a.md](WEEK014a.md).

---

## Part 8: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Where does it live?

Choose: register, `.text`, `.data`, `.bss`, stack or heap.

| **What**                                   | **Place** |
| ------------------------------------------ | --------- |
| the words “Game over”                      |           |
| the instructions of your program           |           |
| the address to which a function returns    |           |
| a map whose size you learn from a file     |           |
| room for 64,000 points, all 0 at the start |           |
| the number that you add at this moment     |           |

### 2. Trace the stack

`rsp` is `0x3000`. `rax` is 1, `rbx` is 2 and `rcx` is 3. Draw the stack next to the table.

| **After this line** | **rax** | **rbx** | **rcx** | **rsp** |
| ------------------- | ------- | ------- | ------- | ------- |
| `push rax`          |         |         |         |         |
| `push rbx`          |         |         |         |         |
| `pop rcx`           |         |         |         |         |
| `push rcx`          |         |         |         |         |
| `push rax`          |         |         |         |         |
| `pop rbx`           |         |         |         |         |
| `pop rax`           |         |         |         |         |

### 3. Follow a call

At `0x1100` stands a `call` with five bytes. The function begins at `0x1500`. `rsp` is `0x2000`. What are `rip` and `rsp` after the `call`, and which number lies on top of the stack? What are `rip` and `rsp` after the `ret`?

### 4. Be the MMU

Cut the address `0x23ABC` into the number of its page and the place in the page. Then: how many pages do you need for 10,000 bytes?

### 5. Be the allocator

A heap has 128 bytes. A gets 48, B gets 32 and C gets 48. Then A and B are given back. Can D get 64 bytes? And after that, can E get 32? Draw the heap after each step.

### 6. For the game

Three games have three different mistakes with the heap. Name them.

1. Each new level gets memory for its map. The memory of the old level is never given back.
2. An enemy is defeated, and its memory is given back. A moment later the game still looks at the health of this enemy.
3. Two parts of a game both think that they must clean up the same picture.

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 9: Review

1. What can code in ring 0 do that code in ring 3 can’t?
2. Why can two programs use the same address without problems?
3. How many bytes does a page have, and how many bits of the address choose the byte in it?
4. `rsp` is `0x5000`. What is it after three pushes and one pop?
5. Which two things does `call` do?
6. Why does `.bss` need almost no space in the file?
7. 100 bytes of the heap are free, but you can’t get 60. Why?
8. Which area would you use for a map with 10 MB that is loaded from a file?
9. *Chapter 10:* Why are small things on the stack usually fast?
10. *Chapter 9:* What does `ret` change?

---

## Part 10: The Programs of This Week

All programs of this chapter lie in the folder `WEEK014`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK014
```

| Program | What it does |
| --- | --- |
| [where.asm](where.asm) | Shows at which addresses the parts of a program lie in memory. |

Build a program and run it like this:

```powershell
PS> nasm -f win64 where.asm
PS> gcc where.obj -o where.exe
PS> .\where.exe
```

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK014a.md](WEEK014a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [11-system.pdf](../textbook/steps/11-system.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. A program has sections for code and data.
2. The stack grows to lower addresses.
3. `push` and `call` make `rsp` smaller, `pop` and `ret` make it larger.
4. The heap is for data that lives longer than a function.

---

## Glossary

|                      |                                                              |
| -------------------- | ------------------------------------------------------------ |
| **kernel**           | The core of the operating system. It runs in ring 0.         |
| **system call**      | The way to ask the kernel for something.                     |
| **process**          | A program that runs, with its own memory.                    |
| **context switch**   | The kernel saves the registers of one process and loads those of another. |
| **virtual address**  | An address as your program sees it.                          |
| **physical address** | The real place in the memory chips.                          |
| **page**             | 4,096 bytes that are translated together.                    |
| **TLB**              | A small cache for translations.                              |
| **page fault**       | An address could not be translated, and the kernel must decide. |
| **section**          | A part of the program file, such as `.text`, `.data` or `.bss`. |
| **stack**            | Memory in which the last thing goes first. `rsp` points at its top. |
| **heap**             | Memory from which you can get pieces of any size at any time. |
| **fragmentation**    | Free memory is cut into pieces that are too small.           |
| **thread**           | A worker in a process with its own registers and its own stack. |

This is the end of Part 1. You know what a computer is, from the electron to the process. Now you will tell it what to do.

---

## Additional Resources

- [Slides of this week](WEEK014-SLIDES.pdf)
- [Every step in GDB](WEEK014a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/11-system.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 13](../WEEK013/WEEK013.md) | [All weeks](../README.md#syllabus) | [Week 15](../WEEK015/WEEK015.md)
