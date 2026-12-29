# Week 96: Sound and Music: Numbers That You Can Hear

***

**LEGAL DISCLAIMER:**
The information, tools, and code provided in this repository and course are strictly for educational, research, and defensive purposes only.

You are explicitly prohibited from using any materials contained herein to access, test, modify, or exploit any device, network, or system that you do not own 100% or for which you do not have explicit, documented, and legally binding authorization to interact with.

By using this repository and course, you acknowledge and agree that:

1. Any illegal, unauthorized, or malicious use of this information is solely your responsibility.
2. The author(s) and contributor(s) of this repository and course shall not be held liable for any damages, legal repercussions, criminal charges, or unauthorized actions resulting from the use, misuse, or abuse of the contents herein.
3. You will comply with all applicable local, state, national, and international laws regarding cybersecurity and computer fraud.

**IF YOU DO NOT AGREE WITH THESE TERMS, DO NOT USE THIS REPOSITORY AND COURSE.**

***

## What You'll Learn This Week

By the end of this tutorial, you will be able to:

- Explain how a sound becomes a list of numbers
- Read a sound from a WAD
- Make a tone out of a sine
- Play music without waiting for it

This week belongs to **Chapter 67: Sound and music** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf).

## Review from Week 95

Last week was about *Health, Damage and the End of a Level*. You should be able to explain these sentences in your own words:

- Taking is a question of distance
- Do not take what you cannot use
- Letters are pictures too
- Red glass over the picture shows pain
- Two calls are enough for the whole game: one step, one picture

---

Close your eyes. A door opens behind you. You know it at once, and you turn around. Sound tells you things that the picture can’t show. It is the last part of our engine, and one of the shortest.

---

## Part 1: What is a sound?

A loudspeaker is a piece of paper that moves forward and back. It pushes the air. The air pushes the skin in your ear, and you hear something. If the paper swings 440 times per second, you hear the tone A.

So a sound is only this: **where is the paper at which moment?** We measure it many thousand times per second. Each number is a sample, and their number per second is the sample rate:

![Figure](img/WEEK096-FIG01.svg)

*The line is the sound, the points are the samples.*

Doom uses one byte for each sample. **128 is silence**, the paper stands in the middle. 255 is far forward, 0 is far back.

A CD has 44,100 samples per second with two bytes each. Doom needed less: 11,025 with one byte each. That is a bit rough, but it saves seven eighths of the memory. The sounds of Freedoom use both this rate and the double one:

**`WEEK096/list.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern printf                                                   ; writes text on the screen
extern Read_Sound                                               ; reads the samples of a sound
extern Sound_Wave                                               ; samples as raylib wants them

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; colors, things and sounds
Form:
  db        "%.8s  %5d per second  %6d samples", 10, 0          ; one line
  align     8                                                   ; begin at a multiple of 8
Names:
  dq        "DSPISTOL", "DSSHOTGN", "DSDOROPN", "DSITEMUP"      ; names
Names_End:

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Reads four sounds without playing them.
;
; @details A name with eight letters has no 0 at the end, so %.8s.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  lea       rcx, [File_Base]                                    ; load the name of the file
  call      Add_Wad                                             ; load it
  lea       rbx, [Names]                                        ; begin with the first name
.main_Next:
  mov       rcx, [rbx]                                          ; load the name
  call      Read_Sound                                          ; read the lump
  test      eax, eax                                            ; did it work?
  jz        .main_Skip                                          ; branch if not
  lea       rcx, [Form]                                         ; load address of the form
  mov       rdx, rbx                                            ; load address of the name
  mov       r8d, [Sound_Wave+4]                                 ; load the samples per second
  mov       r9d, [Sound_Wave]                                   ; load the number of samples
  call      printf                                              ; write the line
.main_Skip:
  add       rbx, 8                                              ; go to the next name
  lea       rax, [Names_End]                                    ; load address behind the last one
  cmp       rbx, rax                                            ; compare both
  jb        .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```powershell
