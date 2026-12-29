# Week 45a: Every Line and Every Step in GDB

This is the second notebook of [Week 45](WEEK045.md), *Project: A Text Adventure, Planning a World as a Table*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `adventure.asm`: the source code

```nasm
;
; FILE: adventure.asm
;
; DESCRIPTION:
; Project: a text adventure whose world is only data.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern getchar                                                  ; reads one letter
extern printf                                                   ; writes text on the screen
extern puts                                                     ; writes one line of text

global main                                                     ; let the linker see main

NAME                          equ 0                             ; in both: address of its name
TEXT                          equ 8                             ; in a room: address of its text
WAYS                          equ 16                            ; in a room: the four ways
ROOM_SIZE                     equ 32                            ; bytes of one room
WHERE                         equ 8                             ; in a thing: number of its room
ITEM_SIZE                     equ 16                            ; bytes of one thing
ITEMS                         equ 2                             ; number of things
NO_WAY                        equ -1                            ; there is only a wall
BAG                           equ -2                            ; the thing is in the bag
START                         equ 0                             ; first room
GOAL                          equ 4                             ; last room, it is locked
KEY                           equ 0                             ; thing that opens it

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Name_0:
  db        "Lobby", 0                                          ; name of room 0
Text_0:
  db        "A dead screen. Rain at the window.", 0             ; what you see in room 0
Name_1:
  db        "Corridor", 0                                       ; name of room 1
Text_1:
  db        "Cables hang from the ceiling. "                    ; what you see in room 1
  db        "Somewhere a fan runs.", 0                          ; second part
Name_2:
  db        "Office", 0                                         ; name of room 2
Text_2:
  db        "Cold coffee. Somebody left in a hurry.", 0         ; what you see in room 2
Name_3:
  db        "Storage", 0                                        ; name of room 3
Text_3:
  db        "Shelves full of old computers.", 0                 ; what you see in room 3
Name_4:
  db        "Server room", 0                                    ; name of room 4
Text_4:
  db        "A thousand green lights. You made it.", 0          ; what you see in room 4
Item_0:
  db        "a keycard", 0                                      ; name of thing 0
Item_1:
  db        "a flashlight", 0                                   ; name of thing 1
Rooms:
  dq        Name_0, Text_0                                      ; room 0
  dd        1, -1, -1, -1                                       ; north, south, west, east
  dq        Name_1, Text_1                                      ; room 1
  dd        4, 0, 2, 3                                          ; north, south, west, east
  dq        Name_2, Text_2                                      ; room 2
  dd        -1, -1, -1, 1                                       ; north, south, west, east
  dq        Name_3, Text_3                                      ; room 3
  dd        -1, -1, 1, -1                                       ; north, south, west, east
  dq        Name_4, Text_4                                      ; room 4
  dd        -1, 1, -1, -1                                       ; north, south, west, east
Items:
  dq        Item_0                                              ; thing 0
  dd        2, 0                                                ; its room, and 4 free bytes
  dq        Item_1                                              ; thing 1
  dd        3, 0                                                ; its room, and 4 free bytes
Place:
  dd        START                                               ; room of the player
Form_Room:
  db        10, "== %s ==", 10, "%s", 10, 0                     ; name and text of a room
Form_See:
  db        "You see %s.", 10, 0                                ; thing in the room
Form_Have:
  db        "You carry %s.", 10, 0                              ; thing in the bag
Form_Take:
  db        "You take %s.", 10, 0                               ; thing that was taken
Say_Help:
  db        "Type n, s, w, e to walk, t to take, "              ; first part of the help
  db        "b for the bag, q to quit.", 0                      ; second part
Say_Wall:
  db        "There is only a wall.", 0                          ; no way
Say_Locked:
  db        "The door is locked. "                              ; first part
  db        "A small red light waits for a card.", 0            ; second part
Say_Won:
  db        "You are in. "                                      ; first part of the end
  db        "This is where your next story begins.", 0          ; second part

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Gives the address of a room.
;
; @details All rooms have the same size, so a multiplication is enough.
;
; @param   ecx  number of the room
; @retval  rax  address of the room
;
Find_Room:
.Find_Room_Calculate:
  mov       eax, ecx                                            ; load the number
  imul      eax, ROOM_SIZE                                      ; how far behind the first one?
  lea       rcx, [Rooms]                                        ; load address of the first one
  add       rax, rcx                                            ; add the distance
  ret                                                           ; return to caller

;
; @brief   Shows all things that are at one place.
;
; @details The place is a room or the bag.
;
; @param   ecx  number of the place
; @param   rdx  line for one thing
; @retval  None
;
Show_Things:
.Show_Things_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  push      r14                                                 ; push r14 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       r12d, ecx                                           ; keep the place
  mov       r13, rdx                                            ; keep the line
  lea       rbx, [Items]                                        ; load address of the first thing
  mov       r14d, ITEMS                                         ; load the number of things
.Show_Things_Next:
  cmp       [rbx+WHERE], r12d                                   ; is the thing here?
  jne       .Show_Things_Skip                                   ; no, go on
  mov       rcx, r13                                            ; load address of the line
  mov       rdx, [rbx+NAME]                                     ; load address of the name
  call      printf                                              ; show it
.Show_Things_Skip:
  add       rbx, ITEM_SIZE                                      ; go to the next thing
  dec       r14d                                                ; one thing less
  jnz       .Show_Things_Next                                   ; repeat for all things
.Show_Things_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r14                                                 ; pop r14 from the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Shows where the player is and what lies there.
;
; @details It only reads the table. It knows no room by name.
;
; @param   None
; @retval  None
;
Show_Room:
.Show_Room_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ecx, [Place]                                        ; load the room of the player
  call      Find_Room                                           ; get its address
  lea       rcx, [Form_Room]                                    ; load address of the line
  mov       rdx, [rax+NAME]                                     ; load address of the name
  mov       r8, [rax+TEXT]                                      ; load address of the text
  call      printf                                              ; show both
  mov       ecx, [Place]                                        ; load the room of the player
  lea       rdx, [Form_See]                                     ; load address of the line
  call      Show_Things                                         ; show what lies here
.Show_Room_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Puts everything in this room into the bag.
;
; @details A thing is taken by writing another place into it.
;
; @param   None
; @retval  None
;
Take_Things:
.Take_Things_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ecx, [Place]                                        ; load the room of the player
  lea       rdx, [Form_Take]                                    ; load address of the line
  call      Show_Things                                         ; say what is taken
  mov       eax, [Place]                                        ; load the room of the player
  lea       rbx, [Items]                                        ; load address of the first thing
  mov       r12d, ITEMS                                         ; load the number of things
.Take_Things_Next:
  cmp       [rbx+WHERE], eax                                    ; is the thing here?
  jne       .Take_Things_Skip                                   ; no, go on
  mov       dword [rbx+WHERE], BAG                              ; put it into the bag
.Take_Things_Skip:
  add       rbx, ITEM_SIZE                                      ; go to the next thing
  dec       r12d                                                ; one thing less
  jnz       .Take_Things_Next                                   ; repeat for all things
.Take_Things_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Goes through one of the four ways, if it can.
;
; @details 0 is north, 1 is south, 2 is west, 3 is east.
;
; @param   ecx  number of the way
; @retval  None
;
Walk:
.Walk_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ebx, ecx                                            ; keep the way
  mov       ecx, [Place]                                        ; load the room of the player
  call      Find_Room                                           ; get its address
  mov       ebx, [rax+WAYS+rbx*4]                               ; where does this way go?
.Walk_Check:
  lea       rcx, [Say_Wall]                                     ; expect a wall
  cmp       ebx, NO_WAY                                         ; is there no way?
  je        .Walk_Say                                           ; right, say it
  cmp       ebx, GOAL                                           ; is it the locked room?
  jne       .Walk_Go                                            ; no, go on
  lea       rcx, [Say_Locked]                                   ; expect that the key is missing
  cmp       dword [Items+KEY*ITEM_SIZE+WHERE], BAG              ; is it in the bag?
  jne       .Walk_Say                                           ; no, say it
.Walk_Go:
  mov       [Place], ebx                                        ; the player is in the new room
  call      Show_Room                                           ; show it
  jmp       .Walk_Pop_Registers                                 ; done
.Walk_Say:
  call      puts                                                ; say why not
.Walk_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Does what one letter says.
;
; @details Letters that it does not know are ignored, also the Enter key.
;
; @param   ecx  the letter
; @retval  None
;
Obey:
.Obey_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       eax, ecx                                            ; load the letter
  cmp       eax, 't'                                            ; take?
  je        .Obey_Take                                          ; branch if it is
  cmp       eax, 'b'                                            ; bag?
  je        .Obey_Bag                                           ; branch if it is
  mov       ecx, 0                                              ; way to the north
  cmp       eax, 'n'                                            ; north?
  je        .Obey_Walk                                          ; branch if it is
  mov       ecx, 1                                              ; way to the south
  cmp       eax, 's'                                            ; south?
  je        .Obey_Walk                                          ; branch if it is
  mov       ecx, 2                                              ; way to the west
  cmp       eax, 'w'                                            ; west?
  je        .Obey_Walk                                          ; branch if it is
  mov       ecx, 3                                              ; way to the east
  cmp       eax, 'e'                                            ; east?
  je        .Obey_Walk                                          ; branch if it is
  jmp       .Obey_Pop_Registers                                 ; unknown letter
.Obey_Take:
  call      Take_Things                                         ; take everything here
  jmp       .Obey_Pop_Registers                                 ; done
.Obey_Bag:
  mov       ecx, BAG                                            ; the bag is a place too
  lea       rdx, [Form_Have]                                    ; load address of the line
  call      Show_Things                                         ; show what is in it
  jmp       .Obey_Pop_Registers                                 ; done
.Obey_Walk:
  call      Walk                                                ; go there
.Obey_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Plays until the player is in the last room or quits.
;
; @details Read a letter, obey, look if it is over: the loop of every game.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [Say_Help]                                     ; load address of the help
  call      puts                                                ; show it
  call      Show_Room                                           ; show the first room
.main_Next:
  call      getchar                                             ; read one letter
  cmp       eax, 'q'                                            ; quit?
  je        .main_Pop_Registers                                 ; branch if it is
  cmp       eax, -1                                             ; is there no more input?
  je        .main_Pop_Registers                                 ; branch if there is none
  mov       ecx, eax                                            ; load the letter
  call      Obey                                                ; do it
  cmp       dword [Place], GOAL                                 ; is the player in the last room?
  jne       .main_Next                                          ; no, go on
.main_Won:
  lea       rcx, [Say_Won]                                      ; load address of the last line
  call      puts                                                ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                                         | **What it does**                                             |
| -------- | ------------------------------------------------ | ------------------------------------------------------------ |
| 12       | `default rel`                                    | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern getchar`                                 | `getchar` is not in this file. The linker finds it in a library. |
| 15       | `extern printf`                                  | `printf` is not in this file. The linker finds it in a library. |
| 16       | `extern puts`                                    | `puts` is not in this file. The linker finds it in a library. |
| 18       | `global main`                                    | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 20       | `NAME equ 0`                                     | It gives a number a name: `NAME` means `0` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 21       | `TEXT equ 8`                                     | It gives a number a name: `TEXT` means `8` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 22       | `WAYS equ 16`                                    | It gives a number a name: `WAYS` means `16` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 23       | `ROOM_SIZE equ 32`                               | It gives a number a name: `ROOM_SIZE` means `32` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 24       | `WHERE equ 8`                                    | It gives a number a name: `WHERE` means `8` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 25       | `ITEM_SIZE equ 16`                               | It gives a number a name: `ITEM_SIZE` means `16` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 26       | `ITEMS equ 2`                                    | It gives a number a name: `ITEMS` means `2` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 27       | `NO_WAY equ -1`                                  | It gives a number a name: `NO_WAY` means `-1` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 28       | `BAG equ -2`                                     | It gives a number a name: `BAG` means `-2` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 29       | `START equ 0`                                    | It gives a number a name: `START` means `0` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 30       | `GOAL equ 4`                                     | It gives a number a name: `GOAL` means `4` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 31       | `KEY equ 0`                                      | It gives a number a name: `KEY` means `0` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 37       | `section .data`                                  | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 38       | `Name_0:`                                        | A name for the memory that follows. In the code, `Name_0` is the address of its first byte, and `[Name_0]` is what lies there. |
| 39       | `db "Lobby", 0`                                  | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 40       | `Text_0:`                                        | A name for the memory that follows. In the code, `Text_0` is the address of its first byte, and `[Text_0]` is what lies there. |
| 41       | `db "A dead screen. Rain at the window.", 0`     | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 42       | `Name_1:`                                        | A name for the memory that follows. In the code, `Name_1` is the address of its first byte, and `[Name_1]` is what lies there. |
| 43       | `db "Corridor", 0`                               | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 44       | `Text_1:`                                        | A name for the memory that follows. In the code, `Text_1` is the address of its first byte, and `[Text_1]` is what lies there. |
| 45       | `db "Cables hang from the ceiling. "`            | It writes text into memory. `db` means 1 byte for each letter. |
| 46       | `db "Somewhere a fan runs.", 0`                  | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 47       | `Name_2:`                                        | A name for the memory that follows. In the code, `Name_2` is the address of its first byte, and `[Name_2]` is what lies there. |
| 48       | `db "Office", 0`                                 | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 49       | `Text_2:`                                        | A name for the memory that follows. In the code, `Text_2` is the address of its first byte, and `[Text_2]` is what lies there. |
| 50       | `db "Cold coffee. Somebody left in a hurry.", 0` | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 51       | `Name_3:`                                        | A name for the memory that follows. In the code, `Name_3` is the address of its first byte, and `[Name_3]` is what lies there. |
| 52       | `db "Storage", 0`                                | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 53       | `Text_3:`                                        | A name for the memory that follows. In the code, `Text_3` is the address of its first byte, and `[Text_3]` is what lies there. |
| 54       | `db "Shelves full of old computers.", 0`         | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 55       | `Name_4:`                                        | A name for the memory that follows. In the code, `Name_4` is the address of its first byte, and `[Name_4]` is what lies there. |
| 56       | `db "Server room", 0`                            | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 57       | `Text_4:`                                        | A name for the memory that follows. In the code, `Text_4` is the address of its first byte, and `[Text_4]` is what lies there. |
| 58       | `db "A thousand green lights. You made it.", 0`  | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 59       | `Item_0:`                                        | A name for the memory that follows. In the code, `Item_0` is the address of its first byte, and `[Item_0]` is what lies there. |
| 60       | `db "a keycard", 0`                              | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 61       | `Item_1:`                                        | A name for the memory that follows. In the code, `Item_1` is the address of its first byte, and `[Item_1]` is what lies there. |
| 62       | `db "a flashlight", 0`                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 63       | `Rooms:`                                         | A name for the memory that follows. In the code, `Rooms` is the address of its first byte, and `[Rooms]` is what lies there. |
| 64       | `dq Name_0, Text_0`                              | It writes 2 numbers into memory. `dq` means 8 bytes for each number. |
| 65       | `dd 1, -1, -1, -1`                               | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 66       | `dq Name_1, Text_1`                              | It writes 2 numbers into memory. `dq` means 8 bytes for each number. |
| 67       | `dd 4, 0, 2, 3`                                  | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 68       | `dq Name_2, Text_2`                              | It writes 2 numbers into memory. `dq` means 8 bytes for each number. |
| 69       | `dd -1, -1, -1, 1`                               | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 70       | `dq Name_3, Text_3`                              | It writes 2 numbers into memory. `dq` means 8 bytes for each number. |
| 71       | `dd -1, -1, 1, -1`                               | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 72       | `dq Name_4, Text_4`                              | It writes 2 numbers into memory. `dq` means 8 bytes for each number. |
| 73       | `dd -1, 1, -1, -1`                               | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 74       | `Items:`                                         | A name for the memory that follows. In the code, `Items` is the address of its first byte, and `[Items]` is what lies there. |
| 75       | `dq Item_0`                                      | It writes a number into memory. `dq` means 8 bytes for each number. |
| 76       | `dd 2, 0`                                        | It writes 2 numbers into memory. `dd` means 4 bytes for each number. |
| 77       | `dq Item_1`                                      | It writes a number into memory. `dq` means 8 bytes for each number. |
| 78       | `dd 3, 0`                                        | It writes 2 numbers into memory. `dd` means 4 bytes for each number. |
| 79       | `Place:`                                         | A name for the memory that follows. In the code, `Place` is the address of its first byte, and `[Place]` is what lies there. |
| 80       | `dd START`                                       | It writes a number into memory. `dd` means 4 bytes for each number. |
| 81       | `Form_Room:`                                     | A name for the memory that follows. In the code, `Form_Room` is the address of its first byte, and `[Form_Room]` is what lies there. |
| 82       | `db 10, "== %s ==", 10, "%s", 10, 0`             | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 83       | `Form_See:`                                      | A name for the memory that follows. In the code, `Form_See` is the address of its first byte, and `[Form_See]` is what lies there. |
| 84       | `db "You see %s.", 10, 0`                        | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 85       | `Form_Have:`                                     | A name for the memory that follows. In the code, `Form_Have` is the address of its first byte, and `[Form_Have]` is what lies there. |
| 86       | `db "You carry %s.", 10, 0`                      | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 87       | `Form_Take:`                                     | A name for the memory that follows. In the code, `Form_Take` is the address of its first byte, and `[Form_Take]` is what lies there. |
| 88       | `db "You take %s.", 10, 0`                       | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 89       | `Say_Help:`                                      | A name for the memory that follows. In the code, `Say_Help` is the address of its first byte, and `[Say_Help]` is what lies there. |
| 90       | `db "Type n, s, w, e to walk, t to take, "`      | It writes text into memory. `db` means 1 byte for each letter. |
| 91       | `db "b for the bag, q to quit.", 0`              | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 92       | `Say_Wall:`                                      | A name for the memory that follows. In the code, `Say_Wall` is the address of its first byte, and `[Say_Wall]` is what lies there. |
| 93       | `db "There is only a wall.", 0`                  | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 94       | `Say_Locked:`                                    | A name for the memory that follows. In the code, `Say_Locked` is the address of its first byte, and `[Say_Locked]` is what lies there. |
| 95       | `db "The door is locked. "`                      | It writes text into memory. `db` means 1 byte for each letter. |
| 96       | `db "A small red light waits for a card.", 0`    | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 97       | `Say_Won:`                                       | A name for the memory that follows. In the code, `Say_Won` is the address of its first byte, and `[Say_Won]` is what lies there. |
| 98       | `db "You are in. "`                              | It writes text into memory. `db` means 1 byte for each letter. |
| 99       | `db "This is where your next story begins.", 0`  | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 105      | `section .text`                                  | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 115      | `Find_Room:`                                     | The function `Find_Room` begins here. What it does: Gives the address of a room. |
| 116      | `.Find_Room_Calculate:`                          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Find_Room_Calculate`. |
| 117      | `mov eax, ecx`                                   | It copies the number in `ecx` into `eax`. `ecx` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 118      | `imul eax, ROOM_SIZE`                            | It multiplies `eax` by the number `ROOM_SIZE` (that is 32). The product stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. CF and OF become 1 if the product does not fit. |
| 119      | `lea rcx, [Rooms]`                               | It works out the address of `Rooms` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 120      | `add rax, rcx`                                   | It adds the number in `rcx` to `rax` (8 bytes). The sum stays in `rax`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 121      | `ret`                                            | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 132      | `Show_Things:`                                   | The function `Show_Things` begins here. What it does: Shows all things that are at one place. |
| 133      | `.Show_Things_Push_Registers:`                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Things_Push_Registers`. |
| 134      | `push rbx`                                       | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 135      | `push r12`                                       | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 136      | `push r13`                                       | It puts the number in `r13` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 137      | `push r14`                                       | It puts the number in `r14` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 138      | `sub rsp, 40`                                    | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 139      | `mov r12d, ecx`                                  | It copies the number in `ecx` into `r12d`. `ecx` keeps its number, the old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 140      | `mov r13, rdx`                                   | It copies the number in `rdx` into `r13`. `rdx` keeps its number, the old number in `r13` is gone. No flag changes. |
| 141      | `lea rbx, [Items]`                               | It works out the address of `Items` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 142      | `mov r14d, ITEMS`                                | It puts the number `ITEMS` (that is 2) into `r14d`. The old number in `r14d` is gone. Writing to `r14d` sets the upper half of `r14` to 0. No flag changes. |
| 143      | `.Show_Things_Next:`                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Things_Next`. |
| 144      | `cmp [rbx+WHERE], r12d`                          | It compares the number in memory at the address in `rbx` plus `WHERE` (that is 8) (4 bytes) with the number in `r12d`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 145      | `jne .Show_Things_Skip`                          | It asks: were the two numbers different? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Show_Things_Skip`. If no, it simply goes on with the next line. |
| 146      | `mov rcx, r13`                                   | It copies the number in `r13` into `rcx`. `r13` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 147      | `mov rdx, [rbx+NAME]`                            | It goes to the memory at the address in `rbx` plus `NAME` (that is 0), reads 8 bytes and copies them into `rdx`. The memory keeps its number. The old number in `rdx` is gone. No flag changes. |
| 148      | `call printf`                                    | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 149      | `.Show_Things_Skip:`                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Things_Skip`. |
| 150      | `add rbx, ITEM_SIZE`                             | It adds the number `ITEM_SIZE` (that is 16) to `rbx` (8 bytes). The sum stays in `rbx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 151      | `dec r14d`                                       | It subtracts 1 from `r14d` (4 bytes). Writing to `r14d` sets the upper half of `r14` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 152      | `jnz .Show_Things_Next`                          | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Show_Things_Next`. If no, it simply goes on with the next line. |
| 153      | `.Show_Things_Pop_Registers:`                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Things_Pop_Registers`. |
| 154      | `add rsp, 40`                                    | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 155      | `pop r14`                                        | It takes the top number from the stack and puts it into `r14`, then `rsp` becomes 8 larger. No flag changes. |
| 156      | `pop r13`                                        | It takes the top number from the stack and puts it into `r13`, then `rsp` becomes 8 larger. No flag changes. |
| 157      | `pop r12`                                        | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 158      | `pop rbx`                                        | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 159      | `ret`                                            | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 169      | `Show_Room:`                                     | The function `Show_Room` begins here. What it does: Shows where the player is and what lies there. |
| 170      | `.Show_Room_Push_Registers:`                     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Room_Push_Registers`. |
| 171      | `sub rsp, 40`                                    | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 172      | `mov ecx, [Place]`                               | It goes to the memory at the place that is called `Place`, reads 4 bytes and copies them into `ecx`. The memory keeps its number. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 173      | `call Find_Room`                                 | It calls the function `Find_Room`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Find_Room`. When `Find_Room` is done, its `ret` comes back to the next line. What `Find_Room` does: Gives the address of a room. |
| 174      | `lea rcx, [Form_Room]`                           | It works out the address of `Form_Room` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 175      | `mov rdx, [rax+NAME]`                            | It goes to the memory at the address in `rax` plus `NAME` (that is 0), reads 8 bytes and copies them into `rdx`. The memory keeps its number. The old number in `rdx` is gone. No flag changes. |
| 176      | `mov r8, [rax+TEXT]`                             | It goes to the memory at the address in `rax` plus `TEXT` (that is 8), reads 8 bytes and copies them into `r8`. The memory keeps its number. The old number in `r8` is gone. No flag changes. |
| 177      | `call printf`                                    | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 178      | `mov ecx, [Place]`                               | It goes to the memory at the place that is called `Place`, reads 4 bytes and copies them into `ecx`. The memory keeps its number. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 179      | `lea rdx, [Form_See]`                            | It works out the address of `Form_See` and puts this address into `rdx`. It only calculates: it does not read the memory. No flag changes. |
| 180      | `call Show_Things`                               | It calls the function `Show_Things`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Things`. When `Show_Things` is done, its `ret` comes back to the next line. What `Show_Things` does: Shows all things that are at one place. |
| 181      | `.Show_Room_Pop_Registers:`                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Room_Pop_Registers`. |
| 182      | `add rsp, 40`                                    | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 183      | `ret`                                            | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 193      | `Take_Things:`                                   | The function `Take_Things` begins here. What it does: Puts everything in this room into the bag. |
| 194      | `.Take_Things_Push_Registers:`                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Take_Things_Push_Registers`. |
| 195      | `push rbx`                                       | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 196      | `push r12`                                       | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 197      | `sub rsp, 40`                                    | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 198      | `mov ecx, [Place]`                               | It goes to the memory at the place that is called `Place`, reads 4 bytes and copies them into `ecx`. The memory keeps its number. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 199      | `lea rdx, [Form_Take]`                           | It works out the address of `Form_Take` and puts this address into `rdx`. It only calculates: it does not read the memory. No flag changes. |
| 200      | `call Show_Things`                               | It calls the function `Show_Things`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Things`. When `Show_Things` is done, its `ret` comes back to the next line. What `Show_Things` does: Shows all things that are at one place. |
| 201      | `mov eax, [Place]`                               | It goes to the memory at the place that is called `Place`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 202      | `lea rbx, [Items]`                               | It works out the address of `Items` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 203      | `mov r12d, ITEMS`                                | It puts the number `ITEMS` (that is 2) into `r12d`. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 204      | `.Take_Things_Next:`                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Take_Things_Next`. |
| 205      | `cmp [rbx+WHERE], eax`                           | It compares the number in memory at the address in `rbx` plus `WHERE` (that is 8) (4 bytes) with the number in `eax`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 206      | `jne .Take_Things_Skip`                          | It asks: were the two numbers different? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Take_Things_Skip`. If no, it simply goes on with the next line. |
| 207      | `mov dword [rbx+WHERE], BAG`                     | It copies the number `BAG` (that is -2) into the memory at the address in `rbx` plus `WHERE` (that is 8) (4 bytes). The old number there is gone. No flag changes. |
| 208      | `.Take_Things_Skip:`                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Take_Things_Skip`. |
| 209      | `add rbx, ITEM_SIZE`                             | It adds the number `ITEM_SIZE` (that is 16) to `rbx` (8 bytes). The sum stays in `rbx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 210      | `dec r12d`                                       | It subtracts 1 from `r12d` (4 bytes). Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 211      | `jnz .Take_Things_Next`                          | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Take_Things_Next`. If no, it simply goes on with the next line. |
| 212      | `.Take_Things_Pop_Registers:`                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Take_Things_Pop_Registers`. |
| 213      | `add rsp, 40`                                    | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 214      | `pop r12`                                        | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 215      | `pop rbx`                                        | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 216      | `ret`                                            | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 226      | `Walk:`                                          | The function `Walk` begins here. What it does: Goes through one of the four ways, if it can. |
| 227      | `.Walk_Push_Registers:`                          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Walk_Push_Registers`. |
| 228      | `push rbx`                                       | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 229      | `sub rsp, 32`                                    | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 230      | `mov ebx, ecx`                                   | It copies the number in `ecx` into `ebx`. `ecx` keeps its number, the old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 231      | `mov ecx, [Place]`                               | It goes to the memory at the place that is called `Place`, reads 4 bytes and copies them into `ecx`. The memory keeps its number. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 232      | `call Find_Room`                                 | It calls the function `Find_Room`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Find_Room`. When `Find_Room` is done, its `ret` comes back to the next line. What `Find_Room` does: Gives the address of a room. |
| 233      | `mov ebx, [rax+WAYS+rbx*4]`                      | It goes to the memory at the address in `rax` plus `WAYS` (that is 16) plus `rbx` times 4, reads 4 bytes and copies them into `ebx`. The memory keeps its number. The old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 234      | `.Walk_Check:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Walk_Check`. |
| 235      | `lea rcx, [Say_Wall]`                            | It works out the address of `Say_Wall` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 236      | `cmp ebx, NO_WAY`                                | It compares the number in `ebx` (4 bytes) with the number `NO_WAY` (that is -1). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 237      | `je .Walk_Say`                                   | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Walk_Say`. If no, it simply goes on with the next line. |
| 238      | `cmp ebx, GOAL`                                  | It compares the number in `ebx` (4 bytes) with the number `GOAL` (that is 4). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 239      | `jne .Walk_Go`                                   | It asks: were the two numbers different? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Walk_Go`. If no, it simply goes on with the next line. |
| 240      | `lea rcx, [Say_Locked]`                          | It works out the address of `Say_Locked` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 241      | `cmp dword [Items+KEY*ITEM_SIZE+WHERE], BAG`     | It compares the number in memory at the address of `Items` plus `KEY*ITEM_SIZE` plus `WHERE` (that is 8) (4 bytes) with the number `BAG` (that is -2). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 242      | `jne .Walk_Say`                                  | It asks: were the two numbers different? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Walk_Say`. If no, it simply goes on with the next line. |
| 243      | `.Walk_Go:`                                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Walk_Go`. |
| 244      | `mov [Place], ebx`                               | It copies the number in `ebx` into the memory at the place that is called `Place` (4 bytes). The old number there is gone. No flag changes. |
| 245      | `call Show_Room`                                 | It calls the function `Show_Room`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Room`. When `Show_Room` is done, its `ret` comes back to the next line. What `Show_Room` does: Shows where the player is and what lies there. |
| 246      | `jmp .Walk_Pop_Registers`                        | It jumps to `.Walk_Pop_Registers`, always, without a question. The program goes on there. No flag changes. |
| 247      | `.Walk_Say:`                                     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Walk_Say`. |
| 248      | `call puts`                                      | It calls the function `puts`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `puts`. When `puts` is done, its `ret` comes back to the next line. What `puts` does: writes one line of text. |
| 249      | `.Walk_Pop_Registers:`                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Walk_Pop_Registers`. |
| 250      | `add rsp, 32`                                    | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 251      | `pop rbx`                                        | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 252      | `ret`                                            | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 262      | `Obey:`                                          | The function `Obey` begins here. What it does: Does what one letter says. |
| 263      | `.Obey_Push_Registers:`                          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Obey_Push_Registers`. |
| 264      | `sub rsp, 40`                                    | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 265      | `mov eax, ecx`                                   | It copies the number in `ecx` into `eax`. `ecx` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 266      | `cmp eax, 't'`                                   | It compares the number in `eax` (4 bytes) with the letter t (code 116). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 267      | `je .Obey_Take`                                  | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Obey_Take`. If no, it simply goes on with the next line. |
| 268      | `cmp eax, 'b'`                                   | It compares the number in `eax` (4 bytes) with the letter b (code 98). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 269      | `je .Obey_Bag`                                   | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Obey_Bag`. If no, it simply goes on with the next line. |
| 270      | `mov ecx, 0`                                     | It puts the number 0 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 271      | `cmp eax, 'n'`                                   | It compares the number in `eax` (4 bytes) with the letter n (code 110). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 272      | `je .Obey_Walk`                                  | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Obey_Walk`. If no, it simply goes on with the next line. |
| 273      | `mov ecx, 1`                                     | It puts the number 1 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 274      | `cmp eax, 's'`                                   | It compares the number in `eax` (4 bytes) with the letter s (code 115). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 275      | `je .Obey_Walk`                                  | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Obey_Walk`. If no, it simply goes on with the next line. |
| 276      | `mov ecx, 2`                                     | It puts the number 2 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 277      | `cmp eax, 'w'`                                   | It compares the number in `eax` (4 bytes) with the letter w (code 119). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 278      | `je .Obey_Walk`                                  | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Obey_Walk`. If no, it simply goes on with the next line. |
| 279      | `mov ecx, 3`                                     | It puts the number 3 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 280      | `cmp eax, 'e'`                                   | It compares the number in `eax` (4 bytes) with the letter e (code 101). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 281      | `je .Obey_Walk`                                  | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Obey_Walk`. If no, it simply goes on with the next line. |
| 282      | `jmp .Obey_Pop_Registers`                        | It jumps to `.Obey_Pop_Registers`, always, without a question. The program goes on there. No flag changes. |
| 283      | `.Obey_Take:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Obey_Take`. |
| 284      | `call Take_Things`                               | It calls the function `Take_Things`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Take_Things`. When `Take_Things` is done, its `ret` comes back to the next line. What `Take_Things` does: Puts everything in this room into the bag. |
| 285      | `jmp .Obey_Pop_Registers`                        | It jumps to `.Obey_Pop_Registers`, always, without a question. The program goes on there. No flag changes. |
| 286      | `.Obey_Bag:`                                     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Obey_Bag`. |
| 287      | `mov ecx, BAG`                                   | It puts the number `BAG` (that is -2) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 288      | `lea rdx, [Form_Have]`                           | It works out the address of `Form_Have` and puts this address into `rdx`. It only calculates: it does not read the memory. No flag changes. |
| 289      | `call Show_Things`                               | It calls the function `Show_Things`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Things`. When `Show_Things` is done, its `ret` comes back to the next line. What `Show_Things` does: Shows all things that are at one place. |
| 290      | `jmp .Obey_Pop_Registers`                        | It jumps to `.Obey_Pop_Registers`, always, without a question. The program goes on there. No flag changes. |
| 291      | `.Obey_Walk:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Obey_Walk`. |
| 292      | `call Walk`                                      | It calls the function `Walk`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Walk`. When `Walk` is done, its `ret` comes back to the next line. What `Walk` does: Goes through one of the four ways, if it can. |
| 293      | `.Obey_Pop_Registers:`                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Obey_Pop_Registers`. |
| 294      | `add rsp, 40`                                    | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 295      | `ret`                                            | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 305      | `main:`                                          | The function `main` begins here. What it does: Plays until the player is in the last room or quits. |
| 306      | `.main_Push_Registers:`                          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 307      | `sub rsp, 40`                                    | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 308      | `lea rcx, [Say_Help]`                            | It works out the address of `Say_Help` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 309      | `call puts`                                      | It calls the function `puts`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `puts`. When `puts` is done, its `ret` comes back to the next line. What `puts` does: writes one line of text. |
| 310      | `call Show_Room`                                 | It calls the function `Show_Room`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Room`. When `Show_Room` is done, its `ret` comes back to the next line. What `Show_Room` does: Shows where the player is and what lies there. |
| 311      | `.main_Next:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 312      | `call getchar`                                   | It calls the function `getchar`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `getchar`. When `getchar` is done, its `ret` comes back to the next line. What `getchar` does: reads one letter. |
| 313      | `cmp eax, 'q'`                                   | It compares the number in `eax` (4 bytes) with the letter q (code 113). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 314      | `je .main_Pop_Registers`                         | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Pop_Registers`. If no, it simply goes on with the next line. |
| 315      | `cmp eax, -1`                                    | It compares the number in `eax` (4 bytes) with the number -1. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 316      | `je .main_Pop_Registers`                         | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Pop_Registers`. If no, it simply goes on with the next line. |
| 317      | `mov ecx, eax`                                   | It copies the number in `eax` into `ecx`. `eax` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 318      | `call Obey`                                      | It calls the function `Obey`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Obey`. When `Obey` is done, its `ret` comes back to the next line. What `Obey` does: Does what one letter says. |
| 319      | `cmp dword [Place], GOAL`                        | It compares the number in memory at the place that is called `Place` (4 bytes) with the number `GOAL` (that is 4). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 320      | `jne .main_Next`                                 | It asks: were the two numbers different? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 321      | `.main_Won:`                                     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Won`. |
| 322      | `lea rcx, [Say_Won]`                             | It works out the address of `Say_Won` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 323      | `call puts`                                      | It calls the function `puts`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `puts`. When `puts` is done, its `ret` comes back to the next line. What `puts` does: writes one line of text. |
| 324      | `.main_Pop_Registers:`                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 325      | `xor eax, eax`                                   | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 326      | `add rsp, 40`                                    | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 327      | `ret`                                            | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `adventure` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK045
PS> nasm -f win64 adventure.asm
PS> gcc adventure.obj -o adventure.exe
PS> gdb -q .\adventure.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run < adventure.in
Breakpoint 1, 0x00007ff639aa15d3 in main ()
(gdb) x/i $rip
=> 0x7ff639aa15d3 <main>:    sub    rsp,0x28
```

