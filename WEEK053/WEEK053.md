# Week 53: Build Your Own Heap: Taking Back, Holes and What Games Do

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

- Write a tiny heap in a dozen instructions
- Explain what lies in front of every room
- Cut free pieces and glue them together again
- Say why games like to throw everything away at once

This week belongs to **Chapter 39: Build your own heap** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the second half of the chapter.

## Review from Week 52

Last week was about *Build Your Own Heap: A Tiny Allocator and a Label on Every Room*. You should be able to explain these sentences in your own words:

- The simplest heap only moves one number forward
- A header in front of a room holds its size
- Round sizes up so that addresses stay even
- A large `free` piece can be cut in two

---

## Part 1: Taking back

`Take_Back` gets the address of the room, goes 16 bytes back, and finds the header. It writes “free” into it. But that is not enough. If you only did that, the block would soon consist of many tiny free pieces, side by side, and none of them large enough. So it walks through the block once more, and wherever **two free neighbors** lie next to each other, they are glued together:

**`WEEK053/pieces.asm`**

```nasm
.Take_Back_Look:
  mov       r10, rax                                            ; copy the address
  add       r10, [rax+Piece.size]                               ; here begins the next piece
  cmp       r10, r11                                            ; is there none?
  jae       .Take_Back_Done                                     ; then stop
  cmp       qword [rax+Piece.free], 0                           ; is the first one used?
  je        .Take_Back_Next                                     ; yes, go on
  cmp       qword [r10+Piece.free], 0                           ; is the second one used?
  je        .Take_Back_Next                                     ; yes, go on
  mov       r10, [r10+Piece.size]                               ; load the size of the second one
  add       [rax+Piece.size], r10                               ; the first one takes it
  jmp       .Take_Back_Look                                     ; look at the same piece again
```