PS> ..\engine\build.ps1 list
Built: list.exe
PS> .\list.exe
DSPISTOL  22050 per second   11026 samples
DSSHOTGN  11025 per second   11191 samples
DSDOROPN  22050 per second   36371 samples
DSITEMUP  11025 per second    2205 samples
```

> **Stop and predict**
>
> `DSPISTOL` has 11,026 samples and a rate of 22,050. How long is the sound? How long is the sound of the door?

Samples divided by rate: half a second, and 1.65 seconds for the door.

---

## Part 2: A sound in a WAD

Eight bytes come first, then the samples:

| **Place** | **Size** | **Meaning**        |
| --------- | -------- | ------------------ |
| 0         | 2        | the kind, always 3 |
| 2         | 2        | samples per second |
| 4         | 4        | number of samples  |
| 8         |          | the samples        |

`Read_Sound` finds the lump and checks everything: is the kind right? Does the lump really hold so many samples? Never trust a number from a file, you know that from chapter 54.

![scope](scope.png)

*The shot of the pistol. It begins wild and loud, and then it gets quieter.*

---

## Part 3: Large values by value

raylib wants its sound as a struct with 40 bytes, **not** its address but the struct itself. How do you hand over 40 bytes? They don’t fit into a register.

Windows has a clear rule: the caller makes a **copy**, and gives the address of the copy. So the function may change it as it likes, and our own one stays as it was:

**`engine/sound.asm`**

```nasm
.Play_Sound_Push_Registers:
  sub       rsp, 72                                             ; reserve space on the stack
  imul      ecx, ecx, 40                                        ; bytes before this sound
  lea       r10, [Sounds]                                       ; load address of the table
  add       rcx, r10                                            ; address of this sound
  cmp       qword [rcx], 0                                      ; is it there?
  je        .Play_Sound_Pop_Registers                           ; branch if not
  movups    xmm0, [rcx]                                         ; load the first 16 bytes
  movups    [rsp+32], xmm0                                      ; Windows wants a copy's address
  movups    xmm0, [rcx+16]                                      ; load the next 16 bytes
  movups    [rsp+48], xmm0                                      ; copy them
  mov       rax, [rcx+32]                                       ; load the last 8 bytes
  mov       [rsp+64], rax                                       ; copy them
  lea       rcx, [rsp+32]                                       ; load address of the copy
  call      PlaySound                                           ; play it
```

---

## Part 4: Ask, don’t play

Who plays the sound of a door? `door.asm` doesn’t call `Play_Sound`. It only sets a bit in `Sounds_Wanted`:

**`engine/door.asm`**

```nasm
  or        dword [Sounds_Wanted], 1 << SOUND_DOOR              ; ask for a sound
  mov       dword [r13+Mover.home], SINK                        ; and then down again
```

Once in each picture, `Step_Sounds` looks at all bits, plays what was asked for, and sets them back to 0. This has three advantages:

- The door needs to know nothing about sound cards.
- If five soldiers shoot in the same picture, the sound is played only once. Five equal sounds would just be terribly loud.
- Programs without sound work, too. That is why all lessons since chapter 62 could run without `sound.asm` doing anything.

This way of giving orders is called an event. The one who asks and the one who acts don’t know each other.

---

## Part 5: Music

A song of three minutes would need 30 megabytes as samples. So it is stored as an MP3 file, which is ten times smaller. raylib unpacks it, but only a small piece at a time, just before it is needed. This is a stream.

`UpdateMusicStream` must be called in every picture. It fills the next piece into a ring buffer, and the sound card empties it at the other end. If the game stands still for too long, the buffer runs dry, and the music stutters.

No music comes with this book. Put a file of your own next to the WADs, with the name `music.mp3`. If there is none, the game is just quiet: `Load_Song` asks first whether the file is there.

---

## Part 6: The code of this lesson

**`engine/sound.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern FileExists                                               ; asks if a file is there
extern Find_Lump                                                ; finds a lump by its name
extern InitAudioDevice                                          ; opens the sound card
extern LoadMusicStream                                          ; opens a music file
extern LoadSoundFromWave                                        ; makes a sound from numbers
extern PlayMusicStream                                          ; starts the music
extern PlaySound                                                ; plays a sound
extern SetMusicVolume                                           ; sets how loud the music is
extern Sounds_Wanted                                            ; sounds that somebody asked for
extern UpdateMusicStream                                        ; fills the next piece of music

global Sound_Wave                                               ; samples as raylib wants them
global Read_Sound                                               ; reads the samples of a sound
global Load_Sounds                                              ; loads all sounds
global Play_Sound                                               ; plays a sound
global Load_Song                                                ; opens the music and starts it
global Step_Sounds                                              ; plays what was asked for

