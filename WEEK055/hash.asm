;
; FILE: hash.asm
;
; DESCRIPTION:
; Turns words into places of a table.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Word_0:
  db        "key", 0                                            ; word 0
Word_1:
  db        "lamp", 0                                           ; word 1
Word_2:
  db        "door", 0                                           ; word 2
Word_3:
  db        "card", 0                                           ; word 3
Words:
  dq        Word_0, Word_1, Word_2, Word_3                      ; addresses of all words
Text:
  db        "%-5s %08X  place %d", 10, 0                        ; line for one word

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Makes a number out of a text.
;
; @details Each letter changes the whole number.
;
; @param   rcx  address of the text
; @retval  eax  the number
;
Hash:
.Hash_Start:
  mov       eax, 5381                                           ; begin with any number
.Hash_Next:
  movzx     r10d, byte [rcx]                                    ; load one letter
  cmp       r10d, 0                                             ; is this the end?
  je        .Hash_Done                                          ; yes, stop
  imul      eax, eax, 33                                        ; mix the bits
  add       eax, r10d                                           ; add the letter
  inc       rcx                                                 ; go to the next one
  jmp       .Hash_Next                                          ; repeat
.Hash_Done:
  ret                                                           ; return to caller

;
; @brief   Shows the number and the place of four words.
;
; @details The table has 8 places. So the lowest 3 bits are enough.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  xor       ebx, ebx                                            ; begin with word 0
.main_Next:
  lea       rax, [Words]                                        ; load address of the list
  mov       r12, [rax+rbx*8]                                    ; load address of one word
  mov       rcx, r12                                            ; load it as the parameter
  call      Hash                                                ; make a number
  mov       rdx, r12                                            ; load address of the word
  mov       r8d, eax                                            ; load the number
  mov       r9d, eax                                            ; load it again
  and       r9d, 7                                              ; keep the lowest 3 bits
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
  inc       ebx                                                 ; go to the next word
  cmp       ebx, 4                                              ; compare with the count
  jl        .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
