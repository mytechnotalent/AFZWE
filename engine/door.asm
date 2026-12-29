;
; FILE: door.asm
;
; DESCRIPTION:
; Moves doors and lifts, and runs the actions of the lines.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Can_Stand                                                ; asks if a body can stand there
extern Cosine                                                   ; calculates the cosine of an angle
extern Follow_Ray                                               ; finds the first line that counts
extern Line_List                                                ; all lines of the map
extern memset                                                   ; fills memory with one byte
extern Player                                                   ; the player as a body
extern Ray                                                      ; a straight way: start and arrow
extern Sector_List                                              ; all rooms of the map
extern Sine                                                     ; calculates the sine of an angle
extern Sounds_Wanted                                            ; sounds that somebody asked for
extern Step                                                     ; seconds since the last picture
extern Stops_Ray                                                ; asks if a line stops the ray

global Level_Done                                               ; says if the level is finished
global Open_Door                                                ; opens a door
global Lower_Lift                                               ; brings a lift down
global Use_Line                                                 ; runs the action of a line
global Use_Hand                                                 ; uses what is in front of us
global Move_Doors                                               ; moves all doors and lifts
global Clear_Doors                                              ; forgets all doors and lifts

MOST_MOVERS                   equ 64                            ; doors and lifts that move at once
STAY                          equ 0                             ; state: it stays where it is
RISE                          equ 1                             ; state: it goes up
SINK                          equ 2                             ; state: it goes down
HOLD                          equ 3                             ; state: it waits, then goes back

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Door_Speed:
  dd        70.0                                                ; units in one second
Lift_Speed:
  dd        140.0                                               ; units in one second
Wait_Time:
  dd        3.0                                                 ; seconds that a door stays open
Door_Gap:
  dd        4.0                                                 ; an open door still shows a little
Hand_Reach:
  dd        72.0                                                ; how far the player can reach
Hand_Height:
  dd        36.0                                                ; height of the hand
Very_High:
  dd        32000.0                                             ; higher than any room
Actions:
  dd        1, 0                                                ; door that closes again
  dq        Use_Door                                            ; function for it
  dd        31, 1                                               ; door that stays open
  dq        Use_Door                                            ; function for it
  dd        62, 0                                               ; lift that comes down and goes up
  dq        Use_Lift                                            ; function for it
  dd        11, 0                                               ; end of the level
  dq        Use_Exit                                            ; function for it
  dd        0, 0                                                ; end of the table
  dq        0                                                   ; no function

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
  alignb    8                                                   ; begin at a multiple of 8
Movers:
  resb      MOST_MOVERS*Mover_size                              ; all doors and lifts that move
Lowest:
  resd      1                                                   ; lowest height so far
Old_Height:
  resd      1                                                   ; height before this step
Level_Done:
  resd      1                                                   ; 1 if it is

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Finds free room for a door or lift.
;
; @details A room that moves already is left alone.
;
; @param   rcx  address of the room
; @retval  rax  address of the entry, or 0
;
Free_Mover:
.Free_Mover_Start:
  xor       eax, eax                                            ; expect no
  cmp       qword [rcx+Sector.mover], 0                         ; does it move already?
  jne       .Free_Mover_Done                                    ; branch if it does
  lea       r10, [Movers]                                       ; begin with the first entry
  mov       r11d, MOST_MOVERS                                   ; load the number of entries
.Free_Mover_Next:
  cmp       qword [r10+Mover.sector], 0                         ; is it free?
  je        .Free_Mover_Found                                   ; branch if it is
  add       r10, Mover_size                                     ; go to the next one
  dec       r11d                                                ; one less to look at
  jnz       .Free_Mover_Next                                    ; repeat
  ret                                                           ; return to caller, all are used
.Free_Mover_Found:
  mov       [r10+Mover.sector], rcx                             ; now it belongs to this room
  mov       [rcx+Sector.mover], r10                             ; and the room knows it
  mov       rax, r10                                            ; load the result
.Free_Mover_Done:
  ret                                                           ; return to caller

