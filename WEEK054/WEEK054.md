# Week 54: Files: Reading, Writing and Your Own Hex Viewer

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

- Write data into a file and read it again
- Look into any file byte by byte, with your own tool
- Load a whole file, whatever its size is
- Keep a high score, and load a level

This week belongs to **Chapter 40: Reading and writing files** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf).

## Review from Week 53

Last week was about *Build Your Own Heap: Taking Back, Holes and What Games Do*. You should be able to explain these sentences in your own words:

- free only marks a piece as empty
- Neighbors that are `free` are joined
- Many small holes can be useless
- Games reset a whole block at the end of a level

---

When your program ends, everything is gone: registers, stack, heap, pages. In chapter 8 you learned why. The memory chips forget when the power is off, and the system takes back every page when a program ends. If something should survive, it must go onto the disk. The disk is organized in files.

---

## Part 1: What is a file?

A file is a row of bytes with a name. That is all. The disk doesn’t know if the bytes are a picture, a song or a program. Even the ending of the name, `.png` or `.txt`, is only a hint for people and programs. **The meaning is in the head of the one who reads it.** You have heard this sentence in another form since chapter 3.

The system keeps lists on the disk: which file has which name, how many bytes, and in which blocks of the disk they lie. Programs don’t see these blocks. They ask the kernel, and the kernel does the work.

Working with a file always has three parts:

1. **Open.** You give a name and say if you want to read or write. You get back something that stands for the open file.
2. **Read or write.** The system remembers a place in the file. After each step it moves on by the bytes that were read or written.
3. **Close.** The last bytes are written, and others may use the file.

---

## Part 2: Writing and reading

The C library has four functions for this: `fopen`, `fwrite`, `fread` and `fclose`. Let us keep a score:

**`WEEK054/write.asm`**

```nasm
Name_File:
  db        "score.dat", 0                                      ; name of the file
Mode_Write:
  db        "wb", 0                                             ; write bytes, begin empty
Mode_Read:
  db        "rb", 0                                             ; read bytes
```

```nasm
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [Name_File]                                    ; load address of the name
  lea       rdx, [Mode_Write]                                   ; load address of the way
  call      fopen                                               ; open the file
  cmp       rax, 0                                              ; did it work?
  je        .main_No_File                                       ; no, say it
  mov       rbx, rax                                            ; keep the file
  lea       rcx, [Score]                                        ; place 1: address in memory
  mov       edx, 4                                              ; place 2: bytes of one thing
  mov       r8d, 1                                              ; place 3: how many things
  mov       r9, rbx                                             ; place 4: the file
  call      fwrite                                              ; write the number
  mov       rcx, rbx                                            ; load the file
  call      fclose                                              ; close it
```

`wb` means *write bytes*, and it makes the file **empty** if it exists already. `rb` means *read bytes*. The `b` is important on Windows. Without it the library changes every byte 10 into the two bytes 13 and 10, because old Windows programs end a line this way. In a picture that would be a disaster.

`fopen` returns 0 if it didn’t work: the file doesn’t exist, the disk is full, or you have no right to use it. **Always ask.** It is the most frequent mistake that comes from outside of your program.

