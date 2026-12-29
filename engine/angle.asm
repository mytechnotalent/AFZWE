;
; FILE: angle.asm
;
; DESCRIPTION:
; Sine, cosine and the angle of a direction, in degrees.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

global Cosine                                                   ; calculates the cosine of an angle
global Sine                                                     ; calculates the sine of an angle
global Angle_Of                                                 ; finds the angle of a direction

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Per_Turn:
  dd        0.0027777778                                        ; one divided by 360
Turn:
  dd        360.0                                               ; degrees of a full turn
Half:
  dd        180.0                                               ; degrees of half a turn
Quarter:
  dd        90.0                                                ; degrees of a quarter
To_Radians:
  dd        0.017453293                                         ; pi divided by 180
Series:
  dd        2.7557319e-6                                        ; 1 divided by 9!
  dd        -1.984127e-4                                        ; -1 divided by 7!
  dd        8.3333333e-3                                        ; 1 divided by 5!
  dd        -0.16666667                                         ; -1 divided by 3!
  dd        1.0                                                 ; 1 divided by 1!
Slope_1:
  dd        60.64                                               ; first number of the curve
Slope_2:
  dd        15.64                                               ; second number of the curve
  align     16                                                  ; andps needs a multiple of 16
No_Sign:
  times     4 dd 0x7FFFFFFF                                     ; all bits but the sign

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Calculates the cosine of an angle.
;
; @details It is the sine a quarter turn further.
;
; @param   xmm0  angle in degrees
; @retval  xmm0  number from -1 to 1
;
Cosine:
.Cosine_Turn:
  addss     xmm0, [Quarter]                                     ; add 90 degrees
  jmp       Sine                                                ; its ret goes to our caller

;
; @brief   Calculates the sine of an angle.
;
; @details First the angle comes between -90 and 90, then five numbers do it.
;
; @param   xmm0  angle in degrees
; @retval  xmm0  number from -1 to 1
;
Sine:
.Sine_Start:
  movaps    xmm1, xmm0                                          ; copy the angle
  mulss     xmm1, [Per_Turn]                                    ; how many turns are that?
  cvtss2si  eax, xmm1                                           ; the nearest whole number
  cvtsi2ss  xmm1, eax                                           ; make it a float again
  mulss     xmm1, [Turn]                                        ; as degrees
  subss     xmm0, xmm1                                          ; take them away: -180 to 180
  movss     xmm2, [Half]                                        ; load 180
  comiss    xmm0, [Quarter]                                     ; compare with 90
  ja        .Sine_Mirror                                        ; branch if it is more
  xorps     xmm3, xmm3                                          ; load 0
  subss     xmm3, xmm2                                          ; it is -180 now
  movaps    xmm2, xmm3                                          ; the mirror for the other end
  addss     xmm3, [Quarter]                                     ; it is -90 now
  comiss    xmm0, xmm3                                          ; compare with -90
  jae       .Sine_Series                                        ; branch if it is not less
.Sine_Mirror:
  subss     xmm2, xmm0                                          ; 180 or -180, minus the angle
  movaps    xmm0, xmm2                                          ; this one has the same sine
.Sine_Series:
  mulss     xmm0, [To_Radians]                                  ; from degrees to radians
  movaps    xmm2, xmm0                                          ; copy it
  mulss     xmm2, xmm2                                          ; its square
  movss     xmm1, [Series]                                      ; begin with the smallest number
  mulss     xmm1, xmm2                                          ; times the square
  addss     xmm1, [Series+4]                                    ; plus the next number
  mulss     xmm1, xmm2                                          ; times the square
  addss     xmm1, [Series+8]                                    ; plus the next number
  mulss     xmm1, xmm2                                          ; times the square
  addss     xmm1, [Series+12]                                   ; plus the next number
  mulss     xmm1, xmm2                                          ; times the square
  addss     xmm1, [Series+16]                                   ; plus the last number
  mulss     xmm0, xmm1                                          ; times the angle
  ret                                                           ; return to caller

;
; @brief   Finds the angle of a direction.
;
; @details It is wrong by a quarter of a degree at most.
;
; @param   xmm0  X of the direction
; @param   xmm1  Y of the direction
; @retval  xmm0  angle from 0 to 360 degrees
;
Angle_Of:
.Angle_Of_Start:
  movaps    xmm2, xmm0                                          ; copy X
  andps     xmm2, [No_Sign]                                     ; without its sign
  movaps    xmm3, xmm1                                          ; copy Y
  andps     xmm3, [No_Sign]                                     ; without its sign
  movaps    xmm4, xmm2                                          ; copy X
  maxss     xmm4, xmm3                                          ; the longer one
  xorps     xmm5, xmm5                                          ; load 0
  comiss    xmm4, xmm5                                          ; is there a direction at all?
  je        .Angle_Of_None                                      ; branch if both are 0
  movaps    xmm5, xmm2                                          ; copy X
  minss     xmm5, xmm3                                          ; the shorter one
  divss     xmm5, xmm4                                          ; shorter by longer: 0 to 1
  movaps    xmm4, xmm5                                          ; copy the slope
  mulss     xmm4, [Slope_2]                                     ; the part that bends the curve
  subss     xmm4, [Slope_1]                                     ; minus the straight part
  mulss     xmm5, xmm4                                          ; the angle, but below zero
  xorps     xmm4, xmm4                                          ; load 0
  subss     xmm4, xmm5                                          ; now from 0 to 45
  movaps    xmm5, xmm4                                          ; back into its place
  comiss    xmm3, xmm2                                          ; is Y the longer one?
  jbe       .Angle_Of_West                                      ; branch if not
  movss     xmm4, [Quarter]                                     ; load 90
  subss     xmm4, xmm5                                          ; count from the other side
  movaps    xmm5, xmm4                                          ; 45 to 90
.Angle_Of_West:
  xorps     xmm4, xmm4                                          ; load 0
  comiss    xmm0, xmm4                                          ; does it go to the west?
  jae       .Angle_Of_South                                     ; branch if not
  movss     xmm2, [Half]                                        ; load 180
  subss     xmm2, xmm5                                          ; the mirror picture
  movaps    xmm5, xmm2                                          ; 90 to 180
.Angle_Of_South:
  comiss    xmm1, xmm4                                          ; does it go to the south?
  jae       .Angle_Of_Done                                      ; branch if not
  movss     xmm2, [Turn]                                        ; load 360
  subss     xmm2, xmm5                                          ; the lower half of the circle
  movaps    xmm5, xmm2                                          ; 180 to 360
.Angle_Of_Done:
  movaps    xmm0, xmm5                                          ; load the result
  ret                                                           ; return to caller
.Angle_Of_None:
  xorps     xmm0, xmm0                                          ; no direction, so 0
  ret                                                           ; return to caller
