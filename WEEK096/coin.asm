;
; FILE: coin.asm
;
; DESCRIPTION:
; Makes the sound of a coin.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 27, 2026
; UPDATE DATE: December 27, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Close_Screen                                             ; closes the window
extern DrawText                                                 ; draws text
extern InitAudioDevice                                          ; opens the sound card
extern IsKeyPressed                                             ; asks if a key was just pressed
extern LoadSoundFromWave                                        ; makes a sound from numbers
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern PlaySound                                                ; plays a sound
extern Show_Picture                                             ; shows the finished picture
extern Sine                                                     ; calculates the sine of an angle
extern Sound_Wave                                               ; samples as raylib wants them

global main                                                     ; let the linker see main

RATE                          equ 11025                         ; samples in one second
FIRST                         equ 2000                          ; samples of the deep tone

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Coin", 0                                           ; title of the window
Middle:
  dd        128.0                                               ; silence
Loud:
  dd        100.0                                               ; how far the wave goes up
Turn_Deep:
  dd        14.367                                              ; degrees for the deep tone
Turn_High:
  dd        21.5505                                             ; one and a half times as many
Text:
  db        "PRESS SPACE", 0                                    ; what to do

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
  alignb    8                                                   ; begin at a multiple of 8
Tone:
  resb      40                                                  ; the sound of raylib
Samples:
  resb      RATE                                                ; one second of samples

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Plays a coin when the space bar is pressed.
;
; @details First a deep tone, then one that is one and a half times as high.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 48                                             ; reserve space on the stack
  lea       rcx, [Title]                                        ; load address of the title
  call      Open_Screen                                         ; open the window
  call      InitAudioDevice                                     ; open the sound card
  xor       ebx, ebx                                            ; begin with the first sample
.main_Sample:
  cvtsi2ss  xmm0, ebx                                           ; load its number
  movss     xmm1, [Turn_Deep]                                   ; expect the deep tone
  cmp       ebx, FIRST                                          ; is it still the deep one?
  jb        .main_Turn                                          ; yes, go on
  movss     xmm1, [Turn_High]                                   ; no, take the high one
.main_Turn:
  mulss     xmm0, xmm1                                          ; the angle of this sample
  call      Sine                                                ; a number from -1 to 1
  mulss     xmm0, [Loud]                                        ; as a loudness
  addss     xmm0, [Middle]                                      ; around silence
  cvttss2si eax, xmm0                                           ; one whole number
  lea       r10, [Samples]                                      ; load address of the room
  mov       [r10+rbx], al                                       ; store the sample
  inc       ebx                                                 ; go to the next one
  cmp       ebx, RATE                                           ; compare with one second
  jb        .main_Sample                                        ; repeat for all
  mov       dword [Sound_Wave], RATE                            ; number of samples
  mov       dword [Sound_Wave+4], RATE                          ; samples in one second
  mov       dword [Sound_Wave+8], 8                             ; one byte for each sample
  mov       dword [Sound_Wave+12], 1                            ; one loudspeaker
  lea       rax, [Samples]                                      ; load address of the samples
  mov       [Sound_Wave+16], rax                                ; store it
  lea       rcx, [Tone]                                         ; here the 40 bytes should go
  lea       rdx, [Sound_Wave]                                   ; Windows wants the address
  call      LoadSoundFromWave                                   ; make a sound of it
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  mov       ecx, ' '                                            ; load the key
  call      IsKeyPressed                                        ; was it just pressed?
  test      al, al                                              ; is the answer no?
  jz        .main_Text                                          ; branch if it is
  sub       rsp, 80                                             ; also room for the copy
  movups    xmm0, [Tone]                                        ; load the first 16 bytes
  movups    [rsp+32], xmm0                                      ; Windows wants a copy's address
  movups    xmm0, [Tone+16]                                     ; load the next 16 bytes
  movups    [rsp+48], xmm0                                      ; copy them
  mov       rax, [Tone+32]                                      ; load the last 8 bytes
  mov       [rsp+64], rax                                       ; copy them
  lea       rcx, [rsp+32]                                       ; load address of the copy
  call      PlaySound                                           ; play it
  add       rsp, 80                                             ; release the room
.main_Text:
  lea       rcx, [Text]                                         ; load address of the text
  mov       edx, 230                                            ; load X
  mov       r8d, 185                                            ; load Y
  mov       r9d, 24                                             ; load the size
  mov       dword [rsp+32], GREEN                               ; load the color
  call      DrawText                                            ; draw the text
  call      Show_Picture                                        ; show it
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      Close_Screen                                        ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 48                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
