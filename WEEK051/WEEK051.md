# Week 51: The Heap: malloc, free and Four Classic Mistakes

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

- Ask for a room of any size while the program runs
- Say who owns a room, and when it must be given back
- Build a list that grows by itself
- Recognize the four classic mistakes with memory

This week belongs to **Chapter 38: The heap** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf).

## Review from Week 50

Last week was about *Pages: Virtual Memory and VirtualAlloc*. You should be able to explain these sentences in your own words:

- Your addresses are virtual
- A page has 4,096 bytes
- Every page has rights: read, write, execute
- `VirtualAlloc` gives you pages, `VirtualFree` takes them back
- A forbidden access ends the program

---

A bullet leaves a gun. It needs 8 bytes for its place and its speed. A moment later it hits a wall, and nobody needs these bytes any more. A page with 4,096 bytes would be much too large for it, and asking the kernel each time would be much too slow.

For things like this there is the heap. A part of the C library asks the system for large pieces of memory, cuts them into small rooms and hands them to you. It works like a cloakroom in a theater: you get a place, you get a number, and when you leave, you give the number back.

---

## Part 1: malloc and free

Two functions are enough:

- `malloc` gets a number of bytes and returns the address of a room. The name comes from *memory allocate*. If there is no memory, it returns 0.
- `free` gets this address and takes the room back.

**`WEEK051/room.asm`**

```nasm
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ecx, 12                                             ; load the size in bytes
  call      malloc                                              ; ask for a room
  cmp       rax, 0                                              ; was there no room?
  je        .main_Pop_Registers                                 ; then stop
  mov       rbx, rax                                            ; keep the address
  mov       dword [rbx], 30                                     ; store the first number
  mov       dword [rbx+4], 12                                   ; store the second number
  mov       dword [rbx+8], 42                                   ; store the sum
  mov       edx, [rbx]                                          ; load the first number
  mov       r8d, [rbx+4]                                        ; load the second number
  mov       r9d, [rbx+8]                                        ; load the sum
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
  mov       rcx, rbx                                            ; load address of the room
  call      free                                                ; give it back
```

**`WEEK051/room.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern free                                                     ; gives room back to the heap
extern malloc                                                   ; gives room on the heap
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "%d + %d = %d", 10, 0                               ; line for the numbers

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Uses a room for three numbers.
;
; @details The address is only known while the program runs.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ecx, 12                                             ; load the size in bytes
  call      malloc                                              ; ask for a room
  cmp       rax, 0                                              ; was there no room?
  je        .main_Pop_Registers                                 ; then stop
  mov       rbx, rax                                            ; keep the address
  mov       dword [rbx], 30                                     ; store the first number
  mov       dword [rbx+4], 12                                   ; store the second number
  mov       dword [rbx+8], 42                                   ; store the sum
  mov       edx, [rbx]                                          ; load the first number
  mov       r8d, [rbx+4]                                        ; load the second number
  mov       r9d, [rbx+8]                                        ; load the sum
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
  mov       rcx, rbx                                            ; load address of the room
  call      free                                                ; give it back
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 room.asm
PS> gcc room.obj -o room.exe
PS> .\room.exe
30 + 12 = 42
```

The room has no name. No label in your source code leads to it. **The address in `rbx` is the only way.** If you lose it, the room still exists, but nobody can reach it any more.

The address always is a multiple of 16. So every kind of data can lie there. What is **in** the room at the start? Nobody knows. The room may have been used before, so there may be old numbers in it. Pages from the system are empty, but rooms from the heap are not.

---

## Part 2: The map of your program

Now you know all four places where data can live. This program asks each of them for an address:

