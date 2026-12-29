;
; FILE: known.asm
;
; DESCRIPTION:
; Counts things that the engine does not know, too.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 27, 2026
; UPDATE DATE: December 27, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Line_List                                                ; all lines of the map
extern Load_Map                                                 ; loads all lists of a map
extern Place_List                                               ; all things that the map asks for
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
File_Map:
  db        "../72-items/my_map.wad", 0                         ; our map, if no other one is named
Name_Of_Map:
  db        "MAP01", 0                                          ; name of the map
Known:
  dd        0, 1, 31, 62, 11                                    ; actions of our engine
Known_End:
Known_Things:
  dd        1, 2, 3, 4, 11                                      ; starts of the players
  dd        9, 3001, 3002, 3004                                 ; enemies
  dd        2001, 2007, 2008                                    ; weapon, bullets and shells
  dd        2011, 2012, 2014, 2018                              ; health and armor
  dd        2028, 2035                                          ; lamp and barrel
Known_Things_End:
Form_Start:
  db        "starts of the player  %d", 10, 0                   ; it should be 1
Form_Exit:
  db        "exits                 %d", 10, 0                   ; at least 1
Form_Strange:
  db        "unknown actions       %d", 10, 0                   ; it should be 0
Form_Thing:
  db        "unknown things        %d", 10, 0                   ; it should be 0
Form_Fault:
  db        "This file has no MAP01.", 10, 0                    ; what is wrong

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Counts starts, exits, unknown actions and unknown things.
;
; @details The name of a WAD may follow the name of the program.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  lea       r12, [File_Map]                                     ; expect our own map
  cmp       ecx, 2                                              ; was a file named?
  jb        .main_Open                                          ; branch if not
  mov       r12, [rdx+8]                                        ; load its name
.main_Open:
  mov       rcx, r12                                            ; load the name of the file
  call      Add_Wad                                             ; load it
  lea       rcx, [Name_Of_Map]                                  ; load the name of the map
  call      Load_Map                                            ; load all lists
  test      eax, eax                                            ; did it work?
  jz        .main_Fault                                         ; branch if not
  xor       ebx, ebx                                            ; no start so far
  mov       r10, [Place_List+List.items]                        ; begin with the first thing
  mov       r11d, [Place_List+List.count]                       ; load the number of things
.main_Thing:
  cmp       dword [r10+Place.type], 1                           ; is it the start of the player?
  sete      al                                                  ; 1 if it is
  movzx     eax, al                                             ; make it 32 bits wide
  add       ebx, eax                                            ; count it
  add       r10, Place_size                                     ; go to the next thing
  dec       r11d                                                ; one less to do
  jnz       .main_Thing                                         ; repeat for all
  lea       rcx, [Form_Start]                                   ; load address of the line
  mov       edx, ebx                                            ; load the number
  call      printf                                              ; show the line
  xor       ebx, ebx                                            ; no exit so far
  xor       r12d, r12d                                          ; nothing strange so far
  mov       r10, [Line_List+List.items]                         ; begin with the first line
  mov       r11d, [Line_List+List.count]                        ; load the number of lines
.main_Line:
  mov       eax, [r10+Line.action]                              ; load its action
  cmp       eax, 11                                             ; is it the exit?
  jne       .main_Look                                          ; branch if not
  inc       ebx                                                 ; count it
.main_Look:
  lea       r8, [Known]                                         ; begin with the first action
  lea       r9, [Known_End]                                     ; load address behind the last one
.main_Compare:
  cmp       [r8], eax                                           ; is it this one?
  je        .main_Next                                          ; branch if it is
  add       r8, 4                                               ; go to the next action
  cmp       r8, r9                                              ; compare with the end
  jb        .main_Compare                                       ; repeat for all
  inc       r12d                                                ; nobody knows it
.main_Next:
  add       r10, Line_size                                      ; go to the next line
  dec       r11d                                                ; one less to do
  jnz       .main_Line                                          ; repeat for all
  lea       rcx, [Form_Exit]                                    ; load address of the line
  mov       edx, ebx                                            ; load the number
  call      printf                                              ; show the line
  lea       rcx, [Form_Strange]                                 ; load address of the line
  mov       edx, r12d                                           ; load the number
  call      printf                                              ; show the line
  xor       ebx, ebx                                            ; no unknown thing so far
  mov       r10, [Place_List+List.items]                        ; begin with the first thing
  mov       r11d, [Place_List+List.count]                       ; load the number of things
.main_Item:
  mov       eax, [r10+Place.type]                               ; load its number
  lea       r8, [Known_Things]                                  ; begin with the first known one
  lea       r9, [Known_Things_End]                              ; load address behind the last one
.main_Search:
  cmp       [r8], eax                                           ; is it this one?
  je        .main_Item_Next                                     ; branch if it is
  add       r8, 4                                               ; go to the next known one
  cmp       r8, r9                                              ; compare with the end
  jb        .main_Search                                        ; repeat for all
  inc       ebx                                                 ; nobody knows it
.main_Item_Next:
  add       r10, Place_size                                     ; go to the next thing
  dec       r11d                                                ; one less to do
  jnz       .main_Item                                          ; repeat for all
  lea       rcx, [Form_Thing]                                   ; load address of the line
  mov       edx, ebx                                            ; load the number
  call      printf                                              ; show the line
  jmp       .main_Pop_Registers                                 ; done
.main_Fault:
  lea       rcx, [Form_Fault]                                   ; load address of the text
  call      printf                                              ; say what is wrong
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