**`WEEK054/write.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern fclose                                                   ; closes a file
extern fopen                                                    ; opens a file
extern fread                                                    ; reads bytes from a file
extern fwrite                                                   ; writes bytes into a file
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Name_File:
  db        "score.dat", 0                                      ; name of the file
Mode_Write:
  db        "wb", 0                                             ; write bytes, begin empty
Mode_Read:
  db        "rb", 0                                             ; read bytes
Score:
  dd        4250                                                ; number to keep
Text:
  db        "%d bytes read, score %d", 10, 0                    ; line for the result
Text_No:
  db        "There is no such file.", 10, 0                     ; line for a mistake

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Writes, closes, opens and reads.
;
; @details The number is cleared in between. So it must come from the file.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [Name_File]                                    ; load address of the name
  lea       rdx, [Mode_Write]                                   ; load address of the way
  call      fopen                                               ; open the file
  cmp       rax, 0                                              ; did it work?
  je        .main_No_File                                       ; no, say it
  mov       rbx, rax                                            ; keep the file
  lea       rcx, [Score]                                        ; place 1: address in memory
  mov       edx, 4                                              ; place 2: bytes of one thing
  mov       r8d, 1                                              ; place 3: how many things
  mov       r9, rbx                                             ; place 4: the file
  call      fwrite                                              ; write the number
  mov       rcx, rbx                                            ; load the file
  call      fclose                                              ; close it
  mov       dword [Score], 0                                    ; forget the number
.main_Read:
  lea       rcx, [Name_File]                                    ; load address of the name
  lea       rdx, [Mode_Read]                                    ; load address of the way
  call      fopen                                               ; open the file
  cmp       rax, 0                                              ; did it work?
  je        .main_No_File                                       ; no, say it
  mov       rbx, rax                                            ; keep the file
  lea       rcx, [Score]                                        ; place 1: address in memory
  mov       edx, 1                                              ; place 2: bytes of one thing
  mov       r8d, 4                                              ; place 3: how many things
  mov       r9, rbx                                             ; place 4: the file
  call      fread                                               ; read four bytes
  mov       r12d, eax                                           ; keep how many it were
  mov       rcx, rbx                                            ; load the file
  call      fclose                                              ; close it
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, r12d                                           ; load the count
  mov       r8d, [Score]                                        ; load the number
  call      printf                                              ; show it
  jmp       .main_Pop_Registers                                 ; done
.main_No_File:
  lea       rcx, [Text_No]                                      ; load address of the line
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
PS> nasm -f win64 write.asm
PS> gcc write.obj -o write.exe
PS> .\write.exe
4 bytes read, score 4250
```

In between the program sets the number in memory to 0. So 4,250 can only come from the disk.

> **Stop and predict**
>
> How large is the file `score.dat`? And what do you see if you open it with your editor?
>
> My answer: \_\_\_\_\_\_\_\_

Four bytes: `9A 10 00 00`. The editor shows nonsense, because these bytes were never meant as letters. The lowest byte comes first, as you know from chapter 19.

---

## Part 3: Your own microscope

To look at such files you need a tool that shows the bytes. It is called a hexdump. Programmers use one all the time, and you can write it now. The heart of the program reads eight bytes, shows them, and does it again until nothing is left:

**`WEEK054/hexdump.asm`**

```nasm
.main_Next:
  lea       rcx, [Row]                                          ; place 1: address in memory
  mov       edx, 1                                              ; place 2: bytes of one thing
  mov       r8d, ROW                                            ; place 3: how many things
  mov       r9, rbx                                             ; place 4: the file
  call      fread                                               ; read one row
  cmp       eax, ROW                                            ; was it a whole row?
  jne       .main_Close                                         ; no, that is the end
  lea       rcx, [Row]                                          ; load address of the row
  mov       edx, r12d                                           ; load the place
  call      Show_Row                                            ; show it
  add       r12d, ROW                                           ; go to the next row
  jmp       .main_Next                                          ; repeat
```