SOUND_COUNT                   equ 10                            ; number of sounds

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
  align     8                                                   ; begin at a multiple of 8
Sound_Names:
  dq        "DSPISTOL"                                          ; a shot of the pistol
  dq        "DSSHOTGN"                                          ; a shot of the shotgun
  dq        "DSDOROPN"                                          ; a door opens
  dq        "DSPSTART"                                          ; a lift moves
  dq        "DSITEMUP"                                          ; the player takes an item
  dq        "DSPLPAIN"                                          ; the player is hurt
  dq        "DSPOPAIN"                                          ; an enemy is hurt
  dq        "DSPODTH1"                                          ; an enemy falls
  dq        "DSSWTCHN"                                          ; a switch clicks
  dq        "DSCLAW"                                            ; an enemy bites
Music_Volume:
  dd        0.35                                                ; quieter than the sounds

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
  alignb    8                                                   ; begin at a multiple of 8
Sounds:
  resb      SOUND_COUNT*40                                      ; raylib needs 40 bytes for each
Sound_Wave:
  resq      3                                                   ; count, rate, bits and address
Song:
  resb      64                                                  ; the music of raylib
Song_There:
  resd      1                                                   ; 1 if there is music

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Reads the samples of a sound.
;
; @details Eight bytes come first: kind, rate and number of samples.
;
; @param   rcx  name, packed
; @retval  eax  1 if it worked, else 0
;
Read_Sound:
.Read_Sound_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  call      Find_Lump                                           ; find the lump
  test      rax, rax                                            ; is it there?
  jz        .Read_Sound_Pop_Registers                           ; branch if not, eax is 0
  cmp       dword [rax+Lump.size], 8                            ; is there a header?
  jb        .Read_Sound_Bad                                     ; branch if not
  mov       r11d, [rax+Lump.size]                               ; load the size
  mov       r10, [rax+Lump.address]                             ; load the address
  cmp       word [r10], 3                                       ; is it the kind that we know?
  jne       .Read_Sound_Bad                                     ; branch if not
  mov       eax, [r10+4]                                        ; load the number of samples
  sub       r11d, 8                                             ; so many bytes follow
  cmp       eax, r11d                                           ; does the number fit?
  ja        .Read_Sound_Bad                                     ; branch if not
  mov       [Sound_Wave], eax                                   ; number of samples
  movzx     eax, word [r10+2]                                   ; load the samples per second
  mov       [Sound_Wave+4], eax                                 ; store them
  mov       dword [Sound_Wave+8], 8                             ; one byte for each sample
  mov       dword [Sound_Wave+12], 1                            ; one loudspeaker
  add       r10, 8                                              ; the samples follow
  mov       [Sound_Wave+16], r10                                ; store their address
  mov       eax, 1                                              ; it worked
  jmp       .Read_Sound_Pop_Registers                           ; done
.Read_Sound_Bad:
  xor       eax, eax                                            ; it did not work
.Read_Sound_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Loads all sounds.
;
; @details A sound that is missing just stays quiet.
;
; @param   None
; @retval  None
;
Load_Sounds:
.Load_Sounds_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  call      InitAudioDevice                                     ; open the sound card
  xor       r12d, r12d                                          ; begin with sound 0
  lea       rbx, [Sounds]                                       ; load address of the table
.Load_Sounds_Next:
  lea       r10, [Sound_Names]                                  ; load address of the names
  mov       rcx, [r10+r12*8]                                    ; load the name
  call      Read_Sound                                          ; read the lump
  test      eax, eax                                            ; did it work?
  jz        .Load_Sounds_Skip                                   ; branch if not
  mov       rcx, rbx                                            ; here the 40 bytes should go
  lea       rdx, [Sound_Wave]                                   ; Windows wants the address
  call      LoadSoundFromWave                                   ; make a sound of it
.Load_Sounds_Skip:
  add       rbx, 40                                             ; go to the next sound
  inc       r12d                                                ; count it
  cmp       r12d, SOUND_COUNT                                   ; compare with their number
  jb        .Load_Sounds_Next                                   ; repeat for all
