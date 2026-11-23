; =====================================================================
; File    : sprites.asm
; Module  : 4 - Sprites (DrawSprite and sprite bitmaps)
; Note    : included by mario.asm. Colour 0 = transparent.
; =====================================================================

; Procedure : DrawSprite
; Purpose   : Draw a 16x16 sprite into the frame buffer. Colour 0 is
;             transparent. Pixels outside the screen are skipped.
; Inputs    : stack: x, y, address of sprite data, flags (words),
;             pushed in this order. x, y may be negative.
; Outputs   : none
; Registers : none changed. ret 8.
; Stack     : [bp+10]=x [bp+8]=y [bp+6]=address [bp+4]=flags
DrawSprite:
        push bp
        mov  bp, sp
        push ax
        push bx
        push cx
        push dx
        push si
        push di
        push es

        test word [bp+4], SPR_HIDE
        jnz  .finished          ; blink frame: draw nothing

        mov  es, [frame_seg]    ; ES -> frame buffer
        mov  si, [bp+6]         ; SI -> sprite data
        mov  dx, 0              ; DX = row counter (0..15)

.row_loop:
        mov  bx, [bp+8]
        add  bx, dx             ; BX = screen y of this row
        cmp  bx, SCREEN_H       ; outside 0..199?
        jae  .next_row_skip     ; skip whole row (SI must still move)

        mov  ax, bx
        shl  ax, 8              ; y * 256
        shl  bx, 6              ; y * 64
        add  bx, ax             ; BX = y * 320 = row offset

        xor  cx, cx             ; CX = column counter (0..15)
.col_loop:
        ; pixel to read: normal = column, mirrored = 15 - column
        mov  di, cx
        test word [bp+4], SPR_MIRROR
        jz   .read
        mov  di, 15
        sub  di, cx
.read:
        add  di, si             ; DI = sprite address + column
        mov  al, [di]           ; AL = sprite pixel colour
        cmp  al, 0
        je   .next_col          ; transparent: skip

        mov  di, [bp+10]
        add  di, cx             ; DI = screen x of this pixel
        cmp  di, SCREEN_W
        jae  .next_col          ; outside screen: skip
        add  di, bx             ; DI = y*320 + x
        mov  [es:di], al        ; draw pixel
.next_col:
        inc  cx
        cmp  cx, 16
        jb   .col_loop

.next_row_skip:
        add  si, 16             ; next row of sprite data
        inc  dx
        cmp  dx, 16
        jb   .row_loop

.finished:
        pop  es
        pop  di
        pop  si
        pop  dx
        pop  cx
        pop  bx
        pop  ax
        pop  bp
        ret  8

; ---------------------------------------------------------------------
; SPRITE DATA (16 x 16 bytes each, colour 0 = transparent)
; ---------------------------------------------------------------------

; --- Small Mario standing ---
; 4 = red, 1 = blue, 14 = yellow (skin), 6 = brown
spr_mario_stand:
        db 0,0,0,0,4,4,4,4,4,0,0,0,0,0,0,0
        db 0,0,0,4,4,4,4,4,4,4,4,4,0,0,0,0
        db 0,0,0,6,6,6,14,14,6,14,0,0,0,0,0,0
        db 0,0,6,14,6,14,14,14,6,14,14,14,0,0,0,0
        db 0,0,6,14,6,6,14,14,14,6,14,14,14,0,0,0
        db 0,0,6,6,14,14,14,14,6,6,6,6,0,0,0,0
        db 0,0,0,0,14,14,14,14,14,14,14,0,0,0,0,0
        db 0,0,0,4,4,1,4,4,4,0,0,0,0,0,0,0
        db 0,0,4,4,4,1,4,4,1,4,4,4,0,0,0,0
        db 0,4,4,4,4,1,1,1,1,4,4,4,4,0,0,0
        db 0,14,14,4,1,14,1,1,14,1,4,14,14,0,0,0
        db 0,14,14,14,1,1,1,1,1,1,14,14,14,0,0,0
        db 0,14,14,1,1,1,1,1,1,1,1,14,14,0,0,0
        db 0,0,0,1,1,1,0,0,1,1,1,0,0,0,0,0
        db 0,0,6,6,6,0,0,0,0,6,6,6,0,0,0,0
        db 0,6,6,6,6,0,0,0,0,6,6,6,6,0,0,0