**`WEEK053/pieces.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen
extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

SIZE                          equ 256                           ; bytes of the big block
SMALLEST                      equ 32                            ; smallest piece worth a cut

struc Piece                                                     ; header in front of every room
.size:
  resq      1                                                   ; bytes, together with the header
.free:
  resq      1                                                   ; 1 if nobody uses it
endstruc

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Form:
  db        "[%d%c] ", 0                                        ; one piece

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
  alignb    16                                                  ; begin at a multiple of 16
Block:
  resb      SIZE                                                ; the big block

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Makes one free piece out of the whole block.
;
; @details It must run before the first room is given.
;
; @param   None
; @retval  None
;
Start_Heap:
.Start_Heap_Write:
  lea       rax, [Block]                                        ; load address of the block
  mov       qword [rax+Piece.size], SIZE                        ; it has all bytes
  mov       qword [rax+Piece.free], 1                           ; nobody uses it
  ret                                                           ; return to caller

;
; @brief   Searches the first free piece that is large enough.
;
; @details A piece that is much too large is cut in two.
;
; @param   ecx  how many bytes
; @retval  rax  address of the room, or 0 if there is none
;
Give:
.Give_Start:
  lea       r10d, [rcx+Piece_size+15]                           ; add the header and a rest
  and       r10d, ~15                                           ; round to a multiple of 16
  lea       rax, [Block]                                        ; begin with the first piece
  lea       r11, [Block+SIZE]                                   ; load address behind the block
.Give_Look:
  cmp       qword [rax+Piece.free], 0                           ; does somebody use it?
  je        .Give_Next                                          ; yes, go on
  cmp       [rax+Piece.size], r10                               ; is it large enough?
  jae       .Give_Found                                         ; yes, take it
.Give_Next:
  add       rax, [rax+Piece.size]                               ; go to the next piece
  cmp       rax, r11                                            ; is this the end?
  jb        .Give_Look                                          ; no, look at it
  xor       eax, eax                                            ; there is no room
  ret                                                           ; return to caller
.Give_Found:
  mov       r11, [rax+Piece.size]                               ; load its size
  sub       r11, r10                                            ; how much is left over?
  cmp       r11, SMALLEST                                       ; is it worth a cut?
  jb        .Give_Take                                          ; no, take all of it
  mov       [rax+Piece.size], r10                               ; the first part is the room
  mov       [rax+r10+Piece.size], r11                           ; the second part is a new piece
  mov       qword [rax+r10+Piece.free], 1                       ; nobody uses it
.Give_Take:
  mov       qword [rax+Piece.free], 0                           ; the piece is used now
  add       rax, Piece_size                                     ; the room begins behind the header
  ret                                                           ; return to caller

;
; @brief   Makes a piece free and glues free neighbors together.
;
; @details It walks through the block once.
;
; @param   rcx  address of the room
; @retval  None
;
Take_Back:
.Take_Back_Free:
  mov       qword [rcx-Piece_size+Piece.free], 1                ; nobody uses it any more
  lea       rax, [Block]                                        ; begin with the first piece
  lea       r11, [Block+SIZE]                                   ; load address behind the block
.Take_Back_Look:
  mov       r10, rax                                            ; copy the address
  add       r10, [rax+Piece.size]                               ; here begins the next piece
  cmp       r10, r11                                            ; is there none?
  jae       .Take_Back_Done                                     ; then stop
  cmp       qword [rax+Piece.free], 0                           ; is the first one used?
  je        .Take_Back_Next                                     ; yes, go on
  cmp       qword [r10+Piece.free], 0                           ; is the second one used?
  je        .Take_Back_Next                                     ; yes, go on
  mov       r10, [r10+Piece.size]                               ; load the size of the second one
  add       [rax+Piece.size], r10                               ; the first one takes it
  jmp       .Take_Back_Look                                     ; look at the same piece again
.Take_Back_Next:
  mov       rax, r10                                            ; go to the next piece
  jmp       .Take_Back_Look                                     ; look at it
.Take_Back_Done:
  ret                                                           ; return to caller

;
; @brief   Shows the size of all pieces and who is free.
;
; @details It walks from header to header.
;
; @param   None
; @retval  None
;
Show_Pieces:
.Show_Pieces_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rbx, [Block]                                        ; begin with the first piece
.Show_Pieces_Next:
  mov       rdx, [rbx+Piece.size]                               ; load the size
  mov       eax, '-'                                            ; expect a free piece
  mov       r10d, '#'                                           ; and this for a used one
  cmp       qword [rbx+Piece.free], 0                           ; is it used?
  cmove     eax, r10d                                           ; yes, take the other letter
  lea       rcx, [Form]                                         ; load address of the line
  mov       r8d, eax                                            ; load the letter
  call      printf                                              ; show it
  add       rbx, [rbx+Piece.size]                               ; go to the next piece
  lea       rax, [Block+SIZE]                                   ; load address behind the block
  cmp       rbx, rax                                            ; compare both
  jb        .Show_Pieces_Next                                   ; repeat for all
  mov       ecx, 10                                             ; load the letter
  call      putchar                                             ; end the line
.Show_Pieces_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Asks for rooms and gives them back.
;
; @details # is used, - is free. The numbers are the sizes with the header.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  push      r14                                                 ; push r14 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  call      Start_Heap                                          ; begin with one free piece
  call      Show_Pieces                                         ; show it
  mov       ecx, 40                                             ; load the size
  call      Give                                                ; ask for a room
  mov       rbx, rax                                            ; keep room 0
  call      Show_Pieces                                         ; show all pieces
  mov       ecx, 20                                             ; load the size
  call      Give                                                ; ask for a room
  mov       r12, rax                                            ; keep room 1
  call      Show_Pieces                                         ; show all pieces
  mov       ecx, 60                                             ; load the size
  call      Give                                                ; ask for a room
  mov       r13, rax                                            ; keep room 2
  call      Show_Pieces                                         ; show all pieces
  mov       rcx, rbx                                            ; load address of room 0
  call      Take_Back                                           ; give it back
  call      Show_Pieces                                         ; show all pieces
  mov       ecx, 10                                             ; load the size
  call      Give                                                ; ask for a room
  mov       r14, rax                                            ; keep room 3
  call      Show_Pieces                                         ; show all pieces
  mov       rcx, r12                                            ; load address of room 1
  call      Take_Back                                           ; give it back
  call      Show_Pieces                                         ; show all pieces
  mov       rcx, r13                                            ; load address of room 2
  call      Take_Back                                           ; give it back
  call      Show_Pieces                                         ; show all pieces
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r14                                                 ; pop r14 from the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 pieces.asm
PS> gcc pieces.obj -o pieces.exe
PS> .\pieces.exe
[256-] 
[64#] [192-] 
[64#] [48#] [144-] 
[64#] [48#] [80#] [64-] 
[64-] [48#] [80#] [64-] 
[32#] [32-] [48#] [80#] [64-] 
[32#] [80-] [80#] [64-] 
[32#] [224-] 
```

