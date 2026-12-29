;
; FILE: drop.asm
;
; DESCRIPTION:
; The adventure with a letter to put things down.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 27, 2026
; UPDATE DATE: December 27, 2026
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
Form_Drop:
  db        "You drop %s.", 10, 0                               ; thing that was put down
Say_Help:
  db        "Type n, s, w, e to walk, t to take, "              ; first part of the help
  db        "d to drop, "                                       ; second part
  db        "b for the bag, q to quit.", 0                      ; third part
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
; @brief   Moves everything from one place to another.
;
; @details A place is a room or the bag. So one function can take and drop.
;
; @param   ecx  number of the old place
; @param   edx  number of the new place
; @param   r8  line for one thing
; @retval  None
;
Move_Things:
.Move_Things_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  push      r14                                                 ; push r14 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       r12d, ecx                                           ; keep the old place
  mov       r13d, edx                                           ; keep the new place
  mov       rdx, r8                                             ; load address of the line
  call      Show_Things                                         ; say what is moved
  lea       rbx, [Items]                                        ; load address of the first thing
  mov       r14d, ITEMS                                         ; load the number of things
.Move_Things_Next:
  cmp       [rbx+WHERE], r12d                                   ; is the thing at the old place?
  jne       .Move_Things_Skip                                   ; no, go on
  mov       [rbx+WHERE], r13d                                   ; put it to the new place
.Move_Things_Skip:
  add       rbx, ITEM_SIZE                                      ; go to the next thing
  dec       r14d                                                ; one thing less
  jnz       .Move_Things_Next                                   ; repeat for all things
.Move_Things_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r14                                                 ; pop r14 from the stack
  pop       r13                                                 ; pop r13 from the stack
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
  cmp       eax, 'd'                                            ; drop?
  je        .Obey_Drop                                          ; branch if it is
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
  mov       ecx, [Place]                                        ; from this room
  mov       edx, BAG                                            ; into the bag
  lea       r8, [Form_Take]                                     ; load address of the line
  call      Move_Things                                         ; take everything here
  jmp       .Obey_Pop_Registers                                 ; done
.Obey_Drop:
  mov       ecx, BAG                                            ; from the bag
  mov       edx, [Place]                                        ; into this room
  lea       r8, [Form_Drop]                                     ; load address of the line
  call      Move_Things                                         ; drop everything here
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
