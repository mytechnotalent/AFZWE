;
; FILE: thirds.asm
;
; DESCRIPTION:
; Three threads share the work.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 27, 2026
; UPDATE DATE: December 27, 2026
;

default rel                                                     ; addresses are relative to rip

extern CloseHandle                                              ; closes a file
extern CreateThread                                             ; starts a thread
extern printf                                                   ; writes text on the screen
extern WaitForSingleObject                                      ; waits for a thread

global main                                                     ; let the linker see main

THIRD                         equ 1000000                       ; numbers for each thread
FOREVER                       equ -1                            ; wait without a limit

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Sums:
  dq        0, 0, 0                                             ; one sum for each thread
Text:
  db        "sum %lld", 10, 0                                   ; line for the result

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Adds one third of the numbers.
;
; @details Third 0 begins at 0, third 1 where third 0 ends, and so on.
;
; @param   rcx  number of the third
; @retval  eax  0
;
Work:
.Work_Start:
  mov       r11d, ecx                                           ; keep the number of the third
  imul      r10d, ecx, THIRD                                    ; here begins this third
  mov       r9d, THIRD                                          ; so many numbers
  xor       eax, eax                                            ; nothing is added yet
.Work_Next:
  add       rax, r10                                            ; add one number
  inc       r10d                                                ; go to the next one
  dec       r9d                                                 ; one number less
  jnz       .Work_Next                                          ; repeat for all
  lea       r10, [Sums]                                         ; load address of the sums
  mov       [r10+r11*8], rax                                    ; store our own sum
  xor       eax, eax                                            ; load 0, all is well
  ret                                                           ; the thread ends here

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
; @brief   Adds the numbers from 0 to 2999999 in three thirds.
;
; @details Each thread has a sum of its own, so nobody has to wait.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rcx, [Work]                                         ; load address of the function
  mov       edx, 0                                              ; load the number for it
  call      Start_Thread                                        ; start the first one
  mov       rbx, rax                                            ; keep its name
  lea       rcx, [Work]                                         ; load address of the function
  mov       edx, 1                                              ; load the number for it
  call      Start_Thread                                        ; start the second one
  mov       r12, rax                                            ; keep its name
  lea       rcx, [Work]                                         ; load address of the function
  mov       edx, 2                                              ; load the number for it
  call      Start_Thread                                        ; start the third one
  mov       r13, rax                                            ; keep its name
  mov       rcx, rbx                                            ; load the first name
  call      Wait_For                                            ; wait for its end
  mov       rcx, r12                                            ; load the second name
  call      Wait_For                                            ; wait for its end
  mov       rcx, r13                                            ; load the third name
  call      Wait_For                                            ; wait for its end
  lea       rcx, [Text]                                         ; load address of the line
  mov       rdx, [Sums]                                         ; load the first sum
  add       rdx, [Sums+8]                                       ; add the second one
  add       rdx, [Sums+16]                                      ; add the third one
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