`#` is used, `-` is free, and the numbers are sizes with the header. Follow the output line by line. In line 5 the first room has been given back. In line 6 somebody asks for 10 bytes and gets a part of this old room. And in the last line everything that is free is one single piece again.

> **Stop and predict**
>
> In line 3 a wish for 20 bytes becomes a piece of 48. Calculate it yourself.
>
> My answer: \_\_\_\_\_\_\_\_

20 + 16 for the header are 36. The next multiple of 16 is 48.

---

## Part 2: Holes

Now look at this:

**`WEEK053/holes.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen
extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

SIZE                          equ 256                           ; bytes of the big block
SMALLEST                      equ 32                            ; smallest piece worth a cut

struc Piece                                                     ; header in front of every room
.size:
  resq      1                                                   ; bytes, together with the header
.free:
  resq      1                                                   ; 1 if nobody uses it
endstruc

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Form:
  db        "[%d%c] ", 0                                        ; one piece
Text:
  db        "address of the last room: %d", 10, 0               ; last line

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
  alignb    16                                                  ; begin at a multiple of 16
Block:
  resb      SIZE                                                ; the big block

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Makes one free piece out of the whole block.
;
; @details It must run before the first room is given.
;
; @param   None
; @retval  None
;
Start_Heap:
.Start_Heap_Write:
  lea       rax, [Block]                                        ; load address of the block
  mov       qword [rax+Piece.size], SIZE                        ; it has all bytes
  mov       qword [rax+Piece.free], 1                           ; nobody uses it
  ret                                                           ; return to caller

;
; @brief   Searches the first free piece that is large enough.
;
; @details A piece that is much too large is cut in two.
;
; @param   ecx  how many bytes
; @retval  rax  address of the room, or 0 if there is none
;
Give:
.Give_Start:
  lea       r10d, [rcx+Piece_size+15]                           ; add the header and a rest
  and       r10d, ~15                                           ; round to a multiple of 16
  lea       rax, [Block]                                        ; begin with the first piece
  lea       r11, [Block+SIZE]                                   ; load address behind the block
.Give_Look:
  cmp       qword [rax+Piece.free], 0                           ; does somebody use it?
  je        .Give_Next                                          ; yes, go on
  cmp       [rax+Piece.size], r10                               ; is it large enough?
  jae       .Give_Found                                         ; yes, take it
.Give_Next:
  add       rax, [rax+Piece.size]                               ; go to the next piece
  cmp       rax, r11                                            ; is this the end?
  jb        .Give_Look                                          ; no, look at it
  xor       eax, eax                                            ; there is no room
  ret                                                           ; return to caller
.Give_Found:
  mov       r11, [rax+Piece.size]                               ; load its size
  sub       r11, r10                                            ; how much is left over?
  cmp       r11, SMALLEST                                       ; is it worth a cut?
  jb        .Give_Take                                          ; no, take all of it
  mov       [rax+Piece.size], r10                               ; the first part is the room
  mov       [rax+r10+Piece.size], r11                           ; the second part is a new piece
  mov       qword [rax+r10+Piece.free], 1                       ; nobody uses it
.Give_Take:
  mov       qword [rax+Piece.free], 0                           ; the piece is used now
  add       rax, Piece_size                                     ; the room begins behind the header
  ret                                                           ; return to caller

;
; @brief   Makes a piece free and glues free neighbors together.
;
; @details It walks through the block once.
;
; @param   rcx  address of the room
; @retval  None
;
Take_Back:
.Take_Back_Free:
  mov       qword [rcx-Piece_size+Piece.free], 1                ; nobody uses it any more
  lea       rax, [Block]                                        ; begin with the first piece
  lea       r11, [Block+SIZE]                                   ; load address behind the block
.Take_Back_Look:
  mov       r10, rax                                            ; copy the address
  add       r10, [rax+Piece.size]                               ; here begins the next piece
  cmp       r10, r11                                            ; is there none?
  jae       .Take_Back_Done                                     ; then stop
  cmp       qword [rax+Piece.free], 0                           ; is the first one used?
  je        .Take_Back_Next                                     ; yes, go on
  cmp       qword [r10+Piece.free], 0                           ; is the second one used?
  je        .Take_Back_Next                                     ; yes, go on
  mov       r10, [r10+Piece.size]                               ; load the size of the second one
  add       [rax+Piece.size], r10                               ; the first one takes it
  jmp       .Take_Back_Look                                     ; look at the same piece again
.Take_Back_Next:
  mov       rax, r10                                            ; go to the next piece
  jmp       .Take_Back_Look                                     ; look at it
.Take_Back_Done:
  ret                                                           ; return to caller

;
; @brief   Shows the size of all pieces and who is free.
;
; @details It walks from header to header.
;
; @param   None
; @retval  None
;
Show_Pieces:
.Show_Pieces_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rbx, [Block]                                        ; begin with the first piece
.Show_Pieces_Next:
  mov       rdx, [rbx+Piece.size]                               ; load the size
  mov       eax, '-'                                            ; expect a free piece
  mov       r10d, '#'                                           ; and this for a used one
  cmp       qword [rbx+Piece.free], 0                           ; is it used?
  cmove     eax, r10d                                           ; yes, take the other letter
  lea       rcx, [Form]                                         ; load address of the line
  mov       r8d, eax                                            ; load the letter
  call      printf                                              ; show it
  add       rbx, [rbx+Piece.size]                               ; go to the next piece
  lea       rax, [Block+SIZE]                                   ; load address behind the block
  cmp       rbx, rax                                            ; compare both
  jb        .Show_Pieces_Next                                   ; repeat for all
  mov       ecx, 10                                             ; load the letter
  call      putchar                                             ; end the line
.Show_Pieces_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Makes two holes and asks for a large room.
;
; @details Both holes together would be large enough.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  push      r14                                                 ; push r14 to the stack
  push      r15                                                 ; push r15 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  call      Start_Heap                                          ; begin with one free piece
  call      Show_Pieces                                         ; show it
  mov       ecx, 48                                             ; load the size
  call      Give                                                ; ask for a room
  mov       rbx, rax                                            ; keep room 0
  call      Show_Pieces                                         ; show all pieces
  mov       ecx, 48                                             ; load the size
  call      Give                                                ; ask for a room
  mov       r12, rax                                            ; keep room 1
  call      Show_Pieces                                         ; show all pieces
  mov       ecx, 48                                             ; load the size
  call      Give                                                ; ask for a room
  mov       r13, rax                                            ; keep room 2
  call      Show_Pieces                                         ; show all pieces
  mov       ecx, 48                                             ; load the size
  call      Give                                                ; ask for a room
  mov       r14, rax                                            ; keep room 3
  call      Show_Pieces                                         ; show all pieces
  mov       rcx, rbx                                            ; load address of room 0
  call      Take_Back                                           ; give it back
  call      Show_Pieces                                         ; show all pieces
  mov       rcx, r13                                            ; load address of room 2
  call      Take_Back                                           ; give it back
  call      Show_Pieces                                         ; show all pieces
  mov       ecx, 100                                            ; load the size
  call      Give                                                ; ask for a room
  mov       r15, rax                                            ; keep room 4
  call      Show_Pieces                                         ; show all pieces
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, r15d                                           ; load the address
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       r15                                                 ; pop r15 from the stack
  pop       r14                                                 ; pop r14 from the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 holes.asm
PS> gcc holes.obj -o holes.exe
PS> .\holes.exe
[256-] 
[64#] [192-] 
[64#] [64#] [128-] 
[64#] [64#] [64#] [64-] 
[64#] [64#] [64#] [64#] 
[64-] [64#] [64#] [64#] 
[64-] [64#] [64-] [64#] 
[64-] [64#] [64-] [64#] 
address of the last room: 0
```

