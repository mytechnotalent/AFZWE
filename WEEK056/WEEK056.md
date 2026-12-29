# Week 56: Trees and Hash Tables: Finding Things Quickly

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

- Build a chain in which nothing has to be moved
- Build a tree that is always sorted
- Turn a word into a place, and find it with one look
- Choose the right form for your data

This week belongs to **Chapter 41: Linked lists, trees and hash tables** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the second half of the chapter.

## Review from Week 55

Last week was about *Linked Lists: Data That Points to Data*. You should be able to explain these sentences in your own words:

- A node holds data and the address of the next node
- 0 means that nothing follows
- Inserting changes two addresses and moves nothing
- Walking through a list is slow for the cache

---

## Part 1: The tree

What if every node has **two** addresses? Then the chain becomes a tree. We make a rule: **smaller numbers go to the left, larger ones to the right.**

![Figure](img/WEEK056-FIG01.svg)

*The way to 40: smaller than 50, larger than 30, found.*

The top node is the root. Yes, in computer science trees grow downward. Searching begins there. Each question throws one side of the tree away, and that is binary search again, from chapter 31:

**`WEEK056/tree.asm`**

```nasm
.Find_Node_Look:
  cmp       r11, 0                                              ; is this the end?
  je        .Find_Node_Done                                     ; yes, it is not there
  inc       r10d                                                ; count the question
  cmp       ecx, [r11+Node.number]                              ; compare both numbers
  je        .Find_Node_Yes                                      ; found
  jl        .Find_Node_Left                                     ; it must be on the smaller side
  mov       r11, [r11+Node.right]                               ; go to the larger side
  jmp       .Find_Node_Look                                     ; look again
```

A new number goes the same way until it finds an empty place, and there it stays. So the tree is always in order, at every moment.

And how do you show all numbers sorted? First everything on the left, then the node itself, then everything on the right. “Everything on the left” is a tree again, only smaller. You know what that means: recursion.

**`WEEK056/tree.asm`**

```nasm
Show_Tree:
.Show_Tree_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the address
  cmp       rbx, 0                                              ; is there nothing?
  je        .Show_Tree_Pop_Registers                            ; then there is nothing to do
  mov       rcx, [rbx+Node.left]                                ; load the smaller side
  call      Show_Tree                                           ; show all of it
  lea       rcx, [Form]                                         ; load address of the line
  mov       edx, [rbx+Node.number]                              ; load the number
  call      printf                                              ; show it
  mov       rcx, [rbx+Node.right]                               ; load the larger side
  call      Show_Tree                                           ; show all of it
.Show_Tree_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller
```

