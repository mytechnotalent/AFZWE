;
; FILE: speed.asm
;
; DESCRIPTION:
; Measures how long the processor waits for near and far memory.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern malloc                                                   ; gets memory from the heap
extern memset                                                   ; fills memory with one byte
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

ROOM                          equ 0x10000000                    ; 256 million bytes
NEAR_MASK                     equ 0x3FFF                        ; stay inside 16,384 bytes
FAR_MASK                      equ ROOM-1                        ; use all of it
NEAR_STEP                     equ 64                            ; way to the next place
FAR_STEP                      equ 262336                        ; way to a place that is far away
READS                         equ 4000000                       ; number of reads

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "%s memory: %d ticks for each read", 10, 0          ; line for one result
Word_Near:
  db        "near", 0                                           ; name of the first test
Word_Far:
  db        "far ", 0                                           ; name of the second test

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Measures the time of many reads.
;
; @details Each address needs the number of the last read, so the processor has to wait for it.
;
; @param   rbx  address of the memory
; @param   r12d  way to the next place
; @param   r13d  mask that keeps the place inside
; @retval  eax  ticks for each read
;
Measure:
.Measure_Start:
  rdtsc                                                         ; read the clock into edx and eax
  shl       rdx, 32                                             ; move the upper half to its place
  or        rax, rdx                                            ; put both halves together
  mov       r8, rax                                             ; keep the start
  xor       r9d, r9d                                            ; begin at place 0
  mov       ecx, READS                                          ; load the number of reads
.Measure_Next:
  mov       eax, [rbx+r9]                                       ; read four bytes, they are 0
  add       r9d, eax                                            ; use the number
  add       r9d, r12d                                           ; go to the next place
  and       r9d, r13d                                           ; stay inside
  dec       ecx                                                 ; count down
  jnz       .Measure_Next                                       ; repeat for all reads
.Measure_Stop:
  rdtsc                                                         ; read the clock again
  shl       rdx, 32                                             ; move the upper half to its place
  or        rax, rdx                                            ; put both halves together
  sub       rax, r8                                             ; calculate the time
  xor       edx, edx                                            ; clear the upper half
  mov       ecx, READS                                          ; load the number of reads
  div       rcx                                                 ; calculate the time of one read
  ret                                                           ; return to caller

;
; @brief   Tests near and far memory.
;
; @details The memory is written once, so that Windows really gives it to us.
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
  mov       ecx, ROOM                                           ; load the number of bytes
  call      malloc                                              ; get them
  mov       rbx, rax                                            ; keep the address
  mov       rcx, rax                                            ; load the address
  xor       edx, edx                                            ; load 0
  mov       r8d, ROOM                                           ; load the number of bytes
  call      memset                                              ; write 0 everywhere
.main_Near:
  mov       r12d, NEAR_STEP                                     ; load the short way
  mov       r13d, NEAR_MASK                                     ; load the small room
  call      Measure                                             ; measure it
  lea       rcx, [Text]                                         ; load address of the line
  lea       rdx, [Word_Near]                                    ; load address of the name
  mov       r8d, eax                                            ; load the ticks
  call      printf                                              ; show them
.main_Far:
  mov       r12d, FAR_STEP                                      ; load the long way
  mov       r13d, FAR_MASK                                      ; load the large room
  call      Measure                                             ; measure it
  lea       rcx, [Text]                                         ; load address of the line
  lea       rdx, [Word_Far]                                     ; load address of the name
  mov       r8d, eax                                            ; load the ticks
  call      printf                                              ; show them
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
