;
; FILE: enemy.asm
;
; DESCRIPTION:
; Lets the enemies look, walk, fight and fall.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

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