**`WEEK056/tree.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern malloc                                                   ; gives room on the heap
extern printf                                                   ; writes text on the screen
extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

struc Node                                                      ; one part of the tree
.left:
  resq      1                                                   ; address of the smaller side, or 0
.right:
  resq      1                                                   ; address of the larger side, or 0
.number:
  resd      1                                                   ; what it holds
  alignb    8                                                   ; 4 empty bytes
endstruc

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Root:
  dq        0                                                   ; address of the top node, or 0
Form:
  db        "%d ", 0                                            ; one number
Numbers:
  dd        50, 30, 80, 20, 40, 90, 70                          ; seven numbers
Text:
  db        "found %d after %d questions", 10, 0                ; line for a search

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Puts a number into the tree.
;
; @details r12 is the address of the place where the next address stands.
;
; @param   ecx  the number
; @retval  None
;
Add_Node:
.Add_Node_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ebx, ecx                                            ; keep the number
  lea       r12, [Root]                                         ; begin at the root
.Add_Node_Look:
  mov       rax, [r12]                                          ; load address of the node
  cmp       rax, 0                                              ; is this place free?
  je        .Add_Node_Make                                      ; yes, the number belongs here
  lea       r12, [rax+Node.left]                                ; expect the smaller side
  cmp       ebx, [rax+Node.number]                              ; compare both numbers
  jl        .Add_Node_Look                                      ; it is smaller, go there
  lea       r12, [rax+Node.right]                               ; take the larger side
  jmp       .Add_Node_Look                                      ; look again
.Add_Node_Make:
  mov       ecx, Node_size                                      ; load the size of one node
  call      malloc                                              ; ask for a room
  mov       qword [rax+Node.left], 0                            ; nothing on the smaller side
  mov       qword [rax+Node.right], 0                           ; nothing on the larger side
  mov       [rax+Node.number], ebx                              ; store the number
  mov       [r12], rax                                          ; hang it into the tree
.Add_Node_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Shows a tree from the smallest to the largest number.
;
; @details First the left side, then the node, then the right side.
;
; @param   rcx  address of the node, or 0
; @retval  None
;
Show_Tree:
.Show_Tree_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the address
  cmp       rbx, 0                                              ; is there nothing?
  je        .Show_Tree_Pop_Registers                            ; then there is nothing to do
  mov       rcx, [rbx+Node.left]                                ; load the smaller side
  call      Show_Tree                                           ; show all of it
  lea       rcx, [Form]                                         ; load address of the line
  mov       edx, [rbx+Node.number]                              ; load the number
  call      printf                                              ; show it
  mov       rcx, [rbx+Node.right]                               ; load the larger side
  call      Show_Tree                                           ; show all of it
.Show_Tree_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Searches a number in the tree.
;
; @details Every question throws one side away.
;
; @param   ecx  the number
; @retval  eax  1 if it is there, r10d  how many questions
;
Find_Node:
.Find_Node_Start:
  mov       r11, [Root]                                         ; begin at the root
  xor       r10d, r10d                                          ; no question yet
  xor       eax, eax                                            ; expect that it is not there
.Find_Node_Look:
  cmp       r11, 0                                              ; is this the end?
  je        .Find_Node_Done                                     ; yes, it is not there
  inc       r10d                                                ; count the question
  cmp       ecx, [r11+Node.number]                              ; compare both numbers
  je        .Find_Node_Yes                                      ; found
  jl        .Find_Node_Left                                     ; it must be on the smaller side
  mov       r11, [r11+Node.right]                               ; go to the larger side
  jmp       .Find_Node_Look                                     ; look again
.Find_Node_Left:
  mov       r11, [r11+Node.left]                                ; go to the smaller side
  jmp       .Find_Node_Look                                     ; look again
.Find_Node_Yes:
  mov       eax, 1                                              ; it is there
.Find_Node_Done:
  ret                                                           ; return to caller

;
; @brief   Builds a tree, shows it and searches 40.
;
; @details The numbers come in without any order.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  xor       ebx, ebx                                            ; begin with number 0
.main_Next:
  lea       rax, [Numbers]                                      ; load address of the list
  mov       ecx, [rax+rbx*4]                                    ; load one number
  call      Add_Node                                            ; put it into the tree
  inc       ebx                                                 ; go to the next one
  cmp       ebx, 7                                              ; compare with the count
  jl        .main_Next                                          ; repeat for all
.main_Show:
  mov       rcx, [Root]                                         ; load address of the top
  call      Show_Tree                                           ; show everything
  mov       ecx, 10                                             ; load the letter
  call      putchar                                             ; end the line
  mov       ecx, 40                                             ; load the number
  call      Find_Node                                           ; search it
  mov       edx, eax                                            ; load the answer
  mov       r8d, r10d                                           ; load the questions
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 tree.asm
PS> gcc tree.obj -o tree.exe
PS> .\tree.exe
20 30 40 50 70 80 90 
found 1 after 3 questions
```

Seven numbers are found with at most three questions, a million with about twenty. But only if the tree is wide. If you put in 1, 2, 3, 4, 5 in this order, every number goes to the right, and the tree becomes a chain. Real programs use trees that repair their form while they grow.

