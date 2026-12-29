;
; FILE: race.asm
;
; DESCRIPTION:
; Adds a million numbers in two ways and measures.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern clock                                                    ; gives the time that was used
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

COUNT                         equ 1024*1024                     ; how many numbers
ROUNDS                        equ 200                           ; how often

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "one by one %.0f, four at once %.0f", 10, 0         ; both sums
Text_Time:
  db        "clock ticks: %d and %d", 10, 0                     ; both times

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
  alignb    16                                                  ; begin at a multiple of 16
Numbers:
  resd      COUNT                                               ; a million numbers
Sum_1:
  resd      1                                                   ; first sum
Sum_2:
  resd      1                                                   ; second sum

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Adds all numbers one by one.
;
; @details Each addition waits for the one before.
;
; @param   None
; @retval  xmm0  the sum
;
Add_Single:
.Add_Single_Start:
  lea       rax, [Numbers]                                      ; load address of the list
  xorps     xmm0, xmm0                                          ; nothing is added yet
  mov       r10d, COUNT                                         ; load the count
.Add_Single_Next:
  addss     xmm0, [rax]                                         ; add one number
  add       rax, 4                                              ; go to the next one
  dec       r10d                                                ; one number less
  jnz       .Add_Single_Next                                    ; repeat for all
  ret                                                           ; return to caller

;
; @brief   Adds always four numbers at once.
;
; @details At the end the four sums become one.
;
; @param   None
; @retval  xmm0  the sum
;
Add_Four:
.Add_Four_Start:
  lea       rax, [Numbers]                                      ; load address of the list
  xorps     xmm0, xmm0                                          ; four sums, all 0
  mov       r10d, COUNT/4                                       ; load the count of the groups
.Add_Four_Next:
  addps     xmm0, [rax]                                         ; add four numbers
  add       rax, 16                                             ; go to the next group
  dec       r10d                                                ; one group less
  jnz       .Add_Four_Next                                      ; repeat for all
.Add_Four_Collect:
  haddps    xmm0, xmm0                                          ; four sums become two
  haddps    xmm0, xmm0                                          ; two sums become one
  ret                                                           ; return to caller

;
; @brief   Compares both ways 200 times.
;
; @details The time is different on every computer, so only the sums are tested.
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
  lea       rax, [Numbers]                                      ; load address of the list
  xor       ecx, ecx                                            ; begin with number 0
.main_Fill:
  mov       dword [rax+rcx*4], __?float32?__(1.0)               ; store 1.0
  inc       ecx                                                 ; go to the next one
  cmp       ecx, COUNT                                          ; compare with the count
  jl        .main_Fill                                          ; repeat for all
.main_Single:
  call      clock                                               ; read the clock
  mov       ebx, eax                                            ; keep it
  mov       r12d, ROUNDS                                        ; load the rounds
.main_Single_Round:
  call      Add_Single                                          ; one by one
  dec       r12d                                                ; one round less
  jnz       .main_Single_Round                                  ; repeat for all
  movss     [Sum_1], xmm0                                       ; keep the sum
  call      clock                                               ; read the clock
  sub       eax, ebx                                            ; the time that has passed
  mov       r13d, eax                                           ; keep it
.main_Four:
  call      clock                                               ; read the clock
  mov       ebx, eax                                            ; keep it
  mov       r12d, ROUNDS                                        ; load the rounds
.main_Four_Round:
  call      Add_Four                                            ; four at once
  dec       r12d                                                ; one round less
  jnz       .main_Four_Round                                    ; repeat for all
  movss     [Sum_2], xmm0                                       ; keep the sum
  call      clock                                               ; read the clock
  sub       eax, ebx                                            ; the time that has passed
  mov       ebx, eax                                            ; keep it
.main_Show:
  cvtss2sd  xmm1, [Sum_1]                                       ; load the first sum
  movq      rdx, xmm1                                           ; Windows wants a copy
  cvtss2sd  xmm2, [Sum_2]                                       ; load the second sum
  movq      r8, xmm2                                            ; Windows wants a copy
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
  lea       rcx, [Text_Time]                                    ; load address of the line
  mov       edx, r13d                                           ; load the first time
  mov       r8d, ebx                                            ; load the second time
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