**`WEEK054/hexdump.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern fclose                                                   ; closes a file
extern fopen                                                    ; opens a file
extern fread                                                    ; reads bytes from a file
extern fwrite                                                   ; writes bytes into a file
extern printf                                                   ; writes text on the screen
extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

ROW                           equ 8                             ; bytes in one row

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Name_File:
  db        "tiny.wad", 0                                       ; name of the file
Mode_Write:
  db        "wb", 0                                             ; write bytes, begin empty
Mode_Read:
  db        "rb", 0                                             ; read bytes
Tiny:
  db        "PWAD"                                              ; kind of file
  dd        1                                                   ; how many parts it has
  dd        16                                                  ; where the list of parts begins
  dd        42                                                  ; the only part: one number
  dd        12, 4                                               ; part 0: its place and its size
  db        "HELLO", 0, 0, 0                                    ; part 0: its name, 8 bytes
Form_Place:
  db        "%04X  ", 0                                         ; place in the file
Form_Byte:
  db        "%02X ", 0                                          ; one byte
Text_No:
  db        "There is no such file.", 10, 0                     ; line for a mistake

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Row:
  resb      ROW                                                 ; one row of the file

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows eight bytes as hex and as letters.
;
; @details A byte that is no letter becomes a point.
;
; @param   rcx  address of the bytes
; @param   edx  place in the file
; @retval  None
;
Show_Row:
.Show_Row_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the address
  lea       rcx, [Form_Place]                                   ; load address of the line
  call      printf                                              ; show the place
  xor       r12d, r12d                                          ; begin with byte 0
.Show_Row_Hex:
  lea       rcx, [Form_Byte]                                    ; load address of the line
  movzx     edx, byte [rbx+r12]                                 ; load one byte
  call      printf                                              ; show it
  inc       r12d                                                ; go to the next one
  cmp       r12d, ROW                                           ; compare with the count
  jl        .Show_Row_Hex                                       ; repeat for all
  mov       ecx, ' '                                            ; load the letter
  call      putchar                                             ; leave a place free
  xor       r12d, r12d                                          ; begin with byte 0 again
.Show_Row_Letter:
  movzx     eax, byte [rbx+r12]                                 ; load one byte
  mov       ecx, '.'                                            ; expect that it is no letter
  lea       r10d, [rax-32]                                      ; the letters begin with 32
  cmp       r10d, 95                                            ; and end before 127
  cmovb     ecx, eax                                            ; take it if it is one
  call      putchar                                             ; show it
  inc       r12d                                                ; go to the next one
  cmp       r12d, ROW                                           ; compare with the count
  jl        .Show_Row_Letter                                    ; repeat for all
  mov       ecx, 10                                             ; load the letter
  call      putchar                                             ; end the line
.Show_Row_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Writes a tiny file and shows all its bytes.
;
; @details It reads eight bytes at a time until nothing is left.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [Name_File]                                    ; load address of the name
  lea       rdx, [Mode_Write]                                   ; load address of the way
  call      fopen                                               ; open the file
  cmp       rax, 0                                              ; did it work?
  je        .main_No_File                                       ; no, say it
  mov       rbx, rax                                            ; keep the file
  lea       rcx, [Tiny]                                         ; place 1: address in memory
  mov       edx, 1                                              ; place 2: bytes of one thing
  mov       r8d, 32                                             ; place 3: how many things
  mov       r9, rbx                                             ; place 4: the file
  call      fwrite                                              ; write 32 bytes
  mov       rcx, rbx                                            ; load the file
  call      fclose                                              ; close it
  lea       rcx, [Name_File]                                    ; load address of the name
  lea       rdx, [Mode_Read]                                    ; load address of the way
  call      fopen                                               ; open the file
  cmp       rax, 0                                              ; did it work?
  je        .main_No_File                                       ; no, say it
  mov       rbx, rax                                            ; keep the file
  xor       r12d, r12d                                          ; begin at place 0
.main_Next:
  lea       rcx, [Row]                                          ; place 1: address in memory
  mov       edx, 1                                              ; place 2: bytes of one thing
  mov       r8d, ROW                                            ; place 3: how many things
  mov       r9, rbx                                             ; place 4: the file
  call      fread                                               ; read one row
  cmp       eax, ROW                                            ; was it a whole row?
  jne       .main_Close                                         ; no, that is the end
  lea       rcx, [Row]                                          ; load address of the row
  mov       edx, r12d                                           ; load the place
  call      Show_Row                                            ; show it
  add       r12d, ROW                                           ; go to the next row
  jmp       .main_Next                                          ; repeat
.main_Close:
  mov       rcx, rbx                                            ; load the file
  call      fclose                                              ; close it
  jmp       .main_Pop_Registers                                 ; done
.main_No_File:
  lea       rcx, [Text_No]                                      ; load address of the line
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
PS> nasm -f win64 hexdump.asm
PS> gcc hexdump.obj -o hexdump.exe
PS> .\hexdump.exe
0000  50 57 41 44 01 00 00 00  PWAD....
0008  10 00 00 00 2A 00 00 00  ....*...
0010  0C 00 00 00 04 00 00 00  ........
0018  48 45 4C 4C 4F 00 00 00  HELLO...
```

On the left stands the place in the file, in the middle the bytes in hex, on the right the same bytes as letters. A byte that is no letter becomes a point.

And what do you see there? `PWAD`, then the numbers 1 and 16, then 42, then a small list with the name `HELLO`. This is a **real WAD file**, the smallest one that makes sense. The levels of Doom and of FighterVex lie in files of exactly this form. You will read them in chapter 54. Write down the meaning of the bytes at place 4 and place 8 already now: `01 00 00 00` is the number of parts, and `10 00 00 00` is the place where the list of parts begins.