> **Look deeper**
>
> Doom has such a tree in every level. It is called a *BSP tree*. In place of numbers it has lines that cut the map into two halves, again and again. With it the engine knows which walls are nearer to the player and which are farther away. In 1993 this made 3D graphics possible on slow computers.

---

## Part 2: The hash table

A dictionary with 100,000 words. Is there a way to find a word **without** searching? Yes, and it sounds like a joke: **calculate the place from the word.**

**`WEEK056/hash.asm`**

```nasm
Hash:
.Hash_Start:
  mov       eax, 5381                                           ; begin with any number
.Hash_Next:
  movzx     r10d, byte [rcx]                                    ; load one letter
  cmp       r10d, 0                                             ; is this the end?
  je        .Hash_Done                                          ; yes, stop
  imul      eax, eax, 33                                        ; mix the bits
  add       eax, r10d                                           ; add the letter
  inc       rcx                                                 ; go to the next one
  jmp       .Hash_Next                                          ; repeat
.Hash_Done:
  ret                                                           ; return to caller
```

This function is called a hash. It mixes all letters into one number. The same word always gives the same number, and nearly equal words give quite different ones. From this number you take as many bits as the table has places. For 8 places these are three bits:

**`WEEK056/hash.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Word_0:
  db        "key", 0                                            ; word 0
Word_1:
  db        "lamp", 0                                           ; word 1
Word_2:
  db        "door", 0                                           ; word 2
Word_3:
  db        "card", 0                                           ; word 3
Words:
  dq        Word_0, Word_1, Word_2, Word_3                      ; addresses of all words
Text:
  db        "%-5s %08X  place %d", 10, 0                        ; line for one word

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Makes a number out of a text.
;
; @details Each letter changes the whole number.
;
; @param   rcx  address of the text
; @retval  eax  the number
;
Hash:
.Hash_Start:
  mov       eax, 5381                                           ; begin with any number
.Hash_Next:
  movzx     r10d, byte [rcx]                                    ; load one letter
  cmp       r10d, 0                                             ; is this the end?
  je        .Hash_Done                                          ; yes, stop
  imul      eax, eax, 33                                        ; mix the bits
  add       eax, r10d                                           ; add the letter
  inc       rcx                                                 ; go to the next one
  jmp       .Hash_Next                                          ; repeat
.Hash_Done:
  ret                                                           ; return to caller

;
; @brief   Shows the number and the place of four words.
;
; @details The table has 8 places. So the lowest 3 bits are enough.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  xor       ebx, ebx                                            ; begin with word 0
.main_Next:
  lea       rax, [Words]                                        ; load address of the list
  mov       r12, [rax+rbx*8]                                    ; load address of one word
  mov       rcx, r12                                            ; load it as the parameter
  call      Hash                                                ; make a number
  mov       rdx, r12                                            ; load address of the word
  mov       r8d, eax                                            ; load the number
  mov       r9d, eax                                            ; load it again
  and       r9d, 7                                              ; keep the lowest 3 bits
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
  inc       ebx                                                 ; go to the next word
  cmp       ebx, 4                                              ; compare with the count
  jl        .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 hash.asm
PS> gcc hash.obj -o hash.exe
PS> .\hash.exe
key   0B88878E  place 6
lamp  7C99F38F  place 7
door  7C95CC59  place 1
card  7C9504BF  place 7
```

So `key` lives at its place, and only there. You want to know if `key` is in the table? Calculate, and look. One step, whether the table has ten words or ten million.

But sooner or later two words want the same place. This is a collision, the same word as in games, but with another meaning. The simplest solution: if the place is taken by another word, look at the next one. When searching you go the same way, until you find the word or an empty place:

**`WEEK056/table.asm`**

