;
; FILE: readonly.asm
;
; DESCRIPTION:
; Writes into a page that may only be read.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen
extern VirtualAlloc                                             ; gives pages of memory
extern VirtualProtect                                           ; changes what is allowed

global main                                                     ; let the linker see main

PAGE                          equ 4096                          ; bytes of one page
RESERVE_COMMIT                equ 0x3000                        ; take addresses and memory at once
READ_ONLY                     equ 0x02                          ; only reading is allowed
READ_WRITE                    equ 0x04                          ; reading and writing are allowed

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "The number is %d.", 10, 0                          ; line that never appears

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Old_Rights:
  resd      1                                                   ; what was allowed before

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
; @brief   Changes what is allowed with one page.
;
; @details From now on the processor checks every access.
;
; @param   rcx  address of the page
; @param   edx  what is allowed
; @retval  None
;
Set_Rights:
.Set_Rights_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       r8d, edx                                            ; place 3: what is allowed
  mov       edx, PAGE                                           ; place 2: how many bytes
  lea       r9, [Old_Rights]                                    ; place 4: room for the old rights
  call      VirtualProtect                                      ; tell Windows
.Set_Rights_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Crashes on purpose.
;
; @details Reading works, writing does not.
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
  mov       dword [rbx], 7                                      ; this is allowed
  mov       rcx, rbx                                            ; load the address
  mov       edx, READ_ONLY                                      ; only reading from now on
  call      Set_Rights                                          ; change the page
  mov       eax, [rbx]                                          ; reading is allowed
  mov       dword [rbx], 8                                      ; this is not allowed
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, [rbx]                                          ; load the number
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
