// ============================================================
// Sinusplotter mit 2 Punktereihen fuer den Commodore 64
// ------------------------------------------------------------
// Zwei unabhaengige Sinuswellen werden als Punktketten ueber
// den Textbildschirm animiert:
//   - Welle 1: gelber gefuellter Kreis
//   - Welle 2: gruene Raute (etwas schneller, phasenversetzt)
//
// Assembler : KickAssembler (http://theweb.dk/KickAssembler)
// Bauen     : java -jar KickAss.jar sinusplotter.asm
// Ergebnis  : sinusplotter.prg
// Starten   : auf echter C64 / im Emulator (z.B. VICE):
//             LOAD"SINUSPLOTTER.PRG",8,1
//             RUN
// ============================================================

BasicUpstart2(main)

* = $0810

// ---- Konstanten --------------------------------------------
.const SCREEN    = $0400      // Bildschirm-RAM (40x25 Zeichen)
.const COLOR_RAM = $d800      // Farb-RAM
.const DOT1      = $51        // PETSCII: gefuellter Kreis
.const DOT2      = $57        // PETSCII: Raute
.const SPACE     = $20        // Leerzeichen
.const COL1      = 7          // gelb
.const COL2      = 5          // gruen

// ---- Zeropage-Variablen ------------------------------------
.label PHASE1    = $02
.label PHASE2    = $03
.label TMP_PHASE = $04
.label CUR_CHAR  = $05
.label CUR_COLOR = $06
.label PTR_SCR   = $fb        // $fb/$fc  Zeiger ins Bildschirm-RAM
.label PTR_COL   = $fd        // $fd/$fe  Zeiger ins Farb-RAM


// ============================================================
// Hauptprogramm
// ============================================================
main:
    lda #$93                  // Clear-Screen Steuercode
    jsr $ffd2                 // via KERNAL ausgeben
    lda #$00
    sta $d020                 // Rahmen  = schwarz
    sta $d021                 // Hintergrund = schwarz

    lda #0
    sta PHASE1
    lda #80                   // zweite Welle phasenversetzt
    sta PHASE2

main_loop:
    // Einfache Bildsynchronisation: warte bis Rasterzeile 250
wait_raster:
    lda $d012
    cmp #$fa
    bne wait_raster

    jsr clear_screen

    // -------- Welle 1 zeichnen --------
    lda PHASE1
    ldx #DOT1
    ldy #COL1
    jsr draw_wave

    // -------- Welle 2 zeichnen --------
    lda PHASE2
    ldx #DOT2
    ldy #COL2
    jsr draw_wave

    // -------- Phasen weiterdrehen --------
    inc PHASE1
    inc PHASE2
    inc PHASE2                // Welle 2 bewegt sich doppelt so schnell

    jmp main_loop


// ============================================================
// Bildschirm mit Leerzeichen fuellen (1000 Bytes = 4 x 256)
// ============================================================
clear_screen:
    ldx #0
    lda #SPACE
cs_loop:
    sta SCREEN + $000, x
    sta SCREEN + $100, x
    sta SCREEN + $200, x
    sta SCREEN + $300, x
    inx
    bne cs_loop
    rts


// ============================================================
// Eine Sinuswelle quer ueber 40 Spalten zeichnen.
//   A = Phasenoffset
//   X = Zeichen (PETSCII)
//   Y = Farbwert
// ============================================================
draw_wave:
    sta TMP_PHASE
    stx CUR_CHAR
    sty CUR_COLOR

    ldx #0                    // Spaltenzaehler 0..39
dw_loop:
    txa
    clc
    adc TMP_PHASE
    tay
    lda sintab, y             // -> Zeile 0..24
    tay

    // Zeiger auf SCREEN + zeile*40
    lda row_scr_lo, y
    sta PTR_SCR
    lda row_scr_hi, y
    sta PTR_SCR + 1
    // Zeiger auf COLOR + zeile*40
    lda row_col_lo, y
    sta PTR_COL
    lda row_col_hi, y
    sta PTR_COL + 1

    txa
    tay                       // Y = aktuelle Spalte
    lda CUR_CHAR
    sta (PTR_SCR), y
    lda CUR_COLOR
    sta (PTR_COL), y

    inx
    cpx #40
    bne dw_loop
    rts


// ============================================================
// Vorberechnete Tabellen
// ============================================================

// y*40 Offsets im Bildschirm-RAM (25 Zeilen)
row_scr_lo:
    .fill 25, <(SCREEN + i * 40)
row_scr_hi:
    .fill 25, >(SCREEN + i * 40)

// y*40 Offsets im Farb-RAM
row_col_lo:
    .fill 25, <(COLOR_RAM + i * 40)
row_col_hi:
    .fill 25, >(COLOR_RAM + i * 40)

// Sinus-Lookup: 256 Werte, Amplitude = 0..24 (ganzer Bildschirm hoch)
sintab:
    .fill 256, round(12 + 11.5 * sin(toRadians(i * 360 / 256)))