---

## Part 4: A whole file at once

Often you don’t know how large a file is. There is a small trick. Go to its end, and ask at which place you are:

**`WEEK054/load.asm`**

```nasm
.Load_File_Measure:
  mov       rcx, rbx                                            ; load the file
  xor       edx, edx                                            ; load the distance 0
  mov       r8d, FROM_END                                       ; count from the end
  call      fseek                                               ; go to the end
  mov       rcx, rbx                                            ; load the file
  call      ftell                                               ; at which place are we?
  mov       r12d, eax                                           ; that is the size
  mov       [Size], eax                                         ; keep it for the caller
  mov       rcx, rbx                                            ; load the file
  xor       edx, edx                                            ; load the distance 0
  xor       r8d, r8d                                            ; count from the beginning
  call      fseek                                               ; go back to the beginning
.Load_File_Read:
  mov       ecx, r12d                                           ; load the size
  call      malloc                                              ; ask for a room
  mov       r13, rax                                            ; keep the address
  mov       rcx, rax                                            ; place 1: address in memory
  mov       edx, 1                                              ; place 2: bytes of one thing
  mov       r8d, r12d                                           ; place 3: how many things
  mov       r9, rbx                                             ; place 4: the file
  call      fread                                               ; read everything
```

`fseek` moves the place in the file, and `ftell` tells you where it is. Then the program asks for a room of exactly this size and reads everything in one step.

**`WEEK054/load.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern fclose                                                   ; closes a file
extern fopen                                                    ; opens a file
extern fread                                                    ; reads bytes from a file
extern free                                                     ; gives room back to the heap
extern fseek                                                    ; moves the place in a file
extern ftell                                                    ; gives the place in a file
extern fwrite                                                   ; writes bytes into a file
extern malloc                                                   ; gives room on the heap
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

FROM_END                      equ 2                             ; count from the end of the file

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Name_File:
  db        "notes.txt", 0                                      ; name of the file
Mode_Write:
  db        "wb", 0                                             ; write bytes, begin empty
Mode_Read:
  db        "rb", 0                                             ; read bytes
Notes:
  db        "The server room is behind the red door.", 10       ; line 1
  db        "Bring the card.", 10                               ; line 2
Notes_End:
Size:
  dd        0                                                   ; bytes of the file
Text:
  db        "%d bytes, %d lines", 10, 0                         ; line for the answer
Text_No:
  db        "There is no such file.", 10, 0                     ; line for a mistake

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Reads a whole file into a new room.
;
; @details First it asks how long the file is.
;
; @param   rcx  address of the name
; @retval  rax  address of the bytes, or 0
;
Load_File:
.Load_File_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rdx, [Mode_Read]                                    ; load address of the way
  call      fopen                                               ; open the file
  xor       r13d, r13d                                          ; expect that it fails
  cmp       rax, 0                                              ; did it work?
  je        .Load_File_Done                                     ; no, return 0
  mov       rbx, rax                                            ; keep the file
.Load_File_Measure:
  mov       rcx, rbx                                            ; load the file
  xor       edx, edx                                            ; load the distance 0
  mov       r8d, FROM_END                                       ; count from the end
  call      fseek                                               ; go to the end
  mov       rcx, rbx                                            ; load the file
  call      ftell                                               ; at which place are we?
  mov       r12d, eax                                           ; that is the size
  mov       [Size], eax                                         ; keep it for the caller
  mov       rcx, rbx                                            ; load the file
  xor       edx, edx                                            ; load the distance 0
  xor       r8d, r8d                                            ; count from the beginning
  call      fseek                                               ; go back to the beginning
.Load_File_Read:
  mov       ecx, r12d                                           ; load the size
  call      malloc                                              ; ask for a room
  mov       r13, rax                                            ; keep the address
  mov       rcx, rax                                            ; place 1: address in memory
  mov       edx, 1                                              ; place 2: bytes of one thing
  mov       r8d, r12d                                           ; place 3: how many things
  mov       r9, rbx                                             ; place 4: the file
  call      fread                                               ; read everything
  mov       rcx, rbx                                            ; load the file
  call      fclose                                              ; close it
.Load_File_Done:
  mov       rax, r13                                            ; load the address
.Load_File_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Writes a text file, loads it and counts its lines.
;
; @details Every line ends with the byte 10.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [Name_File]                                    ; load address of the name
  lea       rdx, [Mode_Write]                                   ; load address of the way
  call      fopen                                               ; open the file
  cmp       rax, 0                                              ; did it work?
  je        .main_No_File                                       ; no, say it
  mov       rbx, rax                                            ; keep the file
  lea       rcx, [Notes]                                        ; place 1: address in memory
  mov       edx, 1                                              ; place 2: bytes of one thing
  mov       r8d, Notes_End-Notes                                ; place 3: how many things
  mov       r9, rbx                                             ; place 4: the file
  call      fwrite                                              ; write the text
  mov       rcx, rbx                                            ; load the file
  call      fclose                                              ; close it
.main_Load:
  lea       rcx, [Name_File]                                    ; load address of the name
  call      Load_File                                           ; load it
  cmp       rax, 0                                              ; did it work?
  je        .main_No_File                                       ; no, say it
  mov       rbx, rax                                            ; keep the address
  xor       r12d, r12d                                          ; no line is counted yet
  xor       r10d, r10d                                          ; begin with byte 0
.main_Next:
  cmp       byte [rbx+r10], 10                                  ; is this the end of a line?
  jne       .main_Skip                                          ; no, go on
  inc       r12d                                                ; count it
.main_Skip:
  inc       r10d                                                ; go to the next byte
  cmp       r10d, [Size]                                        ; compare with the size
  jl        .main_Next                                          ; repeat for all
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, [Size]                                         ; load the size
  mov       r8d, r12d                                           ; load the lines
  call      printf                                              ; show it
  mov       rcx, rbx                                            ; load address of the room
  call      free                                                ; give it back
  jmp       .main_Pop_Registers                                 ; done
.main_No_File:
  lea       rcx, [Text_No]                                      ; load address of the line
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
PS> nasm -f win64 load.asm
PS> gcc load.obj -o load.exe
PS> .\load.exe
56 bytes, 2 lines
```

