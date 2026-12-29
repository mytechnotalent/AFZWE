;
; FILE: name.asm
;
; DESCRIPTION:
; Asks for a name and greets.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern getchar                                                  ; reads one letter
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

NEW_LINE                      equ 10                            ; code of the Enter key
NO_MORE                       equ -1                            ; what getchar gives at the end
SIZE                          equ 16                            ; room for 15 letters and a 0

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Ask:
  db        "What is your name? ", 0                            ; question
Text_Hello:
  db        "Hello, %s! Your name has %d letters.", 10, 0       ; answer

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Name:
  resb      SIZE                                                ; the name that was typed

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Reads one line from the keyboard.
;
; @details It never writes more than fits, and it always ends with a 0.
;
; @param   rcx  address of the room
; @param   edx  size of the room in bytes
; @retval  eax  how many letters
;
Read_Line:
.Read_Line_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the address
  lea       r13d, [rdx-1]                                       ; keep the size, without the 0
  mov       r12d, 0                                             ; no letter is read yet
.Read_Line_Next:
  call      getchar                                             ; read one letter
  cmp       eax, NEW_LINE                                       ; was it the Enter key?
  je        .Read_Line_Done                                     ; yes, the line is complete
  cmp       eax, NO_MORE                                        ; is there no more input?
  je        .Read_Line_Done                                     ; yes, stop
  cmp       r12d, r13d                                          ; is the room full?
  jge       .Read_Line_Next                                     ; yes, forget the letter
  mov       [rbx+r12], al                                       ; store the letter
  inc       r12d                                                ; count it
  jmp       .Read_Line_Next                                     ; go on
.Read_Line_Done:
  mov       byte [rbx+r12], 0                                   ; end the text
  mov       eax, r12d                                           ; load the count
.Read_Line_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Reads a name and shows it.
;
; @details A name that is too long is cut off.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
.main_Ask:
  lea       rcx, [Text_Ask]                                     ; load address of the line
  call      printf                                              ; show it
  lea       rcx, [Name]                                         ; load address of the room
  mov       edx, SIZE                                           ; load its size
  call      Read_Line                                           ; read the name
  mov       ebx, eax                                            ; keep the count
.main_Answer:
  lea       rcx, [Text_Hello]                                   ; load address of the line
  lea       rdx, [Name]                                         ; load address of the name
  mov       r8d, ebx                                            ; load the count
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
