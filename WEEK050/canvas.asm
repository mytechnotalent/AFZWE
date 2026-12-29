;
; FILE: canvas.asm
;
; DESCRIPTION:
; Solution: a picture made of letters in its own page.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern puts                                                     ; writes one line of text
extern VirtualAlloc                                             ; gives pages of memory

global main                                                     ; let the linker see main

PAGE                          equ 4096                          ; bytes of one page
RESERVE_COMMIT                equ 0x3000                        ; take addresses and memory at once
READ_WRITE                    equ 0x04                          ; reading and writing are allowed
WIDTH                         equ 9                             ; places in a row, and its end
HEIGHT                        equ 4                             ; rows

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
; @brief   Draws a box into the page and shows it.
;
; @details The empty page is the paper.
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
  xor       r10d, r10d                                          ; begin at place 0
.main_Paper:
  mov       byte [rbx+r10], '.'                                 ; draw one empty place
  inc       r10d                                                ; go to the next place
  cmp       r10d, WIDTH*HEIGHT                                  ; compare with the whole picture
  jl        .main_Paper                                         ; repeat for all
.main_Ends:
  mov       r10d, WIDTH-1                                       ; begin with the end of row 0
.main_End:
  mov       byte [rbx+r10], 10                                  ; end the row
  add       r10d, WIDTH                                         ; go to the next row
  cmp       r10d, WIDTH*HEIGHT                                  ; compare with the whole picture
  jl        .main_End                                           ; repeat for all rows
.main_Box:
  mov       byte [rbx+WIDTH*1+3], '#'                           ; column 3, row 1
  mov       byte [rbx+WIDTH*1+4], '#'                           ; column 4, row 1
  mov       byte [rbx+WIDTH*2+3], '#'                           ; column 3, row 2
  mov       byte [rbx+WIDTH*2+4], '#'                           ; column 4, row 2
.main_Show:
  mov       rcx, rbx                                            ; load address of the picture
  call      puts                                                ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