This function `Load_File` is worth gold. Your engine will load its levels, its textures and its sounds with it. Reading everything at once is also much faster than reading many small pieces. The way to the disk is long. Remember the table in chapter 10.

---

## Part 5: Without the library

What is behind `fopen`? Three calls to the system. `CreateFileA` opens a file. Don’t wonder about its name, it opens old files, too. `WriteFile` you know from chapter 28, and `CloseHandle` closes everything that has a handle.

**`WEEK054/direct.asm`**

```nasm
.main_Open:
  lea       rcx, [Name_File]                                    ; place 1: address of the name
  mov       edx, WRITING                                        ; place 2: we want to write
  xor       r8d, r8d                                            ; place 3: nobody else may use it
  xor       r9d, r9d                                            ; place 4: nothing special
  mov       qword [rsp+32], CREATE_ALWAYS                       ; place 5: begin empty
  mov       qword [rsp+40], NORMAL                              ; place 6: a normal file
  mov       qword [rsp+48], 0                                   ; place 7: nothing special
  call      CreateFileA                                         ; open it
  mov       rbx, rax                                            ; keep the number of the file
.main_Write:
  mov       rcx, rbx                                            ; place 1: the file
  lea       rdx, [Line]                                         ; place 2: address of the bytes
  mov       r8d, Line_End-Line                                  ; place 3: how many
  lea       r9, [rsp+56]                                        ; place 4: how many were written
  mov       qword [rsp+32], 0                                   ; place 5: nothing special
  call      WriteFile                                           ; write them
  mov       r12d, [rsp+56]                                      ; keep the count
.main_Close:
```