**`WEEK051/places.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern free                                                     ; gives room back to the heap
extern malloc                                                   ; gives room on the heap
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Fixed:
  dd        1                                                   ; a number in .data
Text:
  db        "%-6s %p", 10, 0                                    ; line for one address
Name_Code:
  db        "code", 0                                           ; name of the first kind
Name_Data:
  db        "data", 0                                           ; name of the second kind
Name_Heap:
  db        "heap", 0                                           ; name of the third kind
Name_Stack:
  db        "stack", 0                                          ; name of the last kind

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows four addresses.
;
; @details They are different each time, because the system moves them.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ecx, 16                                             ; load the size of a small room
  call      malloc                                              ; ask for it
  mov       rbx, rax                                            ; keep the address
  lea       rcx, [Text]                                         ; load address of the line
  lea       rdx, [Name_Code]                                    ; load the name
  lea       r8, [main]                                          ; load address of this function
  call      printf                                              ; show it
  lea       rcx, [Text]                                         ; load address of the line
  lea       rdx, [Name_Data]                                    ; load the name
  lea       r8, [Fixed]                                         ; load address of the number
  call      printf                                              ; show it
  lea       rcx, [Text]                                         ; load address of the line
  lea       rdx, [Name_Heap]                                    ; load the name
  mov       r8, rbx                                             ; load address of the room
  call      printf                                              ; show it
  lea       rcx, [Text]                                         ; load address of the line
  lea       rdx, [Name_Stack]                                   ; load the name
  mov       r8, rsp                                             ; load address of the stack
  call      printf                                              ; show it
  mov       rcx, rbx                                            ; load address of the room
  call      free                                                ; give it back
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 places.asm
PS> gcc places.obj -o places.exe
PS> .\places.exe
code   00007FF65D041450
data   00007FF65D043000
heap   00000191944F29D0
stack  000000052CFFF970
```

Your numbers will be different. And if you start the program again, the heap and the stack have moved. The code and the data move when you restart the computer. The system does that on purpose. If somebody attacks a program, they should not know where things lie.

| **Place**       | **Lives**               | **Who gives it back?**     | **Good for**                                           |
| --------------- | ----------------------- | -------------------------- | ------------------------------------------------------ |
| `.data`, `.bss` | as long as the program  | nobody has to              | tables, texts, the one player                          |
| stack           | as long as the function | the function, before `ret` | small things for a short time                          |
| heap            | as long as you want     | **you**, with `free`       | things that come and go, and sizes that you learn late |
| pages           | as long as you want     | **you**                    | very large things                                      |

---

## Part 3: A list that grows

In chapter 34 an array had a fixed count. But how many bullets, players or lines will there be? You don’t know. So you ask for a small room, and if it is full, you take a larger one. `realloc` does this work: it asks for a new room, copies everything, and gives the old one back.

But don’t grow by **one** place each time! Then a list with 1,000 elements would be copied 1,000 times. The trick is to make the room **two times as large**:

**`WEEK051/grow.asm`**

```nasm
struc List                                                      ; a list that can grow
.numbers:
  resq      1                                                   ; address of the room
.count:
  resd      1                                                   ; how many numbers are in it
.places:
  resd      1                                                   ; how many would fit
endstruc
```

```nasm
.Append_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep address of the list
  mov       r12d, edx                                           ; keep the number
  mov       eax, [rbx+List.count]                               ; load the count
  cmp       eax, [rbx+List.places]                              ; is the room full?
  jl        .Append_Store                                       ; no, there is a free place
.Append_Grow:
  shl       dword [rbx+List.places], 1                          ; twice as many places
  mov       rcx, [rbx+List.numbers]                             ; load the old room
  mov       edx, [rbx+List.places]                              ; load the places
  shl       rdx, 2                                              ; 4 bytes for each place
  call      realloc                                             ; ask for a larger room
  mov       [rbx+List.numbers], rax                             ; keep the new address
.Append_Store:
  mov       rax, [rbx+List.numbers]                             ; load address of the room
  mov       r10d, [rbx+List.count]                              ; load the count
  mov       [rax+r10*4], r12d                                   ; store the number
  inc       dword [rbx+List.count]                              ; count it
.Append_Pop_Registers:
```

