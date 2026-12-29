;
; FILE: door.asm
;
; DESCRIPTION:
; A lock made of one instruction.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern CloseHandle                                              ; closes a file
extern CreateThread                                             ; starts a thread
extern printf                                                   ; writes text on the screen
extern WaitForSingleObject                                      ; waits for a thread

global main                                                     ; let the linker see main

FOREVER                       equ -1                            ; wait without a limit

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Coins:
  dd        1000000                                             ; coins in the left bag
  dd        0                                                   ; coins in the right bag
Door:
  dd        0                                                   ; 1 while somebody is inside
Text:
  db        "left %d, right %d", 10, 0                          ; line for the result

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Waits until the door is open and closes it behind itself.
;
; @details xchg swaps in one single step, so only one thread can win.
;
; @param   None
; @retval  None
;
Enter_Door:
.Enter_Door_Try:
  mov       eax, 1                                              ; 1 means closed
  xchg      eax, [Door]                                         ; close it, and see how it was
  cmp       eax, 0                                              ; was it open?
  je        .Enter_Door_Done                                    ; yes, we are inside
  pause                                                         ; give the other one some time
  jmp       .Enter_Door_Try                                     ; try again
.Enter_Door_Done:
  ret                                                           ; return to caller

;
; @brief   Opens the door for the next one.
;
; @details Only the one who is inside may call it.
;
; @param   None
; @retval  None
;
Leave_Door:
.Leave_Door_Open:
  mov       dword [Door], 0                                     ; 0 means open
  ret                                                           ; return to caller

;
; @brief   Moves coins until the left bag is empty.
;
; @details Between the door and the end nobody else touches the bags.
;
; @param   rcx  a number that it does not need
; @retval  eax  0
;
Work:
.Work_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
.Work_Next:
  call      Enter_Door                                          ; wait until nobody is inside
  mov       r10d, [Coins]                                       ; load the left bag
  cmp       r10d, 0                                             ; is it empty?
  je        .Work_Empty                                         ; yes, stop
  dec       dword [Coins]                                       ; take one coin
  inc       dword [Coins+4]                                     ; put it into the right bag
  call      Leave_Door                                          ; let the others in
  jmp       .Work_Next                                          ; next coin
.Work_Empty:
  call      Leave_Door                                          ; let the others in
  xor       eax, eax                                            ; load 0, all is well
.Work_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Starts a function as a thread of its own.
;
; @details It returns at once. Both run at the same time now.
;
; @param   rcx  address of the function
; @param   rdx  a number for it
; @retval  rax  name of the thread
;
Start_Thread:
.Start_Thread_Push_Registers:
  sub       rsp, 56                                             ; 32 bytes, places 5 and 6, 8 more
  mov       r8, rcx                                             ; place 3: the function
  mov       r9, rdx                                             ; place 4: the number for it
  xor       ecx, ecx                                            ; place 1: nothing special
  xor       edx, edx                                            ; place 2: normal size of the stack
  mov       qword [rsp+32], 0                                   ; place 5: start at once
  mov       qword [rsp+40], 0                                   ; place 6: no second name
  call      CreateThread                                        ; ask Windows
.Start_Thread_Pop_Registers:
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Waits until a thread is at its end.
;
; @details While it waits, it needs no time of the processor.
;
; @param   rcx  name of the thread
; @retval  None
;
Wait_For:
.Wait_For_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the name
  mov       edx, FOREVER                                        ; wait as long as necessary
  call      WaitForSingleObject                                 ; wait
  mov       rcx, rbx                                            ; load the name
  call      CloseHandle                                         ; nobody needs it any more
.Wait_For_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Two threads move coins from the left bag to the right one.
;
; @details The sum must always be one million.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [Work]                                         ; load address of the function
  mov       edx, 0                                              ; load the number for it
  call      Start_Thread                                        ; start the first one
  mov       rbx, rax                                            ; keep its name
  lea       rcx, [Work]                                         ; load address of the function
  mov       edx, 1                                              ; load the number for it
  call      Start_Thread                                        ; start the second one
  mov       r12, rax                                            ; keep its name
  mov       rcx, rbx                                            ; load the first name
  call      Wait_For                                            ; wait for its end
  mov       rcx, r12                                            ; load the second name
  call      Wait_For                                            ; wait for its end
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, [Coins]                                        ; load the left bag
  mov       r8d, [Coins+4]                                      ; load the right bag
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