**`WEEK054/direct.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern CloseHandle                                              ; closes a file
extern CreateFileA                                              ; opens a file
extern printf                                                   ; writes text on the screen
extern WriteFile                                                ; writes bytes into a file

global main                                                     ; let the linker see main

WRITING                       equ 0x40000000                    ; we want to write
CREATE_ALWAYS                 equ 2                             ; make the file, begin empty
NORMAL                        equ 0x80                          ; a normal file

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Name_File:
  db        "direct.txt", 0                                     ; name of the file
Line:
  db        "written by hand", 10                               ; bytes for the file
Line_End:
Text:
  db        "%d bytes written", 10, 0                           ; line for the answer

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Asks the system to open, write and close.
;
; @details These are the calls behind fopen, fwrite and fclose.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 72                                             ; 32 bytes, places 5 to 7, a number
.main_Open:
  lea       rcx, [Name_File]                                    ; place 1: address of the name
  mov       edx, WRITING                                        ; place 2: we want to write
  xor       r8d, r8d                                            ; place 3: nobody else may use it
  xor       r9d, r9d                                            ; place 4: nothing special
  mov       qword [rsp+32], CREATE_ALWAYS                       ; place 5: begin empty
  mov       qword [rsp+40], NORMAL                              ; place 6: a normal file
  mov       qword [rsp+48], 0                                   ; place 7: nothing special
  call      CreateFileA                                         ; open it
  mov       rbx, rax                                            ; keep the number of the file
.main_Write:
  mov       rcx, rbx                                            ; place 1: the file
  lea       rdx, [Line]                                         ; place 2: address of the bytes
  mov       r8d, Line_End-Line                                  ; place 3: how many
  lea       r9, [rsp+56]                                        ; place 4: how many were written
  mov       qword [rsp+32], 0                                   ; place 5: nothing special
  call      WriteFile                                           ; write them
  mov       r12d, [rsp+56]                                      ; keep the count
.main_Close:
  mov       rcx, rbx                                            ; load the file
  call      CloseHandle                                         ; close it
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, r12d                                           ; load the count
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 72                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> nasm -f win64 direct.asm
PS> gcc direct.obj -o direct.exe
PS> .\direct.exe
16 bytes written
```

The library adds a buffer to this. `fwrite` puts the bytes only into memory at first and sends them to the system when enough have been collected, or when you close the file. That makes many small steps fast. But it also explains a well-known mistake, which you will repair in the exercises.

> **Watch out**
>
> A file that comes from somewhere else can be wrong, on purpose or by accident. It says “I have 4 billion parts” and is 20 bytes long. If your program believes that, it reads far behind its room. Check every number from a file before you use it. The engine of FighterVex does that for each part of a WAD.

---

## Part 6: The code of this lesson