**`WEEK051/grow.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern free                                                     ; gives room back to the heap
extern malloc                                                   ; gives room on the heap
extern printf                                                   ; writes text on the screen
extern realloc                                                  ; changes the size of a room

global main                                                     ; let the linker see main

struc List                                                      ; a list that can grow
.numbers:
  resq      1                                                   ; address of the room
.count:
  resd      1                                                   ; how many numbers are in it
.places:
  resd      1                                                   ; how many would fit
endstruc

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "count %2d, places %2d", 10, 0                      ; line for the list
Text_Last:
  db        "last number %d", 10, 0                             ; line for the last number
Numbers:
  dq        0                                                   ; room, comes later
  dd        0, 2                                                ; no number yet, two places

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Puts a number at the end of a list.
;
; @details If the room is full, it asks for one with twice as many places.
;
; @param   rcx  address of the list
; @param   edx  the number
; @retval  None
;
Append:
.Append_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep address of the list
  mov       r12d, edx                                           ; keep the number
  mov       eax, [rbx+List.count]                               ; load the count
  cmp       eax, [rbx+List.places]                              ; is the room full?
  jl        .Append_Store                                       ; no, there is a free place
.Append_Grow:
  shl       dword [rbx+List.places], 1                          ; twice as many places
  mov       rcx, [rbx+List.numbers]                             ; load the old room
  mov       edx, [rbx+List.places]                              ; load the places
  shl       rdx, 2                                              ; 4 bytes for each place
  call      realloc                                             ; ask for a larger room
  mov       [rbx+List.numbers], rax                             ; keep the new address
.Append_Store:
  mov       rax, [rbx+List.numbers]                             ; load address of the room
  mov       r10d, [rbx+List.count]                              ; load the count
  mov       [rax+r10*4], r12d                                   ; store the number
  inc       dword [rbx+List.count]                              ; count it
.Append_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Puts ten numbers into the list.
;
; @details The room has 2, 4, 8 and at last 16 places.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ecx, 2*4                                            ; load the size of two places
  call      malloc                                              ; ask for a room
  mov       [Numbers+List.numbers], rax                         ; keep the address
  mov       ebx, 1                                              ; begin with 1
.main_Next:
  lea       rcx, [Numbers]                                      ; load address of the list
  imul      edx, ebx, 100                                       ; make a number
  call      Append                                              ; put it at the end
  mov       edx, [Numbers+List.count]                           ; load the count
  mov       r8d, [Numbers+List.places]                          ; load the places
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
  inc       ebx                                                 ; go to the next number
  cmp       ebx, 10                                             ; compare with the last one
  jle       .main_Next                                          ; repeat for all
.main_Last:
  mov       rax, [Numbers+List.numbers]                         ; load address of the room
  lea       rcx, [Text_Last]                                    ; load address of the line
  mov       edx, [rax+9*4]                                      ; load number 9
  call      printf                                              ; show it
  mov       rcx, [Numbers+List.numbers]                         ; load address of the room
  call      free                                                ; give it back
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 grow.asm
PS> gcc grow.obj -o grow.exe
PS> .\grow.exe
count  1, places  2
count  2, places  2
count  3, places  4
count  4, places  4
count  5, places  8
count  6, places  8
count  7, places  8
count  8, places  8
count  9, places 16
count 10, places 16
last number 1000
```

For ten numbers the room grew three times. For a million numbers it grows only 19 times. Each new room makes the pauses twice as long, but also twice as rare. So on average each number costs only a little.

This struct with an address, a count and a number of places is one of the most used things in all of programming. In Python it is called *list*, in C++ *vector*, in Java *ArrayList*. Now you know what is inside.

> **Watch out**
>
> `realloc` may **move** the list. Every old address into the room is wrong after that. So don’t keep the address of an element over a call of `Append`. Keep its index.

---

## Part 4: Four classic mistakes

**1. The leak.** A room is never given back. The program works, but it needs more and more memory. After three hours the game stutters, and then it dies. Such a mistake is called a memory leak.

**2. Use after free.** You gave the room back, but you still use its address. Perhaps the old number is still there. Perhaps another room lies there now. The result changes from day to day, and that makes this mistake so evil. Set the address to 0 after `free`. Then a mistake crashes at once, and you find it.

**3. Double free.** You give the same room back two times. The lists inside the heap become wrong, and the program breaks later at a completely different place.

**4. Too far.** You write behind the end of the room. There lie the notes of the heap itself, as you will see in the next chapter. Again the crash comes later.

Good programs have a simple rule against all four: **every room has exactly one owner.** Write into the comment of a function who has to give the room back. `Copy_Text` in the exercises has the line “The caller must give the room back.”

> **Look deeper**
>
> Languages like Python and Java don’t have `free`. A part of the language, the *garbage collector*, looks from time to time which rooms nobody can reach any more, and takes them back. That is comfortable. But it needs time, sometimes just when your game wants to draw a picture. The language Rust checks the owners already when the program is built.

---

