;
; FILE: table.asm
;
; DESCRIPTION:
; A hash table with names and prices.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

PLACES                        equ 8                             ; places in the table

struc Entry                                                     ; one place of the table
.name:
  resq      1                                                   ; address of the name, or 0
.price:
  resd      1                                                   ; what belongs to the name
  alignb    8                                                   ; 4 empty bytes
endstruc

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Name_0:
  db        "red", 0                                            ; name 0
Name_1:
  db        "blue", 0                                           ; name 1
Name_2:
  db        "green", 0                                          ; name 2
Name_3:
  db        "black", 0                                          ; name 3
Name_4:
  db        "white", 0                                          ; name 4
Name_5:
  db        "gold", 0                                           ; name 5
Name_None:
  db        "pink", 0                                           ; a name that is not in the table
Names:
  dq        Name_0, Name_1, Name_2, Name_3, Name_4, Name_5      ; all names
Text:
  db        "%s: %d", 10, 0                                     ; line for one search

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Table:
  resb      PLACES*Entry_size                                   ; the table, empty at the start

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
; @brief   Searches the place of a name.
;
; @details If another name is there, it looks at the next place.
;
; @param   rcx  address of the name
; @retval  rax  address of the place
;
Find_Place:
.Find_Place_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       r12, rcx                                            ; keep the name
  call      Hash                                                ; make a number
  mov       ebx, eax                                            ; keep it
.Find_Place_Look:
  and       ebx, PLACES-1                                       ; keep it inside the table
  mov       eax, ebx                                            ; load the number of the place
  shl       eax, 4                                              ; 16 bytes for each place
  lea       r10, [Table]                                        ; load address of the table
  mov       rdx, [r10+rax+Entry.name]                           ; load the name that is there
  cmp       rdx, 0                                              ; is the place free?
  je        .Find_Place_Done                                    ; yes, stop here
  mov       rcx, r12                                            ; load our name
  call      Is_Equal                                            ; is it the same one?
  cmp       eax, 1                                              ; compare with yes
  je        .Find_Place_Done                                    ; yes, stop here
  inc       ebx                                                 ; go to the next place
  jmp       .Find_Place_Look                                    ; look again
.Find_Place_Done:
  mov       eax, ebx                                            ; load the number of the place
  shl       eax, 4                                              ; 16 bytes for each place
  lea       r10, [Table]                                        ; load address of the table
  add       rax, r10                                            ; add both
.Find_Place_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Shows the price of a name.
;
; @details -1 means that the name is not in the table.
;
; @param   rcx  address of the name
; @retval  None
;
Show_Price:
.Show_Price_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the name
  call      Find_Place                                          ; search its place
  mov       r8d, -1                                             ; expect that it is not there
  cmp       qword [rax+Entry.name], 0                           ; is the place free?
  je        .Show_Price_Show                                    ; yes, so it is not there
  mov       r8d, [rax+Entry.price]                              ; load the price
.Show_Price_Show:
  lea       rcx, [Text]                                         ; load address of the line
  mov       rdx, rbx                                            ; load the name
  call      printf                                              ; show it
.Show_Price_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Puts six names in and searches two.
;
; @details The price is 10 times the number of the name.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  xor       ebx, ebx                                            ; begin with name 0
.main_Next:
  lea       rax, [Names]                                        ; load address of the list
  mov       rcx, [rax+rbx*8]                                    ; load address of one name
  call      Find_Place                                          ; search its place
  lea       r10, [Names]                                        ; load address of the list
  mov       r10, [r10+rbx*8]                                    ; load address of the name again
  mov       [rax+Entry.name], r10                               ; store it in the table
  imul      r10d, ebx, 10                                       ; calculate the price
  mov       [rax+Entry.price], r10d                             ; store it
  inc       ebx                                                 ; go to the next name
  cmp       ebx, 6                                              ; compare with the count
  jl        .main_Next                                          ; repeat for all
.main_Search:
  lea       rcx, [Name_4]                                       ; load address of a name
  call      Show_Price                                          ; search it
  lea       rcx, [Name_None]                                    ; load address of a strange name
  call      Show_Price                                          ; search it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
