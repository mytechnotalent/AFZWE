;
; FILE: length.asm
;
; DESCRIPTION:
; Counts letters and draws a line of the same length.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen
extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "ASSEMBLER FROM ZERO", 0                            ; title to show
Text:
  db        "%s", 10, 0                                         ; line for a text

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Counts the letters of a text.
;
; @details It walks until it finds the 0 at the end.
;
; @param   rcx  address of the text
; @retval  eax  how many letters
;
Length:
.Length_Start:
  xor       eax, eax                                            ; no letter is counted yet
.Length_Next:
  cmp       byte [rcx+rax], 0                                   ; is this the end?
  je        .Length_Done                                        ; yes, stop
  inc       eax                                                 ; count the letter
  jmp       .Length_Next                                        ; look at the next one
.Length_Done:
  ret                                                           ; return to caller

;
; @brief   Shows a title with a line below it.
;
; @details The line always fits, even if you change the title.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
.main_Title:
  lea       rcx, [Text]                                         ; load address of the line
  lea       rdx, [Title]                                        ; load address of the title
  call      printf                                              ; show it
.main_Count:
  lea       rcx, [Title]                                        ; load address of the title
  call      Length                                              ; count its letters
  mov       ebx, eax                                            ; keep the count
.main_Line:
  mov       ecx, '='                                            ; load the letter
  call      putchar                                             ; draw one piece
  dec       ebx                                                 ; one piece less
  jnz       .main_Line                                          ; repeat for the whole length
.main_End:
  mov       ecx, 10                                             ; load the letter
  call      putchar                                             ; end the line
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