This program waits for the keyboard. For the book we typed this, one after the other: `n`, `n`, `w`, `t`, `b`, `e`, `n`, `q`. It stands in the file `adventure.in` next to the program. The sign `<` gives this file to the program instead of the keyboard, so that you see the same steps as in the book. `gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 45 adventure
```

#### Step 1 of 754, line 307: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff639aa15d3 <main>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff639aa7170     140695506153840        r8  0x7373e0           7566304              * rip    0x7ff639aa15d7     <main+4>
  rbx 0x7ff639aa7040     140695506153536        r9  0x739dd8           7577048                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xe4cbcaa65638     251563929392696        cs     0x33               51
  rdx 0x72dfd0           7528400                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff639aa7040
0x5ffe80:    0x0000000000000001    0x00007ff639aa10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 40 = 6291040 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe60`. `rip` was `0x7ff639aa15d3` and is now `0x7ff639aa15d7`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 754, line 308: `lea rcx, [Say_Help]`

*load address of the help*

```text
(gdb) x/i $rip
=> 0x7ff639aa15d7 <main+4>:    lea    rcx,[rip+0x1c22]        # 0x7ff639aa3200 <Say_Help>
(gdb) stepi
(gdb) info registers
  rax 0x7ff639aa7170     140695506153840        r8  0x7373e0           7566304              * rip    0x7ff639aa15de     <main+11>
  rbx 0x7ff639aa7040     140695506153536        r9  0x739dd8           7577048                eflags 0x206              [ PF IF ]
