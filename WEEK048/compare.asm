;
; FILE: compare.asm
;
; DESCRIPTION:
; Finds a word in a list of words.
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
  db        "take", 0                                           ; command 0
Word_1:
  db        "open", 0                                           ; command 1
Word_2:
  db        "openly", 0                                         ; command 2
Words:
  dq        Word_0, Word_1, Word_2                              ; addresses of all commands
Typed:
  db        "open", 0                                           ; what the player types
Text:
  db        "command %d: %d", 10, 0                             ; line for one command

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Compares two texts letter by letter.
;
; @details Both are equal if they end at the same place.
;
; @param   rcx  address of the first text
; @param   rdx  address of the second text
; @retval  eax  1 if they are equal, else 0
;
Is_Equal:
.Is_Equal_Next:
  movzx     eax, byte [rcx]                                     ; load a letter of the first one
  cmp       al, [rdx]                                           ; compare with the second one
  jne       .Is_Equal_No                                        ; they are different
  inc       rcx                                                 ; go on in the first text
  inc       rdx                                                 ; go on in the second text
  cmp       al, 0                                               ; was this the end?
  jne       .Is_Equal_Next                                      ; no, go on
  mov       eax, 1                                              ; all letters are equal
  ret                                                           ; return to caller
.Is_Equal_No:
  xor       eax, eax                                            ; the answer is no
  ret                                                           ; return to caller

;
; @brief   Compares the typed word with three commands.
;
; @details ebx is the number of the command.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ebx, 0                                              ; begin with command 0
.main_Next:
  lea       rax, [Words]                                        ; load address of the list
  mov       rcx, [rax+rbx*8]                                    ; load address of one command
  lea       rdx, [Typed]                                        ; load address of the typed word
  call      Is_Equal                                            ; are they equal?
  mov       r8d, eax                                            ; load the answer
  mov       edx, ebx                                            ; load the number
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
  inc       ebx                                                 ; go to the next command
  cmp       ebx, 3                                              ; compare with the count
  jl        .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