At the end 128 bytes are free. Someone asks for 100, and with the header that is 128. But the answer is 0: **no room**. The free bytes lie in two holes, and a used room is between them. It can’t be moved, because somebody holds its address.

This is called fragmentation. It is like a car park with ten free places where a bus finds no room. After hours of playing, a heap can look like Swiss cheese.

Real allocators fight against it with many tricks. They keep separate lists for small sizes, so that holes fit again exactly. They keep the free pieces in chains, so that they don’t have to walk past all the used ones. But the ideas are the ones you have just written: headers, cutting and gluing.

> **Look deeper**
>
> Now you understand two mistakes of the last chapter. If you write behind the end of your room, you destroy the header of the **next** piece. Nothing happens at once. But later `free` walks through the block, reads a crazy size and jumps to nowhere. And if you call `free` with an address in the middle of a room, it takes your data for a header.

---

## Part 3: What games do

A game can’t wait. Every picture has to be ready in 16 milliseconds. An allocator that sometimes searches for a long time is dangerous. And who wants to give back 5,000 things one by one at the end of a level?

So many games use the simplest heap from the beginning of this chapter. Everything for a level goes into one block. At the end of the level they set `Used` to 0. A single instruction frees everything, without holes and without leaks. Such a block is called an arena. Your 3D engine will do it the same way.

