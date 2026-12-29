;
; FILE: wad.asm
;
; DESCRIPTION:
; Loads WAD files and finds their lumps.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern fclose                                                   ; closes a file
extern fopen                                                    ; opens a file
extern fread                                                    ; reads bytes from a file
extern fseek                                                    ; moves the place in a file
extern ftell                                                    ; gives the place in a file
extern malloc                                                   ; gives room on the heap

global Lumps                                                    ; table with all lumps
global Lump_Count                                               ; number of lumps in the table
global File_Size                                                ; bytes of the last file
global Load_File                                                ; loads a whole file into memory
global Pack_Name                                                ; packs a name into one number
global Add_Wad                                                  ; loads a WAD file with all lumps
global Find_Lump                                                ; finds a lump by its name

MOST_LUMPS                    equ 16384                         ; room in the table of lumps

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Read_Binary:
  db        "rb", 0                                             ; read bytes, not text

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Lumps:
  resb      MOST_LUMPS*Lump_size                                ; table with all lumps
Lump_Count:
  resd      1                                                   ; number of lumps in the table
File_Size:
  resd      1                                                   ; number of bytes

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Loads a whole file into memory.
;
; @details The number of its bytes is in File_Size.
;
; @param   rcx  name of the file
; @retval  rax  address of the bytes, or 0
;
Load_File:
.Load_File_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rdx, [Read_Binary]                                  ; load address of the mode
  call      fopen                                               ; open the file
  test      rax, rax                                            ; is it there?
  jz        .Load_File_Pop_Registers                            ; branch if not, rax is 0
  mov       rbx, rax                                            ; keep the file
  mov       rcx, rbx                                            ; load the file
  xor       edx, edx                                            ; 0 bytes from the place in r8d
  mov       r8d, 2                                              ; the end of the file
  call      fseek                                               ; go to the end
  mov       rcx, rbx                                            ; load the file
  call      ftell                                               ; which place is that?
  mov       [File_Size], eax                                    ; it is the number of bytes
  mov       rcx, rbx                                            ; load the file
  xor       edx, edx                                            ; 0 bytes from the place in r8d
  xor       r8d, r8d                                            ; the start of the file
  call      fseek                                               ; go back to the start
  mov       ecx, [File_Size]                                    ; load the number of bytes
  add       rcx, 1                                              ; malloc should never get 0
  call      malloc                                              ; get room for them
  mov       r12, rax                                            ; keep the address
  test      rax, rax                                            ; is there room?
  jz        .Load_File_Close                                    ; branch if not
  mov       rcx, r12                                            ; load address of the room
  mov       edx, 1                                              ; one byte each
  mov       r8d, [File_Size]                                    ; load the number of bytes
  mov       r9, rbx                                             ; load the file
  call      fread                                               ; read all of them
.Load_File_Close:
  mov       rcx, rbx                                            ; load the file
  call      fclose                                              ; close it
  mov       rax, r12                                            ; load the result
.Load_File_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Packs a name into one number.
;
; @details Small letters become large. After the end there are zeros.
;
; @param   rcx  address of at most eight letters
; @retval  rax  the name
;
Pack_Name:
.Pack_Name_Start:
  xor       eax, eax                                            ; an empty name
  mov       r11d, 8                                             ; a name has eight places
.Pack_Name_Next:
  movzx     r10d, byte [rcx]                                    ; load a letter
  test      r10d, r10d                                          ; is it the end?
  jz        .Pack_Name_Put                                      ; branch if it is, and stay there
  inc       rcx                                                 ; go to the next letter
  cmp       r10d, 'a'                                           ; compare with small a
  jb        .Pack_Name_Put                                      ; branch if it is before it
  cmp       r10d, 'z'                                           ; compare with small z
  ja        .Pack_Name_Put                                      ; branch if it is behind it
  sub       r10d, 32                                            ; make it a large letter
.Pack_Name_Put:
  shr       rax, 8                                              ; all letters move one byte down
  shl       r10, 56                                             ; move the letter to the top
  or        rax, r10                                            ; put it into the name
  dec       r11d                                                ; one place less to fill
  jnz       .Pack_Name_Next                                     ; repeat for all eight
  ret                                                           ; return to caller