```nasm
.Find_Place_Look:
  and       ebx, PLACES-1                                       ; keep it inside the table
  mov       eax, ebx                                            ; load the number of the place
  shl       eax, 4                                              ; 16 bytes for each place
  lea       r10, [Table]                                        ; load address of the table
  mov       rdx, [r10+rax+Entry.name]                           ; load the name that is there
  cmp       rdx, 0                                              ; is the place free?
  je        .Find_Place_Done                                    ; yes, stop here
  mov       rcx, r12                                            ; load our name
  call      Is_Equal                                            ; is it the same one?
  cmp       eax, 1                                              ; compare with yes
  je        .Find_Place_Done                                    ; yes, stop here
  inc       ebx                                                 ; go to the next place
  jmp       .Find_Place_Look                                    ; look again
```

**`WEEK056/table.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

PLACES                        equ 8                             ; places in the table

struc Entry                                                     ; one place of the table
.name:
  resq      1                                                   ; address of the name, or 0
.price:
  resd      1                                                   ; what belongs to the name
  alignb    8                                                   ; 4 empty bytes
endstruc

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Name_0:
  db        "red", 0                                            ; name 0
Name_1:
  db        "blue", 0                                           ; name 1
Name_2:
  db        "green", 0                                          ; name 2
Name_3:
  db        "black", 0                                          ; name 3
Name_4:
  db        "white", 0                                          ; name 4
Name_5:
  db        "gold", 0                                           ; name 5
Name_None:
  db        "pink", 0                                           ; a name that is not in the table
Names:
  dq        Name_0, Name_1, Name_2, Name_3, Name_4, Name_5      ; all names
Text:
  db        "%s: %d", 10, 0                                     ; line for one search

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Table:
  resb      PLACES*Entry_size                                   ; the table, empty at the start

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Makes a number out of a text.
;
; @details Each letter changes the whole number.
;
; @param   rcx  address of the text
; @retval  eax  the number
;
Hash:
.Hash_Start:
  mov       eax, 5381                                           ; begin with any number
.Hash_Next:
  movzx     r10d, byte [rcx]                                    ; load one letter
  cmp       r10d, 0                                             ; is this the end?
  je        .Hash_Done                                          ; yes, stop
  imul      eax, eax, 33                                        ; mix the bits
  add       eax, r10d                                           ; add the letter
  inc       rcx                                                 ; go to the next one
  jmp       .Hash_Next                                          ; repeat
.Hash_Done:
  ret                                                           ; return to caller

;
; @brief   Compares two texts letter by letter.
;
; @details Both are equal if they end at the same place.
;
; @param   rcx  address of the first text
; @param   rdx  address of the second text
; @retval  eax  1 if they are equal, else 0
;
Is_Equal:
.Is_Equal_Next:
  movzx     eax, byte [rcx]                                     ; load a letter of the first one
  cmp       al, [rdx]                                           ; compare with the second one
  jne       .Is_Equal_No                                        ; they are different
  inc       rcx                                                 ; go on in the first text
  inc       rdx                                                 ; go on in the second text
  cmp       al, 0                                               ; was this the end?
  jne       .Is_Equal_Next                                      ; no, go on
  mov       eax, 1                                              ; all letters are equal
  ret                                                           ; return to caller
.Is_Equal_No:
  xor       eax, eax                                            ; the answer is no
  ret                                                           ; return to caller

;
; @brief   Searches the place of a name.
;
; @details If another name is there, it looks at the next place.
;
; @param   rcx  address of the name
; @retval  rax  address of the place
;
Find_Place:
.Find_Place_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       r12, rcx                                            ; keep the name
  call      Hash                                                ; make a number
  mov       ebx, eax                                            ; keep it
.Find_Place_Look:
  and       ebx, PLACES-1                                       ; keep it inside the table
  mov       eax, ebx                                            ; load the number of the place
  shl       eax, 4                                              ; 16 bytes for each place
  lea       r10, [Table]                                        ; load address of the table
  mov       rdx, [r10+rax+Entry.name]                           ; load the name that is there
  cmp       rdx, 0                                              ; is the place free?
  je        .Find_Place_Done                                    ; yes, stop here
  mov       rcx, r12                                            ; load our name
  call      Is_Equal                                            ; is it the same one?
  cmp       eax, 1                                              ; compare with yes
  je        .Find_Place_Done                                    ; yes, stop here
  inc       ebx                                                 ; go to the next place
  jmp       .Find_Place_Look                                    ; look again
.Find_Place_Done:
  mov       eax, ebx                                            ; load the number of the place
  shl       eax, 4                                              ; 16 bytes for each place
  lea       r10, [Table]                                        ; load address of the table
  add       rax, r10                                            ; add both
.Find_Place_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Shows the price of a name.
;
; @details -1 means that the name is not in the table.
;
; @param   rcx  address of the name
; @retval  None
;
Show_Price:
.Show_Price_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the name
  call      Find_Place                                          ; search its place
  mov       r8d, -1                                             ; expect that it is not there
  cmp       qword [rax+Entry.name], 0                           ; is the place free?
  je        .Show_Price_Show                                    ; yes, so it is not there
  mov       r8d, [rax+Entry.price]                              ; load the price
.Show_Price_Show:
  lea       rcx, [Text]                                         ; load address of the line
  mov       rdx, rbx                                            ; load the name
  call      printf                                              ; show it
.Show_Price_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Puts six names in and searches two.
;
; @details The price is 10 times the number of the name.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  xor       ebx, ebx                                            ; begin with name 0
.main_Next:
  lea       rax, [Names]                                        ; load address of the list
  mov       rcx, [rax+rbx*8]                                    ; load address of one name
  call      Find_Place                                          ; search its place
  lea       r10, [Names]                                        ; load address of the list
  mov       r10, [r10+rbx*8]                                    ; load address of the name again
  mov       [rax+Entry.name], r10                               ; store it in the table
  imul      r10d, ebx, 10                                       ; calculate the price
  mov       [rax+Entry.price], r10d                             ; store it
  inc       ebx                                                 ; go to the next name
  cmp       ebx, 6                                              ; compare with the count
  jl        .main_Next                                          ; repeat for all
.main_Search:
  lea       rcx, [Name_4]                                       ; load address of a name
  call      Show_Price                                          ; search it
  lea       rcx, [Name_None]                                    ; load address of a strange name
  call      Show_Price                                          ; search it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 table.asm
PS> gcc table.obj -o table.exe
PS> .\table.exe
white: 40
pink: -1
```