**`WEEK054/load.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern fclose                                                   ; closes a file
extern fopen                                                    ; opens a file
extern fread                                                    ; reads bytes from a file
extern free                                                     ; gives room back to the heap
extern fseek                                                    ; moves the place in a file
extern ftell                                                    ; gives the place in a file
extern fwrite                                                   ; writes bytes into a file
extern malloc                                                   ; gives room on the heap
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

FROM_END                      equ 2                             ; count from the end of the file

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Name_File:
  db        "notes.txt", 0                                      ; name of the file
Mode_Write:
  db        "wb", 0                                             ; write bytes, begin empty
Mode_Read:
  db        "rb", 0                                             ; read bytes
Notes:
  db        "The server room is behind the red door.", 10       ; line 1
  db        "Bring the card.", 10                               ; line 2
Notes_End:
Size:
  dd        0                                                   ; bytes of the file
Text:
  db        "%d bytes, %d lines", 10, 0                         ; line for the answer
Text_No:
  db        "There is no such file.", 10, 0                     ; line for a mistake

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Reads a whole file into a new room.
;
; @details First it asks how long the file is.
;
; @param   rcx  address of the name
; @retval  rax  address of the bytes, or 0
;
Load_File:
.Load_File_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rdx, [Mode_Read]                                    ; load address of the way
  call      fopen                                               ; open the file
  xor       r13d, r13d                                          ; expect that it fails
  cmp       rax, 0                                              ; did it work?
  je        .Load_File_Done                                     ; no, return 0
  mov       rbx, rax                                            ; keep the file
.Load_File_Measure:
  mov       rcx, rbx                                            ; load the file
  xor       edx, edx                                            ; load the distance 0
  mov       r8d, FROM_END                                       ; count from the end
  call      fseek                                               ; go to the end
  mov       rcx, rbx                                            ; load the file
  call      ftell                                               ; at which place are we?
  mov       r12d, eax                                           ; that is the size
  mov       [Size], eax                                         ; keep it for the caller
  mov       rcx, rbx                                            ; load the file
  xor       edx, edx                                            ; load the distance 0
  xor       r8d, r8d                                            ; count from the beginning
  call      fseek                                               ; go back to the beginning
.Load_File_Read:
  mov       ecx, r12d                                           ; load the size
  call      malloc                                              ; ask for a room
  mov       r13, rax                                            ; keep the address
  mov       rcx, rax                                            ; place 1: address in memory
  mov       edx, 1                                              ; place 2: bytes of one thing
  mov       r8d, r12d                                           ; place 3: how many things
  mov       r9, rbx                                             ; place 4: the file
  call      fread                                               ; read everything
  mov       rcx, rbx                                            ; load the file
  call      fclose                                              ; close it
.Load_File_Done:
  mov       rax, r13                                            ; load the address
.Load_File_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Writes a text file, loads it and counts its lines.
;
; @details Every line ends with the byte 10.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [Name_File]                                    ; load address of the name
  lea       rdx, [Mode_Write]                                   ; load address of the way
  call      fopen                                               ; open the file
  cmp       rax, 0                                              ; did it work?
  je        .main_No_File                                       ; no, say it
  mov       rbx, rax                                            ; keep the file
  lea       rcx, [Notes]                                        ; place 1: address in memory
  mov       edx, 1                                              ; place 2: bytes of one thing
  mov       r8d, Notes_End-Notes                                ; place 3: how many things
  mov       r9, rbx                                             ; place 4: the file
  call      fwrite                                              ; write the text
  mov       rcx, rbx                                            ; load the file
  call      fclose                                              ; close it
.main_Load:
  lea       rcx, [Name_File]                                    ; load address of the name
  call      Load_File                                           ; load it
  cmp       rax, 0                                              ; did it work?
  je        .main_No_File                                       ; no, say it
  mov       rbx, rax                                            ; keep the address
  xor       r12d, r12d                                          ; no line is counted yet
  xor       r10d, r10d                                          ; begin with byte 0
.main_Next:
  cmp       byte [rbx+r10], 10                                  ; is this the end of a line?
  jne       .main_Skip                                          ; no, go on
  inc       r12d                                                ; count it
.main_Skip:
  inc       r10d                                                ; go to the next byte
  cmp       r10d, [Size]                                        ; compare with the size
  jl        .main_Next                                          ; repeat for all
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, [Size]                                         ; load the size
  mov       r8d, r12d                                           ; load the lines
  call      printf                                              ; show it
  mov       rcx, rbx                                            ; load address of the room
  call      free                                                ; give it back
  jmp       .main_Pop_Registers                                 ; done
.main_No_File:
  lea       rcx, [Text_No]                                      ; load address of the line
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

> **Try it**
>
> 1. Change the hexdump so that it opens a file of your choice. Look at a picture, a song and at your own program. Which letters stand at the very beginning?
> 2. Open `notes.txt` with an editor, add a line and save it. Then let the program only read it.
> 3. What does `load` say if the file doesn’t exist? Try it with a wrong name.

---

## Part 7: Common mistakes

- **The file is not closed.** The last bytes are missing.
- **Opened with `wb` to read.** The file is empty now. There is no way back.
- **The file lies in another folder.** A name without a folder means the folder in which the program was **started**.
- **The answer of `fread` is not checked.** It tells you how much really came.

See every line of the programs of this chapter at work in [WEEK054a.md](WEEK054a.md).

---

## Part 8: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Read the dump

These are the first bytes of a file: `50 57 41 44 0B 00 00 00 F4 01 00 00`. What kind of file is it? How many parts does it have? At which place does the list begin?

### 2. Which way?

| **You want to**                               | **`fopen` with** |
| --------------------------------------------- | ---------------- |
| load a picture                                |                  |
| store a high score, the old one is not needed |                  |
| add a line at the end of a file (look it up!) |                  |

### 3. Put the lines in order

The program writes four bytes into a file that is open already. The file is in `rbx`.

```nasm
[  ]  call      fwrite
[  ]  mov       edx, 4
[  ]  call      fclose
[  ]  lea       rcx, [Level]
[  ]  mov       r9, rbx
[  ]  mov       rcx, rbx
[  ]  mov       r8d, 1
```

### 4. Be the repair shop

The program writes 90 and reads it again. It shows 0. Which call is missing, and where were the bytes in the meantime?

**`WEEK054/broken.asm`**

```nasm
  call      fwrite                                              ; write the number
  lea       rcx, [Name_File]                                    ; load address of the name
  lea       rdx, [Mode_Read]                                    ; load address of the way
  call      fopen                                               ; open it for reading
  mov       rbx, rax                                            ; keep the file
  lea       rcx, [Again]                                        ; place 1: address in memory
  mov       edx, 4                                              ; place 2: bytes of one thing
  mov       r8d, 1                                              ; place 3: how many things
  mov       r9, rbx                                             ; place 4: the file
  call      fread                                               ; read the number