* rcx 0x7ff639aa3200     140695506137600        r10 0xe4cbcaa65638     251563929392696        cs     0x33               51
  rdx 0x72dfd0           7528400                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff639aa7040
0x5ffe80:    0x0000000000000001    0x00007ff639aa10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff639aa3200` goes into `rcx`. This is the address of `Say_Help`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff639aa3200`. `rip` was `0x7ff639aa15d7` and is now `0x7ff639aa15de`. The instruction is 7 bytes long (`48 8d 0d 22 1c 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 754, line 309: `call puts`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff639aa15de <main+11>:    call   0x7ff639aa28f8 <puts>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa15e3     <main+16>
  rbx 0x7ff639aa7040     140695506153536      * r9  0x40               64                     eflags 0x206              [ PF IF ]
* rcx 0x5ffe00           6290944              * r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
* rdx 0x10000            65536                * r11 0x7ffd15f9e5b1     140724972152241        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff639aa3200    0x00007ffd15fe8c98
0x5ffe70:    0x000000000000003d    0x00007ffd15fe8c98
0x5ffe80:    0x0000000000000001    0x00007ff639aa10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It calls a function that we did not write: `puts`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff639aa7170` and is now `0x0`. `rcx` was `0x7ff639aa3200` and is now `0x5ffe00`. `rdx` was `0x72dfd0` and is now `0x10000`. `r8` was `0x7373e0` and is now `0x7ffffffffffffffc`. `r9` was `0x739dd8` and is now `0x40`. `r10` was `0xe4cbcaa65638` and is now `0x7ffd15eb0000`. `r11` was `0x5ffe88` and is now `0x7ffd15f9e5b1`. `rip` was `0x7ff639aa15de` and is now `0x7ff639aa15e3`. The instruction is 5 bytes long (`e8 15 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 4 of 754, line 310: `call Show_Room`

*show the first room*

```text
(gdb) x/i $rip
=> 0x7ff639aa15e3 <main+16>:    call   0x7ff639aa14a4 <Show_Room.Show_Room_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa14a4     <Show_Room.Show_Roo…
  rbx 0x7ff639aa7040     140695506153536        r9  0x40               64                     eflags 0x206              [ PF IF ]
  rcx 0x5ffe00           6290944                r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x10000            65536                  r11 0x7ffd15f9e5b1     140724972152241        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff639aa15e8    0x00007ff639aa3200
0x5ffe68:    0x00007ffd15fe8c98    0x000000000000003d
0x5ffe78:    0x00007ffd15fe8c98    0x0000000000000001
0x5ffe88:    0x00007ff639aa10c9    0x00007ff600000002
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff639aa15e8`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show_Room`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff639aa15e3` and is now `0x7ff639aa14a4`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `e8 15 aa 39 f6 7f 00 00`. As a number that is `0x7ff639aa15e8`.

#### Step 5 of 754, line 171: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff639aa14a4 <Show_Room.Show_Room_Push_Registers>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa14a8     <Show_Room.Show_Roo…
  rbx 0x7ff639aa7040     140695506153536        r9  0x40               64                     eflags 0x206              [ PF IF ]
  rcx 0x5ffe00           6290944                r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x10000            65536                  r11 0x7ffd15f9e5b1     140724972152241        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe30           0x5ffe30               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe9800    0x00000000005ffe00
0x5ffe40:    0x0000000000000042    0x00007ff639aa7040
0x5ffe50:    0x00007ff639aa7048    0x00007ff639aa15e8
0x5ffe60:    0x00007ff639aa3200    0x00007ffd15fe8c98
```

- **What:** `rsp` held 6291032 (in hex `0x5ffe58`). The processor calculates 6291032 − 40 = 6290992 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe30`. `rip` was `0x7ff639aa14a4` and is now `0x7ff639aa14a8`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 6 of 754, line 172: `mov ecx, [Place]`

*load the room of the player*

```text
(gdb) x/i $rip
=> 0x7ff639aa14a8 <Show_Room.Show_Room_Push_Registers+4>:    mov    ecx,DWORD PTR [rip+0x1d16]        # 0x7ff639aa31c4 <Place>
(gdb) x/4xb 0x7ff639aa31c4
0x7ff639aa31c4 <Place>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa14ae     <Show_Room.Show_Roo…
  rbx 0x7ff639aa7040     140695506153536        r9  0x40               64                     eflags 0x206              [ PF IF ]
* rcx 0x0                0                      r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x10000            65536                  r11 0x7ffd15f9e5b1     140724972152241        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe9800    0x00000000005ffe00
0x5ffe40:    0x0000000000000042    0x00007ff639aa7040
0x5ffe50:    0x00007ff639aa7048    0x00007ff639aa15e8
0x5ffe60:    0x00007ff639aa3200    0x00007ffd15fe8c98
(gdb) x/4xb 0x7ff639aa31c4
0x7ff639aa31c4 <Place>:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff639aa31c4`. That is the place that we call `Place`. It copies 4 bytes from the memory at `[Place]` into `ecx`. The number is `0`. Before, `ecx` held `0x5ffe00`. That old number is gone now. The memory at `[Place]` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffe00` and is now `0x0`. `rip` was `0x7ff639aa14a8` and is now `0x7ff639aa14ae`. The instruction is 6 bytes long (`8b 0d 16 1d 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff639aa31c4` (`Place`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 7 of 754, line 173: `call Find_Room`

*get its address*

```text
(gdb) x/i $rip
=> 0x7ff639aa14ae <Show_Room.Show_Room_Push_Registers+10>:    call   0x7ff639aa1450 <Find_Room.Find_Room_Calculate>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1450     <Find_Room.Find_Roo…
  rbx 0x7ff639aa7040     140695506153536        r9  0x40               64                     eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x10000            65536                  r11 0x7ffd15f9e5b1     140724972152241        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe28           0x5ffe28               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe28:    0x00007ff639aa14b3    0x00007ffd15fe9800
0x5ffe38:    0x00000000005ffe00    0x0000000000000042
0x5ffe48:    0x00007ff639aa7040    0x00007ff639aa7048
0x5ffe58:    0x00007ff639aa15e8    0x00007ff639aa3200
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff639aa14b3`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Find_Room`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe30` and is now `0x5ffe28`. `rip` was `0x7ff639aa14ae` and is now `0x7ff639aa1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe28`, holds `b3 14 aa 39 f6 7f 00 00`. As a number that is `0x7ff639aa14b3`.

#### Step 8 of 754, line 117: `mov eax, ecx`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff639aa1450 <Find_Room.Find_Room_Calculate>:    mov    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1452     <Find_Room.Find_Roo…
  rbx 0x7ff639aa7040     140695506153536        r9  0x40               64                     eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x10000            65536                  r11 0x7ffd15f9e5b1     140724972152241        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe28           0x5ffe28               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe28:    0x00007ff639aa14b3    0x00007ffd15fe9800
0x5ffe38:    0x00000000005ffe00    0x0000000000000042
0x5ffe48:    0x00007ff639aa7040    0x00007ff639aa7048
0x5ffe58:    0x00007ff639aa15e8    0x00007ff639aa3200
```

- **What:** It copies 4 bytes from `ecx` into `eax`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. `ecx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff639aa1450` and is now `0x7ff639aa1452`. The instruction is 2 bytes long (`89 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 754, line 118: `imul eax, ROOM_SIZE`

*how far behind the first one?*

```text
(gdb) x/i $rip
=> 0x7ff639aa1452 <Find_Room.Find_Room_Calculate+2>:    imul   eax,eax,0x20
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1455     <Find_Room.Find_Roo…
  rbx 0x7ff639aa7040     140695506153536        r9  0x40               64                     eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x10000            65536                  r11 0x7ffd15f9e5b1     140724972152241        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe28           0x5ffe28               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe28:    0x00007ff639aa14b3    0x00007ffd15fe9800
0x5ffe38:    0x00000000005ffe00    0x0000000000000042
0x5ffe48:    0x00007ff639aa7040    0x00007ff639aa7048
0x5ffe58:    0x00007ff639aa15e8    0x00007ff639aa3200
```

- **What:** It multiplies with a sign: 0 × 32 = 0. The result goes into `eax`.
- **Registers:**  `rip` was `0x7ff639aa1452` and is now `0x7ff639aa1455`. The instruction is 3 bytes long (`6b c0 20`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 754, line 119: `lea rcx, [Rooms]`

*load address of the first one*

```text
(gdb) x/i $rip
=> 0x7ff639aa1455 <Find_Room.Find_Room_Calculate+5>:    lea    rcx,[rip+0x1ca8]        # 0x7ff639aa3104 <Rooms>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa145c     <Find_Room.Find_Roo…
  rbx 0x7ff639aa7040     140695506153536        r9  0x40               64                     eflags 0x206              [ PF IF ]
* rcx 0x7ff639aa3104     140695506137348        r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x10000            65536                  r11 0x7ffd15f9e5b1     140724972152241        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe28           0x5ffe28               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe28:    0x00007ff639aa14b3    0x00007ffd15fe9800
0x5ffe38:    0x00000000005ffe00    0x0000000000000042
0x5ffe48:    0x00007ff639aa7040    0x00007ff639aa7048
0x5ffe58:    0x00007ff639aa15e8    0x00007ff639aa3200
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff639aa3104` goes into `rcx`. This is the address of `Rooms`.
- **Registers:**  `rcx` was `0x0` and is now `0x7ff639aa3104`. `rip` was `0x7ff639aa1455` and is now `0x7ff639aa145c`. The instruction is 7 bytes long (`48 8d 0d a8 1c 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 754, line 120: `add rax, rcx`

*add the distance*

```text
(gdb) x/i $rip
=> 0x7ff639aa145c <Find_Room.Find_Room_Calculate+12>:    add    rax,rcx
(gdb) stepi
(gdb) info registers
* rax 0x7ff639aa3104     140695506137348        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa145f     <Find_Room.Find_Roo…
  rbx 0x7ff639aa7040     140695506153536        r9  0x40               64                   * eflags 0x202              [ IF ]
  rcx 0x7ff639aa3104     140695506137348        r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x10000            65536                  r11 0x7ffd15f9e5b1     140724972152241        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe28           0x5ffe28               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe28:    0x00007ff639aa14b3    0x00007ffd15fe9800
0x5ffe38:    0x00000000005ffe00    0x0000000000000042
0x5ffe48:    0x00007ff639aa7040    0x00007ff639aa7048
0x5ffe58:    0x00007ff639aa15e8    0x00007ff639aa3200
```

- **What:** `rax` held `0`. `rcx` holds `0x7ff639aa3104`. The processor calculates 0 + 0x7ff639aa3104 = 0x7ff639aa3104 and puts the result into `rax`.
- **Registers:**  `rax` was `0x0` and is now `0x7ff639aa3104`. `rip` was `0x7ff639aa145c` and is now `0x7ff639aa145f`. The instruction is 3 bytes long (`48 01 c8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 754, line 121: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff639aa145f <Find_Room.Find_Room_Calculate+15>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x7ff639aa3104     140695506137348        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa14b3     <Show_Room.Show_Roo…
  rbx 0x7ff639aa7040     140695506153536        r9  0x40               64                     eflags 0x202              [ IF ]
  rcx 0x7ff639aa3104     140695506137348        r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x10000            65536                  r11 0x7ffd15f9e5b1     140724972152241        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe30           0x5ffe30               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe9800    0x00000000005ffe00
0x5ffe40:    0x0000000000000042    0x00007ff639aa7040
0x5ffe50:    0x00007ff639aa7048    0x00007ff639aa15e8
0x5ffe60:    0x00007ff639aa3200    0x00007ffd15fe8c98
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff639aa14b3`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe28` and is now `0x5ffe30`. `rip` was `0x7ff639aa145f` and is now `0x7ff639aa14b3`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe28`. There stood `b3 14 aa 39 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 13 of 754, line 174: `lea rcx, [Form_Room]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff639aa14b3 <Show_Room.Show_Room_Push_Registers+15>:    lea    rcx,[rip+0x1d0e]        # 0x7ff639aa31c8 <Form_Room>
(gdb) stepi
(gdb) info registers
  rax 0x7ff639aa3104     140695506137348        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa14ba     <Show_Room.Show_Roo…
  rbx 0x7ff639aa7040     140695506153536        r9  0x40               64                     eflags 0x202              [ IF ]
* rcx 0x7ff639aa31c8     140695506137544        r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x10000            65536                  r11 0x7ffd15f9e5b1     140724972152241        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe9800    0x00000000005ffe00
0x5ffe40:    0x0000000000000042    0x00007ff639aa7040
0x5ffe50:    0x00007ff639aa7048    0x00007ff639aa15e8
0x5ffe60:    0x00007ff639aa3200    0x00007ffd15fe8c98
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff639aa31c8` goes into `rcx`. This is the address of `Form_Room`.
- **Registers:**  `rcx` was `0x7ff639aa3104` and is now `0x7ff639aa31c8`. `rip` was `0x7ff639aa14b3` and is now `0x7ff639aa14ba`. The instruction is 7 bytes long (`48 8d 0d 0e 1d 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 754, line 175: `mov rdx, [rax+NAME]`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x7ff639aa14ba <Show_Room.Show_Room_Push_Registers+22>:    mov    rdx,QWORD PTR [rax]
(gdb) x/8xb 0x7ff639aa3104
0x7ff639aa3104 <Rooms>:    0x00    0x30    0xaa    0x39    0xf6    0x7f    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff639aa3104     140695506137348        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa14bd     <Show_Room.Show_Roo…
  rbx 0x7ff639aa7040     140695506153536        r9  0x40               64                     eflags 0x202              [ IF ]
  rcx 0x7ff639aa31c8     140695506137544        r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
* rdx 0x7ff639aa3000     140695506137088        r11 0x7ffd15f9e5b1     140724972152241        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe9800    0x00000000005ffe00
0x5ffe40:    0x0000000000000042    0x00007ff639aa7040
0x5ffe50:    0x00007ff639aa7048    0x00007ff639aa15e8
0x5ffe60:    0x00007ff639aa3200    0x00007ffd15fe8c98
(gdb) x/8xb 0x7ff639aa3104
0x7ff639aa3104 <Rooms>:    0x00    0x30    0xaa    0x39    0xf6    0x7f    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff639aa3104`. That is the address: `0x7ff639aa3104`. That is the place that we call `Rooms`. It copies 8 bytes from the memory at `[rax+NAME]` into `rdx`. The number is `0x7ff639aa3000`. Before, `rdx` held 65536 (in hex `0x10000`). That old number is gone now. The memory at `[rax+NAME]` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x10000` and is now `0x7ff639aa3000`. `rip` was `0x7ff639aa14ba` and is now `0x7ff639aa14bd`. The instruction is 3 bytes long (`48 8b 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff639aa3104` (`Rooms`): `00 30 aa 39 f6 7f 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x7ff639aa3000`.

#### Step 15 of 754, line 176: `mov r8, [rax+TEXT]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x7ff639aa14bd <Show_Room.Show_Room_Push_Registers+25>:    mov    r8,QWORD PTR [rax+0x8]
(gdb) x/8xb 0x7ff639aa310c
0x7ff639aa310c <Rooms+8>:    0x06    0x30    0xaa    0x39    0xf6    0x7f    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff639aa3104     140695506137348      * r8  0x7ff639aa3006     140695506137094      * rip    0x7ff639aa14c1     <Show_Room.Show_Roo…
  rbx 0x7ff639aa7040     140695506153536        r9  0x40               64                     eflags 0x202              [ IF ]
  rcx 0x7ff639aa31c8     140695506137544        r10 0x7ffd15eb0000     140724971175936        cs     0x33               51
  rdx 0x7ff639aa3000     140695506137088        r11 0x7ffd15f9e5b1     140724972152241        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe9800    0x00000000005ffe00
0x5ffe40:    0x0000000000000042    0x00007ff639aa7040
0x5ffe50:    0x00007ff639aa7048    0x00007ff639aa15e8
0x5ffe60:    0x00007ff639aa3200    0x00007ffd15fe8c98
(gdb) x/8xb 0x7ff639aa310c
0x7ff639aa310c <Rooms+8>:    0x06    0x30    0xaa    0x39    0xf6    0x7f    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff639aa3104`. It calculates `rax+0x8` and gets `0x7ff639aa310c`. That is the place that we call `Rooms+8`. It copies 8 bytes from the memory at `[rax+TEXT]` into `r8`. The number is `0x7ff639aa3006`. Before, `r8` held `0x7ffffffffffffffc`. That old number is gone now. The memory at `[rax+TEXT]` still holds its number, because `mov` only copies.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x7ff639aa3006`. `rip` was `0x7ff639aa14bd` and is now `0x7ff639aa14c1`. The instruction is 4 bytes long (`4c 8b 40 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff639aa310c` (`Rooms+8`): `06 30 aa 39 f6 7f 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x7ff639aa3006`.

#### Step 16 of 754, line 177: `call printf`

*show both*

```text
(gdb) x/i $rip
=> 0x7ff639aa14c1 <Show_Room.Show_Room_Push_Registers+29>:    call   0x7ff639aa2760 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x30               48                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa14c6     <Show_Room.Show_Roo…
  rbx 0x7ff639aa7040     140695506153536      * r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffd80           6290816              * r10 0x7ff639aa3006     140695506137094        cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe9800    0x00007ff639aa3000
0x5ffe40:    0x00007ff639aa3006    0x0000000000000040
0x5ffe50:    0x00007ff639aa7048    0x00007ff639aa15e8
0x5ffe60:    0x00007ff639aa3200    0x00007ffd15fe8c98
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 48 (in hex `0x30`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff639aa3104` and is now `0x30`. `rcx` was `0x7ff639aa31c8` and is now `0x5ffd80`. `rdx` was `0x7ff639aa3000` and is now `0x10000`. `r8` was `0x7ff639aa3006` and is now `0x7ffffffffffffffc`. `r9` was `0x40` and is now `0x2042`. `r10` was `0x7ffd15eb0000` and is now `0x7ff639aa3006`. `r11` was `0x7ffd15f9e5b1` and is now `0x5ffc80`. `rip` was `0x7ff639aa14c1` and is now `0x7ff639aa14c6`. The instruction is 5 bytes long (`e8 9a 12 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 17 of 754, line 178: `mov ecx, [Place]`

*load the room of the player*

```text
(gdb) x/i $rip
=> 0x7ff639aa14c6 <Show_Room.Show_Room_Push_Registers+34>:    mov    ecx,DWORD PTR [rip+0x1cf8]        # 0x7ff639aa31c4 <Place>
(gdb) x/4xb 0x7ff639aa31c4
0x7ff639aa31c4 <Place>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa14cc     <Show_Room.Show_Roo…
  rbx 0x7ff639aa7040     140695506153536        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x0                0                      r10 0x7ff639aa3006     140695506137094        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe9800    0x00007ff639aa3000
0x5ffe40:    0x00007ff639aa3006    0x0000000000000040
0x5ffe50:    0x00007ff639aa7048    0x00007ff639aa15e8
0x5ffe60:    0x00007ff639aa3200    0x00007ffd15fe8c98
(gdb) x/4xb 0x7ff639aa31c4
0x7ff639aa31c4 <Place>:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff639aa31c4`. That is the place that we call `Place`. It copies 4 bytes from the memory at `[Place]` into `ecx`. The number is `0`. Before, `ecx` held `0x5ffd80`. That old number is gone now. The memory at `[Place]` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffd80` and is now `0x0`. `rip` was `0x7ff639aa14c6` and is now `0x7ff639aa14cc`. The instruction is 6 bytes long (`8b 0d f8 1c 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff639aa31c4` (`Place`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 18 of 754, line 179: `lea rdx, [Form_See]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff639aa14cc <Show_Room.Show_Room_Push_Registers+40>:    lea    rdx,[rip+0x1d03]        # 0x7ff639aa31d6 <Form_See>
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa14d3     <Show_Room.Show_Roo…
  rbx 0x7ff639aa7040     140695506153536        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x7ff639aa3006     140695506137094        cs     0x33               51
* rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe9800    0x00007ff639aa3000
0x5ffe40:    0x00007ff639aa3006    0x0000000000000040
0x5ffe50:    0x00007ff639aa7048    0x00007ff639aa15e8
0x5ffe60:    0x00007ff639aa3200    0x00007ffd15fe8c98
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff639aa31d6` goes into `rdx`. This is the address of `Form_See`.
- **Registers:**  `rdx` was `0x10000` and is now `0x7ff639aa31d6`. `rip` was `0x7ff639aa14cc` and is now `0x7ff639aa14d3`. The instruction is 7 bytes long (`48 8d 15 03 1d 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 754, line 180: `call Show_Things`

*show what lies here*

```text
(gdb) x/i $rip
=> 0x7ff639aa14d3 <Show_Room.Show_Room_Push_Registers+47>:    call   0x7ff639aa1460 <Show_Things.Show_Things_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1460     <Show_Things.Show_T…
  rbx 0x7ff639aa7040     140695506153536        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x7ff639aa3006     140695506137094        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe28           0x5ffe28               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe28:    0x00007ff639aa14d8    0x00007ffd15fe9800
0x5ffe38:    0x00007ff639aa3000    0x00007ff639aa3006
0x5ffe48:    0x0000000000000040    0x00007ff639aa7048
0x5ffe58:    0x00007ff639aa15e8    0x00007ff639aa3200
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff639aa14d8`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show_Things`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe30` and is now `0x5ffe28`. `rip` was `0x7ff639aa14d3` and is now `0x7ff639aa1460`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe28`, holds `d8 14 aa 39 f6 7f 00 00`. As a number that is `0x7ff639aa14d8`.

#### Step 20 of 754, line 134: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff639aa1460 <Show_Things.Show_Things_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1461     <Show_Things.Show_T…
  rbx 0x7ff639aa7040     140695506153536        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x7ff639aa3006     140695506137094        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ff639aa7040    0x00007ff639aa14d8
0x5ffe30:    0x00007ffd15fe9800    0x00007ff639aa3000
0x5ffe40:    0x00007ff639aa3006    0x0000000000000040
0x5ffe50:    0x00007ff639aa7048    0x00007ff639aa15e8
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe28` becomes `0x5ffe20`. Then the number `0x7ff639aa7040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe28` and is now `0x5ffe20`. `rip` was `0x7ff639aa1460` and is now `0x7ff639aa1461`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe20`, holds `40 70 aa 39 f6 7f 00 00`. As a number that is `0x7ff639aa7040`.

#### Step 21 of 754, line 135: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff639aa1461 <Show_Things.Show_Things_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1463     <Show_Things.Show_T…
  rbx 0x7ff639aa7040     140695506153536        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x7ff639aa3006     140695506137094        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe18           0x5ffe18               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x0000000000000001    0x00007ff639aa7040
0x5ffe28:    0x00007ff639aa14d8    0x00007ffd15fe9800
0x5ffe38:    0x00007ff639aa3000    0x00007ff639aa3006
0x5ffe48:    0x0000000000000040    0x00007ff639aa7048
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe20` becomes `0x5ffe18`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe18`. `rip` was `0x7ff639aa1461` and is now `0x7ff639aa1463`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe18`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 22 of 754, line 136: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff639aa1463 <Show_Things.Show_Things_Push_Registers+3>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1465     <Show_Things.Show_T…
  rbx 0x7ff639aa7040     140695506153536        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x7ff639aa3006     140695506137094        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe10           0x5ffe10               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000072dfd0    0x0000000000000001
0x5ffe20:    0x00007ff639aa7040    0x00007ff639aa14d8
0x5ffe30:    0x00007ffd15fe9800    0x00007ff639aa3000
0x5ffe40:    0x00007ff639aa3006    0x0000000000000040
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe18` becomes `0x5ffe10`. Then the number 7528400 (in hex `0x72dfd0`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe18` and is now `0x5ffe10`. `rip` was `0x7ff639aa1463` and is now `0x7ff639aa1465`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe10`, holds `d0 df 72 00 00 00 00 00`. As a number that is 7528400 (in hex `0x72dfd0`).

#### Step 23 of 754, line 137: `push r14`

*push r14 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff639aa1465 <Show_Things.Show_Things_Push_Registers+5>:    push   r14
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1467     <Show_Things.Show_T…
  rbx 0x7ff639aa7040     140695506153536        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x7ff639aa3006     140695506137094        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe08           0x5ffe08               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe08:    0x0000000000000000    0x000000000072dfd0
0x5ffe18:    0x0000000000000001    0x00007ff639aa7040
0x5ffe28:    0x00007ff639aa14d8    0x00007ffd15fe9800
0x5ffe38:    0x00007ff639aa3000    0x00007ff639aa3006
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe10` becomes `0x5ffe08`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe10` and is now `0x5ffe08`. `rip` was `0x7ff639aa1465` and is now `0x7ff639aa1467`. The instruction is 2 bytes long (`41 56`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe08`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 24 of 754, line 138: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff639aa1467 <Show_Things.Show_Things_Push_Registers+7>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa146b     <Show_Things.Show_T…
  rbx 0x7ff639aa7040     140695506153536        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x7ff639aa3006     140695506137094        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffde0           0x5ffde0               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe00    0x00000000005ffe60
0x5ffdf0:    0x00000000005ffe38    0x0000000000000000
0x5ffe00:    0x0000000000000000    0x0000000000000000
0x5ffe10:    0x000000000072dfd0    0x0000000000000001
```

- **What:** `rsp` held 6290952 (in hex `0x5ffe08`). The processor calculates 6290952 − 40 = 6290912 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe08` and is now `0x5ffde0`. `rip` was `0x7ff639aa1467` and is now `0x7ff639aa146b`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 25 of 754, line 139: `mov r12d, ecx`

*keep the place*

```text
(gdb) x/i $rip
=> 0x7ff639aa146b <Show_Things.Show_Things_Push_Registers+11>:    mov    r12d,ecx
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa146e     <Show_Things.Show_T…
  rbx 0x7ff639aa7040     140695506153536        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x7ff639aa3006     140695506137094        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                    * r12 0x0                0                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe00    0x00000000005ffe60
0x5ffdf0:    0x00000000005ffe38    0x0000000000000000
0x5ffe00:    0x0000000000000000    0x0000000000000000
0x5ffe10:    0x000000000072dfd0    0x0000000000000001
```

- **What:** It copies 4 bytes from `ecx` into `r12d`. The number is `0`. Before, `r12d` held `1`. That old number is gone now. `ecx` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x1` and is now `0x0`. `rip` was `0x7ff639aa146b` and is now `0x7ff639aa146e`. The instruction is 3 bytes long (`41 89 cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 754, line 140: `mov r13, rdx`

*keep the line*

```text
(gdb) x/i $rip
=> 0x7ff639aa146e <Show_Things.Show_Things_Push_Registers+14>:    mov    r13,rdx
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1471     <Show_Things.Show_T…
  rbx 0x7ff639aa7040     140695506153536        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x7ff639aa3006     140695506137094        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x42               66                   * r13 0x7ff639aa31d6     140695506137558        es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe00    0x00000000005ffe60
0x5ffdf0:    0x00000000005ffe38    0x0000000000000000
0x5ffe00:    0x0000000000000000    0x0000000000000000
0x5ffe10:    0x000000000072dfd0    0x0000000000000001
```

- **What:** It copies 8 bytes from `rdx` into `r13`. The number is `0x7ff639aa31d6`. Before, `r13` held `0x72dfd0`. That old number is gone now. `rdx` still holds its number, because `mov` only copies.
- **Registers:**  `r13` was `0x72dfd0` and is now `0x7ff639aa31d6`. `rip` was `0x7ff639aa146e` and is now `0x7ff639aa1471`. The instruction is 3 bytes long (`49 89 d5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 754, line 141: `lea rbx, [Items]`

*load address of the first thing*

```text
(gdb) x/i $rip
=> 0x7ff639aa1471 <Show_Things.Show_Things_Push_Registers+17>:    lea    rbx,[rip+0x1d2c]        # 0x7ff639aa31a4 <Items>
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1478     <Show_Things.Show_T…
* rbx 0x7ff639aa31a4     140695506137508        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x7ff639aa3006     140695506137094        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x42               66                     r13 0x7ff639aa31d6     140695506137558        es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe00    0x00000000005ffe60
0x5ffdf0:    0x00000000005ffe38    0x0000000000000000
0x5ffe00:    0x0000000000000000    0x0000000000000000
0x5ffe10:    0x000000000072dfd0    0x0000000000000001
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff639aa31a4` goes into `rbx`. This is the address of `Items`.
- **Registers:**  `rbx` was `0x7ff639aa7040` and is now `0x7ff639aa31a4`. `rip` was `0x7ff639aa1471` and is now `0x7ff639aa1478`. The instruction is 7 bytes long (`48 8d 1d 2c 1d 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 754, line 142: `mov r14d, ITEMS`

*load the number of things*

```text
(gdb) x/i $rip
=> 0x7ff639aa1478 <Show_Things.Show_Things_Push_Registers+24>:    mov    r14d,0x2
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa147e     <Show_Things.Show_T…
  rbx 0x7ff639aa31a4     140695506137508        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x7ff639aa3006     140695506137094        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x42               66                     r13 0x7ff639aa31d6     140695506137558        es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s… * r14 0x2                2                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe00    0x00000000005ffe60
0x5ffdf0:    0x00000000005ffe38    0x0000000000000000
0x5ffe00:    0x0000000000000000    0x0000000000000000
0x5ffe10:    0x000000000072dfd0    0x0000000000000001
```

- **What:** It puts the number `2` into `r14d`. That fills 4 bytes. Before, `r14d` held `0`. That old number is gone now. `r14d` is the lower half of `r14`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r14` was `0x0` and is now `0x2`. `rip` was `0x7ff639aa1478` and is now `0x7ff639aa147e`. The instruction is 6 bytes long (`41 be 02 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 754, line 144: `cmp [rbx+WHERE], r12d`

*is the thing here?*

```text
(gdb) x/i $rip
=> 0x7ff639aa147e <Show_Things.Show_Things_Next>:    cmp    DWORD PTR [rbx+0x8],r12d
(gdb) x/4xb 0x7ff639aa31ac
0x7ff639aa31ac <Items+8>:    0x02    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1482     <Show_Things.Show_T…
  rbx 0x7ff639aa31a4     140695506137508        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x7ff639aa3006     140695506137094        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x42               66                     r13 0x7ff639aa31d6     140695506137558        es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe00    0x00000000005ffe60
0x5ffdf0:    0x00000000005ffe38    0x0000000000000000
0x5ffe00:    0x0000000000000000    0x0000000000000000
0x5ffe10:    0x000000000072dfd0    0x0000000000000001
(gdb) x/4xb 0x7ff639aa31ac
0x7ff639aa31ac <Items+8>:    0x02    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff639aa31a4`. It calculates `rbx+0x8` and gets `0x7ff639aa31ac`. That is the place that we call `Items+8`. `cmp` compares the memory at `[rbx+WHERE]`, which holds `2`, with `r12d`, which holds `0`. Secretly it subtracts: 2 − 0 = 2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff639aa147e` and is now `0x7ff639aa1482`. The instruction is 4 bytes long (`44 39 63 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff639aa31ac` (`Items+8`): `02 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `2`.

#### Step 30 of 754, line 145: `jne .Show_Things_Skip`

*no, go on*

```text
(gdb) x/i $rip
=> 0x7ff639aa1482 <Show_Things.Show_Things_Next+4>:    jne    0x7ff639aa148f <Show_Things.Show_Things_Skip>
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa148f     <Show_Things.Show_T…
  rbx 0x7ff639aa31a4     140695506137508        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x7ff639aa3006     140695506137094        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x42               66                     r13 0x7ff639aa31d6     140695506137558        es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe00    0x00000000005ffe60
0x5ffdf0:    0x00000000005ffe38    0x0000000000000000
0x5ffe00:    0x0000000000000000    0x0000000000000000
0x5ffe10:    0x000000000072dfd0    0x0000000000000001
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_Things_Skip`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff639aa1482` and is now `0x7ff639aa148f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 754, line 150: `add rbx, ITEM_SIZE`

*go to the next thing*

```text
(gdb) x/i $rip
=> 0x7ff639aa148f <Show_Things.Show_Things_Skip>:    add    rbx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1493     <Show_Things.Show_T…
* rbx 0x7ff639aa31b4     140695506137524        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0x7ff639aa3006     140695506137094        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x42               66                     r13 0x7ff639aa31d6     140695506137558        es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe00    0x00000000005ffe60
0x5ffdf0:    0x00000000005ffe38    0x0000000000000000
0x5ffe00:    0x0000000000000000    0x0000000000000000
0x5ffe10:    0x000000000072dfd0    0x0000000000000001
```

- **What:** `rbx` held `0x7ff639aa31a4`. The processor calculates 0x7ff639aa31a4 + 16 = 0x7ff639aa31b4 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff639aa31a4` and is now `0x7ff639aa31b4`. `rip` was `0x7ff639aa148f` and is now `0x7ff639aa1493`. The instruction is 4 bytes long (`48 83 c3 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 754, line 151: `dec r14d`

*one thing less*

```text
(gdb) x/i $rip
=> 0x7ff639aa1493 <Show_Things.Show_Things_Skip+4>:    dec    r14d
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1496     <Show_Things.Show_T…
  rbx 0x7ff639aa31b4     140695506137524        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x7ff639aa3006     140695506137094        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x42               66                     r13 0x7ff639aa31d6     140695506137558        es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s… * r14 0x1                1                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe00    0x00000000005ffe60
0x5ffdf0:    0x00000000005ffe38    0x0000000000000000
0x5ffe00:    0x0000000000000000    0x0000000000000000
0x5ffe10:    0x000000000072dfd0    0x0000000000000001
```

- **What:** `r14d` held `2`. `dec` subtracts 1, and now it holds `1`.
- **Registers:**  `r14` was `0x2` and is now `0x1`. `rip` was `0x7ff639aa1493` and is now `0x7ff639aa1496`. The instruction is 3 bytes long (`41 ff ce`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 754, line 152: `jnz .Show_Things_Next`

*repeat for all things*

```text
(gdb) x/i $rip
=> 0x7ff639aa1496 <Show_Things.Show_Things_Skip+7>:    jne    0x7ff639aa147e <Show_Things.Show_Things_Next>
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa147e     <Show_Things.Show_T…
  rbx 0x7ff639aa31b4     140695506137524        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x7ff639aa3006     140695506137094        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x42               66                     r13 0x7ff639aa31d6     140695506137558        es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe00    0x00000000005ffe60
0x5ffdf0:    0x00000000005ffe38    0x0000000000000000
0x5ffe00:    0x0000000000000000    0x0000000000000000
0x5ffe10:    0x000000000072dfd0    0x0000000000000001
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_Things_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff639aa1496` and is now `0x7ff639aa147e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 754, line 144: `cmp [rbx+WHERE], r12d`

*is the thing here?*

```text
(gdb) x/i $rip
=> 0x7ff639aa147e <Show_Things.Show_Things_Next>:    cmp    DWORD PTR [rbx+0x8],r12d
(gdb) x/4xb 0x7ff639aa31bc
0x7ff639aa31bc <Items+24>:    0x03    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1482     <Show_Things.Show_T…
  rbx 0x7ff639aa31b4     140695506137524        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0x7ff639aa3006     140695506137094        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x42               66                     r13 0x7ff639aa31d6     140695506137558        es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe00    0x00000000005ffe60
0x5ffdf0:    0x00000000005ffe38    0x0000000000000000
0x5ffe00:    0x0000000000000000    0x0000000000000000
0x5ffe10:    0x000000000072dfd0    0x0000000000000001
(gdb) x/4xb 0x7ff639aa31bc
0x7ff639aa31bc <Items+24>:    0x03    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff639aa31b4`. It calculates `rbx+0x8` and gets `0x7ff639aa31bc`. That is the place that we call `Items+24`. `cmp` compares the memory at `[rbx+WHERE]`, which holds `3`, with `r12d`, which holds `0`. Secretly it subtracts: 3 − 0 = 3. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff639aa147e` and is now `0x7ff639aa1482`. The instruction is 4 bytes long (`44 39 63 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff639aa31bc` (`Items+24`): `03 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `3`.

#### Step 35 of 754, line 145: `jne .Show_Things_Skip`

*no, go on*

```text
(gdb) x/i $rip
=> 0x7ff639aa1482 <Show_Things.Show_Things_Next+4>:    jne    0x7ff639aa148f <Show_Things.Show_Things_Skip>
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa148f     <Show_Things.Show_T…
  rbx 0x7ff639aa31b4     140695506137524        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0x7ff639aa3006     140695506137094        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x42               66                     r13 0x7ff639aa31d6     140695506137558        es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe00    0x00000000005ffe60
0x5ffdf0:    0x00000000005ffe38    0x0000000000000000
0x5ffe00:    0x0000000000000000    0x0000000000000000
0x5ffe10:    0x000000000072dfd0    0x0000000000000001
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_Things_Skip`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff639aa1482` and is now `0x7ff639aa148f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 754, line 150: `add rbx, ITEM_SIZE`

*go to the next thing*

```text
(gdb) x/i $rip
=> 0x7ff639aa148f <Show_Things.Show_Things_Skip>:    add    rbx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1493     <Show_Things.Show_T…
* rbx 0x7ff639aa31c4     140695506137540        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x7ff639aa3006     140695506137094        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x42               66                     r13 0x7ff639aa31d6     140695506137558        es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x1                1                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe00    0x00000000005ffe60
0x5ffdf0:    0x00000000005ffe38    0x0000000000000000
0x5ffe00:    0x0000000000000000    0x0000000000000000
0x5ffe10:    0x000000000072dfd0    0x0000000000000001
```

- **What:** `rbx` held `0x7ff639aa31b4`. The processor calculates 0x7ff639aa31b4 + 16 = 0x7ff639aa31c4 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff639aa31b4` and is now `0x7ff639aa31c4`. `rip` was `0x7ff639aa148f` and is now `0x7ff639aa1493`. The instruction is 4 bytes long (`48 83 c3 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 754, line 151: `dec r14d`

*one thing less*

```text
(gdb) x/i $rip
=> 0x7ff639aa1493 <Show_Things.Show_Things_Skip+4>:    dec    r14d
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1496     <Show_Things.Show_T…
  rbx 0x7ff639aa31c4     140695506137540        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x7ff639aa3006     140695506137094        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x42               66                     r13 0x7ff639aa31d6     140695506137558        es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s… * r14 0x0                0                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe00    0x00000000005ffe60
0x5ffdf0:    0x00000000005ffe38    0x0000000000000000
0x5ffe00:    0x0000000000000000    0x0000000000000000
0x5ffe10:    0x000000000072dfd0    0x0000000000000001
```

- **What:** `r14d` held `1`. `dec` subtracts 1, and now it holds `0`.
- **Registers:**  `r14` was `0x1` and is now `0x0`. `rip` was `0x7ff639aa1493` and is now `0x7ff639aa1496`. The instruction is 3 bytes long (`41 ff ce`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 754, line 152: `jnz .Show_Things_Next`

*repeat for all things*

```text
(gdb) x/i $rip
=> 0x7ff639aa1496 <Show_Things.Show_Things_Skip+7>:    jne    0x7ff639aa147e <Show_Things.Show_Things_Next>
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1498     <Show_Things.Show_T…
  rbx 0x7ff639aa31c4     140695506137540        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x7ff639aa3006     140695506137094        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x42               66                     r13 0x7ff639aa31d6     140695506137558        es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffde0           0x5ffde0               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffde0:    0x00000000005ffe00    0x00000000005ffe60
0x5ffdf0:    0x00000000005ffe38    0x0000000000000000
0x5ffe00:    0x0000000000000000    0x0000000000000000
0x5ffe10:    0x000000000072dfd0    0x0000000000000001
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff639aa1496` and is now `0x7ff639aa1498`. The instruction is 2 bytes long (`75 e6`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 754, line 154: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff639aa1498 <Show_Things.Show_Things_Pop_Registers>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa149c     <Show_Things.Show_T…
  rbx 0x7ff639aa31c4     140695506137540        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x7ff639aa3006     140695506137094        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x42               66                     r13 0x7ff639aa31d6     140695506137558        es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe08           0x5ffe08               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe08:    0x0000000000000000    0x000000000072dfd0
0x5ffe18:    0x0000000000000001    0x00007ff639aa7040
0x5ffe28:    0x00007ff639aa14d8    0x00007ffd15fe9800
0x5ffe38:    0x00007ff639aa3000    0x00007ff639aa3006
```

- **What:** `rsp` held 6290912 (in hex `0x5ffde0`). The processor calculates 6290912 + 40 = 6290952 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffde0` and is now `0x5ffe08`. `rip` was `0x7ff639aa1498` and is now `0x7ff639aa149c`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 40 of 754, line 155: `pop r14`

*pop r14 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff639aa149c <Show_Things.Show_Things_Pop_Registers+4>:    pop    r14
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa149e     <Show_Things.Show_T…
  rbx 0x7ff639aa31c4     140695506137540        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x7ff639aa3006     140695506137094        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x42               66                     r13 0x7ff639aa31d6     140695506137558        es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe10           0x5ffe10               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x000000000072dfd0    0x0000000000000001
0x5ffe20:    0x00007ff639aa7040    0x00007ff639aa14d8
0x5ffe30:    0x00007ffd15fe9800    0x00007ff639aa3000
0x5ffe40:    0x00007ff639aa3006    0x0000000000000040
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r14`: `0`. Then `rsp` becomes 8 larger: `0x5ffe08` becomes `0x5ffe10`.
- **Registers:**  `rsp` was `0x5ffe08` and is now `0x5ffe10`. `rip` was `0x7ff639aa149c` and is now `0x7ff639aa149e`. The instruction is 2 bytes long (`41 5e`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe08`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 41 of 754, line 156: `pop r13`

*pop r13 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff639aa149e <Show_Things.Show_Things_Pop_Registers+6>:    pop    r13
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa14a0     <Show_Things.Show_T…
  rbx 0x7ff639aa31c4     140695506137540        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x7ff639aa3006     140695506137094        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x42               66                   * r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe18           0x5ffe18               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe18:    0x0000000000000001    0x00007ff639aa7040
0x5ffe28:    0x00007ff639aa14d8    0x00007ffd15fe9800
0x5ffe38:    0x00007ff639aa3000    0x00007ff639aa3006
0x5ffe48:    0x0000000000000040    0x00007ff639aa7048
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r13`: 7528400 (in hex `0x72dfd0`). Then `rsp` becomes 8 larger: `0x5ffe10` becomes `0x5ffe18`.
- **Registers:**  `rsp` was `0x5ffe10` and is now `0x5ffe18`. `r13` was `0x7ff639aa31d6` and is now `0x72dfd0`. `rip` was `0x7ff639aa149e` and is now `0x7ff639aa14a0`. The instruction is 2 bytes long (`41 5d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe10`. There stood `d0 df 72 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 42 of 754, line 157: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff639aa14a0 <Show_Things.Show_Things_Pop_Registers+8>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa14a2     <Show_Things.Show_T…
  rbx 0x7ff639aa31c4     140695506137540        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x7ff639aa3006     140695506137094        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00007ff639aa7040    0x00007ff639aa14d8
0x5ffe30:    0x00007ffd15fe9800    0x00007ff639aa3000
0x5ffe40:    0x00007ff639aa3006    0x0000000000000040
0x5ffe50:    0x00007ff639aa7048    0x00007ff639aa15e8
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe18` becomes `0x5ffe20`.
- **Registers:**  `rsp` was `0x5ffe18` and is now `0x5ffe20`. `r12` was `0x0` and is now `0x1`. `rip` was `0x7ff639aa14a0` and is now `0x7ff639aa14a2`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe18`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 43 of 754, line 158: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff639aa14a2 <Show_Things.Show_Things_Pop_Registers+10>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa14a3     <Show_Things.Show_T…
* rbx 0x7ff639aa7040     140695506153536        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x7ff639aa3006     140695506137094        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe28           0x5ffe28               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe28:    0x00007ff639aa14d8    0x00007ffd15fe9800
0x5ffe38:    0x00007ff639aa3000    0x00007ff639aa3006
0x5ffe48:    0x0000000000000040    0x00007ff639aa7048
0x5ffe58:    0x00007ff639aa15e8    0x00007ff639aa3200
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff639aa7040`. Then `rsp` becomes 8 larger: `0x5ffe20` becomes `0x5ffe28`.
- **Registers:**  `rbx` was `0x7ff639aa31c4` and is now `0x7ff639aa7040`. `rsp` was `0x5ffe20` and is now `0x5ffe28`. `rip` was `0x7ff639aa14a2` and is now `0x7ff639aa14a3`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe20`. There stood `40 70 aa 39 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 44 of 754, line 159: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff639aa14a3 <Show_Things.Show_Things_Pop_Registers+11>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa14d8     <Show_Room.Show_Roo…
  rbx 0x7ff639aa7040     140695506153536        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x7ff639aa3006     140695506137094        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe30           0x5ffe30               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ffd15fe9800    0x00007ff639aa3000
0x5ffe40:    0x00007ff639aa3006    0x0000000000000040
0x5ffe50:    0x00007ff639aa7048    0x00007ff639aa15e8
0x5ffe60:    0x00007ff639aa3200    0x00007ffd15fe8c98
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff639aa14d8`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe28` and is now `0x5ffe30`. `rip` was `0x7ff639aa14a3` and is now `0x7ff639aa14d8`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe28`. There stood `d8 14 aa 39 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 45 of 754, line 182: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff639aa14d8 <Show_Room.Show_Room_Pop_Registers>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa14dc     <Show_Room.Show_Roo…
  rbx 0x7ff639aa7040     140695506153536        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x7ff639aa3006     140695506137094        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff639aa15e8    0x00007ff639aa3200
0x5ffe68:    0x00007ffd15fe8c98    0x000000000000003d
0x5ffe78:    0x00007ffd15fe8c98    0x0000000000000001
0x5ffe88:    0x00007ff639aa10c9    0x00007ff600000002
```

- **What:** `rsp` held 6290992 (in hex `0x5ffe30`). The processor calculates 6290992 + 40 = 6291032 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe30` and is now `0x5ffe58`. `rip` was `0x7ff639aa14d8` and is now `0x7ff639aa14dc`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 46 of 754, line 183: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff639aa14dc <Show_Room.Show_Room_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa15e8     <main.main_Next>
  rbx 0x7ff639aa7040     140695506153536        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x0                0                      r10 0x7ff639aa3006     140695506137094        cs     0x33               51
  rdx 0x7ff639aa31d6     140695506137558        r11 0x5ffc80           6290560                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ff639aa3200    0x00007ffd15fe8c98
0x5ffe70:    0x000000000000003d    0x00007ffd15fe8c98
0x5ffe80:    0x0000000000000001    0x00007ff639aa10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff639aa15e8`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff639aa14dc` and is now `0x7ff639aa15e8`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `e8 15 aa 39 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 47 of 754, line 312: `call getchar`

*read one letter*

```text
(gdb) x/i $rip
=> 0x7ff639aa15e8 <main.main_Next>:    call   0x7ff639aa28f0 <getchar>
(gdb) nexti
(gdb) info registers
* rax 0x6e               110                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa15ed     <main.main_Next+5>
  rbx 0x7ff639aa7040     140695506153536      * r9  0x72f000           7532544                eflags 0x202              [ IF ]
  rcx 0x0                0                    * r10 0x0                0                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe70:    0x00007ff639aa7040    0x00007ffd15fe8c98
0x5ffe80:    0x0000000000000001    0x00007ff639aa10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It calls a function that we did not write: `getchar`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 110 (in hex `0x6e`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x30` and is now `0x6e`. `rdx` was `0x7ff639aa31d6` and is now `0x10000`. `r9` was `0x2042` and is now `0x72f000`. `r10` was `0x7ff639aa3006` and is now `0x0`. `r11` was `0x5ffc80` and is now `0x246`. `rip` was `0x7ff639aa15e8` and is now `0x7ff639aa15ed`. The instruction is 5 bytes long (`e8 03 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 48 of 754, line 313: `cmp eax, 'q'`

*quit?*

```text
(gdb) x/i $rip
=> 0x7ff639aa15ed <main.main_Next+5>:    cmp    eax,0x71
(gdb) stepi
(gdb) info registers
  rax 0x6e               110                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa15f0     <main.main_Next+8>
  rbx 0x7ff639aa7040     140695506153536        r9  0x72f000           7532544              * eflags 0x283              [ CF SF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe70:    0x00007ff639aa7040    0x00007ffd15fe8c98
0x5ffe80:    0x0000000000000001    0x00007ff639aa10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `cmp` compares `eax`, which holds 110 (in hex `0x6e`), with the number 113 (in hex `0x71`). Secretly it subtracts: 110 − 113 = -3. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff639aa15ed` and is now `0x7ff639aa15f0`. The instruction is 3 bytes long (`83 f8 71`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 754, line 314: `je .main_Pop_Registers`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff639aa15f0 <main.main_Next+8>:    je     0x7ff639aa1613 <main.main_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x6e               110                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa15f2     <main.main_Next+10>
  rbx 0x7ff639aa7040     140695506153536        r9  0x72f000           7532544                eflags 0x283              [ CF SF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe70:    0x00007ff639aa7040    0x00007ffd15fe8c98
0x5ffe80:    0x0000000000000001    0x00007ff639aa10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff639aa15f0` and is now `0x7ff639aa15f2`. The instruction is 2 bytes long (`74 21`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 754, line 315: `cmp eax, -1`

*is there no more input?*

```text
(gdb) x/i $rip
=> 0x7ff639aa15f2 <main.main_Next+10>:    cmp    eax,0xffffffff
(gdb) stepi
(gdb) info registers
  rax 0x6e               110                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa15f5     <main.main_Next+13>
  rbx 0x7ff639aa7040     140695506153536        r9  0x72f000           7532544              * eflags 0x217              [ CF PF AF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe70:    0x00007ff639aa7040    0x00007ffd15fe8c98
0x5ffe80:    0x0000000000000001    0x00007ff639aa10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `cmp` compares `eax`, which holds 110 (in hex `0x6e`), with the number `0xffffffff`. Secretly it subtracts: 110 − -1 = 111. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff639aa15f2` and is now `0x7ff639aa15f5`. The instruction is 3 bytes long (`83 f8 ff`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=1` **`PF=1`** **`AF=1`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 754, line 316: `je .main_Pop_Registers`

*branch if there is none*

```text
(gdb) x/i $rip
=> 0x7ff639aa15f5 <main.main_Next+13>:    je     0x7ff639aa1613 <main.main_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x6e               110                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa15f7     <main.main_Next+15>
  rbx 0x7ff639aa7040     140695506153536        r9  0x72f000           7532544                eflags 0x217              [ CF PF AF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe70:    0x00007ff639aa7040    0x00007ffd15fe8c98
0x5ffe80:    0x0000000000000001    0x00007ff639aa10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff639aa15f5` and is now `0x7ff639aa15f7`. The instruction is 2 bytes long (`74 1c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 754, line 317: `mov ecx, eax`

*load the letter*

```text
(gdb) x/i $rip
=> 0x7ff639aa15f7 <main.main_Next+15>:    mov    ecx,eax
(gdb) stepi
(gdb) info registers
  rax 0x6e               110                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa15f9     <main.main_Next+17>
  rbx 0x7ff639aa7040     140695506153536        r9  0x72f000           7532544                eflags 0x217              [ CF PF AF IF ]
* rcx 0x6e               110                    r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
0x5ffe70:    0x00007ff639aa7040    0x00007ffd15fe8c98
0x5ffe80:    0x0000000000000001    0x00007ff639aa10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It copies 4 bytes from `eax` into `ecx`. The number is 110 (in hex `0x6e`). Before, `ecx` held `0`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x6e`. `rip` was `0x7ff639aa15f7` and is now `0x7ff639aa15f9`. The instruction is 2 bytes long (`89 c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 754, line 318: `call Obey`

*do it*

```text
(gdb) x/i $rip
=> 0x7ff639aa15f9 <main.main_Next+17>:    call   0x7ff639aa1575 <Obey.Obey_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x6e               110                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1575     <Obey.Obey_Push_Reg…
  rbx 0x7ff639aa7040     140695506153536        r9  0x72f000           7532544                eflags 0x217              [ CF PF AF IF ]
  rcx 0x6e               110                    r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff639aa15fe    0x00007ffd15fe8c40
0x5ffe68:    0x00007ffd15fe8c40    0x00007ff639aa7040
0x5ffe78:    0x00007ffd15fe8c98    0x0000000000000001
0x5ffe88:    0x00007ff639aa10c9    0x00007ff600000002
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff639aa15fe`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Obey`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff639aa15f9` and is now `0x7ff639aa1575`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `fe 15 aa 39 f6 7f 00 00`. As a number that is `0x7ff639aa15fe`.

#### Step 54 of 754, line 264: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff639aa1575 <Obey.Obey_Push_Registers>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x6e               110                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1579     <Obey.Obey_Push_Reg…
  rbx 0x7ff639aa7040     140695506153536        r9  0x72f000           7532544              * eflags 0x206              [ PF IF ]
  rcx 0x6e               110                    r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe30           0x5ffe30               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00000000005ffe10    0x00007ff639aa3000
0x5ffe40:    0x0000000000000000    0x0000000000000042
0x5ffe50:    0x0000000000000001    0x00007ff639aa15fe
0x5ffe60:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
```

- **What:** `rsp` held 6291032 (in hex `0x5ffe58`). The processor calculates 6291032 − 40 = 6290992 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe30`. `rip` was `0x7ff639aa1575` and is now `0x7ff639aa1579`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 55 of 754, line 265: `mov eax, ecx`

*load the letter*

```text
(gdb) x/i $rip
=> 0x7ff639aa1579 <Obey.Obey_Push_Registers+4>:    mov    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x6e               110                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa157b     <Obey.Obey_Push_Reg…
  rbx 0x7ff639aa7040     140695506153536        r9  0x72f000           7532544                eflags 0x206              [ PF IF ]
  rcx 0x6e               110                    r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00000000005ffe10    0x00007ff639aa3000
0x5ffe40:    0x0000000000000000    0x0000000000000042
0x5ffe50:    0x0000000000000001    0x00007ff639aa15fe
0x5ffe60:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
```

- **What:** It copies 4 bytes from `ecx` into `eax`. The number is 110 (in hex `0x6e`). The same number was already there, so nothing looks different, but the copy did happen. `ecx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff639aa1579` and is now `0x7ff639aa157b`. The instruction is 2 bytes long (`89 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 754, line 266: `cmp eax, 't'`

*take?*

```text
(gdb) x/i $rip
=> 0x7ff639aa157b <Obey.Obey_Push_Registers+6>:    cmp    eax,0x74
(gdb) stepi
(gdb) info registers
  rax 0x6e               110                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa157e     <Obey.Obey_Push_Reg…
  rbx 0x7ff639aa7040     140695506153536        r9  0x72f000           7532544              * eflags 0x287              [ CF PF SF IF ]
  rcx 0x6e               110                    r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00000000005ffe10    0x00007ff639aa3000
0x5ffe40:    0x0000000000000000    0x0000000000000042
0x5ffe50:    0x0000000000000001    0x00007ff639aa15fe
0x5ffe60:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
```

- **What:** `cmp` compares `eax`, which holds 110 (in hex `0x6e`), with the number 116 (in hex `0x74`). Secretly it subtracts: 110 − 116 = -6. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff639aa157b` and is now `0x7ff639aa157e`. The instruction is 3 bytes long (`83 f8 74`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 754, line 267: `je .Obey_Take`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff639aa157e <Obey.Obey_Push_Registers+9>:    je     0x7ff639aa15af <Obey.Obey_Take>
(gdb) stepi
(gdb) info registers
  rax 0x6e               110                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1580     <Obey.Obey_Push_Reg…
  rbx 0x7ff639aa7040     140695506153536        r9  0x72f000           7532544                eflags 0x287              [ CF PF SF IF ]
  rcx 0x6e               110                    r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00000000005ffe10    0x00007ff639aa3000
0x5ffe40:    0x0000000000000000    0x0000000000000042
0x5ffe50:    0x0000000000000001    0x00007ff639aa15fe
0x5ffe60:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff639aa157e` and is now `0x7ff639aa1580`. The instruction is 2 bytes long (`74 2f`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 754, line 268: `cmp eax, 'b'`

*bag?*

```text
(gdb) x/i $rip
=> 0x7ff639aa1580 <Obey.Obey_Push_Registers+11>:    cmp    eax,0x62
(gdb) stepi
(gdb) info registers
  rax 0x6e               110                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1583     <Obey.Obey_Push_Reg…
  rbx 0x7ff639aa7040     140695506153536        r9  0x72f000           7532544              * eflags 0x206              [ PF IF ]
  rcx 0x6e               110                    r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00000000005ffe10    0x00007ff639aa3000
0x5ffe40:    0x0000000000000000    0x0000000000000042
0x5ffe50:    0x0000000000000001    0x00007ff639aa15fe
0x5ffe60:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
```

- **What:** `cmp` compares `eax`, which holds 110 (in hex `0x6e`), with the number 98 (in hex `0x62`). Secretly it subtracts: 110 − 98 = 12. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff639aa1580` and is now `0x7ff639aa1583`. The instruction is 3 bytes long (`83 f8 62`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 754, line 269: `je .Obey_Bag`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff639aa1583 <Obey.Obey_Push_Registers+14>:    je     0x7ff639aa15b6 <Obey.Obey_Bag>
(gdb) stepi
(gdb) info registers
  rax 0x6e               110                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa1585     <Obey.Obey_Push_Reg…
  rbx 0x7ff639aa7040     140695506153536        r9  0x72f000           7532544                eflags 0x206              [ PF IF ]
  rcx 0x6e               110                    r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00000000005ffe10    0x00007ff639aa3000
0x5ffe40:    0x0000000000000000    0x0000000000000042
0x5ffe50:    0x0000000000000001    0x00007ff639aa15fe
0x5ffe60:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff639aa1583` and is now `0x7ff639aa1585`. The instruction is 2 bytes long (`74 31`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 754, line 270: `mov ecx, 0`

*way to the north*

```text
(gdb) x/i $rip
=> 0x7ff639aa1585 <Obey.Obey_Push_Registers+16>:    mov    ecx,0x0
(gdb) stepi
(gdb) info registers
  rax 0x6e               110                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff639aa158a     <Obey.Obey_Push_Reg…
  rbx 0x7ff639aa7040     140695506153536        r9  0x72f000           7532544                eflags 0x206              [ PF IF ]
* rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x72dfd0           7528400                es     0x2b               43
  rbp 0x7ff639aa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x72df40           7528256                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00000000005ffe10    0x00007ff639aa3000
0x5ffe40:    0x0000000000000000    0x0000000000000042
0x5ffe50:    0x0000000000000001    0x00007ff639aa15fe
0x5ffe60:    0x00007ffd15fe8c40    0x00007ffd15fe8c40
```

- **What:** It puts the number `0` into `ecx`. That fills 4 bytes. Before, `ecx` held 110 (in hex `0x6e`). That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x6e` and is now `0x0`. `rip` was `0x7ff639aa1585` and is now `0x7ff639aa158a`. The instruction is 5 bytes long (`b9 00 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 1 to 60 of the 754 steps of `adventure`.** You find all of them in the extra book [33-adventure.pdf](../textbook/steps/33-adventure.pdf).

The other steps follow in [Week 46a](../WEEK046/WEEK046a.md).

---

## More Programs

The extra book [33-adventure.pdf](../textbook/steps/33-adventure.pdf) shows the steps of the other programs of this chapter, too: `drop` (996), `larger` (643), `locks` (996).

[Back to Week 45](WEEK045.md)