## Part 5: The code of this lesson

**`WEEK051/grow.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern free                                                     ; gives room back to the heap
extern malloc                                                   ; gives room on the heap
extern printf                                                   ; writes text on the screen
extern realloc                                                  ; changes the size of a room

global main                                                     ; let the linker see main

struc List                                                      ; a list that can grow
.numbers:
  resq      1                                                   ; address of the room
.count:
  resd      1                                                   ; how many numbers are in it
.places:
  resd      1                                                   ; how many would fit
endstruc

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "count %2d, places %2d", 10, 0                      ; line for the list
Text_Last:
  db        "last number %d", 10, 0                             ; line for the last number
Numbers:
  dq        0                                                   ; room, comes later
  dd        0, 2                                                ; no number yet, two places

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Puts a number at the end of a list.
;
; @details If the room is full, it asks for one with twice as many places.
;
; @param   rcx  address of the list
; @param   edx  the number
; @retval  None
;
Append:
.Append_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep address of the list
  mov       r12d, edx                                           ; keep the number
  mov       eax, [rbx+List.count]                               ; load the count
  cmp       eax, [rbx+List.places]                              ; is the room full?
  jl        .Append_Store                                       ; no, there is a free place
.Append_Grow:
  shl       dword [rbx+List.places], 1                          ; twice as many places
  mov       rcx, [rbx+List.numbers]                             ; load the old room
  mov       edx, [rbx+List.places]                              ; load the places
  shl       rdx, 2                                              ; 4 bytes for each place
  call      realloc                                             ; ask for a larger room
  mov       [rbx+List.numbers], rax                             ; keep the new address
.Append_Store:
  mov       rax, [rbx+List.numbers]                             ; load address of the room
  mov       r10d, [rbx+List.count]                              ; load the count
  mov       [rax+r10*4], r12d                                   ; store the number
  inc       dword [rbx+List.count]                              ; count it
.Append_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Puts ten numbers into the list.
;
; @details The room has 2, 4, 8 and at last 16 places.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ecx, 2*4                                            ; load the size of two places
  call      malloc                                              ; ask for a room
  mov       [Numbers+List.numbers], rax                         ; keep the address
  mov       ebx, 1                                              ; begin with 1
.main_Next:
  lea       rcx, [Numbers]                                      ; load address of the list
  imul      edx, ebx, 100                                       ; make a number
  call      Append                                              ; put it at the end
  mov       edx, [Numbers+List.count]                           ; load the count
  mov       r8d, [Numbers+List.places]                          ; load the places
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
  inc       ebx                                                 ; go to the next number
  cmp       ebx, 10                                             ; compare with the last one
  jle       .main_Next                                          ; repeat for all
.main_Last:
  mov       rax, [Numbers+List.numbers]                         ; load address of the room
  lea       rcx, [Text_Last]                                    ; load address of the line
  mov       edx, [rax+9*4]                                      ; load number 9
  call      printf                                              ; show it
  mov       rcx, [Numbers+List.numbers]                         ; load address of the room
  call      free                                                ; give it back
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

> **Try it**
>
> 1. Let the list begin with one place, and append 100 numbers. How often does it grow?
> 2. Remove `mov [rbx+List.numbers], rax`. When does it go wrong, and why not at once?
> 3. Run `places` five times. Which numbers change, and which digits at the end stay the same?

---

## Part 6: Common mistakes

- **The address stays in `rax`.** The next call destroys it.
- **Bytes and elements are mixed up.** Ten dwords need 40 bytes, not 10.
- **The room is not empty at the start.** Store a value before you read one.
- **`free` gets an address in the middle of a room.** It must be exactly the one from `malloc`.

See every line of the programs of this chapter at work in [WEEK051a.md](WEEK051a.md).

---

## Part 7: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Where does it live?

Choose `.data`, the stack, the heap or pages.

| **What**                       | **Where, and why** |
| ------------------------------ | ------------------ |
| the texts of the menu          |                    |
| a counter in one function      |                    |
| bullets in the air             |                    |
| a picture with 8 million bytes |                    |
| a name that the player types   |                    |

### 2. Put the lines in order

The program asks for a room for one number and uses it.

```nasm
[  ]  mov       rbx, rax
[  ]  mov       ecx, 4
[  ]  mov       dword [rbx], 9
[  ]  call      malloc
```

### 3. Be the repair shop

The program should show a line and then the number 8. It crashes after the first line. Where is the address?

**`WEEK051/broken.asm`**

```nasm
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ecx, 4                                              ; load the size
  call      malloc                                              ; ask for a room
  mov       dword [rax], 8                                      ; store the number
  lea       rcx, [Title]                                        ; load address of the first line
  call      puts                                                ; show it
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, [rax]                                          ; load the number
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