;
; @brief   Finds the room on the other side of a line.
;
; @details A line that doesn't touch our room gives 0.
;
; @param   rcx  address of the line
; @param   rdx  address of our room
; @retval  rax  address of the other room, or 0
;
Other_Room:
.Other_Room_Start:
  xor       eax, eax                                            ; expect none
  mov       r10, [rcx+Line.back]                                ; load the left side
  test      r10, r10                                            ; is there one?
  jz        .Other_Room_Done                                    ; branch if not
  mov       r10, [r10+Side.sector]                              ; load its room
  mov       r11, [rcx+Line.front]                               ; load the right side
  mov       r11, [r11+Side.sector]                              ; load its room
  cmp       r10, rdx                                            ; is our room on the left?
  cmove     rax, r11                                            ; the other one is on the right
  cmp       r11, rdx                                            ; is our room on the right?
  cmove     rax, r10                                            ; then the other one is on the left
.Other_Room_Done:
  ret                                                           ; return to caller

;
; @brief   Finds the lowest height of all rooms around.
;
; @details It works for floors and for ceilings.
;
; @param   rcx  address of the room
; @param   edx  place of the height in a room
; @param   xmm0  height to begin with
; @retval  xmm0  lowest height
;
Lowest_Around:
.Lowest_Around_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  push      r14                                                 ; push r14 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       r13, rcx                                            ; keep the room
  mov       r14d, edx                                           ; keep the place of the height
  movss     [Lowest], xmm0                                      ; keep the lowest one
  mov       rbx, [Line_List+List.items]                         ; begin with the first line
  mov       r12d, [Line_List+List.count]                        ; load the number of lines
.Lowest_Around_Next:
  mov       rcx, rbx                                            ; load the line
  mov       rdx, r13                                            ; load our room
  call      Other_Room                                          ; is there a room behind it?
  test      rax, rax                                            ; is the answer no?
  jz        .Lowest_Around_Skip                                 ; branch if it is
  movss     xmm0, [rax+r14]                                     ; load its height
  minss     xmm0, [Lowest]                                      ; the lower one counts
  movss     [Lowest], xmm0                                      ; keep it
.Lowest_Around_Skip:
  add       rbx, Line_size                                      ; go to the next line
  dec       r12d                                                ; one less to do
  jnz       .Lowest_Around_Next                                 ; repeat for all
  movss     xmm0, [Lowest]                                      ; load the result
.Lowest_Around_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r14                                                 ; pop r14 from the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Opens a door.
;
; @details Its ceiling goes up to the lowest ceiling around.
;
; @param   rcx  address of the room
; @param   edx  1 if it stays open
; @retval  None
;
Open_Door:
.Open_Door_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the room
  mov       r12d, edx                                           ; keep if it stays open
  mov       r13, [rbx+Sector.mover]                             ; does it move already?
  test      r13, r13                                            ; is the answer no?
  jz        .Open_Door_New                                      ; branch if it is
  mov       dword [r13+Mover.state], RISE                       ; a closing door opens again
  jmp       .Open_Door_Pop_Registers                            ; done
.Open_Door_New:
  call      Free_Mover                                          ; get an entry for it
  mov       r13, rax                                            ; keep the entry
  test      rax, rax                                            ; is there one?
  jz        .Open_Door_Pop_Registers                            ; branch if not
  lea       rax, [rbx+Sector.ceiling]                           ; the ceiling is what moves
  mov       [r13+Mover.part], rax                               ; store its address
  mov       dword [r13+Mover.state], RISE                       ; first it goes up
  or        dword [Sounds_Wanted], 1 << SOUND_DOOR              ; ask for a sound
  mov       dword [r13+Mover.home], SINK                        ; and then down again
  mov       eax, STAY                                           ; load the state without a way back
  test      r12d, r12d                                          ; does it stay open?
  cmovz     eax, [r13+Mover.home]                               ; if not, it closes
  mov       [r13+Mover.home], eax                               ; store what comes later
  mov       eax, [Door_Speed]                                   ; load the speed
  mov       [r13+Mover.speed], eax                              ; store it
  mov       eax, [rbx+Sector.floor]                             ; load the floor
  mov       [r13+Mover.low], eax                                ; closed means down to the floor
  mov       rcx, rbx                                            ; load the room
  mov       edx, Sector.ceiling                                 ; look at the ceilings
  movss     xmm0, [Very_High]                                   ; begin with a great height
  call      Lowest_Around                                       ; find the lowest one
  subss     xmm0, [Door_Gap]                                    ; a little below it
  movss     [r13+Mover.high], xmm0                              ; open means up to there
