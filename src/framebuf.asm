; =====================================================================
; File    : framebuf.asm
; Module  : 5 - Off-screen frame buffer
; Note    : included by mario.asm
; =====================================================================

; Procedure : AllocFrameBuffer
; Purpose   : Shrink our memory block to 64 KB, then ask DOS for
;             4000 paragraphs (64000 bytes) for the frame buffer.
; Inputs    : none
; Outputs   : frame_seg = segment of the buffer; CF = 1 on failure
; Registers : none changed (flags only)
AllocFrameBuffer:
        push ax
        push bx
        push es

        push cs
        pop  es                 ; ES = our own segment
        mov  bx, PROGRAM_PARAS  ; keep 64 KB for ourselves
        mov  ah, 4Ah            ; DOS: resize memory block
        int  21h
        jc   .fail

        mov  bx, FRAME_PARAS    ; paragraphs wanted
        mov  ah, 48h            ; DOS: allocate memory
        int  21h
        jc   .fail
        mov  [frame_seg], ax    ; AX = segment of the new block
        clc                     ; success
        jmp  .done
.fail:
        stc                     ; failure
.done:
        pop  es
        pop  bx
        pop  ax
        ret

; Procedure : ClearFrame
; Purpose   : Fill the whole frame buffer with the sky colour using
;             one block store (REP STOSW).
; Inputs    : none
; Outputs   : none
; Registers : none changed
ClearFrame:
        push ax
        push cx
        push di
        push es

        mov  es, [frame_seg]    ; ES -> frame buffer
        xor  di, di             ; start at offset 0
        mov  ax, (COL_SKY << 8) | COL_SKY   ; two pixels per word
        mov  cx, FRAME_WORDS    ; 32000 words
        cld
        rep  stosw

        pop  es
        pop  di
        pop  cx
        pop  ax
        ret

; Procedure : FlipFrame
; Purpose   : Copy the frame buffer to video memory with one block
;             move (REP MOVSW).
; Inputs    : none
; Outputs   : none
; Registers : none changed
FlipFrame:
        push ax
        push cx
        push si
        push di
        push ds
        push es

        mov  ax, VIDEO_SEG
        mov  es, ax             ; destination = video memory
        mov  ds, [frame_seg]    ; source = frame buffer
        xor  si, si
        xor  di, di
        mov  cx, FRAME_WORDS    ; 32000 words
        cld
        rep  movsw

        pop  es
        pop  ds
        pop  di
        pop  si
        pop  cx
        pop  ax
        ret

; Procedure : WaitRetrace
; Purpose   : Wait for the start of the vertical retrace (VGA port
;             3DAh, bit 3). Temporary; Module 8 timer replaces it.
; Inputs    : none
; Outputs   : none
; Registers : none changed
WaitRetrace:
        push ax
        push dx
        mov  dx, 3DAh           ; VGA input status register
.wait_end:
        in   al, dx
        test al, 8              ; retrace in progress?
        jnz  .wait_end
.wait_start:
        in   al, dx
        test al, 8
        jz   .wait_start
        pop  dx
        pop  ax
        ret