### 4. Who is the owner?

A function `Load_Level` asks for a room, fills it, and returns its address. `main` calls it, and later calls `Draw_Level` with the address. Who should give the room back: `Load_Level`, `Draw_Level` or `main`? Why not the other two?

### 5. Follow the list

A list begins with 4 places and doubles each time.

| **Numbers in the list** | **Places** | **Bytes of the room** |
| ----------------------- | ---------- | --------------------- |
| 3                       |            |                       |
| 5                       |            |                       |
| 17                      |            |                       |
| 100                     |            |                       |

### 6. Copy a text

Write a function `Copy_Text` in `copy_text.asm`. It counts the letters, asks for a room, copies the text and returns the address of the copy. Then change the first letter of the copy, and show both. Don’t forget the byte 0 when you count.

### 7. A table of any size

Write `table.asm`. It makes a multiplication table with 5 rows and 5 columns on the heap. The size should stand in memory only once, so that you can change it to 12. Show row 4.

### 8. For the game

Now build the bullets. `Shoot` asks for a room, stores the column and the speed, and puts the address into the first free place of a list. `Fly` moves all bullets one step. If a bullet leaves the screen at column 100, its room is given back, and its place in the list becomes 0. Shoot two bullets and let them fly for three steps. The finished program is `bullets.asm`. What happens if you shoot a fifth bullet while four are in the air?

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 8: Review

1. What do `malloc` and `free` do?
2. Is a new room from the heap empty?
3. Why does a list double its places?
4. What is a memory leak?
5. Why is use after free so hard to find?
6. Why should you keep an index and not an address over a call of `realloc`?
7. *Chapter 37:* Why is a new page empty?
8. *Chapter 36:* Which three fields has a list that grows?
9. *Chapter 27:* Which registers survive a call?

---

## Part 9: The Programs of This Week

All programs of this chapter lie in the folder `WEEK051`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK051
```

| Program | What it does |
| --- | --- |
| [broken.asm](broken.asm) | Exercise: this program has a mistake. Find it. |
| [bullets.asm](bullets.asm) | Solution: bullets that come and go. *(solution of an exercise)* |
| [copy_text.asm](copy_text.asm) | Solution: makes a copy of a text. *(solution of an exercise)* |
| [fixed.asm](fixed.asm) | Solution: the repaired program. *(solution of an exercise)* |
| [grow.asm](grow.asm) | A list that grows while the program runs. |
| [order.asm](order.asm) | Exercise: the lines of this program are mixed in the book. *(solution of an exercise)* |
| [places.asm](places.asm) | Shows where the four kinds of memory lie. |
| [room.asm](room.asm) | Asks the heap for a room and gives it back. |
| [table.asm](table.asm) | Solution: a table whose size is known late. *(solution of an exercise)* |

Build a program and run it like this:

```powershell
PS> nasm -f win64 broken.asm
PS> gcc broken.obj -o broken.exe
PS> .\broken.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK051a.md](WEEK051a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [38-heap.pdf](../textbook/steps/38-heap.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. `malloc` gives an address, or 0 if there is no room.
2. Whoever owns a room gives it back once.
3. Never use a room after `free`.
4. Growing lists double their size.
5. Write down who owns what.

---

## Glossary

|                 |                                                   |
| --------------- | ------------------------------------------------- |
| **heap**        | Memory that is given out in rooms of any size.    |
| **allocate**    | To ask for memory and get it.                     |
| **memory leak** | Rooms that nobody gives back.                     |
| **owner**       | The part of a program that must give a room back. |

---

## Additional Resources

- [Slides of this week](WEEK051-SLIDES.pdf)
- [Every step in GDB](WEEK051a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/38-heap.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 50](../WEEK050/WEEK050.md) | [All weeks](../README.md#syllabus) | [Week 52](../WEEK052/WEEK052.md)