That works well as long as many places are free. If more than about two thirds are taken, one makes the table larger. In Python a hash table is called *dict*, and in JavaScript every object works like one. Hash tables are probably the most useful invention of this chapter.

> **Watch out**
>
> If the table is completely full, the loop in `Find_Place` never finds an empty place and never ends. Always keep at least one place free.

---

## Part 3: Which one do I take?

| **You need**           | **Array**       | **Chain** | **Tree** | **Hash table** |
| ---------------------- | --------------- | --------- | -------- | -------------- |
| number 5,000           | at once         | very slow | slow     | no order       |
| put in at the front    | very slow       | at once   | no front | no order       |
| find by name or number | slow            | slow      | fast     | nearly at once |
| all in sorted order    | if it is sorted | no        | yes      | no             |
| good for the cache     | very            | no        | no       | a little       |

If you are not sure, take an array. It is simple, small, and for less than a few hundred things nearly always the fastest.

---

## Part 4: The code of this lesson

**`WEEK056/chain.asm`**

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

> **Try it**
>
> 1. Take out the first node and the last node. Does it work in both cases?
> 2. Put the numbers 1 to 7 into the tree in sorted order. How many questions does 7 need now?
> 3. Find two words with the same place in `hash`. How many words do you need at least, until two **must** have the same place?

---

## Part 5: Common mistakes

- **The end is not checked.** The program reads from address 0 and crashes.
- **The address of the next node is loaded after `free`.** The room is gone. Load it before.
- **The first node is forgotten.** When the front changes, `First` must change.
- **A new node has garbage in its addresses.** `malloc` doesn’t clear. Write the zeros.

See every line of the programs of this chapter at work in [WEEK056a.md](WEEK056a.md).

---