---

## Part 4: The code of this lesson

**`WEEK053/pieces.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen
extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

SIZE                          equ 256                           ; bytes of the big block
SMALLEST                      equ 32                            ; smallest piece worth a cut

struc Piece                                                     ; header in front of every room
.size:
  resq      1                                                   ; bytes, together with the header
.free:
  resq      1                                                   ; 1 if nobody uses it
endstruc

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Form:
  db        "[%d%c] ", 0                                        ; one piece

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
  alignb    16                                                  ; begin at a multiple of 16
Block:
  resb      SIZE                                                ; the big block

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Makes one free piece out of the whole block.
;
; @details It must run before the first room is given.
;
; @param   None
; @retval  None
;
Start_Heap:
.Start_Heap_Write:
  lea       rax, [Block]                                        ; load address of the block
  mov       qword [rax+Piece.size], SIZE                        ; it has all bytes
  mov       qword [rax+Piece.free], 1                           ; nobody uses it
  ret                                                           ; return to caller

;
; @brief   Searches the first free piece that is large enough.
;
; @details A piece that is much too large is cut in two.
;
; @param   ecx  how many bytes
; @retval  rax  address of the room, or 0 if there is none
;
Give:
.Give_Start:
  lea       r10d, [rcx+Piece_size+15]                           ; add the header and a rest
  and       r10d, ~15                                           ; round to a multiple of 16
  lea       rax, [Block]                                        ; begin with the first piece
  lea       r11, [Block+SIZE]                                   ; load address behind the block
.Give_Look:
  cmp       qword [rax+Piece.free], 0                           ; does somebody use it?
  je        .Give_Next                                          ; yes, go on
  cmp       [rax+Piece.size], r10                               ; is it large enough?
  jae       .Give_Found                                         ; yes, take it
.Give_Next:
  add       rax, [rax+Piece.size]                               ; go to the next piece
  cmp       rax, r11                                            ; is this the end?
  jb        .Give_Look                                          ; no, look at it
  xor       eax, eax                                            ; there is no room
  ret                                                           ; return to caller
.Give_Found:
  mov       r11, [rax+Piece.size]                               ; load its size
  sub       r11, r10                                            ; how much is left over?
  cmp       r11, SMALLEST                                       ; is it worth a cut?
  jb        .Give_Take                                          ; no, take all of it
  mov       [rax+Piece.size], r10                               ; the first part is the room
  mov       [rax+r10+Piece.size], r11                           ; the second part is a new piece
  mov       qword [rax+r10+Piece.free], 1                       ; nobody uses it
.Give_Take:
  mov       qword [rax+Piece.free], 0                           ; the piece is used now
  add       rax, Piece_size                                     ; the room begins behind the header
  ret                                                           ; return to caller

;
; @brief   Makes a piece free and glues free neighbors together.
;
; @details It walks through the block once.
;
; @param   rcx  address of the room
; @retval  None
;
Take_Back:
.Take_Back_Free:
  mov       qword [rcx-Piece_size+Piece.free], 1                ; nobody uses it any more
  lea       rax, [Block]                                        ; begin with the first piece
  lea       r11, [Block+SIZE]                                   ; load address behind the block
.Take_Back_Look:
  mov       r10, rax                                            ; copy the address
  add       r10, [rax+Piece.size]                               ; here begins the next piece
  cmp       r10, r11                                            ; is there none?
  jae       .Take_Back_Done                                     ; then stop
  cmp       qword [rax+Piece.free], 0                           ; is the first one used?
  je        .Take_Back_Next                                     ; yes, go on
  cmp       qword [r10+Piece.free], 0                           ; is the second one used?
  je        .Take_Back_Next                                     ; yes, go on
  mov       r10, [r10+Piece.size]                               ; load the size of the second one
  add       [rax+Piece.size], r10                               ; the first one takes it
  jmp       .Take_Back_Look                                     ; look at the same piece again
.Take_Back_Next:
  mov       rax, r10                                            ; go to the next piece
  jmp       .Take_Back_Look                                     ; look at it
.Take_Back_Done:
  ret                                                           ; return to caller

;
; @brief   Shows the size of all pieces and who is free.
;
; @details It walks from header to header.
;
; @param   None
; @retval  None
;
Show_Pieces:
.Show_Pieces_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rbx, [Block]                                        ; begin with the first piece
.Show_Pieces_Next:
  mov       rdx, [rbx+Piece.size]                               ; load the size
  mov       eax, '-'                                            ; expect a free piece
  mov       r10d, '#'                                           ; and this for a used one
  cmp       qword [rbx+Piece.free], 0                           ; is it used?
  cmove     eax, r10d                                           ; yes, take the other letter
  lea       rcx, [Form]                                         ; load address of the line
  mov       r8d, eax                                            ; load the letter
  call      printf                                              ; show it
  add       rbx, [rbx+Piece.size]                               ; go to the next piece
  lea       rax, [Block+SIZE]                                   ; load address behind the block
  cmp       rbx, rax                                            ; compare both
  jb        .Show_Pieces_Next                                   ; repeat for all
  mov       ecx, 10                                             ; load the letter
  call      putchar                                             ; end the line
.Show_Pieces_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Asks for rooms and gives them back.
;
; @details # is used, - is free. The numbers are the sizes with the header.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  push      r14                                                 ; push r14 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  call      Start_Heap                                          ; begin with one free piece
  call      Show_Pieces                                         ; show it
  mov       ecx, 40                                             ; load the size
  call      Give                                                ; ask for a room
  mov       rbx, rax                                            ; keep room 0
  call      Show_Pieces                                         ; show all pieces
  mov       ecx, 20                                             ; load the size
  call      Give                                                ; ask for a room
  mov       r12, rax                                            ; keep room 1
  call      Show_Pieces                                         ; show all pieces
  mov       ecx, 60                                             ; load the size
  call      Give                                                ; ask for a room
  mov       r13, rax                                            ; keep room 2
  call      Show_Pieces                                         ; show all pieces
  mov       rcx, rbx                                            ; load address of room 0
  call      Take_Back                                           ; give it back
  call      Show_Pieces                                         ; show all pieces
  mov       ecx, 10                                             ; load the size
  call      Give                                                ; ask for a room
  mov       r14, rax                                            ; keep room 3
  call      Show_Pieces                                         ; show all pieces
  mov       rcx, r12                                            ; load address of room 1
  call      Take_Back                                           ; give it back
  call      Show_Pieces                                         ; show all pieces
  mov       rcx, r13                                            ; load address of room 2
  call      Take_Back                                           ; give it back
  call      Show_Pieces                                         ; show all pieces
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r14                                                 ; pop r14 from the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

> **Try it**
>
> 1. Ask for 300 bytes. What does `Give` return?
> 2. Give back the rooms in another order. Is there always one single free piece at the end?
> 3. Remove the part that glues neighbors. Look at the last line now.

---

## Part 5: Common mistakes

- **The header is forgotten in the calculation.** Then two rooms overlap.
- **The rest of a cut is too small for a header.** That is why there is `SMALLEST`.
- **The loop doesn’t stop at the end of the block.**
- **Dword and qword mixed.** The header has two qwords, so both fields must be read as qwords.

See every line of the programs of this chapter at work in [WEEK053a.md](WEEK053a.md).

---

## Part 6: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Round up

Round up to a multiple of 16, by hand and in binary for the first one.

| **Number** | **+ 15** | **after `and ~15`** |
| ---------- | -------- | ------------------- |
| 20         |          |                     |
| 48         |          |                     |
| 49         |          |                     |
| 1          |          |                     |

### 2. Put the lines in order

The program rounds 37 up to a multiple of 16 and hands it to `printf`.

```nasm
[  ]  and       eax, ~15
[  ]  mov       eax, 37
[  ]  mov       edx, eax
[  ]  add       eax, 15
```

### 3. Draw the block

A block has 256 bytes, managed as in `pieces`. Draw it after each step: give 100 (A), give 16 (B), give 30 (C), take A back, give 60 (D).

### 4. Be the repair shop

Two rooms with four dwords each lie one after the other. The first number shows 51 and not 50. Which bytes overlap?

**`WEEK053/broken.asm`**

```nasm
  lea       rbx, [Block]                                        ; load address of the first room
  mov       dword [rbx+8], 50                                   ; store the third number
  lea       r12, [rbx+8]                                        ; here begins the second room
  mov       dword [r12], 51                                     ; store a number in it
