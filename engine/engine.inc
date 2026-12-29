;
; FILE: engine.inc
;
; DESCRIPTION:
; The names, numbers and structs of the engine. Every part of
; the engine and every program that uses it includes this file.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

WIDTH                         equ 640                           ; width of the window
HEIGHT                        equ 400                           ; height of the window
BLACK                         equ 0xFF000000                    ; color of an empty window
GREEN                         equ 0xFF88FF39                    ; bright green
WHITE                         equ 0xFFEEF0EB                    ; nearly white
RED                           equ 0xFF3C28E6                    ; warning red
GRAY                          equ 0xFF5A5446                    ; dark gray
MOST_CORNERS                  equ 40                            ; corners of the largest shape
LINE_BLOCKS                   equ 1                             ; flag: nobody walks through
LINE_TOP_FREE                 equ 8                             ; flag: upper picture hangs down
LINE_LOW_FREE                 equ 16                            ; flag: lower picture is free
SOLID                         equ 1                             ; flag: this thing is in the way
ITEM                          equ 2                             ; flag: the player can take it
ENEMY                         equ 4                             ; flag: it thinks and fights
EFFECT                        equ 8                             ; flag: it ends after its pictures
WAITS                         equ 0                             ; enemy: it stands and looks
HUNTS                         equ 1                             ; enemy: it comes nearer
AIMS                          equ 2                             ; enemy: it lifts its weapon
FIRES                         equ 3                             ; enemy: it shoots or bites
HURTS                         equ 4                             ; enemy: it feels a hit
FALLS                         equ 5                             ; enemy: it falls down
LIES                          equ 6                             ; enemy: it is dead
MOST_THINGS                   equ 512                           ; room for things on the map
DUST                          equ 5000                          ; our own number for dust
BLOOD                         equ 5001                          ; our own number for blood
SOUND_PISTOL                  equ 0                             ; number of a sound
SOUND_SHOTGUN                 equ 1                             ; number of a sound
SOUND_DOOR                    equ 2                             ; number of a sound
SOUND_LIFT                    equ 3                             ; number of a sound
SOUND_ITEM                    equ 4                             ; number of a sound
SOUND_PAIN                    equ 5                             ; number of a sound
SOUND_HIT                     equ 6                             ; number of a sound
SOUND_FALL                    equ 7                             ; number of a sound
SOUND_SWITCH                  equ 8                             ; number of a sound
SOUND_BITE                    equ 9                             ; number of a sound
GIVES_HEALTH                  equ 1                             ; gift: health
GIVES_ARMOR                   equ 2                             ; gift: armor
GIVES_BULLETS                 equ 3                             ; gift: bullets
GIVES_SHELLS                  equ 4                             ; gift: shells
GIVES_SHOTGUN                 equ 5                             ; gift: a shotgun and shells

struc Lump                                                      ; an entry of a WAD, 24 bytes
.name:
  resq      1                                                   ; name, eight letters in one number
.address:
  resq      1                                                   ; where its bytes are
.size:
  resd      1                                                   ; number of bytes
.pad:
  resd      1                                                   ; fills up to 24 bytes
endstruc

struc Vertex                                                    ; one corner of the map, 8 bytes
.x:
  resd      1                                                   ; place from west to east
.y:
  resd      1                                                   ; place from south to north
endstruc

struc Sector                                                    ; one room of the map, 56 bytes
.floor:
  resd      1                                                   ; height of the floor
.ceiling:
  resd      1                                                   ; height of the ceiling
.floor_name:
  resq      1                                                   ; name of its floor picture
.ceiling_name:
  resq      1                                                   ; name of its ceiling picture
.floor_picture:
  resd      1                                                   ; number of its floor picture
.ceiling_picture:
  resd      1                                                   ; number of its ceiling picture
.light:
  resd      1                                                   ; light from 0 to 255
.special:
  resd      1                                                   ; what is special about the room
.tag:
  resd      1                                                   ; number by which lines find it
.pad:
  resd      1                                                   ; fills up to 56 bytes
.mover:
  resq      1                                                   ; what moves it now, or 0
endstruc

struc Side                                                      ; one side of a line, 56 bytes
.x:
  resd      1                                                   ; moves the pictures to the left
.y:
  resd      1                                                   ; moves the pictures up
.upper_name:
  resq      1                                                   ; name of the picture above
.lower_name:
  resq      1                                                   ; name of the picture below
.middle_name:
  resq      1                                                   ; name of the picture in the middle
.upper:
  resd      1                                                   ; number of the picture above
.lower:
  resd      1                                                   ; number of the picture below
.middle:
  resd      1                                                   ; number of the middle picture
.pad:
  resd      1                                                   ; fills up to 56 bytes
.sector:
  resq      1                                                   ; address of the room it looks into
endstruc

struc Line                                                      ; one line of the map, 48 bytes
.x1:
  resd      1                                                   ; start, from west to east
.y1:
  resd      1                                                   ; start, from south to north
.x2:
  resd      1                                                   ; end, from west to east
