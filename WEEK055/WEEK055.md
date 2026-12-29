# Week 55: Linked Lists: Data That Points to Data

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

By the end of this week and the next one, you will be able to:

- Build a chain in which nothing has to be moved
- Build a tree that is always sorted
- Turn a word into a place, and find it with one look
- Choose the right form for your data

This week belongs to **Chapter 41: Linked lists, trees and hash tables** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the first half of the chapter.

## Review from Week 54

Last week was about *Files: Reading, Writing and Your Own Hex Viewer*. You should be able to explain these sentences in your own words:

- A file is a row of bytes with a name
- Open, use, close
- Check whether the file could be opened
- First ask for the size, then for the memory
- The ending of a name does not change the bytes

---

An array has one great strength: element 5,000 is found with one calculation. And it has one weakness: to put something into the middle, you must move everything behind it. In this chapter you learn three other forms. All of them have the same idea: **an element knows where the next one is.**

---

## Part 1: The chain

Think of a treasure hunt. On each piece of paper stands a word, and the place of the next piece. The papers can lie anywhere in the city. Whoever has the first one finds them all.

In memory such a paper is a struct with an address in it. It is called a node, and the whole thing is a linked list:

**`WEEK055/chain.asm`**

```nasm
struc Node                                                      ; one part of the chain
.next:
  resq      1                                                   ; address of the next one, or 0
.number:
  resd      1                                                   ; what it holds
  alignb    8                                                   ; 4 empty bytes
endstruc
```

![Figure](img/WEEK055-FIG01.svg)

*Four nodes, anywhere in memory. The addresses make the order.*

The address 0 means: here the chain ends. Walking through it needs no index and no multiplication:

**`WEEK055/chain.asm`**

```nasm
.Show_Chain_Next:
  cmp       rbx, 0                                              ; is this the end?
  je        .Show_Chain_Done                                    ; yes, stop
  lea       rcx, [Form]                                         ; load address of the line
  mov       edx, [rbx+Node.number]                              ; load the number
  call      printf                                              ; show it
  mov       rbx, [rbx+Node.next]                                ; go to the next node
  jmp       .Show_Chain_Next                                    ; repeat
```

The instruction `mov rbx, [rbx+Node.next]` is worth a second look. It loads an address from the place at which the address itself points. **You go to the next node.** All linked data in the world is based on this step.

### Putting in

A new node in front needs two changes: it points at the old first one, and `First` points at it. Nothing is moved, even if the chain has a million nodes:

**`WEEK055/chain.asm`**

```nasm
  mov       r10, [First]                                        ; load address of the old first one
  mov       [rax+Node.next], r10                                ; it comes behind the new one
  mov       [First], rax                                        ; the new one is the first now
```

The order of these lines is important. If you change `First` before you have stored the old address, the whole rest of the chain is lost.

### Taking out

To take out a node, the one **before** it must point at the one **behind** it. The function has a nice trick for that. `r12` doesn’t hold the address of a node, but the **address of the place where the address stands**. For the first node this place is `First`, for all others it is the field `.next` of the node before:

**`WEEK055/chain.asm`**

```nasm
.Remove_Look:
  mov       rbx, [r12]                                          ; load address of the node
  cmp       rbx, 0                                              ; is this the end?
  je        .Remove_Pop_Registers                               ; yes, the number is not here
  cmp       [rbx+Node.number], ecx                              ; is it the right one?
  je        .Remove_Cut                                         ; yes, take it out
  lea       r12, [rbx+Node.next]                                ; go to the next address
  jmp       .Remove_Look                                        ; look again
.Remove_Cut:
```

```nasm
.Remove_Cut:
  mov       rax, [rbx+Node.next]                                ; load what comes behind it
  mov       [r12], rax                                          ; the chain goes on there
  mov       rcx, rbx                                            ; load address of the node
  call      free                                                ; give its room back
```

So the first node needs no special case.