.Open_Door_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Brings a lift down.
;
; @details Its floor goes to the lowest floor around, and later back.
;
; @param   rcx  address of the room
; @retval  None
;
Lower_Lift:
.Lower_Lift_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the room
  call      Free_Mover                                          ; get an entry for it
  mov       r13, rax                                            ; keep the entry
  test      rax, rax                                            ; is there one?
  jz        .Lower_Lift_Pop_Registers                           ; branch if not
  lea       rax, [rbx+Sector.floor]                             ; the floor is what moves
  mov       [r13+Mover.part], rax                               ; store its address
  mov       dword [r13+Mover.state], SINK                       ; first it goes down
  or        dword [Sounds_Wanted], 1 << SOUND_LIFT              ; ask for a sound
  mov       dword [r13+Mover.home], RISE                        ; and then up again
  mov       eax, [Lift_Speed]                                   ; load the speed
  mov       [r13+Mover.speed], eax                              ; store it
  mov       eax, [rbx+Sector.floor]                             ; load the floor
  mov       [r13+Mover.high], eax                               ; up means where it is now
  mov       rcx, rbx                                            ; load the room
  mov       edx, Sector.floor                                   ; look at the floors
  movss     xmm0, [rbx+Sector.floor]                            ; begin with our own one
  call      Lowest_Around                                       ; find the lowest one
  movss     [r13+Mover.low], xmm0                               ; down means there
.Lower_Lift_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Opens the door behind a line.
;
; @details The door is the room on the left side.
;
; @param   rcx  address of the line
; @param   edx  1 if it stays open
; @retval  None
;
Use_Door:
.Use_Door_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       r10, [rcx+Line.back]                                ; load the left side
  test      r10, r10                                            ; is there one?
  jz        .Use_Door_Pop_Registers                             ; branch if not
  mov       rcx, [r10+Side.sector]                              ; load its room
  call      Open_Door                                           ; open it
.Use_Door_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Calls all lifts with the tag of a line.
;
; @details One switch can move many rooms.
;
; @param   rcx  address of the line
; @param   edx  not used
; @retval  None
;
Use_Lift:
.Use_Lift_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       r13d, [rcx+Line.tag]                                ; keep the tag
  mov       rbx, [Sector_List+List.items]                       ; begin with the first room
  mov       r12d, [Sector_List+List.count]                      ; load the number of rooms
.Use_Lift_Next:
  cmp       [rbx+Sector.tag], r13d                              ; does it have this tag?
  jne       .Use_Lift_Skip                                      ; branch if not
  mov       rcx, rbx                                            ; load the room
  call      Lower_Lift                                          ; bring it down
.Use_Lift_Skip:
  add       rbx, Sector_size                                    ; go to the next room
  dec       r12d                                                ; one less to do
  jnz       .Use_Lift_Next                                      ; repeat for all
.Use_Lift_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Ends the level.
;
; @details The game looks at Level_Done in every picture.
;
; @param   rcx  address of the line
; @param   edx  not used
; @retval  None
;
Use_Exit:
.Use_Exit_Store:
  mov       dword [Level_Done], 1                               ; the level is finished
  or        dword [Sounds_Wanted], 1 << SOUND_SWITCH            ; ask for a sound
  ret                                                           ; return to caller

;
; @brief   Runs the action of a line.
;
; @details The table knows the function for each number.
;
; @param   rcx  address of the line
; @retval  eax  1 if there was an action, else 0
;
Use_Line:
.Use_Line_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       eax, [rcx+Line.action]                              ; load the number
  lea       r10, [Actions]                                      ; begin with the first entry
