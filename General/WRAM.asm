; ===============================================================================

; WRAM Map
; WIP will eventually replace the WRAM.log

; https://github.com/spannerisms/jpdasm/blob/master/symbols_wram.asm
; Other sources to look at:
; https://www.p4plus2.com/Zelda%20Dissasembly.txt
; https://www.p4plus2.com/zelda/ram.php

; ===============================================================================

; Shorthand legend:
; Addr = Address
; Anc = Ancilla
; APU = Audio Processing Unit
; AUX = Auxiliary
; BG = Background
; BL = Bottom Left
; BR = Bottom Right
; Calc = Calculate/Calculation
; Cam = Camera
; CGRAM = Color Generator RAM
; Coord = Coordinate
; Decomp = Decompress/Decompression
; Des = Designation
; Diff = Difference
; Dir = Direction
; DMA = Direct Memory Access
; Dun = Dungeon
; DWall = Diagonal Wall
; GFX = Graphics
; H = Horizontal
; HDMA = Horizontal Direct Memory Access
; HV = H/V or Horizontal/Vertical
; Init = Initial
; IO = I/O or Input/Output
; IRQ = Interupt ReQuest
; NMI = Non-Maskable Interupt
; Num = Number
; Manip = Manipulate/Manipuable
; MULT = Multiply/Multiplication
; OAM = Object Attribute Memory
; Obj = Object
; OW = Overworld
; Poly = Polyhedral
; Pos = Position
; PPU = Picture Processing Unit
; Ptr = Pointer
; SFX = Sound Effects
; Src = Source
; TL = Top Left
; TM = Tile Map
; TR = Top Right
; V = Vertical
; Val = Value
; VRAM = Video RAM
; WRAM = Work RAM

; ===============================================================================
; Start of bank 0x7E and direct page memory
; ===============================================================================
struct WRAM $7E0000
{
    ; ===========================================================================
    ; Page 0x00
    ; ===========================================================================

    ; Note that these addresses are only one byte and you can assume that they
    ; are $7E00XX where XX is the byte address you see below. These can
    ; technically change to a different direct page however ALTTP never makes
    ; use of changing the direct page feature and leaves it at #$0000 the
    ; entire game.

    ; $00[0x10] - (Main)
    .Work: skip $10
        ; Generic work RAM. Used for temporary calculations. Should not be used
        ; for anything that needs to be used accross multiple frames.

    ; $10[0x01] - (Main)
    .Module: skip $01
        ; Main Module index. This controls which top level subprogram
        ; we're currently in.
        ; 0x00 - Triforce / Zelda startup screens
        ; 0x01 - Game Select screen
        ; 0x02 - Copy Player Mode
        ; 0x03 - Erase Player Mode
        ; 0x04 - Name Player Mode
        ; 0x05 - Loading Game Mode
        ; 0x06 - Pre Dungeon Mode
        ; 0x07 - Dungeon Mode
        ; 0x08 - Pre Overworld Mode
        ; 0x09 - Overworld Mode
        ; 0x0A - Pre Overworld Mode (special overworld)
        ; 0x0B - Overworld Mode (special overworld)
        ; 0x0C - Unused. Was likely intended for a screen transition effect when
        ;        entering a dungeon.
        ; 0x0D - Unused. Was likely intended for a screen transition effect when
        ;        exiting a dungeon.
        ; 0x0E - Text Mode/Item Screen/Map
        ; 0x0F - Closing Spotlight
        ; 0x10 - Opening Spotlight
        ; 0x11 - Happens when you fall into a hole from the OW.
        ; 0x12 - Death Mode
        ; 0x13 - Boss Victory Mode (refills stats)
        ; 0x14 - History Mode
        ; 0x15 - Module for Magic Mirror
        ; 0x16 - Module for refilling stats after boss.
        ; 0x17 - Restart mode (save and quit)
        ; 0x18 - Ganon exits from Agahnim's body. Chase Mode.
        ; 0x19 - Triforce Room scene
        ; 0x1A - End sequence
        ; 0x1B - Screen to select where to start from (House, sanctuary, etc.)

    ; $11[0x01] - (Main)
    .Submodule: skip $01
        ; Submodule Index (See $B0)

    ; $12[0x01] - (NMI)
    .NMIWaitFlag: skip $01
        ; NMI Boolean. If set to zero, the game will wait at a certain loop until
        ; NMI executes. The NMI interrupt generally sets it to one after it's
        ; done so that the game can continue doing things other than updating
        ; the screen. This prevents the NMI updates from running more than once
        ; per frame, preventing lag and preventing lost player input.

    ; $13[0x01] - (Main, NMI)
    .Brightness: skip $01
        ; Mirror of INIDISP, which controls the screen brightness and force blank
        ; status.

    ; $14[0x01] - (Main, NMI, Tilemap)
    .BGTileMapUpdateFlag: skip $01
        ; Value based flag, that if nonzero, causes the tilemap to update from
        ; one of several source addresses. Some are in WRAM, most are in ROM.
        ; However, the WRAM address $1002 is the most common value used as the
        ; source address buffer. The others are used for highly specific parts
        ; of the game code, such as the intro. See Stripes14_SourceAddress and
        ; HandleStripes14.
        ; 0x01 - $001002 WRAM $1002
        ;        Used to make small dynamic tilemap changes like opening a
        ;        chest, using a shovel, lighting a torch, hiting a crystal
        ;        switch, opening a bomb wall, unlocking key doors, etc. 
        ; 0x02 - $001000 WRAM $1000
        ;        USUSED
        ; 0x03 - $0CDD6D IntroLogoTilemap
        ;        Used to upload the "The Legend of Zelda A Link to the Past"
        ;        text onto BG1.
        ; 0x04 - $00021B WRAM $021B
        ;        UNUSED
        ; 0x05 - $0CE7BF NamePlayerTilemap
        ;        Used to draw the "REGISTER YOUR NAME" menu screen.
        ; 0x06 - $0CE2A8 FileSelectTilemap
        ;        Used to draw the "PLAYER SELECT" menu screen.
        ; 0x07 - $0CE63C FileSelectCopyFileTilemap
        ;        Used to draw the "COPY PLAYER" menu screen.
        ; 0x08 - $0CE456 FileSelectKILLFileTilemap
        ;        Used to draw the "ERASE PLAYER" menu screen.
        ; 0x09 - $0EDA9C DungeonMap_BG3Tilemap

    ; $15[0x01] - (CGRAM, Main, NMI)
    .CGRAMUpdateFlag: skip $01
        ; Flag indicating to update CGRAM (0x200 bytes)

    ; $16[0x01] - (Main, NMI, Tilemap)
    .BG3TileMapUpdateFlag: skip $01
        ; Flag indicating to update the HUD portion of the BG3 tilemap with
        ; source address $7EC700 (0x14A bytes).

    ; $17[0x01] - (GFX, Main, NMI)
    .SpecialDMARoutine: skip $01
        ; A DMA routine index used to run a sepecialized subroutine to execute
        ; during NMI. Most values perform a VRAM DMA transfer. Many of the
        ; CHR-upload entries are graphics-loader implementation steps rather
        ; than distinct player actions.
        ; 0x00 - NMI_UploadTilemap_doNothing
        ;        Does nothing and returns. Default/no specialized transfer.
        ; 0x01 - NMI_UploadTilemap
        ;        Uploads 0x0800 bytes from the raw tilemap buffer at $1000 to a
        ;        VRAM destination selected by $0116.
        ;        Ex: Dungeon room-quadrant tilemap updates, including room
        ;        loading and restoring the room after closing the dungeon map.
        ; 0x02 - NMI_UploadBg3Text
        ;        Uploads 0x07E0 bytes of staged text data:
        ;            $7F0000 -> VRAM 0x7C00
        ;        Ex: Text-box text and border redraws while dialogue is shown.
        ; 0x03 - NMI_UpdateScrollingOwMap
        ;        Consumes the large-overworld scrolling DMA list at $1100.
        ;        Ex: While walking through a large overworld area, updates
        ;        the incoming Tile16 row or column after the camera crosses a
        ;        16x16-pixel Tile16 boundary.
        ; 0x04 - NMI_UploadSubscreenOverlay
        ;        Uploads the complete 0x2000-byte subscreen-overlay tilemap from
        ;        $7F2000-$7F3FFF using VRAM targets prepared at $7F4000.
        ;        Ex: Loading or rebuilding an overworld/special-overworld
        ;        subscreen overlay.
        ; 0x05 - NMI_UpdateMovingWallTilemap
        ;        Uploads two 0x0040-byte vertical-stride tilemap strips from
        ;        $7EC880 and $7EC8C0.
        ;        Ex: Moving-wall dungeon effects.
        ; 0x06 - NMI_DoNothing
        ;        Does nothing and returns. No vanilla player-visible use
        ;        identified. ZScream Custom Overworld: Used in custom
        ;        overworld ASM.
        ; 0x07 - NMI_LightWorldMode7Tilemap
        ;        Builds the Light World Mode 7 map tilemap from ROM data in
        ;        Bank 0x0A through 0x80 separate 0x0020-byte DMA transfers.
        ;        Ex: Opening the Light World overworld map.
        ; 0x08 - NMI_UpdateLeftBg2Tilemaps
        ;        Uploads two 0x0800-byte tilemap halves:
        ;            $7F0000 -> VRAM 0x0000
        ;            $7F0800 -> VRAM 0x0800
        ;        Ex: Drawing or redrawing the left half of the dungeon-map
        ;        layout tilemap.
        ; 0x09 - NMI_UpdateBgChrSlots_3_to_4
        ;        Uploads 0x1000 bytes of staged CHR data:
        ;            $7F0000 -> VRAM 0x2C00
        ;        Ex: One phase of loading transition/auxiliary dungeon or
        ;        overworld graphics after an area change.
        ; 0x0A - NMI_UpdateBgChrSlots_5_to_6
        ;        Uploads 0x1000 bytes of staged CHR data:
        ;            $7F1000 -> VRAM 0x3400
        ;        Ex: The following phase of the same auxiliary graphics-load
        ;        process used during area and room transitions.
        ; 0x0B - NMI_UpdateChrHalfSlot
        ;        Uploads 0x0400 bytes:
        ;            $7F1000 -> VRAM 0xXX00
        ;        XX is supplied by $0116, which is written as the high byte of
        ;        the VRAM word address.
        ;        Ex: Loading one partial CHR/GFX slot when only a small
        ;        graphics-sheet update is needed.
        ; 0x0C - NMI_UploadSubscreenOverlay_secondHalf
        ;        Uploads the second 0x1000-byte half of the subscreen overlay:
        ;            $7F3000 -> targets from the second half of $7F4000.
        ;        Ex: Completing a split overlay upload over multiple frames.
        ; 0x0D - NMI_UploadSubscreenOverlay_firstHalf
        ;        Uploads the first 0x1000-byte half of the subscreen overlay:
        ;            $7F2000 -> targets from the first half of $7F4000.
        ;        Ex: Beginning a split overlay upload over multiple frames.
        ; 0x0E - NMI_UpdateChr_Bg0
        ;        Uploads 0x1000 bytes:
        ;            $7F0000 -> VRAM 0x2000.
        ;        Ex: Graphics-loader update for the engine's BG0 CHR slot.
        ; 0x0F - NMI_UpdateChr_Bg1
        ;        Uploads 0x1000 bytes:
        ;            $7F0000 -> VRAM 0x2800.
        ;        Ex: graphics-loader update for the engine's BG1 CHR slot.
        ; 0x10 - NMI_UpdateChr_Bg2
        ;        Uploads 0x1000 bytes:
        ;            $7F0000 -> VRAM 0x3000.
        ;        Ex: Graphics-loader update for the engine's BG2 CHR slot.
        ; 0x11 - NMI_UpdateChr_Bg3
        ;        Uploads 0x1000 bytes:
        ;            $7F0000 -> VRAM 0x3800.
        ;        Ex: Graphics-loader update for the engine's BG3 CHR slot.
        ; 0x12 - NMI_UpdateChr_Spr0
        ;        Uploads 0x0800 bytes:
        ;            $7F0000 -> VRAM 0x4400.
        ;        Ex: Graphics-loader update for engine sprite CHR slot 0.
        ; 0x13 - NMI_UpdateChr_Spr2
        ;        Uploads 0x1000 bytes:
        ;            $7F0000 -> VRAM 0x5000.
        ;        Ex: Graphics-loader update for engine sprite CHR slot 2.
        ; 0x14 - NMI_UpdateChr_Spr3
        ;        Uploads 0x1000 bytes:
        ;            $7F0000 -> VRAM 0x5800.
        ;        Ex: Graphics-loader update for engine sprite CHR slot 3.
        ; 0x15 - NMI_DarkWorldMode7Tilemap
        ;        Applies a 0x0400-byte scattered Mode 7 tilemap update from the
        ;        Dark World map data staged at $1000-$13FF.
        ;        Ex: Opening the overworld map while in the Dark World.
        ; 0x16 - NMI_UpdateBg3ChrForDeathMode
        ;        Uploads Game Over/death-mode graphics in two transfers:
        ;            $7E2000 -> VRAM 0x7800, 0x0800 bytes
        ;            $7E3400 -> VRAM 0x7D00, 0x0600 bytes
        ;        Ex: The Game Over sequence when Link does not revive from a
        ;        bottled fairy.
        ; 0x17 - NMI_UpdateBarrierTileChr
        ;        Uploads 0x0100 bytes:
        ;            $7F0000 -> VRAM 0x3D00.
        ;        Ex: Changing the dungeon crystal-peg / blue-orange barrier
        ;        graphics after activating a crystal switch.
        ; 0x18 - NMI_UpdateStarTiles
        ;        Uploads 0x0040 bytes:
        ;            $7F0000 -> VRAM 0x3ED0.
        ;        Ex: Updating Star Tile graphics after stepping on or moving
        ;        a Star Tile in a dungeon.

    ; $18[0x01] - (GFX, Main, NMI)
    .GFXUpdateFlag: skip $01
        ; If nonzero, will read from a buffer starting at $001100, which will
        ; indicate a series of 1 or more packets of data to transfer of VRAM.
        ; Each packet is limited to at most 0xff bytes. The usage of this
        ; flag and buffer interface is known to be limited to the dungeon
        ; module. Note that the buffer $001100 can also be used differently
        ; with some of the specialized routines that $17 can utilize.

    ; $19[0x01] - (GFX, Main, NMI)
    .VRAMIncrementalUpload: skip $01
        ; Used to gradually upload 0x2000 bytes of prepared transition CHR/GFX
        ; across multiple frames during overworld transitions, dungeon warps,
        ; falling-floor transitions, and mosaic transitions.
        ; When nonzero, NMI performs one 0x0200-byte DMA transfer:
        ;   Source:      $7F:[IncrementalUploadBuffer]
        ;   Destination: VRAM word address 0xXX00, where XX is this value.
        ;                Equivalently, VRAM byte address 0xXX00 * 2.
        ;
        ; Vanilla Graphics_IncrementalVRAMUpload uses VRAMIncrementalUploadStep
        ; to schedule up to 16 consecutive 0x0200-byte chunks:
        ;   $7F0000 -> VRAM byte address 0xA000
        ;   $7F0200 -> VRAM byte address 0xA200
        ;   ...
        ;   $7F1E00 -> VRAM byte address 0xBE00

    ; $1A[0x01] - (Main)
    .FrameCounter: skip $01
        ; Frame Counter that, given its 8-bit size, wraps after 255 back to 0.
        ; It is often used for calculating timing delays.
        ; Example: Generate a sparkle effect if the value of $1A & 0x07 is zero.
        ; This would produce a sparkle effect once every eight frames.

    ; $1B[0x01] - (Dungeon, Overworld)
    .IsIndoors: skip $01
        ; Flag that is set to 1 if the player is in indoors and 0 otherwise.

    ; $1C[0x01] - (Main, NMI)
    .MainScreenDes: skip $01
        ; Main Screen Designation. To be written to SNES.BGAndOBJEnableMainScreen
        ; during NMI.
        ; ...o 4321
        ; o - OAM layer enabled
        ; 1 - BG1 enabled
        ; 2 - BG2 enabled
        ; 3 - BG3 enabled
        ; 4 - BG4 enabled

    ; $1D[0x01] - (Main, NMI)
    .SubScreenDes: skip $01
        ; Sub Screen Designation. To be written to SNES.BGAndOBJEnableSubScreen
        ; during NMI.
        ; ...o 4321
        ; o - OAM layer enabled
        ; 1 - BG1 enabled
        ; 2 - BG2 enabled
        ; 3 - BG3 enabled
        ; 4 - BG4 enabled

    ; $1E[0x01] - (Main, NMI)
    .MainWindowMaskDes: skip $01
        ; Window Mask Activation. To be written to SNES.WindowMaskDesMainScreen
        ; during NMI.

    ; $1F[0x01] - (Main, NMI)
    .SubWindowMaskDes: skip $01
        ; Subscreen Window Mask Activation. To be written to
        ; SNES.WindowMaskDesSubScreen during NMI.

    ; $20[0x02] - (Player)
    .PlayerYCoord: skip $02
        ; Player's Y-Coordinate (mirrored at $0FC4).

    ; $22[0x02] - (Player)
    .PlayerXCoord:
        ; Player's X-Coordinate (mirrored at $0FC2).

    ; $22[0x01] - (Attract)
    .AttractModule: skip $01
        ; Used as a step counter for the attract mode.

    ; $23[0x01] - (Attract)
    .AttractSubModule: skip $01
        ; Indicates the current sequence being run, such as the mode 7 zoom in,
        ; or the maiden being teleported to the Dark World.

    ; $24[0x02] - (Dungeon, Overworld)
    .PlayerZCoord: skip $01
        ; 0xFFFF usually, but if the Player is elevated off the ground it is
        ; considered to be his Z coordinate. That is, it's his height off of
        ; the ground.

    ; $25[0x01] - (Attract)
    .AttractZoomControl: skip $01
        ; During the mode 7 zoom in on Hyrule Castle, this acts as a barrier
        ; for another counter ($0637) that toggles between 0 and 1 every other
        ; frame. When 0, $0637 is decremented and the zoom is increased
        ; slightly. In effect, this is to control the rate of the zooming.

    ; $26[0x01] - (Player)
    .PlayerPushDir:
        ; The direction(s) that Player is pushing against.
        ; ----udlr
        ; u - Up
        ; d - Down
        ; l - Left
        ; r - Right

    ; $26[0x01] - (Attract)
    .Attract2bppGFXIndex: skip $01
        ; Indicates the current 2bpp graphic. Always a multiple of 2, because it
        ; indexes an array of words.

    ; $27[0x01] - (Player)
    .PlayerYCollisionRecoil:
        ; The player's Y Recoil. This will be reset every frame Player is not
        ; in recoil state.

    ; $27[0x01] - (Attract)
    .AttractNextLegendFlag: skip $01
        ; Flag indicating whether to display a new 2bpp graphic.

    ; $28[0x01] - (Player)
    .PlayerXCollisionRecoil:
        ; The player's X Recoil. This will be reset every frame Player is not
        ; in recoil state.

    ; $28[0x01] - (Attract)
    .AttractAgahXCoord: skip $01
        ; Agahnim's base X coordinate relative to the screen.

    ; $29[0x01] - (Player)
    .PlayerZRecoil:
        ; The player's Z Recoil. This will be reset every frame Player is not
        ; in recoil state.

    ; $29[0x01] - (Attract)
    .AttractAgahYCoord: skip $01
        ; Agahnim's base Y coordinate relative to the screen.

    ; $2A[0x01] - (Player)
    .PlayerYSubCoord:
        ; The player's subpixel Y coordinate
    
    ; $2A[0x01] - (Attract, OAM)
    .AttractDynamicOAMIndex: skip $01
        ; Used as a index to dynamically allocate OAM to sprites drawn during
        ; the attract sequence.

    ; $2B[0x01] - (Player)
    .PlayerXSubCoord: skip $01
        ; The player's subpixel X coordinate

    ; $2C[0x01] - (Player, Junk)
    .Junk_2C:
        ; Only written to in one place in player code, and it's always a zero.
        ; Given the limited scope of this use compared to the one below, it
        ; could be considered Free RAM, so long as there's an understanding
        ; that its use is shared with attract mode (see AttractThroneTimer).

    ; $2C[0x01] - (Attract)
    .AttractThroneTimer: skip $01
        ; Used as a countdown timer on the throne room screen. When it reaches
        ; 0x1e, it is used to begin the fade to the next scene by decreasing the
        ; brightness by one on frames where this variable has an even value.

    ; $2D[0x01] - (Player)
    .PlayerAnimationTimer:
        ; Acts as a timer for certain animations to advance PlayerAnimationStep.
        ; Used for walking, dashing, swimming, pushing, and pulling.

    ; $2D[0x02] - (Attract)
    .AttractOAMSizePtr: skip $01
        ; Used by Attract_DrawSpriteSet as the pointer to the OAM high data.

    ; $2E[0x01] - (Player, OAM)
    .PlayerAnimationStep: skip $01
        ; Acts as the animation step for certain player movement animations.
        ; Used for walking, dashing, swimming, pushing, and pulling.

    ; $2F[0x01] - (Player)
    .PlayerHeading: skip $01
        ; 0 - up
        ; 2 - down
        ; 4 - left
        ; 6 - right.
        ; The direction the player is currently facing. Other values should be
        ; considered invalid.

    ; $30[0x01] - (Player)
    .PlayerYVelocity:
        ; When the player is moving down or up, this is the signed number of
        ; pixels that his Y coordinate will change by.

    ; $30[0x02] - (Attract)
    .AttractMisc1: skip $01
        ; Used to keep track of the maiden and soldier's X position while
        ; walking out of the prison.
        ; Used as the Y coordinate of the maiden as she floats above the
        ; altar in the warp scene.
        ; Used as an index to manually place tiles when building BG2
        ; tilemaps and as the destination pointer for a generic DMA
        ; helper function.

    ; $31[0x01] - (Player)
    .PlayerXVelocity: skip $01
        ; Same as PlayerYVelocity except it's for X coordinates.

    ; $32[0x02] - (Player)
    .PlayerLedgeHopSearchCoord:
        ; Temporary 16-bit coordinate used while finding a valid landing
        ; location for a ledge hop. Depending on the hop routine, the pair
        ; is subsequently reused as the travel distance from the original
        ; coordinate to the selected landing location. That distance indexes
        ; tables for recoil velocity, Z velocity, hop duration, or
        ; landing-position adjustment.
        ; Initially saves Link's coordinate on the axis being searched:
        ;   - PlayerYCoord during north/south and vertical landing checks
        ;   - PlayerXCoord during horizontal landing checks

    ; $32[0x01] - (Attract)
    .AttractMiscTimer: skip $01
        ; Used to control play the angry soldier noise every 48 frames while
        ; the soldiers are leading the maiden in the prision away.
        ; Used to control the animation frame and position of the maiden
        ; being warped by Agahnim.

    ; $33[0x01] - (Attract)
    .AttractSoldierAnimation: skip $01
        ; This controls the animation frame the soldiers use while leading
        ; the maiden in the prision away.

    ; $34[0x01] - (Attract)
    .AttractAgahCueFlag: skip $01
        ; Nonzero when the two soldiers during the 'Zelda in
        ; Prison' sequence are on the screen still. Zero when they leave,
        ; causing advancement to the next subsequence of this sequence
        ; (Agahnim walking towards Zelda's cell and the text appearing.)

    ; $35[0x03] - (Free)
    .Free_35: skip $03
        ; Free RAM

    ; $38[0x02] - (Player)
    .PlayerOuterDiagonalWall: skip $02
        ; Set when going up diagonal walls. It's a bitfield for tiles type
        ; 0x18-0x1B.
        ; .... abcd
        ; a - South east
        ; b - South west
        ; c - North east
        ; d - North west
        ; SEE TILE ACT NOTES

    ; TILE ACT NOTES
    ; For tile act bitfields, each property is flagged with 4 bits.
    ; These bits indicate which tile8 relative the player the tile was found.
    ;  a b
    ;   P
    ;  c d
    ;
    ;   a - Found to the north west
    ;   b - Found to the north east
    ;   c - Found to the south west
    ;   d - Found to the south east
    ;   P - Player

    ; $3A[0x01] - (Input)
    .BAndYInputField: skip $01
        ; Bitfield for the B and Y buttons.
        ; hymuunub
        ; b - B button was pressed this frame, and not held down during the
        ;     previous frame.
        ; m - Checked in one place, but not sure if it's ever set.
        ; n - Possible to be set, but not sure what it does
        ; h - The B button has been held down for one or more frames.
        ; u - Unused.
        ; y - The Y button has been held down for one or more frames.

    ; $3B[0x01] - (Input)
    .AInputField: skip $01
        ; Bitfield for the A button
        ; auuduuuu
        ; a - The A button is down.
        ; u - Unused.
        ; d - Debug flag. Checked in one place, but never set.

    ; $3C[0x02] - (Player, Cutscene)
    .MedallionReceptionTimer:
        ; A countdown used while the player receives the Ether or Bombos
        ; Medallion. Initialized to 0x00C0 for Ether and 0x00E0 for Bombos.
        ; Also overlaps the Desert Palace tablet delay, which initializes the
        ; low byte at $3C to 0x01 before Link_PerformDesertPrayer.

    ; $3C[0x01] - (Input)
    .SwordAnimationStep: skip $01
        ; An animation step counter for sword swings. Doubles as a counter for
        ; how many frames the B button has been held and it set to 0x90 when
        ; performing a spin attack.
        ; ssss tttt
        ;   s - Set to 9 on spin attack release.
        ;   t - How many frames the B button has been held, approximately.

    ; $3D[0x01] - (Player, OAM)
    .SwordAnimationTimer: skip $01
        ; A delay timer for the spin attack. Used between shifts to make the
        ; animation flow with the flash effect. Also used for delays between
        ; different graphics when swinging the sword.

    ; $3E[0x01] - (Player)
    .PlayerCalcYLow: skip $01
        ; Y coordinate related variable (low byte).

    ; $3F[0x01] - (Player)
    .PlayerCalcXLow: skip $01
        ; X coordinate related variable (low byte).

    ; $40[0x01] - (Player)
    .PlayerCalcYHigh:
        ; Y coordinate related variable (high byte).

    ; $40[0x01] - (Attract)
    .AttractMaidenXCoordCache: skip $01
        ; Used to cache the attract prison maiden's X coord. Used to
        ; determine whether the maiden is offscreen and should be drawn
        ; or not.

    ; $41[0x01] - (Player)
    .PlayerCalcXHigh: skip $01
        ; X coordinate related variable (high byte).

    ; $42[0x01] - (Player)
    .PlayerObstructedV: skip $01
        ; A bitfield that when zero indicates vertical movement is obstructed.
        ; Bits 2 and 3 will only ever be set to 0 in this variable.
        ; .... udlr
        ;   u - upwards
        ;   d - downwards
        ;   l - leftwards
        ;   r - rightwards

    ; $43[0x01] - (Player)
    .PlayerObstructedH: skip $01
        ; A bitfield that when zero indicates horizontal movement is obstructed.
        ; Bits 1 and 0 will only ever be set to 0 in this variable.
        ; .... udlr
        ;   u - upwards
        ;   d - downwards
        ;   l - leftwards
        ;   r - rightwards

    ; $44[0x01] - (Player)
    .PlayerOAMOffsetY: skip $01
        ; A Y offset to the player's OAM draw when performing certain actions
        ; that would otherwise make them appear to be "off center" from their
        ; true coordinates. This includes attacking with the sword, lifting
        ; objects, and using the bug net. It is also set to 0x80 on occasions
        ; where the game needs to hide the player sprite offscreen while
        ; loading, usually when exiting dungeons.

    ; $45[0x01] - (Player)
    .PlayerOAMOffsetX:
        ; An X offset to the player's OAM draw when performing certain actions
        ; that would otherwise make them appear to be "off center" from their
        ; true coordinates. This includes attacking with the sword, lifting
        ; objects, and using the bug net. This one also has an additional offset
        ; applied in comparison to the Y offset, when jumping off diagonal down
        ; ledges. It is also set to 0x80 on occasions where the game needs to
        ; hide the player sprite offscreen while loading, usually when exiting
        ; dungeons.

    ; $45[0x03] - (Polyhedral)
    .PolyVertexSource: skip $01
        ; Signed 3-component source vertex loaded from the active polyhedral shape.

    ; $46[0x01] - (Player)
    .PlayerRecoilTimer: skip $01
        ; A countdown timer that incapacitates the player when damaged or in
        ; recoil state. If nonzero, no movement input is recorded for the player.

    ; $47[0x01] - (Player)
    .WeapponTinkTimer: skip $01
        ; Weapon tink spark timer.

    ; $48[0x02] - (Polyhedral)
    .PolyProjectedCoordA:
        ; 16-bit rotation intermediate, then first projected screen-coordinate result.

    ; $48[0x01] - (Player, OAM)
    .PlayerPushAction: skip $01
        ; If set, when the A button is pressed, the player sprite will enter the
        ; "grabbing at something" state.
        ; Bitfield for push actions
        ; s... dbpt
        ;   s - statue/somaria
        ;   d - pushing door
        ;   b - push block
        ;   p - pushing
        ;   t - harder push

    ; $49[0x02] - (Player)
    .PlayerForceMove: skip $01
        ; This address is written to make the player move in any given direction.
        ; When indoors. In dungeons it is cleared every frame. When outdoors, it 
        ; is not cleared every frame. This works by overwriting the joypad input,
        ; resulting in the ability to write values that aren't actually possible
        ; normally on the joypad such as pressing up and down at the same time.
        ; This can lead to some weird behavior such as walking west while facing
        ; east, or having more than one value give the same direction.
        ; .... udlr
        ; u - Up
        ; d - Down
        ; l - Left
        ; r - Right
        ; 0x00 - Nothing
        ; 0x01 - East
        ; 0x02 - West
        ; 0x03 - West (facing East)
        ; 0x04 - South
        ; 0x05 - South East
        ; 0x06 - South West
        ; 0x07 - South West
        ; 0x08 - North
        ; 0x09 - North East
        ; 0x0A - North West
        ; 0x0B - North West
        ; 0x0C - North (facing south)
        ; 0x0D - North East (facing south)
        ; 0x0E - North West (facing south)
        ; 0x0F - North West (facing south)

    ; $4A[0x02] - (Polyhedral)
    .PolyProjectedCoordB: skip $01
        ; 16-bit rotation intermediate, then second projected screen-coordinate result.

    ; $4B[0x01] - (Player)
    .PlayerVisible: skip $01
        ; The player's visibility status. If set to 0x0C, the player will
        ; disappear.

    ; $4C[0x02] - (Polyhedral)
    .PolyProjectionDepth:
        ; 16-bit rotated depth value used as the projection divisor/scaling term.

    ; $4C[0x01] - (Item)
    .CapeDrainTimer: skip $01
        ; Counter that decreases every frame when the Cape is in use. Starts at
        ; 4 and counts down to 0. When it reaches 0, your magic meter is
        ; decremented based on whether you have full or 1/2 magic. There's a
        ; table in Bank 07 that determines this.

    ; $4D[0x01] - (Player)
    .PlayerAuxState: skip $01
        ; An Auxiliary player handler. Used to handle states that happen to the
        ; player rather than are caused by the player.
        ; As far as I know:
        ; 0x00 - Ground state (normal)
        ; 0x01 - Ordinary rebound/recoil or water-to-land hop.
        ;        Causes PlayerState handling to enter the 0x02 recoil state. When
        ;        set, prevents the player from falling off a ledge.
        ;        This also acts as a flag to indicate we are jumping in or out of
        ;        water from or to a regular ground tile.
        ; 0x02 - Ledge Jump / Scripted Aerial-transition. Set when jumping off
        ;        ledges and by the Quake airborne sequence.
        ; 0x04 - Waterfall Ledge Jump. Set when swimming and then you try to
        ;        jump of a ledge. Which, in practice, only happens when jumping
        ;        off a south facing waterfall. This causes the PlayerHopZSpeed1
        ;        and PlayerHopZSpeed2 to be set to 0x0E instead of 0x014.

    ; $4E[0x01] - (Dungeon)
    .DunTransitionLand: skip $01
        ; This indicates broadly the tile attribute of the location that the
        ; player lands on after the transition. It can only take on a value
        ; between 0 through 4.
        ; 0x00 - 0x00 (nothing), 0x09 (shallow water)
        ; 0x01 - 0x80, 0x81, 0x90, 0x91, 0xA0, 0xA1, 0xB0, 0xB1,
        ;        0xC0, 0xC1, 0xD0, 0xD1, 0xE0, 0xE1, 0xF0, 0xF1
        ;        (Normal doors)
        ; 0x02 - 0x82, 0x83, 0x92, 0x93, 0xA2, 0xA3, 0xB2, 0xB3,
        ;        0xC2, 0xC3, 0xD2, 0xD3, 0xE2, 0xE3, 0xF2, 0xF3
        ;        (shutter doors and key doors), and any values not covered
        ;        by the other tile attribute numbers.
        ; 0x03 - 0x84, 0x85, 0x88, 0x89, 0x94, 0x95, 0x98, 0x99,
        ;        0xA4, 0xA5, 0xA8, 0xA9, 0xB4, 0xB5, 0xB8, 0xB9,
        ;        0xC4, 0xC5, 0xC8, 0xC9, 0xD4, 0xD5, 0xD8, 0xD9,
        ;        0xE4, 0xE5, 0xE8, 0xE9, 0xF4, 0xF5, 0xF8, 0xF9
        ;        (layer switch doors)
        ; 0x04 - 0x86, 0x87, 0x96, 0x97, 0xA6, 0xA7, 0xB6, 0xB7,
        ;        0xC6, 0xC7, 0xD6, 0xD7, 0xE6, 0xE7, 0xF6, 0xF7
        ;        (Lower layer shutter doors)

    ; $4E[0x01] - (Polyhedral)
    .PolyFaceHeader: skip $01
        ; Bit 7 is a back-face/reversal permission flag.
        ; Bits 0-6 provide the face vertex count.

    ; $4F[0x01] - (Polyhedral)
    .PolyFaceColorDescriptor:
        ; Foreground and background shade/mask selectors for the active face.

    ; $4F[0x01] - (Player, SFX)
    .DashSFXTimer: skip $01
        ; Index for creating the dashing sound effect. If frozen to a single
        ; value, no sound occurs.

    ; $50[0x08] - (Polyhedral)
    .PolyTrigFactors: skip $08
        ; Signed sine/cosine factors for the active two-axis rotation.

    ; $50[0x01] - (Player)
    .PlayerStrafeFlag: skip $01
        ; A flag indicating whether a change of the direction the player is
        ; facing is possible. For example, when the B button is held down 
        ; with a sword. When non 0, strafe.
        ; .... .bps
        ;   s - the bit generally flagged
        ;   p - flagged during rupee pull and perpendicular door movement
        ;   b - flagged during push blocks

    ; $51[0x01] - (Attract)
    .AttractAgahnimSpellTImer:
        ; Used to time Agahnim's spell casting in the altar scene in
        ; attract mode.

    ; $51[0x02] - (Player)
    .PlayerTargetY: skip $01
        ; Used as a buffer to store the Y position where the player is 
        ; supposed to land to when falling in a hole.

    ; $52[0x01] - (Attract)
    .AttractBrightnessFlag1: skip $01
        ; Used as a flag during fade in from darkness when transitioning to
        ; the throne room scene. Once the screen is fully bright, this
        ; variable is set to 1. AttractBrightnessFlag2 is also used for this
        ; purpose but in different scenes. This also doubles as a flag to
        ; indicate whether or not to draw the maiden in the maiden warp
        ; scene. If non-zero don't draw the maiden.

    ; $53[0x02] - (Player)
    .PlayerTargetX: skip $02
        ; Used as a buffer to store the X position where the player is 
        ; supposed to land to when falling in a hole.

    ; $55[0x01] - (Player)
    .PlayerCapeOn: skip $01
        ; Cape flag, when set, makes you invisible and invincible. You can
        ; also go through objects, such as bungies.

    ; $56[0x01] - (Player, OAM)
    .PlayerIsBunny: skip $01
        ; The player's graphic status.
        ; 0 - real Link.
        ; 1 - bunny Link

    ; $57[0x01] - (Player)
    .PlayerSpeedModifier: skip $01
        ; Modifier for the player's movement speed. Counts up to 0x10 to
        ; induce slower speed on stairs. Famously uncleared after spiral stairs.
        ; 0x0          - normal
        ; 0x01 to 0x0F - slow
        ; 0x10 and up  - fast.
        ; Negative values actually reverse your direction.

    ; $58[0x08] - (Polyhedral)
    .PolyRotationTerms:
        ; Four 16-bit multiplication-derived rotation terms:
        ; $58:$59, $5A:$5B, $5C:$5D, and $5E:$5F.

    ; $58[0x01] - (Player)
    .PlayerStairTile: skip $01
        ; Bitfield describing insteractions with stairs tiles.
        ; ....ssss
        ; s - Stair tiles
        ; If this masked with 0x07 equals 0x07, the player moves slowly, like
        ; he's on a small staircase. $02C0 also needs this variable to be 
        ; nonzero to trigger.
        ; SEE TILE ACT NOTES

    ; $59[0x01] - (Player)
    .PlayerPitTile: skip $01
        ; Bitfield for pit tile interaction.
        ; ....pppp
        ; p - pit tile detected
        ; SEE TILE ACT NOTES

    ; $5A[0x01] - (Player)
    .PlayerFallPose: skip $01
        ; The pose when landing from a pit fall in underworld.

    ; $5B[0x01] - (Player)
    .PlayerPitSlipping: skip $01
        ; 0x00 - Nothing
        ; 0x01 - Teetering near the edge of a pit, pulled inward
        ; 0x02 - Falling into the floor (actually "shrinking" into a pit)
        ; 0x03 - Falling from ceiling (accelerating downward after falling into a pit)

    ; $5C[0x01] - (Player)
    .PlayerFallTimer: skip $01
       ; Timer for the falling animation.

    ; $5D[0x01] - (Player)
    .PlayerState: skip $01
        ; Player Handler or "State"
        ; 0x00 - Ground state
        ; 0x01 - Falling into a pit state.
        ; 0x02 - Recoil from collision, damage, or similar forced movement.
        ; 0x03 - Spin-attack animation state, including scripted/victory spin use.
        ; 0x04 - Swimming state
        ; 0x05 - Riding on a Somaria platform state
        ; 0x06 - Jumping off a north facing ledge and Water-to-Land or
        ;        Land-to-Water Hops
        ; 0x07 - Being electrocuted
        ; 0x08 - Using the Ether medallion
        ; 0x09 - Using the Bombos medallion
        ; 0x0A - Using the Quake medallion
        ; 0x0B - Jumping off a south facing ledge.
        ; 0x0C - Jumping off a horizontal ledge, left or right.
        ; 0x0D - Jumping off a diagonal up and left / right ledge.
        ; 0x0E - Jumping off a diagonal down and left / right ledge.
        ; 0x0F - Short special mountain/corner ledge jump down-left or
        ;        down-right.
        ; 0x10 - Long special mountain/corner ledge jump down-left or down-right.
        ; 0x11 - Pegasus dash state. Also handles dash-related ledge/fall
        ;        interactions.
        ; 0x12 - Exiting Pegasus dash due to changed/released directional input.
        ; 0x13 - Using Hookshot
        ; 0x14 - Using Magic mirror
        ; 0x15 - Holding up an item
        ; 0x16 - Asleep in bed
        ; 0x17 - Permabunny
        ; 0x18 - Stuck under a heavy rock
        ; 0x19 - Receiving Ether Medallion
        ; 0x1A - Receiving Bombos Medallion
        ; 0x1B - Desert Palace tablet/prayer sequence that opens the entrance.
        ; 0x1C - Temporary bunny
        ; 0x1D - Pull/rollback interaction state. Used by the Gargoyle gate and
        ;        pull-for-rupees/tree-style interactions.
        ; 0x1E - The normal player-activated spin-attack state.

    ; $5E[0x01] - (Player)
    .PlayerSpeed: skip $01
        ; Base movement-mode index used by Link_HandleVelocity to index
        ; SubVelocityValues. The routine adds 0x00 for cardinal movement or
        ; 0x01 for diagonal movement, then indexes SubVelocityValues to obtain
        ; the actual subvelocity amount.
        ; 0x00 - Normal walking.
        ; 0x02 - Stair movement.
        ; 0x0C - Walking with sword out, carrying an item, or sloshing.
        ; 0x10 - Pegasus dash.
        ; 0x12 - Pushing a block; confirmed for Cane of Somaria block
        ;        interaction.
        ; 0x14 - Pulling a statue or scripted walking toward the Triforce.
        ;
        ; For example, base value 0x12 selects SubVelocityValues index 0x12 for
        ; cardinal block pushing or index 0x13 for diagonal block pushing.

    ; $5F[0x02] - (Dungeon, Overworld)
    .TileManip:
        ; Bitfield used by manipulable tiles.

    ; $5F[0x01] - (Attract)
    .AttractBrightnessFlag2: skip $01
        ; Used as a flag during fade in from darkness when transitioning to
        ; the prison scene and maiden warp scene. Once the screen is fully
        ; bright, this variable is set to 1. AttractBrightnessFlag1 is also
        ; used for this purpose but in different scenes.

    ; $60[0x01] - (Attract)
    .AttractSubModule2: skip $01
        ; Indicates the current subsequence index of a sequence.
        ; Only used in 'Zelda in Prison' and 'Maiden Warp'.

    ; $61[0x01] - (Dungeon, Overworld)
    .PushFriction:
        ; Push timer for blocks, graves, etc.

    ; $61[0x01] - (Attract)
    .AttractMaidenWarpFlag: skip $01
        ; After a sufficient amount of time has counted down during the 
        ; 'Maiden Warp' sequence, this will transition from 0 to 1, and this 
        ; tells the sequence to move from the first subsequence to the 
        ; second. Yeah, narrow usage.

    ; $62[0x01] - (Dungeon, Player, Tile Attribute)
    .DunDoorHFlag:
        ; Used by dungeon collision and slope handling to prevent the player
        ; from moving vertically when in a horizontal door and vice versa.
        ; TileBehavior_Door and TileBehavior_ShutterDoor set this from the
        ; detected door tile behavior:
        ;     0x00 - Vertical door, prevent horizontal movement / Nothing
        ;     0x02 - Horizontal door, prevent vertical movement

    ; $62[0x01] - (Attract)
    .AttractDramagahnimSpellDelay: skip $01
        ; Countdown initialized to 0x70 during the maiden-warp attract scene.
        ; Decremented during the Agahnim spell sequence; expiration advances the
        ; sequence to its ready/spell state.

    ; $63[0x01] - (Attract)
    .AttractAgahSpell: skip $01
        ; Used for spell timer for Agahnim in attract mode.
        ; Zeroed by DoorHFlag during normal gameplay.

    ; $64[0x02] - (Player, OAM)
    .PlayerOAMPriority: skip $01
        ; 16-bit OMA priority contribution ORAed into Link's generated OAM
        ; tile/property words. The low byte at $64 is zero. The high byte at
        ; $65 supplies the SNES OAM priority bits in the OAM attribute byte,
        ; allowing Link and related player OAM components to draw at the
        ; correct depth relative to dungeon layers.
        ;
        ; Selected from LinkOAM_ObjectPriority using PlayerDunLayer ($EE):
        ; 0x00 - Normal upper/BG2-side player layer. Uses OBJ priority 2
        ; 0x01 - Normal lower/BG1-side player layer. Uses OBJ priority 1
        ; 0x02 - Special high-priority player layer. Uses OBJ priority 3,
        ;        primarily set during overworld ledge hops and also during the 
        ;        Triforce Room sequence.
        ; 0x03 - Special spiral-staircase transition layer. Uses OBJ priority 2,
        ;        but also denotes the temporary screen/layer arrangement used 
        ;        while Link traverses certain spiral staircases.

    ; $64[0x02] - (Attract)
    .AttractTextTimer: skip $02
        ; Used as a timer for Agahnim text display in attract mode.

    ; $66[0x01] - (Player)
    .PlayerLastDir: skip $01
        ; Indicates the last direction the player moved towards.
        ; Value-wise:
        ; 0 - Up
        ; 1 - Down
        ; 2 - Left
        ; 3 - Right

    ; $67[0x01] - (Player)
    .PlayerDir: skip $01
        ; A bitfield that, when non-zero, indicates which direction the player
        ; is walking (even if not going anywhere).
        ; ---- udlr
        ; u - Up
        ; d - Down
        ; l - Left
        ; r - Right

    ; $68[0x01] - (Player)
    .PlayerYDiff: skip $01
        ; When the player moves in room, this is the difference between their
        ; new Y coordinate and their old one (Y_new - Y_old).
        ; For example, a value of 1 would indicate that the player has moved
        ; down by one pixel, whereas a value of 0 would indicate no
        ; movement in the Y axis.

    ; $69[0x01] - (Player)
    .PlayerXDiff: skip $01
        ; When the player moves in room, this is the difference between their
        ; new and old X coordinates (X_new - X_old).
        ; For example, a value of -2 would indicates that the player has
        ; moved left by two pixels, whereas a value of 0 would indicate no
        ; movement in the X axis.

    ; $6A[0x01] - (Player)
    .PlayerOrthogonalDir: skip $01
        ; Indicates the number of orthogonal directions the player is moving
        ; in simultaneously. This does not include the rarely used Z axis
        ; (altitude).
        ; 0 - not moving
        ; 1 - moving either horizontally or vertically, but not both
        ; 2 - moving both horizontally and vertically

    ; $6B[0x01] - (Player)
    .PlayerDWallDir: skip $01
        ;       ..hv udlr
        ; 0x15  ...1 .1.1  ◣ down
        ; 0x16  ...1 .11.  ◢ down
        ; 0x19  ...1 1..1  ◤ up
        ; 0x1A  ...1 1.1.  ◥ up
        ; 0x25  ..1. .1.1  ◥ right
        ; 0x26  ..1. .11.  ◤ left
        ; 0x29  ..1. 1..1  ◢ right
        ; 0x2A  ..1. 1.1.  ◣ left
        ; h - Moving horizontally
        ; v - Moving vertically
        ; u - Change of direction into the slope has an up vector
        ; d - Change of direction into the slope has a down vector
        ; l - Change of direction into the slope has a left vector
        ; r - Change of direction into the slope has a right vector

    ; $6C[0x01] - (Dungeon, Player)
    .PlayerInDoor: skip $01
        ; Indicates whether you are standing in a doorway
        ; 0 - not standing in a doorway. 
        ; 1 - standing in a vertical doorway 
        ; 2 - standing in a horizontal door way

    ; $6D[0x01] - (Player)
    .PlayerDWallFail: skip $01
        ; When you are moving against a diagonal wall and you are deadlocked.
        ; I.e. you are pressing against it directly, but aren't going anywhere,
        ; this will contain the value that $6B would have.

    ; $6E[0x02] - (Player, Tile Attribute, High Junk)
    .PlayerDWallTile: skip $02
        ; Tile act bitfield used by slopes.
        ; High byte has an explicit STZ as well, but it is never used.
        ; .... ssss
        ; Moving against a \ wall from below: 0 
        ; Moving against a \ wall from above: 2
        ; Moving against a / wall from below: 4
        ; Moving against a / wall from above: 6
        ; SEE TILE ACT NOTES

    ; $70[0x02] - (Free)
    .Free_70: skip $02
        ; Free RAM

    ; $72[0x04] - (Main)
    .Work2: skip $04
        ; Used as general scratch space in a variety of different routines.

    ; $76[0x02] - (Player, Tile Attribute)
    .PlayerInteractTile: skip $02
        ; When object, such as the player, interact with certain tile types, 
        ; the index of that tile gets stored here.

    ; $78[0x01] - (Player, Camera)
    .PlayerJumpScroll: skip $01
        ; Camera target adjustment flag for selected ledge-hop trajectories.
        ; When nonzero and PlayerZCoord is 0xFFFF, dungeon and overworld
        ; camera logic uses PlayerYCoord + 0x000C as its vertical target
        ; instead of the normal PlayerYCoord + 0x000B. This shifts the
        ; grounded camera target down by one pixel.
        ; Set to 0x01 for southward, horizontal, down-diagonal, and special
        ; mountain/corner ledge hops. Not set by the normal north-facing
        ; ledge hop.

    ; $79[0x01] - (Player)
    .SpinAttackTimer: skip $01
        ; Spin attack timer
        ; Fully charged at 48 (0x30)
        ; Hardcapped at 64 (0x40)

    ; $7A[0x01] - (Free)
    .Free_7A: skip $01
        ; Free RAM

    ; $7B[0x01] - (Dungeon, Overworld)
    .InDarkWorld: skip $01
        ; Set to 0x00 when in the Light World, and 0x40 when in the Dark World.
        ; Often used for temporary calculations, so don't expect it to be
        ; reflective of the current status of the player at all times.

    ; $7C[0x08] - (Free)
    .Free_7C: skip $08
        ; Free RAM

    ; $84[0x02] - (Overworld)
    .OWTMIndex: skip $02
        ; Index for the overworld Tile16 buffer to load new tiles when scrolling.

    ; $86[0x02] - (Overworld)
    .OWTile16HRingIndex: skip $02
        ; the column index for large overworld area's BG2 Tile16 map ring buffer.
        ; This selects which of the 0x20 physical Tile16 column slots receives
        ; the next incoming world column slice when horizontal camera scrolling
        ; crosses a Tile16 boundary.
        ; Incremented/decremented with AND 0x001F, so it wraps:
        ;   0x00 -> ... -> 0x1F -> 0x00
        ; Values 0x00-0x0F select the left tilemap half; values 0x10-0x1F select
        ; the right half.

    ; $88[0x02] - (Overworld, Tilemap)
    .OWTile16VRingIndex: skip $02
        ; the row index for large overworld area's BG2 Tile16 map ring buffer.
        ; This selects which of the 0x20 physical Tile16 row slots receives
        ; the next incoming world row slice when vertical camera scrolling
        ; crosses a Tile16 boundary.
        ; Incremented/decremented with AND 0x001F, so it wraps:
        ;   0x00 -> ... -> 0x1F -> 0x00
        ; Values 0x00-0x0F select the upper tilemap half; values 0x10-0x1F select
        ; the lower half.

    ; $8A[0x02] - (Overworld, High Junk)
    .OWAreaIndex: skip $02
        ; Overworld Area Index. The high byte is unused but written to.
        ; In practice the only 2 special areas that can be accessed are 0x80
        ; and 0x81 however higher values occasionally appear when loading sub
        ; screen overlays.
        ; 0x00-0x3F - Light world areas
        ; 0x40-0x7F - Dark world areas
        ; 0x80-0x9F - Special areas
        ; 0xA0 and above are unused

    ; $8C[0x01] - (Overworld)
    .SubScreenOverlayIndex: skip $01
        ; Active subscreen-overlay area/index.
        ; When loading an ambient/special overlay, the game temporarily treats 
        ; the selected overlay as an overworld area: it writes the selected 
        ; value to both OWAreaIndex ($8A) and this variable, loads the overlay 
        ; Map32/Map16 data, then restores the real OWAreaIndex while retaining 
        ; this value as the active overlay identity.
        ; List of valid values:
        ; 0x00 - No selected ambient/special overlay.
        ; 0x93 - Triforce Room special overlay.
        ;        Selected for the special overworld scene reached through exit
        ;        room 0x0189.
        ; 0x94 - Under-the-bridge special overlay.
        ;        Selected for the special overworld scene reached through exit
        ;        room 0x0181. Uses the second horizontal half of its overlay
        ;        data.
        ; 0x95 - Light World Death Mountain sky overlay.
        ;        Used in Light World overworld areas 0x03, 0x05, and 0x07.
        ; 0x96 - Default Pyramid background overlay.
        ;        Used by most ordinary non-rain overlay loads. This avoids having
        ;        to reload the Pyramid background during the normal transition
        ;        between overworld areas 0x65 and 0x5B.
        ; 0x97 - First fog overlay.
        ;        Used by the Master Sword pedestal special area before the Master
        ;        Sword has been obtained.
        ; 0x9C - Dark World Death Mountain lava overlay.
        ;        Used in Dark World overworld areas 0x43, 0x45, and 0x47.
        ; 0x9D - Second fog overlay.
        ;        Used in the Dark World Skull Woods area and in the Light World
        ;        Lost Woods before the Master Sword has been obtained.
        ; 0x9E - Lost Woods forest-canopy overlay.
        ;        Used in the Light World Lost Woods after the Master Sword has
        ;        been obtained.
        ; 0x9F - Rain overlay.
        ;        Used during the opening rain state and for rain-capable
        ;        overworld conditions, including the Evil Swamp / Misery Mire
        ;        area beforeits relevant event state changes.

    ; $8D[0x01] - (Player, OAM)
    .PlayerFootObjectFrameOffset: skip $01
        ; A temporary frame offset used by PlayerOam_DrawFootObject while 
        ; drawing the player's shallow-water ripple or tall-grass foot
        ; OAM tiles.
        ; Normal values:
        ;   0x00 - First frame
        ;   0x04 - Second frame
        ;   0x08 - Third frame
        ;
        ; For water ripples, derived from PlayerShadowAnimationStep:
        ;     FootObjectFrameOffset = $0355 * 4.
        ; For tall grass, derived from PlayerAnimationStep, reduced
        ; modulo 3:
        ;     FootObjectFrameOffset = ($2E % 3) * 4.

    ; $8E[0x02] - (Free)
    .Free_8E: skip $02
        ; Free RAM

    ; OAM consists of 0x220 bytes of data, split unevenly into 2 tables. The
    ; first table is 0x200 bytes long, ranging from $0000-$01FF. The 2nd table
    ; is just 0x20 bytes long, and ranges from $0100-011F. Here is what is
    ; contained in this tables:

    ; $90[0x02] - (OAM)
    .OAMLowPtr: skip $02
        ; Points to current position in the low OAM buffer ($0800).
        ; Each entry is 4-bytes per OAM tile.  
        ; Byte 0: xxxxxxxx
        ; Byte 1: yyyyyyyy
        ; Byte 2: cccccccc
        ; Byte 3: vhoopppc
        ; x - X coordinate
        ; y - Y coordinate
        ; c - Character in VRAM
        ; v - Vertical flip
        ; h - Horizontal flip
        ; o - Priority
        ; p - Palette
        ;
        ; NOTE: There is a 9th X bit found in the 2nd OAM table. 
        ; With all 9 bits, the X coordinate can range from -256 to 255
        ; ($100-$FF). $100 = -256, -1 = $1FF, etc.

    ; $92[0x02] - (OAM)
    .OAMHighPtr: skip $02
        ; Points to current position in the uncompressed high OAM buffer ($0A20).
        ; Normally, Each entry is 2 bits per OAM tile, however the array this is
        ; written to uses a whole byte per OAM tile. The array is then compressed
        ; down to 4 tiles per byte and stored into $0A00 which is the true OAM
        ; high buffer. This is done to save time during draw functions.
        ; .... ..sx
        ; x - The X coordinate's 9th bit.
        ; s - OAM size: 0 - small size, 1 - large size)
        ;
        ; NOTE: The OAM size CAN change depending on the setting put into
        ; SNES.OAMSizeAndDataDes. Only the first 6 options were intended to be
        ; used. Tthe last 2 are rectangular shaped and behave oddly with
        ; vertical flipping. However ALTTP never changes this and only uses the
        ; first option of 8x8 and 16x16.
        ; The sizes are as follows:
        ;      | Small | Large |
        ; 0x00 |  8x8  | 16x16 |
        ; 0x01 |  8x8  | 32x32 |
        ; 0x02 |  8x8  | 64x64 |
        ; 0x03 | 16x16 | 32x32 |
        ; 0x04 | 16x16 | 64x64 |
        ; 0x05 | 32x32 | 64x64 |
        ; 0x06 | 16x32 | 32x64 |
        ; 0x07 | 16x32 | 32x32 |

    ; $94[0x01] - (NMI, Overworld)
    .BGMode: skip $01
        ; Screen Mode Register. To be written to SNES.BGModeAndTileSize during
        ; NMI. Also written to when entering and exiting the overworld map mode.

    ; $95[0x01] - (NMI)
    .MosaicSetting: skip $01
        ; Mosaic Settings. To be written to SNES.MosaicAndBGEnable during NMI.

    ; $96[0x01] - (NMI)
    .BG12WindowMask: skip $01
        ; Window Masks for Backgrounds 1 and 2. To be written to
        ; SNES.BG1And2WindowMask during NMI.

    ; $97[0x01] - (NMI)
    .BG34WindowMask: skip $01
        ; Window Masks for Backgrounds 3 and 4. To be written to
        ; SNES.BG3And4WindowMask during NMI.

    ; $98[0x01] - (NMI)
    .ObjAndColor: skip $01
        ; Window Masks for Obj and Color Add/Subtraction Layers.
        ; To be written to SNES.OBJAndColorWindow during NMI.

    ; $99[0x01] - (NMI)
    .ColorAdditionSelect: skip $01
        ; Sets the type of color addition/subtraction. To be written to
        ; SNES.InitColorAddition during NMI.

    ; $9A[0x01] - (NMI)
    .AddSubSelect: skip $01
        ; Enables color addition/subtraction per layer. To be written to
        ; SNES.AddSubtractSelectAndEnable during NMI.

    ; $9B[0x01] - (NMI)
    .HDMAEnable: skip $01
        ; HDMA channels to write to $420C / HDMAChannelEnable.

    ; $9C[0x01] - (NMI)
    .FixedColorRed: skip $01
        ; Writes to $2132 / FixedColorData. Red fixed color component.

    ; $9D[0x01] - (NMI)
    .FixedColorGreen: skip $01
        ; Writes to $2132 / FixedColorData. Green fixed color component.

    ; $9E[0x01] - (NMI)
    .FixedColorBlue: skip $01
        ; Writes to $2132 / FixedColorData. Blue fixed color component.

    ; $9F[0x01] - (Free)
    .Free_9F: skip $01
        ; Free RAM

    ; $A0[0x02] - (Dungeon)
    .DunRoomIndex: skip $02
        ; Dungeon Room Index. There are 296 rooms total. The high byte will
        ; always be either 0 or 1 as there are only 2 different blocks of rooms.
        ; Mirrored in $0483.

    ; $A2[0x02] - (Dungeon)
    .PreviousDunRoomIndex: skip $02
        ; The last room we were in. If we move from room 0x69 to 0x6A, the last
        ; room would be 0x69.

    ; $A4[0x02] - (Dungeon)
    .DunFloor: skip $02
        ; Indicates the current floor the player is on in a dungeon. The highest
        ; floor possible is 9 and the Lowest is B9.
        ;     0x00 - Floor 1
        ;     Positive values indingating floors above the ground floor.
        ;     Negative values indicate basement floors.

    ; $A6[0x01] - (Dungeon, Camera)
    .DunCamHBoundsIndex: skip $01
        ; The horizontal dungeon camera-bounds table selector. Calculated from
        ; the current room layout and PlayerQuadrantH. Can be overridden by
        ; DunCameraBoundsXOverride for blast-wall behavior. Also contributes to
        ; the index used when mapping the current camera/quadrant configuration
        ; to the room's visited-quadrant flags.
        ; Used as a byte offset into the horizontal camera-bound pairs:
        ;     0x00 - Small-region bounds: west $0608, east $060C.
        ;     0x02 - Large-region bounds: west $060A, east $060E.
        ;
        ; This is also initialized to $02 during overworld setup, but does not 
        ; affect ordinary overworld camera behavior.

    ; $A7[0x01] - (Dungeon, Camera)
    .DunCamVBoundsIndex: skip $01
        ; The vertical counterpart to DunCamHBoundsIndex.
        ; 0x00 selects small north/south bounds; 0x02 selects large bounds.

    ; $A8[0x01] - (Dungeon)
    .DunRoomLayout: skip $01
        ; Composite of dungeon room layout info and quadrant info that gets
        ; updated periodically.
        ; uuucccba 
        ; c - layout that the room uses (0 to 7)
        ; b - ORed in value of $AA
        ; a - ORed in value of $A9
        ; u - Unused

    ; $A9[0x01] - (Dungeon, Player)
    .PlayerQuadrantH: skip $01
        ; 0 if you are on the left half of the room.
        ; 1 if you are on the right half.

    ; $AA[0x01] - (Dungeon, Player)
    .PlayerQuadrantV: skip $01
        ; 2 if you are the lower half of the room.
        ; 0 if you are on the upper half.

    ; $AB[0x02] - (Free)
    .Free_AB: skip $02
        ; Free RAM

    ; $AD[0x01] - (Dungeon)
    .LayerFloorEffect: skip $01
        ; Holds layer floor effect index. TODO: Insert what that is called in ZS.
        ; 0x00 - Nothing           
        ; 0x01 - Nothing            
        ; 0x02 - Moving Floor       
        ; 0x03 - Moving Water       
        ; 0x04 - Moving Floor 2 (Not sure if this is used anywhere)
        ; 0x05 - Red Flashes (Agahnim's room in Ganon's tower)
        ; 0x06 - Torch Hidden Tiles 
        ; 0x07 - Torch Ganon Room   

    ; $AE[0x01] - (Dungeon)
    .DunTag1: skip $01
        ; In dungeons, holds the Tag1 Value. Kill all enemies to open door,
        ; push button to open door, bush block for chest, etc. (See ZScream)
        ; TODO: Add all the indexed tags here.

    ; $AF[0x01] - (Dungeon)
    .DunTag2: skip $01
        ; In dungeons, holds the Tag2 Value. Kill all enemies to open door,
        ; push button to open door, bush block for chest, etc. (See ZScream)
        ; TODO: Add all the indexed tags here.

    ; $B0[0x01] - (Main)
    .SunSubmodule:
        ; Sub-submodule index. (Submodules of the $11 submodule index.)

    ; $B0[0x02] - (Polyhedral)
    .PolyCrossProduct: skip $02
        ; Transient signed 16-bit projected-face determinant.
        ; Produced by Polyhedral_CalculateCrossProduct from the first three
        ; projected face vertices:
        ;   ((x1 - x0) * (y2 - y1))
        ; - ((x2 - x1) * (y1 - y0))
        ;
        ; Equivalent to cross(point1 - point0, point2 - point0). The caller
        ; immediately tests the signed/zero result as a face-winding test:
        ;   Positive - Draw the face normally with its foreground shade.
        ;   Zero     - Degenerate face; do not draw.
        ;   Negative - Skip the face unless face-header bit 7 permits it; the
        ;              permitted path reverses its vertex order and draws it
        ;              with its background shade.

    ; $B2[0x02] - (Polyhedral)
    .PolyProjectionMagnitude:
        ; Absolute rotated-coordinate magnitude used as a hardware-division dividend.

    ; $B2[0x02] - (Polyhedral)
    .PolyFillLineMask:
        ; 16-bit left/right clipping mask used while rasterizing a face scanline.

    ; $B2[0x02] - (Dungeon)
    .DunDrawObjWidth: skip $02
        ; Width indicator for drawing dungeon objects.

    ; $B4[0x02] - (Dungeon)
    .DunDrawObjHeight: skip $01
        ; Height indicator for drawing dungeon objects.

    ; $B5[0x04] - (Polyhedral)
    .PolyBitmapColorMask: skip $02
        ; Selected 32-bit bitplane/color mask used while rasterizing the
        ; polyhedral bitmap:
        ;
        ; $B5:$B6 - Lower 16 bits.
        ; $B7:$B8 - Upper 16 bits.

    ; $B7[0x03] - (Dungeon)
    .DunRoomDataPtr:
        ; A transient pointer to the currently processed dungeon room data.
        ; Reused during room loading for object data, door data, room-layout
        ; object data, overlay data, and special watergate channel-water
        ; object data.

    ; $B7[0x02] - (Polyhedral)
    .PolyBitmapColorMaskHigh: skip $02
        ; Upper 16 bits of the active 32-bit planar bitmap color mask.
        ; $B5-$B6 - Lower 16 bits.
        ; $B7-$B8 - Upper 16 bits.
        ; Polyhedral_SetColorMask expands the active face's shade/color
        ; selector through a 32-bit mask table. Polyhedral_FillLine combines
        ; this word with its span mask to update the second bitmap word at
        ; destination + 0x10.

    ; $B9[0x02] - (Polyhedral)
    .PolyBitmapScanlineOffset: skip $01
        ; Current 16-bit destination offset into the polyhedral bitmap buffer.
        ; Polyhedral_FillLine combines this word with edge-coordinate bits to
        ; form a destination index in the bitmap buffer at $7EE800-$7EEFFF.
        ; Even within-block scanline offset. Initialized from the low three
        ; bits of the starting projected coordinate, multiplied by two, 
        ; advances by 0x02 per filled scanline and wraps after 0x0E.

    ; $BA[0x02] - (Dungeon)
    .DunObjPtrOff: skip $02
        ; Often used as a position into a buffer of data during dungeon room
        ; loading. Used as an offset for DunObjPtr.

    ; $BC[0x01] - (Polyhedral)
    .PolyFillLineLeftGroup: skip $01
        ; Masked left-edge coordinate group used by Polyhedral_FillLine when
        ; comparing the left and right raster positions.

    ; $BD[0x02] - (GFX)
    .GFX3BPPTemp1:
        ; (Bank 0x00) Temporary used in expanding 3bpp to 4bpp (high)
        ; graphics.

    ; $BD[0x02] - (Dungeon, Overworld)
    .TileInteractionOff: 
        ; (Bank 0x07) The address of the current tile interaction in the tile
        ; buffer ($7F2000). Rupee floor, warp tile, ledges, grass, etc.

    ; $BD[0x01] - (Item)
    .SomariaPlatformPoofTemp:
        ; (Bank 0x08) Used as a temporary var for the Cane of Somaria creation
        ; poof.

    ; $BD[0x01] - (Equipment)
    .EquipmentInputWait: skip $02
        ; (Bank 0x0D) Temporary buffer for player input while selecting an item.
        ; Prevents the cursor from moving over more than one slot per button
        ; press.

    ; $BF[0x02] - (GFX)
    .GFX3BPPTemp2:
        ; (Bank 0x00) Temporary used in expanding 3bpp to 4bpp (high)
        ; graphics.

    ; $BF[0x06] - (File Select)
    .ValidFileArray1:
        ; (Bank 0x0C) The first entry in an array of 1 word each, one for each
        ; save file.
        ; 0 if there is no save file in that slot.
        ; 1 if there is a save file in that slot.
        ; See ValidFileArray2 and ValidFileArray3.

    ; $BF[0x1E] - (Dungeon)
    .DunDrawObjAddLow: 
        ; (Bank 0x01) 10 entries of 3 bytes each. Used as a series of long
        ; pointers to tilemap buffer offsets. Generally, they point to locations
        ; in the range $7E2000 - $7E5FFF. Used to draw objects on different BGs 
        ; than where they were placed or on multiple BGs. See DunDrawObjAddHigh.

    ; $C0[0x1E] - (Dungeon)
    .DunDrawObjAddHigh: 
        ; (Bank 0x01) 10 entries of 3 bytes each. Used as a series of long
        ; pointers to tilemap buffer offsets. Generally, they point to locations
        ; in the range $7E2000 - $7E5FFF. Used to draw objects on different BGs 
        ; than where they were placed or on multiple BGs. See DunDrawObjAddLow.

    ; $C0[0x09] - (Polyhedral)
    .PolyFaceProjectedPoints: skip $01
        ; Temporary projected-point buffer for the active polyhedral face.
        ; $C0 - Number of coordinate bytes: 0x06 for a triangle, 0x08 for a quad.
        ; $C1-$C8 - Up to four projected two-byte vertex-coordinate pairs.
        ; The first three points are used by Polyhedral_CalculateCrossProduct.
        ; $C0      - Coordinate-byte count: 0x06 for a triangle, 0x08 for a quad.
        ; $C1:$C2  - Projected point 0.
        ; $C3:$C4  - Projected point 1.
        ; $C5:$C6  - Projected point 2.
        ; $C7:$C8  - Projected point 3, when present.

    ; $C1[0x02] - (File Select)
    .ValidFileArray2: skip $02
        ; (Bank 0x0C) The second entry in an array of 1 word each, one for each
        ; save file.
        ; 0 if there is no save file in that slot.
        ; 1 if there is a save file in that slot.
        ; See ValidFileArray1 and ValidFileArray3.

    ; $C3[0x02] - (File Select)
    .ValidFileArray3: skip $04
        ; (Bank 0x0C) The third entry in an array of 1 word each, one for each
        ; save file.
        ; 0 if there is no save file in that slot.
        ; 1 if there is a save file in that slot.
        ; See ValidFileArray1 and ValidFileArray2.

    ; $C7[0x01] - (Player, Sprite, Junk)
    .Junk_C7: skip $01
        ; Write-only mirror of the recoil parameter at $29.
        ; Sprite_ApplyRecoilToPlayer stores the caller-supplied recoil parameter,
        ; shifted right by one, to both $29 and this byte. Transition/dash
        ; cleanup also writes 0xFF to both locations.
        ; No normal player/sprite code reads this copy. It is functionally junk
        ; in the recoil context and should not be used as free RAM because this
        ; address overlaps PolyFaceProjectedPoints ($C0[0x09]).

    ; TODO: $C8-$CA Realistically could be considered work ram instead of
    ; having all these different labels but I'll leave them here for now so
    ; they can be Documented where they are used later.

    ; $C8[0x02] - (Overworld)
    .OWBombTileRowCount:
        ; 16-bit loop counter initialized to 0x0003 while checking the three
        ; Map16 rows affected by an overworld bomb.

    ; $C8[0x03] - (GFX)
    .GFXDecompPtrLow:
        ; (Bank 0x00) Used to store a pointer from GFXSheetPointers_sprite
        ; during GFX decompression. See GFXDecompPtrMid and
        ; GFXDecompPtrHigh.

    ; $C8[0x02] - (Dungeon)
    .GanonDoorTimerLow:
        ; (Bank 0x01) Acts as a misc timer for the Ganon room door tag.
        ; See GanonDoorTimerHigh.

    ; $C8[0x01] - (Dungeon, Minigame)
    .ChestMinigameLastItem:
        ; (Bank 0x01) Saves the index of the last item recieved from the chest
        ; minigame. This is checked to prevent giving the same item twice in a
        ; row.

    ; $C8[0x01] - (Triforce)
    .TriforceRoomTimer:
        ; (Bank 0x02) Acts as a misc timer for the Triforce room sequence.

    ; $C8[0x03] - (Triforce)
    .OWDecompSrcAddrLow:
        ; (Bank 0x02) Stores the sorce address for overworld decompression.
        ; See OWDecompSrcAddrMid and OWDecompSrcAddrHigh.

    ; $C8[0x01] - (Game Over)
    .GameOverTimer:
        ; (Bank 0x09) Acts as a misc timer for the Game Over sequence.

    ; $C8[0x01] - (Bird)
    .BirdTravelTimer:
        ; (Bank 0x0A) Acts as a misc timer for the bird travel sequence.

    ; $C8[0x01] - (Dungeon)
    .DunMapLayoutIndex:
        ; (Bank 0x0A) Temporarily stores the index of the layout for the
        ; dungeon map rooms.

    ; $C8[0x01] - (File Select)
    .FileFairyCursorIndex:
        ; Context-dependent File Select menu-selection index. Usually selects
        ; the fairy cursor position, but is also retained as the selected file 
        ; index for later copy, erase, and name-entry actions.
        ; PLAYER SELECT screen:
        ;     0x00 - File 1.
        ;     0x01 - File 2.
        ;     0x02 - File 3.
        ;     0x03 - COPY PLAYER.
        ;     0x04 - ERASE PLAYER.
        ;
        ; Selecting 0x00-0x02:
        ;     - Loads the selected existing file, if valid.
        ;     - Enters name-entry mode for that file slot, if empty.
        ;
        ; Copy File source-selection screen:
        ;     0x00-0x02 - Source File 1-3. Only valid save files can be
        ;                 selected.
        ;     0x03      - EXIT
        ;
        ; Copy File target-selection screen:
        ;     0x00-0x01 - First or second available target-choice row. The
        ;                 actual destination file slot is mapped through $CA.
        ;     0x02      - EXIT
        ;
        ; Copy File confirmation:
        ;     0x00 - YES
        ;     0x01 - NO
        ;
        ; Erase File target-selection screen:
        ;     0x00-0x02 - File 1-3. Only valid save files can be selected.
        ;     0x03      - EXIT.
        ;
        ; Erase File confirmation:
        ;     0x00 - YES
        ;     0x01 - NO

    ; $C8[0x02] - (Credits)
    .CreditsTimerLow:
        ; (Bank 0x0E) Used as a 16 bit timer used for stepping through the
        ; credits sequence. See CreditsTimerHigh.

    ; $C8[0x01] - (Overworld)
    .EntranceAnimationTimer: skip $01
        ; (Bank 0x1B) Acts as a misc timer for special entrance animations.
        ; Palace of Darkness, Skull Woods, Misery Mire, Gannon's Tower, etc.

    ; $C9[0x03] - (GFX)
    .GFXDecompPtrMid:
        ; (Bank 0x00) Used to store a pointer from GFXSheetPointers_sprite
        ; during GFX decompression. See GFXDecompPtrLow and
        ; GFXDecompPtrHigh.

    ; $C9[0x01] - (Triforce)
    .OWDecompSrcAddrMid:
        ; (Bank 0x02) Stores the sorce address for overworld decompression.
        ; See OWDecompSrcAddrLow and OWDecompSrcAddrHigh.

    ; $C9[0x01] - (Dungeon)
    .GanonDoorTimerHigh:
        ; (Bank 0x01) Acts as a misc timer for the Ganon room door tag.
        ; See GanonDoorTimerLow.

    ; $C9[0x01] - (Credits)
    .CreditsTimerHigh: skip $01
        ; (Bank 0x0E) Used as a 16 bit timer used for stepping through the
        ; credits sequence. See CreditsTimerLow.

    ; $CA[0x02] - (Overworld)
    .OWBombMap16XOffset:
        ; Map16-buffer base offset derived from the bomb's X position.
        ; Added to each tested row's offset to form the $7E2000 Map16 index.

    ; $CA[0x03] - (GFX)
    .GFXDecompPtrHigh:
        ; (Bank 0x00) Used to store a pointer from GFXSheetPointers_sprite
        ; during GFX decompression. See GFXDecompPtrLow and
        ; GFXDecompPtrMid.

    ; $CA[0x01] - (Overworld)
    .OWDecompSrcAddrHigh:
        ; (Bank 0x02) Stores the sorce address for overworld decompression.
        ; See OWDecompSrcAddrLow and OWDecompSrcAddrMid.

    ; $CA[0x02] - (Dungeon)
    .DunMapRoomPtr:
        ; (Bank 0x0A) Temporarily stores the pointer for the dungeon map rooms.

    ; $CA[0x02] - (Title Screen)
    .LogoSwordTimerLow:
        ; (Bank 0x0C) Used as a misc timer for the logo sword in the
        ; title screen sequence. See LogoSwordTimerHigh.

    ; $CA[0x02] - (File Select)
    .FileCopyToOffsetLow:
        ; (Bank 0x0C) Stores the offset of the secondary save slot to overwrite
        ; when in copy save mode. See FileCopyToOffsetHigh.

    ; $CA[0x02] - (Credits)
    .CreditsLineCount:
        ; (Bank 0x0E) This stores the current vertical line for the scrolling
        ; credits. There are 0x0314 lines that can have text on them, most
        ; of which are blank.

    ; $CA[0x01] - (Main)
    .Work_CA: skip $01
        ; (Bank 0x0C, 0x01, 0x1B) This RAM has other smaller uses that are still
        ; unclear. TODO: Make them clear.

    ; $CB[0x02] - (GFX, Overowlrd)
    .DecompWriteCount:
        ; (Bank 0x00, 0x02) A temporary count of bytes to write during GFX and 
        ; overworld decompression.

    ; $CB[0x01] - (Title Screen)
    .LogoSwordTimerHigh:
        ; (Bank 0x0C) Used as a misc timer for the logo sword in the
        ; title screen sequence. See LogoSwordTimerLow.

    ; $CB[0x01] - (File Select)
    .FileCopyToOffsetHigh: skip $01
        ; (Bank 0x0C) Stores the offset of the save slot to overwrite when in
        ; copy save mode. See FileCopyToOffsetLow.

    ; $CC[0x02] - (Overworld)
    .OWTile16DecompWriteOff:
        ; (Bank 0x02) Stores and offset of either 0x1000 or 0x0000.
        ; 0x0000 - Tile16 Decompression will write to $7F4000 BG2 (Normal BG).
        ; 0x1000 - Tile16 Decompression will write to $7F5000 BG1 (SubScreen BG).

    ; $CC[0x02] - (File Select)
    .FileCopyFromOffsetLow:
        ; (Bank 0x0C) Stores the offset of the secondary save slot to overwrite
        ; when in copy save mode. See FileCopyFromOffsetHigh.

    ; $CC[0x02] - (Title Screen)
    .LogoSwordState:
        ; (Bank 0x0C) Stores the current state of the logo sword on the title
        ; screen. 
        ; 0x00 - Sword is idle
        ; 0x01 - The eye in the hilt of the sword will twinkle
        ; 0x02 - The blade of the sword will shimmer

    ; $CC[0x02] - (Credits)
    .CreditsNextDeathCountIndex: skip $01
        ; (Bank 0x0E) Keeps track of what death count line to look for next
        ; during the credits.

    ; $CD[0x01] - (GFX)
    .GFXDecompCommand: skip $01
        ; Current command byte from the graphics compressed-data stream.
        ;   ccc lllll
        ;   c - command type
        ;   l - output-unit count minus one
        ; The decoded count is stored in $CB. Commands whose top three bits are
        ; all set use an extended-length format.

    ; $CD[0x01] - (Overworld)
    .OWDecompCommand: skip $01
        ; Current command byte from the overworld compressed-data stream.
        ; Uses the same command-header format as GFXDecompCommand. Decoded count
        ; is stored in $CB.

    ; $CD[0x01] - (File Select)
    .FileCopyFromOffsetHigh:
        ; (Bank 0x0C) Stores the offset of the secondary save slot to overwrite
        ; when in copy save mode. See FileCopyFromOffsetLow.

    ; $CD[0x01] - (Title Screen)
    .LogoSwordShimmerTimer:
        ; (Bank 0x0C) Used as a timer for the logo sword shimmer.

    ; $CE[0x02] - (Credits)
    .CreditsDeathDigitPos: skip $02
        ; (Bank 0x0E) A temp var used to store where horizontally to draw the
        ; current digit of the current death count.

    ; $D0[0x01] - (Title Screen)
    .LogoSwordFlashColorIndex: skip $01
        ; A cyclic index into the three fixed-color component bytes. Advances
        ; once per eligible flash update during the title-logo sword flash
        ; effect and wraps from 0x02 to 0x00.
        ; 0x00 - FixedColorRed
        ; 0x01 - FixedColorGreen
        ; 0x02 - FixedColorBlue

    ; $D1[0x0F] - (Free)
    .Free_D1: skip $0F
        ; No functional code references identified.
        ; Adjacent $D0 is used only by the title-logo sword flash color index.

    ; Polyhedral rasterizer temporary state:
    ; $E0-$F2 and $FA are reused by Bank 0x09 while scan-converting a face
    ; into the polyhedral bitmap. This includes paired left/right edge
    ; endpoints, fixed-point edge positions and increments, vertex-pair
    ; indices, and a multi-group fill counter.

    ; BG positions/scroll registers.
    ; BG1:
    ;     Dungeon: Lower level objects
    ;     Overworld: Subscreen overlays
    ;     Title: Title text
    ;     File: Border box
    ;     Attract: The moving bubble BG that goes North West
    ;     Dungeon Map: Levels background, and layout grid
    ;     Overworld Map: Mode 7 map
    ; BG2:
    ;     Dungeon: Upper level objects
    ;     Overworld: Main tile map
    ;     Title: Castle, lake, forrest, and mountain Background
    ;     Attract: The moving bubble BG that goes North East
    ;     Dungeon Map: Map layout and level box
    ;     Credits: Mountain background
    ; BG3:
    ;     Everywhere: Text
    ;     Dungeon and Overworld: Item menu
    ;     Attract: History depictions
    ;     Dungeon Map: Outer box + "Map" label on the top left
    ;     File Select / Copy / Erase / Name Entry Menu and text tilemap layer

    ; BG scroll registers / positions

    ; $E0[0x02] - (Main)
    .BG1HPos: skip $02
        ; The BG1 horizontal position. This is almost the BG1 horizontal scroll
        ; register SNES.BG1HScrollOffset. $E0 is written to as if it were the
        ; scroll register most of the time. However, its value is occasionally
        ; changed and then written to $0120 which is the true BG1 horizontal
        ; scroll register. Functionally this means this is the X position of
        ; BG1 relative to the camera.

    ; $E2[0x02] - (Main)
    .BG2HPos: skip $02
        ; The BG2 horizontal position. This is almost the BG1 horizontal scroll
        ; register SNES.BG2HScrollOffset. $E2 is written to as if it were the
        ; scroll register most of the time. However, its value is occasionally
        ; changed and then written to $011E which is the true BG2 horizontal
        ; scroll register. Functionally this means this is the X position of
        ; BG2 relative to the camera.

    ; $E4[0x02] - (Main, NMI)
    .BG3HScroll: skip $02
        ; The BG3 horizontal scroll register SNES.BG3HScrollOffset. Functionally
        ; this means this is the X position of BG3 relative to the camera.

    ; $E6[0x02] - (Main)
    .BG1VPos: skip $02
        ; The BG1 vertical position. This is almost the BG1 vertical scroll
        ; register SNES.BG1VScrollOffset. $E6 is written to as if it were the
        ; scroll register most of the time. However, its value is occasionally
        ; changed and then written to $0124 which is the true BG1 vertical scroll
        ; register. Functionally this means this is the Y position of BG1
        ; relative to the camera.

    ; $E8[0x02] - (Main)
    .BG2VPos: skip $02
        ; The BG2 vertical position. This is almost the BG2 vertical scroll
        ; register SNES.BG2VScrollOffset. $E8 is written to as if it were the
        ; scroll register most of the time. However, its value is occasionally
        ; changed and then written to $0124 which is the true BG2 vertical scroll
        ; register. Functionally this means this is the Y position of BG2
        ; relative to the camera.

    ; $EA[0x02] - (Main, NMI)
    .BG3VScroll: skip $02
        ; The BG3 vertical scroll register SNES.BG3VScrollOffset. Functionally
        ; this means this is the Y position of BG3 relative to the camera.

    ; $EC[0x02] - (Overworld, Dungeon)
    .CollisionType: skip $01
        ; Tilemap location calculation mask.
        ; UW: 0x01F8
        ; OW: 0xFFF8

    ; $ED[0x02] - (Overworld, Dungeon)
    .CollisionTypeHigh: skip $01
        ; The high byte of CollisionType.

    ; $EE[0x01] - (Dungeon, Player)
    .PlayerDunLayer: skip $01
        ; What layer in dungeons the player is currently on. Used to determine
        ; draw, tile interactions, and collision calculations mostly.
        ; 0 Means you're on the upper level (BG2). 
        ; 1 Means you're on a lower level (BG1).

    ; $EF[0x01] - (Dungeon)
    .DunTransitionProp: skip $01
        ; Room transitioning properties
        ; .... ..sl
        ; l - If set, will trigger a layer swap. going from layer 1 to layer 2
        ;     and vis versa One example: Sanctuary and Hyrule Castle.
        ;     TODO: Find the exact rooms for this example.
        ; s - Transition between Sewer and Hyrule Castle. Xors the dungeon
        ;     index by 0x02 so this could be used for other dungeons that are
        ;     only different by their 2nd bit but its only vanilla use is going
        ;     between the castle and the sewers.
        ; This address is cleared every movement frame in the underworld but
        ; it's also set by certain door tiles. The effects of the address don't
        ; occur until an dungeon to dungeon transition.

    ; Joypad input:
    ; Joypad is the current state of the input.
    ; JoypadLast is the state of the input last frame.
    ; JoypadPressed is a rising edge trigger for the current state of the input.
    ; Meaning when a button is held down it will only appear for one frame here.
    ; So if you press A for 3 frames:
    ; +=======+========+============+===============+
    ; | Frame | Joypad | JoypadLast | JoypadPressed |
    ; +=======+========+============+===============+
    ; | 0     | 0      | 0          | 0             |
    ; +-------+--------+------------+---------------+
    ; | 1     | 1      | 0          | 1             |
    ; +-------+--------+------------+---------------+
    ; | 2     | 1      | 1          | 0             |
    ; +-------+--------+------------+---------------+
    ; | 3     | 1      | 1          | 0             |
    ; +-------+--------+------------+---------------+
    ; | 4     | 0      | 1          | 0             |
    ; +-------+--------+------------+---------------+
    ; | 5     | 0      | 0          | 0             |
    ; +-------+--------+------------+---------------+

    ; $F0[0x01] - (Input, NMI)
    .Joypad1High: skip $01
        ; Unfiltered Joypad 1 high Register SNES.JoyPad1DataHigh.
        ; Updated once per frame during NMI.
        ; BYsS udlr
        ; B - B button
        ; Y - Y button
        ; s - Select button
        ; S - Start button
        ; u - Up d-pad
        ; d - Down d-pad
        ; l - Left d-pad
        ; r - Right d-pad

    ; $F1[0x01] - (Input, NMI)
    .Joypad2High: skip $01
        ; Unfiltered Joypad 2 high Register SNES.JoyPad2DataHigh.
        ; Input from joypad 2 is not read unless you do some ASM hacking.
        ; BYsS udlr
        ; B - B button
        ; Y - Y button
        ; s - Select button
        ; S - Start button
        ; u - Up d-pad
        ; d - Down d-pad
        ; l - Left d-pad
        ; r - Right d-pad

    ; $F2[0x01] - (Input, NMI)
    .Joypad1Low: skip $01
        ; Unfiltered Joypad 1 low Register SNES.JoyPad1DataLow.
        ; Updated once per frame during NMI.
        ; AXLR IIII
        ; A - A button
        ; X - X button
        ; L - Left shoulder button
        ; R - Right shoulder button
        ; I - ID for the controller type.

    ; $F3[0x01] - (Input, NMI)
    .Joypad2Low: skip $01
        ; Unfiltered Joypad 2 low Register SNES.JoyPad2DataLow.
        ; Input from joypad 2 is not read unless you do some ASM hacking.
        ; AXLR IIII
        ; A - A button
        ; X - X button
        ; L - Left shoulder button
        ; R - Right shoulder button
        ; I - ID for the controller type.

    ; $F4[0x01] - (Input, NMI)
    .Joypad1PressedHigh: skip $01
        ; Pressed Joypad 1 high Register SNES.JoyPad1DataHigh.
        ; This is a rising edge trigger for the current state of the input.
        ; Meaning when a button is held down it will only appear for one frame
        ; here. Updated once per frame during NMI.
        ; BYsS udlr
        ; B - B button
        ; Y - Y button
        ; s - Select button
        ; S - Start button
        ; u - Up d-pad
        ; d - Down d-pad
        ; l - Left d-pad
        ; r - Right d-pad

    ; $F5[0x01] - (Input, NMI)
    .Joypad2PressedHigh: skip $01
        ; Pressed Joypad 2 high Register SNES.JoyPad2DataHigh.
        ; This is a rising edge trigger for the current state of the input.
        ; Meaning when a button is held down it will only appear for one frame
        ; here. Input from joypad 2 is not read unless you do some ASM hacking.
        ; BYsS udlr
        ; B - B button
        ; Y - Y button
        ; s - Select button
        ; S - Start button
        ; u - Up d-pad
        ; d - Down d-pad
        ; l - Left d-pad
        ; r - Right d-pad

    ; $F6[0x01] - (Input, NMI)
    .Joypad1PressedLow: skip $01
        ; Pressed Joypad 1 low Register SNES.JoyPad1DataLow.
        ; This is a rising edge trigger for the current state of the input.
        ; Meaning when a button is held down it will only appear for one frame
        ; here. Updated once per frame during NMI.
        ; AXLR IIII
        ; A - A button
        ; X - X button
        ; L - Left shoulder button
        ; R - Right shoulder button
        ; I - ID for the controller type.

    ; $F7[0x01] - (Input, NMI)
    .Joypad2PressedLow: skip $01
        ; Pressed Joypad 2 low Register SNES.JoyPad2DataLow.
        ; This is a rising edge trigger for the current state of the input.
        ; Meaning when a button is held down it will only appear for one frame
        ; here. Input from joypad 2 is not read unless you do some ASM hacking.
        ; AXLR IIII
        ; A - A button
        ; X - X button
        ; L - Left shoulder button
        ; R - Right shoulder button
        ; I - ID for the controller type.

    ; $F8[0x01] - (Input, NMI)
    .Joypad1LastHigh: skip $01
        ; Unfiltered Joypad 1 high Register SNES.JoyPad1DataHigh from the
        ; previous frame. Updated once per frame during NMI.
        ; BYsS udlr
        ; B - B button
        ; Y - Y button
        ; s - Select button
        ; S - Start button
        ; u - Up d-pad
        ; d - Down d-pad
        ; l - Left d-pad
        ; r - Right d-pad

    ; $F9[0x01] - (Input, NMI)
    .Joypad2LastHigh: skip $01
        ; Unfiltered Joypad 2 high Register SNES.JoyPad2DataHigh from the
        ; previous frame. Input from joypad 2 is not read unless you do some
        ; ASM hacking.
        ; BYsS udlr
        ; B - B button
        ; Y - Y button
        ; s - Select button
        ; S - Start button
        ; u - Up d-pad
        ; d - Down d-pad
        ; l - Left d-pad
        ; r - Right d-pad

    ; $FA[0x01] - (Input, NMI)
    .Joypad1LastLow: skip $01
        ; Unfiltered Joypad 1 low Register SNES.JoyPad1DataLow from the previous
        ; frame. Updated once per frame during NMI.
        ; AXLR IIII
        ; A - A button
        ; X - X button
        ; L - Left shoulder button
        ; R - Right shoulder button
        ; I - ID for the controller type.

    ; $FB[0x01] - (Input, NMI)
    .Joypad2LastLow:
        ; Unfiltered Joypad 2 low Register SNES.JoyPad2DataLow from the previous
        ; frame. Input from joypad 2 is not read unless you do some ASM hacking.
        ; AXLR IIII
        ; A - A button
        ; X - X button
        ; L - Left shoulder button
        ; R - Right shoulder button
        ; I - ID for the controller type.

    ; $FC[0x01] - (Dungeon)
    .DunCameraBoundsXOverride: skip $01
        ; Overrides DunCameraBoundsX if non 0. This is only set when a blast wall
        ; is triggered.

    ; $FD[0x01] - (Dungeon)
    .DunCameraBoundsYOverride: skip $01
        ; Overrides DunCameraBoundsY if non 0. This is only set when a blast wall
        ; is triggered.

    ; $FE[0x01] - (Free)
    .Free_FE: skip $01
        ; Free RAM

    ; $FF[0x01] - (NMI)
    .VCountTarget: skip $01
        ; Vertical IRQ Trigger register SNES.VCountTImer. If the vertical scan
        ; line equals SNES.VCountTImer then it will trigger the IRQ. Is only set
        ; to 0x90 or 0x30 but SNES.VCountTImer is also set manually during NMI
        ; to 0x80.
        ; 0x90 - Set during the 3D triforce setup.
        ; 0x30 - When loading a save file (and it probably stays that way for
        ;        most of the game)

    ; ===========================================================================
    ; End of direct page memory and start of mirrored bank 0x7E memory locations
    ; ===========================================================================
    ; Page 0x01
    ; ===========================================================================
    
    ; This is beyond direct page and you can assume that all addresses here are
    ; $7EXXXX until you reach bank $7F.

    ; $0100[0x02] - (Player, GFX)
    .PlayerPoseChrIndex: skip $02
        ; An index that controls the graphics that need to be loaded for the
        ; player's head and body during NMI. The Chr is stored into $0ACC.

    ; $0102[0x02] - (Player, GFX)
    .PlayerAuxAChrIndex: skip $02
        ; The first index that controls the graphics that need to be loaded for
        ; the player's auxiliary during NMI. The Chr is stored into $0AD4.

    ; $0104[0x02] - (Player, GFX)
    .PlayerAuxBChrIndex: skip $02
        ; The second index that controls the graphics that need to be loaded
        ; for the player's auxiliary during NMI. The Chr is stored into $0AD6.

    ; $0106[0x01] - (Free)
    .Free_0106: skip $01
        ; Free RAM

    ; $0107[0x01] - (Player, GFX, OAM)
    .SwordChrIndex: skip $01
        ; An index that controls the graphics that need to be loaded for the
        ; player's sword during NMI. Selects one of 8 dynamic sword CHR 
        ; cache configurations.
        ;   $0AC0 = LinkOAM_SwordAddresses[SwordChrIndex]
        ;   $0AC2 = $0AC0 + 0x0180
        ;
        ; NMI then uploads 0x40 bytes from each selected source address. Each
        ; source is 2 4bpp tile8 CHRs for a total of 4 tile8. The active Player 
        ; OAM layout determines how the cached tiles are arranged, flipped, and
        ; displayed.
        ;     0x00 - $7E9000 and $7E9180
        ;     0x02 - $7E9020 and $7E91A0
        ;     0x04 - $7E9060 and $7E91E0
        ;     0x06 - $7E91E0 and $7E9360
        ;     0x08 - $7E90A0 and $7E9220
        ;     0x0A - $7E90C0 and $7E9240
        ;     0x0C - $7E9100 and $7E9280
        ;     0x0E - $7E9140 and $7E92C0
        ; TODO: Check what each of these sets corrisponds to.
        ;
        ; The 0x06 configuration notably uses $7E9360, in the dynamic shield-GFX
        ; region.
        ; Also reused by the uncle leaving the house cutscene draw code.

    ; $0108[0x01] - (Player, GFX, OAM)
    .SheildChrIndex: skip $01
        ; An index that controls the graphics that need to be loaded for the
        ; player's shield during NMI. Selects one of 3 dynamic shield CHR 
        ; cache configurations.
        ;   $0AC4 = LinkOAM_ShieldAddresses[SheildChrIndex]
        ;   $0AC6 = $0AC4 + 0x00C0
        ;
        ; NMI then uploads 0x40 bytes from each selected source address. Each
        ; source is 2 4bpp tile8 CHRs for a total of 4 tile8. The active Player 
        ; OAM layout determines how the cached tiles are arranged, flipped, and
        ; displayed.
        ;     0x00 - $7E9300 and $7E93C0 Shield facing down
        ;     0x02 - $7E9340 and $7E9400 Shield facing up
        ;     0x04 - $7E9380 and $7E9440 Shield facing to the side
        ;
        ; Also reused by the uncle leaving the house cutscene draw code.

    ; $0109[0x01] - (Player, GFX, OAM)
    .ItemChrIndex: skip $01
        ; An index that controls the graphics that need to be loaded for the
        ; player's active using item. Selects one of 0x80 dynamic item 
        ; CHR cache configurations.
        ;   $0AC8 = DynamicOAM_LinkItemAddresses[ItemChrIndex] item-cache
        ;           primary source.
        ;   $0ACA = $0AC8 + a group-dependent secondary-source offset at
        ;           DynamicOAM_LinkItemAddresses_offsets.
        ;
        ; NMI then uploads 0x40 bytes from each selected source address. Each
        ; source supplies 2 4bpp tile8 for a total of 4 tile8. The active Player 
        ; OAM layout determines how the cached tiles are arranged, flipped, and
        ; displayed.
        ;   0x00-0x02, 0x04-0x06 - Rod
        ;   0x08-0x0A, 0x0C-0x0E - Hammer
        ;   0x10-0x12            - Bow
        ;   0x18-0x19            - Hookshot-tip
        ;   0x20-0x26            - Bug-catching-net
        ;   0x28-0x2C            - Cane
        ;   0x30                 - Book of Mudora
        ;   0x40-0x41            - Shovel
        ;
        ; 0x42 is written by an unused function PlayerOam_UnusedWeaponSettings.
        ; Other table positions not listed above are not selected by normal 
        ; active player-item OAM code. Many route to $7E9480 as a fallback 
        ; blank tile source.

    ; $010A[0x01] - (Dungeon)
    .DeathLoad: skip $01
        ; Set to nonzero whenthe player incurs death. Used if the player saved
        ; and continued (or just continued) after dying, indicating that the
        ; dungeon loading process will be slightly different.

    ; $010B[0x01] - (Free)
    .Free_010B: skip $01
        ; Free RAM

    ; $010C[0x01] - (Main)
    .ModuleCache: skip $01
        ; Temporary storage for the module number. Example: If we're in Overworld
        ; mode (0x09) and have to display a textbox (module 0x0E), 0x09 gets
        ; saved to this location on a temporary basis. Once the textbox
        ; disappears this module will be resumed.

    ; $010D[0x01] - (Free)
    .Free_010D: skip $01
        ; Free RAM. This was marked as the high byte for the ModuleCache in the
        ; original MoN dissassembly and as a SubmoduleCache in Kan's however I
        ; have confirmed that this byte is never written to outside of its
        ; initial zero-ing out and there are not other explicit references to it.

    ; $010E[0x02] - (Dungeon)
    .EntranceID: skip $02
        ; The index of the current entrance. TODO: Add a list of all the
        ; entrances here.

    ; $0110[0x02] - (Dungeon)
    .DunRoomIndexX3: skip $02
        ; In the context of loading dungeon rooms, contains the index of the
        ; room (see DunRoomIndex) multiplied by 3. Allows for indexing into
        ; 24bit pointer address tables. Is only used while loading dungeon
        ; objects.

    ; $0112[0x01] - (Dungeon, Overworld, Item, Ancilla)
    .SpellOrBlastWallBusy: skip $01
        ; While nonzero, normal dungeon and overworld play skip the Start
        ; item menu, map, and Select save menu checks.
        ; In dungeons, lit torch countdowns are also suspended.
        ; Set when an Ether, Bombos, or Quake effect spawns or when a
        ; dungeon blast wall starts opening. Also set at the start of Bombos
        ; reception, before its demonstration effect spawns.

    ; $0113[0x01] - (Free)
    .Free_0113: skip $01
        ; Free RAM.

    ; $0114[0x02] - (Dungeon)
    .DunCurrentTileType: skip $02
        ; Value of the type of tile the player is currently standing on. Only the
        ; lower byte contains the actual tile, the high byte is always 00.
        ; The high byte could almost be free RAM (Junk) but 00 is written to it
        ; constantly in dungeons.

    ; $0116[0x02] - (NMI, Tilemap)
    .ArbitraryTileMapAddress: skip $02
        ; The index for high bytes of VRAM tile map uploads. Also used as the
        ; high byte for VRAM addresses for various other uploads.

    ; $0118[0x02] - (NMI)
    .IncrementalUploadBuffer: skip $02
        ; Local portion of an address used to transfer data from $7FXXXX to
        ; VRAM whenever variable VRAMIncrementalUpload is nonzero. The high
        ; byte is always 0.

    ; $011A[0x02] - (Main)
    .BGHShake: skip $02
        ; BG1 and BG2 X Offsets. Gets added to BG1HPosLow and BG2HPosLow and
        ; then stored into BG1HScroll and BG2HScroll respectively. Used in
        ; dungeon opening animations, the quake medallion effect, and in the
        ; dash bonk shake.

    ; $011C[0x02] - (Main)
    .BGVShake: skip $02 
        ; BG1 and BG2 Y Offsets. Gets added to BG1VPosLow and BG2VPosLow and
        ; then stored into BG1VScroll and BG2VScroll respectively. Used in
        ; dungeon opening animations, the quake medallion effect, and in the
        ; dash bonk shake.

    ; These are the true scroll registers for BG1 and BG2. Practically speaking,
    ; the regesters at $E0-$EA should be used instead of these.
    ; $011E[0x02] - (Main)
    .BG2HScrollLow: skip $01
        ; BG2 Horizontal Scroll Register SNES.BG2HScrollOffset.
        ; See BG2HPosLow and BGHShake for more details.

    ; $011F[0x01] - (Main)
    .BG2HScrollHigh: skip $01
        ; The high byte for BG2HScrollLow.

    ; $0120[0x02] - (Main)
    .BG1HScrollLow: skip $01
        ; BG1 Horizontal Scroll Register SNES.BG1HScrollOffset.
        ; See BG1HPosLow and BGHShake for more details.

    ; $0121[0x01] - (Main)
    .BG1HScrollHigh: skip $01
        ; The high byte for BG1HScrollLow.

    ; $0122[0x02] - (Main)
    .BG2VScrollLow: skip $01
        ; BG2 Vertical Scroll Register SNES.BG2VScrollOffset.
        ; See BG2VPosLow and BGVShake for more details.

    ; $0123[0x01] - (Main)
    .BG2VScrollHigh: skip $01
        ; The high byte for BG2VScrollLow.

    ; $0124[0x02] - (Main)
    .BG1VScrollLow: skip $01
        ; BG1 Vertical Scroll Register SNES.BG1VScrollOffset.
        ; See BG1VPosLow and BGVShake for more details.

    ; $0125[0x01] - (Main)
    .BG1VScrollHigh: skip $01
        ; The high byte for BG1VScrollLow.

    ; $0126[0x01] - (Dungeon, Overworld, Camera)
    .TransitionStepCounter: skip $01
        ; Used as a counter during dungeon and overworld transitions to count how
        ; many steps or how many times we've moved the camera over to the target
        ; area or room.

    ; $0127[0x01] - (Free)
    .Free_0127: skip $01
        ; Free RAM

    ; $0128[0x01] - (NMI)
    .IRQSet: skip $01
        ; Flags IRQ enabling during NMI.
        ; 0x00      - Don't update BG3 scroll
        ; 0x01–0x7F - Enable IRQ
        ; 0x80–0xFF - Disable IRQ

    ; $0129[0x01] - (Free)
    .Free_0129: skip $01
        ; Free RAM

    ; $012A[0x01] - (NMI)
    .PolyIRQ: skip $01
        ; Used during the crystal sequence and any time the triforce is used.
        ; When non-0, a different version of NMI will be used that also runs the
        ; polyhedral thread. Also causes a part of Vector_IRQ to be skipped.

    ; $012B[0x01] - (Free)
    .Free_012B: skip $01
        ; Free RAM

    ; $012C[0x01] - (SFX)
    .MusicControl: skip $01
        ; Music control. Written to SNES.APUIOPort0 when non-0.
        ; TODO: Find the official track names for each of these.
        ; 0x00 - No effect
        ; 0x01 - Triforce opening
        ; 0x02 - Light world
        ; 0x03 - Legend theme
        ; 0x04 - Bunny Link
        ; 0x05 - Lost woods
        ; 0x06 - Legend theme
        ; 0x07 - Kakkariko village
        ; 0x08 - Mirror warp
        ; 0x09 - Dark world
        ; 0x0A - Restoring the master sword
        ; 0x0B - Fairy theme
        ; 0x0C - Chase theme
        ; 0x0D - Dark world (skull woods)
        ; 0x0E - Game theme (Overworld only?) TODO:
        ; 0x10 - Hyrule castle
        ; 0x11 - Light World Dungeon
        ; 0x13 - Fanfare
        ; 0x15 - Boss theme
        ; 0x16 - Dark world dungeon
        ; 0x17 - Fortune teller
        ; 0x18 - Caves
        ; 0x19 - Sentiment of hope
        ; 0x1A - Crystal theme
        ; 0x1B - Fairy theme w/ arpeggio
        ; 0x1C - Fear & anxiety
        ; 0x1D - Agahnim unleashed
        ; 0x1E - Surprise!
        ; 0x1F - Ganondorf the Thief
        ; 0x20 - Nothing (as in it turns off any music)
        ; 0x21 - Agahnim unleashed
        ; 0x22 - Surprise!
        ; 0x23 - Ganondorf the Thief
        ; 0xF1 - Fade out
        ; 0xF2 - Half volume
        ; 0xF3 - Full volume
        ; 0xFF - Load a new set of music.

    ; $012D[0x01] - (SFX)
    .AmbientSFX: skip $01
        ; Ambient Sound effects. Written to SNES.APUIOPort1 when non-0.
        ; Each different sound has part 2 that is played at the same time on
        ; a separate channel. When you play the part 1 the part 2 will be
        ; played automatically but playing the part 2 on its own will not
        ; play the part 1.
        ; ttss ssss
        ; t - Stereo/pan flags:
        ;     %00/$00 - Default centered pan
        ;     %01/$40 - Pan right
        ;     %10/$80 - Pan left
        ;     %11/$C0 - Also left pan, bit 7 takes priority over bit 6.
        ; s - The ID of the sound to play.
        ; 0x00 - Nothing
        ; 0x01 - Outdoor rain part 1
        ; 0x02 - Outdoor rain part 2
        ; 0x03 - Indoor rain part 1
        ; 0x04 - Indoor rain part 2
        ; 0x05 - Silence part 1
        ; 0x06 - Silence part 2
        ; 0x07 - Rumbling Sound part 1
        ; 0x08 - Rumbling Sound part 2
        ; 0x09 - Wind 1 part 1
        ; 0x0A - Wind 2 part 2
        ; 0x0B - Activate Bird jingle Repeats part 1
        ; 0x0C - Activate Bird jingle Repeast part 2
        ; 0x0D - Quest updated sound part 1
        ; 0x0E - Quest updated sound part 2
        ; 0x0F - Save/Quit jingle part 1
        ; 0x10 - Save/Quit jingle part 2
        ; 0x11 - Prayer in the Desert part 1
        ; 0x12 - Prayer in the Desert part 1
        ; 0x13 - Whoosh sound part 1
        ; 0x14 - Whoosh sound part 2
        ; 0x15 - Door to Triforce room opens part 1
        ; 0x16 - Door to Triforce room opens part 2
        ; 0x17 - Activate Bird jingle part 1
        ; 0x18 - Activate Bird jingle part 2
        ; 0x80 - Fade out sound?
        ; TODO: Confirm other values.

    ; $012E[0x01] - (SFX)
    .SFX1: skip $01
        ; Sound Effects 1. Written to SNES.APUIOPort2.
        ; ttss ssss
        ; t - Stereo/pan flags:
        ;     %00/$00 - Default centered pan
        ;     %01/$40 - Pan right
        ;     %10/$80 - Pan left
        ;     %11/$C0 - Also left pan, bit 7 takes priority over bit 6.
        ; s - The ID of the sound to play.
        ; 0x00 - None (no change)
        ; 0x01 - Small sword swing 1 (Fighter Sword)
        ; 0x02 - Small sword swing 2 (Fighter Sword)
        ; 0x03 - Medium sword swing 1 (Master Sword and up)
        ; 0x04 - Fierce sword swing 2 (Master Sword and up)
        ; 0x05 - Object clinking against the wall
        ; 0x06 - Object clinking the player's shield or a hollow door when poked
        ; 0x07 - Shooting arrow (or red Goriyas shooting fireballs)
        ; 0x08 - Arrow hitting wall
        ; 0x09 - Really quiet sound
        ; 0x0A - Hookshot cranking
        ; 0x0B - Door shutting
        ; 0x0C - Loud thud / heavy door shutting
        ; 0x0D - Magic powder noise
        ; 0x0E - Fire rod being fired
        ; 0x0F - Ice rod being fired
        ; 0x10 - Hammer being used? TODO:
        ; 0x11 - Hammer pounding down stake
        ; 0x12 - Shovel digging noise
        ; 0x13 - Playing the flute
        ; 0x14 - The player picking something small up?
        ; 0x15 - Weird zapping noise   ; bunny link turning back into a bunny
        ; 0x16 - The player walking up staircase 1
        ; 0x17 - The player walking up staircase 2 (finishing on next floor)
        ; 0x18 - The player walking down staircase 1
        ; 0x19 - The player walking down staircase 2 (finishing on next floor)
        ; 0x1A - The player walking through grass?
        ; 0x1B - Sounds like a faint splash or thud
        ; 0x1C - The player walking in shallow water
        ; 0x1D - Picking an object up
        ; 0x1E - Some sort of hissing (walking through grass maybe?)
        ; 0x1F - Object smashing to bits
        ; 0x20 - Item falling into a pit
        ; 0x21 - The player landing sound/ boss stepping sound
        ; 0x22 - Loud thunderous noise
        ; 0x23 - Pegasus boots slippy sound
        ; 0x24 - The player making a splash in deep water
        ; 0x25 - The player walking through swampy water
        ; 0x26 - The player taking damage
        ; 0x27 - The player passing out
        ; 0x28 - Item falling onto shallow water
        ; 0x29 - Rupees refill sound
        ; 0x2A - Whiffy sound    ; aslo fire rod sound?
        ; 0x2B - Low life warning beep
        ; 0x2C - Pulling master sword out
        ; 0x2D - Taking magic power damage from enemy
        ; 0x2E - Seems like a sound related to Ganon's Tower opening
        ; 0x2F - Seems like a sound related to Ganon's Tower opening
        ; 0x30 - Chicken getting owned
        ; 0x31 - Big fairy healing your wounds
        ; 0x32 - Whooshing noise, bug net swing
        ; 0x33 - Cheesy noise that happens when Agahnim makes chicks disappear
        ; 0x34 - Cheesy noise that happens when Agahnim makes chicks disappear
        ; 0x35 - Faint rumbling noise
        ; 0x36 - Faint rumbling noise
        ; 0x37 - Spin attack has powered up
        ; 0x38 - Swimming noise
        ; 0x39 - Thunderous noise while Ganon's tower opens
        ; 0x3A - Some kind of clinky hit
        ; 0x3B - Sounds like magic powder but unfamiliar
        ; 0x3C - Error noise
        ; 0x3D - Something big falling into water? (Argghus?)
        ; 0x3E - Playing the flute (quieter)
        ; 0x3F - Magic powder again?
        ; TODO: Come up with better names for all of these.

    ; $012F[0x01] - (SFX)
    .SFX2: skip $01
        ; Sound Effects 2. Written to SNES.APUIOPort3.
        ; ttss ssss
        ; t - Stereo/pan flags:
        ;     %00/$00 - Default centered pan
        ;     %01/$40 - Pan right
        ;     %10/$80 - Pan left
        ;     %11/$C0 - Also left pan, bit 7 takes priority over bit 6.
        ; s - The ID of the sound to play.
        ; 0x00 - None (no change)
        ; 0x01 - Master sword beam
        ; 0x02 - Unintelligble switch noise
        ; 0x03 - Yet another loud thud  ; TODO: loud stomp /door?
        ; 0x04 - Nutcase soldier getting pissed off
        ; 0x05 - Shooting a fireball (Lynel)
        ; 0x06 - Low whoosh sound
        ; 0x07 - Giant metal balls coming out of nodes
        ; 0x08 - Normal enemy taking a big hit
        ; 0x09 - Normal enemy dying
        ; 0x0A - Collecting rupee
        ; 0x0B - Collecting single heart
        ; 0x0C - Text scrolling flute noise
        ; 0x0D - Single heart filling in on HUD
        ; 0x0E - Sound of a chest being opened
        ; 0x0F - You got an item sound 1 ; key item out of chest
        ; 0x10 - Switching to map sound effect
        ; 0x11 - Menu screen going down
        ; 0x12 - Menu screen going up
        ; 0x13 - Throwing an item
        ; 0x14 - Clink (not sure what it's used for)
        ; 0x15 - Loud thud 1   ; armous bounce?
        ; 0x16 - Loud thud 2   ; armous bounce?
        ; 0x17 - Rats
        ; 0x18 - Dragging something
        ; 0x19 - Zora shooting fireball
        ; 0x1A - Minor puzzle solved   ; secret revealed
        ; 0x1B - Major puzzle solved   ; secret revealed
        ; 0x1C - Doing minor damage to enemy
        ; 0x1D - Taking magic power damage from enemy
        ; 0x1E - Keese flitting around
        ; 0x1F - Link screaming when he falls into a hole
        ; 0x20 - Switch menu item
        ; 0x21 - Boss taking damage
        ; 0x22 - Boss dying
        ; 0x23 - Spin attack sound
        ; 0x24 - Switching between different mode 7 map perspectives
        ; 0x25 - Triggering a switch
        ; 0x26 - Agahnim's lightning
        ; 0x27 - Agahnim powering up an attack
        ; 0x28 - Agahnim / Ganon teleporting
        ; 0x29 - Agahnim shooting a beam
        ; 0x2A - Tougher enemy taking damage.
        ; 0x2B - The player getting electrocuted
        ; 0x2C - Bees buzzing
        ; 0x2D - Major achievement completed (e.g. getting a piece of heart)
        ; 0x2E - Major item obtained (e.g. Pendant or Heart Container)
        ; 0x2F - Obtained small key
        ; 0x30 - Blob popping out of ground
        ; 0x31 - Moldorm's weird track like noise
        ; 0x32 - Bouncing off a bungie
        ; 0x33 - Short unknown jingle
        ; 0x34 - Sounds like defunct version of sound 0x35 below. Seems to be
        ;        unused.
        ; 0x35 - Sound that plays in response to picking up a heart container
        ;        during a boss fight.
        ; 0x36 - Sound of a beam being fired (Mothula, Wizzrobes, etc).
        ; 0x37 - Neat sound... TODO: Unused?
        ; 0x38 - ...
        ; 0x39 - ...
        ; 0x3C - Obtained mid level item (e.g. bombs from a chest)
        ; 0x3D - ...
        ; 0x3E - Unused drum roll thing? need to be confirmed
        ; 0x3F - More minor fanfares
        ; TODO: Come up with better names for all of these.

    ; $0130[0x01] - (SFX)
    .LastMusic: skip $01
        ; Stores the last non-0 value that was stored in MusicControl. Mostly
        ; used to check when we need to set the volume back to full after
        ; setting it to half.

    ; $0131[0x01] - (SFX)
    .LastAmbient: skip $01
        ; Stores the last non-0 ambient sound effec value that was stored
        ; into AmbientSFX ($012D). Used to prevent the same sound effect
        ; from being spammed over and over.

    ; $0132[0x01] - (SFX)
    .MusicQueue: skip $01
        ; Buffer for playing songs. Put a value here to try to play a song.
        ; Will try to write to MusicControl under certain conditions.

    ; $0133[0x01] - (SFX)
    .LastAPU0: skip $01
        ; Stores the last value that was written to APU0 or LastMusic. Used to
        ; prevent spamming the same music over and over.

    ; $0134[0x02] - (Dungeon, NMI, Overworld)
    .AnimatedTargetVRAM: skip $02
        ; VRAM target address for animated tiles. The animated tiles are 
        ; uploaded via DMA during NMI every frame (reguardless if the
        ; animation frame has changed or not) and this is the VRAM address
        ; where they will end up.
        ; $3B00 - For dungeon animated tiles.
        ; $3C00 - For overworld animated tiles.

    ; $0136[0x01] - (SFX)
    .MusicBank: skip $01
        ; Flags which song bank was last loaded to APU.
        ; 0x00 - Overworld
        ; 0x01 - Underworld

    ; $0137[0xC6] - 
    .StackEnd: skip $C8
        ; The end of the normal (Non-IRQ) stack.

    ; $01FF[0x01] - 
    .Stack: skip $01
        ; The start of the Normal (Non-IRQ) stack. Every time you run a PHA/PLA
        ; or make a jump with a JSR/JSL those values are written here starting 
        ; at $01FF and moving up to $0137. It is technically possible to go past
        ; $0137 but I guess the devs decided that the game would never use that
        ; much space in the stack.

    ; ===========================================================================
    ; Page 0x02
    ; ===========================================================================

    ; $0200[0x02] - (Main)
    .Subsubmodule:
        ; Sub-submodule index for various submodules.

    ; $0200[0x02] - (File)
    .FileCurrentSaveOffset:
        ; (Bank 0x00 and 0x0C) Used to temporarily store the save file offset.

    ; $0200[0x02] - (Attract)
    .AttractLegendTimer: skip $02
        ; (Bank 0x0C) Used as a timer to keep track of how long to show each BG3
        ; "legend" image.

    ; $0202[0x02] - (Equipment, High Junk)
    .SelectedYItem: skip $02
        ; The currently selected Y button item. The High byte is written to but
        ; unused. TODO: Put in all of the valid items here.

    ; $0204[0x01] - (File, Equipment, Junk)
    .Junk_0204: skip $01
        ; Written to once in the eqipment code and once while loading a save
        ; file but is never read from.

    ; $0205[0x01] - (Equipment)
    .BottleMenuTimer: skip $01
        ; Used to time the opening and closing of the bottle sub menu.
        ; Also referenced in unused dungeon map module.

    ; $0206[0x01] - (Equipment, Junk)
    .EquipmentFrame: skip $01
        ; The equipment module increments it as a frame counter similar to $1A,
        ; but it is never read.

    ; $0207[0x01] - (Equipment)
    .EquipmentCursorBlink: skip $01
        ; Incremented every frame and masked with 0x10 to blink the equipment
        ; menu cursor. If bit 4 is set, the cursor is visible. Otherwise, it is
        ; not. Reset to 0x10 when moving the cursor.

    ; $0208[0x01] - (HUD)
    .HeartFlipTimer: skip $01
        ; Countdown timer that controls when the next animation of hearts being
        ; filled in occurs (the rotating animation).

    ; $0209[0x01] - (HUD)
    .HeartFlipFrame: skip $01
        ; Index related to HeartFlipTimer. This determines the chr used in each
        ; step of the heart refil animation. When HeartFlipTimer counts down to
        ; zero, $0209 is incremented, then once $0209 reaches 4 it is reset and
        ; CurrentlyHealing is set to zero to indicate that the animation for\
        ; this particular heart is finished.
        ; TODO: Add what each frame is.
        ; 0x00 - 
        ; 0x01 - 
        ; 0x02 - 
        ; 0x03 - 

    ; $020A[0x01] - (HUD)
    .CurrentlyHealing: skip $01
        ; Flag that indicates whether a heart refill animation is taking place.
        ; 0     - Not healing
        ; Non-0 - Healing

    ; $020B[0x01] - (Equipment, Junk)
    .EquipmentRodDebug: skip $01
        ; Appears to be a flag related to the menu and rod items. Zeroed in
        ; several places, but never set to any other value.

    ; $020C[0x01] - (Free)
    .Free_020C: skip $01
        ; Free RAM

    ; $020D[0x01] - (Dungeon Map)
    .DunMapInitSubmodule: skip $01
        ; Used as a submodule for the dungeon map function: DungeonMap_Init.

    ; $020E[0x01] - (Dungeon Map)
    .DunMapFloor: skip $01
        ; Floor index for the selected floor in the dungeon map. Starts off
        ; being equal to DunFloor and is then changed by the player pressing up
        ; or down on the dpad to see different floors.
        ;   0x00 - Floor 1
        ;   Positive values indingating floors above the ground floor.
        ;   Negative values indicate basement floors.

    ; $020F[0x01] - (Junk)
    .Junk_020F: skip $01
        ; Set to 0 once in the dungeon map code in Bank 0x0A but is never read.

    ; $0210[0x01] - (Dungeon Map)
    .DunMapInputFlag: skip $01
        ; Used to prevent reading input while scrolling between floors in the
        ; dungeon map.
        ; 0 - Will read input
        ; 1 - Will not read input

    ; $0211[0x02] - (Dungeon Map, High Junk)
    .DunMapCurrentFloor: skip $02
        ; Of the two floors shown on a dungeon map, this indicates which one is
        ; of the floor the player is currently on. High byte isn't relevant and 
        ; is zeroed during drawing.
        ;   0x00 - top map
        ;   0x02 - bottom map

    ; $0213[0x02] - (Dungeon Map)
    .DunMapScrollTarget: skip $02
        ; Acts as the Y target for dungeon map scrolling. Appears to have been
        ; used as a Y velocity for the scrolling in an unused function as well.

    ; $0215[0x02] - (Dungeon Map)
    .DunMapPlayerXPos: skip $02
        ; The X position to draw the flashing red/yellow/white dot showing where
        ; the player is on the map grid. This also controls the X position of the
        ; blinking red/white room cross hair box also showing what room the
        ; player is.

    ; $0217[0x02] - (Dungeon Map)
    .DunMapPlayerYPos: skip $01
        ; The Y position to draw the flashing red/yellow/white dot showing where
        ; the player is on the map grid. Unlike the X position, this does NOT
        ; control the Y position of the blinking red/white room cross hair box.
        ; That is instead controlled by $0CF5.

    ; $0218[0x01] - (Dungeon Map)
    .DunMapPlayerYPosHigh: skip $01
        ; The high byte of DunMapPlayerYPos.

    ; $0219[0x02] - (HUD, Tilemap)
    .HUDTileMapLocation: skip $02
        ; Specifically used as the target address in VRAM for the HUD portion of
        ; the BG3 tilemap. $6040 is written to this once during save file
        ; loading and then stays that way for the rest of the game.

    ; $021B[0x02] - (Free)
    .Free_021B: skip $02
        ; Free RAM. This does go unused but it is referenced an unused table
        ; entry indexed by BGTileMapUpdateFlag. Indicating this address would
        ; have been used for stripes data of some sort.

    ; $021D[0x02] - (Free, Junk)
    .Free_021D: skip $02
        ; The value 0x4841 is written to this and Free_021E once during file
        ; loading and then never used again. Can be reasonably used as free RAM.

    ; $021F[0x02] - (Free)
    .Free_021F: skip $02
        ; The value 0x007F is written to this and Free_0220 once during file
        ; loading and then never used again. Can be reasonably used as free RAM.

    ; $0221[0x02] - (Free)
    .Free_0221: skip $02
        ; The value 0xFFFF is written to this and Free_0222 once during file
        ; loading and then never used again. Can be reasonably used as free RAM.

    ; $0223[0x01] - (Junk)
    .Junk_0223: skip $01
        ; Zeroed during message routines, but never used.

    ; $0224[0x5C] - (Free)
    .Free_224: skip $5C
        ; Free RAM.

    ; $0280[0x0A] - (Ancilla)
    .AncPriority: skip $0A
        ; Ancilla OAM priority If nonzero, use highest priority, otherwise use
        ; default priority.

    ; $028A[0x0A] - (Ancilla)
    .AncCollisionTimer: skip $0A
        ; Timer to rate limit tile collision calculations. Set to 0x06 after a
        ; collision.

    ; $0294[0x0A] - (Ancilla)
    .AncZVelocity: skip $0A
        ; Ancilla Z velocity.

    ; $029E[0x0A] - (Ancilla)
    .AncZPos: skip $0A
        ; Ancilaa Z cooridnate.

    ; $02A8[0x0A] - (Ancilla)
    .AncSubZVelocity: skip $0A
        ; Ancilla subpixel Z velocity.

    ; $02B2[0x0E] - (Free)
    .Free_02B2: skip $0E
        ; Free RAM.

    ; $02C0[0x02] - (Dungeon, High Junk)
    .TileActAutoStairs: skip $02
        ; Tile act bitfield used by intraroom stairs. If this variable masked
        ; with s is nonzero, the player moves as though he's on an in-room south
        ; staircase If this variable masked with n is nonzero, the player moves
        ; as though he's on an in-room north staircase. High byte unused but
        ; written.
        ; .... .... sss. nnn.
        ;   s - south
        ;   n - north
        ; SEE TILE ACT NOTES

    ; $02C2[0x01] - (Junk)
    .Junk_02C2: skip $01
        ; The value of AttractBrightnessFlag gets cached here in a couple places
        ; but it is never read from.

    ; $02C3[0x01] - (Push Block, Dungeon)
    .PushBlockStep: skip $01
        ; The step counter for push blocks.

    ; $02C4[0x01] - (Push Block, Dungeon)
    .PushBlockTimer: skip $01
        ; A timer used to control push blocks.

    ; $02C5[0x01] - (Player)
    .PlayerHopMoveDelay: skip $01
        ; Spaces out Link's movement early in certain jumps, such as jumping
        ; up-screen off a ledge to a landing spot several tiles away.
        ;
        ; Used when PlayerRecoilTimer is 0x21 or higher, On each qualifying
        ; update, decrement $02C5:
        ;   0x00-0x7F after decrement - Skip the hop movement update.
        ;   0x80-0xFF after decrement - Apply movement and reload from $46 >> 4.
        ;
        ; For example, reloading to 0x02 skips the next two movement updates.
        ; Once $46 reaches 0x20, movement is no longer gated by this counter.

    ; $02C6[0x01] - (Player)
    .PlayerLandingBounceCount: skip $01
        ; Controls the small upward rebounds the player can make on landing.
        ; Used after knockback (enemy hits, dash bonks, spikes/cacti, or bomb
        ; blasts), when hopping into or out of water, when dropping from certain
        ; dungeon ledges, when jumping up-screen off an overworld ledge, and
        ; when jumping out of bed.
        ;
        ; Reset to 0x00 during normal ground movement. On a landing check while
        ; descending, increment this counter and use the new value:
        ;   0x01 - Set upward speed ($29) to $02C7 >> 1.
        ;   0x02 - Set upward speed to $02C7 >> 2.
        ;   0x03 - Set upward speed to $02C7 >> 1 again.
        ;   0x04 - Give no upward kick and set the counter back to 0x03.
        ;
        ; A calculated speed of zero also sets the counter to 0x03. A blocked
        ; room or screen transition can set it to 0x03 early to prevent another
        ; rebound.

    ; $02C7[0x01] - (Player)
    .PlayerRecoilTimerTemp: skip $01
        ; A value to be eventually manipulated and stored into PlayerRecoilTimer.

    ; $02C8[0x01] - (Free)
    .Free_02C8: skip $01
        ; Free RAM.

    ; $02C9[0x01] - (Player, Junk)
    .PlayerPitFallAnimation: skip $01
        ; Used to temporarily store the index of the pit fall animation. Only
        ; written to once and read from very shortly after. Could be used as
        ; free RAM (Junk) as long as its not in a room or area with pits. You
        ; could also just use a PHX and PLX instead.

    ; $02CA[0x01] - (Player)
    .PitCollisionPersistTimer: skip $01
        ; This counts consecutive PlayerMovementBlocked2 frames in the pit / 
        ; ledge-danger state. On reaching $20, it is clamped to $1F and the 
        ; pit handler prevents dashing input-processing. In effect, this
        ; prevents the player from getting stuck on a wall while falling into
        ; a pit.

    ; $02CB[0x01] - (Player)
    .PlayerSwimStrokeTimer: skip $01
        ; A timer that controls the time between each step of the player's
        ; swim stroke. Starts at 0x07 and then counts down. Once it reaches
        ; 0 it increasts PlayerSwimStrokePhase.

    ; $02CC[0x01] - (Player)
    .PlayerSwimAnimationOffset: skip $01
        ; Acts as a step offset for swimming.
        ; 0x00 - 
        ; 0x01 - 
        ; 0x02 - 
        ; TODO: Fill these out.

    ; $02CD[0x02] - (Tagalong, Message)
    .TagalongMessageTimer: skip $02
        ; A timer to control how long until a tagalong can display a message.
        ; Used for the beginning of the game where Zelda telepathically
        ; contacts you over and over again and a few other smaller cases.

    ; $02CF[0x01] - (Tagalong)
    .TagalongAnimationRead: skip $01
        ; The tagalong animation step index. Used for reading data.
        ; 0x00-0x13
        ; TODO: Add each animation step.

    ; $02D0[0x01] - (Tagalong, Hookshot)
    .TagalongHookshot: skip $01
        ; Flag set when using hookshot with a tagalong. Forces game mode check.

    ; $02D1[0x01] - (Tagalong, Hookshot)
    .TagalongAnimationWriteChache: skip $01
        ; Temprary cache location for TagalongAnimationWrite after the hookshot
        ; is finished.

    ; $02D2[0x01] - (Tagalong, Player)
    .TagalongGrabTimer: skip $01
        ; When the player loses a Tagalong object, such as the Super Bomb or
        ; the old man, this timer prevents the object from being reacquired
        ; instantly. While non-zero, prevent the object from being reacquired.

    ; $02D3[0x01] - (Tagalong)
    .TagalongAnimationWrite: skip $01
        ; The tagalong animation step index. Used for writing data.
        ; 0x00-0x13
        ; TODO: Add each animation step.

    ; $02D4[0x01] - (Junk)
    .Junk_02D4: skip $01
        ; Zeroed in one location, never read.

    ; $02D5[0x01] - (Free)
    .Free_02D5: skip $01
        ; Free RAM

    ; $02D6[0x01] - (Junk)
    .Junk_02D6: skip $01
        ; Zeroed twice in tagalong code, never read.

    ; $02D7[0x01] - (Tagalong)
    .TagalongAnimationFrame: skip $01
        ; A Three-frame animation index for the normal tagalong draw routine.
        ; In the normal follower-drawing path, this advances approximately once
        ; every eight frames.

    ; $02D8[0x01] - (Item)
    .RecieveItem: skip $01
        ; The index of the item you receive when you open a chest or pick up
        ; an item off the ground, or otherwise obtain the item (like the player
        ; getting the sword from the Uncle)
        ; TODO: Add all of the available items.

    ; $02D9[0x01] - (Junk)
    Junk_02D9: skip $01
        ; Written to with a value of 0x60 when receiving an item, but never read.

    ; $02DA[0x01] - (Player)
    .PlayerItemPose: skip $01
        ; Flag indicating whether the player is in the pose used to hold an item
        ; or not.
        ; 0x00            - No extra pose.
        ; 0x01, 0x03-0xFF - Holding up item with one hand pose
        ; 0x02            - Holding up item with two hands pose (e.g. triforce)

    ; $02DB[0x01] - (Player, Overworld)
    .PreventWarp: skip $01
        ; Prevents the player from immediately reusing an overworld ground
        ; warp tile they land on, such as when mirroring back onto the Death
        ; Mountain warp.
        ;     0x00 - The ground warp tile can activate if its other checks pass.
        ;     0x01 - Suppress ground warp tile activation until Link steps off.
        ;
        ; Set when starting a world change through the Magic Mirror, a ground 
        ; warp tile, a Mirror return portal, or the Hyrule Castle gate
        ; whirlpool. Cleared when the player tile check detects a non-warp
        ; tile or when Player_ResetState runs.

    ; $02DC[0x02] - (Player)
    .PlayerXCoordCache: skip $01
        ; Mirror of the player's X coordinate which is used in a Bank 07 function
        ; Link_HandleDiagonalKickback.

    ; $02DD[0x01] - (Player)
    .PlayerXCoordCacheHigh: skip $01
        ; The high byte of PlayerXCoordCache.

    ; $02DE[0x02] - (Player)
    .PlayerYCoordCache: skip $01
        ; Mirror of the player's Y coordinate which is used in a Bank 07 function
        ; Link_HandleDiagonalKickback.

    ; $02DF[0x01] - (Player)
    .PlayerYCoordCache: skip $01
        ; The high byte of PlayerYCoordCache.

    ; $02E0[0x01] - (Player)
    .PlayerIsBunny2: skip $01
        ; Flag for Player's graphics set. Mirrored at PlayerIsBunny, One of the 2
        ; could just be removed as they appear to always be eqaul.
        ; 0x00 - Normal Link.
        ; 0x01 - Bunny Link.
        ; All other values are invalid.

    ; $02E1[0x01] - (Player)
    .IsPoofing: skip $01
        ; While nonzero, this means an Ancilla_MorphPoof is active. Created
        ; by AddTransformationCloud when a  bunny/cape transformation cloud
        ; is needed. Pauses normal player state input processing. This is
        ; Cleared when the Ancilla_MorphPoof terminates, and defensively by 
        ; player initialization and several recovery/reset paths.

    ; $02E2[0x01] - (Player)
    .PoofTimer: skip $01
        ; Timer for when the player is poofing.

    ; $02E3[0x01] - (Player)
    .SwordCoolDown: skip $01
        ; Cooldown timer for the sword after dashing through an enemy. Is set on
        ; hits in general, but often irrelevant.

    ; $02E4[0x01] - (Player, Tagalong, Equipment)
    .CutsceneFlag: skip $01
        ; Flag that, if nonzero, will not allow the player to move, tagalongs to
        ; move, will not allow entering the equipment menu, etc. Generally used
        ; during cutscenes such as talking to any npc with an event (zelda, kiki,
        ; priest, etc.)

    ; $02E5[0x02] - (Player, Tile Attribute, High Junk)
    .TileActChest: skip $02
        ; Bitfield for chest interaction. High byte unused but written. SEE TILE
        ; ACT NOTES.
        ; .... cccc
        ; c - Chests (tile types 0x58-0x5D)

    ; $02E7[0x01] - (Playe, Tile Attribute)
    .TileActChestGrave: skip $01
        ; Tile act bitfield for big key locks and gravestone interactions.
        ; SEE TILE ACT NOTES.
        ; bbbb gggg
        ; b - Big key lock (tile types 0x58-0x5D)
        ; g - Gravestone (tile type 0x42)

    ; $02E8[0x01] - (Player, Tile Attribute)
    .TileActSpikes: skip $01
        ; Tile act bitfield for spike/cactus damage and crystal peg barrier
        ; tile interactions.
        ; bbbb ssss
        ; s - Dungeon spike blocks / overworld cacti (tile type 0x44)
        ; b - Raised crystal pegs / blue-orange barriers (tile type 0x67)

    ; $02E9[0x01] - (Item)
    .RecieveItemMethod: skip $01
        ; The method by which the player is recieving an item.
        ; 0x00 - Receiving item from an NPC or message
        ; 0x01 - Receiving item from a chest
        ; 0x02 - Receiving item that was spawned in the game by a sprite
        ; 0x03 - Receiving item that was spawned by a ancilla

    ; $02EA[0x02] - (Player, Tile Attribute, High Junk)
    .ChestTileType: skip $02
        ; Tile type of chests referenced when opening a chest. High byte unused
        ; but written.

    ; $02EC[0x01] - (Player, Ancilla) 
    .LiftableID: skip $01
        ; When the player is near a liftable ancilla, this holds its slot+1. 
        ; Often just used as a non zero check to see if the player can lift
        ; something.

    ; $02ED[0x01] - (Player, Tile Attribute, DesertBarrier) 
    .NearDesertPlaque: skip $01
        ; If nonzero, it indicates that the player is near the plaque tile
        ; type 0x46 that triggers the Desert Palace opening with the Book
        ; of Mudora. See TileActSpikePlaque.

    ; $02EE[0x01] - (Player, Tile Attribute, DesertBarrier)
    .TileActSpikePlaque: skip $01
        ; Tile act bitfield for spike floor and hylian plaques tile interactions.
        ; SEE TILE ACT NOTES.
        ; ssss pppp
        ; p - Plaques (tile type 0x46)
        ; s - Spike floor tiles (tile type 0x0D)

    ; $02EF[0x01] - (Player, Tile Attribute)
    .TileActBreakEntrance: skip $01
        ; Tile act bitfield for dashable (breakable with dash) and entrances
        ; tile interactions. SEE TILE ACT NOTES.
        ; bbbb dddd
        ;   d - Overworld entrance (tile types 0x8E-0x8F)
        ;   b - Bonk/dash-breakable terrain contact bits:
        ;       0x50 green bush, 0x51 off-color bush, 0x57 rock pile

    ; $02F0[0x01] - (DesertBarrier)
    .DesertBarrierFlag: skip $01
        ; When nonzero, the Desert Barrier activates and allows the player to
        ; progress into the Desert Palace.

    ; $02F1[0x01] - (Player)
    .DashStartupTimer: skip $01
        ; Set to 0x40 when dash movement begins. Decremented during the dash
        ; and clamped at 0x20. The initial 0x40/0x3F startup interval 
        ; suppresses normal dash bonk/rebound and delays dash-breaking terrain
        ; interactions.

    ; $02F2[0x01] - (Tagalong, Sprite, Message)
    .TagalongMessageFlags: skip $01
        ; Used as a bitfield of event flags of a temporary nature relating to
        ; Tagalongs. Specifically, these are usually used to indicate if a text
        ; message triggered by a Tagalong has already fired once while being
        ; in a room or an overworld area. Cleared by player reset and
        ; tagalong/ancilla cleanup.
        ; .... .cba
        ; a - Generic tagalong no-timed-message latch channel 0. Also used
        ;     with bit 0x02 as paired state 0x03 by the Hylian Plaque sprite.
        ; b - Generic tagalong no-timed-message latch channel 1. Also used
        ;     with bit 0x01 as paired state 0x03 by the Hylian Plaque sprite.
        ; c - Generic tagalong no-timed-message latch channel 2.

    ; $02F3[0x01] - (Junk)
    .Junk_02F3: skip $01
        ; Zeroed in one place in bank 0x09, but otherwise unused.

    ; $02F4[0x01] - (Player)
    .LiftCache: skip $01
        ; Only use is for caching the current value of $0314 while handling the
        ; A button press.

    ; $02F5[0x01] - (Player, Somaria)
    .PlayerOnSomariaPlat: skip $01
        ; 0x00 - Not on a Somaria platform.
        ; 0x01 - On a Somaria platform.
        ; 0x02 - On a Somaria platform and moving.

    ; $02F6[0x01] - (Player, Tile Attribute, Hookshot)
    .TileActHookshotDoor: skip $01
        ; Bitfield for interaction with hookshot grabbable and key/flagable
        ; door tiles.
        ; kkkk gggg
        ; k - Key Door tiles/ flagable door tiles
        ; g - Tiles grabbable by Hookshot

    ; $02F7[0x01] - (Player, Tile Attribute)
    .TileActRupee: skip $01
        ; Tile act bitfield used by rupees.
        ; bbbb rrrr
        ; b - rupee tiles (low)
        ; r - rupee tiles (high)
        ; SEE TILE ACT NOTES

    ; $02F8[0x01] - (Player)
    .PlayerThud: skip $01
        ; Flag used to make the player make a noise when he gets done bouncing
        ; after a wall he's dashed into. Thus, it only has any use in relation to
        ; dashing.

    ; $02F9[0x01] - (Tagalong)
    .TagalongDraw: skip $01
        ; When set, prevents a tagalong from drawing and forces a game mode
        ; check.

    ; $02FA[0x01] - (Player, Statue)
    .PlayerDrag: skip $01
        ; Flag that is set if you are near a moveable statue (close enough to
        ; grab it) causes the player to drag.

    ; $02FB[0x05] - (Free)
    .Free_02FB: skip $05
        ; Free RAM

    ; ===========================================================================
    ; Page 0x03
    ; ===========================================================================

    ; $0300[0x01] - (Player)
    .ElectrocutionTimer:
        ; Timer for player electrocution.

    ; $0300[0x01] - (Player, Item)
    .ItemStep: skip $01
        ; Step counter for item animations.

    ; $0301[0x01] - (Player, Item)
    .ItemUseFlag1: skip $01
        ; When non zero, the player has something in his hand, poised to strike.
        ; It's intended that only one bit in this flag be set at any time.
        ; Also see ItemUseFlag2
        ; bp.a ethr
        ; b - Boomerang
        ; p - Magic Powder
        ; a - Bow and Arrow
        ; e - Tested for simultaneously with the hammer in many locations. 
        ;     Perhaps this suggests another hammer-like item was cut from the 
        ;     game during development.
        ; t - Tested for exclusively with the rods bit, but no code seems to
        ;     set this particular bit. Perhaps at one point the bits for the
        ;     two rods were separate at some point. TODO
        ; h - Hammer
        ; r - Ice Rod or Fire Rod

    ; $0302[0x01] - (Player)
    .PlayerMovementBlocked: skip $01
        ; Set when the player's attempted movement is blocked. This is not set
        ; while the player is just adjacent to a wall, it represents a movement
        ; update that was blocked or otherwise required collision handling.

    ; $0303[0x01] - (Player, Item)
    .CurrentItem: skip $01
        ; This indicates which secondary item is equipped (aka Y-button item).
        ; See: MenuID_to_EquipID in bank 0x0D.
        ; 0x00 - Nothing
        ; 0x01 - Bombs
        ; 0x02 - Boomerang
        ; 0x03 - Arrows
        ; 0x04 - Hammer
        ; 0x05 - Fire Rod
        ; 0x06 - Ice Rod
        ; 0x07 - Bug catching net
        ; 0x08 - Flute
        ; 0x09 - Lamp
        ; 0x0A - Magic Powder
        ; 0x0B - Bottle
        ; 0x0C - Book of Mudora
        ; 0x0D - Cane of Byrna
        ; 0x0E - Hookshot
        ; 0x0F - Bombos Medallion
        ; 0x10 - Ether Medallion
        ; 0x11 - Quake Medallion
        ; 0x12 - Cane of Somaria
        ; 0x13 - Cape
        ; 0x14 - Magic Mirror

    ; $0304[0x01] - (Player, Item)
    .ActiveItem: skip $01
        ; The actively being used item, copied from CurrentItem.

    ; $0305[0x01] - (Junk)
    .Junk_0305: skip $01
        ; Debug variable only seen in Bank 07. If not equal to 0x01,
        ; it will cause $1E and $1F to not be zeroed out every frame,
        ; which could cause some graphical oddities.

    ; $0306[0x01] - (Junk)
    .Junk_0306: skip $01
        ; Only written to as a temporary cache for the A button action
        ; $036C but never read from.

    ; $0307[0x01] - (Item)
    .RodType: skip $01
        ; Contains ActiveItem minus 4 to get rod type. This is used to change the
        ; palette of the rod during player OAM and to control which ice or fire
        ; ancilla to spawn from it.
        ;   0x01 - Fire rod
        ;   0x02 - Ice rod
        ; Any other value would crash the game on use.

    ; $0308[0x01] - (Player)
    .AAction: skip $01
        ; Bitfield for certain A button presses.
        ; h... ..dt
        ;   h - Carrying/tossing item (including wishing wells)
        ;   d - Desert prayer
        ;   t - Tree pull

    ; $0309[0x01] - (Player)
    .PlayerCarryFlag: skip $01
        ; Bitfield for carry-related actions.
        ; .... ..tl
        ;   t - Tossing object
        ;   l - Lifting object

    ; $030A[0x01] - (Player, OAM)
    .PlayerActionPoseStep:
        ; Selects the player's pose for the current action animation such as
        ; grabbing, pulling, lifting, carrying, throwing, or praying to open
        ; Desert Palace. The active action determines what each step means.
        ; Desert Palace prayer advances from 0x00 through 0x03 and holds the
        ; final pose. Tree pulling also uses 0x04.

    ; $030A[0x01] - (Player, Dungeon)
    .PlayerSpiralStairMoveStep: skip $01
        ; Tracks the player's automatic movement through a spiral staircase.
        ; 0x00 - Moving toward the point where the player is repositioned.
        ; 0x01 - Repositioned; lining up with the stair exit.
        ; 0x02 - Aligned with the exit; move down-screen.

    ; $030B[0x01] - (Player)
    .PlayerActionPoseTimer: skip $01
        ; Counts down until the player changes pose while pulling, dragging
        ; a statue, or lifting and throwing an object. The action handler
        ; sets the next pose step at $030A and reloads this timer.

    ; $030C[0x01] - (Free)
    .Free_030C: skip $01
        ; Free RAM.

    ; $030D[0x01] - (Player, OAM)
    .PlayerSweat: skip $01
        ; Player sweat drop animation.

    ; $030E[0x01] - (Junk)
    .Junk_030E: skip $01
        ; Cleared to 0x00 by player initialization and action resets.
        ; Its only known read is as an offset in an unused routine for
        ; drawing extra sprites around Link.

    ; $030F[0x01] - (Free)
    .Free_030F: skip $01
        ; Free RAM.

    ; $0310[0x02] - (Dungeon)
    .FloorVelocityY: skip $02
        ; The Y velocity of a moving floor (For example: Mothula's room).

    ; $0312[0x02] - (Dungeon)
    .FloorVelocityX: skip $02
        ; The X velocity of a moving floor (For example: Mothula's room).

    ; $0314[0x01] - (Player, Sprite)
    .SpriteLift: skip $01
        ; The index (the X in $0DD0 for example) of a liftable sprite that the
        ; player is near, +1.

    ; $0315[0x01] - (Player)
    .LinkCollisionContext: skip $01
        ; 0x00 - Cleared by the player-property reset.
        ; 0x01 - Normal cardinal collision checks.
        ; 0x02 - Extra BG1 collision checks in moving wall rooms + Normal
        ;        cardinal collision checks.
        ; The extra checks preserve certain door flags and sets different
        ; push/bonk flags.

    ; $0316[0x01] - (Player, Dungeon)
    .MovingWallBG1Collision: skip $01
        ; Saved nearby tile collision flags from BG1 in moving wall rooms.
        ; Solid tile bits: 0x08 upper-left, 0x04 upper-right,
        ;                  0x02 lower-left, 0x01 lower-right.
        ; ORed with the normal-layer result to detect Link being pinned.
        ; The combined byte must equal 0x0F.

    ; $0317[0x01] - (Player, Junk)
    .Junk_0317: skip $01
        ; ORed with $0316 in Link_HandleVelocity. If the result is 0x0F,
        ; the routine returns before normal movement but nothing ever writes
        ; to this value.

    ; $0318[0x02] - (Player, Dungeon)
    .FloorY: skip $02
        ; Scratch spaced used for caching the player's Y coordinate during moving
        ; floor routines.

    ; $031A[0x02] - (Player, Dungeon)
    .FloorX: skip $02
        ; Scratch spaced used for caching the player's X coordinate during moving
        ; floor routines.

    ; $031C[0x01] - (Player, OAM)
    .PlayerSpinGFX: skip $01
        ; Animation GFX for spin attack animations, including medallions.

    ; $031D[0x01] - (Player, OAM)
    .PlayerSpinStep: skip $01
        ; Animation step for spin attack animations, including medallions.

    ; $031E[0x01] - (Player, OAM)
    .PlayerSpinStepOff: skip $01
        ; Used as an offset for a table to retrieve values for $031C. The offset
        ; comes in increments of four, depending on which direction the player is
        ; facing when he begins to spin. This makes sense, given that he always
        ; spins the same direction, and allows for reusability between the
        ; different directions, each one being a sub set of the full sequence.

    ; $031F[0x01] - (Player, OAM)
    .IFrameTimer: skip $01
        ; Countdown timer for invulnerability frames. Causes the player's sprite 
        ; to flash on and off.

    ; $0320[0x02] - (Tile Attribute, High Junk)
    .MovingFloorTileAct:
        ; Bitfield for interaction with moving floor tiles
        ; ........ ....mmmm
        ; m - Moving floor
        ; High byte unused but written.

    ; $0322[0x01] - (Player)
    .Unknown_0322: skip $01
        ; TODO: Some player related bitfield flagging interaction with
        ; MovingFloorTileAct?

    ; $0323[0x01] - (Player, OAM)
    .PlayerHeadingMirror: skip $01
        ; A sudo mirror of PlayerHeading, which is an indicator for which
        ; direction you are facing. Only used in the rendering of the player's
        ; OAM data in Bank 0x0D. Has one case where it is not a 1 for 1 match
        ; with PlayerHeading in PlayerOAM_Main in bank 0x0D. Explicitly set to
        ; down (0x02) for Desert prayer.

    ; $0324[0x01] - (Player, Item)
    .AddSpell: skip $01
        ; A flag telling a medallion spell it's okay to proceed with the effect.
        ; If set to 1, the effect will wait until it is set to 0 to activate.
        ; Kan: When nonzero, prevents medallion spell ancillae from being added.
        ; Flagged by medallion use routines to prevent multiple from being added.

    ; $0325[0x01] - (Junk)
    .Junk_0325: skip $01
        ; Almost free RAM but cleared by the medallion spells.

    ; $0326[0x02] - (Player)
    .PlayerMomentumY: skip $02
        ; Y momentum for ice/swimming. When a direction is released, these count
        ; down to 0.

    ; $0328[0x02] - (Player)
    .PlayerMomentumX: skip $02
        ; X momentum for ice/swimming. When a direction is released, these count
        ; down to 0.

    ; $032A[0x01] - (Player)
    .PlayerSwimStrokePhase: skip $01
        ; The step of the player's swim stroke. Set to $01 when a strong stroke
        ; begins. Incremented whenever PlayerSwimStrokeTimer expires. On
        ; reaching 0x05, it is reset to 0x00 and the strong-stroke bits in
        ; PlayerStroke are cleared.

    ; $032B[0x02] - (Player)
    .PlayerSwimY: skip $02
        ; Used to index Y accelaration for swim thrust changes. Max expected
        ; value is 0x0002.

    ; $032D[0x02] - (Player)
    .PlayerSwimX: skip $02
        ; Used to index X accelaration for swim thrust changes. Max expected
        ; value is 0x0002.

    ; $032F[0x02] - (Player)
    .PlayerSwimYAccReset: skip $02
        ; Flag checking swim Y accleration resets.

    ; $0331[0x02] - (Player)
    .PlayerSwimXAccReset: skip $02
        ; Flag checking swim Y accleration resets.

    ; $0333[0x01] - (Torch)
    .TorchTileType: skip $01
        ; Stores the tile type that the lantern fire or fire rod shot is
        ; currently interacting with.

    ; $0334[0x02] - (Player)
    .PlayerMaxSwimYAcc: skip $02
        ; The max Y accelaration when swimming.

    ; $0336[0x02] - (Player)
    .PlayerMaxSwimXAcc: skip $02
        ; The max X accelaration when swimming.

    ; $0338[0x02] - (Player)
    .PlayerSwimYMomentumDir: skip $02
        ; Y momentum direction while swimming or sliding on ice. The high
        ; byte is always 0.
        ;     0x0000 = Up (negative Y)
        ;     0x0001 = Down (positive Y)

    ; $033A[0x02] - (Player)
    .PlayerSwimXMomentumDir: skip $02
        ; X momentum direction while swimming or sliding on ice. The high
        ; byte is always 0.
        ;     0x0000 = Left (negative X)
        ;     0x0001 = Right (positive X)

    ; $033C[0x02] - (Player)
    .PlayerSwimYAcc: skip $02
        ; Y swim acceleration.

    ; $033E[0x02] - (Player)
    .PlayerSwimXAcc: skip $02
        ; X swim acceleration.

    ; $0340[0x01] - (Player)
    .PlayerSwimDir: skip $01
        ; Bitfield for swim direction:
        ; .... udlr
        ;   u - up
        ;   d - down
        ;   l - left
        ;   r - right

    ; $0341[0x02] - (Player, Tile Attribute, High Junk)
    .PlayerSwimTileAct: skip $02
        ; Tile act bitfield used by water. The high byte is written to but
        ; never used.
        ; bbbb dddd
        ;   b - tile 0B Waterfall? TODO: Verify this.
        ;   d - deep water
        ; SEE TILE ACT NOTES.

    ; $0343[0x02] - (Player, Tile Attribute, High Junk)
    .PlayerDiveTileAct: skip $02
        ; Tile act bitfield used by tile 0A and another nothing. Used to detect
        ; whether the player should jump in or out of water. The high byte is
        ; written to but never used.
        ; .... nnnn
        ; n - normal tile
        ; SEE TILE ACT NOTES.

    ; $0345[0x01] - (Player)
    .InDeepWater: skip $01
        ; Set to 1 when we are in deep water. 0 otherwise.

    ; $0346[0x02] - (Player, Palette)
    .PlayerPalette: skip $02
        ; Exclusively used in Bank 0x0D for the purposes of drawing the player. 
        ; This value gets bitwise OR-ed in to supply the palette bits of the 
        ; player's sprite. It's only intended to take on one of two values - 
        ; 0x0E00, or 0x0000. 0x0E00 indicates that palette 7 is being used, and 
        ; 0x0000 indicates that palette 0 is being used. Sometimes the player's 
        ; palette swaps so that the player won't turn translucent when color 
        ; addition is active. An example of this would be in the Flute Boy's 
        ; meadow when he disappears. See $0ABD for more info.

    ; $0348[0x02] - (Player, Tile Attribute, High Junk)
    .PlayerIceTileAct: skip $02
        ; Bitfield for interaction with icy floor tiles. The high byte is
        ; written to but never used.
        ; jjjj iiii
        ; i - Ice palace icy tile 1
        ; j - Ganon's Tower icy tile 2
        ; SEE TILE ACT NOTES.

    ; $034A[0x02] - (Player, Tile Attribute, High Junk)
    .PlayerIceWalking: skip $02
        ; Flag indicating whether Link is moving or not. (I think)
        ; Kan Appears to flag what type of ice floor Link is walking on.
        ; TODO: Confirm this. The high byte is written to but never used.

    ; $034C[0x02] - (Player, Tile Attribute, High Junk)
    .PlayerWaterStairTileAct: skip $02
        ; Tile act bitfield for the top of water staircase tile interactions
        ; (overlay mask 1C). The high byte is written to but never used.
        ; ....ssss
        ; s - Water staircase
        ; SEE TILE ACT NOTES.

    ; $034E[0x01] - (Player)
    .PlayerSomariaDraw: skip $01
        ; TODO: Definitely related to Somaria platforms and how the player is
        ; displayed when on a Somaria platform.

    ; $034F[0x01] - (Player)
    .PlayerStroke: skip $01
        ; If nonzero, the player does the harder stroke while swimming. This is
        ; triggered by pressing the A, B, or Y buttons while swimming, but ends
        ; shortly. It has no bearing on his swimming speed, though.

    ; $0350[0x01] - (Junk)
    .Junk_0350: skip $01
        ; A possible debug variable that is written to in several places but
        ; never read from.

    ; $0351[0x01] - (Player, OAM)
    .PlayerShadowGFX: skip $01
        ; Controls the graphical effect around Link's feet:
        ;   0x00 - Regular shadow
        ;   0x01 - Water ripple
        ;   0x02 - Tall grass
        ;   Everything after 0x02 is also the water ripple.

    ; $0352[0x02] - (Player, OAM)
    .PlayerOAMOffset: skip $02
        ; Used exclusively during writing the player's OAM data (bank 0x0D) as an
        ; offset into the low OAM buffer ($0800).

    ; $0354[0x01] - (Player, OAM)
    .PlayerAuxAnimationIndex: skip $01
        ; Index of animation for the Player's auxiliary sprite objects.

    ; $0355[0x01] - (Player, OAM)
    .PlayerShadowAnimationStep: skip $01
        ; Secondary water / grass timer. Increments when $0356 reaches 9. Values
        ; range from 0 to 2, and gets set back to 0 when it reaches 3.

    ; $0356[0x01] - (Player, OAM)
    .PlayerShadowAnimationTimer: skip $01
        ; Primary water / grass timer. Valuess range from 0 to 8, and gets set
        ; back to 0 when it reaches 9.

    ; $0357[0x02] - (Player, Tile Attribute, High Junk)
    .PlayerGrassWarpTileAct: skip $02
        ; Bitfield for interaction with thick grass / warp tiles. The high byte
        ; is written to but never used.
        ; wwww gggg
        ; g - bits are for thick grass tiles
        ; w - bits are for warp tiles (blue on OW, orange in dungeons)
        ; SEE TILE ACT NOTES.

    ; $0359[0x02] - (Player, Tile Attribute, High Junk)
    .PlayerShallowWaterTileAct: skip $02
        ; Bitfield for interaction with shallow water tiles. The high byte is
        ; written to but never used.
        ; .... wwww
        ; w - Shallow water tiles
        ; SEE TILE ACT NOTES.

    ; $035B[0x02] - (Player, Tile Attribute, High Junk)
    .PlayerDiggableTileAct: skip $02
        ; Bitfield for interaction with destruction aftermath tiles (bushes,
        ; rockpiles, etc). Kan: Tile act bitfield used by diggable ground.
        ; TODO: Confirm which is true. The high byte is written to but never used.
        ; .... aaaa
        ; a - aftermath tiles
        ; SEE TILE ACT NOTES.

    ; $035D[0x02] - (Player, OAM)
    .PlayerShadowProp: skip $02
        ; OAM properties of the player's shadow / water ripples / tall grass.

    ; $035F[0x01] - (Item)
    .BoomerangActive:
        ; A flag indicating the boomerang is active.

    ; $035F[0x01] - (Game Over)
    .GameOverText: skip $01
        ; Used by GAME OVER text for indexing.

    ; $0360[0x01] - (Player)
    .PlayerZapRecoil: skip $01
        ; A flag that, when nonzero, causes Link to be electrocuted when
        ; touching an enemy.

    ; $0361[0x01] - (Free RAM)
    .Free_0361: skip $01
        ; Free RAM.

    ; $0362[0x01] - (Player)
    .PlayerHopZSpeed1: skip $01
        ; Something to do with the player's Z speed while hopping off cliffs.
        ; TODO: Confirm this.

    ; $0363[0x01] - (Player)
    .PlayerHopZSpeed2: skip $01
        ; Something to do with the player's Z speed while hopping off cliffs.
        ; Often appears as the same value as PlayerHopZSpeed1 a lot but not
        ; always.
        ; TODO: Confirm this.

    ; $0364[0x02] - (Player)
    .PlayerHopZ: skip $02
        ; Acts as a Z-coordinate sort of when jumping ledges.

    ; $0366[0x02] - (Player, Tile Attribute, High Junk)
    .PlayerReadableTileAct: skip $02
        ; Flag stating that the player is about to read something (assuming
        ; they're facing north) Used with telepath tiles and signs. The high byte
        ; is written to but never used.
        ; Kan: Tile act bitfield used by liftables in some weird way??
        ; .... llll
        ; SEE TILE ACT NOTES
        ; TODO: Confirm which is correct.

    ; $0368[0x01] - (Player, Tile)
    .LiftedTypeRight: skip $01
        ; The value of $036A shifted right once (divided by two).
        ; Used in the context of lifting tiles like bushes, rocks, etc.
        ; 0x00 - sign
        ; 0x01 - small light rock
        ; 0x02 - green bush
        ; 0x03 - off-color bush
        ; 0x04 - small heavy rock
        ; 0x05 - large light rock
        ; 0x06 - large heavy rock
        ; TODO: Verify these values. See $03D37C

    ; $0369[0x01] - (Player, Tile)
    .Junk_0369: skip $01
        ; The value of $036A shifted left once (multiplied by two).
        ; Would be considered the "LiftedTypeLeft" but this is never actually
        ; read from.

    ; $036A[0x01] - (Player, Tile, High Junk)
    .LiftedType: skip $01
        ; When interacting with liftable tiles, this is an index that which type.
        ; Note: This value is always even, for whatever reason.
        ; 0x00 - sign
        ; 0x02 - small light rock
        ; 0x04 - green bush
        ; 0x06 - off-color bush
        ; 0x08 - small heavy rock
        ; 0x0A - large light rock
        ; 0x0C - large heavy rock

    ; $036B[0x01] - (Player, Death)
    .DeathSpin: skip $01
        ; Flags that the player is in the death spin animation.
        ; This is also set to 00 as the high byte of LiftedType. But this is
        ; never read as the high byte.

    ; $036C[0x01] - (Player)
    AActionIndex: skip $01
        ; Index for which action to perform when A is pressed. See $039C4F
        ; in Bank 0x07.
        ;   0x00 - Prayer (unused)
        ;   0x01 - Lift/Carry/Throw
        ;   0x02 - Dash
        ;   0x03 - Grab
        ;   0x04 - Read
        ;   0x05 - Open chest
        ;   0x06 - Drag statue
        ;   0x07 - Rupee pull (not actually set)

    ; $036D[0x01] - (Tile Attribute)
    .LedgeTileAct: skip $01
        ; Detection bitfield for vertical ledge tiles.
        ; dddd uuuu 
        ; d - bits are for ledge tiles facing down
        ; u - bits are for ledge tiles facing up
        ; SEE TILE ACT NOTES

    ; $036E[0x01] - (Tile Attribute)
    .DiagonalTileAct1: skip $01
        ; Detection bitfield for horizontal ledge tiles and up + horizontal
        ; ledge tiles.
        ; dddd hhhh
        ; h - Ledge tiles facing left or right
        ; d - Ledge tiles facing up + left or up + right
        ; SEE TILE ACT NOTES

    ; $036F[0x01] - (Tile Attribute)
    .DiagonalTileAct2: skip $01
        ; Detection bitfield for down + horizontal ledge tiles.
        ; .... dddd
        ; d - Ledge tiles facing down + left or down + right
        ; SEE TILE ACT NOTES

    ; $0370[0x01] - (Player, Overworld, Tile Attribute)
    .PlayerSpecialCornerTileAct: skip $01
        ; Bitfield for special "corner" tile types. These are only used on the
        ; overworld for corners that need the player to end up more south than
        ; other cliffs such as the sharp corners in the Eastern Palace area.
        ; bbbb aaaa
        ; a - Type 0x4C/0x4D tiles. Puts the PlayerState into 0x0F.
        ;     (TODO: UNUSED: Kan claims these tiles never appear in
        ;     the overworld)
        ; b - type 0x4E/0x4F tiles. Puts the PlayerState into 0x10.
        ; SEE TILE ACT NOTES

    ; $0371[0x01] - (Player)
    .PushAnimationTimer: skip $01
        ; Timer used to start and restart Link's pushing animation.

    ; $0372[0x01] - (Player)
    .IsDashing: skip $01
        ; A flag indicating whether the player is dashing.

    ; $0373[0x01] - (Player)
    .PlayerDamage: skip $01
        ; Putting a non zero value here indicates how much life to subtract from
        ; the player.
        ; 0x08 = one heart

    ; $0374[0x01] - (Player)
    .DashChargeTimer: skip $01
        ; Countdown timer for when the player is charging up for a dash.
        ; Starts as 0x1D, when this reaches 0, start the dash. 

    ; $0375[0x01] - (Player)
    .LedgeHopTimer: skip $01
        ; This is the timer that is used to count down how long it takes before
        ; the player can jump off a ledge. Starts at 0x13, though it doesn't
        ; appear to decrement every frame.

    ; $0376[0x01] - (Player)
    .PlayerGrabbing: skip $01
        ; .... ..sw
        ; s - grabbing statue
        ; w - grabbing wall

    ; $0377[0x01] - (Player)
    .PlayerGrabbingAnimation: skip $01
        ; The animation state of the player while grabbing. Used in the
        ; Master Sword ceremony.

    ; $0378[0x01] - (Player)
    .StairFaceTimer: skip $01
        ; A timer that runs while going on spiral staircases that controls
        ; when to change the player's facing direction.

    ; $0379[0x01] - (Player)
    .PreventAAction: skip $01
        ; If non-zero, this will prevent A button actions.

    ; $037A[0x01] - (Player, Item)
    .ItemUseFlag2: skip $01
        ; Bitfield for Y-item usage.
        ; See also: ItemUseFlag1
        ; ..bn ch.s
        ;   b - book
        ;   n - net
        ;   c - canes
        ;   h - hookshot
        ;   s - shovel

    ; $037B[0x01] - (Player)
    .PlayerInvulnerable: skip $01
        ; If nonzero, disables Link's ability to receive hits from
        ; sprites. (But not pits)

    ; $037C[0x01] - (Player, Free, Junk)
    .PlayerSleepModule: skip $01
        ; Submodule index for the player asleep in bed state at the beginning of
        ; the game (State 0x16). See LinkState_Sleeping for more details. This
        ; Could be used as Free RAM under the condition its not used while Link
        ; is asleep.

    ; $037D[0x01] - (Player)
    .PlayerSleepPose: skip $01
        ; Used to determine the player sprite's pose during the opening
        ; sequence. This value also affects the player's bedspread (unfurls the
        ; covers after hitting state 1).
        ; 0 - Player is in bed with eyes shut.
        ; 1 - Player is in bed with eyes open.
        ; 2 - Player is jumping out of bed.

    ; $037E[0x01] - (Player, Item, Hookshot)
    .HookshotDrag: skip $01
        ; Bitfield for hookshot drag stuff.
        ; .... ..ld
        ;   d - Hookshot drag in effect
        ;   l - Set when crossing a hop tile. Seems to flag which layer to read
        ;       from.

    ; $037F[0x01] - (Player, Cheat)
    .CheatWallsWarp: skip $01
        ; When nonzero, allow walk through walls and 2-way overworld warping.

    ; $0380[0x05] - (Ancilla)
    .AncMiscA: skip $05
        ; A misc variable used by ancillae. Only intended to be used by the
        ; first 5 slots.

    ; $0385[0x0A] - (Ancilla)
    .AncMiscB: skip $0A
        ; A misc variable used by ancillae.

    ; $038F[0x05] - (Ancilla)
    .AncMiscC: skip $05
        ; A misc variable used by ancillae. Only intended to be used by the
        ; first 5 slots. Only used by hammer hit stars and gravestones.

    ; $0394[0x05] - (Ancilla)
    .AncMiscD: skip $05
        ; A misc variable used by ancillae. Only intended to be used by the
        ; first 5 slots. Often used as a timer.

    ; $0399[0x02] - (Item, Boomerang, Junk)
    .BoomerangWallSparkY: skip $02
        ; Used as a temporary copy of the boomerang's Y coordinate when
        ; calculating where to place the wall hit object that results from the
        ; boomerang hitting a wall. This could easily be moved to some temp work
        ; RAM rather than reserving a whole address for this.

    ; $039B[0x02] - (Item, Boomerang, Junk)
    .BoomerangWallSparkY: skip $02
        ; Used as a temporary copy of the boomerang's X coordinate when
        ; calculating where to place the wall hit object that results from the
        ; boomerang hitting a wall. This could easily be moved to some temp work
        ; RAM rather than reserving a whole address for this.

    ; $039D[0x01] - (Item, Hookshot)
    .HookshotIndex:
        ; The slot index of the hookshot ancilla in the ancilla table.

    ; $039D[0x01] - (Item, Boomerang)
    .BoomerangInitDirection:
        ; Stores the direction of the boomerang when it is initially thrown.
        ; TODO: Verify these directions
        ; .... uplr
        ; u - Up
        ; d - Down
        ; l - Left
        ; r - Right

    ; $039D[0x01] - (Game Over)
    .GameOverLetterFollowers: skip $01
        ; This is how many letters will be following the "leader" letter as the
        ; GAME OVER text slides across the screen. This is the G when moving left
        ; and then the R when moving right.

    ; $039E[0x01] - (Free)
    .Free_039E: skip $01
        ; Free RAM

    ; $039F[0x05] - (Ancilla)
    .AncMiscE: skip $05
        ; A misc variable used by ancillae. Only intended to be used by the
        ; first 5 slots. Often used as a timer.

    ; $03A4[0x05] - (Ancilla)
    .AncMiscF: skip $05
        ; A misc variable used by ancillae. Only intended to be used by the
        ; first 5 slots.

    ; $03A9[0x05] - (Ancilla)
    .AncMiscG: skip $05
        ; A misc variable used by ancillae. Only intended to be used by the
        ; first 5 slots.

    ; $03AE[0x03] - (Free)
    .Free_03AE: skip $03
        ; Free RAM

    ; $03B1[0x05] - (Ancilla)
    .AncMiscH: skip $05
        ; A misc variable used by ancillae. Only intended to be used by the
        ; first 5 slots. Often used as a timer.

    ; $03B6[0x04] - (Grave)
    .GraveOpenTargetHigh:
        ; The high byte of where the grave tile should be placed after its open.
        ; TODO: Total of 4 slots? Unsure.

    ; $03B6[0x04] - (Door, Ancilla)
    .BombDoorDebrisTargetX: skip $04
        ; 16-bit X value storing where the debris should draw. Total of 2 slots.

    ; $03BA[0x04] - (Grave)
    .GraveOpenTargetLow:
        ; The low byte of where the grave tile should be placed after its open.
        ; TODO: Total of 4 slots? Unsure.
        
    ; $03BA[0x04] - (Door, Ancilla)
    .BombDoorDebrisTargetY: skip $04
        ; 16-bit Y value storing where the debris should draw. Total of 2 slots.

    ; $03BE[0x02] - (Door, Ancilla)
    .BombDoorDebrisDir: skip $02
        ; Bomb door direction value, used to determine which was the debris
        ; should draw. Total of 2 slots.
        ; 0 - Up
        ; 1 - Down
        ; 2 - Left
        ; 3 - Right

    ; $03C0[0x02] - (Door, Ancilla)
    .BombDoorDebrisTimer: skip $02
        ; A timer used to keep track of how long bomb door rock debris
        ; ancillae draw.

    ; $03C2[0x0?] - (Ancilla)
    .AncMiscI:
        ; A misc variable used by ancillae.
        ; TODO: Verify the size of this var. Has several uses with X although its
        ; exact use is unclear. If it is more than 2, then it overlaps with some
        ; of the later vars.

    ; $03C2[0x02] - (Door, Ancilla)
    .BombDoorDebrisCounter: skip $02
        ; A step counter used by the bomb door debris.

    ; $03C4[0x01] - (Ancilla)
    .AncSearch: skip $01
        ; Used to search through ancillae when every front slot is occupied.

    ; $03C5[0x05] - (Ancilla)
    .AncMiscJ: skip $05
        ; A misc variable used by ancillae. Only intended to be used by the
        ; first 5 slots.

    ; $03CA[0x05] - (Ancilla)
    .AncMiscK: skip $05
        ; A misc variable used by ancillae. Only intended to be used by the
        ; first 5 slots. Mostly used as a pseudo bg selector.

    ; $03CF[0x06] - (Ancilla)
    .AncMiscL: skip $03
        ; A misc variable used by ancillae. Only intended to be used by the
        ; first 6 slots.

    ; $03D2[0x0?] - (Ancilla, Bomb)
    .BombWaterRippleAnimationStep:
        ; Used as an animation step counter for water ripples under bombs
        ; that are sitting in shallow water. Probably only intended to be
        ; used by the first 5 slots, but this overlaps with the next vars.
        ; TODO: Confirm.

    ; $03D5[0x06] - (Ancilla, Bomb, Somaria)
    .AncThrownOffEdge: skip $06
        ; A flag when nonzero causes liftable ancillae such as bombs and somaria
        ; blocks to transition to BG1 (meaning they were thrown off an edge).
        ; Only intended to be used by the first 6 slots.

    ; $03DB[0x06] - (Ancilla, Somaria, Junk)
    .SomariaOnButtonTiles: skip $06
        ; A count of how many button tiles a Somaria block is covering on
        ; the floor. This could easily be replaced by a temporary RAM value.

    ; $03E1[0x0?] - (Ancilla, Bomb)
    .BombWaterRippleAnimationTimer: skip $03
        ; Used as an animation timer for water riplles under bombs that
        ; ast sitting in shallow water. Probably only intended to be
        ; used by the first 5 slots, but this overlaps with the next vars.
        ; TODO: Confirm.

    ; $03E4[0x05] - (Ancilla)
    .AncTileInteraction: skip $05
        ; Used by the ancilla check tile collision function to store what
        ; tile the ancilla has interacted with. Only intended to be used by
        ; the first 5 slots.

    ; $03E9[0x01] - (Ancilla, Grave)
    .GraveActive: skip $01
        ; A flag when nonzero indicates that a gravestone is active.

    ; $03EA[0x05] - (Ancilla)
    .AncPreventLift: skip $05
        ; A flag when nonzero prevents ancillae from being picked up. This
        ; only really applies to ancillae that could be picked up in the
        ; first place like bombs and somaria blocks. Only intended to be
        ; used by the first 5 slots.

    ; $03EF[0x01] - (Player, OAM)
    .PlayerSwordUp: skip $01
        ; A flag when nonzero, forces Link to the pose where he is holding
        ; his sword up. One example of where this is used is right after
        ; Ganon is defeated.

    ; $03F0[0x01] - (Flute)
    .FluteTimer: skip $01
        ; Countdown timer for playing the flute. Prevents it from being played
        ; less than 0x80 frames apart.

    ; $03F1[0x01] - (Tile Attribute)
    .ConveyorTileActUpDown: skip $01
        ; Tile act bitfield used by up and down conveyor belts.
        ; dddd uuuu
        ;   u - upwards
        ;   d - downwards
        ; SEE TILE ACT NOTES

    ; $03F2[0x01] - (Conveyor, Tile Attribute)
    .ConveyorTileActRightLeft: skip $01
        ; Tile act bitfield used by left and right conveyor belts.
        ; rrrr llll
        ;   l - leftwards
        ;   r - rightwards
        ; SEE TILE ACT NOTES

    ; $03F3[0x01] - (Conveyor, Tile Attribute)
    .ConveyorType: skip $01
        ; The conveyor type the player is standing on if any.
        ;   0x00 - none
        ;   0x01 - up
        ;   0x02 - down
        ;   0x03 - left
        ;   0x04 - right

    ; $03F4[0x01] - (Item, Somaria)
    .SomariaLineCount: skip $01
        ; A count of all Somaria lines in the current room. This is used as
        ; a way to skip some logic while using the cane of Somaria in rooms
        ; with no lines to place a platform on.

    ; $03F5[0x02] - (Player)
    .PlayerBunnyTimer: skip $02
        ; The timer for the player's tempbunny state. When it reaches zero you
        ; returns to the normal Player state. When the player is hit, this timer
        ; is always reset to zero. This is always set to 0x100 when a yellow
        ; hunter (transformer) hits him. If the player is not in a normal mode,
        ; however, it will have no effect on him.

    ; $03F7[0x01] - (Player)
    .PlayerBunnyFlag: skip $01
        ; Flag when nonzero indicating the "poof" needs to occur for the player
        ; to transform to or from the tempbunny.

    ; $03F8[0x01] - (Player)
    .PlayerPullAndRoll:
        ; A flag when nonzero means you are near a PullForRupees or gargoyle
        ; grate sprite and can perform the pulling and rolling backwards action.

    ; $03F9[0x01] - (Player, Hookshot)
    .HookshotDragTimer: skip $01
        ; A timer that counts down from 4 to prevent toggling bit 1 of
        ; HookshotDrag. Used to preven the hookshot drag from triggering
        ; every frame.

    ; $03FA[0x02] - (Player, OAM)
    .SwordShiledExtraOAMX: skip $02
        ; The 9th bit of OAM X coordinate for drawing Link's sword and shield.
        ; Used to put the player's sword and sheild off-screen when you don't
        ; have the sheild or are not currently using your sword.

    ; $03FC[0x01] - (Item, Minigame)
    .SelectedYItemOverride: skip $01
        ; If nonzero, this value will override the player's currently selected
        ; Y-item for use in minigames such as the digging game or the arrow
        ; shooting game.
        ; 0x00 - Selected item
        ; 0x01 - Shovel
        ; 0x02 - Bow
        ; Everything else after 0x02 will be the shovel.

    ; $03FD[0x01] - (Travel Bird, Dungeon)
    .UsingTravelBirdInside: skip $01
        ; A flag when nonzero indicates that the travel bird is in use indoors,
        ; which under vanilla circumstances is only in Agahnim's second boss
        ; fight room.

    ; $03FE[0x02] - (Free)
    .Free_03FE: skip $02
        ; Free RAM.

    ; ===========================================================================
    ; Page 0x04
    ; ===========================================================================

    ; $0400[0x02] - (Dungeon, Low Junk)
    .UnlockedDoors: skip $02
        ; In the current room, each bit corresponds to a door being opened. If
        ; set, it has been opened by some means (bomb, key, etc.) The low byte
        ; is written to but unused.
        ; dddd .... .... ....
        ; d - Door

    ; $0402[0x01] - (Dungeon)
    .OpenDoors:
        ; Doors opened (not necessarily unlocked) in a given room
        ; Not a very consistent reference.
        ; Definitely flags the TR eye door and some shutters

    ; $0403[0x01] - (Dungeon, Objects)
    .DunRoomInfo: skip $01
        ; Contains room information, such as whether the boss in this room
        ; has been defeated. Loaded on every room load according to map
        ; information that is stored as you play the game.
        ; bk54 3210
        ;   b - Boss kill / heart container / prevent damage
        ;   k - Key / heart piece / crystal
        ;       (unused for crystals, but prevents them from dropping)
        ;   5 - Chest 5 / 2nd key / heart piece
        ;   4 - Chest 4 / rupee floor / swamp drains / bombable floor / mire wall
        ;   3 - Chest 3 / pod or desert wall
        ;   2 - Chest 2
        ;   1 - Chest 1
        ;   0 - Chest 0

    ; $0404[0x01] - (Free)
    .Free_0404: skip $01
        ; Free RAM.

    ; $0405[0x01] - (Junk)
    .Junk_0405: skip $01
        ; Would be Free RAM becuase its never written to, but it is read
        ; once in bank 0x00.

    ; $0406[0x02] - (Free)
    .Free_0406: skip $02
        ; Free RAM.

    ; $0408[0x02] - (Dungeon)
    .VisitedQuad: skip $02
        ; Only low byte is used. This is a record of the quadrants that
        ; the player has visited in the current room.
        ; This is written back to SRAM when the player leaves the current
        ; room. Specifically, the lowest 4 bits are bitwise ORed back
        ; into the SRAM location for the room ($7EF000[0x280]).
        ; .... .... .... abcd
        ;   a - north west
        ;   b - north east
        ;   c - south west
        ;   d - south east

    ; $040A[0x02] - (Overworld)
    .OWAreaIndex2: skip $02
        ; Most of the time is a mirror of OWAreaIndex, however there are cases
        ; where they are not equal. Such as when exiting a special area and when
        ; exiting certain simple dungeon exits.

    ; $040C[0x02] - (Dungeon, High Junk)
    .DungeonIndex: skip $02
        ; Dungeon ID / Dungeon index multiplied by 2. If it's equal to 0xFF,
        ; that means there is no map, keys, boss, etc. for that section of the
        ; underworld. There is a data table of values that depend on the
        ; entrance you go in how this gets selected. The high byte is unused
        ; technically but is zeroed out and is read from.
        ; 0x00 - Sewer Passage
        ; 0x02 - Hyrule Castle
        ; 0x04 - Eastern Palace
        ; 0x06 - Desert Palace
        ; 0x08 - Hyrule Castle Tower (Agahnim 1)
        ; 0x0A - Swamp Palace
        ; 0x0C - Dark Palace
        ; 0x0E - Misery Mire
        ; 0x10 - Skull Woods
        ; 0x12 - Ice Palace
        ; 0x14 - Tower of Hera
        ; 0x16 - Gargoyle's Domain
        ; 0x18 - Turtle Rock
        ; 0x1A - Ganon's Tower
        ; 0xFF - Caves, Houses, and other inside areas that don't have an
        ;        assigned dungeon.

    ; $040E[0x01] - (Dungeon)
    .DungeonQuadrant: skip $01
        ; Contains the layout and starting quadrant info from dungeon header.

    ; $040F[0x01] - (Junk)
    .Junk_040F: skip $01
        ; Zeroed by a 16-bit write to DungeonQuadrant in one location.
        ; Otherwise, it could technically be considered Free RAM.

    ; $0410[0x02] - (Overworld, High Junk)
    .OWTransitionDir: skip $02
        ; Screen transition direction bitfield. When the overworld is
        ; transitioning, only one of the "udlr" bits will be set. The high byte
        ; is unused but written to.
        ; .... udlr
        ; u - Up
        ; d - Down
        ; l - Left
        ; r - Right

    ; $0412[0x01] - (GFX, Main, NMI)
    .VRAMIncrementalUploadStep: skip $01
        ; Index used during screen transitions to gradually, over the
        ; course of several frames, transmit data to VRAM.
        ; See variables VRAMIncrementalUpload and IncrementalUploadBuffer

    ; $0413[0x01] - (Free)
    .Free_0413: skip $01
        ; Free RAM.

    ; $0414[0x02] - (Dungeon, High Junk)
    .DunBG2Properties: skip $02
        ; BG2 properties in Hyrule Magic. TODO: Make ZS. The high byte is unused but written to.
        ; Detailed description of MainScreenDes and SubScreenDes properties per type:
        ; Note that both parallax modes are the same from the register standpoint.
        ; 0 - "Off"           - Main:      BG2, BG3, Obj | Sub:     None | +/-: background
        ; 1 - "Parallaxing"   - Main:      BG2, BG3, Obj | Sub:      BG1 | +/-: background
        ; 2 - "Dark Room"     - Main:      BG2, BG3, Obj | Sub: BG1, BG1 | +/-: background
        ; 3 - "On top"        - Main: BG1, BG2, BG2, Obj | Sub:     None | +/-: background
        ; 4 - "Translucent"   - Main:      BG2, BG3, Obj | Sub:      BG1 | +/-: (1/2 +) back. BG1
        ; 5 - "Parallaxing 2" - Main:      BG2, BG3, Obj | Sub:      BG1 | +/-: background
        ; 6 - "Normal"        - Main:      BG2, BG3, Obj | Sub:      BG1 | +/-: background
        ; 7 - "Addition"      - Main:      BG2, BG3, Obj | Sub:      BG1 | +/-: (full +) back. BG1

    ; $0416[0x02] - (Overworld, High Junk)
    .OWTransitionDir2: skip $02
        ; Screen transition direction bitfield 2. When the overworld is
        ; transitioning screens, only one of the "udlr" bits will be set.
        ; TODO: The difference between this and OWTransitionDir appears
        ; to be that this one appears to be used while moving within a large
        ; area as well to update the tile map? Unsure. The high byte is
        ; unused but written to.
        ; .... udlr
        ; u - Up
        ; d - Down
        ; l - Left
        ; r - Right

    ; $0418[0x02] - (Dungeon, Overworld, High Junk)
    .TransitionDir: skip $02
        ; The direction of the current dungeon or overworld transition.
        ; For some reason, parity is flipped between overworld and underworld.
        ; The high byte is zeroed but not read.
        ;          Overworld   Underworld
        ;   0x00 - North       South
        ;   0x01 - South       North
        ;   0x02 - West        East
        ;   0x03 - East        West

    ; $041A[0x02] - (Dungeon)
    .MovingWallFlag: 
        ; When nonzero, idicates that a wall needs to move or is currently
        ; moving. The high byte is written to but unused.

    ; $041A[0x02] - (Dungeon, High Junk)
    .MovingFloor: skip $02
        ; The direction and state of a moving floor. The high byte is unused
        ; but written to.
        ; vvvvvvvv vvvvvvid
        ; v - If any of these bits are set, the floor movement will be vertical.
        ; i - Inverts the direction of the floor movement, specified by
        ;     FloorVelocityY and FloorVelocityX.
        ; d - Disable all movement.
        
    ; $041C[0x02] - (Dungeon)
    .SubPixelMovement: skip $02
        ; Sub-pixel movement for moving walls, moving floors, and moving
        ; water in dungeons.

    ; $041E[0x02] - (Dungeon)
    .MovingWallIndex: skip $02
        ; Used to saved an index value for moving walls.

    ; $0420[0x02] - (Junk)
    .Junk_0420: skip $02
        ; Zeroed on dungeon room load but never read.

    ; $0422[0x02] - (Dungeon)
    .FloorOffsetX: skip $02
        ; X offset of the moving floor, see FloorVelocityX. Also used to
        ; position the crystal maidens during the 3D sequence and to move
        ; Kholdstare's shell.

    ; $0424[0x02] - (Dungeon)
    .FloorOffsetY: skip $02
        ; Y offset of the moving floor, see FloorVelocityY. Also used to
        ; position the crystal maidens during the 3D sequence and to move
        ; Kholdstare's shell.

    ; $0426[0x02] - (Free)
    .Free_0426: skip $02
        ; Free RAM.

    ; $0428[0x02] - (Dungeon, High Junk)
    .FloorOffsetFlag: skip $02
        ; Equal to $AD most of the time but is manually changed by moving
        ; walls, Kholdstare, Trinexx, and the crystal maidens. When nonzero,
        ; this tells the game that the FloorOffsetX and FloorOffsetY should be
        ; applied. The high byte is written to but usused.

    ; $042A[0x02] - (Dungeon)
    .MovingWallTilemapAddr: skip $02
        ; Tilemap address of moving walls. Adjusted and written to
        ; ArbitraryTileMapAddress eventually.

    ; $042C[0x02] - (Dungeon, Objects)
    .ManipulableIndex: skip $02
        ; The manipulable objects index. This is for objects such as: moveable
        ; blocks, pots, other liftable objects, breakable floors, and moles.
        ; Collectively the limit for these types of objects is 16 per room.
        
        ; Another note from MoN that is interesting but should maybe be moved
        ; somewhere else: TODO:
        ; Notes about cracked floors: The breakable floor that is first in
        ; the object list is the the one that will open up. (Do ctrl-B on a
        ; cracked floor among others in hyrule magic if you don't believe me).
        ; Okay... so why does only one cracked floor open up? It doesn't make
        ; any sense right? The tile type is 62 for all cracked floors post load.

    ; $042E[0x02] - (Dungeon, Torch)
    .TorchLoadIndex: skip $01
        ; Used to index torches when building rooms (since blocks are
        ; loaded first this value gets updated after the fact.)

    ; $0430[0x02] - (Dungeon, Tag, High Junk)
    .PlayerOnToggleSwitch: skip $02
        ; A flag that is nonzero when the player is standing on a toggle
        ; floor switch. This is used to prevent the button from toggling
        ; repeatedly while the player is still standing on the button.
        ; The high byte is written to but usused.

    ; $0432[0x02] - (Dungeon, Object)
    .StarTileCount: skip $02
        ; The amount of start tiles in a room. Used to index star tile
        ; arrays when building rooms.

    ; $0434[0x02] - (Free)
    .Free_0436: skip $02
        ; Free RAM.

    ; $0436[0x02] - (Dungeon, Door)
    .EyeDoorFlag: skip $02
        ; Works as a flag for the eye door in turtle rock blocking your exit
        ; from the compass room. When non 0xFFFF, this indicates that there
        ; is an eye door present. The high byte is the index of the door in
        ; the room and the low byte is the direction the door is facing.

    ; TODO: There are some duplicate stair count names here, verify what
    ; they actually are with ZS.
    ; $0438[0x02] - (Dungeon, Stairs)
    .Stair2DCount: skip $02
        ; The number of in-floor inter-room up-north staircases (1.2.0x2D).

    ; $043A[0x02] - (Dungeon, Stairs)
    .Stair2E2FCount: skip $02
        ; The number of in-floor inter-room down-south staircases
        ; (1.2.0x2E, 1.2.0x2F).

    ; $043C[0x02] - (Dungeon, Stairs)
    .Stair30Count: skip $02
        ; The number of in-room up-north staircases (1.2.0x30).

    ; $043E[0x02] - (Dungeon, Stairs)
    .Stair31Count: skip $02
        ; The number of in-room up-north staircases (1.2.0x31).

    ; $0440[0x02] - (Dungeon, Stairs)
    .Stair32Count: skip $02
        ; The number of inter-pseudo-bg up-north staircases (1.2.0x32).

    ; $0442[0x02] - (Dungeon, Stairs)
    .Stair33Count: skip $02
        ; The number of in-room up-north staircases (1_2.0x33) (for use in water
        ; rooms).

    ; $0444[0x02] - (Dungeon, Stairs)
    .Stair35Count: skip $02
        ; The number of activated water ladders (1.2.0x35).

    ; $0446[0x02] - (Dungeon, Stairs)
    .Stair36Count: skip $02
        ; The number of water ladders (1.2.0x36).

    ; $0448[0x02] - (Dungeon, Stairs)
    .WaterStairCount: skip $02
        ; TODO: Investigate this further, here is my best guess for now:
        ; A combination of several of the stair counts above, used in the
        ; Swamp Palace when changing stairs from normal stairs to water ledge
        ; stairs.

        ; Here is the orignila MoN comment:
        ; This is tracking variable for dungeon objects with the catch that
        ; it is only used in rooms that have water objects (not 100% sure of
        ; this.) But it seems to be the activator that converts normal inter-bg
        ; type staircases to ones that let you jump into water, like in the
        ; Swamp Palace.

    ; $044A[0x02] - (Dungeon, High Junk)
    .LayerInteraction: skip $02
        ; Identifies the layer interaction behavior of a room. Such as 2 layers
        ; are considered "merged" or separate. TODO: High byte apears unused.
        ; 0x00 - TODO: These are the values I can see in the ROM but I need
        ; 0x01 - to see what they actually mean while testing.
        ; 0x02 - 

    ; $044C[0x02] - (Free)
    .Free_044C: skip $02
        ; Free RAM.

    ; $044E[0x02] - (Dungeon, Door)
    .ToggleDoorCount: skip $02
        ; The number of toggle doors times 2 that are in the current room.
        ; Also in array $06C0. This number shouldn't exceed 8. This is used to
        ; toggle all doors when a toggle switch is pressed.
        ; TODO: Verify what this door actually is with ZS.

    ; $0450[0x02] - (Dungeon, Door)
    .ToggleDungeonDoorCount: skip $02
        ; The number of "toggle dungeon" door properties times 2 that are in the
        ; current room. Also in array $06D0. This number shouldn't exceed 8.
        ; TODO: Verify what this door actually is with ZS.

    ; $0452[0x02] - (Dungeon, Door)
    .BlastWallLayoutChange: skip $02
        ; Flags that DunRoomLayout needs to change after activating a blast
        ; wall. Comments in bank 0x01 seem to imply that the low byte is for
        ; vertical blast walls and the high byte is for horizontal ones even
        ; though there are no horizontal walls in the game. However I'm not
        ; convinced as this byte is actually set within the ROM as well.
        ; TODO: Investigate further.

    ; $0454[0x02] - (Dungeon, Door)
    .BlastWallStep: skip $02
        ; Both a flag to indicate an exploding wall is active or should start
        ; exploding and a step counter to control which section of the wall
        ; needs to be exploded next.
        ; 0x00 - No exploding wall is active.
        ; 0x01 - Wall needs to start exploding.
        ; 0x03-0x13 - Increased by 2 every step, indicates a new section of the
        ;             wall needs to be removed.
        ; 0x15 - Wall is done exploding.

    ; $0456[0x02] - (Dungeon, Door, High Junk)
    .BlastWallIndex: skip $02
        ; The index of an exploding door in a room. Only set after it has
        ; started exploding. TODO: I'm pretty sure the high byte is junk
        ; as there can only be 0x10 doors in one room.

    ; $0458[0x02] - (Dungeon, High Junk)
    .HaveLampInDarkRoom: skip $02
        ; A flag when non-zero indicates you are both in a dark room and have
        ; the lantern. Used to tell the game when to orient the lamp outline
        ; on BG2 (TODO: BG2? BG1?) The high byte is always 0x00 but is read
        ; from in 16bit operations.
        ; 0 - You're in a dark room
        ; 1 - You're in a dark room and have the lantern

    ; $045A[0x02] - (Dungeon)
    .LitTorchCount: skip $02
        ; The number of torches that are lit in a room. Torch objects during
        ; load can be set to be permanently lit so this can affect how the
        ; room's lighting behaves. This is used to determine the light level
        ; in dark rooms. See RoomEffectFixedColors for the light levels. The
        ; high byte is set to 0 and always expected to be 0.
        ; 0x00 - 0 torches lit / fully dark.
        ; 0x01 - 1 torch lit.
        ; 0x02 - 2 torches lit
        ; 0x03 - 3 torches lit / fully bright.
        ; Every other value is fully bright.

    ; $045C[0x02] - (Dungeon)
    .DunQuadBuild: skip $01
        ; Used in increments of 0x04 to build quadrants. The high byte is
        ; set to 0 and always expected to be 0.

    ; $045E[0x02] - (Junk, Unused)
    .Junk_045E: skip $02
        ; This indexes a room object with an unreachable routine making
        ; it unused. It is set to 0 in a bunch of places.

    ; $0460[0x02] - (Dungeon, Door)
    .DoorIndex: skip $02
        ; Indexes doors while building rooms. TODO: Possibly not just while
        ; building.

    ; $0462[0x02] - (Dungeon, Stairs, High Junk)
    .DunStairType: skip $02
        ; Stores which staircase it is (0x30 to 0x37). This variable is
        ; usually only tested for the 3rd bit for whether the stairs are
        ; going up or down. The high byte is written to 0 but is never
        ; meaningfully read.
        ; .... .u..
        ; u - Stairs are going up.

    ; $0464[0x01] - (Dungeon, Stairs)
    .StairStepCounter: skip $01
        ; A step counter for climbing up or down stairs. This is used to control
        ; how long to ignore player input and what the light level of the room
        ; should be when going between rooms. Different starting values are
        ; used when using different stair types. TODO: Find these values.
        ; TODO: Confirm: The high byte appears to be unused.

    ; $0465[0x01] - (Free)
    .Free_0465: skip $01
        ; Free RAM.

    ; $0466[0x02] - (Dungeon, Door, Push Block, High Junk)
    .BlockCoveringSwitch: skip $02
        ; Used to indicate when a push block is on top of a switch. Flips the
        ; 0th bit of TrapDoorsDown as its value while on a switch.
        ; TODO: Confirm: But this is only set when on a switch? so will this
        ; value always be set?

    ; $0468[0x02] - (Dungeon, Door, High Junk)
    .TrapDoorsDown: skip $02
        ; A flag that when non zero means that the trap doors are down.

    ; $046A[0x02] - (Dungeon)
    .Floor1Draw: skip $02
        ; This is Floor 1 in Hyrule Magic. TODO: Change for ZS. The
        ; high byte is always 0 and is expected to be 0.

    ; $046C[0x01] - (Dungeon)
    .DubBG1Collision: skip $01
        ; "Collision" in Hyrule Magic. TODO: ZS-ify.
        ; TODO: Add all the valid types of collision here.

    ; $046D[0x03] - (Free)
    .Free_046D: skip $03
        ; Free RAM.

    ; $0470[0x02] - (Dungeon)
    .FloodStepCounter: skip $01
        ; Used for indexing the dam flood. Counts up from 0x0F to 0x40.

    ; $0472[0x02] - (Dungeon)
    .WaterGateTileMapAdd: skip $02
        ; This is the tilemap address of the watergate barrier, and it is
        ; only written to if the watergate is unopened. This is used to
        ; know where to place the gate opening animation tiles.

    ; $0474[0x02] - (Dungeon, Push Block, High Junk)
    .PushBlockDirection: skip $02
        ; The direction a push block has been pushed. The high byte is never
        ; written to and is expected to always be 0.

    ; $0476[0x01] - (Dungeon, Player)
    .SudoPlayerDunLayer: skip $01
        ; TODO: A different version of the player BG level. This is sometimes
        ; the same as PlayerDunLayer but not always. Appears in a lot of
        ; ancilla, stairs, and edge transition code. The exact use of this
        ; however needs to be investigated.
        ; After looking at StairsTargetLayer, this might actually be used as
        ; the target layer for where the player should end up when leaving
        ; stairs.

        ; MoN comment:
        ; Pseudo bg level. Indicates which "level" you are on, either BG1 or
        ; BG2. BG1 is considered 1 in many cases. However, there is no need for
        ; BG1 necessarily. When Link can interact with BG1, this value should
        ; match PlayerDunLayer, I think. This mostly applies to staircases in
        ; rooms that only use one BG to interact with.

    ; $0477[0x01] - (Free)
    .Free_0477: skip $01
        ; Free RAM.

    ; $0478[0x02] - (Dungeon, Object)
    .ManipulableCount: skip $02
        ; The number of manipulable objects in a room, x2. ManipulableIndex
        ; is copied here during dungeon room load and then not changed again.

    ; $047A[0x01] - (Overworld, Dungeon, Player)
    .LayerChangeNeeded: skip $01
        ; A flag that when non zero, indicates that a layer adjustment may
        ; be necessary for the player. This is induced by the player jumping
        ; off ledges. TODO: Check whether this is set even for ledges that
        ; do not need a layer change.

    ; $047B[0x01] - (Free)
    .Free_047B: skip $01
        ; Free RAM.

    ; $047C[0x02] - (Dungeon, Object)
    .WaterFaceTileAddr: skip $02
        ; Stores the tilemap address of an empty water face object so that
        ; it can be draw vomiting water later when a lever is flipped. Used
        ; in the Swamp Palace. TODO: Confirm this.

    ; TODO: There are some duplicate stair count names here, verify what
    ; they actually are with ZS.
    ; $047E[0x02] - (Dungeon, Stairs)
    .Stair38Count: skip $02
        ; The number of wall up-north spiral staircases (1.2.0x38).

    ; $0480[0x02] - (Dungeon, Stairs)
    .Stair39Count: skip $02
        ; The number of wall down-north spiral staircases (1.2.0x39).

    ; $0482[0x02] - (Dungeon, Stairs)
    .Stair3ACount: skip $02
        ; The number of wall up-north spiral staircases (1.2.0x3A).

    ; $0484[0x02] - (Dungeon, Stairs)
    .Stair3BCount: skip $02
        ; The number of wall down-north spiral staircases (1.2.0x3B).

    ; $0486[0x02] - (Overworld, Junk)
    .OWBombWallX: skip $02
        ; The X tilemap coordinate of bomb walls on the overworld. This is
        ; set by the bomb ancillae when cheching for a bomb wall which is
        ; then used to place the "opened" tiles. This is only used across
        ; one frame and could be easily switched to use work RAM.

    ; $0488[0x02] - (Overworld, Junk)
    .OWBombWallY: skip $02
        ; The Y tilemap coordinate of bomb walls on the overworld. This is
        ; set by the bomb ancillae when cheching for a bomb wall which is
        ; then used to place the "opened" tiles. This is only used across
        ; one frame and could be easily switched to use work RAM.

    ; $048A[0x01] - (Dungeon, Stairs)
    .TargetStairRoom: skip $01
        ; Gets the target room value from one of the staircase settings
        ; stored in $063D-$0640 based on the bottom 2 bits of DunStairType.

    ; $048B[0x01] - (Free)
    .Free_048B: skip $01
        ; Free RAM.

    ; $048C[0x02] - (Dungeon, Stairs)
    .StairTilemapAddr: skip $02 
        ; A tilemap position taken from $06B0 and shifted down by 0x08.
        ; TODO: The comment on $06B0 in kan's dissasm suggests that this
        ; is only for interroom stairs but this needs to be confirmed.

    ; $048E[0x02] - (Dungeon, Mirror)
    .DunRoomIndexMirror: skip $02
        ; This is a mirror of DunRoomIndex. TODO: This may not always
        ; match it though, double check.

    ; $0490[0x02] - (Dungeon)
    .Floor2Draw: skip $02
        ; This is Floor 2 in Hyrule Magic. TODO: Change for ZS. The
        ; high byte is always 0 and is expected to be 0.

    ; $0492[0x01] - (Dungeon, Stairs)
    .StairsTargetLayer: skip $01
        ; This is the layer target where the player should land after leaving
        ; certain stairs. TODO: SudoPlayerDunLayer Also affects this.
        ; 0x00 - The player will land on the higher level. 
        ; 0x02 - The player will land on the lower level.
        ; All other values are invalid.

    ; $0493[0x01] - (Free)
    .Free_0493: skip $01
        ; Free RAM.

    ; $0494[0x01] - (Overworld, Overlay)
    .RainAnimationTimer: skip $01
        ; A timer used to animate the overworld rain overlay. Counts up
        ; from 0x00 to 0x03.

    ; $0495[0x01] - (Free)
    .Free_0495: skip $01
        ; Free RAM.

    ; $0496[0x02] - (Dungeon, Object)
    .ChestCount: skip $02
        ; Used to track the number of chests in the current room x2. Because
        ; it indexes into an array of 16-bit values ($06E0), it is always
        ; twice the actual number of chests present.

    ; $0498[0x02] - (Dungeon, Object)
    .BigKeyLockCount: skip $02
        ; Used to track the number of big key lock blocks in the current room
        ; x2. It is equal to twice the number of chests plus twice the number
        ; of big key locks. This is due to the fact that it indexes into an
        ; array of 16-bit tilemap addresses ($06E0), and that this array of
        ; addresses is shared between chests and the big key locks.

    ; TODO: There are some duplicate stair count names here, verify what
    ; they actually are with ZS.
    ; $049A[0x02] - (Dungeon, Object)
    .Stair1BCount: skip $02
        ; The number of 1.3.0x1B inter room stairs objects.

    ; $049C[0x02] - (Dungeon, Object)
    .Stair1CCount: skip $02
        ; The number of 1.3.0x1C inter room stairs objects.

    ; $049E[0x02] - (Dungeon, Object)
    .Stair1DCount: skip $02
        ; The number of 1.3.0x1D inter room stairs objects.

    ; $04A0[0x02] - (Dungeon, HUD, High Junk)
    .FloorIndicatorTimer: skip $02
        ; A timer that when non zero, causes the floor indicator in dungeons
        ; to appear on the HUD. Is set to 0x01 and then counts up to 0xC0
        ; at which point is reset back to 0x00. The high byte is set to zero
        ; but never actually used.

    ; TODO: There are some duplicate stair count names here, verify what
    ; they actually are with ZS.
    ; $04A2[0x02] - (Dungeon, Object)
    .Stair26Count: skip $02
        ; number of in-wall inter-room up-north straight staircases
        ; (1.3.0x1E, 0x26).

    ; $04A4[0x02] - (Dungeon, Object)
    .Stair28Count: skip $02
        ; number of in-wall inter-room up-south straight staircases
        ; (1.3.0x20, 0x28).

    ; $04A6[0x02] - (Dungeon, Object)
    .Stair27Count: skip $02
        ; number of in-wall inter-room down-north straight staircases
        ; (1.3.0x1F, 0x27).

    ; $04A8[0x02] - (Dungeon, Object)
    .Stair29Count: skip $02
        ; number of in-wall inter-room down-south straight staircases
        ; (1.3.0x21, 0x29).

    ; $04AA[0x02] - (Dungeon, Game Over, High Junk)
    .LoadStartingPoint: skip $01
        ; Flag, that if nonzero, tells the game to load using a starting point
        ; entrance value rather than a normal entrance value. This is used when
        ; first loading up a save for example when you can spawn in link's
        ; house, the sanctuary, or the old man's cave. The high byte is never
        ; written to but is always expected to be 0.

    ; $04AC[0x02] - (Overworld, Tilemap)
    .OWModifiedTile16Count: skip $02
        ; When most tile16 are changed in a particular overworld screen
        ; this value is incremented by 2. Then $7EF800 and $7EFA00 are
        ; updated to contain the address of the modification and the tile16
        ; used to replace it. This only comes into play when a warp between
        ; the DW or the LW fails and you have to warp back. This prevents
        ; and infinite loop where you pick up a rock and try to warp where
        ; it was. If the warp failed, and the game sends you back to the
        ; LW you would spawn on top of the rock again and get stuck. See
        ; Overworld_RestoreFailedWarpTile16 in bank 0x02 for more details.

    ; TODO: There are some duplicate stair count names here, verify what
    ; they actually are with ZS.
    ; $04AE[0x02] - (Dungeon, Object)
    .Stair33Count: skip $02
        ; number of in-room up-south staircases (1.3.0x33) (for use in
        ; water rooms)

    ; $04B0[0x02] - (Dungeon, Object)
    .Stair35Count: skip $02
        ; Relates to object type 1.1.0x35. Which seem to be unused and buggy.
        ; If it were used, this would appear to be a tilemap address, with
        ; an extra bit at the top for unknown reasons. TODO: Find the reasons
        ; and what this object actually is in game.

    ; $04B2[0x02] - (Item, High Junk)
    .ShovelSpawnFlute: skip $02
        ; When non zero, makes using the shovel spawn the flute. This is only
        ; ever set to 0x0492 which is the tilemap position of where the flute
        ; is hidden. The high byte is written to but never read.

    ; $04B4[0x01] - (HUD)
    .HUDTimer: skip $01
        ; The super bomb and minigame HUD timer. When non zero, displays
        ; the timer on the HUD. Since 00 needs to be displayed on the timer
        ; as well, 0xFE and 0xFF are sometimes used as inactive instead.
        ; This depends on the use case but 0x00 is also written sometimes
        ; when there is an area reset or if a tagalong that is not the super
        ; bomb is present. See HUD_SuperBombIndicator for more details.
        ; 0x00 - Timer inactive: other tagalongs.
        ; 0x03 - Super bomb count down - 3 seconds.
        ; 0x1E - Digging guy minigame - 30 seconds.
        ; 0xFE - Timer inactive: super bomb.
        ; 0xFF - Timer inactive: super bomb, digging game.

    ; $04B5[0x01] - (HUD)
    .HUDTimerFrameCount: skip $01
        ; This is the amount of frames per one second of HUDTimer time. This
        ; is usually set to 0x3E which is 62 frames or to 0xBB during the first
        ; second of the super bomb timer. Meaning that the first "second" of
        ; the super bomb timer is actually pretty clsoe to 3 seconds of real
        ; time. TODO: Investigate: Does the SNES or alttp run at 62 FPS?
        ; 0xBB - Super bomb first second.
        ; 0x3E - Regular second.

    ; $04B6[0x02] - (Dungeon, Tilemap) 
    .ButtonTilemapPos: skip $02
        ; The tilemap position where a floor button/preassure plate tile
        ; was hit. 
        ; TODO: MoN comment but I see no evidence for: Also used with star tiles.

    ; $04B8[0x02] - (Door, Message, Tagalong, High Junk)
    .DoorMessageFlag: skip $01
        ; Flag that when non zero, indicates you are close to a big key door
        ; and the text message saying you don't have a key has already
        ; triggered. It resets when you move away from the door. Also used
        ; outdoors when a door tells you you can't enter with a tagalong
        ; following you. The high byte is written and read but it doesn't
        ; need to be.

    ; $04BA[0x02] - (Dungeon, Overlay, High Junk)
    .DunOverlayIndex: skip $02
        ; Index of the overlay (star tile holes, chest holes, etc.) to load
        ; in a dungeon room. See OverlayDataPointers for the possible overlays.
        ; Set by trapped chests and star tiles mostly. The high byte is set to
        ; zero and is always expected to be zero.

    ; $04BC[0x02] - (Dungeon, Overlay, High Junk)
    .StarTileState: skip $01
        ; This is the state of the star tile switch overlay. Toggles back and
        ; forth between 0x01 and 0x00. The high byte is set to zero but never
        ; read.

    ; $04BE[0x01] - (Sprite, Boss)
    .TrinexxFireHeadTimer: skip $01
        ; Countdown timer for the trinexx fire head palette transitioning.

    ; $04BF[0x01] - (Sprite, Boss)
    .TrinexxIceHeadTimer: skip $01
        ; Countdown timer for the trinexx ice head palette transitioning.

    ; $04C0[0x01] - (Sprite, Boss)
    .TrinexxFireHeadStep: skip $01
        ; The step counter for the trinexx fire head palette transitioning.

    ; $04C1[0x01] - (Sprite, Boss)
    .TrinexxIceHeadStep: skip $01
        ; The step counter for the trinexx ice head palette transitioning.

    ; $04C2[0x01] - (Dungeon, Item)
    .FallingItemTimer: skip $01
        ; Its only use is as a delay timer for falling crystals and pendants
        ; after a boss fight.
        
    ; $04C3[0x01] - (Free)
    .Free_04C3: skip $01
        ; Free RAM.

    ; $04C4[0x01] - (Minigame)
    .MinigameCredits: skip $01
        ; The number of credits left for opening minigame chests. 0xFF if
        ; entirely disabled.

    ; $04C5[0x01] - (Sprite, Boss)
    .GanonIntangibleState: skip $01
        ; State dealing with Ganon's fight. This reflects the number of
        ; torches are lit and is used to control ganon's transparency and
        ; whether or he can take damage.
        ; 0x02 - You can hit ganon, he is fuly opaque, both torches are lit.
        ; 0x01 - You cannot hit ganon, he's translucent, one torch is lit.
        ; 0x00 - You cannot hit ganon, he's invisible, no torches are lit.

    ; $04C6[0x01] - (Overworld, Entrance, Event)
    .OWSpecialAnimation: skip $01
        ; Trigger for special overworld animations.
        ; See Overworld_EntranceSequencefor more details.
        ; 0x00 - Nothing
        ; 0x01 - Dark Palace entrance opening
        ; 0x02 - Skull Woods entrance opening
        ; 0x03 - Misery Mire entrance opening
        ; 0x04 - Turtle Rock entrance opening
        ; 0x05 - Ganon's Tower entrance opening

    ; $04C7[0x01] - (Dungeon, Tag)
    .DunPreventTagAndStairs: skip $01
        ; When nonzero, prevents dungeon tags and stair checks from executing.
        ; This is immediately reset to zero after checking whether to run
        ; the tags and stair checks. Meaning this will only be set for one
        ; frame. This is set when entering dungeons to prevent the tag and
        ; stair code from running before the player has actually entered
        ; the room.

    ; $04C8[0x02] - (Dungeon, Event)
    .PegPuzzleCount: skip $02
        ; Only used in peg puzzles as an index of which or how many peg
        ; tiles have been hammered down.
        ; 
        ; In the case of the Light World Death Mountain peg puzzle,
        ; it's an index of how many successful steps have been complated,
        ; and is actually twice the number of pegs that have been
        ; hammered.
        ; 
        ; In the case of the Dark World peg puzzle near the ruined Smithy
        ; house, it's just the number of pegs hammered so far.

    ; $04CA[0x01] - (Player, HUD, SFX)
    .LifeBeepTimer: skip $01
        ; This timer controlls how long to wait between low life beeps.
        ; Counts down from 0x1F to 0x00. When it reaches zero, the beep happens.

    ; $04CB[0x25] - (Free, ZScream)
    .Free_04CB: skip $25
        ; Free RAM. $04CB-$04DE are reserved by ZS.
        ; $04CB[0x08] - TransGFXModule_PriorSheets - Used to keep track of what
        ;               GFX sheets have been loaded on the overworld.
        ; $04D5[0x02] - NewNMISource1 - Used by a custom NMI DMA function to
        ;               store the source of the transfer.
        ; $04D3[0x02] - NewNMITarget1 - Used by a custom NMI DMA function to
        ;               store the target of the transfer.
        ; $04D7[0x02] - NewNMICount1 - Used by a custom NMI DMA function to
        ;               store the byte count of the transfer.
        ; $04D9[0x02] - NewNMITarget2 - Used by a custom NMI DMA function to
        ;               store the source of the transfer.
        ; $04DB[0x02] - NewNMISource2 - Used by a custom NMI DMA function to
        ;               store the target of the transfer.
        ; $04DD[0x02] - NewNMICount2 - Used by a custom NMI DMA function to
        ;               store the byte count of the transfer.

    ; $04F0[0x10] - (Dungeon)
    .TorchTimer: skip $10
        ; Timers for torches. When lit, starts with a value of 0xC0 except
        ; in ganon's room where it starts at 0x80.

    ; ===========================================================================
    ; Page 0x05
    ; ===========================================================================

    ; $0500[0x40] - (Overworld, Tilemap)
    .OWTile16RingBuffer:
        ; 0x20-entry / 0x40-byte cyclic Tile16 staging buffer used by overworld
        ; tilemap-stripe construction in bank 0x02.
        ; Writers wrap the byte offset with AND.w #$003F.
        ; During horizontal camera movement, slots are ordered by the physical
        ; OWTile16VRingIndex, the buffer stages an incoming column.
        ; During vertical camera movement, slots are ordered by the physical
        ; OWTile16HRingIndex, the buffer stages an incoming row.
        ; The conversion routines always consume physical slots 0x00-0x0F and
        ; 0x10-0x1F separately:
        ;     Horizontal camera movement: Top and bottom tilemap halves.
        ;     Vertical camera movement:   Left and right tilemap halves.

    ; $0500[0x20] - (Dungeon, Objects)
    .DunManipObjProp: skip $20
        ; Properties for manipulable objects. 2 bytes allotted for each. Used
        ; in banks 0x01 and 0x07. TODO: Confirm big gray rock quadrants. Also
        ; investigate the use case a bit more.
        ; 0x0000 - Nothing / stationary push block
        ; 0x0001 - Triggered push block
        ; 0x0002 - Moving push block
        ; 0x0003 - Done moving push block
        ; 0x0004 - Falling push block
        ; 0x0005 - Push block on switch
        ; 0x1010 - Pot requiring lift 2
        ; 0x1111 - Normal pot
        ; 0x1212 - Ugly pot
        ; 0x2020 - Big gray rock top left?
        ; 0x2121 - Big gray rock top right?
        ; 0x2222 - Big gray rock bottom left?
        ; 0x2323 - Big gray rock bottom right?
        ; 0x3030 - Bombable floor
        ; 0x3131 - Bombable floor
        ; 0x3232 - Bombable floor
        ; 0x3333 - Bombable floor
        ; 0x4040 - Hammer peg

    ; $0520[0x20] - (Dungeon, Objects)
    .DunManipObjROMOffset: skip $20
        ; Stores an object's offset in ROM data for certain manipulable objects.
        ; Stores the positions of pots, bombable floors, single moles, push
        ; blocks, and torches. However the positions are only ever read for
        ; push blocks and torches. These values are always taken from
        ; DunObjPtrOff in some form and then used to parse $7EF940 for push
        ; blocks and $7EFB40 for torches. TODO: Determine if the game actually
        ; doesn't use the  offsets stored for post, bombable floors, and single
        ; moles. I'm pretty sure it doesn't.

    ; $0540[0x20] - (Dungeon, Objects)
    .DunManipObjTMPos: skip $20
        ; Manipuable object's tilemap positions.

    ; $0560[0x20] - (Dungeon, Objects)
    .DunManipObjTLTile: skip $20
        ; Replacement top left 8x8 tile value for manipuable objects.

    ; $0580[0x20] - (Dungeon, Objects)
    .DunManipObjBLTile: skip $20
        ; Replacement bottom left 8x8 tile value manipuable objects.

    ; $05A0[0x20] - (Dungeon, Objects)
    .DunManipObjTRTile: skip $20
        ; Replacement top right 8x8 tile value manipuable objects.

    ; $05C0[0x20] - (Dungeon, Objects)
    .DunManipObjBRTile: skip $20
        ; Replacement bottom right 8x8 tile value manipuable objects. 

    ; TODO: Investigate. Each of these arrays appear to only use every other slot
    ; maybe as an old way to have high bytes in the same array but they are
    ; currently unused.
    ; $05E0[0x04] - (Push Blocks, Junk)
    .PushBlockXHigh: skip $04
        ; The high x coordinate of push blocks. 

    ; $05E4[0x04] - (Push Blocks, Junk)
    .PushBlockXLow: skip $04
        ; The low x coordinate of push blocks. 

    ; $05E8[0x04] - (Push Blocks, Junk)
    .PushBlockTargetDir: skip $04
        ; The target coordinate in direction of push blocks masked with 0x0F.

    ; $05EC[0x04] - (Push Blocks, Junk)
    .PushBlockYHigh: skip $04
        ; The high y coordinate of push blocks. 

    ; $05F0[0x04] - (Push Blocks, Junk)
    .PushBlockYLow: skip $04
        ; The low y coordinate of push blocks. 

    ; $05F4[0x04] - (Push Blocks, Junk)
    .Junk_05F4: skip $04
        ; Possibly a pushblock vestigial subpixel value? Written to but never
        ; read. TODO:

    ; $05F8[0x04] - (Push Blocks, Junk)
    .PushBlockDir: skip $04
        ; The direction a push block is moving.

    ; $05FC[0x02] - (Push Blocks)
    .PushBlockIndex: skip $02
        ; A two byte array. Each one contains the index of a push block. The
        ; value stored is the index of the object plus one, because a value of
        ; 0 means that a slot is empty. When comparisons are done, the value
        ; is read out and decremented by one before comparison.

    ; $05FE[0x02] - (Free)
    .Free_05FE: skip $02
        ; Free RAM.

    ; ===========================================================================
    ; Page 0x06
    ; ===========================================================================

    ; $0600[0x02] - (Overworld, Camera)
    .OWCamScrollBoundN:
        ; The northern camera scroll boundary for overworld areas.

    ; $0600[0x02] - (Dungeon, Camera)
    .DunCamScrollBoundNSmall: skip $02
        ; The northern camera scroll boundary for small dungeon rooms.

    ; $0602[0x02] - (Overworld, Camera)
    .OWCamScrollVSize:
        ; The vertical boundary size of overworld areas. Instead of just
        ; storing the "south" boundary like in dungeons, this is an offset 
        ; from the north boundary.  

    ; $0602[0x02] - (Dungeon, Camera)
    .DunCamScrollBoundNBig: skip $02
        ; The northern camera scroll boundary for big dungeon rooms.

    ; $0604[0x02] - (Overworld, Camera)
    .OWCamScrollBoundW:
        ; The western camera scroll boundary for overworld areas.

    ; $0604[0x02] - (Dungeon, Camera)
    .DunCamScrollBoundSSmall: skip $02
        ; The southern camera scroll boundary for small dungeon rooms.

    ; $0606[0x02] - (Overworld, Camera)
    .OWCamScrollHSize:
        ; The horizontal boundary size of overworld areas. Instead of just
        ; storing the "east" boundary like in dungeons, this is an offset
        ; from the north boundary.  

    ; $0606[0x02] - (Dungeon, Camera)
    .DunCamScrollBoundSBig: skip $02
        ; The southern camera scroll boundary for big dungeon rooms.

    ; $0608[0x02] - (Dungeon, Camera)
    .DunCamScrollBoundWSmall: skip $02
        ; The western camera scroll boundary for small dungeon rooms.

    ; $060A[0x02] - (Dungeon, Camera)
    .DunCamScrollBoundWBig: skip $02
        ; The western camera scroll boundary for big dungeon rooms.
        ; TODO: The low byte is never read?

    ; $060C[0x02] - (Dungeon, Camera)
    .DunCamScrollBoundESmall: skip $02
        ; The eastern camera scroll boundary for small dungeon rooms.
        ; TODO: The low byte is never read?

    ; $060E[0x02] - (Dungeon, Camera)
    .DunCamScrollBoundEBig: skip $02
        ; The eastern camera scroll boundary for big dungeon rooms.
        ; TODO: The low byte is never read?

    ; $0610[0x02] - (Dungeon, Overworld, Camera)
    .CamTargetNorth: skip $02
        ; The position that the camera will move to when transitioning north
        ; both on the overworld and in dungeons.

    ; $0612[0x02] - (Dungeon, Overworld, Camera)
    .CamTargetSouth: skip $02
        ; The position that the camera will move to when transitioning south
        ; both on the overworld and in dungeons.

    ; $0614[0x02] - (Dungeon, Overworld, Camera)
    .CamTargetWest: skip $02
        ; The position that the camera will move to when transitioning west
        ; both on the overworld and in dungeons.

    ; $0616[0x02] - (Dungeon, Overworld, Camera)
    .CamTargetEast: skip $02
        ; The position that the camera will move to when transitioning east
        ; both on the overworld and in dungeons.

    ; $0618[0x02] - (Dungeon, Overworld, Camera)
    .CamScrollTriggerN: skip $02
        ; The north boundary trigger for camera scrolling. This value is
        ; compared with the player's coordinates to determine whether to
        ; trigger a northern scroll transition both on the overworld and
        ; in dungeons.

    ; $061A[0x02] - (Dungeon, Overworld, Camera)
    .CamScrollTriggerS: skip $02
        ; The south boundary trigger for camera scrolling. This value is
        ; compared with the player's coordinates to determine whether to
        ; trigger a southern scroll transition both on the overworld and
        ; in dungeons.

    ; $061C[0x02] - (Dungeon, Overworld, Camera)
    .CamScrollTriggerW: skip $02
        ; The west boundary trigger for camera scrolling. This value is
        ; compared with the player's coordinates to determine whether to
        ; trigger a western scroll transition both on the overworld and
        ; in dungeons.

    ; $061E[0x02] - (Dungeon, Overworld, Camera)
    .CamScrollTriggerE: skip $02
        ; The east boundary trigger for camera scrolling. This value is
        ; compared with the player's coordinates to determine whether to
        ; trigger an eastern scroll transition both on the overworld and
        ; in dungeons.

    ; TODO: A note from Kan in relation to the 4 variables above that I don't
    ; understand:
    ; "The higher boundary should always be +2 from the lower in underworld
    ; and -2 in overworld."

    ; $0620[0x02] - (Dungeon, Overworld, Camera)
    .OverlaySubPixelX: skip $02
        ; The subscreen overlay sub-pixel X position. Used to scroll overlays
        ; such as the fog on the overworld. TODO: Is used in dungeons too?

    ; $0622[0x02] - (Dungeon, Overworld, Camera)
    .OverlaySubPixelY: skip $02
        ; The subscreen overlay sub-pixel Y position. Used to scroll overlays
        ; such as the fog on the overworld. TODO: Is used in dungeons too?

    ; $0624[0x02] - (Overworld, Camera, Tilemap)
    .OWMap16ScrollPhaseY: skip $02
        ; Signed vertical Tile16 streaming phase counter.
        ; Incremented once per northward camera-scroll pixel. When it reaches
        ; 0x10, it is reduced by 0x10 and requests a northward overworld tilemap
        ; stripe update through bit 0x0008 of $0416.
        ; $0626 is maintained as this value's additive inverse and is used as the
        ; active counter during southward scrolling. Initialized from overworld
        ; exit, bird-travel, and whirlpool scroll-modifier data.
    ; $0626[0x02] - (Overworld, Camera, Tilemap)
    .OWMap16ScrollPhaseYInverse: skip $02
        ; Additive inverse of OWMap16ScrollPhaseY.
        ; Incremented while the camera scrolls south; reaching 0x10 requests a
        ; southward tilemap stripe update through bit 0x0004 of $0416.

    ; $0628[0x02] - (Overworld, Camera, Tilemap)
    .OWMap16ScrollPhaseX: skip $02
        ; Signed horizontal Tile16 streaming phase counter.
        ; Incremented once per westward camera-scroll pixel. When it reaches
        ; 0x10, it is reduced by 0x10 and requests a westward overworld tilemap
        ; stripe update through bit 0x0002 of $0416.
        ; $062A is maintained as this value's additive inverse and is used as the
        ; active counter during eastward scrolling. Initialized from overworld
        ; exit, bird-travel, and whirlpool scroll-modifier data.

    ; $062A[0x02] - (Overworld, Camera, Tilemap)
    .OWMap16ScrollPhaseXInverse: skip $02
        ; Additive inverse of OWMap16ScrollPhaseX.
        ; Incremented while the camera scrolls east; reaching 0x10 requests an
        ; eastward tilemap stripe update through bit 0x0001 of $0416.

    ; $062C[0x02] - (Dungeon, Objects)
    .DunBG2HHighPos: skip $02
        ; In loading dungeons, sometimes contains the upper even byte of BG2HPos.
        ; This is used for some sort of effect relating to water object, bomb
        ; doors, explosion doors, and the water gate. TODO: Figure out exact
        ; uses.

    ; $062E[0x02] - (Dungeon, Objects)
    .DunBG2VHighPos: skip $02
        ; In loading dungeons, contains the upper even byte of BG2VPos. 
        ; This is used for some sort of effect relating to water object, bomb
        ; doors, explosion doors, and the water gate. TODO: Figure out exact
        ; uses. Note: The upper even byte refers to the operation (argument &
        ; 0xFE00).

    ; $0630[0x02] - (IRQ)
    .BG3HScrollIRQ: skip $02
        ; Writes to SNES.BG3HScrollOffset or the BG3 Hscroll Register during 
        ; V-IRQ. Used exclusivly during the save file naming/erasing routines.
        ; Kan's dissasembly claims this is used during the credits routine but
        ; I don't see any evidence of this.

    ; $0632[0x03] - (Free)
    .Free_0632: skip $03
        ; Free RAM.

    ; $0635[0x01] - (Overworld Map, Junk)
    .Junk_0635: skip $01
        ; Written to twice in bank 0x0A, but seems to never be read or used
        ; for anything. Perhaps this was part of an unimplemented additional
        ; feature of the overworld map.

    ; $0636[0x01] - (Overworld Map)
    .OWMapZoomToggle: skip $01
        ; Bit layout:
        ; t... ...s
        ; s - Selects between HDMA table low byte A bus addresses for the
        ;     HDMA table responsible for mode 7 manipulation.
        ; t - Set in order to indicate that the zoom mode needs to be
        ;     toggled. It will be unset once the toggling is completed.

    ; $0637[0x01] - (Overworld Map)
    .OWMapZoomModifier:
        ; While it appears to be set in a manner that is consistent with the
        ; Attract Mode usage of this same variable, it is not actually used at
        ; all in this submodule of the messaging module.

    ; $0637[0x01] - (Attract)
    .AttractZoomTimer: skip $01
        ; Timer for the Mode 7 zoom in sequence. Affects the zoom level
        ; indirectly by serving as the value that a table of values gets
        ; multiplied by to produce an HDMA table.

    ; $0638[0x02] - (Overworld Map, Attract)
    .Mode7CenterPosX: skip $02
        ; Mode 7 Center X Position register. Writes to SNES.Mode7CenterPosX
        ; during NMI.

    ; $063A[0x02] - (Overworld Map, Attract)
    .Mode7CenterPosY: skip $02
        ; Mode 7 Center Y Position register. Writes to SNES.Mode7CenterPosY
        ; during NMI.

    ; $063C[0x01] - (Dungeon)
    .DunHoleTargetLayer: skip $01
        ; Hole / Teleporter target layer.

    ; $063D[0x01] - (Dungeon)
    .DunStair1TargetLayer: skip $01
        ; Staircase 1 target layer.

    ; $063E[0x01] - (Dungeon)
    .DunStair2TargetLayer: skip $01
        ; Staircase 2 target layer.

    ; $063F[0x01] - (Dungeon)
    .DunStair3TargetLayer: skip $01
        ; Staircase 3 / door target layer.

    ; $0640[0x01] - (Dungeon)
    .DunStair4TargetLayer: skip $01
        ; Staircase 4 / door target layer.

    ; $0641[0x01] - (Dungeon, Push Block, Tag)
    .PushBlockPushed: skip $01
        ; A flag that when nonzero indicates a block has been pushed. Used to 
        ; check if we need to open some doors or make a chest appear based on
        ; the  room tags.

    ; $0642[0x01] - (Dungeon, Tag)
    .SpriteActivateTag: skip $01
        ; A flag that when nonzero indicates that one of several sprites has been
        ; triggered and a tag needs to activate. Used by push and pull switches,
        ; arrow targets, and moveable statues.

    ; $0643[0x03] -  (Free)
    .Free_0643: skip $03
        ; Free RAM.

    ; $0646[0x01] - (Dungeon, Tag, Item)
    .SomariaPressingSwitch: skip $01
        ; A flag that when nonzero indicates that a cane of Somaria block is
        ; on top of a switch that needs to be weighed down.

    ; $0647[0x01] - (Player) 
    .ElectrocutionMosaic: skip $01
        ; Used as a flag exclusively with electrocution mosaic logic.
        ; 0x00    - Mosaic increases each frame.
        ; Nonzero - Mosaic decreases each frame.

    ; $0648[0x28] - (Free)
    .Free_0648: skip $28
        ; Free RAM.

    ; $0670[0x02] - (HDMA)
    .HDMALeftBase:
        ; Used as the left base for the spotlight HDMA effect used when
        ; entering/exiting a dungeon and praying at the Desert Palace. This
        ; is also used during the dungeon water flowing HDMA effect.
        
    ; $0672[0x02] - (Free)
    .Free_0672: skip $02
        ; Free RAM.

    ; $0674[0x02] - (HDMA)
    .HDMATopBase: skip $02
        ; Used as the top base for the spotlight HDMA effect used when
        ; entering/exiting a dungeon and praying at the Desert Palace. This
        ; is also used during the dungeon water flowing HDMA effect.
        ; TODO: Confirm use.
    
    ; $0676[0x02] - (HDMA)
    .HDMABottomBase: skip $02
        ; Used as the bottom base for the spotlight HDMA effect used when
        ; entering/exiting a dungeon and praying at the Desert Palace. This
        ; is also used as the starting positions of the water gate.
        ; TODO: Confirm use.
    
    ; $0678[0x02] - (HDMA)
    .HDMATimerV: skip $02
        ; Starts at the Y position of the water gate and is then decremented down
        ; until it hits 0x0000 after the gate opens. It is then stored into
        ; HDMABottomBase to control where the HDMA stops on the bottom.
    
    ; $067A[0x02] - (HDMA)
    .IrisDividend: skip $02
        ; A dividend of some sort. Used to determine how wide/tall the spotlight
        ; is while opening/closing. TODO: Confirm.
    
    ; $067C[0x02] - (HDMA)
    .IrisDivisor: skip $02
        ; A divisor of some sort. Used to determine how wide/tall the spotlight
        ; is while opening/closing. TODO: Confirm.
    
    ; $067E[0x02] - (HDMA)
    .IrisType: skip $02
        ; A flag that indicates whether the spotlight HDMA is opening or closing.
        ; 0x00    - The spotlight is closing.
        ; nonzero - The spotlight is opening.

    ; $0680[0x02] - (Dungeon, HDMA)
    .WaterGateLeftHDMA: skip $02
        ; The water gate HDMA left boundary. TODO: Confirm use.

    ; $0682[0x02] - (Dungeon, HDMA)
    .WaterGateTopHDMA: skip $02
        ; The water gate HDMA top boundary. TODO: Confirm use.

    ; $0684[0x02] - (Dungeon, HDMA)
    .WaterGateVSizeHDMA: skip $02
        ; The vertical size for the water gate HDMA. TODO: Confirm use.

    ; $0686[0x02] - (Dungeon, HDMA)
    .WaterGateHSizeHDMA: skip $02
        ; The horizontal size for the water gate HDMA. TODO: Confirm use.

    ; $0688[0x02] - (Dungeon, HDMA)
    .WaterGateMaxHSizeHDMA: skip $02
        ; The max horizontal size for the water gate HDMA. TODO: Confirm use.

    ; $068A[0x02] - (Dungeon, HDMA)
    .WaterGateMaxVSizeHDMA: skip $02
        ; The max vertical size for the water gate HDMA. TODO: Confirm use.

    ; $068C[0x02] - (Dungeon, Door)
    .DoorsOpen: skip $02
        ; Stores which doors are open during transitions. Probably used to draw
        ; doors in the correct state while transitioning. Interacts with
        ; DungeonMask a lot and I'm not sure why. TODO: Confirm this is the 
        ; correct use. MoN comment:
        ; Top 4 bits hold information about which doors have been opened.
        ; Update: Or are currently open? Man, what a miserable system!

    ; $068E[0x02] - (Dungeon, Door)
    .DunDoorTileMapPos: skip $02
        ; The tilemap position of the current door.

    ; $0690[0x02] - (Overworld, Door)
    .OWDoorTimer:
        ; Generally is used as an animation step indicator, only for doors that
        ; animate when they open, such as the Santuary and Hyrule Castle doors
        ; This variable is incremented up to a value of 3, at which point a logic
        ; check kicks in and stops animating the opening of a door.

    ; $0690[0x02] - (Dungeon, Door)
    .DunDoorTimer: skip $02
        ; Similarly to the overworld version of this variable, it's used in the
        ; animation of doors opening. However, it's also used for doors closing,
        ; and in particular the types of doors we're talking about are the trap
        ; doors that look like nasty skull faces. Values range from 0 (closed) to
        ; 7 (open).

    ; $0692[0x02] - (Overworld, Tile32)
    .OWNewTile32:
        ; Contains the index of a new tile32 to place on the map. This is used
        ; by things like graves when they are moved, and the DW smithy house
        ; peg puzzle.

    ; $0692[0x02] - (Dungeon, Door)
    .DunDoorAni: skip $02
        ; The animation state of a door opening or closing.
        ; 0x00 - Fully open
        ; 0x02 - Half open
        ; 0x04 - Fully shut

    ; $0694[0x02] - (Dungeon, Door)
    .DoorTypeCache: skip $02
        ; A temporary cache of the current door type.

    ; $0696[0x02] - (Overworld, Door, Tilemap)
    .OWDoorTileMapPos: skip $02
        ; When using an entrance or exit on the overworld, this is the tilemap
        ; location of where the opening animation tiles need to be placed i.e. a
        ; wooden door opening or the sanctuary and hyrule castle doors opening.
        ; This has a secondary use of dertimining certain aspects of the
        ; entrance = for example 0xFFFF indicates the north facing entrance in
        ; kakariko village. Values < 0x8000 indicate tilemap coordinates for a
        ; wooden doorway and values >= 0x8000 indicate a bombable wall hole.
        ; 0x0000           - No doorway
        ; 0x0001 to 0x7FFF - Wooden doorway
        ; 0x8000 to 0xFFFE - Bombable doorway
        ; 0xFFFF           - North facing doorway

    ; $0698[0x02] - (Overworld, Tilemap)
    .OWPlaceTile32TileMapPos: skip $02
        ; Tilemap location of new tile32 that are being placed such as from
        ; graves, dash rock piles, weathervane and sometimes entrances.
        ; TODO: Investigate when it is used by entrances. It appears to have one
        ; special case and then when exiting/entering but that is different from
        ; OWDoorTileMapPos.

    ; $069A[0x01] - (Overworld)
    .PlayerExitTimer: skip $01
        ; Countdown timer for certain overworld transitions, during which the
        ; player sprite will continue to move. These transitions include coming
        ; out of doors from the indoor areas, as well as transitions between the
        ; normal overworld and special overworld areas.
        ; 0x10 - When exiting a dungeon.
        ; 0x0C - When leaving a special overworld.
        ; 0x24 - When exiting a dungeon with a big door.
        ; TODO: 0x0C also possibly includes when coming from an area with a
        ; mosaic.

    ; $069B[0x01] - (Free)
    .Free_069B: skip $01
        ; Free RAM.

    ; $069C[0x02] - (Overworld, High Junk)
    .SpecialTransitionDir: skip $02
        ; Appears to be an Overworld specific version of TransitionDir but
        ; this one is not changed while loading and is only used when coming out
        ; of special areas TODO: and possibly when leaving mosaic areas. It is
        ; possible that you could just replace this with TransitionDir. The
        ; high byte is written to but never read.

    ; $069E[0x01] - (Overworld, Tilemap, Sprite)
    .BG1VScrollRelativeBG2Off: 
        ; TODO: This needs to be confirmed, but my best guess right now is that
        ; this is an offset used to change the vertical position of BG1 relative
        ; to the BG2 position. This is used by subscreen overlays, credits and
        ; certain sprites.

    ; $069F[0x01] - (Overworld, Tilemap, Sprite)
    .BG1HScrollRelativeBG2Off: 
        ; TODO: This needs to be confirmed, but my best guess right now is that
        ; this is an offset used to change the horizontal position of BG1
        ; relative to the BG2 position. This is used by subscreen overlays,
        ; credits and certain sprites.

    ; $06A0[0x0?] - (Dungeon, Object)
    .StarTileTilemapAddr: 
        ; This array stores the tilemap addresses of star tiles. The size of this
        ; array is whatever StarTileCount is, which appears to not have a limit.
        ; TODO: Does this mean if we kept adding star tiles that we would
        ; eventually write into space we aren't supposed to? TODO: Test if there
        ; is a max array size.

    ; TODO: I'll have to open an emulator and watch what these HDMA vars actually
    ; do to document them further.

    ; $06A0[0x02] - (Overworld, Warp, HDMA)
    .WarpIndex06A2: skip $02
        ; Magic mirror module variable that toggles between 0x00 and 0x02. Used
        ; to index $06A2 and $06A6. TODO: Update name.

    ; $06A2[0x04] - (Overworld, Warp, HDMA)
    .WarpIndex06A4: skip $04
        ; Mirror warp HDMA related. Can be stored into $06AC under certain
        ; conditions. TODO: Update name.
        ; $06A2: Init: 0xFE00 Wave: 0xFF00
        ; $06A4: Init: 0x0200 Wave: 0x0100

    ; $06A6[0x04] - (Overworld, Warp, HDMA)
    .WarpIndex06A6: skip $04
        ; Mirror HDMA related. Can be stored into $06AC under certain conditions.
        ; Only set once during mirror init. Could be a ROM table instead.
        ; TODO: Update name.
        ; $06A6: Init: 0xFFC0
        ; $06A8: Init: 0x0040

    ; $06AA[0x02] - (Overworld, Warp, HDMA)
    .WarpIndex06AA: skip $02
        ; Mirror warp HDMA related. After some math, stored into $1B00, $1B04,
        ; $1B08, and $1B0C. This appears to be the only meaningful var. The rest
        ; are only keeping track of steps and sizes of the HDMA? TODO: Update
        ; name. $06AA: Init: 0x0000

    ; $06AC[0x02] - (Overworld, Warp, HDMA)
    .WarpIndex06AC: skip $02
        ; Mirror warp HDMA related. Either has $06A6 added to it or takes the
        ; value from $06A2 based on certain conditions. TODO: Update name.
        ; Init: 0x0000

    ; $06AE[0x02] - (Overworld, Warp, HDMA)
    .WarpIndex06AE: skip $02
        ; Mirror warp HDMA related. Adds $06AC to itself and then cuts out the 
        ; high byte. TODO: Update name.
        ; Init: 0x0000

    ; $06B0[0x0?] - (Stair, Tilemap, Dungeon)
    .InterStairSlots: skip $02
        ; Tilemap positions of interroom stairs. The size of the array depends
        ; on Stair2E2FCount. TODO: Test if there is a max array size.
        ; 1.2.0x2D, 1.2.0x2E, 1.2.0x2F, 1.2.0x38, 1.2.0x39, 1.2.0x3A, 1.2.0x3B
        ; 1.3.0x1E, 1.3.0x1F, 1.3.0x20, 1.3.0x21, 1.3.0x26, 1.3.0x27, 1.3.0x28
        ; 1.3.0x29 TODO: Find the actual name for these.

    ; $06B2[0x02] - (Overworld, Warp, HDMA)
    .WarpIndex06B2: skip $02
        ; Mirror warp HDMA related. May just be junk, its initialized to 0x0015 
        ; but then doesn't appear to be used.

    ; $06B4[0x02] - (Overworld, Warp, HDMA)
    .WarpIndex06B4: skip $02
        ; Mirror warp HDMA related. May just be junk, its initialized to 0x0008 
        ; but then doesn't appear to be used.

    ; $06B6[0x02] - (Overworld, Warp, HDMA)
    .WarpIndex06B6: skip $02
        ; Mirror warp HDMA related. May just be junk, its initialized to 0x0008 
        ; but then doesn't appear to be used.

    ; $06B8[0x0?] - (Stair, Tilemap, Dungeon)
    .IntraStairSlots: skip $02
        ; Tilemap positions of intraroom stairs: The size of the array depends
        ; on Stair36Count. TODO: Test if there is a max array size.
        ; Ancilla slots for type 1.2.0x30, 1.2.0x31, 1.2.0x32, 1.2.0x33,
        ; 1.2.0x35, 1.2.0x36, 1.3.0x1B TODO: Find the actual name for these.

    ; $06BA[0x01] - (Warp)
    .WarpTimer1: skip $01
        ; A timer that is used to load overworld data when being warped away from
        ; Agahnim 1. It starts at 0x00 and is incremented to 0x20.

    ; $06BB[0x01] - (Warp)
    .WarpTimer2: skip $03
        ; A timer that is used to control some warp animations. It can start at
        ; 0x08, 0x02, and 0x20 and is decremented to 0x20.

    ; $06BE[0x02] - (Junk)
    .Junk_06BE: skip $02
        ; Zeroed out once in bank 0x0E, seems to be junk but this overlaps with
        ; IntraStairSlots. So this should not be used for hacking.

    ; $06C0[0x0?] - (Dungeon)
    .FoorToggleTilemapPos: skip $0E
        ; Slots for floor toggle door properties (type 0x16 "doors").
        ; These are not actually doors, but rather the coordinates where
        ; the floor toggle property should be applied to actual doors.
        ; The size of this array is determined by $044E. TODO: Find the actual
        ; name for this door. TODO: Test if there is a max array size.

    ; $06CE[0x02] - (Junk)
    .Junk_06CE: skip $02
        ; Zeroed out once in bank 0x0E, seems to be junk but this overlaps with
        ; FoorToggleTilemapPos. So this should not be used for hacking.

    ; $06D0[0x0?] - (Door, Dungeon)
    .DunToggleTilemapPos: skip $0E
        ; Slots for dungeon toggle door properties (type 0x14 "doors").
        ; These are not actually doors, but rather the coordinates where
        ; the dungeon toggle property should be applied to actual doors.
        ; The number of populated slots in this array is determined by
        ; $0450. TODO: Test if there is a max array size. TODO: Find the actual
        ; name for this door.

    ; $06DE[0x02] - (Junk)
    .Junk_06DE: skip $02
        ; Zeroed out once in bank 0x0E, seems to be junk but this overlaps with
        ; DunToggleTilemapPos. So this should not be used for hacking.

    ; $06E0[0x0C] - (Dungeon)
    .ChestTilemapPost: skip $0C
        ; Stores tilemap positions of chests, big key chests, and big key cell
        ; locks. If the top bit is set, it's a Big Key lock, otherwise it's one
        ; of the chest types. The size of the array depends on $0496 and $0498
        ; but will typically only be 12 bytes long since you can only have 6
        ; chests in one room (because of the layout of save game WRAM and
        ; associated code).

    ; $06EC[0x0?] - (Stair, Tilemap, Dungeon)
    .MergedLayerStairSlots: skip $02
        ; Tilemap positions for 1.3.0x1C, 1.3.0x1D, 1.3.0x33. The size of the
        ; array depends on $049C. TODO: Test if there is a max array size.

    ; $06EE[0x02] - (Junk)
    .Junk_06EE: skip $0A
        ; Zeroed out once in bank 0x0E, seems to be junk but this overlaps with
        ; MergedLayerStairSlots. So this should not be used for hacking.

    ; $06F8[0x06] - (Free)
    .Free_06F8: skip $06
        ; Marked as free RAM but this needs to be double checked just in case
        ; MergedLayerStairSlots can bleed into this space.

    ; $06FE[0x02] - (Junk)
    .Junk_06FE: skip $02
        ; Zeroed out once in bank 0x0E, seems to be junk but this may overlap
        ; with MergedLayerStairSlots. So this should not be used for hacking.

    ; ===========================================================================
    ; Page 0x07
    ; ===========================================================================

    ; $0700[0x02] - (Overworld)
    .PlayerOWPos: skip $02
        ; This is the non-parent non-world specific calculated overworld position
        ; of the player multiplied by 2. Contrary to OWAreaIndex this is does not
        ; take the parent area into account meaning if you are in the bottom
        ; right corner of the lost woods this will show up as 0x09 and not 0x00
        ; like OWAreaIndex would. Additionally, this position is only relative
        ; to the current world so area 0x02, 0x42, and 0x82 will all show up as
        ; 0x02.
        ; yyyzxxx.
        ; y - Obtained by masking the player's Y coordinate ($20) with 0x1E00,
        ;     shifting left three times.
        ; x - Obtained by masking the player's X coordinate ($22) with 0x1E00,
        ;     and bitwise ORing it with the the y bits.
        ; z - This is the overlap of the x and y bits described above.

    ; $0702[0x06] - (Free)
    .Free_0702: skip $06
        ; Free RAM.

    ; $0708[0x02] - (Overworld, Camera)
    .OWCameraBoundsY: skip $02
        ; Overworld camera northern Y boundary.
        
    ; $070A[0x02] - (Overworld, Camera)
    .OWCameraYBoundsSize: skip $02
        ; Overworld camera Y boundary size.
        ; 0x01F0 - Small screens
        ; 0x03F0 - Big screens

    ; $070C[0x02] - (Overworld, Camera)
    .OWCameraBoundsX: skip $02
        ; Overworld camera western X boundary.

    ; $070E[0x02] - (Overworld, Camera)
    .OWCameraXBoundsSize: skip $02
        ; Overworld camera X boundary size.
        ; 0x003E on small screens
        ; 0x007E on big screens

    ; $0710[0x01] - (NMI, OAM)
    .OAMChrUpdateSkip: skip $01
        ; A flag that when nonzero, prevents certain OAM chr updates from
        ; occuring during NMI. This is done because the NMI interrupt service
        ; routine, even using DMA, can only transfer so many bytes during the
        ; vertical blanking period (roughly 0x1800 bytes at an absolute
        ; maximum), so we can elect to disable many of the low priority sprite
        ; chr updates if we need to move a lot of bytes during NMI with some
        ; specialized routines. If we run past the blanking period while trying
        ; to transfer everything to VRAM, OAM, CGRAM, etc. you will see black 
        ; lines or bars flicker on the screen. In the vanilla game this can be 
        ; seen after stepping on a star tile in certain rooms. Some of these 
        ; routines are indexed or indicated by DMAMask, $1100, and 
        ; BG3TileMapUpdateFlag but there may be more.

    ; $0711[0x01] - (Junk)
    .Junk_0711: skip $01
        ; Set to $FF by exploding walls for some reason but never read.

    ; $0712[0x02] - (Overworld, High Junk)
    .OWIsLargeArea: skip $02
        ; If nonzero, indicates that the current area is a large area. The
        ; high byte is set to 0 and is expected to always be 0.
        ; 0x00 - Small map
        ; 0x20 - Large map

    ; $0714[0x01] - (Overworld, Junk)
    .Junk_0714: skip $01
        ; The low byte of OWIsLargeArea from the previous area. Only written to
        ; once and is never read.

    ; $0715[0x01] - (Free)
    .Free_0715: skip $01
        ; Free RAM.

    ; $0716[0x02] - (Overworld, Camera)
    .OWCameraBoundsSE: skip $02
        ; Forms east and south bounding value for where scroll transition
        ; activates for the  player. The low byte is only ever 0xE4.

    ; $0718[0x02] - (Free)
    .Free_0718: skip $02
        ; Free RAM.

    ; $071E[0x02] - (Junk)
    .Junk_071E: skip $02
        ; Zeroed out once in bank 0x0E.

    ; $0720[0x02] - (Text)
    .TextMoveLine: skip $02
        ; A flag that if nonzero tells the game to move to the next line of text.

    ; $0722[0x02] - (Text)
    .TextCurrentLine: skip $02
        ; Used to indicate which line the VWF is generating text on.
        ; 0x0000 - First line
        ; 0x0002 - Second line
        ; 0x0004 - Third line
        ; TODO: Verify the line values.

    ; $0724[0x02] - (Text)
    .TextLineStartHPost: skip $02
        ; The starting H position of lines in text. Used to step through $7EC230
        ; in VWF text generation. $7EC230 is only referenced once so its hard to
        ; say just looking at the code. My guess is that this is some sort of H
        ; tilemap position buffer. TODO: Its exact use needs to be investigated.
        ; 0x0000 - First line
        ; 0x0040 - Second line
        ; 0x0080 - Third line

    ; $0726[0x02] - (Text)
    .TextCurrentTilemapPos: skip $02
        ; The actual tilemap position the game is generating text on. Base
        ; position in $7F0000[0x7E0]. It is held constant while an individual
        ; line is rendering. TODO: Verify the values.
        ; 0x0000 - First line
        ; 0x02A0 - Second line
        ; 0x0540 - Third line

    ; $0728[0x06] - (Free)
    .Free_0728: skip $06
        ; Free RAM.

    ; $072E[0x02] - (Junk)
    .Junk_072E: skip $02
        ; Zeroed out once in bank 0x0E. As you can see there is a pattern here.
        ; For some reason every "E" address from $069E to $07DE is zeroed out in
        ; the same spot. This is probably just left over from some unused
        ; feature.

    ; $0730[0x0E] - (Free)
    .Free_0730: skip $0E
        ; Free RAM.

    ; $073E[0x02] - (Junk)
    .Junk_073E: skip $02
        ; Zeroed out once in bank 0x0E.

    ; $0740[0x0E] - (Free)
    .Free_0740: skip $0E
        ; Free RAM.

    ; $074E[0x02] - (Junk)
    .Junk_074E: skip $02
        ; Zeroed out once in bank 0x0E.

    ; $0750[0x0E] - (Free)
    .Free_0750: skip $0E
        ; Free RAM.

    ; $075E[0x02] - (Junk)
    .Junk_075E: skip $02
        ; Zeroed out once in bank 0x0E.

    ; $0760[0x0E] - (Free)
    .Free_0760: skip $0E
        ; Free RAM.

    ; $076E[0x02] - (Junk)
    .Junk_076E: skip $02
        ; Zeroed out once in bank 0x0E.

    ; $0770[0x0E] - (Free)
    .Free_0770: skip $0E
        ; Free RAM.

    ; $077E[0x02] - (Junk)
    .Junk_077E: skip $02
        ; Zeroed out once in bank 0x0E.

    ; $0780[0x0E] - (Free)
    .Free_0780: skip $0E
        ; Free RAM.

    ; $078E[0x02] - (Junk)
    .Junk_078E: skip $02
        ; Zeroed out once in bank 0x0E.

    ; $0790[0x0E] - (Free)
    .Free_0790: skip $0E
        ; Free RAM.

    ; $079E[0x02] - (Junk)
    .Junk_079E: skip $02
        ; Zeroed out once in bank 0x0E.

    ; $07A0[0x0E] - (Free)
    .Free_07A0: skip $0E
        ; Free RAM.

    ; $07AE[0x02] - (Junk)
    .Junk_07AE: skip $02
        ; Zeroed out once in bank 0x0E.

    ; $07B0[0x0E] - (Free)
    .Free_07B0: skip $0E
        ; Free RAM.
        
    ; $07BE[0x02] - (Junk)
    .Junk_07BE: skip $02
        ; Zeroed out once in bank 0x0E.

    ; $07C0[0x0E] - (Free)
    .Free_07C0: skip $0E
        ; Free RAM.

    ; $07CE[0x02] - (Junk)
    .Junk_07CE: skip $02
        ; Zeroed out once in bank 0x0E.

    ; $07D0[0x0E] - (Free)
    .Free_07D0: skip $0E
        ; Free RAM.

    ; $07DE[0x02] - (Junk)
    .Junk_07CE: skip $02
        ; Zeroed out once in bank 0x0E.

    ; $07F0[0x10] - (Free)
    .Free_07F0: skip $10
        ; Free RAM.

    ; ===========================================================================
    ; Pages 0x08, 0x09 and 0x0A
    ; ===========================================================================

    ; OAM Basic 512 byte table:

    ; $0800[0x0200] - (OAM)
    .OAMLowBuffer: skip $0200
        ; The low OAM buffer. This is written to SNES.OMADataWrite via DMA during
        ; NMI. This isn't written to directly most of the time and is instead
        ; written to via OAMLowPtr. Each OAM entry is 4 bytes.
        ; Byte 0: xxxxxxxx
        ; Byte 1: yyyyyyyy
        ; Byte 2: cccccccc
        ; Byte 3: vhoopppc
        ; x - X coordinate
        ; y - Y coordinate
        ; c - Character in VRAM
        ; v - Vertical flip
        ; h - Horizontal flip
        ; o - Priority
        ; p - Palette

        ; Some examples of OAM tiles that are written here directly are the 
        ; file select Link head/death count, the file select indicatior fairy,
        ; dungeon map icons/indicators, the overworld blinking icons, the
        ; intro Nintendo logo, and some smaller player OAM tiles. There are more
        ; that use later addresses such as $0802, $0804, ect. 

    ; $0A00[0x20] - (OAM)
    .OAMHighBuffer: skip $20
        ; The high OAM buffer. Each entry is 2 bits per OAM tile. This will be
        ; written to SNES.OMADataWrite during NMI.
        ; sx sx sx sx
        ; x - The X coordinate's 9th bit.
        ; s - OAM size: 0 - small size, 1 - large size)

    ; $0A20[0x80] - (OAM)
    .OAMHighBufferUncompressed: skip $80
        ; The uncompressed high OAM buffer. Each entry is 1 OAM tile per byte.
        ; This will be compressed down to 4 tiles per byte and then stored down
        ; into OAMHighBuffer during NMI.
        ; .... ..sx
        ; x - The X coordinate's 9th bit.
        ; s - OAM size: 0 - small size, 1 - large size)

        ; Some OAM tiles are written here directly just as they are to the low
        ; buffer. See OAMLowBuffer for more details.

    ; $0AA0[0x01] - (GFX, Junk)
    .Junk_0AA0: skip $01
        ; Appears to have been a GFX sheet index at some point like $0AA1 as it
        ; is cached in the same spots as $0AA1 to $7EC164 and $7EC124. However
        ; it is never actually written other than from $7EC164 and $7EC124 so
        ; it is always zero.

    ; $0AA1[0x01] - (GFX)
    .GFXTileSheetIndexMain: skip $01
        ; The main tile set index. This corrisponds to the "Main" blockset in the
        ; ZS GFX Manager or sheets 0-7 of the dungeon and overworld BG tiles.
        ; Sheets 3-6 can be overwritten by the value set in $0AA2 room to room or
        ; area to area but 0, 1, 2, and the first half of 7 will stay the same.
        ; The second half of sheet 7 will be overwritten by the "animated" sheet.
        ; See SheetsTable_0AA1 in Bank 0x00 for more details.
        ; There are 0x25 main BG tile sets:
        ; TODO: Document the tile sets here.

    ; $0AA2[0x01] - (GFX)
    .GFXTileSheetIndexAux: skip $01
        ; The auxiliary tile set index. This is the "Rooms" blockset in the ZS
        ; Graphics Manager. Also the overworld GFX number. This controls sheets
        ; 3, 4, 5, and 6 which are the "variable" dungeon and overworld tile
        ; sheets which These sheets can change from room to room or OW area to OW
        ; area.
        ; There are 0x52 auxiliary BG tile themes:
        ; TODO: Document the tile sets here.

    ; $0AA3[0x01] - (GFX)
    .GFXSpriteSheetIndexAux: skip $01
        ; The aux sprite tile set index. This is the "Sprites" tile set in the ZS
        ; Graphics Manager. This controls sheets C, D, E, and F which are the
        ; "variable" sprite sheets. These sheets can change from room to room
        ; or OW area to OW area. Note that when in a dungeon, this value is the
        ; number found in the dungeon header, plus $40. Overworlds do not have
        ; this complication.
        ; TODO: Document the tile sets here.

    ; $0AA4[0x01] - (GFX)
    .GFXSpriteSheetIndexMain: skip $01
        ; The main sprite tile set index. TODO: Find out if this has a ZS
        ; equivilant. This controls sheets 8, 9, A, and B which are the "global"
        ; sprites sheets. These sheets are the same for the whole LW, whole DW,
        ; or all dungeons. This sheet is also used to load some polyhedral
        ; sheets.
        ; 0x01 - Light world Overworld
        ; 0x08 - Polyhedral
        ; 0x0A - Dungeons
        ; 0x0B - Dark World Overworld

    ; $0AA5[0x01] - (Free)
    .Free_0AA5: skip $01
        ; Free RAM.

    ; $0AA6[0x02] - (Junk)
    .Junk_0AA6: skip $02
        ; It's location would indicate that at one point it would have been a 
        ; variable used to configure graphics. Zeroed but never read.

    ; $0AA8[0x02] - (Palettes)
    .PalLoadBuffer: skip $02
        ; It's used during palette loading to select between the auxiliary
        ; palette buffer ($7EC300) and the main palette buffer ($7EC500) as
        ; targets to write colors to. Typically only the high byte of this
        ; variable is modified.
        ; 0x0000 - Load into $7EC300
        ; 0x0200 - Load into $7EC500

    ; $0AAA[0x01] - (GFX)
    .GFXSpriteSheetIndexTemp: skip $01
        ; Used in conjuction with Graphics_LoadChrHalfSlot to load half sheets on
        ; demand. Typically used for sprite tiles that don't need to be use all
        ; the time like the medallion effects and the nintendo logo at the
        ; beginning. See Graphics_LoadChrHalfSlot for more details.
        ; 0x00 - Overworld common
        ; 0x01 - Overworld common
        ; 0x02 - Intro
        ; 0x03 - Intro
        ; 0x04 - Unused
        ; 0x05 - Unused
        ; 0x06 - Ether
        ; 0x07 - Ether
        ; 0x08 - Ether
        ; 0x09 - Ether
        ; 0x0A - Bombos
        ; 0x0B - Bombos
        ; 0x0C - Quake
        ; 0x0D - Quake
        ; 0x0E - Game over
        ; 0x0F - Game over
        ; 0x10 - Intro
        ; 0x11 - Intro
        ; 0x12 - Intro
        ; 0x13 - Intro

    ; $0AAB[0x01] - (Free)
    .Free_0AAB: skip $01
        ; Free RAM.

    ; A bunch of palette vars. See the definition of $7EC500 for palette
    ; descriptions.

    ; $0AAC[0x01] - (Palette)
    .SprAux3Pal: skip $01
        ; Used to load a 7 color palette to the first half of SP-0 if $0ABD is
        ; zero or the first half of SP-7 if $0ABD is non zero. See
        ; Palette_SpriteAux3 for more details. TODO: Find the ZS reference.
        ; The valid values are: TODO: Document these values.
        ; 0x00 - 
        ; 0x01 - LW default
        ; 0x02 - 
        ; 0x03 - DW default
        ; 0x04 - 
        ; 0x05 - 
        ; 0x06 - 
        ; 0x07 - 
        ; 0x08 - 
        ; 0x09 - 
        ; 0x0A - 
        ; 0x0B - Intro sword palette

    ; $0AAD[0x01] - (Palette)
    .SprAux1Pal: skip $01
        ; Used to load a 7 color palette to the first half of SP-5. Usually for
        ; sprites specific to an area / room. See Palette_SpriteAux1 for more
        ; details. TODO: Find the ZS reference.
        ; Valid values are: TODO: Document these values.
        ; 0x00 - 
        ; 0x01 - 
        ; 0x02 - 
        ; 0x03 - 
        ; 0x04 - 
        ; 0x05 - 
        ; 0x06 - 
        ; 0x07 - 
        ; 0x08 - 
        ; 0x09 - 
        ; 0x0A - 
        ; 0x0B - 
        ; 0x0C - 
        ; 0x0D - 
        ; 0x0E - 
        ; 0x0F - 
        ; 0x10 - 
        ; 0x11 - 
        ; 0x12 - 
        ; 0x13 - 
        ; 0x14 - 
        ; 0x15 - 
        ; 0x16 - 
        ; 0x17 - 

    ; $0AAE[0x01] - (Palette)
    .SprAux2Pal: skip $01
        ; Used to load a 7 color palette to the first half of SP-6. Usually for
        ; sprites specific to an area / room. See Palette_SpriteAux2 for more
        ; details. TODO: Find the ZS reference.
        ; Valid values are: TODO: Document these values, are they the same as AUX1?
        ; 0x00 - 
        ; 0x01 - 
        ; 0x02 - 
        ; 0x03 - 
        ; 0x04 - 
        ; 0x05 - 
        ; 0x06 - 
        ; 0x07 - 
        ; 0x08 - 
        ; 0x09 - 
        ; 0x0A - 
        ; 0x0B - 
        ; 0x0C - 
        ; 0x0D - 
        ; 0x0E - 
        ; 0x0F - 
        ; 0x10 - 
        ; 0x11 - 
        ; 0x12 - 
        ; 0x13 - 
        ; 0x14 - 
        ; 0x15 - 
        ; 0x16 - 
        ; 0x17 - 

    ; $0AAF[0x01] - (Free)
    .Free_0AAF: skip $01
        ; Free RAM.

    ; $0AB0[0x01] - (Free, Palette)
    .Free_0AB0: skip $01
        ; Only seen once in an unreferenced routine: Palette_Unused. This
        ; function would have been used to load a 7 color palette to the first
        ; half SP-6.

    ; $0AB1[0x01] - (Palette)
    .SprLiftPal: skip $01
        ; Used to load a 7 color palette to the second half of SP-6. Used for the
        ; palette for throwable objects. See Palette_MiscSpr_justSP6 for more
        ; details. TODO: Find the ZS reference.
        ; Valid values are: TODO: Document these values.
        ; 0x00 - 
        ; 0x01 - 
        ; 0x02 - 
        ; 0x03 - 
        ; 0x04 - 
        ; 0x05 - 
        ; 0x06 - 
        ; 0x07 - 
        ; 0x08 - 
        ; 0x09 - 
        ; 0x0A - 
        ; 0x0B - 
        ; 0x0C - 
        ; 0x0D - 
        ; 0x0E - 
        ; 0x0F - 

    ; $0AB2[0x01] - (Palette, HUD)
    .HUDPal: skip $01
        ; Used to to load a 32 color palette to BP-0 and BP-1. Used for the HUD.
        ; See Palette_HUD for more details.
        ; Valid values are: TODO: Document these values.
        ; 0x00 - 
        ; 0x01 - 

    ; $0AB3[0x01] - (Palette, Overworld)
    .OWMainPal: skip $01
        ; Loads a 35 color palette to the first halves of BP-2 through BP-6. Used
        ; as the "main" overworld palette which consists mostly of grass, pahts,
        ; normals trees, cliffs, etc. See Palette_OverworldBgMain for more
        ; details.
        ; 0 - Light World
        ; 1 - Dark World
        ; 2 - Light World Death Mountain
        ; 3 - Dark World Death Mountain
        ; 4 - Used during history mode
        ; 5 - Seems to be used during initialization

    ; $0AB4[0x01] - (Palette, Overworld)
    .OWAUX1Pal: skip $01
        ; Used to load a 21 color palete to the second halves of BP-2 through 
        ; BP-4. Only used during loading the overworld and the title screen. 
        ; TODO: Find the ZS reference. See Palette_OverworldBgAux1 for more
        ; details.
        ; Valid values are: TODO: Document these values.
        ; 0x00 - 
        ; 0x01 - 
        ; 0x02 - 
        ; 0x03 - 
        ; 0x04 - 
        ; 0x05 - 
        ; 0x06 - 
        ; 0x07 - 
        ; 0x08 - 
        ; 0x09 - 
        ; 0x0A - 
        ; 0x0B - 
        ; 0x0C - 
        ; 0x0D - 
        ; 0x0E - 
        ; 0x0F - 
        ; 0x10 - 
        ; 0x11 - 
        ; 0x12 - 
        ; 0x13 - 

    ; $0AB5[0x01] - (Palette, Overworld)
    .OWAUX2Pal: skip $01
        ; Used to load a 21 color palette to the second halves of BP-5 through 
        ; BP-7. Only used during loading the overworld and the title screen. 
        ; TODO: Find the ZS reference. See Palette_OverworldBgAux2 for more
        ; details.
        ; Valid values are: TODO: Document these values.
        ; 0x00 - 
        ; 0x01 - 
        ; 0x02 - 
        ; 0x03 - 
        ; 0x04 - 
        ; 0x05 - 
        ; 0x06 - 
        ; 0x07 - 
        ; 0x08 - 
        ; 0x09 - 
        ; 0x0A - 
        ; 0x0B - 
        ; 0x0C - 
        ; 0x0D - 
        ; 0x0E - 
        ; 0x0F - 
        ; 0x10 - 
        ; 0x11 - 
        ; 0x12 - 
        ; 0x13 - 

    ; $0AB6[0x01] - (Palette, Dungeon)
    .DunMainPal: skip $01
        ; Loads a 90 color palette to all of BP-2 through BP-7. See
        ; Palette_DungBgMain for more details. Also will load a 7 color palette
        ; to the second half of SP-0 if $0AB6 is zero or the second half of SP-7
        ; if $0ABD is non zero. TODO: Find the ZS reference.
        ; Valid values are: TODO: Document these values.

    ; $0AB7[0x01] - (Junk)
    .Junk_0AB7: skip $01
        ; Read and stored into $7EC20C but is never written to. $7EC20C is also
        ; unused.

    ; $0AB8[0x01] - (Palette, Overworld)
    .OWAniPal: skip $01
        ; Loads a 7 color palette to the first half of BP-7. TODO: Find the ZS
        ; reference (pretty sure this is the water/animated colors). See
        ; Palette_OverworldBgAux3 for more details.
        ; Valid values are:
        ; 0x00 - 
        ; 0x01 - 
        ; 0x02 - 
        ; 0x03 - 
        ; 0x04 - 
        ; 0x05 - 
        ; 0x06 - 
        ; 0x07 - 
        ; 0x08 - 
        ; 0x09 - 
        ; 0x0A - 
        ; 0x0B - 
        ; 0x0C - 
        ; 0x0D - 

    ; $0AB9[0x04] - (Free)
    .Free_0AB9: skip $04
        ; Free RAM.

    ; $0ABD[0x01] - (Palette)
    .TransparentPalSwap: skip $01
        ; When non zero, this causes palettes SP-0 and SP-7 and the second half
        ; of SP-3 and the second half of SP-5 to swap. This is done for events
        ; that require sprite transparency such as the flute boy ghost and the
        ; ponds of wishing. This is because of a hardware limitation where only
        ; SP-4 through SP-7 can have sprite transparency. This also changes how
        ; certain sprites, including the player, are drawn that use these
        ; palettes to use the new correct palette.

    ; $0ABE[0x01] - (Free)
    .Free_0ABE: skip $01
        ; Free RAM.

    ; $0ABF[0x01] - (Sprite, Event)
    .OWAreaEventFlag: skip $01
        ; Set to zero when an event is initialized, and will be set to 1 the next
        ; time a change of overworld area occurs. This is used to trigger the 
        ; magic powder showing up in the Witch's Hut, when your sword is
        ; finished being tempered, and also used to make sure you didn't cheat
        ; during the heart piece maze game in Kakkariko.
        ; 0x00    - Indicates that an overworld transition needs to occur before
        ;           an event can happen.
        ; Nonzero - Indicates that an overworld transition has occured and the 
        ;           event can happen now.


    ; DMA Variables: To see these in action, see NMI_DoUpdates in the bank 0x00.

    ; $0AC0[0x02] - (NMI, GFX, OAM)
    .SwordChrAddressTop: skip $02
        ; The ROM Address for the top sword GFX tile DMA transfer during NMI.
        ; The value stored here is grabbed from a table indexed by SwordChrIndex.
        ; TODO: Document the values.

    ; $0AC2[0x02] - (NMI, GFX, OAM)
    .SwordChrAddressBottom: skip $02
        ; The ROM Address for the bottom sword GFX tile DMA transfer during NMI.
        ; The value stored here is always SwordChrAddressTop + 0x0180.
        ; TODO: Document the values.

    ; $0AC4[0x02] - (NMI, GFX, OAM)
    .ShieldChrAddressTop: skip $02
        ; The ROM Address for the top shield GFX tile DMA transfer during NMI.
        ; The value stored here is grabbed from a table indexed by
        ; SheildChrIndex. TODO: Document the values.

    ; $0AC6[0x02] - (NMI, GFX, OAM)
    .ShieldChrAddressBottom: skip $02
        ; The ROM Address for the bottom shield GFX tile DMA transfer during
        ; NMI. The value stored here is always ShieldChrAddressTop + 0x00C0.
        ; TODO: Document the values.

    ; $0AC8[0x02] - (NMI, GFX, OAM)
    .ItemChrAddressTop: skip $02
        ; The ROM Address for the top item GFX tile DMA transfer during NMI.
        ; The value stored here is grabbed from a table indexed by ItemChrIndex.
        ; TODO: Document the values.

    ; $0ACA[0x02] - (NMI, GFX, OAM)
    .ItemChrAddressBottom: skip $02
        ; The ROM Address for the bottom item GFX tile DMA transfer during NMI. 
        ; The value stored here is always ItemChrAddressTop + an offset from a
        ; table also indexed by ItemChrIndex.
        ; TODO: Document the values.

    ; $0ACC[0x02] - (NMI, GFX, OAM)
    .HeadChrAddressTop: skip $02
        ; The ROM Address for the top player head GFX tile DMA transfer during
        ; NMI. The value stored here is grabbed from a table indexed by
        ; PlayerPoseChrIndex.
        ; TODO: Document the values.

    ; $0ACE[0x02] - (NMI, GFX, OAM)
    .HeadChrAddressBottom: skip $02
        ; The ROM Address for the bottom player head GFX tile DMA transfer during
        ; NMI. The value stored here is always HeadChrAddressTop + 0x0200.
        ; TODO: Document the values.

    ; $0AD0[0x02] - (NMI, GFX, OAM)
    .BodyChrAddressTop: skip $02
        ; The ROM Address for the top player body GFX tile DMA transfer during
        ; NMI. The value stored here is grabbed from a table indexed by
        ; PlayerPoseChrIndex.
        ; TODO: Document the values.

    ; $0AD2[0x02] - (NMI, GFX, OAM)
    .BodyChrAddressBottom: skip $02
        ; The ROM Address for the bottom player body GFX tile DMA transfer during
        ; NMI. The value stored here is always BodyChrAddressTop + 0x0200.
        ; TODO: Document the values.

    ; $0AD4[0x02] - (NMI, GFX, OAM)
    .PlayerAuxChrAddressA: skip $02
        ; The ROM Address for the first player Aux GFX tile DMA transfer during
        ; NMI. The value stored here is grabbed from a table indexed by
        ; PlayerAuxAChrIndex.
        ; TODO: Document the values.

    ; $0AD6[0x02] - (NMI, GFX, OAM)
    .PlayerAuxChrAddressB: skip $02
        ; The ROM Address for the second player Aux GFX tile DMA transfer during
        ; NMI. The value stored here is grabbed from a table indexed by
        ; PlayerAuxBChrIndex.
        ; TODO: Document the values.

    ; $0AD8[0x02] - (NMI, GFX, OAM)
    .PushBlockChrAddressTop: skip $02
        ; The ROM Address for the top push block GFX tile DMA transfer during
        ; NMI. The value stored here is grabbed from a table indexed by
        ; PushBlockStep.
        ; TODO: Document the values.

    ; $0ADA[0x02] - (NMI, GFX, OAM)
    .PushBlockChrAddressBottom: skip $02
        ; The ROM Address for the bottom push block GFX tile DMA transfer during
        ; NMI. The value stored here is always PushBlockChrAddressTop + 0x0100.
        ; TODO: Document the values.

    ; $0ADC[0x02] - (NMI, GFX, OAM)
    .BGAnimatedChrAddress: skip $02
        ; The ROM Address for animated tiles DMA transfer during NMI. The value
        ; stored here is always $7EC00F + 0xA680. Used for the the BG rupee GFX
        ; tiles in dungeons. Used in transfering the animated OW tiles on the
        ; Overworld.
        ; TODO: Document the values.

    ; $0ADE[0x02] - (Free)
    .Free_0ADE: skip $02
        ; Free RAM.

    ; $0AE0[0x02] - (NMI, GFX, OAM)
    .SprRupeeChrAddressTop: skip $02
        ; The ROM Address for the top sprite rupee GFX tile DMA transfer during
        ; NMI. The value stored here is 0xB280 plus a value grabbed from a table
        ; indexed by $7EC015. TODO: Document the values.

    ; $0AE2[0x02] - (NMI, GFX, OAM)
    .SprRupeeChrAddressBottom: skip $02
        ; The ROM Address for the bottom sprite rupee GFX tile DMA transfer 
        ; during NMI. The value stored here is always SprRupeeChrAddressTop + 
        ; 0x0060. TODO: Document the values.

    ; $0AE4[0x04] - (Free)
    .Free_0AE4: skip $04
        ; Free RAM.

    ; $0AE8[0x02] - (GFX, OAM, Tagalong)
    .TagalongHeadPoseChrIndex: skip $02
        ; An index that controls the graphics that need to be loaded for the
        ; current tagalong's head during NMI. The Chrs are stored into
        ; TagalongHeadChrAddressTop and TagalongHeadChrAddressBottom.
        ; TODO: Document the values.

    ; $0AEA[0x02] - (GFX, OAM, Tagalong)
    .TagalongHeadPoseChrIndex: skip $02
        ; An index that controls the graphics that need to be loaded for the
        ; current tagalong's head during NMI. The Chrs are stored into
        ; TagalongBodyChrAddressTop and TagalongBodyChrAddressBottom.
        ; TODO: Document the values.

    ; $0AEC[0x02] - (NMI, GFX, OAM)
    .TagalongHeadChrAddressTop: skip $02
        ; The ROM Address for the top tagalong head GFX tile DMA transfer during
        ; NMI. The value stored here is TagalongHeadPoseChrIndex + 0xB940.
        ; TODO: Document the values.

    ; $0AEE[0x02] - (NMI, GFX, OAM)
    .TagalongHeadChrAddressBottom: skip $02
        ; The ROM Address for the bottom tagalong head GFX tile DMA transfer
        ; during NMI. The value stored here is TagalongHeadChrAddressTop + 
        ; 0x0200. TODO: Document the values.

    ; $0AF0[0x02] - (NMI, GFX, OAM)
    .TagalongBodyChrAddressTop: skip $02
        ; The ROM Address for the top tagalong body GFX tile DMA transfer during
        ; NMI. The value stored here is TagalongHeadPoseChrIndex + 0xB940.
        ; TODO: Document the values.

    ; $0AF2[0x02] - (NMI, GFX, OAM)
    .TagalongBodyChrAddressBottom: skip $02
        ; The ROM Address for the bottom tagalong body GFX tile DMA transfer 
        ; during NMI. The value stored here is TagalongBodyChrAddressTop + 
        ; 0x0200. TODO: Document the values.

    ; $0AF4[0x02] - (GFX, OAM, Bird)
    .BirdPoseChrIndex: skip $02
        ; An index that controls the graphics that need to be loaded for the 
        ; travel bird during NMI. Different to the other Chr indexes this one
        ; is only updated if it is non zero. The high byte is never written to
        ; but is assumed to always be zero. The Chrs are stored into
        ; BirdChrAddressTop and BirdChrAddressBottom.
        ; TODO: Document the values.

    ; $0AF6[0x02] - (NMI, GFX, OAM)
    .BirdChrAddressTop: skip $02
        ; The ROM Address for the travel brid GFX tile DMA transfer during
        ; NMI. The value stored here is BirdPoseChrIndex + 0xB540.
        ; TODO: Document the values.
        
    ; $0AF8[0x02] - (NMI, GFX, OAM)
    .BirdChrAddressBottom: skip $02
        ; The ROM Address for the travel bird GFX tile DMA transfer during
        ; NMI. The value stored here is BirdChrAddressTop + 0x0200.
        ; TODO: Document the values.

    ; $0AFA[0x06] - (Free)
    .Free_0AFA: skip $06
        ; Free RAM

    ; ===========================================================================
    ; Pages 0x0B and 0x0C
    ; ===========================================================================

    ; Overlord Vars:
    ; "Overlords" are a sub type of sprites who's purpose is to control other
    ; sprites. Most, if not all, (TODO: Verify) of these do not have a draw and
    ; function almost as a sudo dungeon tag. If a sprite's subtype is a multiple
    ; of 0x07 it will spawn as an overlord.

    ; $0B00[0x08] - (Overlord)
    .OverlordType: skip $08
        ; An array of the Overlords loaded in the current room.

        ; List of overlord types:
        ; 0x00 - Inactive/Dead
        ; 0x01 - Metal Ball Generator?
        ; 0x02 - Cannon Room
        ; 0x03 - Cannon Balls?
        ; 0x04 - Snake Trap
        ; 0x05 - Stalfos Trap
        ; 0x06 - TODO: ???
        ; 0x07 - Moving Floor
        ; 0x08 - Transformer TODO: (HM name) but I think it's the blobs that 
        ;        fall from the ceiling in the room right before the boss of
        ;        Misery Mire.
        ; 0x09 - Wallmaster Overlord
        ; 0x0A - Falling tiles Overlord
        ; 0x0B - Falling tiles Overlord 2
        ; 0x0C - Falling tiles Overlord 3
        ; 0x0D - Falling tiles Overlord 4
        ; 0x0E - Falling tiles Overlord 5
        ; 0x0F - Falling tiles Overlord 6
        ; 0x10 - Pirogusu factory (facing right) used in Swamp Palace
        ; 0x11 - Pirogusu factory (facing left) used in Swamp Palace
        ; 0x12 - Pirogusu factory (facing down) used in Swamp Palace
        ; 0x13 - Pirogusu factory (facing up) used in Swamp Palace
        ; 0x14 - Tiles that rise out of floor overlord
        ; 0x15 - Wizzrobe Spawner
        ; 0x16 - Zoro Spawner
        ; 0x17 - Pot Trap
        ; 0x18 - Stalfos that Materialize (a la Eastern Palace)
        ;        TODO: Is this different than 0x05 Stalfos trap?
        ; 0x19 - Armos Knights Handler
        ; 0x1A - TODO: ???
        ; TODO: Are there any more that should be here?

    ; $0B08[0x08] - (Overlord)
    .OverlordXCoordLow: skip $08
        ; Overlord X coordinate low byte.

    ; $0B10[0x08] - (Overlord)
    .OverlordXCoordHigh:
        ; Overlord X coordinate high byte.

    ; $0B10[0x01] - (File Select)
    .FileNameCharSelectX: skip $01
        ; Used in bank 0x0C as the charactor selector X coordinate in the file
        ; naming screen.

    ; $0B11[0x01] - (File Select)
    .FileNameCharSelectY: skip $01
        ; Used in bank 0x0C as the charactor selector Y coordinate in the file
        ; naming screen. TODO: I'm less sure this one is accurate.

    ; $0B12[0x01] - (File Select)
    .FileNameCrusor: skip $01
        ; Used in bank 0x0C as the cursor. TOOD: Verify.

    ; $0B13[0x01] - (File Select)
    .FileNameTimer: skip $01
        ; Used in bank 0x0C as a timer for the file name screen? TODO: Unsure.

    ; $0B14[0x01] - (File Select)
    .FileNameUnknown01: skip $01
        ; Used in bank 0x0C for some file naming screen var.

    ; $0B15[0x01] - (File Select)
    .FileNameUnknown02: skip $01
        ; Used in bank 0x0C for some file naming screen var.

    ; $0B16[0x02] - (File Select)
    .FileNameUnknown03: skip $02
        ; Used in bank 0x0C for some file naming screen var.

    ; $0B18[0x08] - (Overlord)
    .OverlordYCoordLow: skip $08
        ; Overlord Y coordinate low byte.

    ; $0B20[0x08] - (Overlord)
    .OverlordYCoordHigh: skip $08
        ; Overlord Y coordinate high byte.

    ; $0B28[0x08] - (Overlord)
    .OverlordTimer1: skip $08
        ; Overlord general purpose timer 1.

    ; $0B30[0x08] - (Overlord)
    .OverlordTimer2: skip $08
        ; Overlord general purpose timer 2.

    ; $0B38[0x08] - (Overlord)
    .OverlordTimer3: skip $08
        ; Overlord general purpose timer 3.

    ; $0B40[0x08] - (Overlord)
    .OverlordFloor: skip $08
        ; The overlord floor selector.
        ; 0x00 - Upper
        ; 0x01 - Lower

    ; $0B48[0x10] - (Overworld, Overlord)
    .OverlordOWTile: skip $10
        ; Tile offset in the overworld sprite position buffer (see $7FDF80).
        ; Used to keep track of the overlord's position when cheching if the 
        ; player is far enough away for it to deactivate its children sprites.
        ; TODO: Confirm this.

    ; $0B58[0x10] - (Sprite)
    .SprEffectTimer: skip $10
        ; A timer that controls the timing of special sprite effects such as 
        ; being stuned, frozen, or faing out. Counts down from 0xFF most of
        ; the time.
        ; TODO: Document other uses.

    ; $0B68[0x01] - (Sprite)
    .SparkLayer: skip $01
        ; The layer to display a repulse spark on. Set based on the player's
        ; layer or a sprite's layer. 

    ; $0B69[0x01] - (Sprite, Message)
    .TutorialGuardMessage:
        ; A value used to keep track of which message the tutorial guard should
        ; show next. TODO: Document the values here.

    ; $0B69[0x01] - (Sprite)
    .BlindHeadDir: skip $01
        ; A value used to control Blind's head current direction.

    ; $0B6A[0x01] - (Sprite)
    .SubSpriteLimiter: skip $01
        ; A value used to limit the amount of sub sprties that can spawn for
        ; certain sprites. This is used by the beamos to limit the amount of
        ; lasers that can spawn, he desert Barriers use this as their index, and
        ; Blind as a way to keep track of how many detached heads have spawned.

    ; $0B6B[0x10] - (Sprite)
    .SprSetting1: skip $10
        ; This array contains various settings for active sprites.
        ; tttt asbp
        ; t - Tile Interaction Hit Box. Selects from one of several hitbox
        ;     limits for use when detecting the tile types that the sprite is
        ;     interacting with.
        ; a - Deflect arrows. If set, the sprite will deflect arrow.
        ; s - Override slash imminuty granted by $0CF2.
        ; b - Boss death animation. If set, the sprite will have an explosive
        ;     death animation and will make a different noise while dying. Also
        ;     prevents the sprite from being attacked by the good bee (except for
        ;     Mothula for some reason).
        ; p - Prevent the sprite from falling into pits.

    ; $0B7B[0x01] - (Player)
    .PlayerPreventMovement: skip $01
        ; A flag indicating whether the player can move or not. Only set once by
        ; the sand lion pits (Debirando). TODO: When is this reset?
        ; 0x00     - Player can move normally.
        ; Non zero - Player cannot move.

    ; $0B7C[0x02] - (Player)
    .PlayerDragX: skip $02
        ; Used for dragging the player in the X direction. Used by Debirando and
        ; Somaria platforms.

    ; $0B7E[0x02] - (Player)
    .PlayerDragY: skip $02
        ; Used for dragging the player in the Y direction. Used by Debirando and
        ; Somaria platforms.

    ; $0B80[0x08] - (Dungeon, Sprite)
    .DunRoomStack: skip $08
        ; A pseudo FIFO stack that contains the last 4 dungeon rooms visited by 
        ; the player. This is used to keep track of which rooms need to respawn 
        ; their sprites. Once a 5th room is put onto the stack, the first room 
        ; that was entered will be removed and the game will reset the sprites 
        ; the next time the player enters that room. Written to from $048E.

    ; $0B88[0x01] - (Sprite, Minigame)
    .ArcheryGameHitCount: skip $01
        ; Used to keep track of how many Octorock targets have been it in the
        ; archery mini game. Maxes out at 0x09. Used to determine the prize given
        ; to the player when the game is done.

    ; $0B89[0x10] - (Sprite)
    .SprPriority: skip $10
        ; The OAM priority for sprites. TODO: Document the values.

    ; $0B99[0x01] - (Sprite, Minigame)
    .ArcheryArrowCount: skip $01
        ; The number of arrows left in the archery mini game.

    ; $0B9A[0x01] - (Sprite, Minigame)
    .PreventBowUse: skip $01
        ; A flag that when set to a nonzero value, you cannot fire arrows. This
        ; is reset to 0 every frame that sprite code is run. It's only used
        ; during the archery mini game, which sets this flag to 1 if you are
        ; out of "minigame" arrows.

    ; $0B9B[0x01] - (Dungeon, Sprite)
    .DashKeySaveSlot: skip $01
        ; Used to control which save slot in DunRoomInfo will be set to 1 when
        ; collecting a dash key. This also tells the game if there is more than 
        ; one dash key in a single room to make the second one a big key,
        ; however this is never actually done in the vanilla game. This is also
        ; increased by a regular key sprite, so if there is a key placed on the
        ; ground or from a pot, the next bonk item recieved in the same room
        ; would be a big key.
        ; 0x00 - Regular key drop, first DunRoomInfo key slot
        ; 0x01 - Big key drop, second DunRoomInfo key slot

    ; $0B9C[0x02] - (Item)
    .ItemIDToSpawn: skip $01
        ; Controls what item to spawn when lifting up a pot/bush/etc.
        ; TODO: Document the values.

    ; $0B9D[0x01] - (File)
    .FileCopySecondSelected: skip $01
        ; The value to be stored into FileCopyToOffsetHigh when choosing which
        ; file to overwrite when copying.

    ; $0B9E[0x01] - (Overlord)
    .StalfosTrapTrigger: skip $01
        ; When set to a nonzero value, a stalfos trap overlord in a room will
        ; begin the process of spawning a stalfos.

    ; $0B9F[0x01] - (Free)
    .Free_0B9F: skip $01
        ; Free RAM.

    ; $0BA0[0x10] - (Sprite, Ancilla)
    .SprIgnoreProjectiles: skip $10
        ; A flag that when non-zero, will prevent all projectile interactions
        ; with the sprite.

    ; $0BB0[0x10] - (Sprite, Ancilla)
    .SprCollidedAncilla: skip $10
        ; When an ancilla hits a sprite, its ID from $0C4A is stored here. 

    ; $0BC0[0x10] - (Dungeon, Sprite)
    .DunSpriteSlotIndex:
        ; Contains the index of the sprite in the sprite arrays while in
        ; dungeons. The array only seems to be modified in the initial dungeon
        ; loading routine (room transitions don't appear to write here).
        ; 0x00-0x0F - The valid sprite slots.
        ; 0xFF      - No sprite.

    ; $0BC0[0x20] - (Overworld, Sprite)
    .OWSpriteDeathIndex: skip $20
        ; This contains a pointer to the address in $7FEF80 of the sprite.
        ; TODO: Elaborate more when $7FEF80 is understood better.

    ; $0BE0[0x10] - (Sprite)
    .SprSetting2: skip $10
        ; This array contains various settings for active sprites.
        ; iwbs pppp
        ; i - If set, disable certain types of tile interactions for the sprites,
        ;     such as falling into holes, and being moved by moving floors,
        ;     conveyor belts, and flowing water.
        ; w - If set, this will allow special collision with shallow and deep
        ;     water.
        ;     Normally, sprites will either be blocked, bounce off of, or have no
        ;     interaction with water at all. But if this is set this will allow
        ;     certain sprites to "fall into" the water, like the walking zora,
        ;     and the fish. TODO: Confirm.
        ; b - If set, the sprite can be blocked by a shield, provided the player 
        ;     has any level shield at all. The sprite will die if this is set and
        ;     a collision with the player occurs while they have a shield,
        ;     regardless of whether it 'hits' the shield. However, it must be
        ;     traveling towards the face of the shield to be blocked. Otherwise,
        ;     the player will be harmed.
        ; s - If set, play the 'enemy taking damage' sound effect. Otherwise,
        ;     play the basic 'sprite getting hit' sound effect (which will play
        ;     for some enemies in spite of the fact that they are still taking
        ;     damage.)
        ; p - The prize pack pool to pick from upon death (See PrizePackIndex
        ;     for more dteails).

    ; Ancillae Vars:
    ; "Ancilla" or "Ancillae" are supporting sprite objects that are
    ; spawned at runtime usually to draw a special effect. They have their own
    ; ecosystem of variables and run functions that are not shared with sprites.
    
    ; $0BF0[0x0A] - (Ancilla)
    .AncMiscM: skip $0A
        ; A misc variable used by ancillae.

    ; $0BFA[0x0A] - (Ancilla)
    .AncLowYCoord: skip $0A
        ; The ancilla Y coordinate low byte.

    ; $0C04[0x0A] - (Ancilla)
    .AncLowXCoord: skip $0A
        ; The ancilla X coordinate low byte.

    ; $0C0E[0x0A] - (Ancilla)
    .AncHighYCoord: skip $0A
        ; The ancilla Y coordinate high byte.

    ; $0C18[0x0A] - (Ancilla)
    .AncHighXCoord: skip $0A
        ; The ancilla X coordinate high bytes.

    ; $0C22[0x0A] - (Ancilla)
    .AncYVelocity: skip $0A
        ; The ancilla Y velocity.

    ; $0C2C[0x0A] - (Ancilla)
    .AncXVelocity: skip $0A
        ; The ancilla X velocity.

    ; $0C36[0x0A] - (Ancilla)
    .AncYSubVelocity: skip $0A
        ; The ancilla subpixel Y velocity.

    ; $0C40[0x0A] - (Ancilla)
    .AncXSubVelocity: skip $0A
        ; The ancilla subpixel X velocity.

    ; $0C4A[0x0A] - (Ancilla)
    .AncID: skip $0A
        ; The type ID for ancillae.
        ; 0x00 - Nothing: An indicator that no ancilla is currently active in 
        ;        this slot.
        ; 0x01 - Somarian Blast: Results from splitting a Somarian block, both
        ;        the pieces of somarian block splitting and the fireballs.
        ; 0x02 - Fire Rod flame (both flying and after hitting something).
        ; 0x03 - Unused: Instantiating one of these creates an object that does
        ;        nothing.
        ; 0x04 - Beam Hit: Master sword beam or Somarian Blast dispersing after
        ;        hitting something.
        ; 0x05 - Boomerang: The blue or red boomerang item.
        ; 0x06 - Wall Hit: Spark-like effect that occurs when you hit a wall with
        ;        a boomerang or hookshot.
        ; 0x07 - Bomb: Normal blue bombs laid by the player.
        ; 0x08 - Door Debris: Rock fall effect from bombing a cracked cave or
        ;        dungeon wall.
        ; 0x09 - Flying Arrow: Fired from the player's bow. (The arrow that 
        ;        enemies can fire is sprite 0x1B)
        ; 0x0A - Halted Arrow: A player's arrow that is stuck in something (wall 
        ;        or sprite)
        ; 0x0B - Ice Rod Shot: The beam that comes out when using the Ice Rod.
        ; 0x0C - Master Sword Beam: The spinning sparkles that shoot out from the
        ;        master sword when while at full health.
        ; 0x0D - Sword Full Charge Sparkles: The sparkles that briefly appear at
        ;        the tip of the player's sword when the spin attack is fully 
        ;        charged up and the player continues to hold the sword out.
        ; 0x0E - An unimplemented object type that points to the same location as
        ;        the blast wall.
        ; 0x0F - An unimplemented object type that points to the same location as
        ;        the blast wall.
        ; 0x10 - An unimplemented object type that points to the same location as
        ;        the blast wall.
        ; 0x11 - Ice Shot Spread: Ice shot dispersing after hitting something.
        ; 0x12 - An unimplemented object type that points to the same location as
        ;        the blast wall.
        ; 0x13 - Ice Shot Sparkle: The only actually visible parts of the ice
        ;        shot.
        ; 0x14 - An unimplemented object type that points to some random data.
        ;        Crashes the game.
        ; 0x15 - Jump Splash: Splash from the player jumping into or out of deep
        ;        water.
        ; 0x16 - Hit Stars: The little star that appears when hitting the ground
        ;        with the hammer or from hitting hard ground with the shovel.
        ; 0x17 - Dirt: Dirt from digging a hole with the shovel.
        ; 0x18 - The Ether Effect: The Ether medallion animation, spinning blue
        ;        orbs.
        ; 0x19 - The Bombos Effect: The Bombos medallion animation, bomb 
        ;        explosions everywhere.
        ; 0x1A - Precursor to torch flame / Magic powder ; TODO: Investigate.
        ; 0x1B - Sword Wall Spark: Sparks from tapping a wall with your sword.
        ; 0x1C - The Quake Effect: The Quake medallion animation, purple lighting
        ;        crawling on the ground.
        ; 0x1D - Dash Tremor: Jarring effect from hitting a wall while dashing.
        ;        TODO: Screen shaking?
        ; 0x1E - Pegasus Boots Dust: Dust trail behind the player while dashing.
        ; 0x1F - Hookshot: The hookshot item.
        ; 0x20 - The Player's Bed Spread: The blanket on top of the player at the
        ;        beginning of the game.
        ; 0x21 - The Player's Zzzzs: The Zs that appear above the player while
        ;        the player is sleeping at the benginning of the game.
        ; 0x22 - Received Item: The item that rises into the air after collecting
        ;        it from a chest, from a wish pond fairy, or from picking it up 
        ;        off the ground.
        ; 0x23 - Transformation Poof: The could of smoke that appears over the
        ;        player while transforming to or from the bunny or using the
        ;        cape. 
        ; 0x24 - Gravestone: The moving gravestone after being pushed/dashed into.
        ; 0x25 - An unimplemented object type that points to some random data.
        ;        Crashes the game.
        ; 0x26 - Sword Swing Sparkle: Sparkles when swinging lvl 2 or higher
        ;        sword.
        ; 0x27 - The Travel Bird: The bird that comes when called by the flute.
        ; 0x28 - Wish Pond Item: The item that you throw into magic fairy ponds.
        ; 0x29 - Dropped Item: Pendants, crystals, and medallions dropped on the
        ;        ground to be picked up by the player.
        ; 0x2A - Initial Spin Sparkle: Start of spin attack sparkle.
        ; 0x2B - Spin Sparkle: During Spin attack sparkles.
        ; 0x2C - Somaria Block: The block that spawns from the Cane of Somaria.
        ; 0x2D - Somaria Block Fizze: TODO: Investigate.
        ; 0x2E - Somaria Block Divide: TODO: Investigate.
        ; 0x2F - Lamp flame: The flame that is spawned when using the lamp.
        ; 0x30 - Initial Cane Spark: Initial spark for the Cane of Byrna
        ;        activating.
        ; 0x31 - Cane Spinning Sparkle: The sparkle that circles the player after
        ;        activating the Cane of Byrna.
        ; 0x32 - Blast Wall Fireball: Flame blob, used wall explosions.
        ;        TODO: Confirm exactly what this is.
        ; 0x33 - Blast Wall Explosions: Series of explosions from blowing up 
        ;        blast wall (after pulling a switch).
        ; 0x34 - Skull Woods Fire: Burning effect used to open up the entrance to
        ;        skull woods.
        ; 0x35 - Master Sword Ceremony: TODO: not sure if it's the whole thing
        ;        or a part of it.
        ; 0x36 - Digging Flute: The flute that pops out of the ground in the 
        ;        haunted grove after digging it up.
        ; 0x37 - Weathervane Explosion: The explosion that occurs at the 
        ;        weathervane when waking up the travel bird.
        ; 0x38 - Travel Bird Intro: The bird that flaps around for a bit after
        ;        waking it up at the weathervane.
        ; 0x39 - Somarian Platform Poof: The Cane of Somaria poof which creates
        ;        the somarian platforms (sprite 0xED).
        ; 0x3A - Super Bomb Explosion: The resulting explosion from a super bomb.
        ; 0x3B - Victory Sparkle: TODO: Investigate when this is used.
        ; 0x3C - Sword Charge Sparkle: The sparkle that briefly appears traveling
        ;        up the player's sword while their spin attack charges up.
        ; 0x3D - Object Splash: The splash effect when things fall into the water.
        ; 0x3E - Rising Crystal: The rising crystal effect tha then transitions
        ;        into 3D crystal.
        ; 0x3F - Bush Poof: The disintegrating bush poof (due to magic powder).
        ;        TODO: Investigate what the magic powder comment means.
        ; 0x40 - Dwarf Poof: The poof cloud that appears when the dwarf
        ;        transforms back into a dwarf from a frog.
        ; 0x41 - Waterfall Splash: The water splash when going under the
        ;        waterfall of wishing entrance and in the Swamp Palace
        ;        waterfall doors.
        ; 0x42 - Happiness Pond Rupees: The rupees that you throw in to the Pond
        ;        of Happiness.
        ; 0x43 - Break Tower Seal: The Ganon's tower seal being broken. (not 
        ;        opened up though!) TODO: Wtf does that comment mean.

    ; $0C54[0x0A] - (Ancilla)
    .AncMiscN: skip $0A
        ; A misc variable used by ancillae. Often used as an AI state indicator,
        ; a sub type indicator, a timer, etc.

    ; $0C5E[0x0A] - (Ancilla)
    .AncMiscO: skip $0A
        ; A misc variable used by ancillae. Often contains an item index to give 
        ; to the player. e.g. 0x38 for the pendant of power. Also tracks current
        ; hookshot extension and item receipt ID.

    ; $0C68[0x0A] - (Ancilla)
    .AncMiscTimer: skip $0A
        ; An autodecrementing timer that any ancilla can make use of. Its value
        ; decrements by one each frame. It halts at the value zero, but will 
        ; resume decrementing if a nonzero value is written to it on subsequent
        ; frames. 

    ; $0C72[0x0A] - (Ancilla)
    .AncDir: skip $0A
        ; The current direction the ancilla is facing/moving.

    ; $0C7C[0x0A] - (Ancilla)
    .AncLayer: skip $0A
        ; The current layer the ancilla is on (BG1 or BG2).

    ; $0C86[0x0A] - (Ancilla)
    .AncOAMRegion: skip $0A
        ; Starting offset into OAM buffer for ancillae. The value written here 
        ; does not actually appear to be used anywhere. TODO: Verify.

    ; $0C90[0x0A] - (Ancilla)
    .AncOAMCount: skip $0A
        ; The number of OAM tiles the ancilla uses *4.

    ; $0C9A[0x10] - (Sprite, Overworld, Dungeon)
    .SprAreaOrRoom: skip $10
        ; The dungeon room or overworld area number that a sprite has been loaded
        ; into. (If in a dungeon, only contains the lower byte).

    ; $0CAA[0x10] - (Sprite)
    .SprSetting3: skip $10
        ; This array contains various settings for active sprites that in general
        ; have something to do with collision.
        ; abcd efgh
        ; a - If set, the sprite will not despawn when off screen.
        ; b - If set, sprites that can self terminate when off screen will skip a
        ;     check that prevents sprites from self terminating when indoors. In 
        ;     effect, this means the sprite will always self terminate 
        ;     reguardless if in a dungeon or not. See Sprite_SelfTerminate for
        ;     more details.
        ; c - Here is the original MoN comment that, as far as I can tell, is
        ;     correct:
        ;     While this is set and unset in a lot of places for various sprites,
        ;     its status doesn't appear to ever be checked or read. Based on the
        ;     pattern of its usage the best deduction I can make is that this was
        ;     a flag intended to signal that a sprite is an interactive object 
        ;     that the player can push against, pull on, or otherwise exerts a 
        ;     physical presence. In general, it might have indicated some kind 
        ;     of A button (action button) affinity for the sprite, but I think 
        ;     this is merely informative rather than something relevant to
        ;     gameplay.
        ; d - If set, the sprite will "deflect" certain ancillae attacks if they
        ;     hit the "front" of the sprite. The ancillae attacks inclue: the Ice
        ;     Rod shot, the Somarian missile, the boomerang, the hookshot, the
        ;     Master Sword beam, and arrows. If bit 1 is also set, frontal arrows
        ;     will instead disappear harmlessly. No sprites have this bit set
        ;     in the vanila ROM data, but it is functional. TODO: Verify.
        ; e - If set, makes the sprite use a simplified tile collision routine 
        ;     that cuases the sprite to have less tile interactions. This is 
        ;     often used for projectiles. TODO: Document the exact differences.
        ; f - If set, makes sprite impervious to sword and hammer type attacks 
        ;     and instead will apply recoil to the player and spawn a repulse
        ;     spark.
        ; g - Has several purposes that depend on the sprite and other settings.
        ;     Functions include:
        ;          If set, makes sprites ignore layer checks when checking
        ;          collisions with various types of ancillae.
        ;          If set, makes the sprite "draggable" by the hookshot.
        ;          If set, the sprite will not be killed while a boss is
        ;          currently dying.
        ;          If set, will cause a halted arrow that hits the sprite to
        ;          dissapear.
        ;          If set, the sprite will not be affected by dashing rumble 
        ;          effects caused by a dash bonk or the Quake Medallion.
        ;          If set, makes the sprite be able to be picked up by the
        ;          boomerang.
        ; h - TODO: I can't see any direct references to this bit but both Zarby 
        ;     and Kan's notes claim something so I'll have to come back to this.
        ;     No perma-death in dungeons according to Zarby.
        ;     Handles behavior with previous deaths flagged in $7FDF80
        ;     (0: default | 1: ignore) according to Kan.

    ; $0CBA[0x10] - (Sprite)
    .SprDropItem:
        ; This controlls a few special cases where a sprite will drop certain 
        ; items. There is also a case where the Running Man will use this as
        ; a timer.
        ; 0x00 - Nothing happens.
        ; 0x01 - Leaves a normal key.
        ; 0x01 - Leaves a big key.
        ; 0x03 - Leaves a single green rupee.
        ; Anything else - A big key.

    ; $0CCA[0x08] - (Overworld, Overlord)
    .OverlordArea: skip $08
        ; The overworld area that the overlord was loaded into.

    ; $0CD2[0x10] - (Sprite)
    .SprSetting4: skip $10
        ; This array contain various settings for active sprites including the
        ; bump damage class of the sprite.
        ; rbia dddd
        ; r - If set, the sprite will not check collision while in a state of
        ;     recoil.
        ; b - If set, the sprite can be attacked by a good bee.
        ; i - If set, will make the sprite immune to the effects of the magic
        ;     powder.
        ; a - If set, this will allow the sprite to stay alive when a boss spawns.
        ; d - The bump damage class the sprite can inflict on the player.
        ;     The classes are read from a table at Bump_Damage_Table in bank 0x06.
        ;     Each table entry has 3 values, for green, blue, and red mails.
        ;     class     g      b      r
        ;     0x00 | 0x02 | 0x01 | 0x01
        ;     0x01 | 0x04 | 0x04 | 0x04
        ;     0x02 | 0x00 | 0x00 | 0x00
        ;     0x03 | 0x08 | 0x04 | 0x02
        ;     0x04 | 0x08 | 0x08 | 0x08
        ;     0x05 | 0x10 | 0x08 | 0x04
        ;     0x06 | 0x20 | 0x10 | 0x08
        ;     0x07 | 0x20 | 0x18 | 0x10
        ;     0x08 | 0x18 | 0x10 | 0x08
        ;     0x09 | 0x40 | 0x30 | 0x18

    ; $0CE2[0x10] - (Sprite)
    .SprAppliedDamage: skip $10
        ; When a sprite is hit, this is written to with the amount of damage to
        ; subtract from the sprite's HP. Certain values also have other effects,
        ; such as inserting 0xFF stuns the sprite like the hookshot or boomerang.
        ; 0x00 through 0xF8 - Normal damage.
        ; These are the values that can appear in vanilla but all just do that
        ; amount of damage to the sprite:
        ;      0x00
        ;      0x01
        ;      0x02
        ;      0x04
        ;      0x08
        ;      0x10
        ;      0x18
        ;      0x20
        ;      0x40
        ;      0x64
        ; 0xF9 - The target becomes a fairy (Magic Powder).
        ; 0xFA - The target becomes a blob (Magic Powder).
        ; 0xFB - The target is stunned for 0x20 frames (Hookshot/boomerang).
        ; 0xFC - The target is stunned for 0x80 frames (Hookshot/boomerang).
        ; 0xFD - The target is incinerated (Fire Rod effect).
        ; 0xFE - The target becomes frozen (Ice Rod effect).
        ; 0xFF - The target is stunned for 0xFF frames (Hookshot/boomerang).

    ; $0CF2[0x01] - (Sprite)
    .SprDamageType: skip $01
        ; The sprite damage type determiner. The type of damage (sword damage,
        ; arrow damage, fire/ice rod damage, etc.) an ancillae and the player's
        ; sword can do to a sprite. In other words, this selects a row found at
        ; DamageSubclassValue whos value is then written to SprAppliedDamage.

    ; $0CF3[0x01] - (Junk, ZScream)
    .Junk_0CF3: skip $01
        ; Set to zero but never actually read. TODO: Maybe not? A comment in bank
        ; 0x06 seems to suggest otherwise.
        ; Repurposed by ZS. TransGFXModuleFrame - Used to as a counter to spread
        ; out GFX transfers between multiple frames.

    ; $0CF4[0x01] - (Overlord)
    .TriggerTrap: skip $01
        ; If non-zero, this activates the bomb or snake trap overlords. This is
        ; only ever set by pull switch sprites.

    ; $0CF5[0x02] - (Dungeon Map, High Junk)
    .DunMapYOffset: skip $02
        ; The Y offset for drawing the dungeon map squares. The high byte is
        ; written to but never read.

    ; $0CF7[0x01] - (Overworld)
    .OWBushRandom: skip $01
        ; The randomness accumulator for bush prizes on the overworld. When a 
        ; bush is lifted up on the overworld, there is a chance that a item
        ; prize will spawn when there isn't one placed manually or a different
        ; item than what was intened will spawn. This is used to keep track of
        ; that randomness like $0FA1. See Overworld_SubstituteAlternateSecret in
        ; bank 0x1A for more details.

    ; $0CF8[0x01] - (SFX)
    .SFXTempStereoBuffer: skip $01
        ; This is used as a temporary variable when playing a sound with a stereo
        ; effect. The sound is stored here while the game is figuring out where
        ; where the player is relative to the entity that played the sound.

    ; $0CF9[0x01] - (Sprite, Item)
    .ItemDropLuck: skip $01
        ; Item drop luck. This is the luck that is determined by the Pond of
        ; Wishing in the Light World. Good and bad item drop luck status only
        ; lasts for 0x0A kills before being reset to normal luck.
        ; 0 - Normal luck - Item drops are random.
        ; 1 - Good luck   - Item drops are guaranteed.
        ; 2 - Bad luck    - Items drops are disabled completely.

    ; $0CFA[0x01] - (Sprite, Item)
    .LuckKillCount: skip $01
        ; Luck Kill Counter. When this reaches 0x0A, the player's luck status 
        ; will revert to normal. That goes for bad and good types of luck.

    ; $0CFB[0x01] - (Player, Sprite)
    .PlayerKillCount: skip $01
        ; Number of sprites that the player has killed. Overflows back to
        ; 0 when 0x0100 kills are reached. The only other way that this can
        ; be reset is by the PullForRupees sprite when you pull on it.
        ; Also, that sprite is the only entity in the game that even
        ; looks at this variable.

    ; $0CFC[0x01] - (Player, Sprite)
    .PlayerHitCount: skip $01
        ; Number of times the player has been hurt by sprites (So for example,
        ; pits do not count.) This is only reset to zero by the PullForRupees 
        ; sprite when you pull on it and is only used to determine which type of 
        ; rupee to give you after pulling.

    ; $0CFD[0x01] - (Player)
    .RupeeSoundTimer: skip $01
        ; A timer used to delay the rupee sound effect while the rupee refilling
        ; logic is running.

    ; $0CFE[0x01] - (Sprite, High Junk)
    .SprFrozenPal: skip $02
        ; A value that when non zero, overrides the palette of a sprite to use
        ; palette 2. This is used when a sprite is frozen to give it the icey
        ; blue colors. The high byte is always 0 and is expected to be 0.

    ; ===========================================================================
    ; Page 0x0D, 0x0E, 0x0F
    ; ===========================================================================

    ; $0D00[0x10] - (Sprite)
    .SprLowYPos: skip $10
        ; The lower byte of a sprite's Y coordinate. This is controlled by sprite
        ; helper functions.

    ; $0D10[0x10] - (Sprite)
    .SprLowXPos: skip $10
        ; The lower byte of a sprite's X coordinate. This is controlled by sprite
        ; helper functions.

    ; $0D20[0x10] - (Sprite)
    .SprHighYPos: skip $10
        ; The high byte of a sprite's Y coordinate. This is controlled by sprite
        ; helper functions.

    ; $0D30[0x10] - (Sprite)
    .SprHighXPos: skip $10
        ; The high byte of a sprite's X coordinate. This is controlled by sprite
        ; helper functions.

    ; $0D40[0x10] - (Sprite)
    .SprYVel: skip $10
        ; The sprite's Y velocity. This is controlled by the sprite logic and
        ; some helper functions.

    ; $0D50[0x10] - (Sprite)
    .SprXVel: skip $10
        ; The sprite's X velocity. This is controlled by the sprite logic and
        ; some helper functions.

    ; $0D60[0x10] - (Sprite)
    .SprYDerivativeVel: skip $10
        ; The sprite's Y "second derivative" velocity. This is used to give a
        ; sprite's travel path a more rounded shape such as when slipping on
        ; ice. This is controlled by sprite logic.

    ; $0D70[0x10] - (Sprite)
    .SprXDerivativeVel: skip $10
        ; The sprite's X "second derivative" velocity. This is used to give a
        ; sprite's travel path a more rounded shape such as when slipping on
        ; ice. This is controlled by sprite logic.

    ; $0D80[0x10] - (Sprite)
    .SprAIState: skip $10
        ; This is used as the sprite AI state index. Each sprite has its own set
        ; of values that it uses to determine what the sprite should do and its
        ; own logic to decide which state to go to and when. For example, here
        ; are the values for the Raven sprite:
        ; 0x00 - The starting state, waiting for the player to approach
        ; 0x01 - The Raven has spotted the player and is now ascending to attack
        ; 0x02 - The Raven has finished ascending, and is now attacking by flying
        ;        twords the player
        ; 0x03 - The timer that controls how long the Raven should be attacking
        ;        has ran out and now it has decided to flee by flying away from
        ;        the player

    ; $0D90[0x10] - (Sprite)
    .SprFrame: skip $10
        ; In some sprites, this is used as a draw frame index but also has many
        ; other misc uses. TODO: Document some uses.

    ; $0DA0[0x10] - (Sprite)
    .SprMiscA: skip $10
        ; A misc variable used by sprites. TODO: Document some uses.

    ; $0DB0[0x10] - (Sprite)
    .SprMiscB: skip $10
        ; A misc variable used by sprites. Some uses include:
        ; The Beamos laser subsprite control.
        ; The stage index for helmasaur king.

    ; $0DC0[0x10] - (Sprite)
    .SprGFX: skip $10
        ; Used by sprites to determine which graphics to use. This is controlled
        ; by the sprite logic. TODO: Maybe this should be called SprFrame isntead
        ; of $0D90.

    ; $0DD0[0x10] - (Sprite)
    .SprState: skip $10
        ; The general state of the sprite. This is an index used to determine how
        ; the sprite engine should handle this sprite. "Normal" sprite code is
        ; generally only run when the sprite is in 0x09 "active" mode. This is
        ; controlled by sprite helper functions and sprite engine code.
        ; 0x00 - The sprite is dead, totally inactive, no sprite code is run.
        ; 0x01 - The sprite is falling into a pit with generic animation.
        ; 0x02 - The sprite transforms into a puff of smoke, often producing an
        ;        item.
        ; 0x03 - The sprite is falling into deep water.
        ; 0x04 - The death mode for bosses (lots of explosions).
        ; 0x05 - The sprite is falling into a pit that has a special animation
        ;        (like the normal soldiers).
        ; 0x06 - The death mode for normal creature sprites.
        ; 0x07 - The spite in burning mode (when hit by the fire rod).
        ; 0x08 - The sprite is being spawned at load time. A prep routine will
        ;        be run for one frame, and then move on to the active state 
        ;        (0x09) the very next frame.
        ; 0x09 - The sprite is in the normal, active mode. This is where the 
        ;        sprite runs its own AI code.
        ; 0x0A - The sprite is being carried by the player.
        ; 0x0B - The sprite is frozen and/or stunned.

    ; $0DE0[0x10] - (Sprite)
    .SprMiscC: skip $10
        ; A misc variable used by sprites. Generally used as a direction 
        ; indicator. Some uses include:
        ; A position counter for the statue sentry? TODO: Verify.
        ; Seems that some sprites use this as an indicator for cardinal
        ; direction? (Octorocks, for example). This is controlled by sprite
        ; helper functions.
        ; 0x00 - up
        ; 0x01 - down
        ; 0x02 - left
        ; 0x03 - right
        ; Some sprites, like the Desert Barrier, have this reversed:
        ; 0x00 - right
        ; 0x01 - left
        ; 0x02 - down
        ; 0x03 - up
        ; The Giant Moldorm uses this one somewhat more like the expanded
        ; cardinal directions. Each state corresponds to an angular step of
        ; 22.5 degrees.
        ; 0x00 - East
        ; 0x01 - East-Southeast
        ; 0x02 - South East
        ; 0x03 - South-Southeast
        ; 0x04 - South
        ; 0x05 - South-Southwest
        ; 0x06 - South West
        ; 0x07 - West-Southwest
        ; 0x08 - West
        ; 0x09 - West-Northwest
        ; 0x0A - North West
        ; 0x0B - North-Northwest
        ; 0x0C - North
        ; 0x0D - North-Northeast
        ; 0x0E - Northeast
        ; 0x0F - East-Northeast
        ;                 C               
        ;           B     |     D         
        ;     A           |          E  
        ;                 |                
        ;  9              |             F
        ;                 |                
        ;                 |                
        ; 8 --------------+-------------- 0
        ;                 |                
        ;                 |                
        ;  7              |             1  
        ;                 |                
        ;       6         |         2      
        ;            5    |    3           
        ;                 4    
        ; Distances are of course rough, and relative, as this is text, and the
        ; relative distances may appear differently on various displays and 
        ; editors. The Statue Sentry sprite has an even more finely grained 
        ; direction system that uses this same variable as its indicator. It has 
        ; 0x40 states, where each states corresponds to an angular step of 5.625 
        ; degrees. However, its orientation is different in that the step values 
        ; increase as the eye rotates counter-clockwise, unlike the Giant 
        ; Moldorm's rotation scheme. The starting position of 0 is located 
        ; directly to the left, with 0x10 being south, 0x20 east, and 0x30 north.
        ; The Spark sprite has two sets of 4 cardinal direction states. The
        ; first set is for clockwise oriented adhesion to wall surfaces as is
        ; travels, and the other set (0x04 to 0x07) indicates adhesion but in
        ; the counterclockwise attitude.

    ; $0DF0[0x10] - (Sprite)
    .SprTimerA: skip $10
        ; The main delay timer used by sprites. Usually used to time intervals 
        ; between state transitions, also for certain time sensitive events but
        ; can be used for anything. The timer is auto decremented by the sprite
        ; engine.

    ; $0E00[0x10] - (Sprite)
    .SprTimerB: skip $10
        ; An auxiliary Timer for sprites. Usually used to time intervals 
        ; between state transitions, also for certain time sensitive events but
        ; can be used for anything. The timer is auto decremented by the sprite
        ; engine.

    ; $0E10[0x10] - (Sprite)
    .SprTimerC: skip $10
        ; An auxiliary Timer for sprites. Usually used to time intervals 
        ; between state transitions, also for certain time sensitive events but
        ; can be used for anything. The timer is auto decremented by the sprite
        ; engine.

    ; $0E20[0x10] - (Sprite)
    .SprType: skip $10
        ; The sprite type index. This is what the sprite engine uses to determine
        ; what code to run for each sprite. This corrisponds to the sprite values
        ; seen in ZS. For sprite overlords, see $0B00[0x08].
        ; 0x00 - Raven
        ; 0x01 - Vulture
        ; 0x02 - Flying Stalfos Head
        ; 0x03 - Invalid pointer, will cause a crash TODO: See what ZS calls this.
        ; 0x04 - Good Switch being pulled
        ; 0x05 - Some other sort of switch being pulled, but from above? TODO:
        ; 0x06 - Bad Switch
        ; 0x07 - Switch again (facing up) TODO: Bad or good?
        ; 0x08 - Octorock
        ; 0x09 - Giant Moldorm Boss
        ; 0x0A - Four-Way Directional Octorock
        ; 0x0B - Cuccos / Cuccos Transformed into Lady
        ; 0x0C - Octorock TODO: There are 2 normal octorocs?
        ; 0x0D - Normal Buzzblob / Morphed Buzzblob
        ; 0x0E - Plants with big mouths TODO: Snap Dragon?
        ; 0x0F - Octoballoon
        ; 0x10 - Octospawn
        ; 0x11 - Hinox
        ; 0x12 - Moblin
        ; 0x13 - Helmasaur
        ; 0x14 - Thieves' Town Grate
        ; 0x15 - AntiFairy
        ; 0x16 - Sahashrala / Aginah
        ; 0x17 - Rupee Crab under bush / rock TODO: possible other name: hoarder?
        ; 0x18 - Moldorm
        ; 0x19 - Poe
        ; 0x1A - Dwarf, Mallet, and the shrapnel from it hitting the anvil
        ; 0x1B - Enemy Arrow / Enemy Spear
        ; 0x1C - Moveable Statue
        ; 0x1D - The Bird Weathervane
        ; 0x1E - Crystal Switch
        ; 0x1F - Sick Bug Catching Kid
        ; 0x20 - Sluggula
        ; 0x21 - Push Switch (like in Swamp Palace)
        ; 0x22 - Darkworld Snakebasket
        ; 0x23 - Red Bari / Small Red Bari
        ; 0x24 - Blue Bari
        ; 0x25 - Tree you can talk to? TODO: Verify
        ; 0x26 - Hardhat Beetle TODO: Red/blue variants?
        ; 0x27 - Dead Rock
        ; 0x28 - Storytellers NPC
        ; 0x29 - Blind Hideout Guy / Thief Hideout Guy / Flute Boy's Father
        ; 0x2A - Sweeping Lady
        ; 0x2B - Homeless guy under the bridge, smoke, and other effects like fire
        ; 0x2C - Lumberjack Bros.
        ; 0x2D - Telepathic stones? Looks like a prototype for a telepathic
        ;        interface using sprites instead of tiles. However, this one only
        ;        says one thing. TODO: debug sprite?
        ; 0x2E - Flute Boy and his musical notes
        ; 0x2F - Maze Game Lady
        ; 0x30 - Maze Game Guy
        ; 0x31 - Fortune Teller / Dwarf swordsmith TODO: how is this dwarf 
        ;        different from 0x1A?
        ; 0x32 - Quarreling brothers 
        ; 0x33 - Pull For Rupees Sprite
        ; 0x34 - Young Snitch Lady
        ; 0x35 - Innkeeper
        ; 0x36 - Witch
        ; 0x37 - Waterfall TODO: The walking under the waterfall particles?
        ; 0x38 - Arrow Target Trigger (e.g. Statue with big eye in Dark Palace)
        ; 0x39 - Gerudo Chest Man
        ; 0x3A - Magic Powder Bat / The Lightning Bolt the bat hurls at you
        ; 0x3B - Dash Item (such as Book of Mudora, keys)
        ; 0x3C - Trough Boy
        ; 0x3D - Older Snitch Lady (Signs?) (Chicken lady also showed up)
        ;        TODO: Investigate
        ; 0x3E - Rock Rupee Crabs TODO: different from 0x17?
        ; 0x3F - Tutorial Soldier (from beginning of game)
        ; 0x40 - Magic Barrier (blocking the door to Agahnim's Tower)
        ; 0x41 - Green Soldier
        ; 0x42 - Blue Soldier
        ; 0x43 - Red Spear Soldier
        ; 0x44 - Crazy Blue Killer Soldier TODO: what?
        ; 0x45 - Crazy Red Spear Soldier / Green soldier that the snitches call
        ;        in the village)
        ; 0x46 - Blue Archer Soldier
        ; 0x47 - Green Bush Archer Soldier
        ; 0x48 - Red Javelin Trooper
        ; 0x49 - Red Bush Javelin Soldier
        ; 0x4A - Red Bomb Soldier
        ; 0x4B - Weak Green Soldier (the tall soldiers who can't see the palyer)
        ; 0x4C - Geldman
        ; 0x4D - Flailing Bunnies on the ground TODO: what?
        ; 0x4E - Snakebasket TODO: what?
        ; 0x4F - Blobs? TODO: Zols?
        ; 0x50 - Metal Balls (in Eastern Palace)
        ; 0x51 - Armos TODO: The boss one? or the regular ones?
        ; 0x52 - Zora King
        ; 0x53 - Armos Knight Boss
        ; 0x54 - Lanmolas boss
        ; 0x55 - Zora / Fireballs / Blue Agahnim Fireballs
        ; 0x57 - Desert Palace Barriers
        ; 0x58 - Crab TODO: what?
        ; 0x59 - Lost Woods Bird
        ; 0x5A - Lost Woods Squirrel
        ; 0x5B - Spark (clockwise on convex) TODO: what?
        ; 0x5C - Spark (counterclockwise on convex) TODO: what?
        ; 0x5D - Roller (vertical moving) TODO: investigate these
        ; 0x5E - Roller (vertical moving)
        ; 0x5F - Roller (???)
        ; 0x60 - Roller (horizontal moving)
        ; 0x61 - Beamos
        ; 0x62 - Master Sword Ceremony Parts
        ; 0x63 - Sand Lion Pit
        ; 0x64 - Sand Lion
        ; 0x65 - Shooting Gallery Guy
        ; 0x66 - Moving Cannon Ball Shooters TODO: Investigate differences
        ; 0x67 - Moving Cannon Ball Shooters
        ; 0x68 - Moving Cannon Ball Shooters
        ; 0x69 - Moving Cannon Ball Shooters 
        ; 0x6A - Ball N' Chain Soldier
        ; 0x6B - Unused Cannon Ball Soldier
        ; 0x6C - Magic Mirror Warp Vortex
        ; 0x6D - Rat / Bazu
        ; 0x6E - Rope / Skullrope
        ; 0x6F - Keese
        ; 0x70 - Helmasaur King Boss Splitting Fireballs
        ; 0x71 - Leever
        ; 0x72 - Wishing Ponds
        ; 0x73 - Link's Uncle / The Sanctuary Priest / Sanctuary Barrier
        ; 0x74 - Red Hat Boy who runs from you TODO: Runner?
        ; 0x75 - Bottle Vendor
        ; 0x76 - Princess Zelda
        ; 0x77 - Also AntiFairy (seems like a different variety)
        ;        TODO: invetigate differences
        ; 0x78 - Sahasrahlah's Wife
        ; 0x79 - Good Bee / Normal Bee
        ; 0x7A - Agahnim
        ; 0x7B - Agahnim's Power Tennis Energy Balls
        ; 0x7C - Green Stalfos
        ; 0x7D - 32*32 Pixel Yellow Spike Traps TODO: what?
        ; 0x7E - Swinging Fireball Chains TODO: investigate differences
        ; 0x7F - Swinging Fireball Chains
        ; 0x80 - Wandering Fireball Chains TODO: Fire snake?
        ; 0x81 - Waterhoppers
        ; 0x82 - Swirling AntiFairies
        ; 0x83 - Greene Eyegore
        ; 0x84 - Red Eyegore
        ; 0x85 - Yellow Stalfos
        ; 0x86 - Kodondo
        ; 0x87 - Flames TODO: Kodondo Flames?
        ; 0x88 - Mothula Boss
        ; 0x89 - Mothula's beam
        ; 0x8A - Moving Spike Block
        ; 0x8B - Gibdo
        ; 0x8C - Arghuss Boss
        ; 0x8D - Arghuss spawn
        ; 0x8E - Chair Turtles you kill with hammers TODO: Find actual name.
        ; 0x8F - Blobs / Crazy Blobs via Magic powder or Quake Medallion TODO: Zols?
        ; 0x90 - Grabber things? TODO: What? Wall master?
        ; 0x91 - Stalfos Knight
        ; 0x92 - Helmasaur King Boss
        ; 0x93 - Bungie / Red Orb? (according to HM) TODO: What?
        ; 0x94 - Pirogusu / Flying Tiles
        ; 0x95 - Eye laser TODO: investigae differences
        ; 0x96 - Eye laser
        ; 0x97 - Eye laser
        ; 0x98 - Eye laser
        ; 0x99 - Pengator
        ; 0x9A - Kyameron
        ; 0x9B - Wizzrobes
        ; 0x9C - Black sperm looking things TODO: Find actual name and differences
        ; 0x9D - Black sperm looking things
        ; 0x9E - Flute Boy Ostrich
        ; 0x9F - Flute Boyv Rabbit
        ; 0xA0 - Flute Boy Birds
        ; 0xA1 - Freezor
        ; 0xA2 - Kholdstare Boss
        ; 0xA3 - Another part of Kholdstare TODO: Investigate
        ; 0xA4 - Ice balls (that fall during Kholdstare Boss)
        ; 0xA5 - Blue Zazak / Fireballs Projectile
        ; 0xA6 - Red Zazak
        ; 0xA7 - Red Stalfos Skeleton
        ; 0xA8 - Bomber Flying Creatures from Darkworld TODO: Find names and 
        ; 0xA9 - Bomber Flying Creatures from Darkworld       differences
        ; 0xAA - Like Like
        ; 0xAB - Crystals Maiden
        ; 0xAC - Apples
        ; 0xAD - Old Mountain Man
        ; 0xAE - Down Transport Pipe
        ; 0xAF - Up Transport Pipe
        ; 0xB0 - Right Transport Pipe
        ; 0xB1 - Left Transport Pipe
        ; 0xB2 - Good bee again? (Perhaps the good bee is different after being
        ;        released.... It would make sense, actually) TODO: Investigate
        ; 0xB3 - Hylian Inscription Sprite
        ; 0xB4 - Thief's Chest
        ; 0xB5 - Bomb Salesman
        ; 0xB6 - Kiki the monkey? TODO: Verify
        ; 0xB7 - Blind Maiden
        ; 0xB8 - Monologue Testing Sprite (Unused Debug Sprite)
        ; 0xB9 - Feuding Friends on Death Mountain
        ; 0xBA - Whirlpool
        ; 0xBB - Salesman / Chestgame Guy / 300 Rupee Giver Guy
        ; 0xBC - Drunk in the Inn
        ; 0xBD - Vitreous Boss
        ; 0xBE - Vitreous' Spawn
        ; 0xBF - Aghanim / Vitreous' Lightning Blast
        ; 0xC0 - Monster in Lake of Ill Omen / Thrown Quake Medallion Item
        ; 0xC1 - Chatty Agahnim
        ; 0xC2 - Boulders / Rocks from Lanmolas erupting from the ground
        ;        TODO: Mountain boulders?
        ; 0xC3 - Gibo (the red vulnerable part)
        ; 0xC4 - Thief
        ; 0xC5 - Evil Fireball Spitters (THE FACES!!!) TODO: Find actual name
        ; 0xC6 - Four Way Fireball Spitters (spit when you use your sword)
        ;        TODO: Find actual name
        ; 0xC7 - Hokbok
        ; 0xC8 - Big Healing Fairys / Fairy Dust
        ; 0xC9 - Ganon's Firebat (TODO: HM also says Tektite?)
        ; 0xCA - Chain Chomp
        ; 0xCB - Trinexx Boss
        ; 0xCC - Trinexx Fire Head TODO: Verify
        ; 0xCD - Trinexx Ice Head TODO: Verify
        ; 0xCE - Blind the Thief Boss
        ; 0xCF - Swamola
        ; 0xD0 - Lynel
        ; 0xD1 - Yellow Rabbit Transforming Beam
        ; 0xD2 - Flopping Fish
        ; 0xD3 - Stal Rocks
        ; 0xD4 - Landmines
        ; 0xD5 - Digging Game Guy
        ; 0xD6 - Ganon
        ; 0xD7 - Copy of Ganon, except invincible? TODO: Investigate
        ; 0xD8 - Heart
        ; 0xD9 - Green Rupee
        ; 0xDA - Blue Rupee
        ; 0xDB - Red Rupee
        ; 0xDC - Bomb Refill (1)
        ; 0xDD - Bomb Refill (4)
        ; 0xDE - Bomb Refill (8)
        ; 0xDF - Small Magic Refill
        ; 0xE0 - Full Magic Refill
        ; 0xE1 - Arrow Refill (5)
        ; 0xE2 - Arrow Refill (10)
        ; 0xE3 - Fairy
        ; 0xE4 - Key
        ; 0xE5 - Big Key
        ; 0xE6 - Shield Pickup (Fighter or Red Shield after being dropped by a
        ;        Pikit)
        ; 0xE7 - Mushroom
        ; 0xE8 - Fake Master Sword
        ; 0xE9 - Magic Shop Keeper / Shop Items / Shop Magic Powder
        ; 0xEA - Full Heart Container
        ; 0xEB - Quarter Heart Container
        ; 0xEC - Bushes
        ; 0xED - Cane of Somaria Platform
        ; 0xEE - Hyrule Castle Mantle
        ; 0xEF - Cane of Somaria Platform (same as 0xED but this index is not 
        ;        used) TODO: Investigate
        ; 0xF0 - Cane of Somaria Platform (same as 0xED but this index is not
        ;        used)
        ; 0xF1 - Cane of Somaria Platform (same as 0xED but this index is not
        ;        used)
        ; 0xF2 - Medallion Tablet

    ; $0E30[0x10] - (Sprite)
    .SprSubType: skip $10
        ; The Sub type designation. This is used to control sub behaviors or sub
        ; sprites that differ within the sprite code that is run based off of
        ; SprType. For example: 0x3D with a sub type of 0 will be the old snitch
        ; lady but 0x3D with a sub type of anything else will be the indoor 
        ; chicken lady. This variable also has a variety of other uses.
        ; The sub type is formed as follows: Take bits 5 and 6 from the sprite's 
        ; Y coordinate byte and shift right twice. Then take bits 5, 6, and 7 
        ; from the X coordinate byte and shift right 5 times. This produces 
        ; 000yyxxx. The bottom three bits cannot all be set at the same time or 
        ; else we'll have an overlord instead. So if that wasn't the case we'd 
        ; have 32 possible subtypes, but in lieu of the extra rule, 7, 15, 23, 
        ; and 31 cannot be used. A safe way to use this would be to just not use 
        ; the bottom bit. (allows 16 subtypes)
        ; xxxyysss
        ; TODO: Debug through all of this to see how it works. Because this
        ; obviously has some differences between OW and Dungeons.

    ; $0E40[0x10] - (Sprite)
    .SprSetting5: skip $10
        ; abco oooo
        ; o - The number of OAM tile slots allocated to this sprite.
        ; c - TODO: Some sort of collision check.
        ;     See Sprite_CheckTileCollisionSingleLayer
        ; b - TODO: No idea but the master sword ceremony sprites seem to use
        ;     them....? See Sprite_CheckTileProperty
        ; a - If set, The enemy is harmless. Otherwise you take damage from
        ;     contact.

    ; $0E50[0x10] - (Sprite)
    .SprHealth: skip $10
        ; Health / Hit Points of the sprite.

    ; $0E60[0x10] - (Sprite)
    .SprSetting6: skip $10
        ; nios pppc
        ; n - If set, don't draw extra death animation "poof" over the sprite as
        ;     it is dying.
        ; i - If set, sprite is impervious to all attacks (also collisions?)
        ; o - The 'width' of the sprite. Used by absorbable items like arrows,
        ;     rupees, and heart refills. (0: normal | 1: small)
        ;     Adjusts the placement of the death poof, water splash, and shadow
        ;     draw.
        ; s - If set, draw a shadow for the sprite when doing OAM handling
        ; p - Palette info that actually is not used by this variable, but ends
        ;     up getting copied into $0F50
        ; c - character table index. Also unused by this var but is used by $0F50 

    ; $0E70[0x10] - (Sprite)
    .SprCollisionDir: skip $10
        ; When a sprite is moving and has hit a wall, this gets set to the 
        ; direction in which the collision occurred. These bits can be combined, 
        ; but generally only orthogonal directions should be expected to appear 
        ; simultaneously. The whole byte is also set by lanmolas to store the 
        ; position of the dirt draw.
        ; .bm. udlr
        ; u  - Up
        ; d  - Down
        ; l  - Left
        ; r  - Right
        ; m  - Set by the mothula moving floor and blind TODO: unknown purpose
        ; bm - Set by blind TODO: unknown purpose

    ; $0E80[0x10] - (Sprite)
    .SprMiscD: skip $10
        ; A misc variable used by sprites. Some uses include:
        ; A delay in sprite state 0x03 (falling in water). 
        ; A delay counter in most sprites.

    ; $0E90[0x10] - (Sprite)
    .SprMiscE: skip $10
        ; A misc variable used by sprites. Some uses include:
        ; When a Pikit grabs something from you it gets stored here. 
        ; Uncle - Used as main AI pointer? TODO: Verify

    ; $0EA0[0x10] - (Sprite)
    .SprRecoilTimer: skip $10
        ; A timer that counts down while a sprite is recoiling. If the top bit is
        ; set or if 0 then the recoiling will stop.
        ; httt tttt
        ; h - Halt the recoiling
        ; t - The amount of frames to recoil

    ; $0EB0[0x10] - (Sprite)
    .SprHeadDir: skip $10
        ; For sprites that are intuitively considered to have a head, this 
        ; indicates the direction that the head is facing. It would seem that 
        ; every humanoid sprite encountered so far uses this variable for that 
        ; purpose, but I cannot guarantee that some sprites may use it for a 
        ; different purpose. TODO: Find other uses.
        ; 0x00 - up
        ; 0x01 - down
        ; 0x02 - left
        ; 0x03 - right

    ; $0EC0[0x10] - (Sprite)
    .SprMiscF: skip $10
        ; A misc variable used by sprites. Some uses include:
        ; Walking Zora - Used as a flag to indicate when to draw a shadow or not.
        ; Ganon - Used as a misc flag.
        ; Helmasaur King - Something to do with the tail.

    ; $0ED0[0x10] - (Sprite)
    .SprMiscG: skip $10
        ; A misc variable used by sprites. Some uses include:
        ; Lanmolas - Used to switch directions when bobbing up and down.
        ; Vitreous - Used as a counter to see how many small eyeballs are left.
        ; Desert Barrier - Used as a timer to time how long they should move.
        ; Ganon - Used as a misc timer.

    ; $0EE0[0x10] - (Sprite)
    .SprTimerD: skip $10
        ; An auxiliary Timer for sprites. Usually used to time intervals 
        ; between state transitions, also for certain time sensitive events but
        ; can be used for anything. The timer is auto decremented by the sprite
        ; engine.

    ; $0EF0[0x10] - (Sprite)
    .SprDeathTimer: skip $10
        ; The amount of time that a sprite will have the flicker effect after
        ; taking damage or run the death animation. This needs to be set for
        ; sprite to actually take damage or have other effect applied. TODO: The 
        ; first b bit may also have another effect. Seems to delay when the 
        ; sprite starts flickering.
        ; abbb bbbb
        ; a - Start death timer
        ; b - The time to flicker/take damage/do the death animation.

    ; $0F00[0x10] - (Sprite)
    .SpritePause: skip $10
        ; The pause button for most sprites. If nonzero they don't do anything.
        ; See Sprite_CheckIfActive for more details. Can be used for other things
        ; if Sprite_CheckIfActive isn't used in the sprite.

    ; $0F10[0x10] - (Sprite)
    .SprTimerE: skip $10
        ; An auxiliary Timer for sprites. Usually used to time intervals 
        ; between state transitions, also for certain time sensitive events but
        ; can be used for anything. The timer is auto decremented by the sprite
        ; engine.

    ; $0F20[0x10] - (Sprite)
    .SprFloor: skip $10
        ; Floor selector. Tells us which floor each sprite is on.

    ; $0F30[0x10] - (Sprite)
    .SprYRecoil: skip $10
        ; The Y velocity of a sprite when recoiling after being hit.

    ; $0F40[0x10] - (Sprite)
    .SprXRecoil: skip $10
        ; The X velocity of a sprite when recoiling after being hit.

    ; $0F50[0x10] - (Sprite)
    .SprPal: skip $10
        ; The layout of this variable is the same as the last half of the 4th
        ; byte of each OAM entry. This has an initial value stored to it and is
        ; then later used to change the palette of sprites on demand.
        ; .... pppc
        ; p - palette
        ; c - character table index. TODO: Check if this bit is ever actually
        ;     used in this var.

    ; $0F60[0x10] - (Sprite)
    .SprSetting7: skip $10
        ; isph hhhh
        ; i - Ignore other collision settings and always check tile interaction 
        ;     on the same layer that the sprite is on.
        ; s - If set, indicates that the sprite should not be considered
        ;     "alive". This is used in functions that check if all enemies have
        ;     been defeated in rooms or which sprites should be targeted by the
        ;     good bee. For example: AntiFairies are not considered alive for
        ;     the purposes of puzzles, because it's not expected that you always
        ;     have the resources to kill them. Keese also have this bit set
        ;     because they can fly over walls and outside of where the player can
        ;     hit them.
        ; p - If set, this keeps the sprite from being deactivated after going
        ;     too far offscreen from the camera. The sprite will continue
        ;     to move and interact with the game map and other sprites that are
        ;     also active.
        ; h - This is a 5-bit value that selects the sprite's hitbox dimensions.
        ;     See Sprite_SetupHitBox for more details.

    ; $0F70[0x10] - (Sprite)
    .SprZPos: skip $10
        ; This is the Z coodinate or the height value of the sprite. The main
        ; purpose of this value is to determine how far below the sprite to draw
        ; the default shadow, however there are some functions that check this
        ; value such as the quake medallion code making sure it only affects
        ; the sprites on the "ground".

    ; $0F80[0x10] - (Sprite)
    .SprZSpeed: skip $10
        ; This functions as the Z speed of the sprite. Usually used to simulate
        ; gravity in certain sprites. In sprites that do not have gravity, this
        ; is used as another auxiliary Timer that is decremented by 2 every
        ; frame instead of 1 like all of the other timers.

    ; $0F90[0x10] - (Sprite)
    .SpriteZPosSubPixel: skip $10
        ; The sub pixel of SpriteZPos. Appears to be used by some misc purposes
        ; by Agahnim and Kholdstare.

    ; $0FA0[0x01] - (Sprite)
    .SprOffset:
        ; This caches the current sprite offset index when the X register
        ; (which usually holds the channel offset) is required.

    ; $0FA0[0x01] - (Ancilla)
    .AncillaOffset: skip $01
        ; This caches the current ancilla offset index when the X register
        ; (which usually holds the channel offset) is required.

    ; $0FA1[0x01] - (Main)
    .RandomAccumulator: skip $01
        ; An accumulator used in random number generation. Each time a random
        ; number is generated, the current low byte of the h count (ppu) plus
        ; the FrameCounter is added to this variable and then stored back to
        ; this variable. The resultant value of this variable is the random
        ; number that ultimately gets returned.

    ; $0FA2[0x03] - (Free)
    .Free_0FA2: skip $03
        ; Free RAM.

    ; $0FA5[0x01] - (Sprite, Ancilla)
    .EntityTileType
        ; Tile type for sprite/ancilla tile interactions. When a sprite or
        ; ancilla needs to interact with a tile, the tile type is stored here.

    ; $0FA6[0x02] - (Free)
    .Free_0FA6: skip $02
        ; Free RAM.

    ; $0FA8[0x01] - (Sprite, OAM)
    .SprScreenLowXCoord:
        ; The screen relative X coordinate low byte of a sprite. Set by
        ; Sprite_PrepOamCoord.

    ; $0FA8[0x01] - (Sprite)
    .SprMiscH: skip $01
        ; A misc variable used by sprites. Some uses include:
        ; Dungeon Map [0x02] - Used to store the X offset of the boss room icon.
        ; Beamos - Used as the X position of where the beamos laser should fire
        ;          from. Equates to the X position of where the beamos eye ball 
        ;          currently is minus 0x03.

    ; $0FA9[0x01] - 
    .SprScreenLowYCoord:
        ; The screen relative Y coordinate low byte of a sprite. Set by
        ; Sprite_PrepOamCoord.

    ; $0FA9[0x01] - (Sprite)
    .SprMiscI: skip $01
        ; A misc variable used by sprites. Some uses include:
        ; Beamos - Used as the Y position of where the beamos laser should fire
        ;          from. Equates to the Y position of where the beamos eye ball 
        ;          currently is minus 0x12.

    ; $0FAA[0x01] - (Sprite)
    .SprMiscJ: skip $01
        ; A misc variable used by sprites. Some uses include:
        ; Dungeon Map [0x02] - Used to store the Y offset of the boss room icon.
        ; Guards/Soldiers - Used to store the Y offset of the soldier's weapon.
        ; Flail Trooper - TODO: Some sort of hitbox related var.

    ; $0FAB[0x01] - (Sprite)
    .SprMiscK: skip $01
        ; A misc variable used by sprites. Some uses include:
        ; Guards/Soldiers - Used to store the X offset of the soldier's weapon.
        ; Flail Trooper - TODO: Some sort of hitbox related var.

    ; $0FAC[0x01] - (Ancilla)
    .RepulseSparkAniStep: skip $01
        ; This controls the animation state of the repulse spark ancillary
        ; object. This is always set to 0x05, gradually counts down, and then the
        ; repulse spark becomes deactivated at value 0. However, there is code to
        ; suggest that at some point in development, this could be set to higher
        ; values such as 0x09. But setting this to a high value just induces a
        ; higher waiting time before the repulse spark resolves and disappears.

    ; $0FAD[0x01] - (Ancilla)
    .RepulseSparkXCoord: skip $01
        ; The repulse spark X coordainte.

    ; $0FAE[0x01] - (Ancilla)
    .RepulseSparkYCoord: skip $01
        ; The repulse spark Y coordainte.

    ; $0FAF[0x01] - (Ancilla)
    .RepulseSparkAniTimer: skip $01
        ; The delay timer between animation states for the repulse spark. When
        ; it expires, it is reset to 0x01.

    ; $0FB0[0x01] - (Sprite)
    .SprDunXOffset: skip $01
        ; The dungeon room X coordinate *2. Used to offset the high byte of
        ; the sprite X coordinate in dungeon rooms when initializing sprites.

    ; $0FB1[0x01] - (Sprite)
    .SprDunYOffset: skip $01
        ; The dungeon room Y coordinate *2. Used to offset the high byte of
        ; the sprite Y coordinate in dungeon rooms when initializing sprites.

    ; $0FB2[0x01] - (Player)
    .Junk_0FB2: skip $01
        ; Written to but is never read. Seems to be the same as SpriteLift.  

    ; $0FB3[0x01] - (Sprite, Ancilla)
    .DunLayerSort: skip $01
        ; Corresponds to "sort sprites" in ZScream. This address forces the OAM
        ; allocation of certain sprites and ancillae to consider their layer.
        ; Mostly helps to prevent ghosting with objects in multi layer rooms.
        ; Also required to be set if sprites are to drop to the other layer when
        ; hitting mask 0x1C. TODO: Verify.

    ; $0FB4[0x01] - (Garnish)
    .GarnishEnabled: skip $01
        ; Acts as a flag to indicate that there may be Garnish objects active on
        ; screen. This is not set low until the load of the next room or area, or
        ; similar circumstance like warping. Its numerical value is not
        ; important, so as long as it's nonzero, Garnish objects will be 
        ; handled. TODO: Possibly junk? seems to corrispond with $7FF800 so why 
        ; not just use that same value? However not all the same values are set
        ; here as in $7FF800.
        ; 0x00 - No garnish
        ; 0x01 - Winder Fireball
        ; 0x02 - Mothula Beam
        ; 0x04 - TODO: Laser Eye Garnish?
        ; 0x05 - Simple Sparkle
        ; 0x06 - TODO: Zoro Garnish?
        ; 0x07 - Kholdstare Nebule
        ; 0x09 - Lightning Fulgur
        ; 0x0A - Cannon Trooper Poof
        ; 0x0B - Pirogusu Splash
        ; 0x0C - Trinexx Ice
        ; 0x0F - Blind Laser Trail
        ; 0x10 - Trinexx Fire
        ; 0x12 - Good Bee Sparkle
        ; 0x13 - Pyramid Debris
        ; 0x14 - Running Man Dash Dust
        ; 0x15 - Arrghus Swim Frantically Splash
        ; 0x16 - Throwable Scenery Scatter Debris
        ; 0x1F - Crumble Tile

    ; $0FB5[0x01] - (Sprite, Overlord)
    .SprMiscL: skip $01
        ; A misc variable used by sprites. Most of the time, this is used as a
        ; loop counter when multiple sub sprites need to be spawened such as when
        ; Kholdstare is splitting into 3, Agahnim 2 is spawning his shadow 
        ; clones, or when the lanmolas are deciding how many debris shards to 
        ; spawn when bursting out of the ground.
        ; Some other uses include:
        ; Pikit - Used to store the X coordinate of where the item it is stealing
        ;    from the player should be drawn.
        ; Sprite_DirectionToFacePlayer - Used to temporarily store the absolute
        ;     Y distance of the player relative to the sprite trying to face
        ;     the player.
        ; Dungeon_LoadSprite - Temporarily used in constructing the sprite
        ;     subtype when in dungeons.
        ; Explode_VerifyPrizing - Used to temporarily check if the current sprite
        ;     is Blind. If so, Add 0x10 to the y position of the prize drop.
        ; also used in calculating sprite damage.
        ; Medallion_CheckSpriteDamage - Used to temporarily store the ancilla
        ;     type when damaging sprites with a medallion.

    ; $0FB6[0x01] - (Sprite, Overlord)
    .SprMiscM: skip $01
        ; A misc variable used by sprites. Some uses include:
        ; Pikit - Used to store the Y coordinate of where the item it is stealing
        ;    from the player should be drawn.
        ; Dungeon_LoadSprite - Temporarily used in constructing the sprite
        ;     subtype when in dungeons.
        ; Helmasaur King Fire Ball - Used to store a random value that is added
        ;     to the timer that controls when they split into 4 and fly off.
        ; Thief - The index of what pool of items to spawn when stealing from
        ;     the player.
        ; TODO: Doccument other uses.

    ; $0FB7[0x01] - (Sprite, Overworld)
    .SprOWLoadProximity: skip $01
        ; When in player control mode on the overworld, this controls the
        ; alternating vertical and horizontal sprite proximity activation
        ; every frame. When bit 0 is 0, the game checks horizontal, when 1,
        ; the game checks vertical.

    ; $0FB8[0x02] - (Sprite, Overworld)
    .OWSprLoadXSize: skip $02
        ; The X size of an overworld map used by
        ; Overworld_ProximityMotivatedLoad to see if a sprite should be
        ; proximity loaded.
        ; 0x02 - Small area
        ; 0x04 - Large area

    ; $0FBA[0x02] - (Sprite, Overworld)
    .OWSprLoadYSize: skip $02
        ; The Y size of an overworld map used by
        ; Overworld_ProximityMotivatedLoad to see if a sprite should be
        ; proximity loaded.
        ; 0x02 - Small area
        ; 0x04 - Large area

    ; $0FBC[0x02] - (Sprite, Overworld)
    .OWSprLoadWestCoord: skip $02
        ; The western coordinates of an overworld area used by
        ; Overworld_ProximityMotivatedLoad to see if a sprite should be
        ; proximity loaded.

    ; $0FBE[0x02] - (Sprite, Overworld)
    .OWSprLoadNorthCoord: skip $02
        ; The northern coordinates of an overworld area used by
        ; Overworld_ProximityMotivatedLoad to see if a sprite should be
        ; proximity loaded.

    ; $0FC0[0x01] - (Free, ZScream)
    .Free_0FC0: skip $01
        ; Free RAM. Reserved by ZS. AnimatedTileGFXSet - Used to keep track of 
        ; which animated tile GFX set is currently being used.

    ; $0FC1[0x01] - (Sprite)
    .SprFreeze: skip $01
        ; Used by all the variants of Sprite_CheckIfActive to pause sprite
        ; execution when non zero.
        ; Some examples of when this is set are:
        ; During the travel bird sequence.
        ; During the use of the 3 medallions.
        ; During the overworld dungeon entrance opening like the Desert Palace
        ; or turtle rock entrance openings.
        ; Dungeon blast wall or dungeon moving wall sequences.

    ; $0FC2[0x02] - (Player)
    .PlayerXCoordMirror: skip $02
        ; A mirror of the player's X-Coordinate $22.

    ; $0FC4[0x02] - (Player)
    .PlayerYCoordMirror: skip $02
        ; A mirror of the player's Y-Coordinate $20.

    ; $0FC6[0x01] - (Sprite)
    .GFXSpriteSheetIndexLoaded:
        ; Stores non zero values from GFXSpriteSheetIndexTemp. Used by various
        ; sprites to keep track of which GFX half sheets are currently loaded
        ; and if they should draw or not to prevent drawing with the wrong GFX.

    ; $0FC7[0x08] - (Sprite)
    .PrizePackIndex: skip $07
        ; There are 8 possible prize pools of 8 items each that a sprite can
        ; pick from (determined by SprSetting2) to drop an item upon death. Each
        ; time a sprite drops on item from the given pool, the corrisponding
        ; index for that pool is increased by 1 so that the next item in the pool
        ; is dropped by the next sprite. See PrizePack_Prizes and
        ; Sprite_DoTheDeath for more details.

    ; $0FCE[0x08] - (Free)
    .Free_0FCE: skip $09
        ; Free RAM. This space was probably allotted for more prize packs, but
        ; it goes unused.

    ; $0FD7[0x01] - (Free)
    .Free_0FD7: skip $01
        ; Free RAM. The only code that writes and reads this variable is a bit
        ; of disabled debug code that increases the value by 1 when the L button
        ; is pressed. When the value is odd and the R button is NOT held down,
        ; the game will freeze.

    ; $0FD8[0x02] - (Sprite)
    .SprXPos: skip $02
        ; This is a cached 16-bit version of the current sprite's X coordinate.

    ; $0FDA[0x02] - (Sprite)
    .SprYPos: skip $02
        ; This is a cached 16-bit version of the current sprite's Y coordinate.

    ; $0FDC[0x01] - (Sprite)
    .AlertGuards: skip $01
        ; A flag that when non zero, alerts the soldiers and its variants that
        ; the player has made some noise and they should move to attack.
        ; Set by the Repulse Spark and other ancillas that have tile interactions.

    ; $0FDD[0x01] - (Sprite)
    .AnimalsRunFlag: skip $01
        ; A flag that when non zero, tells the grove animals (bird, ostrich,
        ; rabbit) to run away after the player gets too close to the flut boy.

    ; $0FDE[0x01] - (Overlord)
    .HomeOverlordIndex: skip $01
        ; When using an Overlord of type 0x01, it advertises its index by writing
        ; it to this location. Sprites that need a reference point to go towards,
        ; such as the Old Snitch Lady and the Old Man on the Mountain, will use 
        ; this index to look up the coordinates of the Overlord, and travel
        ; towards it.

    ; $0FDF[0x01] - (Free)
    .Free_0FDF: skip $01
        ; Free RAM.

    ; $0FE0[0x0C] - (OAM)
    .CurrentOAMRegionPtr: skip $0C
        ; The current position in each of the 6 different reserved areas of the
        ; OAM table which then gets stored into OAMLowPtr whenever one of the
        ; OAM_AllocateFromRegion functions are run. Set at the start of every
        ; sprite frame from Oam_ResetRegionBases_bases.

    ; $0FEC[0x0C] - (OAM)
    .OAMFallbackCounter: skip $0C
        ; These values keeps track of which OAM fallback position to use for
        ; each region. When a region overflows, a fallback point is used instead,
        ; effectively overwriting whatever OAM was already drawn there this
        ; frame. The fallback points increment everytime a region overflows so
        ; that the same OAM tiles aren't replaced every frame. Meaning this is
        ; what induces a 'flickering' effect.

    ; $0FF8[0x01] - (Sprite)
    .ArmosCount:
        ; Used to keep track of how many Armos Knights are left.

    ; $0FF8[0x01] - (Sprite, Garnish)
    .GarnishSlotIndex: skip $01
        ; This is the current garnish slot index sprites use when spawning 
        ; garnishes (See $7FF800). Often starts a 0x1D and is decreased
        ; everytime a garnish spawns and then loops back to 0x1D when it
        ; reaches 0. Meaning that the oldest garnishes will be replaced first. 
        ; The exception is Ganon's spiral fire bats, they start and are reset
        ; to 0x0E. Some uses include:
        ; Used by some unused Blind code that spawns a garnish behind the
        ; Blind lasers.
        ; Used by the vitreous and agahnim lighing sprite to spread out its
        ; fulgur sections.
        ; Used by Trinexx to spawn the fire and ice garnishes.
        ; Used by the Ganon spiral fire bats to spawn the fire garnishes.

    ; $0FF9[0x01] - (Sprite, BG1, BG2)
    .BGFlashTimer: skip $01
        ; A timer that when non zero, will make the sprite subsystem rapidly
        ; do palette filtering on the BGs to make a flashing affect that
        ; alternates between normal palettes and a much brighter, white set
        ; of palettes.

    ; $0FFA[0x01] - (Sprite, Dungeon)
    .RunCachedSpr: skip $01
        ; When non zero, cached sptites will be executed. When a screen
        ; transition to or within a dungeon occurs, this is set to the value
        ; of IsIndoors. Meaning that the cached sprites will only execute when
        ; currently indoors.

    ; $0FFB[0x01] - (Junk)
    .Junk_0FFB: skip $01
        ; Zeroed in one place in Bank 09, but isn't used otherwise.

    ; $0FFC[0x01] - (Player)
    .NoMenu: skip $01
        ; When non zero, this flag prevents the player from using the map,
        ; the equipment, the select menu, using the mirror indoors, taking
        ; damage from spikes, and taking damage from bombs. Used by boss deaths
        ; and the medallions.

    ; $0FFD[0x01] - (Overlord)
    .BoulderSpawnerPresent: skip $01
        ; Set nonzero when the boulder spawner overlord is loaded on the
        ; overworld. For some reason, the boulder spawner overlord is run
        ; differently than all other overlords and does not exist in the list
        ; of other overlord types in OverlordType. See Overlord_SpawnBoulder
        ; for more details.

    ; $0FFE[0x01] - (Overlord)
    .BoulderSpawnerTimer: skip $01
        ; This is a timer that increments by 1 while BoulderSpawnerPresent
        ; is non zero. Spawns a new boulder every 0x40 frames.

    ; $0FFF[0x01] - (Main)
    .World: skip $01
        ; Indicates which world the player is in. This carries into dungeons
        ; and not just on the overworld.
        ; 0x00 - Light world
        ; 0x00 - Dark world

    ; ===========================================================================
    ; Pages 0x10 to 0x17
    ; ===========================================================================

    ; $1000[0x??] - (Main, NMI, Tilemap)
    .MiscBuffer1:
        ; Used as a buffer for various tile/tilemap transfers.
        ; Some uses include:

        ; Used as a buffer to load Dungeon room quadrant BG1 tiles form $7E2000
        ; after closing the dungeon map. (See Underworld_PrepareNextRoomQuadrantUpload)

        ; Used as a buffer to load dungeon room quadrant BG2 tiles from $7E4000
        ; during most loads. Particularly when loading the extra objects to show
        ; the water dam flow. (See WaterFlood_BuildOneQuadrantForVRAM)

        ; Used as a buffer to clear out the equipment menu tilemap when Start is
        ; pressed. See (Equipment_ClearTilemap)

        ; Used as a buffer to store the changed dark world OW map tiles that are
        ; placed on top of the light world map. (See OverworldMap_DarkWorldTilemap)

        ; Used as a buffer to draw the dungeon map floors backdrop. (Also how big
        ; that buffer is?) (See Module0E_03_01_02_DrawFloorsBackdrop)

    ; $1000[0x02] - (Dungeon)
    .ChestPlaceIndex:
        ; Used as an index for where to place interactable tiles such as chests
        ; and push blocks in bank 0x01. TODO: Verify.

    ; $1000[0x02] - (Main, NMI, Tilemap)
    .HandleStripes14BufferSize: Skip $02
        ; For tilemap update transfers that use value 0x01 in
        ; BGTileMapUpdateFlag, this indicates the current length written into
        ; the buffer starting at $1002. Seems to be addresses used for loading
        ; in graphics or tiles onto the screen after a room/area has already
        ; loaded.
        ; Some uses include:

        ; Used as a possible source address when running HandleStripes14 and
        ; when BGTileMapUpdateFlag is non zero during NMI. TODO: It doesn't
        ; look like this value is ever actually used. (See HandleStripes14)

        ; Some sort of buffer size idicator for the save file copy selector.
        ; (See CopyFile_SelectionAndBlinker and CopyFile_TargetSelectionAndBlink)

        ; Used as the buffer size indicator of the end credits sequence text
        ; buffer. (See Credits_AddEndingSequenceText and
        ; Credits_AddNextAttribution)

        ; Used as the buffer size indicator for the chest reveal tag. (See
        ; RoomTag_OperateChestReveal)

        ; Used as an index for where to place interactable tile16 such as the
        ; flute weather vane, dash rocks, etc. in bank 0x01. TODO: Verify.

    ; $1002[0x??] - (Main, NMI, Tilemap)
    .HandleStripes14Buffer: Skip $02
        ; For tilemap update transfers that use value 0x01 in
        ; BGTileMapUpdateFlag, this is the source buffer. Seems to be addresses
        ; used for loading in graphics or tiles onto the screen after a
        ; room/area has already loaded. See HandleStripes14BufferSize for uses.

        ; Used as the target VRAM address to upload the file select background.
        ; See FileSelect_UploadLinoleum. TODO: Verify.

        ; Used as a buffer to transfer the attract lore pictures. See
        ; Attract_LoadNextLegendGraphic

        ; Used as a buffer to draw the text and text borders. See
        ; Text_DrawBorder and Text_DrawCharacterTilemap.

    ; $1004[0x02] - (Main, NMI, Tilemap)
    .HandleStripes14DMASize: skip $02
        ; For tilemap update transfers that use value 0x01 in
        ; BGTileMapUpdateFlag, this contains some settings related to DMA
        ; size and increment configuration. See HandleStripes14BufferSize for
        ; uses and HandleStripes14 for more details.
        ; ssssssss wftttttt
        ; s, t - The size of the DMA transfer in bytes minus 1. This value
        ;        is composed of the 's' and 't' bits arranged like so:
        ;        ..tttttt ssssssss
        ; w - If set, VRAM target address increments by 64 bytes on writes to
        ;     $2119. Otherwise, it increments by 2 bytes on writes to $2118.
        ; f - If set, DMA source address is fixed. Otherwise it auto increments.

    ; $1006[0x02] - (Main, NMI, Tilemap)
    .HandleStripes14Data: skip $FA
        ; For tilemap update transfers that use value 0x01 in
        ; BGTileMapUpdateFlag, this is the first word of data for the transfer.

        ; TODO: figure out the format of the data itself. It looks as if every
        ; other word may use a different format.

    ; $1008 - $10C2 are all referenced as other possible write locations
    ; extending from $1006. TODO: Change all of these to be $1006+0xXX.

    ; TODO: What are these notes for?
    ; Setup for making overlaid tiles appear (word addresses):

    ; Notes on converting in game tile positions into VRAM positions:

    ; In game layout: (u = unused?)       uuddaaaa abcccccc
    ; Translated into VRAM base address:  uuuddbaa aaaccccc

    ; ===========================================================================
    ; $1100 dynamic NMI DMA-buffer formats
    ; ===========================================================================
    ;
    ; $1100 is reused by at least two incompatible NMI DMA packet formats.
    ;
    ; 1. Overworld scrolling ($17 = 0x03; NMI_UpdateScrollingOwMap):
    ;
    ;     $1100[0x02] - Shared list header:
    ;         bits 0-13 - Fixed DMA byte count for every transfer in the list.
    ;         bit 15    - Selects the VRAM increment layout used for the list.
    ;         bit 14    - Ignored by NMI_UpdateScrollingOwMap.
    ;
    ;     $1102[0x02] - First target VRAM word address.
    ;     $1104[0x??] - First inline source payload.
    ;
    ;     Each later transfer consists only of:
    ;         target VRAM address [0x02]
    ;         inline payload [header byte count]
    ;
    ;     A 0xFFFF target terminates the list.
    ;
    ; 2. Dungeon dynamic updates ($18 = 0x01):
    ;
    ;     Each variable-length packet is:
    ;         +0x00[0x02] - Target VRAM word address.
    ;         +0x02[0x01] - VMAIN ($2115) value.
    ;         +0x03[0x01] - DMA byte count.
    ;         +0x04[0x??] - Inline source payload.
    ;
    ;     A 0xFFFF target terminates the packet list.

    ; $1100[0x??] - (Overworld, NMI, Tilemap)
    .OWScrollDMATransferList:

    ; $1100[0x??] - (Dungeon, NMI, Tilemap)
    .DunDynamicTilemapDMAPacketList:

    ; $1100 - 
        ; Target VRAM address for the transfer

    ; $1102 - 
        ; The value that will be written to VMAINC ($2115) before the
        ; transfer. Typically this controls whether the DMA transfer is
        ; intended to write words or alternating bytes to VRAM.

    ; $1103 - 
        ; Number of bytes to transfer to VRAM. Note that putting 0 here would transfer 0x10000
        ; bytes, which could be really crazy.

    ; $1104 - 
        ; Local portion of the source address for the DMA transfer. The source bank is
        ; forced to zero by the code.

    ; $1100 - Contains two chunks of data for blitting an extra tile to the screen.
        ; The hex values indicate where each portion lies in the memory address.

        ; 0x8000 - indicates whether to use 2 byte or 64 byte increment when doing the DMA
        ; 0x4000 - ? not used?
        ; 0x3FFF - Contains the number of bytes to transfer


    ; $1102 - 
        ; VRAM target address for the tile setup.
    ; $1104 - 
        ; $1183 - The bytes that get blitted to VRAM

    ; $1980[0x20] - (Dungeon)
        ; Low Byte:  Door type (Take HM type number, convert to hex, and multiply by 2)
        ; High Byte: Door direction (0 = up, 2 = down, 4 = right, 6 = left)
        ; 
    ; $19A0 - 
        ; Door tilemap address

    ; $19B0 - 
        ; For doors that have two halves, this is the tilemap address for the other half

    ; $19C0 - 
        ; Door direction. 0 - up, 1 - down, 2 - left, 3 - right

    ; $19E0 - 
        ; current door index when loading doors
    ; $19E2 - 
        ; Seems to store the addresses of up to 4 different exit doors.

    ; $19EA - 
        ; Free RAM

    ; $1A00[0x14] - (Tagalong)
        ; Low bytes of tagalong states' Y coordinates.

    ; $1A14[0x14] - (Tagalong)
        ; High bytes of tagalong states' Y coordinates.

    ; $1A28[0x14] - (Tagalong)
        ; Low bytes of tagalong states' X coordinates.

    ; $1A3C[0x14] - (Tagalong)
        ; High bytes of tagalong states' X coordinates.

    ; $1A50[0x14] - (Tagalong)
        ; Altitudes of tagalong states.

    ; $1A64[0x14] - (Tagalong)
        ; Priority bits (layer, really), and direction in the lowest 2 bits.

    ; $1A78 - 
        ; Free RAM (tentative, but pretty sure)

    ; $1AB0 - 
        ; ???? Bird travel related?

    ; $1AC0 - 
        ; ???? Bird travel related?

    ; $1AD0 - 
        ; ???? Bird travel related?

    ; $1AE0[0x10] - 
        ; ???? Bird travel related?

    ; $1AF0[0x10] - 
        ; ???? Bird travel related? ; Index of the selected location. 0-7

    ; $1B00[0x1C0] - (HDMA)
        ; Indirect HDMA pointers for the spotlights that open and close
        ; when leaving / entering doors and for the mirror warp wavyness.

    ; $1CC0 - 
        ; Free RAM

    ; Text related variables ($1CD0[0x20])

    ; $1CD0 - 
        ; When drawing the message box border, the value of $1CD2 gets
        ; stored here during initialization. It is subsequently used a
        ; an index for forming DMA transfers that will copy the tilemap
        ; entries of the message box border during the NMI interrupt.

    ; $1CD2 - 
        ; The VRAM position of upper left corner of the message box.
        ; This only has one of two values, and they are designed to not
        ; obscure Link's sprite.

    ; $1CD4 - 
        ; Second Level controller for Module 0x0E.0x02
    ; $1CD5 - 
        ; Maybe the current position the message is outputting to?

    ; $1CD5 - 
        ; Mirror of speed below... but... not sure why this is different
    ; $1CD6 - 
        ; Speed XX
    ; $1CD7 - 
        ; ???? related to [window 01] (not used in game)

    ; $1CD8 - 
        ; First Level controller for Module 0x0E.0x02 (i.e. it controls
        ; the sub-submodule)

    ; $1CD9 - 
        ; Number of bytes into the $7F1200 buffer for the processed
        ; characters of the dialogue.

    ; $1CDB - 
        ; Free RAM

    ; $1CDC - 
        ; This is supposedly some kind of color variable according to Hyrule Magic
        ; but I can't find any affect to using it. It's modified by the [Color XX] command in the monologue editor.
        ; This was included presumably before they implemented a VWF, and used single or double spaced characters?
        ; The reasoning being, with such a font you can set the colors for individual characters much more easily.
        ; With 2bpp font characters you don't have a lot of available variety for colors in a single tile anyways.

    ; $1CDD - 
        ; Number of bytes into the source buffer for the dialogue message.
    ; $1CDD[0x02] - (alternate) - once the text begins being processed, this is instead the tile position for the output
        ; 0x00 is the first line, 0x28 is the second line, 0x50 is the third line

    ; $1CDF - 
        ; Used in [Scroll] command, not sure what else

    ; $1CE0 - 
        ; ???? referenced in [Wait XX]

    ; $1CE2 - 
        ; Is the template for the text message's tilemap. Each character has a tilemap value that differs only in CHR
        ; [Color XX] can change the palette (out of 8) obviously.
        ; Changing this value can also alter the h-flip and v-flip, as 
        ; well as priority settings. Generally speaking you wouldn't want to do that unless you had a good reason.

    ; $1CE4 - 
        ; Free RAM

    ; $1CE6 - 
        ; Perhaps this is the graphical position of where the next character goes?

    ; $1CE8 - 
        ; For a multi selection box with two choices, this is either 0 (the top choice) or 1 (the bottom choice)

    ; $1CE9 - 
        ; This is a delay timer for the [WaitKey] command. Starts at 0x1C, when it counts down to zero
        ; it starts looking for player input. (basically this is 1/3 of a second and is probably there to
        ; give the game more time to draw its text

    ; $1CEA - 
        ; Determines how many times to scroll the text up by one pixel per frame
        ; Only applies during the [Scroll] command and is set by the [ScrollSpd XX] 
        ; command. However, some other commands may inadvertently affect this address.
        ; E.g. [Name], [Position XX]. As there is no logical connection I can only guess 
        ; that this was a coding oversight.

    ; $1CF0 - 
        ; Dialogue Message Index. e.g. 0005 = "you can't enter with something following you"
        ; This is the same numerical value that can be viewed in Hyrule Magic 
        ; (except there they're in decimal.)

    ; $1CF2 - 
        ; Numeric parameter that can be passed to text messages. It goes as follows.
        ; first byte: low nybble corresponds to [Number 00], high nybble to [Number 01]
        ; second byte: low nybble is [Number 02], high nybble is [Number 03]
        ; If you're confused see message number 004 in Hyrule Magic's dialogue editor.

    ; $1CF4 - 
        ; Used to save the value of $1CE8 when the save and continue box comes up

    ; $1CF5 - 
        ; Free RAM

    ; $1D00 - 
        ; Cache for $0DD0

    ; $1D10 - 
        ; Cache for $0E20

    ; $1D20 - 
        ; Cache for $0D10
    ; $1D30 - 
        ; Cache for $0D30
    ; $1D40 - 
        ; Cache for $0D00
    ; $1D50 - 
        ; Cache for $0D20

    ; $1D60 - 
        ; Cache for $0DC0

    ; $1D70 - 
        ; Cache for $0D90
    ; $1D80 - 
        ; Cache for $0EB0
    ; $1D90 - 
        ; Cache for $0F50
    ; $1DA0 - 
        ; Cache for $0B89
    ; $1DB0 - 
        ; Cache for $0DE0
    ; $1DC0 - 
        ; Cache for $0E40
    ; $1DD0 - 
        ; Cache for $0F20
    ; $1DE0 - 
        ; Cache for $0D80
    ; $1DF0 - 
        ; Cache for $0E60


    ; $1E00 - 
        ; Step counter during the Triforce sequence at the beginning.

    ; $1E01 - 
        ; ????

    ; $1E02 - 
        ; ????

    ; $1E03 - 
        ; Free RAM

    ; $1E08 - 
        ; see module 0x14
    ; $1E09 - 
        ; see module 0x14

    ; $1E0A - 
        ; Seems to be a frame counter (loops at 0xFF) used for various delays and timing 
        ; of events during the Triforce or Crystal sequences

    ; $1E0B - 
        ; Free RAM

    ; $1E0C - 
        ; ????

    ; $1E0E - 
        ; Free RAM

    ; $1E10[0x08] - (Intro)

    ; $1E18[0x08] - (Intro)

    ; $1E20[0x08] - (Intro) ????

    ; $1E28[0x08] - (Intro) ????

    ; $1E30[0x08] - (Intro) ????

    ; $1E38[0x08] - (Intro) ????

    ; $1E40[0x08] - (Intro) ????

    ; $1E48[0x08] - (Intro) ????

    ; $1E50[0x08] - (Intro) ????

    ; $1E58[0x08] - (Intro) ????

    ; $1E60[0x08] - (Intro) ????

    ; $1E68 - 
        ; Free RAM???

    ; $1F00[0x01] - (Polyhedral) 

        ; Flag that, when set, tells IRQ to activate.

    ; $1F01[0x01] - 

    ; $1F08[0x02] - (Polyhedral)

        ; ????

    ; $1F0A[0x02] - (IRQ / Main)

        ; Stores the stack pointer of the thread that is currently
        ; inactive (main thread or polyhedral graphics helper thread).

    ; $1F0C[0x01] - (Polyhedral)

        ; Flag that, when set, tells NMI to update the sprite region used
        ; for the IRQ's polygonal graphics. That is, the triforce
        ; triangle or the maiden crystals.

    ; $1F32-$1F3E - 
        ; Contains data to use when coming out of the IRQ. Including a return address,
        ; the Data Bank Register, the Direct Page register (gets set to $1F00), and
        ; various other data. It took a while to figure this out, believe me.

    ; $1F3F[0x0?] -	Unknown usage.

    ; $1F58[0x02] - (Polyhedral)
        ; ????

    ; $1F5A[0x02] - (Polyhedral)
        ; ????
    ; $1F5C[0x02] - (Polyhedral)
        ; ????
    ; $1F5E[0x02] - (Polyhedral)
        ; ????

    ; $2115: Video Port Control (1b/W)

        ; i---ffrr  i: 0=increment when $2118 or $2139 is accessed
        ; 1=increment when $2119 or $213A is accessed
        ; f: full graphic (?)
        ; r: increment rate:  00=Increment by 2 bytes   (1x1)
        ; 01=Increment by 64 bytes  (32x32)
        ; 10=Increment by 128 bytes (64x64)
        ; 11=Increment by 256 bytes (128x128)

        ; This register controls the way data is uploaded to VRAM.  The bits in here are a bit weird, but can be useful.  When you want to change only the high byte of a series of VRAM locations (register $2116 * 2 + 1), you should set i to 1.  When you want to change just the low byte, set i to 0.  When you want to write a whole word, you should set i to 0; otherwise, if i=1, writing a word will cause the high byte of the first location to be changed, followed by the low byte of the next location.

        ; The r bits control the number of bytes by which the VRAM address pointer gets incremented upon a read or write (see table.) 

    ; $2118/$2119: VRAM data write (2b/W)

        ; dddddddd dddddddd  d: data to write to VRAM

        ; When written, this register writes a byte or word to VRAM.  The address is incremented (or not, as the case may be) according to register $2115. 

    ; ===========================================================================
    ; Start of unmirrored WRAM
    ; ===========================================================================

    ; Tile8 Tilemap Format: Vhopppcc cccccccc

    ; Priority order of sprites and background tiles (from front to back):
    ; High-priority Sprites (OAM priority 2 or 3)
    ; High-priority Background Tiles (Priority 1)
    ; Mid-priority  Sprites (OAM priority 1)
    ; Low-priority  Background Tiles (Priority 0)
    ; Low-priority  Sprites (OAM priority 0)

    ; $7E2000[0x2000] - (Overworld, Tile16)
    .OverworldTile16Buffer: skip $02
        ; Complete current overworld area in Tile16. Large areas take up the
        ; whole 0x2000 byte buffer, small areas only take up 0x0800.
        ; For large areas, incoming Tile16 rows or columns are expanded on
        ; demand to Tile8 tilemap words while scrolling, then uploaded into the
        ; wrappedBG2 VRAM tilemap.
        ; X and Y range from 0x00 through 0x3F. This is logical world-map order,
        ; not the four-quadrant physical layout used by the BG2 VRAM tilemap.

    ; The live 64x64 Tile16 area map is stored at $7E2000. When camera scrolling
    ; crosses a 16x16 Tile16 boundary, $0416 selects an incoming edge. The 
    ; scrolling code uses $84 as a source index into $7E2000 and $86/$88 as 
    ; modulo-0x20 destination indices for the BG2 tilemap ring buffer.

    ; Selected Tile16 IDs are staged in $0500, expanded through the ROM
    ; Tile16Definitions tables into Map8 tilemap words in $1100, then uploaded by
    ; NMI_UpdateScrollingOwMap ($17 = 0x03). This is separate from 
    ; HandleStripes14 and its $14 / $1002 command stream.

    ; Dungeons:
    ; $7E2000[0x2000] - when loading dungeon graphics, contains the (map8) tilemap for BG2.

    ; $7E4000[0x2000] - when loading dungeon graphics, contains the (map8) tilemap for BG1.

        ; A note about these tilemap representations:
        ; These are the tilemaps but not exactly as they would linearly appear in VRAM.
        ; These maps are stored as the whole 512x512 pixel screen, line by line. The first
        ; ; $80 bytes contains the top line of the picture as it appears to us. The second $80 bytes 
        ; represents the second line of the picture as it appears to us, etc. In VRAM, however,
        ; The tile indices are stored by quadrant of the screen. Thus, the algorithm to convert the
        ; address of a tile in this map to one in VRAM is:
        ; int B = tilemap_address;
        ; int Y = 0; // Y will be the resulting VRAM offset
        ; if(B & 0x1000) // Is this tile in the lower two quadrants?
        ; {
        ; // YES!
        ; 
        ; Y += 0x1000;
        ; B ^= 0x1000; // Tells us to ignore this bit in the proceeding calculations.
        ; }
        ; if(B & 0x40) // Is this tile in a right hand quadrant?
        ; {
        ; // YES!
        ; 
        ; Y += 0x800;
        ; B ^= 0x040; // The ^ symbol is XOR, in case you didn't know.
        ; }
        ; Y += (B - ((B & 0xFF80) >> 1));
        ; Keep in mind these aren't real addresses, just offsets into respective arrays in
        ; WRAM and VRAM. e.g. X or Y registers would be the offset in WRAM and your DMA 
        ; controls registers would handle the problem for DMA.
        ; WRAM  -> VRAM
        ; $0    -> $0 
        ; $40   -> $800
        ; $80   -> $40
        ; $C0   -> $840
        ; $100  -> $80
        ; $140  -> $880
        ; $180  -> $C0
        ; $1C0  -> $8C0
        ; $280-$2BF -> $140-$17F
        ; ...       -> ...
        ; $1000 -> $1000
        ; $1040 -> $1800
        ; $1080 -> $1040
        ; $10C0 -> $1840
        ; etc.  -> etc.

    ; $7E6000[0x3000] - Scratch space where decompressed data is stored temporarily

    ; $7E9000[0x2E00] - Buffer for an assortment of tiles that need to change appearance
        ; $7E9000[0x300] - 24 Sword tiles
        ; $7E9300[0x180] - 12 Shield tiles
        ; $7E9480[0x1C0] - 14 Ice / Fire Rod tiles
        ; $7E9640[0x1C0] - 14 Hammer tiles
        ; $7E9800[0xC0]  - 6 Bow tiles
        ; $7E98C0[0x100] - 8 Shovel tiles
        ; $7E99C0[0x100] - 8 Tiles (Sleep 'Z's, Musical notes, two unknown tiles)
        ; $7E9AC0[0x100] - 8 Hookshot tiles
        ; $7E9BC0[0x380] - 28 Bug Net tiles
        ; $7E9F40[0x1C0] - 14 Cane tiles (Byrna and Somaria)
        ; $7EA100[0x80]  - 4 Book of Mudora tiles
        ; $7EA180[0x300] - 24 unused tiles (Free RAM)
        ; $7EA480[0x200] - 16 Push Block tiles
        ; $7EA680[0x400] - Animated BG tiles for step 0
        ; $7EAA80[0x400] - Animated BG tiles for step 1
        ; $7EAE80[0x400] - Animated BG tiles for step 2
        ; $7EB280[0xC0]  - Sprite tiles for rupee animation (3 steps)
        ; $7EB340[0x200] - Tiles for the steps that animate the barrier tiles going up and down
        ; $7EB540[0x400] - Sprite tiles for bird and thief's chest
        ; $7EB940[0x400] - Tagalong graphics, room for 8 16x16 sprites (32 8x8 tiles)
        ; $7EBD40[0x80]  - Sprite tiles for receive item (4 8x8 tiles)
        ; $7EBDC0[0x40]  - Star tiles (part of animated tiles, consists of 2 8x8 tiles)

    ; $7EBE00[0x200] - possibly Free RAM

    ; Values related to Dungeon Headers:

    ; $7EC000 - 
        ; The dungeon header can have up to five destinations for you to travel to 
    ; $7EC001 - 
        ; These five addresses ($7EC000-$7EC004) hold the room numbers of these
    ; $7EC002 - 
        ; destinations. Note that you can only use this for rooms with numbers
    ; $7EC003 - 
        ; Less than 256.
    ; $7EC004[0x01] - 

    ; $7EC005 - 
        ; Tells us whether to do a "lights out" before room transitioning.

    ; $7EC006 - 
        ; Mirror for $7EC005. Chains things along really. If the last room
        ; had the "lights out" property, then when I return to it it
        ; should also, right?

    ; $7EC007[0x02] - 
        ; Related to $7EC011 in that it helps control the mosaic level as
        ; well as the stages of color filtering during
        ; a mosaic transition (forest to normal ow, etc)

    ; $7EC009[0x02] - 
        ; 0 when darkening the screen, 2 when lightening the screen (during color filtering)

    ; $7EC00B - 
        ; The target level of color filtering and mosaic for $7EC007 during mosaic screen transitions

    ; $7EC00D - 
        ; Countdown timer that, when it reaches zero, changes the set of tiles used in BG tile animation.
        ; Normally starts at 9 and changes at 0, but according to the code can start at 0x17 if certain overlays
        ; are used. It haven't been verified that those overlay numbers actually are used in the game, though.

    ; $7EC00F - 
        ; Determines which frame of animation to use for animated tiles. Range: $0 - $800, 
        ; ($400 increment)

    ; $7EC011 - 
        ; Mosaic "level" in screen transitions transitions.

    ; $7EC012 - 
        ; Only zeroed at one location, could be considered Free RAM if
        ; that is disabled. (The zeroing is done with $7EC011 in 16-bit
        ; mode.)

    ; $7EC013 - 
        ; Rupee sprite tile animation timer? (countdown)

    ; $7EC015 - 
        ; ????

    ; $7EC017 - 
        ; ???? Linked to $045A seems to determine fixed color +/-

    ; $7EC018 - 
        ; Free RAM

    ; $7EC019[0x06] - 
        ; Array of palette filter settings that get temporarily stored to $7EC007 for Agahnim's sprite.
    ; $7EC01F[0x06] - 
        ; Array of palette filter settings that get temporarily stored to $7EC007 for Agahnim's sprite.

    ; $7EC025 - 
        ; Free RAM

    ; $7EC100 - 
        ; Mirror of $040A

    ; $7EC102 - 
        ; Mirror of $1C

    ; $7EC104 - 
        ; Mirror of $E8
    ; $7EC106 - 
        ; Mirror of $E2

    ; $7EC108 - 
        ; Mirror of $20
    ; $7EC10A - 
        ; Mirror of $22

    ; $7EC10C - 
        ; Mirror of $8A ; is this wrong? I don't ever see it changing.
    ; $7EC10E - 
        ; Mirror of $84

    ; $7EC110 - 
        ; Mirror of $0618
    ; $7EC112 - 
        ; Mirror of $061C
    ; $7EC114 - 
        ; Mirror of $0600
    ; $7EC116 - 
        ; Mirror of $0602
    ; $7EC118 - 
        ; Mirror of $0604
    ; $7EC11A - 
        ; Mirror of $0606
    ; $7EC11C - 
        ; Mirror of $0610
    ; $7EC11E - 
        ; Mirror of $0612
    ; $7EC120 - 
        ; Mirror of $0614
    ; $7EC122 - 
        ; Mirror of $0616

    ; $7EC124 - 
        ; Mirror of $0AA0
    ; $7EC125 - 
        ; Mirror of $0AA1
    ; $7EC126 - 
        ; Mirror of $0AA2
    ; $7EC127 - 
        ; Mirror of $0AA3

    ; $7EC128 - 
        ; Free RAM?

    ; $7EC12A - 
        ; Mirror of $0624
    ; $7EC12C - 
        ; Mirror of $0626
    ; $7EC12E - 
        ; Mirror of $0628
    ; $7EC130 - 
        ; Mirror of $062A

    ; $7EC132 - 
        ; Free RAM?

    ; $7EC140 - 
        ; Mirror of $040A, alternate overworld area number

    ; $7EC142 - 
        ; Mirror of $1C
    ; $7EC143 - 
        ; Mirror of $1D

    ; $7EC144 - 
        ; Mirror of $00E8, BG1 V scroll value
    ; $7EC146 - 
        ; Mirror of $00E2, BG1 H scroll value

    ; $7EC148 - 
        ; Mirror of $0020, Link's Y coordinate
    ; $7EC14A - 
        ; Mirror of $0022, Link's X coordinate

    ; $7EC14C - 
        ; Mirror of $008A, overworld area number 
    ; $7EC14E - 
        ; Mirror of $0084, ????

    ; $7EC150 - 
        ; Mirror of $0618, Camera's Y coordinate lower bound
    ; $7EC152 - 
        ; Mirror of $061C, Camera's X coordinate lower bound
    ; $7EC154 - 
        ; Mirror of $0600
    ; $7EC156 - 
        ; Mirror of $0602
    ; $7EC158 - 
        ; Mirror of $0604
    ; $7EC15A - 
        ; Mirror of $0606
    ; $7EC15C - 
        ; Mirror of $0610
    ; $7EC15E - 
        ; Mirror of $0612
    ; $7EC160 - 
        ; Mirror of $0614
    ; $7EC162 - 
        ; Mirror of $0616

    ; $7EC164 - 
        ; Mirror of $0AA0
    ; $7EC165 - 
        ; Mirror of $0AA1, (blockset for dungeon entrance)
    ; $7EC166 - 
        ; Mirror of $0AA2
    ; $7EC167 - 
        ; Mirror of $0AA3

    ; $7EC168 - 
        ; ???? See pre dungeon mode
    ; $7EC16A - 
        ; Mirror of $0624
    ; $7EC16C - 
        ; Mirror of $0626
    ; $7EC16E - 
        ; Mirror of $0628
    ; $7EC170 - 
        ; Mirror of $062A
    ; $7EC172 - 
        ; Orange/blue barrier state
    ; $7EC174 - 
        ; Mirror of $86
    ; $7EC176 - 
        ; Mirror of $88
    ; $7EC178 - 
        ; Free RAM?

    ; $7EC180 - 
        ; Mirror of $E2
    ; $7EC182 - 
        ; Mirror of $E8
    ; $7EC184 - 
        ; Mirror of $20
    ; $7EC186 - 
        ; Mirror of $22

    ; $7EC188 - 
        ; Mirror of $0600
    ; $7EC18A - 
        ; Mirror of $0604
    ; $7EC18C - 
        ; Mirror of $0608
    ; $7EC18E - 
        ; Mirror of $060C
    ; $7EC190 - 
        ; Mirror of $0610
    ; $7EC192 - 
        ; Mirror of $0612
    ; $7EC194 - 
        ; Mirror of $0614
    ; $7EC196 - 
        ; Mirror of $0616
    ; $7EC198 - 
        ; Mirror of $0618
    ; $7EC19A - 
        ; Mirror of $061C

    ; $7EC19C - 
        ; Mirror of $A6
    ; $7EC19E - 
        ; Mirror of $A9

    ; $7EC1A0 - 
        ; Free RAM?

    ; $7EC1A6 - 
        ; Mirror of $2F
    ; $7EC1A8 - 
        ; Mirror of $0476
    ; $7EC1AA - 
        ; Mirror of $A4

    ; $7EC1AC - 
        ; Free RAM?

    ; $7EC200 - 
        ; Mirror of $E0
    ; $7EC202 - 
        ; Mirror of $E2
    ; $7EC204 - 
        ; Mirror of $E6
    ; $7EC206 - 
        ; Mirror of $E8

    ; $7EC208 - 
        ; Mirror of $0414

    ; $7EC209 - 
        ; Free RAM

    ; $7EC20A - 
        ; Mirror of $0AB6
    ; $7EC20B - 
        ; Mirror of $0AB8
    ; $7EC20C - 
        ; Mirror of $0AB7
    ; $7EC20D - 
        ; Free RAM?
    ; $7EC20E - 
        ; Mirror of $0AA1
    ; $7EC20F - 
        ; Mirror of $0AA3
    ; $7EC210 - 
        ; Mirror of $0AA2
    ; $7EC211 - 
        ; Mirror of $1C
    ; $7EC212 - 
        ; Mirror of $1D

    ; $7EC213 - 
        ; Mirror of $8A ; Only written to when exiting a dungeon ; This is incorrect
        ; it is also written to on warp.
    ; $7EC215 - 
        ; Mirror of $84
    ; $7EC217 - 
        ; Mirror of $88
    ; $7EC219 - 
        ; Mirror of $86

    ; $7EC21B - 
        ; Mirror of $0418
    ; $7EC21D - 
        ; Mirror of $0410
    ; $7EC21F - 
        ; Mirror of $0416

    ; $7EC221 - 
        ; Mirror of $011A or $7EC007
    ; $7EC223 - 
        ; Mirror of $011C or $7EC009

    ; $7EC225 - 
        ; Mirror of $99
    ; $7EC226 - 
        ; Mirror of $9A

    ; $7EC227 - 
        ; Mirror of $0130
    ; $7EC228 - 
        ; Mirror of $0131

    ; $7EC229 - 
        ; Mirror of $9B

    ; $7EC22A - 
        ; Free RAM

    ; $7EC230 - 
        ; related to the VWF? $7EC22F might be part of this too...

    ; $7EC2F0 - 
        ; ???? Free RAM?

    ; These are set when new graphics are loaded using $0AA2
    ; $7EC2F8 - 
        ; Cached value for subset 0 of secondary bg graphics
    ; $7EC2F9 - 
        ; Cached value for subset 1 of secondary bg graphics
    ; $7EC2FA - 
        ; Cached value for subset 2 of secondary bg graphics
    ; $7EC2FB - 
        ; Cached value for subset 3 of secondary bg graphics

    ; These are set when new graphics are loaded using $0AA3
    ; $7EC2FC - 
        ; Sprite Graphics Subset 0
    ; $7EC2FD - 
        ; Sprite Graphics Subset 1
    ; $7EC2FE - 
        ; Sprite Graphics Subset 2
    ; $7EC2FF - 
        ; Sprite Graphics Subset 3

    ; $7EC300[0x200] - Auxiliary palette buffer. Probably used for manipulations of the palette that would be cause graphical glitches if applied every frame.

    ; $7EC500[0x200] - Main palette buffer (512 bytes) 
        ; Palette Data that will get written to CGRAM (512 bytes) whenever $7E0015 is nonzero.
        ; The following is a list of tile types found in each palette slot.
        ; Extra Info:
        ; (BP-<number> means background palette <number> and SP-<number> means sprite palette <number>.
        ; "first half" indicates the first 8 colors of a 4bpp palete, and "second half" indicates the latter 8 colors.
        ; Note, however, that the first color of the "first half" palettes are never actually displayed because the hardware treats them as transparent.
        ; HUD-<number> indicates a 4 color palette used with the 2bpp heads up display graphics. <number> ranges from 0 to 7.
        ; Again, only the last 3 colors are displayed as the first color in each HUD palette is considered transparent.
        ; Palettes are listed in order of appearance.)
        ; HUD-0        ;    - Arrow icon and blank item box.
        ; HUD-1        ;    - Numbers, hearts, the "Life" icon, and the Floor Indicator.
        ; HUD-2        ;    - Key icon, outline of magic bar and item box, and the two dashes on either side of the "Life" icon.
        ; Also the border of the dialogue window
        ; HUD-3        ;    - Bomb icon
        ; HUD-4        ;    - ????
        ; HUD-5        ;    - Pegasus boots on menu window
        ; HUD-6        ;    - Dialogue text,
        ; HUD-7        ;    - Magic meter (green) and rupee icon
        ; BP-0 and BP-1       - HUD: The HUD could also be refered to as the first 2 rows of the background palettes.
        ; BP-2 (first half)   - Overworld:  Green / Tan ground, most of the rock and related colors on Death Mountain
        ; Dungeons:   Misc things in dungeons, like edges of pits, parts of doors, boundaries for doors, boundaries of torches
        ; BP-2 (second half)  - Overworld:  Houses, urns, tops of wooden gates, 
        ; Dungeons:   Walls / doors in dungeons, houses on overworld
        ; BP-3 (first half)   - Overworld:  Secondary ground color, borders of certain paths, like in desert.
        ; Dungeons:   Torches in dungeons, pots, statues, orange switch blocks
        ; BP-3 (second half)  - Overworld:  Statues, particular parts of rocks, paths and outlines of stone paths
        ; Dungeons:   Primary floor colors
        ; BP-4 (first half)   - Overworld:  particular parts of rocks
        ; Dungeons:   doorway statue in dungeons
        ; BP-4 (second half)  - Overworld:  Green trees, cacti
        ; Dungeons:   parallax floor below in dungeons, dungeon wall border, woods seen from high above on Death Mountain
        ; BP-5 (first half)   - Animated tiles in overworld, beds, chairs tables in indoors
        ; BP-5 (second half)  - Overworld:  Pathway in Kakkariko and shrub hedges, overlays using color addition (fog in forest, lava in dark world)
        ; Dungeons:   Dungeon entrance floor
        ; BP-6 (first half)   - Overworld:  Bushes, fences, grass, and the ground bushes and grass leave behind, signs
        ; Dungeons:   Chests, candles in fortune teller huts, blue switch blocks
        ; BP-6 (second half)  - Overworld:  Tower of Hera, some parts above doors, master sword platform, small trees, red trees, Sahasralah's house.
        ; Dungeons:   Rug in smithy house, BG1 floor
        ; BP-7 (first half)   - Pyramid of Power, Dark Palace, Blue House roofs, warp tiles / cloud tiles. Seems to be an important palette.
        ; Dungeon: and tiles related to chests tiles in dungeons
        ; BP-7 (second half)  - Overworld:  cloud tiles (some), rope bridges
        ; Dungeons:   Ceilings
        ; SP-0 (first half)   - Sanctuary and Hyrule Castle Mantle, old guy at the bar in Kakkariko's body,
        ; weird head looking things at the entrance to the Desert Palace, bombos and ether tablets, intro sword
        ; SP-0 (second half)  - heavy rocks
        ; SP-1 (first half)   - apples from trees, part of master sword beam, grass around your legs, off color bushes
        ; SP-1 (second half)  - red rupees, small hearts, red potion in shops, some shadows, link's bow
        ; SP-2 (first half)   - numerous ancillae (dash dush from boots, sparkles, death / transformation poof), warp whirlpool
        ; SP-2 (second half)  - blue rupees
        ; SP-3 (first half)   - red soldiers, bees, 
        ; SP-3 (second half)  - usually set to all dark grey colors, but can be swapped with SP-5 (second half)
        ; SP-4 (first half)   - fairys, blue soldiers, chickens, green soldier shields, crows, lumberjack saw
        ; SP-4 (second half)  - green rupees, green enemy bombs, some shadows, magic decanters
        ; SP-5 (first half)   - palette determined by $0AAD, so varies by area / room
        ; SP-5 (second half)  - Link's Sword (first three colors) and Shield (last four colors)
        ; SP-6 (first half)   - palette determined by $0AAE, so varies by area / room
        ; SP-6 (second half)  - throwable items like bushes, pots, rocks, signs, and the pieces all of those shatter into
        ; skulls that lurk in the ground under bushes
        ; SP-7 (full)        ;  - Link's body palette, including his glove color

    ; $7EC700[0x14A]  - The HUD tile indices buffer. (330 bytes)
        ; ; $7EC7F2 - 
        ; floor indicator (top two tiles)
        ; ; $7EC782 - 
        ; floor indicator (bottom two tiles)

    ; $7EC880[0x80]   - 
    ; $7EC900[0x1F00] - seemingly Free RAM (nearly 8K!)

    ; $7EE800[0x800]  - (Polyhedral)
        ; Buffer for 3D Triforce or crystal sprite graphics. The graphics are
        ; generated on the fly by the polyhedral thread when active.

    ; $7EF000[0x500] - Save Game Memory, which gets mapped to a slot in SRAM when
        ; you save your game. SRAM slots are at $70:0000, $70:0500,
        ; and $70:0A00. They are also mirrored in the next three
        ; slots. See the SRAM documentation for more details.

    ; $7EF500 - 
        ; Possibly Free RAM

    ; $7EF580[0x280] - (Dungeon) For items under pots, this keeps track of which ones have been revealed in a given room
        ; (array probably resets on reentrance to the dungeon or mirror usage)

    ; $7EF800[0x100] - 
        ; Stores the overworld tilemap address for a tile that has been modified.
        ; Seems to support up to 0x80 different tiles.
        ; At first I thought this was for knowing what to reinstate when the screen
        ; scrolls on larger overworld areas, but that doesn't seem to be the case.
        ; The index into this table is $04AC

    ; $7EF900 - 
        ; Free RAM?

    ; $7EF940[0x200] - (dungeon) moveable block data (persistent across rooms and only regenerates upon dungeon reentry or mirror)
        ; In the original game, only 0x18C of these bytes are filled with actual block data.
        ; Each block entry consists of 2 16-bit values:
        ; The first is the room that the block exists in.
        ; The second is the tilemap address of the block.
        ; If the tilemap address is from 0x0000 to 0x1FFF, then it's on BG2
        ; If it's from 0x2000 to 0x3FFF, the block is on BG1.
        ; This value is always anded with 0x3FFF, forcing the block to one BG or the other.

    ; $7EFA00[0x200] - (Overworld)
        ; Note that this clashes with the block data

    ; $7EFB40[0x180] - (dungeon) torch data (persistent across rooms)
        ; Each torch entry consists of 2 16-bit values:        ; 
        ; The first word is the room that the torch exists in.
        ; The second

    ; $7EFCC0 - 
        ;  Each byte is the sprite graphics set to use for each overworld area. 

    ; $7EFD40 - 
        ;  (Overworld)
        ; Each byte is the sprite palette set to use for each overworld area.

    ; $7EFDC0 - (Free, ZScream)
        ; Free RAM?
        ; Reserved by ZS - ExpandedSpritePalArray - Used as an extension of
        ; $7EFD40.

    ; $7EFE00[0x200] - CHR to Tile Attribute table. Each byte tells the game how Link interacts with the each CHR type.
        ; After the tilemaps are created from loading objects,
        ; the game then uses this table to translate CHR values into behavior types, and creates behavior tables for BG1 and BG2.
        ; As an example, let's say the CHR value for a particular tile in the tilemap was 0x04.
        ; In this lookup table, that would be the 5th byte (since it starts at 0), and you'd find the behavior type for that CHR to be 0x02.
        ; CHR values 0x140 through 0x1BF are loaded with behaviors that vary depending on the current value of $0AA2, the secondary graphics index.
        ; See $7F2000 and $7F3000 for details on tile attributes in dungeons.
        ; Also see routine $0717D9 in the Banks files (if you have them) and $71659 in Zelda3_ROM.log.
}
endstruct

; ===============================================================================

struct WRAM $7F0000
{
    ; ===========================================================================
    ; Start of bank 0x7F
    ; ===========================================================================

    ; $7F0000[0x2000] -   (NMI)

        ; Decompression buffer for CHR updates.

    ; $7F0000[0x7E0] -    tile index buffer for text

    ; $7F0000[0x850] - no idea

    ; $7F07E0[???] - ????

    ; $7F1200[0x800] -    (Messaging) Text buffer for character data, using pointers
                        ; loaded from the table at $7F71C0


    ; $7F2000[0x2000] -   at some point carries the tile map data for the rain overlay.

    ; $7F2000[0x1000] -   (Dungeon)
        ; BG2 tile attribute/collision table - (after the level/room has loaded), tile information for the room/map.
        ; In particular tells the game how to handle each 8x8 tile.
        ; For example, a chest will have the value 0x58 (or something similar) in 4 different locations, interlaced of course.
        
        ; List of Tile types:
        
        ; 0x00 - normal?
        ; 0x01 - collide
        ; 0x02 - ???
        ; 0x03 - ???? what is this?
        
        ; 0x08 - swim / deep water
        ; 0x09 - shallow water (not swimmable)
        
        ; 0x0A - ????
        
        ; 0x0B - ???? 
        
        ; 0x0C - moving floor (Mothula's room)
        ; 0x0D - spike floor (hurts)
        ; 0x0E - ice floor
        ; 0x0F - more ice floor?
        
        ; 0x1C - top of water staircase
        ; 0x1D - in room staircase
        ; 0x1E - in room staircase
        ; 0x1F - in room staircase
        
        ; 0x20 - Pit / Hole tiles
        
        ; 0x21 - ????
        
        ; 0x22 - stairs that slow you down
        
        ; 0x23 - Lower half of trigger tile (Object 1.1.0x35 also uses it, but it seems like a broken mess)
        ; 0x24 - Upper half of trigger tile
        
        ; 0x26 - Boundary tile for In-floor inter-room staircases
        ; 0x27 - white statues (dungeons) / fences (overworld)
        
        ; 0x28 - Ledge leading up
        ; 0x29 - Ledge leading down
        ; 0x2A - Ledge leading left
        ; 0x2B - Ledge leading right
        ; 0x2C - Ledge leading up + left
        ; 0x2D - Ledge leading down + left
        ; 0x2E - Ledge leading up + right
        ; 0x2F - Ledge leading down + right
        
        ; 0x30 - Up Staircase to room 1  of 5
        ; 0x31 - Up Staircase to room 2 ( " )
        ; 0x32 - Up Staircase to room 3 ( " )
        ; 0x33 - Up Staircase to room 4 ( " )
        
        ; 0x34 - Down Staircase to room 1  of 5
        ; 0x35 - Down Staircase to room 2 ( " )
        ; 0x36 - Down Staircase to room 3 ( " )
        ; 0x37 - Down Staircase to room 4 ( " )
        
        ; 0x38 - Boundary tile for straight up inter-room staircases
        ; 0x39 - Boundary tile for sraightt up inter-room staircases
        
        ; 0x3A - Star switch tile
            ; (At load time, the inactive star tiles have this
            ; attribute, but once the state has swapped these tiles
            ; become active.)
            
        ; 0x3B - Star switch tile
            ; (Active star tiles have this attribute at load time.)
        
        ; 0x3C - ????
        
        ; 0x3D - inter-floor staircases?
        ; 0x3E - inter-floor staircases?
        ; 0x3F - inter-floor staircases?
        
        ; 0x40 - Thick Grass (and smashed in moles?)
        
        ; 0x42 - Gravestone
        
        ; 0x44 - Spike Block (dungeon) / Cactus (overworld)
        
        ; 0x48 - (overworld) Normal blank ground
        ; 0x4A - ????
        
        ; 0x4B - Orange Warp Tile (Dungeons) / Blue Warp Tile (Overworld)
        
        ; 0x4C - ????
        ; 0x4D - ????
        ; 0x4E - Mountain rock tile found in only a few select areas
        ; 0x4F - Mountaon rock tile found in only a few select areas
        
        ; 0x50 - (overworld) bush
        ; 0x51 - (overworld) off color bush
        ; 0x52 - (overworld) small light rock
        ; 0x53 - (overworld) small heavy rock
        ; 0x54 - (overworld) sign
        ; 0x55 - (overworld) large light rock
        ; 0x56 - (overworld) large heavy rock
        ; 0x57 - (overworld) rock pile
        
        ; 0x58 - chest 0
        ; 0x59 - chest 1
        ; 0x5A - chest 2
        ; 0x5B - chest 3
        ; 0x5C - chest 4
        ; 0x5D - chest 5
        
        ; 0x5E - upward staircase tile
        
        ; 0x61 - 
        
        ; 0x60 - Blue Rupee Tile (n.b. Not a sprite tile in this case!)
        
        ; 0x62 - bombable cracked floor
        
        ; 0x63 - minigame chests?
        
        ; 0x66 - blue / orange block that is down
        ; 0x67 - blue / orange block that is up
        
        ; 0x68 - conveyor belt
        ; 0x69 - conveyor belt
        ; 0x6A - conveyor belt
        ; 0x6B - conveyor belt
        
        ; 0x70 - pot or bush (or mole?)
        ; 0x71 - pot or bush
        ; 0x72 - pot or bush
        ; 0x73 - pot or bush
        ; 0x74 - pot or bush
        ; 0x75 - pot or bush
        ; 0x76 - pot or bush
        ; 0x77 - pot or bush
        ; 0x78 - pot or bush
        ; 0x79 - pot or bush
        ; 0x7A - pot or bush
        ; 0x7B - pot or bush
        ; 0x7C - pot or bush
        ; 0x7D - pot or bush
        ; 0x7E - pot or bush
        ; 0x7F - pot or bush
        
        ; 0x80 - open door?
        
        ; 0x89 - (dungeon) Room Link door
        
        ; 0x8E - (dungeon) Overworld Link door (exit to Overworld)
        ; 0x8E - (overworld) unused?
        
        ; 0x90 - screen transition with BG toggle (BG1 <-> BG2)
        ; 0x91 - screen transition with BG toggle (BG1 <-> BG2)
        ; 0x92 - screen transition with BG toggle (BG1 <-> BG2)
        ; 0x93 - screen transition with BG toggle (BG1 <-> BG2)
        ; 0x94 - screen transition with BG toggle (BG1 <-> BG2)
        ; 0x95 - screen transition with BG toggle (BG1 <-> BG2)
        ; 0x96 - screen transition with BG toggle (BG1 <-> BG2)
        ; 0x97 - screen transition with BG toggle (BG1 <-> BG2)
        
        ; 0xA0 - screen transition with dungeon toggle
        ; 0xA1 - screen transition with dungeon toggle
        ; 0xA2 - screen transition with dungeon toggle
        ; 0xA3 - screen transition with dungeon toggle
        ; 0xA4 - screen transition with dungeon toggle
        ; 0xA5 - screen transition with dungeon toggle
        
        ; 0xB0 - Cane of Somaria line (up/down)
        ; 0xB1 - Cane of Somaria line (left/right)
        ; 0xB2 - ???
        ; 0xB6 - Cane of Somaria line node (question mark shaped)
        
        ; 0xBE - Pipe tile?
        
        ; 0xC0 - Torch 0x00
        ; 0xC1 - Torch 0x01
        ; 0xC2 - Torch 0x02
        ; 0xC3 - Torch 0x03
        ; 0xC4 - Torch 0x04
        ; 0xC5 - Torch 0x05
        ; 0xC6 - Torch 0x06
        ; 0xC7 - Torch 0x07
        ; 0xC8 - Torch 0x08
        ; 0xC9 - Torch 0x09
        ; 0xCA - Torch 0x0A
        ; 0xCB - Torch 0x0B
        ; 0xCC - Torch 0x0C
        ; 0xCD - Torch 0x0D
        ; 0xCE - Torch 0x0E
        ; 0xCF - Torch 0x0F
        
        ; 0x0D0 - ????

        ; 0xF0 - Key door 1
        ; 0xF1 - Key door 2
        ; 0xF2 - Key door 3
        ; 0xF3 - Key door 4
        ; 0xF4 - ????

    ; $7F3000[0x1000] -   Tile attribute/collision table for BG1. Same as $7F2000 but for a different background.

    ; $7F4000[0x800] -    Decompression buffer for.... sprite stats and perhaps other
                        ; crap too.
    ; $7F5000[0x800] -    free ram

    ; $7F5800[0x0C] - (HappinessPondRupees)
        
        ; Y speed of rupee.

    ; $7F580A[0x0C] - (HappinessPondRupees)
        
        ; X speed of rupee.

    ; $7F5818[0x0C] - (HappinessPondRupees)
        
        ; Z speed of rupee.

    ; $7F5824[0x0C] - (HappinessPondRupees)
        
        ; Low byte of rupee's Y coordinate.

    ; $7F5830[0x0C] - (HappinessPondRupees)
        
        ; High byte of rupee's Y coordinate.

    ; $7F583C[0x0C] - (HappinessPondRupees)
        
        ; Low byte of rupee's X coordinate.

    ; $7F5848[0x0C] - (HappinessPondRupees)
        
        ; High byte of rupee's X coordinate.

    ; $7F5860[0x0C] - (HappinessPondRupees)
        
        ; Countdown autotimer.
        
    ; $7F586C[0x0C] - (HappinessPondRupees)
        
        ; Indicates whether this rupee is active or not.

    ; $7F586E[0x02] - (HappinessPondRupees)
        
        ; Mysteriously unallocated... there's a gap

    ; $7F587A[0x0C] - (HappinessPondRupees)
        
        ; Animation index for splash state of the rupee.

    ; $7F5886[0x0C] - (HappinessPondRupees)
        
        ; Subpixel portion of rupee's Y coordinate.

    ; $7F5892[0x0C] - (HappinessPondRupees)
        
        ; Subpixel portion of rupee's X coordinate.

    ; $7F589E[0x0C] - (HappinessPondRupees)
    
        ; Subpixel portion of rupee's Z coordinate.

    ; $7F58AA[0x0C] - (HappinessPondRupees)
        
        ; 0 - In item state.
        ; 1 - In splash state.
        ; 2 - Scheduled for deactivation.

    ; $7F5817[0x08] - (BreakTowerSeal)
        
        ; Low byte of Y coordinate of the crystals. Note that this has 8 entries,
        ; though only 7 crystals are in the game both plot-wise and in general.

    ; $7F581F[0x08] - (BreakTowerSeal)
        
        ; High byte of Y coordinate of the crystals. Note that this has 8 entries,
        ; though only 7 crystals are in the game both plot-wise and in general.

    ; $7F5827[0x08] - (BreakTowerSeal)
        
        ; Low byte of X coordinate of the crystals. Note that this has 8 entries,
        ; though only 7 crystals are in the game both plot-wise and in general.

    ; $7F582F[0x08] - (BreakTowerSeal)
        
        ; High byte of X coordinate of the crystals. Note that this has 8 entries,
        ; though only 7 crystals are in the game both plot-wise and in general.

    ; $7F5837[0x18] - (BreakTowerSeal)

        ; Animation index for the sparkles that are generated near the swirling
        ; crystals.

    ; $7F584F[0x18] - (BreakTowerSeal)
        
        ; Low byte of Y coordinate for the sparkles that are generated near the
        ; swirling crystals.

    ; $7F5867[0x18] - (BreakTowerSeal)
        
        ; High byte of Y coordinate for the sparkles that are generated near the
        ; swirling crystals.

    ; $7F587F[0x18] - (BreakTowerSeal)
        
        ; Low byte of X coordinate for the sparkles that are generated near the
        ; swirling crystals.

    ; $7F5897[0x18] - (BreakTowerSeal)
        
        ; High byte of X coordinate for the sparkles that are generated near the
        ; swirling crystals.

    ; $7F58AF[0x18] - (BreakTowerSeal)
        
        ; Countdown timer for the sparkles generated near the swirling crystals.
        ; It's exact purpose is to provide the delay between changes of chr
        ; and property states for the crystals (See $7F5837)

    ; $7F5934[0x01] - (BombosSpell)
        
        ; Overall state indicator for the Bombos Spell.
        ; Only takes on values 0 through 2, but needs more research to find out what
        ; they mean.
        
        ; 0 - Spawning of flame columns as they expand out.
        ; 1 - Wrap up flame column animation then transition to the blast phase.
        ; 2 - Blast phase

    ; $7F5935[0x10] - (BombosSpell)
        
        ; Animation index of Bombos blasts (explosions). Ranges from 0 to 8.
        ; 8 indicates an inactive state waiting to be reset.
        
    ; $7F5B00[0xA0] -

        ; Array of sound settings for overworld areas. Each entry (byte) has the
        ; following format:
        
        ; aaaammmm
        
            ; aaaa - ambient sound effect number to play in that area ($012D).
            ; mmmm - song number to play in that area ($012C).
        
        ; This array is preloaded with differing values depending on which stage of
        ; the game you're in. The stages are determined by $7EF3C5.
        ; (See $3C5 in Zelda_3_SRM.log) 

    ; $7F5BA0[0x60] -    free ram

    ; $7F6000[0x1000] -  enemy damage related

    ; $7F7000[0x1C0] -    Used to generate the HDMA table that the intro and outro spotlight effect uses

    ; $7F71C0[0x4A7] -    text / dialogue pointers (all of them!). Each one is a 3 byte long pointer.

    ; $7F7667[0x6719] -   free ram

    ; $7FDD80[0x200] -    

        ; Serves as a temporary buffer for storing a copy of the current palette buffer.
        ; Sometimes the contents of $7EC500 gets stored here, and other times it's $7EC300
        ; being preserved. The general idea here is that the game hopes to eventually
        ; (optionally) restore the palette to this set of colors later.

    ; $7FDE00[0x180?] -   ???

    ; $7FDF80[0x0280] -   (indoors) I think this is used to describe which rooms have had their sprites loaded (while in a dungeon)
    ; $7FDF80[0x1000] -   (outdoors) Memory region that indicates where sprites are in the currently loaded overworld map (which Tile16 tile they're on)

    ; $7FE200 - 

    ; $7FEF80[0x200] - 
        ; death status for the overworld sprites?
        ; Flags overworld sprite deaths/enemies already spawned.

    ; $7FF180[0x680] - 
        ; free ram? Can't be 100% certain yet.

    ; $7FF800[0x1E] - (Garnish)
        
        ; Mostly superficial graphical entities (hence, "Garnish"). The only
        ; one that is known to damage the player are the Ganon Bat Flames.
        ; 0x00 - Garnish is considered inactive if it has this value.
        ; 0x01 - Winder fireball trails (which is why only the front fireball
        ;        of the Winder is harmful to the player).
        ; 0x02 - Mothula Beam Trail.
        ; 0x03 - Falling tile? Or the effect after the tile has falling of
        ;        it disappearing?
        ; 0x04 - Seems to be the trailing portions of the laser beams that
        ;        laser eyes shoot.
        ; 0x05 - one sparkling point produced when you freeze an enemy and as 
        ;         while it's frozen periodically
        ; 0x06 - Zoro Dander. (Dust that trails behind them.)
        ; 0x07 - Kholdstare nebule trails.
        ; 0x08 - Fireball sprite from zora or evil face things. Maybe the trails
        ;        of those instead?
        ; 0x09 - Something to do with Vitreous... maybe his lightning
        ; 0x0A - bush clippings scattering (also used for grass)
        ;        Update: trying to figure out how I ever thought this was the
        ;        case...
        ; 0x0B - Pirogusu splashes.
        ; 0x0C - Trinexx related...?
        ; 0x0D - Invalid, don't use this animation as it will certainly crash the
        ;        game. (It's a null pointer)
        ; 0x0E - Trinexx related... ?
        ; 0x0F - Blind related... maybe has to do with his laser eye shot.
        ; 0x10 - Something to do with Trinexx... perhaps fire or ice blasts.
        ;        Also related to Ganon's firebats that spawn fireballs.
        ;        I think it's pretty clear it's those fireballs
        ; 0x11 - Spawned from special animation 0x0E...
        ; 0x12 - A faster sparkle
        ; 0x13 - The Ganon bat smashing into the pyramid of power
        ; 0x14 - Running Man dash poofs
        ; 0x15 - Arghus splashes?
        ; 0x16 - Scattering pieces of a pot, bush, grass, sign, rock, or related
        ;        tile objects being broken.

    ; $7FF81E[0x1E] - (Garnish)
        
        ; Low byte of Y coordinate.

    ; $7FF83C[0x1E] - (Garnish)
        
        ; Low byte of X coordinate.
        
    ; $7FF85A[0x1E] - (Garnish)
        
        ; High byte of Y coordinate.

    ; $7FF878[0x1E] - (Garnish)
        
        ; High byte of X coordinate.

    ; $7FF896[0x1E] - (Garnish)
        
        ; Y velocity of object.
        
    ; $7FF8B4[0x1E] - (Garnish)
        
        ; X velocity of object.

    ; $7FF8D2[0x1E] - special animation unknown 3
    ; $7FF8F0[0x1E] - special animation unknown 4

    ; $7FF90E[0x1E] - (Garnish)
        
        ; Countdown timer. Most Garnish objects just self terminate once this
        ; counts down.

    ; $7FF92C[0x1E] - (Garnish)
        
        ; The index of the object's parent sprite object, if applicable.
        
        ; Some garnish objects use this as the floor designator, but they are far
        ; in the minority. Most use $7FF968 instead.
        
    ; $7FF94A[0x1E] - special animation unknown 5

    ; $7FF968[0x1E] - (Garnish)
        
        ; Floor selector for garnish objects. Analogous to the the kinds of config
        ; data that Ancilla ( $0C7C, X ) and Sprite ( $0F20, X ) have.
        
        ; 0 - BG2
        ; 1 - BG1
        
    ; $7FF986[0x1E] - special animation unknown 7
    ; $7FF9A4[0x1E] - special animation unknown 8

    ; $7FF9C2[0x10] - (Sprite, Garnish?)
        
        ; Sprite tile interaction value. Acquires its value from $0FA5.

    ; $7FF9D2[0x2C] - Free ram?

    ; $7FF9FE[0x1E] - (Garnish)
        
        ; special animation unknown B

    ; Holdable objects

    ; $7FFA1C[0x10] - Array that seems to handle the objects you hold above your head?
    ; $7FFA2C[0x10] - 
    ; $7FFA3C[0x10] - Indicates stunned and frozen sprite?
    ; $7FFA4C[0x10] -
    ; $7FFA5C[0x10] -
    ; $7FFA6C[0x10] -
    ; $7FFA7C[0x10] -
    ; $7FFA8C[0x10] -
    ; $7FFA9C[0x10] -
    ; $7FFAAC[0x10] -
    ; $7FFABC[0x10] - 

        ; ????

    ; $7FFACC[0x10] -
    ; $7FFADC[0x10] -
    ; $7FFAEC[0x10] - free ram?
    ; $7FFAFC[0x10] - free ram?
    ; $7FFB0C[0x10] - free ram?
    ; $7FFB1C[0x10] - used, but unknown
    ; $7FFBDC[0x10] - used, but unknown
    ; 
    ; most of these seem to be referenced for Helmasaur King's tail (maybe other bosses too)

    ; $7FFC00[??] - unknown
    ; $7FFC80[??] - unknown

    ; $7FFC9C[0x10?] - used, but unknown

    ; $7FFD00[??] - unknown

    ; $7FFD5C[0x01] - apparently Ganon related 
    ; $7FFD68[0x01] - apparently Ganon related

    ; $7FFC00[0x0080] - (Unknown)

        ; ????

    ; $7FFC80[0x0080] - (Unknown)

        ; ????

    ; $7FFD00[0x0080] - (Unknown)

        ; ????

    ; $7FFD80[0x0080] - unknown

        ; X coordinate low byte for laser sprites.

    ; $7FFE00[0x0080] -   (Statue Sentry)

        ; X coordinate high byte for laser sprites.

    ; $7FFE80[0x0080] -   (Statue Sentry)

        ; Y coordinate low byte for laser sprites.

    ; $7FFF00[0x0080] -   (Statue Sentry)

        ; Y coordinate high byte for laser sprites.

    ; $7FFE00[0x0100] -   (Lanmolas)

        ; Display of rock sprites, I think

    ; $7FFF00[0x0100] -   (Lanmolas)

        ; Lanmolas use it for display of its rock sprites, I think.

    ; -------------End of variables------------------------
    ; Routines:

    ; $333
    ; While this routine appears to be complicated and technical, it really serves two purposes.
    ; Depending upon the entry point to the routine, two 16 bit values will be written to VRAM. The value at $00 goes to $0000-$1FFF and the one in $02 goes to $6000-$67FF. That's it. The values are written non-incrementally, so it's just those two values getting written over and over again.

    ; $07C0
    ; Zeroes out the first $2000 bytes of WRAM.
    ; Checks the checksums on your save files to see if they are valid. Erases them if not.

    ; $00082E


    ; $0888
    ; Loads SPC with data at specified address

    ; $0901
    ; Sets up address for $8888
    ; Address = $198000 => $0C8000

    ; $093D
    ; Initializes the Screen

    ; $094A
    ; Saves your game.

    ; $07C0
    ; Sets up address for $8888
    ; Address = $1A9EF5 => $D1EF5

    ; $12A1
    ; Upon starting this routine, inspect the 8-bit value at the long address [$00], Y
    ; If it is positive, that value is stored at $04, Y is incremented, and the next value is stored at $03. Y increments.
    ; If the next value at [$00], Y is negative (AND 0x80 tells us this) then A will end up as 0x1, and 0x0 is the value was positive.
    ; This is stored at $07.
    ; The very same value is read in but this time we AND with 0x40, STA.b $05, and LSR three times.
    ; The AND left a nonzero result, we will have A = 0x80, and if not, A = 0x00.
    ; Ultimately either are ORed with 0x01 so we have A = 0x81 or 0x01.
    ; The 0x01 tells us data will be being transferred in Mode 2 (a la register $4310).
    ; Data from the source is written to $2118. 

    ; Summary:    1st Value read: XXXX XXXX (If negative, the SR exits) -> $04
                ; 2nd Value read: XXXX XXXX -> $03
                ; 3rd Value read: AXXX XXXX (A = 0: 


    ; $D81B
    ; If NOPed, you will not be able to pick up some types of pots in dungeons.

    ; $10054
    ; The subroutine is used to verify that all the save files are uncorrupted. Each save file has one mirrored slot 0xF00 bytes offset from the original. If the first file is corrupt and the mirror is fine, it will copy the mirror to the original and use it. Basically it checks if the 0x500 bytes in the slot add up to 0x5A5A. When save files are saved a checksum is calculated to make sure this constraint is met.

    ; $17EBB
    ; I'm going to generalize this subroutine because the data extraction method is cumbersome to figure out at a moment's glance. Sub $175F5 is used to get a sequence of codes, and after each code follows data to be put in memory at $7F4000, Y. Update: After some serious thought, I've begun to think of this as a decompression routine, possibly for OAM data.

    ; The way the data is handled depends on the three most significant bits of the code. The number of bytes to write is determined by the five least significant bits of the code plus one. Let this number be called R.

    ; [XXX | XXXXX]
    ; (Code), (R - 1)

    ; Example:
    ; [010 | 10001]
    ; Code = 010
    ; R = 10001 + 1 = 10010 = 18d (d for decimal)

    ; Codes:
    ; [000] : Write R bytes after the code. For instance, 03 11 12 13 14 would have you write 11, 12, 13, and 14 in succession into memory.

    ; [001] : Write the one byte after the code R times. 23 15 would make you write 15 four times into memory.

    ; [100], [110], [101] : After the code is a 16-bit index. This means copy memory from $7F4000 + (the Index). You will copy R bytes of course

    ; [010] : This code is used for repeatedly storing a 16-bit number, rather than the [001] case. Over all R bytes will still be written.

    ; [011] : Whatever value is picked after the code will be incremented (R - 1) times and written R times. 34 01 for example would write 01 02 03 04 05

    ; $6FE77-$6FFC0 Template for the status bar. That is, set of tile indices. When the game begins these are mapped to $7EC700-$7EC849

    ; $3E245 Controls Link's movement, i.e. his speeds and different movement events, such as swimming and dashing.

    ; ===========================================================================

    ; Credits / Citations / Helped With:

    ; Euclid: 

    ; - Figuring out what $1B[0x01] ($7E001B[0x01]) was for.
        
    ; - Finding the Overlay index $8C[0x01] ($7E008C[0x01]).
        
    ; - Purpose of $0202[0x01] ($7E0202[0x01])
        
    ; - Extra information regarding $02E4[0x01] ($7E02E4[0x01])
        ; Specifically, that it is set to 0x1A after you kill Ganon.
        
    ; - Documentation of $0CD2[x10] ($7E0CD2[0x10])

    ; assassin17:
        
    ; - Bits 'p' of $0BE0[0x10] ($7E0BE0[0x10]), prize pack from killing an enemy.
        
    ; - Bit 'd' of sprite varaible $0CAA[0x10] ($7E0CAA[0x10])
        ; Documentation is copied verbatim, for now.
    
    ; - Documentation of $0CF9[0x01] ($7E0CF9[0x01])

    ; PARCCC (of gshi, a PAR code community):

    ; - Documentation of $79 ($7E0079[0x01])


        ; link's starting position from zarby
    ; 0x039A37 ; Link LOW X Position
    ; 0x039A32 ; Link LOW Y Position
    ; 0x039A38 ; Link HIGH X Position reset(used to change quadrant) -1 to move left portion
    ; 0x039A33 ; Link HIGH Y Position reset(used to change quadrant) -1 to move top portion

    ; 0x02DE53 ; Link LOW X Position reset
    ; 0x02DE5D ; Link LOW Y Position reset
    ; 0x02DE58 ; Link HIGH X Position reset(used to change quadrant) -1 to move left portion
    ; 0x02DE62 ; Link HIGH Y Position reset(used to change quadrant) -1 to move top portion

    ; 0x0480BD ; Bed Sheet LOW X
    ; 0x0480B8 ; Bed Sheet LOW Y
    ; 0x0480BE ; High X(used to change quadrant) -1 to move left portion
    ; 0x0480B9 ; High Y(used to change quadrant) -1 to move top portion
}
endstruct

; ===============================================================================