.Load_Sounds_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Plays a sound.
;
; @details It doesn't wait. The sound card works beside us.
;
; @param   ecx  number of the sound
; @retval  None
;
Play_Sound:
.Play_Sound_Push_Registers:
  sub       rsp, 72                                             ; reserve space on the stack
  imul      ecx, ecx, 40                                        ; bytes before this sound
  lea       r10, [Sounds]                                       ; load address of the table
  add       rcx, r10                                            ; address of this sound
  cmp       qword [rcx], 0                                      ; is it there?
  je        .Play_Sound_Pop_Registers                           ; branch if not
  movups    xmm0, [rcx]                                         ; load the first 16 bytes
  movups    [rsp+32], xmm0                                      ; Windows wants a copy's address
  movups    xmm0, [rcx+16]                                      ; load the next 16 bytes
  movups    [rsp+48], xmm0                                      ; copy them
  mov       rax, [rcx+32]                                       ; load the last 8 bytes
  mov       [rsp+64], rax                                       ; copy them
  lea       rcx, [rsp+32]                                       ; load address of the copy
  call      PlaySound                                           ; play it
.Play_Sound_Pop_Registers:
  add       rsp, 72                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Opens the music and starts it.
;
; @details Without the file the game is just quiet.
;
; @param   rcx  name of the file
; @retval  None
;
Load_Song:
.Load_Song_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 96                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the name
  call      FileExists                                          ; is the file there?
  test      al, al                                              ; is the answer no?
  jz        .Load_Song_Pop_Registers                            ; branch if it is
  lea       rcx, [Song]                                         ; here the 56 bytes should go
  mov       rdx, rbx                                            ; load the name
  call      LoadMusicStream                                     ; open it
  mov       dword [Song_There], 1                               ; there is music now
  call      Copy_Song                                           ; raylib wants a copy
  call      PlayMusicStream                                     ; start it
  call      Copy_Song                                           ; raylib wants a copy
  movss     xmm1, [Music_Volume]                                ; load how loud it is
  call      SetMusicVolume                                      ; set it
.Load_Song_Pop_Registers:
  add       rsp, 96                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Plays what was asked for.
;
; @details One bit stands for one sound. The music gets its next piece.
;
; @param   None
; @retval  None
;
Step_Sounds:
.Step_Sounds_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 96                                             ; reserve space on the stack
  xor       ebx, ebx                                            ; begin with sound 0
.Step_Sounds_Next:
  bt        [Sounds_Wanted], ebx                                ; was it asked for?
  jnc       .Step_Sounds_Skip                                   ; branch if not
  mov       ecx, ebx                                            ; load the number
  call      Play_Sound                                          ; play it
.Step_Sounds_Skip:
  inc       ebx                                                 ; go to the next sound
  cmp       ebx, SOUND_COUNT                                    ; compare with their number
  jb        .Step_Sounds_Next                                   ; repeat for all
  mov       dword [Sounds_Wanted], 0                            ; all were played
  cmp       dword [Song_There], 0                               ; is there music?
  je        .Step_Sounds_Pop_Registers                          ; branch if not
  call      Copy_Song                                           ; raylib wants a copy
  call      UpdateMusicStream                                   ; give it the next piece
.Step_Sounds_Pop_Registers:
  add       rsp, 96                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Copies the music to the stack of its caller.
;
; @details The return address lies between, so 8 bytes more.
;
; @param   None
; @retval  rcx  address of the copy
;
Copy_Song:
.Copy_Song_Start:
  lea       rcx, [rsp+8+32]                                     ; behind the shadow space
  movups    xmm0, [Song]                                        ; load 16 bytes
  movups    [rcx], xmm0                                         ; copy them
  movups    xmm0, [Song+16]                                     ; load 16 bytes
  movups    [rcx+16], xmm0                                      ; copy them
  movups    xmm0, [Song+32]                                     ; load 16 bytes
  movups    [rcx+32], xmm0                                      ; copy them
  mov       rax, [Song+48]                                      ; load the last 8 bytes
  mov       [rcx+48], rax                                       ; copy them
  ret                                                           ; return to caller
```

The game has only three more calls than in the last chapter:

**`WEEK096/game.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Close_Screen                                             ; closes the window
extern DisableCursor                                            ; hides the mouse pointer
extern Draw_Level_Now                                           ; draws the whole level
extern Health                                                   ; health of the player
extern IsKeyPressed                                             ; asks if a key was just pressed
extern Level_Done                                               ; says if the level is finished
extern Load_Colors                                              ; loads the 256 colors of the game
extern Load_Light                                               ; builds our shader
extern Load_Screen                                              ; loads numbers and letters
extern Load_Song                                                ; opens the music and starts it
extern Load_Sounds                                              ; loads all sounds
extern Load_Weapons                                             ; loads the pictures of all weapons
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern printf                                                   ; writes text on the screen
extern Show_Picture                                             ; shows the finished picture
extern Start_Level                                              ; loads a map and begins it
extern Step_Level                                               ; runs the whole level
extern Step_Sounds                                              ; plays what was asked for

global main                                                     ; let the linker see main

KEY_ENTER                     equ 257                           ; number of the key

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "My engine", 0                                      ; title of the window
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; colors, things and sounds
File_Pictures:
  db        "../wads/otex.wad", 0                               ; pictures for walls and floors
File_Map:
  db        "../wads/book.wad", 0                               ; our map, if no other one is named
Name_Of_Map:
  db        "MAP01", 0                                          ; name of the map
File_Song:
  db        "../wads/music.mp3", 0                              ; your own music, if you like
Text_Fault:
  db        "A WAD file or the map is missing.", 10, 0          ; what is wrong

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Plays a map from Ultimate Doom Builder.
;
; @details There is no word about any level in the whole engine.
;
; @param   ecx  number of words in the command
; @param   rdx  address of their addresses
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
  lea       rcx, [Title]                                        ; load the title
  call      Open_Screen                                         ; open the window
  call      DisableCursor                                       ; the mouse turns the player
  lea       rcx, [File_Base]                                    ; load the name of the file
  call      Add_Wad                                             ; colors, things and sounds
  mov       ebx, eax                                            ; keep if it worked
  lea       rcx, [File_Pictures]                                ; load the name of the file
  call      Add_Wad                                             ; pictures for walls and floors
  and       ebx, eax                                            ; both must work
  mov       rcx, r12                                            ; load the name of the file
  call      Add_Wad                                             ; the map
  and       ebx, eax                                            ; all three must work
  jz        .main_Fault                                         ; branch if one didn't
  call      Load_Colors                                         ; load the colors
  call      Load_Light                                          ; build the shader
  call      Load_Weapons                                        ; load the weapons
  call      Load_Screen                                         ; load numbers and letters
  call      Load_Sounds                                         ; load the sounds
  lea       rcx, [File_Song]                                    ; load the name of the file
  call      Load_Song                                           ; start the music
  lea       rcx, [Name_Of_Map]                                  ; load the name
  call      Start_Level                                         ; load the map
  test      eax, eax                                            ; did it work?
  jz        .main_Fault                                         ; branch if not
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  call      Step_Level                                          ; first one step of the world
  call      Step_Sounds                                         ; then what is heard
  call      Draw_Level_Now                                      ; then one picture of it
  call      Show_Picture                                        ; show it
  mov       ecx, KEY_ENTER                                      ; load the key
  call      IsKeyPressed                                        ; was it just pressed?
  test      al, al                                              ; is the answer no?
  jz        .main_Next                                          ; next picture
  mov       eax, [Health]                                       ; load the health
  test      eax, eax                                            ; is the player dead?
  jz        .main_Again                                         ; branch if so
  cmp       dword [Level_Done], 0                               ; or is the level finished?
  je        .main_Next                                          ; if not, just go on
.main_Again:
  lea       rcx, [Name_Of_Map]                                  ; load the name
  call      Start_Level                                         ; begin it again
  jmp       .main_Next                                          ; next picture
.main_Fault:
  lea       rcx, [Text_Fault]                                   ; load the text
  call      printf                                              ; say what is wrong
.main_Close:
  call      Close_Screen                                        ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

**Your engine is complete.** 19 parts, nearly 8,000 lines, and you know each of them.

> **Try it**
>
> 1. Play the level again, now with sound.
> 2. Change `Music_Volume`, if you have added a song.
> 3. Swap two names in `Sound_Names`. What does the pistol say now?

---

## Part 7: Common mistakes

- **It crackles.** Silence was taken for 0 and not for 128, or a sample has two bytes and you read only one.
- **It sounds like a chipmunk.** The rate is wrong. If a sound with 11,025 samples per second is played at 22,050, it is twice as quick and one octave too high.
- **The sound comes 60 times per second.** The bits weren’t set back.
- **The program waits until the sound is over.** Then nothing moves for so long. A sound must run beside the game.

See every line of the programs of this chapter at work in [WEEK096a.md](WEEK096a.md).

---

## Part 8: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Calculate

How many bytes does one second need **a)** in Doom (11,025, one byte), **b)** on a CD (44,100, two bytes, two channels)? How many seconds of Doom sound fit into 4 megabytes?

### 2. Read samples

A sound has the samples 128, 200, 255, 200, 128, 56, 1, 56, and then it begins again. What does the wave look like? How many waves are there per second at a rate of 11,025? Is it a high or a deep tone?

### 3. The angle of a tone

The tone A swings 440 times per second. How many degrees lie between two samples at a rate of 11,025? One wave has 360 degrees.

### 4. Be the repair shop

`broken.asm` shows the shot of the pistol, but the line hangs far above the middle. Which number was forgotten?

![broken](broken.png)

![fixed](fixed.png)

*Too high, and right.*

### 5. Sound list

Write `list.asm`. It shows the rate and the number of samples of four sounds, without a window and without playing anything. The names in the WAD have no 0 at the end. How do you tell `printf` to print at most eight letters?

### 6. Sound board

Write `board.asm`. The keys 1 to 9 play the sounds 0 to 8. You need only `Sounds_Wanted`, `Step_Sounds` and one loop.

### 7. Your own tone

Write `tone.asm`. Fill a room with 11,025 samples of a sine and play them when the space bar is pressed. Then make 880 waves per second out of it. Then mix two tones: add both and divide by 2.

### 8. For the game

Make sounds that nobody else has! Change `tone.asm`: **a)** `laser.asm`, the angle from sample to sample gets smaller and smaller. **b)** `hit.asm`, random numbers that get quieter. **c)** `coin.asm`, first a deep tone, then a higher one. Write down for each what you change in the loop.

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 9: Review

1. What is a sample?
2. Which number means silence?
3. How long is a sound with 5,512 samples at a rate of 11,025?
4. Why does the door only set a bit?
5. What is a stream?
6. How is a struct with 40 bytes handed over?
7. *Chapter 45:* Who runs while a sound is playing?
8. *Chapter 51:* Which values does a sine have?
9. *Chapter 66:* Why are step and picture separate?

---

## Part 10: The Programs of This Week

All programs of this chapter lie in the folder `WEEK096`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK096
```

| Program | What it does |
| --- | --- |
| [board.asm](board.asm) | Solution: each number key plays one sound. *(solution of an exercise)* |
| [broken.asm](broken.asm) | A program with a mistake: silence lies too high. |
| [coin.asm](coin.asm) | Makes the sound of a coin. *(solution of an exercise)* |
| [fixed.asm](fixed.asm) | Solution: 128 is silence, so take it away first. *(solution of an exercise)* |
| [game.asm](game.asm) | The whole game, with sound. Name a WAD to play your own map. |
| [hit.asm](hit.asm) | Makes the sound of a hit. *(solution of an exercise)* |
| [laser.asm](laser.asm) | Makes the sound of a laser. *(solution of an exercise)* |
| [list.asm](list.asm) | Solution: tells rate and length of all sounds of the game. |
| [scope.asm](scope.asm) | Shows a sound of the game as a picture. |
| [tone.asm](tone.asm) | Solution: makes a tone out of nothing but a sine. *(solution of an exercise)* |

A program with the 3D engine is built by the script of the engine:

```powershell
PS> ..\engine\build.ps1 board
PS> .\board.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK096a.md](WEEK096a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [67-sound.pdf](../textbook/steps/67-sound.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. A sound is a list of heights.
2. The sample rate says how many heights there are in one second.
3. A tone is a sine.
4. Things ask for a sound, one place plays it.
5. Music is read in small pieces while the game goes on.

---

## Glossary

|                 |                                                              |
| --------------- | ------------------------------------------------------------ |
| **sample**      | One measured value of a sound.                               |
| **sample rate** | How many samples there are in one second.                    |
| **event**       | A message that something has happened. Somebody else deals with it. |
| **stream**      | Data that are read and used piece by piece.                  |

---

## Additional Resources

- [Slides of this week](WEEK096-SLIDES.pdf)
- [Every step in GDB](WEEK096a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/67-sound.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 95](../WEEK095/WEEK095.md) | [All weeks](../README.md#syllabus) | [Week 97](../WEEK097/WEEK097.md)