```

### 5. Count in a file

Take `load`, call it `words.asm`, and count the words in place of the lines. A word begins where a letter stands behind a space, behind a new line or at the very beginning.

### 6. A copy

Write a program `copy.asm` that copies a file. Read a piece of 4,096 bytes, write as many as were read, and stop when 0 bytes come. Why don’t you have to know the size?

### 7. The best score

Write `best.asm`. After each game it loads the best score from a file. If the new one is better, it writes it. Test it with the scores 300, 120 and 450. The very first time there is no file. What should happen then?

### 8. For the game

Until now the level was a part of the program. Now it moves into a file. Write `level.asm`, which loads this text, finds the player `@`, and counts the walls `#`:

\#\#\#\#\#\#\#<br>\#..k..\#<br>\#.\#\#\#.\#<br>\#@..e.\#<br>\#\#\#\#\#\#\#

The program goes through the bytes and keeps a column and a row. At a byte 10 the row goes up and the column back to 0. From now on you can build new levels with your text editor, and **the program doesn’t change.** That is the way of Doom.

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 9: Review

1. What are the three parts of working with a file?
2. What does `fopen` return if it fails?
3. How do you find out the size of a file?
4. What does a hexdump show?
5. Why can bytes be missing if you don’t close a file?
6. Why must you check numbers that come from a file?
7. *Chapter 19:* Which number is `9A 10 00 00`?
8. *Chapter 38:* Who has to give back the room of `Load_File`?
9. *Chapter 10:* Why is it slow to read a file byte by byte from the disk?

---

## Part 10: The Programs of This Week

All programs of this chapter lie in the folder `WEEK054`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK054
```

| Program | What it does |
| --- | --- |
| [best.asm](best.asm) | Solution: a high score that survives. *(solution of an exercise)* |
| [broken.asm](broken.asm) | Exercise: this program has a mistake. Find it. |
| [copy.asm](copy.asm) | Copies a file piece by piece. *(solution of an exercise)* |
| [direct.asm](direct.asm) | Writes a file without the C library. |
| [fixed.asm](fixed.asm) | Solution: the repaired program. *(solution of an exercise)* |
| [hexdump.asm](hexdump.asm) | Looks into a file byte by byte. |
| [level.asm](level.asm) | Solution: the level lies in a file. *(solution of an exercise)* |
| [load.asm](load.asm) | Reads a whole file, whatever its size is. |
| [order.asm](order.asm) | Exercise: the lines of this program are mixed in the book. *(solution of an exercise)* |
| [words.asm](words.asm) | Counts the words of a file. *(solution of an exercise)* |
| [write.asm](write.asm) | Writes a number into a file and reads it again. |

Build a program and run it like this:

```powershell
PS> nasm -f win64 best.asm
PS> gcc best.obj -o best.exe
PS> .\best.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK054a.md](WEEK054a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [40-files.pdf](../textbook/steps/40-files.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. A file is a row of bytes with a name.
2. Open, use, close.
3. Check whether the file could be opened.
4. First ask for the size, then for the memory.
5. The ending of a name does not change the bytes.

---

## Glossary

|             |                                                          |
| ----------- | -------------------------------------------------------- |
| **file**    | A row of bytes with a name on the disk.                  |
| **hexdump** | A view of a file in hex and letters.                     |
| **WAD**     | A file with many named parts, the form of Doom’s levels. |

---

## Additional Resources

- [Slides of this week](WEEK054-SLIDES.pdf)
- [Every step in GDB](WEEK054a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/40-files.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 53](../WEEK053/WEEK053.md) | [All weeks](../README.md#syllabus) | [Week 55](../WEEK055/WEEK055.md)
