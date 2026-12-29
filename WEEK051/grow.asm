;
; FILE: grow.asm
;
; DESCRIPTION:
; A list that grows while the program runs.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern free                                                     ; gives room back to the heap
extern malloc                                                   ; gives room on the heap
extern printf                                                   ; writes text on the screen
extern realloc                                                  ; changes the size of a room

global main                                                     ; let the linker see main

struc List                                                      ; a list that can grow
.numbers:
  resq      1                                                   ; address of the room
.count:
  resd      1                                                   ; how many numbers are in it
.places:
  resd      1                                                   ; how many would fit
endstruc

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "count %2d, places %2d", 10, 0                      ; line for the list
Text_Last:
  db        "last number %d", 10, 0                             ; line for the last number
Numbers:
  dq        0                                                   ; room, comes later
  dd        0, 2                                                ; no number yet, two places

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Puts a number at the end of a list.
;
; @details If the room is full, it asks for one with twice as many places.
;
; @param   rcx  address of the list
; @param   edx  the number
; @retval  None
;
Append:
.Append_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep address of the list
  mov       r12d, edx                                           ; keep the number
  mov       eax, [rbx+List.count]                               ; load the count
  cmp       eax, [rbx+List.places]                              ; is the room full?
  jl        .Append_Store                                       ; no, there is a free place
.Append_Grow:
  shl       dword [rbx+List.places], 1                          ; twice as many places
  mov       rcx, [rbx+List.numbers]                             ; load the old room
  mov       edx, [rbx+List.places]                              ; load the places
  shl       rdx, 2                                              ; 4 bytes for each place
  call      realloc                                             ; ask for a larger room
  mov       [rbx+List.numbers], rax                             ; keep the new address
.Append_Store:
  mov       rax, [rbx+List.numbers]                             ; load address of the room
  mov       r10d, [rbx+List.count]                              ; load the count
  mov       [rax+r10*4], r12d                                   ; store the number
  inc       dword [rbx+List.count]                              ; count it
.Append_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Puts ten numbers into the list.
;
; @details The room has 2, 4, 8 and at last 16 places.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ecx, 2*4                                            ; load the size of two places
  call      malloc                                              ; ask for a room
  mov       [Numbers+List.numbers], rax                         ; keep the address
  mov       ebx, 1                                              ; begin with 1
.main_Next:
  lea       rcx, [Numbers]                                      ; load address of the list
  imul      edx, ebx, 100                                       ; make a number
  call      Append                                              ; put it at the end
  mov       edx, [Numbers+List.count]                           ; load the count
  mov       r8d, [Numbers+List.places]                          ; load the places
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
  inc       ebx                                                 ; go to the next number
  cmp       ebx, 10                                             ; compare with the last one
  jle       .main_Next                                          ; repeat for all
.main_Last:
  mov       rax, [Numbers+List.numbers]                         ; load address of the room
  lea       rcx, [Text_Last]                                    ; load address of the line
  mov       edx, [rax+9*4]                                      ; load number 9
  call      printf                                              ; show it
  mov       rcx, [Numbers+List.numbers]                         ; load address of the room
  call      free                                                ; give it back
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
