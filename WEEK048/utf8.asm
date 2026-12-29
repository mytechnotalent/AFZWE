;
; FILE: utf8.asm
;
; DESCRIPTION:
; Shows the bytes of four letters in UTF-8.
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
Letters:
  db        0x41, 0                                             ; A
  db        0xC3, 0xA9, 0                                       ; e with a small line on top
  db        0xE2, 0x82, 0xAC, 0                                 ; the euro sign
  db        0xF0, 0x9F, 0x98, 0x80, 0                           ; a smiling face
Text_Byte:
  db        "%02X ", 0                                          ; one byte
Text_End:
  db        "is U+%04X", 10, 0                                  ; line for the number of the letter

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Decodes four letters.
;
; @details rbx is the place in the list, r12d counts, r13d is the number of the letter.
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
  lea       rbx, [Letters]                                      ; load address of the letters
  mov       r12d, 4                                             ; four letters
.main_First:
  movzx     r13d, byte [rbx]                                    ; load the first byte
  inc       rbx                                                 ; go to the next one
  lea       rcx, [Text_Byte]                                    ; load address of the line
  mov       edx, r13d                                           ; load the byte
  call      printf                                              ; show it
.main_Mask:
  cmp       r13d, 0x80                                          ; is it a letter of its own?
  jb        .main_Rest                                          ; yes, all its bits count
  mov       eax, 0x1F                                           ; expect two bytes, 5 bits count
  mov       ecx, 0x0F                                           ; for three bytes 4 bits count
  mov       edx, 0x07                                           ; for four bytes 3 bits count
  cmp       r13d, 0xE0                                          ; three bytes or more?
  cmovae    eax, ecx                                            ; then take 4 bits
  cmp       r13d, 0xF0                                          ; four bytes?
  cmovae    eax, edx                                            ; then take 3 bits
  and       r13d, eax                                           ; keep only the bits that count
.main_Rest:
  movzx     eax, byte [rbx]                                     ; load the next byte
  inc       rbx                                                 ; go on
  cmp       eax, 0                                              ; is the letter complete?
  je        .main_Show                                          ; yes, show it
  shl       r13d, 6                                             ; make room for 6 bits
  mov       ecx, eax                                            ; copy the byte
  and       ecx, 0x3F                                           ; keep its lower 6 bits
  or        r13d, ecx                                           ; put them in
  lea       rcx, [Text_Byte]                                    ; load address of the line
  mov       edx, eax                                            ; load the byte
  call      printf                                              ; show it
  jmp       .main_Rest                                          ; look at the next one
.main_Show:
  lea       rcx, [Text_End]                                     ; load address of the line
  mov       edx, r13d                                           ; load the number of the letter
  call      printf                                              ; show it
  dec       r12d                                                ; one letter less
  jnz       .main_First                                         ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
