; =====================================================================
; File    : video.asm
; Modules : 1 and 2 - DOS helpers, video mode, PutPixel, FillRect
; Note    : included by mario.asm
; =====================================================================

; Procedure : WaitForKey
; Purpose   : Wait until the user presses any key (BIOS INT 16h).
; Inputs    : none
; Outputs   : none
; Registers : none changed
WaitForKey:
        push ax
        xor  ax, ax             ; AH = 00h: wait for keystroke
        int  16h
        pop  ax
        ret

; Procedure : RestoreTextMode
; Purpose   : Switch the display back to 80x25 text mode (mode 03h).
; Inputs    : none
; Outputs   : none
; Registers : none changed
RestoreTextMode:
        push ax
        mov  ax, 0003h          ; AH=00h set mode, AL=03h text mode
        int  10h
        pop  ax
        ret

; Procedure : ExitToDos
; Purpose   : Terminate the program and return to DOS.
; Inputs    : none
; Outputs   : none (does not return)
; Registers : AX changed (program ends)
ExitToDos:
        mov  ax, 4C00h          ; AH=4Ch terminate, AL=00h return code
        int  21h

; Procedure : SetVideoMode13
; Purpose   : Switch to VGA Mode 13h (320x200, 256 colours).
; Inputs    : none
; Outputs   : none
; Registers : none changed
SetVideoMode13:
        push ax
        mov  ax, 0013h          ; AH=00h set mode, AL=13h graphics
        int  10h
        pop  ax
        ret

; Procedure : PutPixel
; Purpose   : Draw one pixel into the frame buffer.
; Inputs    : stack: x, y, colour (words), pushed in this order
; Outputs   : none
; Registers : none changed. Callee removes 3 parameters (ret 6).
; Stack     : [bp+8]=x  [bp+6]=y  [bp+4]=colour
PutPixel:
        push bp
        mov  bp, sp
        push ax
        push bx
        push di
        push es

        mov  es, [frame_seg]    ; ES -> frame buffer

        mov  bx, [bp+6]         ; BX = y
        mov  ax, bx
        shl  ax, 8              ; y * 256
        shl  bx, 6              ; y * 64
        add  ax, bx             ; y * 320
        add  ax, [bp+8]         ; + x
        mov  di, ax             ; DI = offset of the pixel

        mov  ax, [bp+4]         ; AL = colour
        mov  [es:di], al        ; write pixel

        pop  es
        pop  di
        pop  bx
        pop  ax
        pop  bp
        ret  6

; Procedure : FillRect
; Purpose   : Fill a rectangle in the frame buffer with one colour.
;             Pixels outside the screen are skipped (clipping).
; Inputs    : stack: x, y, width, height, colour (words), pushed in
;             this order. x may be negative.
; Outputs   : none
; Registers : none changed. Callee removes 5 parameters (ret 10).
; Stack     : [bp+12]=x [bp+10]=y [bp+8]=width [bp+6]=height
;             [bp+4]=colour
FillRect:
        push bp
        mov  bp, sp
        push ax
        push bx
        push cx
        push dx
        push si
        push di
        push es

        mov  es, [frame_seg]    ; ES -> frame buffer

        mov  dx, [bp+6]         ; DX = rows left to draw
        mov  si, [bp+10]        ; SI = current y
.row_loop:
        cmp  si, SCREEN_H       ; y outside 0..199? (also catches
        jae  .skip_row          ; negative y)

        mov  ax, si
        shl  ax, 8              ; y * 256
        mov  bx, si
        shl  bx, 6              ; y * 64
        add  bx, ax             ; BX = y * 320

        mov  cx, [bp+8]         ; CX = width
        mov  di, [bp+12]        ; DI = current x
        mov  al, [bp+4]         ; AL = colour
.pixel_loop:
        cmp  di, SCREEN_W       ; x outside 0..319? skip pixel
        jae  .skip_pixel
        push di
        add  di, bx             ; DI = y*320 + x
        mov  [es:di], al        ; write one pixel
        pop  di
.skip_pixel:
        inc  di                 ; next pixel to the right
        loop .pixel_loop
.skip_row:
        inc  si                 ; next row down
        dec  dx
        jnz  .row_loop

        pop  es
        pop  di
        pop  si
        pop  dx
        pop  cx
        pop  bx
        pop  ax
        pop  bp
        ret  10