**`WEEK055/chain.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern free                                                     ; gives room back to the heap
extern malloc                                                   ; gives room on the heap
extern printf                                                   ; writes text on the screen
extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

struc Node                                                      ; one part of the chain
.next:
  resq      1                                                   ; address of the next one, or 0
.number:
  resd      1                                                   ; what it holds
  alignb    8                                                   ; 4 empty bytes
endstruc

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
First:
  dq        0                                                   ; address of the first node, or 0
Form:
  db        "%d ", 0                                            ; one number

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Puts a number in front of the chain.
;
; @details Nothing has to be moved. Only two addresses change.
;
; @param   ecx  the number
; @retval  None
;
Add_Front:
.Add_Front_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ebx, ecx                                            ; keep the number
  mov       ecx, Node_size                                      ; load the size of one node
  call      malloc                                              ; ask for a room
  mov       [rax+Node.number], ebx                              ; store the number
  mov       r10, [First]                                        ; load address of the old first one
  mov       [rax+Node.next], r10                                ; it comes behind the new one
  mov       [First], rax                                        ; the new one is the first now
.Add_Front_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Shows all numbers of the chain.
;
; @details It follows the addresses until one is 0.
;
; @param   None
; @retval  None
;
Show_Chain:
.Show_Chain_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, [First]                                        ; begin with the first node
.Show_Chain_Next:
  cmp       rbx, 0                                              ; is this the end?
  je        .Show_Chain_Done                                    ; yes, stop
  lea       rcx, [Form]                                         ; load address of the line
  mov       edx, [rbx+Node.number]                              ; load the number
  call      printf                                              ; show it
  mov       rbx, [rbx+Node.next]                                ; go to the next node
  jmp       .Show_Chain_Next                                    ; repeat
.Show_Chain_Done:
  mov       ecx, 10                                             ; load the letter
  call      putchar                                             ; end the line
.Show_Chain_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Takes a number out of the chain.
;
; @details r12 is the address of the place that points at the node.
;
; @param   ecx  the number
; @retval  None
;
Remove:
.Remove_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  lea       r12, [First]                                        ; begin with the first address
.Remove_Look:
  mov       rbx, [r12]                                          ; load address of the node
  cmp       rbx, 0                                              ; is this the end?
  je        .Remove_Pop_Registers                               ; yes, the number is not here
  cmp       [rbx+Node.number], ecx                              ; is it the right one?
  je        .Remove_Cut                                         ; yes, take it out
  lea       r12, [rbx+Node.next]                                ; go to the next address
  jmp       .Remove_Look                                        ; look again
.Remove_Cut:
  mov       rax, [rbx+Node.next]                                ; load what comes behind it
  mov       [r12], rax                                          ; the chain goes on there
  mov       rcx, rbx                                            ; load address of the node
  call      free                                                ; give its room back
.Remove_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Builds a chain and takes one number out.
;
; @details The last number that comes in is the first one in the chain.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ecx, 10                                             ; load the number
  call      Add_Front                                           ; put it in front
  mov       ecx, 20                                             ; load the number
  call      Add_Front                                           ; put it in front
  mov       ecx, 30                                             ; load the number
  call      Add_Front                                           ; put it in front
  mov       ecx, 40                                             ; load the number
  call      Add_Front                                           ; put it in front
  call      Show_Chain                                          ; show the chain
  mov       ecx, 20                                             ; load the number
  call      Remove                                              ; take it out
  call      Show_Chain                                          ; show it again
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 chain.asm
PS> gcc chain.obj -o chain.exe
PS> .\chain.exe
40 30 20 10 
40 30 10 
```

What does the chain cost? You can’t jump to number 5,000. You must go through 4,999 others. And the nodes lie anywhere, so nearly every step is a new cache line. In practice an array is often faster, even if it has to move things. Take a chain when you put in and take out all the time, and never need number 5,000.

---

## Part 2: The Programs of This Week

All programs of this chapter lie in the folder `WEEK055`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK055
```

| Program | What it does |
| --- | --- |
| [broken.asm](broken.asm) | Exercise: this program has a mistake. Find it. |
| [chain.asm](chain.asm) | A chain of numbers on the heap. |
| [fixed.asm](fixed.asm) | Solution: the repaired program. *(solution of an exercise)* |
| [hash.asm](hash.asm) | Turns words into places of a table. |
| [height.asm](height.asm) | Solution: how high is a tree? *(solution of an exercise)* |
| [order.asm](order.asm) | Exercise: the lines of this program are mixed in the book. *(solution of an exercise)* |
| [snake.asm](snake.asm) | Solution: a snake made of a chain. *(solution of an exercise)* |
| [table.asm](table.asm) | A hash table with names and prices. |
| [tree.asm](tree.asm) | A tree that keeps its numbers in order. |
| [turn.asm](turn.asm) | Solution: turns a chain around. *(solution of an exercise)* |

Build a program and run it like this:

```powershell
PS> nasm -f win64 broken.asm
PS> gcc broken.obj -o broken.exe
PS> .\broken.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK055a.md](WEEK055a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [41-links.pdf](../textbook/steps/41-links.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. A node holds data and the address of the next node.
2. 0 means that nothing follows.
3. Inserting changes two addresses and moves nothing.
4. Walking through a list is slow for the cache.

---

## Additional Resources

- [Slides of this week](WEEK055-SLIDES.pdf)
- [Every step in GDB](WEEK055a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/41-links.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 54](../WEEK054/WEEK054.md) | [All weeks](../README.md#syllabus) | [Week 56](../WEEK056/WEEK056.md)