.y2:
  resd      1                                                   ; end, from south to north
.flags:
  resd      1                                                   ; what is special about it
.action:
  resd      1                                                   ; what it does when it is used
.tag:
  resd      1                                                   ; rooms that it changes
.pad:
  resd      1                                                   ; fills up to 48 bytes
.front:
  resq      1                                                   ; address of its right side
.back:
  resq      1                                                   ; address of its left side, or 0
endstruc

struc Place                                                     ; a thing on the map, 20 bytes
.x:
  resd      1                                                   ; place from west to east
.y:
  resd      1                                                   ; place from south to north
.angle:
  resd      1                                                   ; where it looks, in degrees
.type:
  resd      1                                                   ; number of its kind
.flags:
  resd      1                                                   ; when it is there
endstruc

struc List                                                      ; one list of the map, 40 bytes
.name:
  resq      1                                                   ; name of the lump
.reader:
  resq      1                                                   ; function that reads one entry
.items:
  resq      1                                                   ; address of the first entry
.count:
  resd      1                                                   ; number of entries
.disk:
  resd      1                                                   ; bytes of one entry in the file
.own:
  resd      1                                                   ; bytes of one entry in memory
.pad:
  resd      1                                                   ; fills up to 40 bytes
endstruc

struc Picture                                                   ; a picture on the card, 32 bytes
.name:
  resq      1                                                   ; name, eight letters in one number
.card:
  resd      1                                                   ; its number on the graphics card
.width:
  resd      1                                                   ; width in points
.height:
  resd      1                                                   ; height in points
.left:
  resd      1                                                   ; points left of the middle
.top:
  resd      1                                                   ; points above the feet
.pad:
  resd      1                                                   ; fills up to 32 bytes
endstruc

struc Corner                                                    ; one corner of a shape, 20 bytes
.x:
  resd      1                                                   ; place from west to east
.y:
  resd      1                                                   ; place from south to north
.z:
  resd      1                                                   ; height
.u:
  resd      1                                                   ; place in the picture, across
.v:
  resd      1                                                   ; place in the picture, down
endstruc

struc Shape                                                     ; a flat shape with many corners
.count:
  resd      1                                                   ; number of corners
.pad:
  resd      1                                                   ; the points begin at place 8
.points:
  resq      MOST_CORNERS                                        ; X and Y of each corner
endstruc

struc Leaf                                                      ; one piece of a floor, 16 bytes
.sector:
  resq      1                                                   ; address of its room
.first:
  resd      1                                                   ; number of its first point
.count:
  resd      1                                                   ; number of its points
endstruc

struc Body                                                      ; what stands on the map, 32 bytes
.x:
  resd      1                                                   ; place from west to east
.y:
  resd      1                                                   ; place from south to north
.z:
  resd      1                                                   ; height of the feet
.angle:
  resd      1                                                   ; where it looks, in degrees
.radius:
  resd      1                                                   ; half of its width
.height:
  resd      1                                                   ; from the feet to the head
.fall:
  resd      1                                                   ; how fast it falls
.pad:
  resd      1                                                   ; fills up to 32 bytes
endstruc

struc Mover                                                     ; a moving door or lift, 40 bytes
.sector:
  resq      1                                                   ; address of the room, or 0
.part:
  resq      1                                                   ; address of the height that moves
.state:
  resd      1                                                   ; what it does now
.speed:
  resd      1                                                   ; units in one second
.low:
  resd      1                                                   ; lowest height
.high:
  resd      1                                                   ; greatest height
.wait:
  resd      1                                                   ; seconds that it still waits
.home:
  resd      1                                                   ; state to which it goes back
endstruc

struc Kind                                                      ; one kind of thing, 48 bytes
.type:
  resd      1                                                   ; its number in the editor
.name:
  resd      1                                                   ; begin of its picture names
.flags:
  resd      1                                                   ; what is special about it
.radius:
  resd      1                                                   ; half of its width
.height:
  resd      1                                                   ; from the feet to the head
.health:
  resd      1                                                   ; how much it can take
.reach:
  resd      1                                                   ; how far it can hit
.damage:
  resd      1                                                   ; how strong it hits
.speed:
  resd      1                                                   ; how fast it walks
.gift:
  resd      1                                                   ; what the player gets from it
.amount:
  resd      1                                                   ; how much, or its last picture
.frames:
  resd      1                                                   ; pictures that repeat
endstruc

struc Thing                                                     ; a thing in the game, 72 bytes
.body:
  resb      Body_size                                           ; place and size
.kind:
  resq      1                                                   ; address of its kind, or 0 if free
.state:
  resd      1                                                   ; what it does now
.health:
  resd      1                                                   ; what is left of its health
.clock:
  resd      1                                                   ; seconds in this state
.frame:
  resd      1                                                   ; number of its picture
.aim:
  resd      1                                                   ; seconds until it thinks again
.flags:
  resd      1                                                   ; what is special about it now
.pad:
  resq      1                                                   ; for your own ideas
endstruc