;
; @brief   Loads a WAD file with all lumps.
;
; @details A file that lies about its size is refused.
;
; @param   rcx  name of the file
; @retval  eax  1 if it worked, else 0
;
Add_Wad:
.Add_Wad_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  push      r14                                                 ; push r14 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  call      Load_File                                           ; load all bytes
  mov       rbx, rax                                            ; keep the address
  test      rax, rax                                            ; is it there?
  jz        .Add_Wad_Bad                                        ; branch if not
  cmp       dword [File_Size], 12                               ; is there room for a header?
  jb        .Add_Wad_Bad                                        ; branch if not
  cmp       dword [rbx], 'IWAD'                                 ; is it a WAD of a whole game?
  je        .Add_Wad_Table                                      ; branch if it is
  cmp       dword [rbx], 'PWAD'                                 ; is it a WAD that adds something?
  jne       .Add_Wad_Bad                                        ; branch if it is no WAD at all
.Add_Wad_Table:
  mov       r12d, [rbx+4]                                       ; number of lumps
  mov       r13d, [rbx+8]                                       ; place of the directory
  mov       eax, r12d                                           ; copy the number
  add       eax, [Lump_Count]                                   ; all lumps together
  cmp       eax, MOST_LUMPS                                     ; compare with the room
  ja        .Add_Wad_Bad                                        ; branch if there are too many
  cmp       r12d, MOST_LUMPS                                    ; compare the number itself
  ja        .Add_Wad_Bad                                        ; branch if it makes no sense
  mov       eax, r12d                                           ; copy the number
  shl       rax, 4                                              ; 16 bytes for each
  add       rax, r13                                            ; end of the directory
  mov       r10d, [File_Size]                                   ; load the size of the file
  cmp       rax, r10                                            ; does the directory fit in?
  ja        .Add_Wad_Bad                                        ; branch if not
  add       r13, rbx                                            ; address of the directory
.Add_Wad_Next:
  test      r12d, r12d                                          ; are there more lumps?
  jz        .Add_Wad_Good                                       ; branch if not
  mov       eax, [r13]                                          ; place of the lump
  mov       r10d, [r13+4]                                       ; its size
  add       r10, rax                                            ; its end
  mov       r11d, [File_Size]                                   ; load the size of the file
  cmp       r10, r11                                            ; does it fit in?
  ja        .Add_Wad_Bad                                        ; branch if not
  imul      r14d, [Lump_Count], Lump_size                       ; bytes before the next entry
  lea       r10, [Lumps]                                        ; load address of the table
  add       r14, r10                                            ; address of the next entry
  add       rax, rbx                                            ; address of the bytes
  mov       [r14+Lump.address], rax                             ; store it
  mov       eax, [r13+4]                                        ; load the size
  mov       [r14+Lump.size], eax                                ; store it
  lea       rcx, [r13+8]                                        ; load address of the name
  call      Pack_Name                                           ; make it one number
  mov       [r14+Lump.name], rax                                ; store it
  inc       dword [Lump_Count]                                  ; one more lump
  add       r13, 16                                             ; go to the next one
  dec       r12d                                                ; one less to do
  jmp       .Add_Wad_Next                                       ; repeat
.Add_Wad_Good:
  mov       eax, 1                                              ; it worked
  jmp       .Add_Wad_Pop_Registers                              ; done
.Add_Wad_Bad:
  xor       eax, eax                                            ; it did not work
.Add_Wad_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r14                                                 ; pop r14 from the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Finds a lump by its name.
;
; @details It searches from the end, so the file loaded last wins.
;
; @param   rcx  name, packed into one number
; @retval  rax  address of its entry, or 0
;
Find_Lump:
.Find_Lump_Start:
  mov       r10d, [Lump_Count]                                  ; load the number of lumps
  imul      rax, r10, Lump_size                                 ; bytes of the table
  lea       r11, [Lumps]                                        ; load its address
  add       rax, r11                                            ; address behind the last one
.Find_Lump_Next:
  sub       rax, Lump_size                                      ; go one entry back
  cmp       rax, r11                                            ; compare with the first one
  jb        .Find_Lump_None                                     ; branch if we are before it
  cmp       [rax+Lump.name], rcx                                ; is it this name?
  jne       .Find_Lump_Next                                     ; repeat if not
  ret                                                           ; return to caller
.Find_Lump_None:
  xor       eax, eax                                            ; there is no such lump
  ret                                                           ; return to caller
