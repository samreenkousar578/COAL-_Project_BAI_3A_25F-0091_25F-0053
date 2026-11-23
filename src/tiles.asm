; =====================================================================
; File    : tiles.asm
; Module  : 3 - Level map, GetTile, DrawTile, DrawMap, ResetMap
; Note    : included by mario.asm
; =====================================================================

; Procedure : ResetMap
; Purpose   : Copy the original map over the working map (REP MOVSB).
; Inputs    : none
; Outputs   : none (map_working = map_original)
; Registers : none changed
ResetMap:
        push cx
        push si
        push di
        push es
        push ds
        pop  es                 ; ES = DS (same segment in a .COM)
        cld
        mov  si, map_original   ; source
        mov  di, map_working    ; destination
        mov  cx, LEVEL_SIZE     ; 720 bytes
        rep  movsb              ; block copy
        pop  es
        pop  di
        pop  si
        pop  cx
        ret

; Procedure : GetTile
; Purpose   : Find the tile code at a pixel position of the level.
; Inputs    : stack: px, py (words), pushed in this order
; Outputs   : AL = tile code (0 if outside the level)
; Registers : AX changed (result); others unchanged. ret 4.
; Stack     : [bp+6]=px  [bp+4]=py
GetTile:
        push bp
        mov  bp, sp
        push bx
        push cx

        mov  bx, [bp+6]         ; BX = px
        shr  bx, 4              ; BX = column
        mov  cx, [bp+4]         ; CX = py
        shr  cx, 4              ; CX = row

        cmp  bx, LEVEL_COLS     ; column outside 0..59?
        jae  .outside
        cmp  cx, LEVEL_ROWS     ; row outside 0..11?
        jae  .outside

        ; index = row*60 + column = row*64 - row*4 + column
        mov  ax, cx
        shl  ax, 6              ; row * 64
        shl  cx, 2              ; row * 4
        sub  ax, cx             ; row * 60
        add  ax, bx             ; + column
        mov  bx, ax
        mov  al, [map_working + bx]
        jmp  .done
.outside:
        xor  al, al             ; outside the level = sky
.done:
        pop  cx
        pop  bx
        pop  bp
        ret  4

; Procedure : DrawTile
; Purpose   : Draw one 16x16 tile as a coloured block (placeholder).
; Inputs    : stack: x, y (screen position), tile code
; Outputs   : none
; Registers : none changed. ret 6.
; Stack     : [bp+8]=x  [bp+6]=y  [bp+4]=tile code
DrawTile:
        push bp
        mov  bp, sp
        push ax
        push bx

        mov  bx, [bp+4]         ; BX = tile code
        mov  al, [tile_colours + bx]
        xor  ah, ah             ; AX = colour

        push word [bp+8]        ; x
        push word [bp+6]        ; y
        push TILE_SIZE          ; width
        push TILE_SIZE          ; height
        push ax                 ; colour
        call FillRect

        pop  bx
        pop  ax
        pop  bp
        ret  6

; Procedure : DrawMap
; Purpose   : Draw the visible part of the level (20 columns plus one
;             partial column) for a given camera position.
; Inputs    : stack: camera_x (word)
; Outputs   : none
; Registers : none changed. ret 2.
; Stack     : [bp+4]=camera_x
; Method    : first column = camera_x >> 4, pixel offset =
;             camera_x AND 15 (smooth pixel scrolling).
DrawMap:
        push bp
        mov  bp, sp
        push ax
        push bx
        push cx
        push dx
        push si

        mov  ax, [bp+4]         ; AX = camera_x
        mov  si, ax
        shr  si, 4              ; SI = first column to draw
        and  ax, 15             ; AX = pixel offset (0..15)
        mov  dx, ax             ; DX = offset

        xor  cx, cx             ; CX = row (0..11)
.row_loop:
        xor  bx, bx             ; BX = screen column (0..20)
.col_loop:
        push bx
        mov  ax, si
        add  ax, bx             ; AX = level column
        cmp  ax, LEVEL_COLS
        jae  .skip_tile         ; past the end of the level

        push ax                 ; save column
        mov  ax, cx
        shl  ax, 6              ; row * 64
        mov  bx, cx
        shl  bx, 2              ; row * 4
        sub  ax, bx             ; row * 60
        pop  bx                 ; BX = column
        add  bx, ax             ; BX = index
        mov  al, [map_working + bx]
        xor  ah, ah             ; AX = tile code
        pop  bx                 ; BX = screen column again
        push bx

        push ax                 ; keep tile code
        mov  ax, bx
        shl  ax, 4              ; screen column * 16
        sub  ax, dx             ; minus pixel offset
        push ax                 ; parameter 1: x
        mov  ax, cx
        shl  ax, 4
        push ax                 ; parameter 2: y
        mov  bx, sp
        mov  ax, [bx+4]         ; AX = saved tile code
        push ax                 ; parameter 3: tile code
        call DrawTile
        pop  ax                 ; drop the saved tile code
.skip_tile:
        pop  bx                 ; BX = screen column
        inc  bx
        cmp  bx, VISIBLE_COLS + 1
        jb   .col_loop

        inc  cx
        cmp  cx, LEVEL_ROWS
        jb   .row_loop

        pop  si
        pop  dx
        pop  cx
        pop  bx
        pop  ax
        pop  bp
        ret  2

; ---------------------------------------------------------------------
; TILE DATA
; ---------------------------------------------------------------------
; --- Colour of each tile code (placeholder art) ---
tile_colours:
        db COL_SKY              ; 0  sky
        db COL_BROWN            ; 1  ground
        db COL_RED              ; 2  brick
        db COL_YELLOW           ; 3  ? block (coin)
        db COL_YELLOW           ; 4  ? block (mushroom)
        db COL_DGRAY            ; 5  empty block
        db COL_GREEN            ; 6  pipe top-left
        db COL_GREEN            ; 7  pipe top-right
        db COL_LGREEN           ; 8  pipe body-left
        db COL_LGREEN           ; 9  pipe body-right
        db COL_LGRAY            ; 10 stair block
        db COL_WHITE            ; 11 coin
        db COL_BLACK            ; 12 flag pole

; --- Level map: 60 columns x 12 rows, one byte per tile ---
; (small test map; the real level is designed later)
map_original:
        times 60 db 0                           ; row 0  (HUD row)
        times 60 db 0                           ; row 1
        times 60 db 0                           ; row 2
        times 60 db 0                           ; row 3
        times 60 db 0                           ; row 4
        times 60 db 0                           ; row 5
        times 60 db 0                           ; row 6
        db 0,0,0,0,0,0,0,0,0,0,3,2,3,2,0,0,0,0,0,0
        times 40 db 0                           ; row 7
        times 60 db 0                           ; row 8
        times 60 db 0                           ; row 9
        times 60 db 1                           ; row 10 (ground)
        times 60 db 1                           ; row 11 (ground)

map_working     times LEVEL_SIZE db 0           ; changes in the game