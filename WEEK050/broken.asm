;
; FILE: broken.asm
;
; DESCRIPTION:
; Exercise: this program has a mistake. Find it.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen
extern VirtualAlloc                                             ; gives pages of memory
extern VirtualFree                                              ; gives pages back

global main                                                     ; let the linker see main

PAGE                          equ 4096                          ; bytes of one page
RESERVE_COMMIT                equ 0x3000                        ; take addresses and memory at once
RELEASE                       equ 0x8000                        ; give everything back
READ_WRITE                    equ 0x04                          ; reading and writing are allowed

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "%d", 10, 0                                         ; line for the answer

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Asks the system for memory.
;
; @details The memory is empty: every byte is 0.
;
; @param   ecx  how many bytes
; @retval  rax  address of the first page
;
Get_Pages:
.Get_Pages_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       edx, ecx                                            ; place 2: how many bytes
  xor       ecx, ecx                                            ; place 1: any address is good
  mov       r8d, RESERVE_COMMIT                                 ; place 3: what to do
  mov       r9d, READ_WRITE                                     ; place 4: what is allowed
  call      VirtualAlloc                                        ; ask Windows
.Get_Pages_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Gives pages back to the system.
;
; @details After that the addresses belong to nobody.
;
; @param   rcx  address of the first page
; @param   edx  how many bytes
; @retval  None
;
Free_Pages:
.Free_Pages_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  xor       edx, edx                                            ; place 2: 0 means everything
  mov       r8d, RELEASE                                        ; place 3: what to do
  call      VirtualFree                                         ; tell Windows
.Free_Pages_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Should show the number 3.
;
; @details The number lies in a page of its own.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       ecx, PAGE                                           ; load the size of one page
  call      Get_Pages                                           ; ask for it
  mov       rbx, rax                                            ; keep the address
  mov       dword [rbx], 3                                      ; store the number
  mov       rcx, rbx                                            ; load the address
  mov       edx, PAGE                                           ; load the size
  call      Free_Pages                                          ; give the page back
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, [rbx]                                          ; load the number
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