.Use_Line_Next:
  cmp       dword [r10], 0                                      ; is this the end of the table?
  je        .Use_Line_None                                      ; branch if it is
  cmp       [r10], eax                                          ; is it this action?
  je        .Use_Line_Found                                     ; branch if it is
  add       r10, 16                                             ; go to the next entry
  jmp       .Use_Line_Next                                      ; repeat
.Use_Line_Found:
  mov       edx, [r10+4]                                        ; load the second value
  call      [r10+8]                                             ; the table knows the function
  mov       eax, 1                                              ; something happened
  jmp       .Use_Line_Pop_Registers                             ; done
.Use_Line_None:
  xor       eax, eax                                            ; nobody knows this action
.Use_Line_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Asks if a line stops the hand.
;
; @details Lines with an action do, and so does every wall.
;
; @param   rcx  address of the line
; @param   xmm0  part of the way
; @retval  eax  1 if it does, else 0
;
Stops_Hand:
.Stops_Hand_Start:
  mov       eax, 1                                              ; expect yes
  cmp       dword [rcx+Line.action], 0                          ; is there an action?
  jne       .Stops_Hand_Done                                    ; branch if there is
  jmp       Stops_Ray                                           ; else it must be a wall
.Stops_Hand_Done:
  ret                                                           ; return to caller

;
; @brief   Uses what is in front of us.
;
; @details A short ray goes from the player to the front.
;
; @param   None
; @retval  eax  1 if there was an action, else 0
;
Use_Hand:
.Use_Hand_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rax, [Player+Body.x]                                ; load X and Y at once
  mov       [Ray], rax                                          ; the ray begins there
  movss     xmm0, [Player+Body.z]                               ; load the height of the feet
  addss     xmm0, [Hand_Height]                                 ; the hand is above them
  movss     [Ray+8], xmm0                                       ; the ray begins there
  mov       dword [Ray+20], 0                                   ; it doesn't climb
  movss     xmm0, [Player+Body.angle]                           ; load the angle
  call      Cosine                                              ; its cosine
  mulss     xmm0, [Hand_Reach]                                  ; as far as the hand reaches
  movss     [Ray+12], xmm0                                      ; way of the ray, X
  movss     xmm0, [Player+Body.angle]                           ; load the angle
  call      Sine                                                ; its sine
  mulss     xmm0, [Hand_Reach]                                  ; as far as the hand reaches
  movss     [Ray+16], xmm0                                      ; way of the ray, Y
  lea       rcx, [Stops_Hand]                                   ; this function decides
  call      Follow_Ray                                          ; what is in front?
  test      rax, rax                                            ; is there anything?
  jz        .Use_Hand_Pop_Registers                             ; branch if not
  mov       rcx, rax                                            ; load the line
  call      Use_Line                                            ; use it
.Use_Hand_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Moves one door or lift a little.
;
; @details It is a machine with four states.
;
; @param   rcx  address of the entry
; @retval  None
;
Step_Mover:
.Step_Mover_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the entry
  mov       r12, [rbx+Mover.part]                               ; load address of the height
  mov       eax, [r12]                                          ; load the height
  mov       [Old_Height], eax                                   ; keep it
  movss     xmm0, [rbx+Mover.speed]                             ; units in one second
  mulss     xmm0, [Step]                                        ; units in this picture
  cmp       dword [rbx+Mover.state], RISE                       ; does it go up?
  je        .Step_Mover_Up                                      ; branch if it does
  cmp       dword [rbx+Mover.state], SINK                       ; does it go down?
  je        .Step_Mover_Down                                    ; branch if it does
.Step_Mover_Wait:
  movss     xmm0, [rbx+Mover.wait]                              ; load the time that is left
  subss     xmm0, [Step]                                        ; a little less now
  movss     [rbx+Mover.wait], xmm0                              ; store it
  xorps     xmm1, xmm1                                          ; load 0
  comiss    xmm0, xmm1                                          ; is there time left?
  ja        .Step_Mover_Pop_Registers                           ; branch if there is
  mov       eax, [rbx+Mover.home]                               ; go back now
  mov       [rbx+Mover.state], eax                              ; store the new state
  jmp       .Step_Mover_Pop_Registers                           ; done