## Part 6: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Follow the addresses

A chain begins at `0x5020`. Read it.

| **Address** | **next** | **number** |
| ----------- | -------- | ---------- |
| `0x5000`    | `0x5040` | 7          |
| `0x5020`    | `0x5060` | 3          |
| `0x5040`    | `0`      | 9          |
| `0x5060`    | `0x5000` | 5          |

Which numbers come in which order? Now take the 7 out. Which single entry changes?

### 2. Draw the tree

Put these numbers into an empty tree, in this order: 40, 60, 20, 50, 70, 10. How many questions do you need for 50? Where does 55 go?

### 3. Put the lines in order

The program adds the numbers of a chain. Also find the place of the label `.main_Next`.

```nasm
[  ]  mov       rax, [rax]
[  ]  xor       r10d, r10d
[  ]  jne       .main_Next
[  ]  lea       rax, [Node_A]
[  ]  cmp       rax, 0
[  ]  add       r10d, [rax+8]
```

### 4. Be the repair shop

The program should count three nodes. It crashes. It asks for the end in a wrong way. Read the address that causes the crash.

**`WEEK056/broken.asm`**

```nasm
  lea       rax, [Node_A]                                       ; begin with the first node
  xor       r10d, r10d                                          ; nothing is counted yet
.main_Next:
  inc       r10d                                                ; count the node
  mov       rax, [rax]                                          ; go to the next node
  cmp       dword [rax+8], 0                                    ; is this the end?
  jne       .main_Next                                          ; no, go on
```

### 5. A tiny hash by hand

Our hash for paper: add the numbers of the letters (A is 1, B is 2 …) and take the remainder of a division by 8. Put `KEY`, `GUN`, `MAP` and `BAG` into a table with 8 places. If a place is taken, use the next one.

### 6. Turn the chain around

Write `turn.asm`: every node should point at the one before it. You need three addresses at the same time: the one before, the current one, and the one behind. No node is copied.

### 7. How high is the tree?

Write a function `Height` in `height.asm` that calls itself. The height of nothing is 0. Otherwise it is one more than the higher one of both sides.

### 8. For the game

The game *Snake* is a chain! In each step a new head comes to the front, and the tail is taken away. If the snake eats, the tail stays, and so it grows. Write `snake.asm` with the functions `Add_Head`, `Cut_Tail` and `Step`. Show the places of all parts after each step. Why is a chain better here than an array? And how would you find out that the snake bites itself?

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 7: Review

1. What does a node of a chain hold?
2. How do you see the end of a chain?
3. Which two addresses change when you put a node in front?
4. What is the rule of our tree?
5. What does a hash function do?
6. What is a collision in a hash table, and what do we do then?
7. *Chapter 30:* What is the smallest case of `Show_Tree`?
8. *Chapter 38:* What must happen to a node that is taken out?
9. *Chapter 34:* What is an array better at than a chain?

---

## Part 8: The Programs of This Week

All programs of this chapter lie in the folder `WEEK056`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK056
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

Go to [WEEK056a.md](WEEK056a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [41-links.pdf](../textbook/steps/41-links.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. In a tree, smaller is left and larger is right.
2. A tree that is well mixed needs few steps.
3. A hash turns a word into a place.
4. Two words can get the same place, so plan for it.

---

## Glossary

|                 |                                                         |
| --------------- | ------------------------------------------------------- |
| **node**        | An element that holds the address of others.            |
| **linked list** | A chain of nodes.                                       |
| **tree**        | Every node points at smaller trees below it.            |
| **root**        | The top node of a tree.                                 |
| **hash**        | A number that is calculated from data.                  |
| **hash table**  | A table in which the place is calculated from the name. |

---

## Additional Resources

- [Slides of this week](WEEK056-SLIDES.pdf)
- [Every step in GDB](WEEK056a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/41-links.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 55](../WEEK055/WEEK055.md) | [All weeks](../README.md#syllabus) | [Week 57](../WEEK057/WEEK057.md)
