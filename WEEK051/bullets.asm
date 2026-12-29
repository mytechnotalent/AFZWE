;
; FILE: bullets.asm
;
; DESCRIPTION:
; Solution: bullets that come and go.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern free                                                     ; gives room back to the heap
extern malloc                                                   ; gives room on the heap
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

PLACES                        equ 4                             ; how many bullets can fly
EDGE                          equ 100                           ; first column behind the screen

struc Bullet                                                    ; something that flies
.x:
  resd      1                                                   ; column
.speed:
  resd      1                                                   ; places that it moves
endstruc

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "bullet at %d", 10, 0                               ; line for one bullet
Text_Count:
  db        "%d in the air", 10, 0                              ; line for the count
Bullets:
  times     4 dq 0                                              ; addresses, 0 means free

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Makes a new bullet.
;
; @details It uses the first free place. If there is none, nothing happens.
;
; @param   ecx  the column
; @param   edx  the speed
; @retval  None
;
Shoot:
.Shoot_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       r12d, ecx                                           ; keep the column
  mov       r13d, edx                                           ; keep the speed
  xor       ebx, ebx                                            ; begin with place 0
  lea       r10, [Bullets]                                      ; load address of the list
.Shoot_Search:
  cmp       qword [r10+rbx*8], 0                                ; is this place free?
  je        .Shoot_Found                                        ; yes, take it
  inc       ebx                                                 ; go to the next place
  cmp       ebx, PLACES                                         ; compare with the count
  jl        .Shoot_Search                                       ; look again
  jmp       .Shoot_Pop_Registers                                ; no place is free
.Shoot_Found:
  mov       ecx, Bullet_size                                    ; load the size
  call      malloc                                              ; ask for a room
  mov       [rax+Bullet.x], r12d                                ; store the column
  mov       [rax+Bullet.speed], r13d                            ; store the speed
  lea       r10, [Bullets]                                      ; load address of the list
  mov       [r10+rbx*8], rax                                    ; keep the address
.Shoot_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Moves all bullets one step.
;
; @details A bullet at EDGE or behind it is given back.
;
; @param   None
; @retval  eax  how many still fly
;
Fly:
.Fly_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  xor       ebx, ebx                                            ; begin with place 0
  xor       r12d, r12d                                          ; nothing is counted yet
.Fly_Next:
  lea       r10, [Bullets]                                      ; load address of the list
  mov       r13, [r10+rbx*8]                                    ; load address of the bullet
  cmp       r13, 0                                              ; is this place free?
  je        .Fly_Skip                                           ; yes, go on
  mov       eax, [r13+Bullet.speed]                             ; load the speed
  add       [r13+Bullet.x], eax                                 ; move the bullet
  cmp       dword [r13+Bullet.x], EDGE                          ; has it left the screen?
  jl        .Fly_Show                                           ; no, show it
  mov       qword [r10+rbx*8], 0                                ; the place is free again
  mov       rcx, r13                                            ; load address of the bullet
  call      free                                                ; give its room back
  jmp       .Fly_Skip                                           ; go on
.Fly_Show:
  inc       r12d                                                ; count it
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, [r13+Bullet.x]                                 ; load its column
  call      printf                                              ; show it
.Fly_Skip:
  inc       ebx                                                 ; go to the next place
  cmp       ebx, PLACES                                         ; compare with the count
  jl        .Fly_Next                                           ; repeat for all
  mov       eax, r12d                                           ; load the count
.Fly_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Shoots two bullets and lets them fly for three steps.
;
; @details A bullet that leaves the screen gives its room back.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ecx, 90                                             ; the first one begins at 90
  mov       edx, 5                                              ; and is fast
  call      Shoot                                               ; let it fly
  mov       ecx, 10                                             ; the second one begins at 10
  mov       edx, 2                                              ; and is slow
  call      Shoot                                               ; let it fly
  mov       ebx, 3                                              ; three steps
.main_Next:
  call      Fly                                                 ; one step
  mov       edx, eax                                            ; load the count
  lea       rcx, [Text_Count]                                   ; load address of the line
  call      printf                                              ; show it
  dec       ebx                                                 ; one step less
  jnz       .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
