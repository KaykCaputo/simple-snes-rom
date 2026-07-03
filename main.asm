; ==============================================================================
; MAPEAMENTO DE MEMÓRIA
; ==============================================================================
.MEMORYMAP                  ; Inicia mapa de memória
    DEFAULTSLOT 0           ; Slot padrão 0
    SLOTSIZE $8000          ; Tamanho do slot: 32KB
    SLOT 0 $8000            ; Mapeia Slot 0 em $8000
.ENDME                      ; Fim do mapa

; ==============================================================================
; MAPEAMENTO DE BANCOS
; ==============================================================================
.ROMBANKMAP                 ; Inicia mapa de bancos
    BANKSTOTAL 1            ; Total de 1 banco
    BANKSIZE $8000          ; Tamanho do banco 32KB
    BANKS 1                 ; Define 1 banco
.ENDRO                      ; Fim do mapa de bancos

; ==============================================================================
; CABEÇALHO DO CARTUCHO
; ==============================================================================
.SNESHEADER                 ; Inicia cabeçalho
    ID "SNES"               ; ID do sistema
    NAME "EXEMPLO            " ; Nome (exato 21 caracteres)
    LOROM                   ; Mapeamento LoROM
    SLOWROM                 ; Velocidade lenta
    CARTRIDGETYPE $00       ; Apenas ROM
    ROMSIZE $08             ; 32KB
    SRAMSIZE $00            ; Sem RAM
    COUNTRY $01             ; Região EUA
    LICENSEECODE $00        ; Sem licença
    VERSION $00             ; Versão 1.0
.ENDSNES                    ; Fim cabeçalho

; ==============================================================================
; CÓDIGO PRINCIPAL
; ==============================================================================
.BANK 0 SLOT 0              ; Banco 0, Slot 0
.ORG $0000                  ; Início em offset 0

Reset:                      ; Ponto de início
    sei                     ; Desabilita interrupções
    clc                     ; Limpa Carry
    xce                     ; Modo Nativo
    rep #$38                ; Registradores 16-bit
    ldx #$1FFF              ; Carrega stack
    txs                     ; Define stack pointer
    sep #$20                ; A volta a 8-bit

    lda #$80                ; Prepara Force Blank
    sta $2100               ; Aplica desligamento

    stz $2121               ; Zera endereço CGRAM
    stz $2122               ; Cor fundo Low
    stz $2122               ; Cor fundo High
    lda #$1F                ; Vermelho Max
    sta $2122               ; Escreve Low
    lda #$00                ; Verde/Azul
    sta $2122               ; Escreve High

    lda #$80                ; Incremento VRAM
    sta $2115               ; Configura VMAIN
    ldx #$0000              ; Endereço 0
    stx $2116               ; Define VRAM ADR

    ldx #16                 ; Loop 16 bytes
TileVazio:                  ; Tile invisível
    stz $2118               ; Grava Low
    stz $2119               ; Grava High
    dex                     ; Decrementa X
    bne TileVazio           ; Repete

    ldx #8                  ; Loop 8 words
TileSolido:                 ; Tile sólido
    lda #$FF                ; Cor preenchida
    sta $2118               ; Grava Low
    sta $2119               ; Grava High
    dex                     ; Decrementa X
    bne TileSolido          ; Repete

    lda #$04                ; Endereço BG1
    sta $2107               ; Define BG1SC
    ldx #$0400              ; Mapa em $0400
    stx $2116               ; Define VRAM ADR
    ldx #1024               ; Tamanho 32x32
LimparMapa:                 ; Limpa tela
    stz $2118               ; Zera Tile Low
    stz $2119               ; Zera Tile High
    dex                     ; Decrementa
    bne LimparMapa          ; Repete

    ldx #$0450              ; Posição central
    stx $2116               ; Define VRAM ADR
    lda #$01                ; Tile id 1
    sta $2118               ; Grava Low
    stz $2119               ; Grava High

    lda #$01                ; Modo de vídeo
    sta $2105               ; Define BGMODE 1
    lda #$01                ; Habilita BG1
    sta $212C               ; Define TM
    lda #$0F                ; Brilho
    sta $2100               ; Liga tela

Loop:                       ; Laço infinito
    jmp Loop                ; Mantém execução

Empty:                      ; Handler vazio
    rti                     ; Retorna

; ==============================================================================
; VETORES
; ==============================================================================
.SNESNATIVEVECTOR           ; Vetores Nativos
    COP     Empty           ; Co-Processor
    BRK     Empty           ; Break
    ABORT   Empty           ; Abort
    NMI     Empty           ; NMI
    IRQ     Empty           ; IRQ
.ENDNATIVEVECTOR            ; Fim Nativos

.SNESEMUVECTOR              ; Vetores Emulação
    COP     Empty           ; Co-Processor
    ABORT   Empty           ; Abort
    NMI     Empty           ; NMI
    RESET   Reset           ; Reset
    IRQBRK  Empty           ; IRQ/BRK
.ENDEMUVECTOR               ; Fim Emulação