.Step_Mover_Up:
  addss     xmm0, [r12]                                         ; the new height
  minss     xmm0, [rbx+Mover.high]                              ; not higher than it should be
  movss     [r12], xmm0                                         ; store it
  comiss    xmm0, [rbx+Mover.high]                              ; is it there?
  jb        .Step_Mover_Check                                   ; branch if not
  mov       rcx, rbx                                            ; load the entry
  mov       edx, RISE                                           ; it was going up
  call      End_Way                                             ; decide what comes next
  jmp       .Step_Mover_Check                                   ; look at the player
.Step_Mover_Down:
  movss     xmm1, [r12]                                         ; load the height
  subss     xmm1, xmm0                                          ; the new height
  maxss     xmm1, [rbx+Mover.low]                               ; not lower than it should be
  movss     [r12], xmm1                                         ; store it
  comiss    xmm1, [rbx+Mover.low]                               ; is it there?
  ja        .Step_Mover_Check                                   ; branch if not
  mov       rcx, rbx                                            ; load the entry
  mov       edx, SINK                                           ; it was going down
  call      End_Way                                             ; decide what comes next
.Step_Mover_Check:
  lea       rcx, [Player]                                       ; load the player
  movss     xmm0, [Player+Body.x]                               ; load X
  movss     xmm1, [Player+Body.y]                               ; load Y
  call      Can_Stand                                           ; does the player still fit?
  test      eax, eax                                            ; is the answer yes?
  jnz       .Step_Mover_Pop_Registers                           ; branch if it is
  mov       eax, [Old_Height]                                   ; load the height from before
  mov       [r12], eax                                          ; nobody gets hurt
  mov       rax, [rbx+Mover.sector]                             ; load the room
  test      rax, rax                                            ; is it already free?
  jz        .Step_Mover_Pop_Registers                           ; branch if it is
  mov       dword [rbx+Mover.state], RISE                       ; a door opens again
.Step_Mover_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Decides what comes at the end of a way.
;
; @details A door that is open waits. A door that is closed is done.
;
; @param   rcx  address of the entry
; @param   edx  way that it went
; @retval  None
;
End_Way:
.End_Way_Start:
  cmp       [rcx+Mover.home], edx                               ; was this the way back?
  je        .End_Way_Free                                       ; branch if it was
  cmp       dword [rcx+Mover.home], STAY                        ; is there no way back?
  je        .End_Way_Free                                       ; branch if there is none
  mov       dword [rcx+Mover.state], HOLD                       ; now it waits
  mov       eax, [Wait_Time]                                    ; load the time
  mov       [rcx+Mover.wait], eax                               ; store it
  ret                                                           ; return to caller
.End_Way_Free:
  mov       r10, [rcx+Mover.sector]                             ; load the room
  mov       qword [r10+Sector.mover], 0                         ; it doesn't move any more
  mov       qword [rcx+Mover.sector], 0                         ; the entry is free again
  ret                                                           ; return to caller

;
; @brief   Moves all doors and lifts.
;
; @details Only entries with a room move.
;
; @param   None
; @retval  None
;
Move_Doors:
.Move_Doors_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rbx, [Movers]                                       ; begin with the first entry
  mov       r12d, MOST_MOVERS                                   ; load the number of entries
.Move_Doors_Next:
  cmp       qword [rbx+Mover.sector], 0                         ; is it free?
  je        .Move_Doors_Skip                                    ; branch if it is
  mov       rcx, rbx                                            ; load the entry
  call      Step_Mover                                          ; move it
.Move_Doors_Skip:
  add       rbx, Mover_size                                     ; go to the next one
  dec       r12d                                                ; one less to do
  jnz       .Move_Doors_Next                                    ; repeat for all
.Move_Doors_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Forgets all doors and lifts.
;
; @details Call it before a new map begins.
;
; @param   None
; @retval  None
;
Clear_Doors:
.Clear_Doors_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [Movers]                                       ; load address of the entries
  xor       edx, edx                                            ; fill them with zeros
  mov       r8d, MOST_MOVERS*Mover_size                         ; load the number of bytes
  call      memset                                              ; clear them
  mov       dword [Level_Done], 0                               ; the level is not finished
.Clear_Doors_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller
