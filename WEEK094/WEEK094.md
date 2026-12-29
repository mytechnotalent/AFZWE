# Week 94: An Enemy That Thinks: Hunting, Aiming and Pain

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

- Build a mind out of states
- Let somebody see, hear and forget
- Give the player a fair chance
- Explain why simple rules look clever

This week belongs to **Chapter 65: An enemy that thinks** of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). It is the second half of the chapter.

## Review from Week 93

Last week was about *An Enemy That Thinks: Seven States, Eyes and Ears*. You should be able to explain these sentences in your own words:

- A mind can be a number: the state
- Every state has a time and a next state
- Seeing needs a direction and a `free` line
- Hearing needs only a distance

---

## Part 1: Hunting

The enemy turns to you and walks, with `Move_Body`, just like you. All rules of walls and steps hold for it, too. Every 0.7 seconds it thinks again: Where are you now? Can I reach you?

What if a wall is in the way? A person would look for a way around it. That is a hard task. Our enemy does something else: **it turns by 60 degrees and tries that**. After a few tries it is around the corner. It isn’t clever, but from the outside it looks as if it were.

**`engine/enemy.asm`**

```nasm
  call      Move_Body                                           ; walk
  test      eax, eax                                            ; did it move?
  jnz       .Do_Hunt_Pop_Registers                              ; branch if it did
  movss     xmm0, [rbx+Body.angle]                              ; load the angle
  addss     xmm0, [Side_Way]                                    ; turn to the side
  movss     [rbx+Body.angle], xmm0                              ; try that way next
```

---

## Part 2: Aiming: your chance

Why does it aim for 0.45 seconds? It could shoot at once, a computer doesn’t need time. But then the game would be unfair. In this moment you see its raised weapon and can hide behind a pillar. **A good enemy is not the one that always wins. It is the one that you can understand.**

After the time it looks once more. If you are behind the pillar by then, there is no shot.

And it may miss. A random number decides, and the farther you are away, the more often:

**`engine/enemy.asm`**

```nasm
  xor       ecx, ecx                                            ; smallest number
  cvttss2si edx, [r12+Kind.reach]                               ; largest number is the reach
  call      GetRandomValue                                      ; ask for one
  cvtsi2ss  xmm0, eax                                           ; make it a float
  mulss     xmm0, [Miss]                                        ; a little better than that
  addss     xmm0, [r12+Kind.radius]                             ; so near it always hits
  comiss    xmm0, [Way_Length]                                  ; is it farther than the player?
  jb        .Attack_Pop_Registers                               ; branch if not, it missed
```

It hits if reach × 1.3 × random + radius is at least as large as the way to you. Right in front of it, you are always hit. At the end of its reach, it hits in about one of four cases.

Imps and demons bite. For the engine that is no difference: their reach is just 68 or 72 units.

---

## Part 3: Pain

Every hit interrupts the enemy for 0.3 seconds. So a quick weapon can keep a demon away from you. This, too, is only a rule in a table of states, but it decides how a fight **feels**.

And what about you? `Hurt_Player` takes the damage. If you wear armor, it takes a third of it, as long as there is some left. And the window turns red for a moment.

---

## Part 4: The code of this lesson

**`engine/enemy.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Angle_Of                                                 ; finds the angle of a direction
extern Can_See                                                  ; asks if a thing sees the player
extern Cosine                                                   ; calculates the cosine of an angle
extern Fall_Body                                                ; lets a body stand or fall
extern GetRandomValue                                           ; gives a number by chance
extern Length                                                   ; measures the length of an arrow
extern Move_Body                                                ; moves a body along the walls
extern Noise                                                    ; says if a shot was heard
extern Player                                                   ; the player as a body
extern Sine                                                     ; calculates the sine of an angle
extern Sounds_Wanted                                            ; sounds that somebody asked for
extern Step                                                     ; seconds since the last picture
extern Things                                                   ; all things of the running game

global Health                                                   ; health of the player
global Armor                                                    ; armor of the player
global Red_Clock                                                ; seconds that the window stays red
global Hurt_Player                                              ; takes health from the player
global Step_Enemies                                             ; runs all enemies for one picture
global Reset_Health                                             ; makes the player healthy

SHORT_REACH                   equ __?float32?__(100.0)          ; below this it bites

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Walk_Rate:
  dd        6.0                                                 ; leg pictures in one second
Fall_Rate:
  dd        9.0                                                 ; fall pictures in one second
Think_Time:
  dd        0.7                                                 ; seconds between two decisions
Aim_Time:
  dd        0.45                                                ; seconds before it shoots
Fire_Time:
  dd        0.25                                                ; seconds that the shot is seen
Hurt_Time:
  dd        0.3                                                 ; seconds that it feels a hit
Side_Way:
  dd        60.0                                                ; degrees that it turns at a wall
Miss:
  dd        1.3                                                 ; above 1, so it hits more often
Dark_Time:
  dd        0.4                                                 ; seconds that the window stays red
Health:
  dd        100                                                 ; 0 means dead
Armor:
  dd        0                                                   ; it takes a third of the damage

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Red_Clock:
  resd      1                                                   ; 0 means not at all
Way_Angle:
  resd      1                                                   ; angle of the way to the player
Way_Length:
  resd      1                                                   ; units to the player

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Takes health from the player.
;
; @details The armor takes a third of it, as long as there is some.
;
; @param   ecx  damage
; @retval  None
;
Hurt_Player:
.Hurt_Player_Start:
  mov       r11d, ecx                                           ; keep the damage
  mov       eax, r11d                                           ; copy it
  xor       edx, edx                                            ; div needs edx
  mov       r10d, 3                                             ; load a third
  div       r10d                                                ; the part for the armor
  cmp       eax, [Armor]                                        ; is there enough armor?
  cmova     eax, [Armor]                                        ; if not, only the rest of it
  sub       [Armor], eax                                        ; the armor gets weaker
  sub       eax, r11d                                           ; minus what is left for the player
  add       [Health], eax                                       ; so this makes the health smaller
  jns       .Hurt_Player_Red                                    ; branch if it is not below 0
  mov       dword [Health], 0                                   ; dead is dead
.Hurt_Player_Red:
  mov       eax, [Dark_Time]                                    ; load the time
  mov       [Red_Clock], eax                                    ; the window turns red
  or        dword [Sounds_Wanted], 1 << SOUND_PAIN              ; ask for a sound
  ret                                                           ; return to caller

;
; @brief   Measures the way from an enemy to the player.
;
; @details The results are in Way_Angle and Way_Length.
;
; @param   rcx  address of the enemy
; @retval  None
;
Look_At_Player:
.Look_At_Player_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the enemy
  movss     xmm0, [Player+Body.x]                               ; load X
  subss     xmm0, [rbx+Body.x]                                  ; way to the player, X
  movss     xmm1, [Player+Body.y]                               ; load Y
  subss     xmm1, [rbx+Body.y]                                  ; way to the player, Y
  call      Angle_Of                                            ; in which direction?
  movss     [Way_Angle], xmm0                                   ; keep it
  movss     xmm0, [Player+Body.x]                               ; load X
  subss     xmm0, [rbx+Body.x]                                  ; way to the player, X
  movss     xmm1, [Player+Body.y]                               ; load Y
  subss     xmm1, [rbx+Body.y]                                  ; way to the player, Y
  call      Length                                              ; how far?
  movss     [Way_Length], xmm0                                  ; keep it
.Look_At_Player_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Asks if an enemy notices the player.
;
; @details It only sees what is in front of it, half a circle.
;
; @param   rcx  address of the enemy
; @retval  eax  1 if it does, else 0
;
Sees_Front:
.Sees_Front_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the enemy
  call      Look_At_Player                                      ; where is the player?
  movss     xmm0, [Way_Angle]                                   ; load the direction
  subss     xmm0, [rbx+Body.angle]                              ; compare with where it looks
  call      Cosine                                              ; above 0 is in front
  xorps     xmm1, xmm1                                          ; load 0
  comiss    xmm0, xmm1                                          ; is it in front?
  jbe       .Sees_Front_No                                      ; branch if it is behind
  mov       rcx, rbx                                            ; load the enemy
  call      Can_See                                             ; is a wall between them?
  jmp       .Sees_Front_Pop_Registers                           ; that is the answer
.Sees_Front_No:
  xor       eax, eax                                            ; it sees nothing
.Sees_Front_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Begins a new state.
;
; @details Its clock starts at 0.
;
; @param   rcx  address of the enemy
; @param   edx  state
; @retval  None
;
Set_State:
.Set_State_Store:
  mov       [rcx+Thing.state], edx                              ; store the state
  mov       dword [rcx+Thing.clock], 0                          ; its time begins now
  ret                                                           ; return to caller

;
; @brief   Lets an enemy stand and look.
;
; @details A shot wakes it too.
;
; @param   rcx  address of the enemy
; @retval  None
;
Do_Wait:
.Do_Wait_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the enemy
  cmp       dword [Noise], 0                                    ; was there a shot?
  jne       .Do_Wait_Wake                                       ; branch if there was
  call      Sees_Front                                          ; does it see the player?
  test      eax, eax                                            ; is the answer no?
  jz        .Do_Wait_Pop_Registers                              ; branch if it is
.Do_Wait_Wake:
  mov       rcx, rbx                                            ; load the enemy
  mov       edx, HUNTS                                          ; now it comes
  call      Set_State                                           ; begin
.Do_Wait_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Lets an enemy choose what to do next.
;
; @details It fights if it can reach the player. Else it goes on walking.
;
; @param   rcx  address of the enemy
; @retval  None
;
Decide:
.Decide_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the enemy
  mov       r12, [rbx+Thing.kind]                               ; load its kind
  mov       eax, [Think_Time]                                   ; load the time
  mov       [rbx+Thing.aim], eax                                ; so long it doesn't think
  call      Look_At_Player                                      ; where is the player?
  mov       eax, [Way_Angle]                                    ; load the direction
  mov       [rbx+Body.angle], eax                               ; turn there
  cmp       dword [Health], 0                                   ; is the player dead?
  je        .Decide_Pop_Registers                               ; branch if so
  movss     xmm0, [Way_Length]                                  ; load how far it is
  comiss    xmm0, [r12+Kind.reach]                              ; can it reach the player?
  ja        .Decide_Pop_Registers                               ; branch if not
  mov       rcx, rbx                                            ; load the enemy
  call      Can_See                                             ; is a wall between them?
  test      eax, eax                                            ; is the answer yes?
  jz        .Decide_Pop_Registers                               ; branch if there is one
  mov       rcx, rbx                                            ; load the enemy
  mov       edx, AIMS                                           ; it lifts its weapon
  call      Set_State                                           ; begin
.Decide_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Lets an enemy walk to the player.
;
; @details At a wall it turns and tries another way.
;
; @param   rcx  address of the enemy
; @retval  None
;
Do_Hunt:
.Do_Hunt_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the enemy
  mov       r12, [rbx+Thing.kind]                               ; load its kind
  movss     xmm0, [rbx+Thing.clock]                             ; load its time
  mulss     xmm0, [Walk_Rate]                                   ; as a number of pictures
  cvttss2si eax, xmm0                                           ; cut off what is behind the point
  and       eax, 3                                              ; four pictures for the legs
  mov       [rbx+Thing.frame], eax                              ; show it
  movss     xmm0, [rbx+Thing.aim]                               ; load the time until it thinks
  subss     xmm0, [Step]                                        ; a little less now
  movss     [rbx+Thing.aim], xmm0                               ; store it
  xorps     xmm1, xmm1                                          ; load 0
  comiss    xmm0, xmm1                                          ; is it time?
  ja        .Do_Hunt_Walk                                       ; branch if not
  mov       rcx, rbx                                            ; load the enemy
  call      Decide                                              ; what now?
  cmp       dword [rbx+Thing.state], HUNTS                      ; does it still walk?
  jne       .Do_Hunt_Pop_Registers                              ; branch if not
.Do_Hunt_Walk:
  movss     xmm0, [rbx+Body.angle]                              ; load the angle
  call      Cosine                                              ; its cosine
  movss     xmm2, [r12+Kind.speed]                              ; units in one second
  mulss     xmm2, [Step]                                        ; units in this picture
  mulss     xmm0, xmm2                                          ; the way, X
  movss     [Way_Angle], xmm0                                   ; keep it here for a moment
  movss     xmm0, [rbx+Body.angle]                              ; load the angle
  call      Sine                                                ; its sine
  movaps    xmm1, xmm0                                          ; it is the second value
  movss     xmm2, [r12+Kind.speed]                              ; units in one second
  mulss     xmm2, [Step]                                        ; units in this picture
  mulss     xmm1, xmm2                                          ; the way, Y
  movss     xmm0, [Way_Angle]                                   ; load the way, X
  mov       rcx, rbx                                            ; load the enemy
  call      Move_Body                                           ; walk
  test      eax, eax                                            ; did it move?
  jnz       .Do_Hunt_Pop_Registers                              ; branch if it did
  movss     xmm0, [rbx+Body.angle]                              ; load the angle
  addss     xmm0, [Side_Way]                                    ; turn to the side
  movss     [rbx+Body.angle], xmm0                              ; try that way next
.Do_Hunt_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Lets an enemy aim at the player.
;
; @details This moment is the chance of the player.
;
; @param   rcx  address of the enemy
; @retval  None
;
Do_Aim:
.Do_Aim_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the enemy
  mov       dword [rbx+Thing.frame], 4                          ; picture E lifts the weapon
  call      Look_At_Player                                      ; where is the player?
  mov       eax, [Way_Angle]                                    ; load the direction
  mov       [rbx+Body.angle], eax                               ; turn there
  movss     xmm0, [rbx+Thing.clock]                             ; load its time
  comiss    xmm0, [Aim_Time]                                    ; was that long enough?
  jb        .Do_Aim_Pop_Registers                               ; branch if not
  mov       rcx, rbx                                            ; load the enemy
  mov       edx, FIRES                                          ; now it shoots
  call      Set_State                                           ; begin
  mov       rcx, rbx                                            ; load the enemy
  call      Attack                                              ; one shot
.Do_Aim_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Lets an enemy shoot or bite.
;
; @details The farther the player is, the more often it misses.
;
; @param   rcx  address of the enemy
; @retval  None
;
Attack:
.Attack_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the enemy
  mov       r12, [rbx+Thing.kind]                               ; load its kind
  call      Can_See                                             ; is the player still there?
  test      eax, eax                                            ; is the answer yes?
  jz        .Attack_Pop_Registers                               ; branch if not
  mov       eax, 1 << SOUND_BITE                                ; expect a bite
  mov       r10d, 1 << SOUND_PISTOL                             ; load the other sound
  cmp       dword [r12+Kind.reach], SHORT_REACH                 ; does it bite?
  cmovg     eax, r10d                                           ; if not, it shoots
  or        [Sounds_Wanted], eax                                ; ask for the sound
  xor       ecx, ecx                                            ; smallest number
  cvttss2si edx, [r12+Kind.reach]                               ; largest number is the reach
  call      GetRandomValue                                      ; ask for one
  cvtsi2ss  xmm0, eax                                           ; make it a float
  mulss     xmm0, [Miss]                                        ; a little better than that
  addss     xmm0, [r12+Kind.radius]                             ; so near it always hits
  comiss    xmm0, [Way_Length]                                  ; is it farther than the player?
  jb        .Attack_Pop_Registers                               ; branch if not, it missed
  mov       ecx, 1                                              ; smallest number
  mov       edx, [r12+Kind.damage]                              ; largest number
  call      GetRandomValue                                      ; how strong is it?
  mov       ecx, eax                                            ; load the damage
  call      Hurt_Player                                         ; hurt the player
.Attack_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Shows one picture for some time, then hunts again.
;
; @details It is used after a shot and after a hit.
;
; @param   rcx  address of the enemy
; @param   edx  number of the picture
; @param   xmm0  seconds
; @retval  None
;
Do_Pause:
.Do_Pause_Start:
  mov       [rcx+Thing.frame], edx                              ; show the picture
  comiss    xmm0, [rcx+Thing.clock]                             ; is there time left?
  ja        .Do_Pause_Done                                      ; branch if there is
  mov       edx, HUNTS                                          ; now it comes again
  jmp       Set_State                                           ; its ret goes to our caller
.Do_Pause_Done:
  ret                                                           ; return to caller

;
; @brief   Lets an enemy fall.
;
; @details Its last picture stays for the rest of the game.
;
; @param   rcx  address of the enemy
; @retval  None
;
Do_Fall:
.Do_Fall_Start:
  mov       r10, [rcx+Thing.kind]                               ; load its kind
  movss     xmm0, [rcx+Thing.clock]                             ; load its time
  mulss     xmm0, [Fall_Rate]                                   ; as a number of pictures
  cvttss2si eax, xmm0                                           ; cut off what is behind the point
  add       eax, [r10+Kind.frames]                              ; from the first one of the fall
  cmp       eax, [r10+Kind.amount]                              ; compare with the last one
  jb        .Do_Fall_Show                                       ; branch if it is not there yet
  mov       eax, [r10+Kind.amount]                              ; stay at the last one
  mov       dword [rcx+Thing.state], LIES                       ; it is dead
.Do_Fall_Show:
  mov       [rcx+Thing.frame], eax                              ; show the picture
  ret                                                           ; return to caller

;
; @brief   Runs one enemy for one picture.
;
; @details A table of functions, one for each state, would do the same.
;
; @param   rcx  address of the enemy
; @retval  None
;
Step_Enemy:
.Step_Enemy_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the enemy
  movss     xmm0, [rbx+Thing.clock]                             ; load its time
  addss     xmm0, [Step]                                        ; add the time of this picture
  movss     [rbx+Thing.clock], xmm0                             ; store it
  call      Fall_Body                                           ; stand on the floor
  mov       rcx, rbx                                            ; load the enemy
  mov       eax, [rbx+Thing.state]                              ; load its state
  cmp       eax, WAITS                                          ; does it wait?
  je        .Step_Enemy_Wait                                    ; branch if it does
  cmp       eax, HUNTS                                          ; does it hunt?
  je        .Step_Enemy_Hunt                                    ; branch if it does
  cmp       eax, AIMS                                           ; does it aim?
  je        .Step_Enemy_Aim                                     ; branch if it does
  cmp       eax, FIRES                                          ; does it shoot?
  je        .Step_Enemy_Fire                                    ; branch if it does
  cmp       eax, HURTS                                          ; does it feel a hit?
  je        .Step_Enemy_Hurt                                    ; branch if it does
  cmp       eax, FALLS                                          ; does it fall?
  jne       .Step_Enemy_Pop_Registers                           ; branch if not, it is dead
  call      Do_Fall                                             ; let it fall
  jmp       .Step_Enemy_Pop_Registers                           ; done
.Step_Enemy_Wait:
  call      Do_Wait                                             ; let it look
  jmp       .Step_Enemy_Pop_Registers                           ; done
.Step_Enemy_Hunt:
  call      Do_Hunt                                             ; let it walk
  jmp       .Step_Enemy_Pop_Registers                           ; done
.Step_Enemy_Aim:
  call      Do_Aim                                              ; let it aim
  jmp       .Step_Enemy_Pop_Registers                           ; done
.Step_Enemy_Fire:
  mov       edx, 5                                              ; picture F shows the shot
  movss     xmm0, [Fire_Time]                                   ; load the time
  call      Do_Pause                                            ; show it
  jmp       .Step_Enemy_Pop_Registers                           ; done
.Step_Enemy_Hurt:
  mov       r10, [rbx+Thing.kind]                               ; load its kind
  mov       edx, [r10+Kind.frames]                              ; the first picture of the fall
  dec       edx                                                 ; the one before shows the hit
  movss     xmm0, [Hurt_Time]                                   ; load the time
  call      Do_Pause                                            ; show it
.Step_Enemy_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Runs all enemies for one picture.
;
; @details Afterwards nobody hears the last shot any more.
;
; @param   None
; @retval  None
;
Step_Enemies:
.Step_Enemies_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rbx, [Things]                                       ; begin with the first entry
  mov       r12d, MOST_THINGS                                   ; load the number of entries
.Step_Enemies_Next:
  mov       r10, [rbx+Thing.kind]                               ; load the kind
  test      r10, r10                                            ; is the entry free?
  jz        .Step_Enemies_Skip                                  ; branch if it is
  test      dword [r10+Kind.flags], ENEMY                       ; is it an enemy?
  jz        .Step_Enemies_Skip                                  ; branch if not
  mov       rcx, rbx                                            ; load the enemy
  call      Step_Enemy                                          ; run it
.Step_Enemies_Skip:
  add       rbx, Thing_size                                     ; go to the next one
  dec       r12d                                                ; one less to do
  jnz       .Step_Enemies_Next                                  ; repeat for all
  mov       dword [Noise], 0                                    ; it is quiet again
.Step_Enemies_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Makes the player healthy.
;
; @details It is used at the start of a game.
;
; @param   None
; @retval  None
;
Reset_Health:
.Reset_Health_Store:
  mov       dword [Health], 100                                 ; full health
  mov       dword [Armor], 0                                    ; no armor
  mov       dword [Red_Clock], 0                                ; no red window
  ret                                                           ; return to caller
```

The program is the one from the last chapter with two more lines, `Reset_Health` and `Step_Enemies`:

**`WEEK094/fight.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Close_Screen                                             ; closes the window
extern Draw_Floors                                              ; draws all floors and ceilings
extern Draw_Things                                              ; draws all things
extern Draw_Walls                                               ; draws all walls of the map
extern Draw_Weapon                                              ; draws the weapon in the hand
extern DrawText                                                 ; draws text
extern Drop_Body                                                ; puts a body on the floor at once
extern Fall_Body                                                ; lets a body stand or fall
extern Health                                                   ; health of the player
extern IsKeyPressed                                             ; asks if a key was just pressed
extern Load_Colors                                              ; loads the 256 colors of the game
extern Load_Light                                               ; builds our shader
extern Load_Map                                                 ; loads all lists of a map
extern Load_Pictures                                            ; loads all pictures of the map
extern Load_Things                                              ; puts all things in their places
extern Load_Weapons                                             ; loads the pictures of all weapons
extern Make_Floors                                              ; cuts the whole map into pieces
extern Move_Body                                                ; moves a body along the walls
extern Move_Doors                                               ; moves all doors and lifts
extern Move_X                                                   ; way to go in this picture, X
extern Move_Y                                                   ; way to go in this picture, Y
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Place_Player                                             ; puts the player on the start
extern Player                                                   ; the player as a body
extern Reset_Health                                             ; makes the player healthy
extern Reset_Weapon                                             ; gives the player a new start
extern Set_Eye                                                  ; puts the eye above the player
extern Show_Picture                                             ; shows the finished picture
extern sprintf                                                  ; writes text into memory
extern Start_Light                                              ; lets our shader draw
extern Start_View                                               ; lets the card draw the view
extern Step_Enemies                                             ; runs all enemies for one picture
extern Step_Things                                              ; runs all items and effects
extern Step_Weapon                                              ; reads the keys of the weapon
extern Stop_Light                                               ; lets the usual shader draw
extern Stop_View                                                ; goes back to flat drawing
extern Turn_Player                                              ; turns the player
extern Use_Hand                                                 ; uses what is in front of us
extern Walk_Player                                              ; finds the way of the player

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Enemies", 0                                        ; title of the window
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; colors, things and sounds
File_Pictures:
  db        "../wads/otex.wad", 0                               ; pictures for walls and floors
File_Map:
  db        "../wads/book.wad", 0                               ; our map
Name_Of_Map:
  db        "MAP01", 0                                          ; name of the map
My_Place:
  dd        700.0, 440.0                                        ; X and Y of the start
My_Angle:
  dd        0.0                                                 ; it looks there
Form:
  db        "health %d", 0                                      ; line for the number

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Written:
  resb      48                                                  ; room for the finished line

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Walks through the map and fights.
;
; @details The enemies look, walk, aim, shoot and fall.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 56                                             ; reserve space on the stack
  lea       rcx, [Title]                                        ; load address of the title
  call      Open_Screen                                         ; open the window
  lea       rcx, [File_Base]                                    ; load the name of the file
  call      Add_Wad                                             ; colors, things and sounds
  lea       rcx, [File_Pictures]                                ; load the name of the file
  call      Add_Wad                                             ; pictures for walls and floors
  lea       rcx, [File_Map]                                     ; load the name of the file
  call      Add_Wad                                             ; the map
  call      Load_Colors                                         ; load the colors
  lea       rcx, [Name_Of_Map]                                  ; load the name of the map
  call      Load_Map                                            ; load all lists
  test      eax, eax                                            ; did it work?
  jz        .main_Close                                         ; branch if not
  call      Make_Floors                                         ; cut the floors
  call      Load_Pictures                                       ; load the pictures
  call      Load_Light                                          ; build the shader
  call      Load_Things                                         ; put things in place
  call      Load_Weapons                                        ; load the weapons
  call      Reset_Weapon                                        ; one pistol
  call      Place_Player                                        ; go to the start
  lea       rcx, [Player]                                       ; load the player
  call      Drop_Body                                           ; stand on the floor
  mov       rax, [My_Place]                                     ; load X and Y at once
  mov       [Player+Body.x], rax                                ; stand there
  mov       eax, [My_Angle]                                     ; load the angle
  mov       [Player+Body.angle], eax                            ; look there
  call      Reset_Health                                        ; full health
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  call      Turn_Player                                         ; where does the player look?
  call      Walk_Player                                         ; where does the player go?
  lea       rcx, [Player]                                       ; load the player
  movss     xmm0, [Move_X]                                      ; load the way, X
  movss     xmm1, [Move_Y]                                      ; load the way, Y
  call      Move_Body                                           ; go there, if there is room
  lea       rcx, [Player]                                       ; load the player
  call      Fall_Body                                           ; stand on the floor, or fall
  mov       ecx, 'E'                                            ; load the key
  call      IsKeyPressed                                        ; was it just pressed?
  test      al, al                                              ; is the answer no?
  jz        .main_Doors                                         ; branch if it is
  call      Use_Hand                                            ; use what is in front
.main_Doors:
  call      Move_Doors                                          ; doors and lifts go on
  call      Step_Weapon                                         ; choose and shoot
  call      Step_Things                                         ; items turn, lamps are solid
  call      Set_Eye                                             ; the eye follows
  call      Step_Enemies                                        ; the enemies live
  call      Start_View                                          ; now corners are places on the map
  call      Start_Light                                         ; our shader draws
  call      Draw_Walls                                          ; draw all walls
  call      Draw_Floors                                         ; draw floors and ceilings
  call      Draw_Things                                         ; draw all things
  call      Stop_Light                                          ; the usual shader draws
  call      Stop_View                                           ; now corners are pixels again
  call      Draw_Weapon                                         ; the weapon in the hand
  mov       r8d, [Health]                                       ; load the health
  lea       rcx, [Written]                                      ; load address of the room
  lea       rdx, [Form]                                         ; load address of the form
  call      sprintf                                             ; write the line into memory
  lea       rcx, [Written]                                      ; load address of the text
  mov       edx, 20                                             ; load X
  mov       r8d, 16                                             ; load Y
  mov       r9d, 20                                             ; load the size
  mov       dword [rsp+32], GREEN                               ; load the color
  call      DrawText                                            ; draw the text
  call      Show_Picture                                        ; show it
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      Close_Screen                                        ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to Windows
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

![fight](fight.png)

*Now they fight back.*

> **Try it**
>
> 1. Come from behind and don’t shoot. How near can you get?
> 2. Set `Aim_Time` to 0.0. Is it still fun?
> 3. Give the demon a speed of 400.0 in the table of kinds.

---

## Part 5: Common mistakes

- **A state never ends.** If you forget to set the clock back to 0, the next state believes that its time is over at once.
- **A dead one goes on fighting.** The states `FALLS` and `LIES` must not lead back.
- **Everybody thinks at the same moment.** With hundreds of enemies this makes one picture slow and the next ones quick. It is better if each has its own clock, as here.
- **The enemy sees through walls.** The angle alone isn’t enough. The ray must ask, too.

See every line of the programs of this chapter at work in [WEEK094a.md](WEEK094a.md).

---

## Part 6: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. In front or behind?

Take the angle to the player minus the angle of the enemy. When is the cosine above 0? Say for each if the enemy sees the player.

| **Enemy looks, player is at** | **Difference** | **Seen?** |
| ----------------------------- | -------------- | --------- |
| 0°, 60°                       |                |           |
| 90°, 200°                     |                |           |
| 350°, 20°                     |                |           |
| 180°, 0°                      |                |           |

### 2. Draw the states

A new enemy, the guard, stands at its place and never walks. It aims if it sees you, shoots, and rests for 2 seconds. Draw its states with arrows. How many do you need?

### 3. How often does it hit?

A soldier has the reach 800 and the radius 20. The random number lies between 0 and 800 and is multiplied by 1.3. How large must it be at least to hit you at a distance of 540? How likely is this?

### 4. Be the repair shop

In `broken.asm` you shoot at the soldier, blood appears, but it just stands there and smiles. Who should run its life?

### 5. Read its mind

Write `states.asm`. The state of the first enemy is written in the corner as a word. The first enemy is the entry 0 of `Things`. Use a table with the addresses of seven words, no jumps.

![states](states.png)

*Caught in the act.*

### 6. Immortal

Write `immortal.asm`: nothing can hurt the player. One line is enough. In the real FighterVex this is called Booth Mode, after Kathleen Booth, who wrote the first assembly language.

### 7. Crowd

Write `crowd.asm`. Six more demons (3002) wait in the hall. Their places are in a table. Why must they not stand in a wall?

![crowd](crowd.png)

*A bad day for the soldier, too.*

### 8. For the game

Write `slow.asm`. While F is held, all enemies live four times slower, but you don’t. The time is only a number: make `Step` smaller before `Step_Enemies`, and set it back afterwards. How would you build a clock that lets this work for three seconds only?

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 7: Review

1. Which seven states does an enemy have?
2. Which two things wake it up?
3. What does it do at a wall?
4. Why does it aim before it shoots?
5. What does a hit do to an enemy?
6. How much of the damage does armor take?
7. *Chapter 51:* When is the cosine of an angle above 0?
8. *Chapter 61:* Why can `Move_Body` move an enemy as well as the player?
9. *Chapter 48:* What is a state machine?

---

## Part 8: The Programs of This Week

All programs of this chapter lie in the folder `WEEK094`. Open PowerShell, and go there:

```powershell
PS> cd C:\AFZWE\WEEK094
```

| Program | What it does |
| --- | --- |
| [broken.asm](broken.asm) | A program with a mistake: nobody falls. |
| [crowd.asm](crowd.asm) | Solution: six more demons wait in the hall. *(solution of an exercise)* |
| [fight.asm](fight.asm) | The enemies wake up, and they fight. |
| [fixed.asm](fixed.asm) | Solution: Step_Enemies must run in every picture. *(solution of an exercise)* |
| [immortal.asm](immortal.asm) | Solution: the player can't be hurt. *(solution of an exercise)* |
| [slow.asm](slow.asm) | Solution: the key F makes the enemies slow. *(solution of an exercise)* |
| [states.asm](states.asm) | Solution: writes down what an enemy does. *(solution of an exercise)* |

A program with the 3D engine is built by the script of the engine:

```powershell
PS> ..\engine\build.ps1 broken
PS> .\broken.exe
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK094a.md](WEEK094a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [65-enemy.pdf](../textbook/steps/65-enemy.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. A hunter goes straight and tries another way at a wall.
2. A pause before the shot is your chance.
3. Pain interrupts everything.
4. Simple rules look clever when they meet.

---

## Glossary

|                |                                                              |
| -------------- | ------------------------------------------------------------ |
| **AI**         | Artificial intelligence. In games mostly: rules that look clever. |
| **to wake up** | To go from waiting to hunting.                               |
| **pain**       | A short state in which an enemy can do nothing.              |

---

## Additional Resources

- [Slides of this week](WEEK094-SLIDES.pdf)
- [Every step in GDB](WEEK094a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/65-enemy.pdf)
- [FREE book: Assembler from Zero (Windows Edition)](https://github.com/mytechnotalent/AFZWE/blob/main/textbook/Assembler-from-Zero-Windows-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 93](../WEEK093/WEEK093.md) | [All weeks](../README.md#syllabus) | [Week 95](../WEEK095/WEEK095.md)