; --- Goomba walking ---
spr_goomba:
        db 0,0,0,0,0,0,6,6,6,6,0,0,0,0,0,0
        db 0,0,0,0,6,6,6,6,6,6,6,6,0,0,0,0
        db 0,0,0,6,6,6,6,6,6,6,6,6,6,0,0,0
        db 0,0,6,6,6,6,6,6,6,6,6,6,6,6,0,0
        db 0,6,6,15,15,6,6,6,6,6,15,15,6,6,6,0
        db 0,6,6,15,8,6,6,6,6,6,15,8,6,6,6,0
        db 0,6,6,6,6,6,6,6,6,6,6,6,6,6,6,0
        db 0,0,6,6,6,6,6,6,6,6,6,6,6,6,0,0
        db 0,0,0,0,14,14,14,14,14,14,14,14,0,0,0,0
        db 0,0,0,14,14,14,14,14,14,14,14,14,14,0,0,0
        db 0,0,0,14,14,14,14,14,14,14,14,14,14,0,0,0
        db 0,0,0,0,14,14,14,14,14,14,14,14,0,0,0,0
        db 0,0,8,8,8,8,0,0,0,0,8,8,8,8,0,0
        db 0,8,8,8,8,8,8,0,0,8,8,8,8,8,8,0
        db 0,8,8,8,8,8,8,0,0,8,8,8,8,8,8,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0

; --- Coin ---
spr_coin:
        db 0,0,0,0,0,0,14,14,14,14,0,0,0,0,0,0
        db 0,0,0,0,0,14,14,14,14,14,14,0,0,0,0,0
        db 0,0,0,0,14,14,14,6,6,14,14,14,0,0,0,0
        db 0,0,0,0,14,14,6,14,14,6,14,14,0,0,0,0
        db 0,0,0,0,14,14,6,14,14,6,14,14,0,0,0,0
        db 0,0,0,0,14,14,6,14,14,6,14,14,0,0,0,0
        db 0,0,0,0,14,14,6,14,14,6,14,14,0,0,0,0
        db 0,0,0,0,14,14,6,14,14,6,14,14,0,0,0,0
        db 0,0,0,0,14,14,6,14,14,6,14,14,0,0,0,0
        db 0,0,0,0,14,14,6,14,14,6,14,14,0,0,0,0
        db 0,0,0,0,14,14,14,6,6,14,14,14,0,0,0,0
        db 0,0,0,0,0,14,14,14,14,14,14,0,0,0,0,0
        db 0,0,0,0,0,0,14,14,14,14,0,0,0,0,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0

; --- Mushroom ---
; 4 = red cap, 15 = white spots, 14 = stem
spr_mushroom:
        db 0,0,0,0,0,0,4,4,4,4,0,0,0,0,0,0
        db 0,0,0,0,4,4,4,4,4,4,4,4,0,0,0,0
        db 0,0,0,4,4,15,15,4,4,15,15,4,4,0,0,0
        db 0,0,4,4,15,15,15,4,4,15,15,15,4,4,0,0
        db 0,4,4,4,15,15,4,4,4,4,15,15,4,4,4,0
        db 0,4,4,4,4,4,4,4,4,4,4,4,4,4,4,0
        db 0,4,4,15,15,4,4,4,4,4,4,15,15,4,4,0
        db 0,0,4,15,15,4,4,4,4,4,4,15,15,4,0,0
        db 0,0,0,0,14,14,14,14,14,14,14,14,0,0,0,0
        db 0,0,0,0,14,14,15,14,14,15,14,14,0,0,0,0
        db 0,0,0,0,14,14,14,14,14,14,14,14,0,0,0,0
        db 0,0,0,0,14,14,14,14,14,14,14,14,0,0,0,0
        db 0,0,0,0,0,14,14,14,14,14,14,0,0,0,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0