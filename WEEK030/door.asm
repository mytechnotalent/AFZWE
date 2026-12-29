;
; FILE: door.asm
;
; DESCRIPTION:
; A door that asks three questions.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

HAS_KEY                       equ 1                             ; 1 if the player has the key
IS_NEAR                       equ 0                             ; 1 if the player is near
LEVER                         equ 1                             ; 1 if the lever was pulled

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Open:
  db        "The door opens.", 10, 0                            ; line for yes
Text_Closed:
  db        "The door stays closed.", 10, 0                     ; line for no

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Opens if (key and near) or lever.
;
; @details Each question can end the search at once.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
.main_Lever:
  mov       eax, LEVER                                          ; load the first bit
  cmp       eax, 0                                              ; was the lever pulled?
  jne       .main_Open                                          ; yes, that is enough
.main_Key:
  mov       eax, HAS_KEY                                        ; load the second bit
  cmp       eax, 0                                              ; is there a key?
  je        .main_Closed                                        ; no, it can't open
.main_Near:
  mov       eax, IS_NEAR                                        ; load the third bit
  cmp       eax, 0                                              ; is the player near?
  je        .main_Closed                                        ; no, it can't open
.main_Open:
  lea       rcx, [Text_Open]                                    ; load address of the good line
  jmp       .main_Show                                          ; skip the other part
.main_Closed:
  lea       rcx, [Text_Closed]                                  ; load address of the bad line
.main_Show:
  call      printf                                              ; show the chosen line
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