```

### 5. How much is free?

Write `Count_Free` in `total.asm`. It walks through all headers and returns two numbers: how many bytes are free in total, and how large the largest free piece is. If both are far apart, the heap has many holes.

### 6. Best fit

Another strategy is called *best fit*: don’t take the first piece that is large enough, but the **smallest** one that is large enough. Write `bestfit.asm` with a new `Give`. It must look at all pieces and keep the address of the best one so far. Where have you already written such a loop?

### 7. For the game

Write an arena for three levels. Level 1 has 2 enemies, level 2 has 4 and level 3 has 6, and each one needs 24 bytes. After each level show how many bytes were used, and forget everything with one instruction. The finished program is `arena.asm`.

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 7: Review

1. Where does an allocator keep the size of a room?
2. How do you get from one header to the next one?
3. Why are free neighbors glued together?
4. What is fragmentation?
5. Why can’t the allocator simply move a used room?
6. What is an arena, and when is it good?
7. *Chapter 38:* What happens if you write behind the end of a room?
8. *Chapter 21:* Which bits does `~15` keep?
9. *Chapter 36:* Why does the room begin at `rax + Piece_size`?

---

## Part 8: The Programs of This Week

All programs of this chapter lie in the folder `WEEK053`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK053
```

| Program | What it does |
| --- | --- |
| [arena.asm](arena.asm) | Solution: a heap for one level of a game. *(solution of an exercise)* |
| [bestfit.asm](bestfit.asm) | An allocator that takes the smallest piece that is large enough. *(solution of an exercise)* |
| [broken.asm](broken.asm) | Exercise: this program has a mistake. Find it. |
| [fixed.asm](fixed.asm) | Solution: the repaired program. *(solution of an exercise)* |
| [holes.asm](holes.asm) | Enough free memory, but no room. |
| [line.asm](line.asm) | A tiny heap that only moves on. |
| [order.asm](order.asm) | Exercise: the lines of this program are mixed in the book. *(solution of an exercise)* |
| [pieces.asm](pieces.asm) | A heap that can use its rooms again. |
| [total.asm](total.asm) | Solution: how much memory is free? *(solution of an exercise)* |

Build a program and run it like this:

```powershell
PS> nasm -f win64 arena.asm
PS> gcc arena.obj -o arena.exe
PS> .\arena.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK053a.md](WEEK053a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [39-allocator.pdf](../textbook/steps/39-allocator.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. free only marks a piece as empty.
2. Neighbors that are `free` are joined.
3. Many small holes can be useless.
4. Games reset a whole block at the end of a level.

---

## Glossary

|                   |                                               |
| ----------------- | --------------------------------------------- |
| **allocator**     | The part of a program that gives out memory.  |
| **header**        | Notes in front of data, for example its size. |
| **first fit**     | Take the first piece that is large enough.    |
| **fragmentation** | Free memory that lies in many small holes.    |
| **arena**         | A block whose rooms are all freed at once.    |

---

## Additional Resources

- [Slides of this week](WEEK053-SLIDES.pdf)
- [Every step in GDB](WEEK053a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/39-allocator.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 52](../WEEK052/WEEK052.md) | [All weeks](../README.md#syllabus) | [Week 54](../WEEK054/WEEK054.md)
