INCLUDE Irvine32.inc

;CONSTANTS - Game board and dimensions
BOARD_W         EQU 100  ;this is width of the board(columns)
BOARD_H         EQU 29   ;height (rows)
MAX_W           EQU 200  ;biggest board on a big window
MAX_H           EQU 60
PANEL_W         EQU 19   ;stats panel width
STATS_X         EQU 101  ; stats display start, x-coordinate (from the right side)
SCREEN_W        EQU 120  ; total console width(board+ stats panel)
SCREEN_H        EQU 30   ;total console height
orange          EQU 6    ;color 6 (brown) gets turned into orange at startup
HS_BUF_SIZE     EQU 600  ;max bytes we read from highscores.txt
FUEL_MAX        EQU 1500 ;moves on a full tank
SPEED_TICKS     EQU 150  ;frames the speed boost lasts (about 10 sec)
FREEZE_TICKS    EQU 100  ;frames the freeze lasts (about 7 sec)
KEY_COUNT       EQU 12   ;icons in the key

; bonus kinds
BT_POINTS       EQU 0
BT_FUEL         EQU 1
BT_SHIELD       EQU 2
BT_SPEED        EQU 3
BT_FREEZE       EQU 4

; which cells around a cell are road (DecorateBoard)
NB_L            EQU 1
NB_R            EQU 2
NB_U            EQU 4
NB_D            EQU 8
NB_L2           EQU 16
NB_R2           EQU 32
NB_U2           EQU 64
NB_D2           EQU 128
NB_UL           EQU 256
NB_UR           EQU 512
NB_DL           EQU 1024
NB_DR           EQU 2048

; tile chars (index into tileSym)
T_SPACE         EQU 0
T_DASHH         EQU 1
T_DASHV         EQU 2
T_ZEBV          EQU 3
T_ZEBH          EQU 4
T_WIN           EQU 5
T_ROOF          EQU 6
T_TREE          EQU 7
T_TREE2         EQU 8

; PlaySound flags
SND_ASYNC       EQU 1
SND_NODEFAULT   EQU 2
SND_LOOP        EQU 8
SND_FILENAME    EQU 20000h

; Difficulty levels
DIFF_EASY       EQU 0
DIFF_MEDIUM     EQU 1
DIFF_HARD       EQU 2

; Game modes
MODE_CAREER     EQU 0 ;deliver 5 passengers to win
MODE_TIME       EQU 1 ;score as much as possible before the time runs out
MODE_ENDLESS    EQU 2 ; keep playing
MODE_DAILY      EQU 3 ; same city all day (seed from the date), timed

; Points
PTS_PICKUP      EQU 10 ;points for picking up a passenger
PTS_DROPOFF     EQU 10 ;points for dropping off a passenegr
PTS_BONUS       EQU 10 ;points for collecting a bonus
PTS_HIT_PERSON  EQU 5  ;points lost when a pedestrian is hit


; windows stuff that smallwin.inc doesnt have
CONSOLE_SCREEN_BUFFER_INFOEX STRUCT
  cbSize                DWORD ?
  dwSize                COORD <>
  dwCursorPosition      COORD <>
  wAttributes           WORD ?
  srWindow              SMALL_RECT <>
  dwMaximumWindowSize   COORD <>
  wPopupAttributes      WORD ?
  bFullscreenSupported  DWORD ?
  ColorTable            DWORD 16 DUP(?)
CONSOLE_SCREEN_BUFFER_INFOEX ENDS

SetConsoleOutputCP PROTO, wCodePageID:DWORD
GetConsoleScreenBufferInfoEx PROTO, hConsoleOutput:DWORD, lpInfoEx:PTR CONSOLE_SCREEN_BUFFER_INFOEX
SetConsoleScreenBufferInfoEx PROTO, hConsoleOutput:DWORD, lpInfoEx:PTR CONSOLE_SCREEN_BUFFER_INFOEX
Beep PROTO, dwFreq:DWORD, dwDuration:DWORD
PlaySoundA PROTO, pszSound:PTR BYTE, hmod:DWORD, fdwSound:DWORD

.data
;game board ik 20x20 board was asked but it was also said we can make it
;as pretty as possible so a small board wasnt looking good
;this is 100x29 the best i could do
gameBoard       BYTE MAX_W * MAX_H DUP(0)
boardW          DWORD BOARD_W  ;real board size, set from the window every round
boardH          DWORD BOARD_H
statsX          DWORD BOARD_W + 1  ;stats panel column (right edge of the window)
offX            DWORD 0  ;centering offsets for the 120x30 screens
offY            DWORD 0

; Settings
difficulty      DWORD 1 ;difficulty level(1=easy,2=medium,3=hard)
gameMode        DWORD 0 ;career,timer,endless modes
npcSpeed        DWORD 4 ;npc speed
npcBaseSpeed    DWORD 4 ;speed for increasing difficulty
speedIncreases  DWORD 0 ;number of time speed increases
pplMoveCounter  DWORD 0 ;pedestrian movement timing counter

; Taxi
taxiX           DWORD 5 ;x position of the taxi
taxiY           DWORD 5 ;y position of the taxi
taxiColor       DWORD 14;color 14= bright yellow
taxiType        DWORD 0 ; 1=yellow and 2= red
hasPassenger    BYTE 0  ;1=has passenger and 0=no passenger
taxiMoveCounter DWORD 0 ;taxi movement counter
taxiMoveRate    DWORD 1 ;how fast the taxi moves(lower=faster)

; Timer (this is for the timer mode)
gameTimer       DWORD 120 ;seconds remaining(120 for medium is default)
timerTicks      DWORD 0   ;ticks counter for 1 sec

; Passengers data= 5 passengers with pickup and dropoff locations
pass1X          DWORD 15
pass1Y          DWORD 6
pass1DestX      DWORD 85
pass1DestY      DWORD 24
pass1Active     BYTE 1  ; means the passenger is waiting to picked up

pass2X          DWORD 35
pass2Y          DWORD 14
pass2DestX      DWORD 22
pass2DestY      DWORD 26
pass2Active     BYTE 1

pass3X          DWORD 60
pass3Y          DWORD 10
pass3DestX      DWORD 40
pass3DestY      DWORD 24
pass3Active     BYTE 1

pass4X          DWORD 78
pass4Y          DWORD 20
pass4DestX      DWORD 18
pass4DestY      DWORD 16
pass4Active     BYTE 1

pass5X          DWORD 50
pass5Y          DWORD 18
pass5DestX      DWORD 88
pass5DestY      DWORD 26
pass5Active     BYTE 1

destX           DWORD 0 ;current destination x
destY           DWORD 0 ;current destination y
showDest        BYTE 0  ; to control the blinking of the destination

;8 moving NPC Cars with positions and directions
npcCar1X        DWORD 22
npcCar1Y        DWORD 5
npcCar1Dir      DWORD 3

npcCar2X        DWORD 55
npcCar2Y        DWORD 22
npcCar2Dir      DWORD 2

npcCar3X        DWORD 80
npcCar3Y        DWORD 12
npcCar3Dir      DWORD 1

npcCar4X        DWORD 40
npcCar4Y        DWORD 16
npcCar4Dir      DWORD 0

npcCar5X        DWORD 70
npcCar5Y        DWORD 24
npcCar5Dir      DWORD 3

npcCar6X        DWORD 20
npcCar6Y        DWORD 26
npcCar6Dir      DWORD 2

npcCar7X        DWORD 90
npcCar7Y        DWORD 18
npcCar7Dir      DWORD 0

npcCar8X        DWORD 48
npcCar8Y        DWORD 10
npcCar8Dir      DWORD 1

; 6 NPC Pedestrians (moving)
npcPpl1X        DWORD 20
npcPpl1Y        DWORD 24
npcPpl1Dir      DWORD 3

npcPpl2X        DWORD 52
npcPpl2Y        DWORD 10
npcPpl2Dir      DWORD 2

npcPpl3X        DWORD 72
npcPpl3Y        DWORD 26
npcPpl3Dir      DWORD 3

npcPpl4X        DWORD 18
npcPpl4Y        DWORD 14
npcPpl4Dir      DWORD 2

npcPpl5X        DWORD 45
npcPpl5Y        DWORD 20
npcPpl5Dir      DWORD 3

npcPpl6X        DWORD 82
npcPpl6Y        DWORD 16
npcPpl6Dir      DWORD 2

; Bonuses for extra points
bonus1X         DWORD 28
bonus1Y         DWORD 12
bonus1Active    BYTE 1

bonus2X         DWORD 58
bonus2Y         DWORD 18
bonus2Active    BYTE 1

bonus3X         DWORD 78
bonus3Y         DWORD 24
bonus3Active    BYTE 1

bonus4X         DWORD 35
bonus4Y         DWORD 26
bonus4Active    BYTE 1

bonus5X         DWORD 68
bonus5Y         DWORD 8
bonus5Active    BYTE 1

; Obstacles trees (T) and boxes (B)
obst1X          DWORD 26
obst1Y          DWORD 8
obst1Type       BYTE 'T'

obst2X          DWORD 54
obst2Y          DWORD 14
obst2Type       BYTE 'B'

obst3X          DWORD 76
obst3Y          DWORD 21
obst3Type       BYTE 'T'

obst4X          DWORD 42
obst4Y          DWORD 25
obst4Type       BYTE 'B'

; Game state
score           DWORD 0  
gameRunning     BYTE 1
gamePaused      BYTE 0
passengersLeft  DWORD 5
totalDelivered  DWORD 0
animFrame       DWORD 0
npcMoveCounter  DWORD 0
consecutiveDrops DWORD 0
careerLevel     DWORD 1
playerName      BYTE 16 DUP(0)
defaultName     BYTE "Driver",0
wallFlag        BYTE 0
collisionFlag   BYTE 0

; real console window size (never smaller than 120x30)
conW            DWORD SCREEN_W
conH            DWORD SCREEN_H
conInfo         CONSOLE_SCREEN_BUFFER_INFO <>
conInfoEx       CONSOLE_SCREEN_BUFFER_INFOEX <>
oldMode         DWORD 0  ;console mode before turning vt on
symBuf          BYTE 4 DUP(0)   ;one char as utf-8 for WriteSym

; player taxi extras
taxiDir         DWORD 3  ;0 up 1 down 2 left 3 right (arrow on the taxi)
taxiSyms        WORD 25B2h, 25BCh, 25C4h, 25BAh
extraStep       BYTE 0   ;speed boost already moved twice this frame
fuel            DWORD FUEL_MAX
shieldOn        BYTE 0
speedTicks      DWORD 0
freezeTicks     DWORD 0
crashTicks      DWORD 0  ;red flash after a crash
floatTicks      DWORD 0  ;floating +points text
floatX          DWORD 0
floatY          DWORD 0
floatPts        DWORD 0
floatMult       DWORD 1
comboMult       DWORD 1
comboTimer      DWORD 0  ;frames left to make the next drop
comboWindow     DWORD 360
bestCombo       DWORD 1
timedMode       BYTE 0   ;time attack and daily use the clock
rngSeed         DWORD 1
today           SYSTEMTIME <>
tgtX            DWORD 0
tgtY            DWORD 0
tgtBest         DWORD 0
endMsg          DWORD 0  ;title for ShowGameOver

; bonus slots can be points or power-ups
bonusType       BYTE BT_POINTS, BT_FUEL, BT_SHIELD, BT_SPEED, BT_FREEZE
bonusMix        BYTE 0, 0, 0, 1, 1, 1, 2, 3, 4   ;more points and fuel than power-ups
bonusAttr       DWORD yellow + (black * 16), white + (green * 16), lightRed + (black * 16), lightMagenta + (black * 16), lightCyan + (black * 16)
bonusSym        WORD 2666h, 25D8h, 2665h, 00BBh, 263Ch

; how the city looks, collision still only uses gameBoard
tileAttr        BYTE MAX_W * MAX_H DUP(0)
tileChar        BYTE MAX_W * MAX_H DUP(0)
tileSym         WORD ' ', '_', 2502h, 258Ch, 2580h, 25AAh, 2593h, 2663h, 2660h
bldBg           BYTE green, blue, cyan, blue
nbOffs          DWORD -1,0, 1,0, 0,-1, 0,1, -2,0, 2,0, 0,-2, 0,2, -1,-1, 1,-1, -1,1, 1,1
nbMask          DWORD 0
blkX            DWORD 0

; boxes
bxTop           BYTE 0
bxLeft          BYTE 0
bxRows          DWORD 0
bxIn            DWORD 0
bxL             WORD 0
bxR             WORD 0
spaceBuf        BYTE 130 DUP(' '), 0

kRow            BYTE 0
kCol            BYTE 0
menuCarX        DWORD 0
helpStart       BYTE 0   ;help shown right before a round

; stats.txt (keep these 4 together)
statGames       DWORD 0
statDeliv       DWORD 0
statCombo       DWORD 0
statBest        DWORD 0

; high scores, top 5 for each of the 4 modes
hsNames         BYTE 4 * 5 * 16 DUP(0)  ;20 names, 16 bytes each
hsScores        DWORD 4 * 5 DUP(0)
hsMode          DWORD 0             ;which table to show
hsBase          DWORD 0             ;first slot of that table
hsFill          DWORD 4 DUP(0)      ;entries loaded per mode
hsTmpName       BYTE 16 DUP(0)
hsTmpScore      DWORD 0
hsNewRank       DWORD -1            ;row of the players new entry (-1 = didnt make it)
hsBuf           BYTE HS_BUF_SIZE + 1 DUP(0)   ;file text goes here

; tunes are freq,ms pairs ending with 0
menuTuneOn      BYTE 1
menuTune        DWORD 523,90, 659,90, 784,90, 1047,180, 0
winTune         DWORD 784,110, 784,110, 1047,110, 988,110, 1047,260, 0
loseTune        DWORD 523,140, 440,140, 349,140, 262,300, 0


; STRINGS 
titleLine1      BYTE "  ____  _   _ ____  _   _   _   _  ___  _   _ ____  ", 0
titleLine2      BYTE " |  _ \| | | / ___|| | | | | | | |/ _ \| | | |  _ \ ", 0
titleLine3      BYTE " | |_) | | | \___ \| |_| | | |_| | | | | | | | |_) |", 0
titleLine4      BYTE " |  _ <| |_| |___) |  _  | |  _  | |_| | |_| |  _ < ", 0
titleLine5      BYTE " |_| \_\\___/|____/|_| |_| |_| |_|\___/ \___/|_| \_\", 0

taxiArt1        BYTE "      ______      ", 0
taxiArt2        BYTE "     /|_||_\`.__  ", 0
taxiArt3        BYTE "    (   _    _ _\ ", 0
taxiArt4        BYTE "    =`-(_)--(_)-' ", 0

msgMenu1        BYTE "[1] >>> PLAY GAME;)<<<", 0
msgMenu2        BYTE "[2] >>> GAME MODE:0 <<<", 0
msgMenu3        BYTE "[3] >>> DIFFICULTY:| <<<", 0
msgMenu4        BYTE "[4] >>> HOW TO PLAY :(<<<", 0
msgMenu5        BYTE "[5] >>> CREDITS:) <<<", 0
msgMenu6        BYTE "[8] >>> EXIT(byeee) <<<", 0
msgMenuHs       BYTE "[6] >>> HIGH SCORES <<<", 0
msgMenuSt       BYTE "[7] >>> STATISTICS <<<", 0

msgEasy         BYTE "[ E A S Y ]", 0
msgEasyDesc     BYTE "Slow NPCs, 180 sec timer", 0
msgMedium       BYTE "[ M E D I U M ]", 0
msgMedDesc      BYTE "Normal speed, 120 sec timer", 0
msgHard         BYTE "[ H A R D ]", 0
msgHardDesc     BYTE "Fast NPCs, 90 sec timer", 0

msgCareer       BYTE "[ CAREER MODE ]", 0
msgCareerDesc   BYTE "Deliver 5 passengers to win", 0
msgCareerDesc2  BYTE "No time limit, speed increases", 0
msgTimeMode     BYTE "[ TIME ATTACK ]", 0
msgTimeDesc     BYTE "Race against the clock!", 0
msgTimeDesc2    BYTE "Score max before time runs out", 0
msgEndless      BYTE "[ ENDLESS MODE ]", 0
msgEndlessDesc  BYTE "No time limit, play forever", 0
msgEndlessDesc2 BYTE "How high can you score?", 0
msgDaily        BYTE "[4] [ DAILY CHALLENGE ]", 0
msgDailyDesc    BYTE "Same city for everyone today", 0
msgDailyDesc2   BYTE "Timed, with its own high scores", 0
msgToday        BYTE "Today: ", 0

msgTaxiSel      BYTE "=== SELECT YOUR TAXI ===", 0
msgYellow       BYTE "[1] YELLOW TAXI", 0
msgYellowDesc   BYTE ">> FAST SPEED <<", 0
msgYellowDesc2  BYTE "Obstacle: -4 pts", 0
msgYellowDesc3  BYTE "Hit Car:  -2 pts", 0
msgRedTaxi      BYTE "[2] RED TAXI", 0
msgRedDesc      BYTE ">> SLOW SPEED <<", 0
msgRedDesc2     BYTE "Obstacle: -2 pts", 0
msgRedDesc3     BYTE "Hit Car:  -3 pts", 0

msgName         BYTE "Enter your name cutie ;>>: ", 0

msgHow1         BYTE "=== HOW TO PLAY ===", 0
msgHow2         BYTE "Arrow Keys = Drive your taxi", 0
msgHow3         BYTE "SPACE = Pickup/Dropoff passengers", 0
msgHow4         BYTE "P = Pause game   ESC = Quit", 0
msgHowTip1      BYTE "Quick drop-offs build a COMBO (up to x4)", 0
msgHowTip2      BYTE "Driving uses fuel - grab fuel cans!", 0
msgKeyHead      BYTE "=== ICON KEY ===", 0
msgStart        BYTE "Press any key to start...", 0

msgScoreTitle   BYTE "<<<STATS>>>", 0
msgScore        BYTE "Score:", 0
msgLeft         BYTE "Left:", 0
msgDelivered    BYTE "Done:", 0
msgMode         BYTE "Mode:", 0
msgDiff         BYTE "Diff:", 0
msgTaxi         BYTE "Taxi:", 0
msgTime         BYTE "Time:", 0

msgPaused       BYTE " PAUSED ", 0
msgYouWin       BYTE "*** LEVEL COMPLETE! ***", 0
msgTimeUp       BYTE "*** TIME'S UP! ***", 0
msgFinal        BYTE "Final Score: ", 0
msgPress        BYTE "Press any key...", 0
msgFindPass     BYTE "Find a rider", 0
msgGoToDest     BYTE "Go to target", 0

msgDiffEasy     BYTE "EASY", 0
msgDiffMed      BYTE "MED", 0
msgDiffHard     BYTE "HARD", 0
msgModeCareer   BYTE "CAREER", 0
msgModeTime     BYTE "TIME", 0
msgModeEndless  BYTE "ENDLESS", 0
msgModeDaily    BYTE "DAILY", 0
msgTaxiYellow   BYTE "YELLOW", 0
msgTaxiRed      BYTE "RED", 0
msgFast         BYTE "(FAST)", 0
msgSlow         BYTE "(SLOW)", 0

msgCred1        BYTE ">>>>>RUSH HOUR <<<<", 0
msgCred2        BYTE "A Taxi Driving Game", 0
msgCred3        BYTE "BY ADINA AHMAD :>", 0

msgSelect       BYTE "Select: ", 0
msgCurrent      BYTE "Current: ", 0
msgWinTitle     BYTE "RUSH HOUR", 0
vtOrange        BYTE 1Bh, "]4;3;rgb:ff/8c/00", 1Bh, 5Ch, 0   ;osc 4 makes color 6 orange in windows terminal
vtReset         BYTE 1Bh, "]104;3", 1Bh, 5Ch, 0             ;puts it back when we exit
msgHsTitle      BYTE "=== HIGH SCORES ===", 0
msgHsEmpty      BYTE "---", 0
msgNewHs        BYTE "NEW HIGH SCORE!", 0
msgDelivTot     BYTE "Delivered: ", 0
msgGameOver     BYTE "*** GAME OVER ***", 0
msgGo           BYTE "GO!", 0
msgResume       BYTE "P = resume", 0
hsFile          BYTE "highscores.txt", 0
musicFile       BYTE "rushhour.wav", 0   ;put this next to the exe for music
statsFile       BYTE "stats.txt", 0
msgNoFuel       BYTE "*** OUT OF FUEL! ***", 0
msgYou          BYTE " YOU", 0
msgYouL         BYTE "YOU ", 0
msgCombo        BYTE "COMBO x", 0
msgFuel         BYTE " Fuel ", 0
msgPower        BYTE "Power: ", 0
msgNone         BYTE "-", 0
msgHere         BYTE "HERE!", 0
msgCrash        BYTE "CRASH!", 0
msgHint         BYTE "ARROWS = drive   SPACE = pick up / drop off   P = pause   ESC = quit", 0
msgKeyTitle     BYTE "KEY", 0
msgBestCombo    BYTE "Best combo: x", 0
msgHsKeys       BYTE "[1] Career [2] Time [3] Endless [4] Daily", 0
msgHsBack       BYTE "any other key = back", 0
msgStTitle      BYTE "=== STATISTICS ===", 0
msgStGames      BYTE "Games played:  ", 0
msgStDeliv      BYTE "Passengers:    ", 0
msgStCombo      BYTE "Best combo:    x", 0
msgStBest       BYTE "Highest score: ", 0
carTop          BYTE " ,-TAXI-.__ ", 0
carBot          BYTE " '-(o)---(o)", 0

; icon key: color, symbol, short name, long name
kYou            BYTE "you", 0
kYouL           BYTE "Your taxi (arrow = facing)", 0
kRider          BYTE "rider", 0
kRiderL         BYTE "Passenger - SPACE to pick up", 0
kDrop           BYTE "drop", 0
kDropL          BYTE "Drop-off - SPACE to deliver", 0
kCar            BYTE "car", 0
kCarL           BYTE "NPC car (crash = lose pts)", 0
kWalk           BYTE "walker", 0
kWalkL          BYTE "Pedestrian (-5 pts)", 0
kTree           BYTE "tree", 0
kTreeL          BYTE "Tree obstacle", 0
kBox            BYTE "box", 0
kBoxL           BYTE "Box obstacle", 0
kPts            BYTE "+10", 0
kPtsL           BYTE "Bonus +10 pts", 0
kShld           BYTE "shield", 0
kShldL          BYTE "Shield: next crash is free", 0
kSpd            BYTE "speed", 0
kSpdL           BYTE "Speed boost for a few sec", 0
kFrz            BYTE "freeze", 0
kFrzL           BYTE "Freeze: traffic stops", 0
kFuel           BYTE "fuel", 0
kFuelL          BYTE "Fuel can: full tank", 0
keyTbl          DWORD black + (yellow * 16), 25BAh, OFFSET kYou, OFFSET kYouL
                DWORD lightGreen + (black * 16), 263Bh, OFFSET kRider, OFFSET kRiderL
                DWORD black + (lightGreen * 16), 25CFh, OFFSET kDrop, OFFSET kDropL
                DWORD lightCyan + (black * 16), 25ACh, OFFSET kCar, OFFSET kCarL
                DWORD white + (black * 16), 2640h, OFFSET kWalk, OFFSET kWalkL
                DWORD black + (orange * 16), 2663h, OFFSET kTree, OFFSET kTreeL
                DWORD black + (orange * 16), 25A1h, OFFSET kBox, OFFSET kBoxL
                DWORD yellow + (black * 16), 2666h, OFFSET kPts, OFFSET kPtsL
                DWORD lightRed + (black * 16), 2665h, OFFSET kShld, OFFSET kShldL
                DWORD lightMagenta + (black * 16), 00BBh, OFFSET kSpd, OFFSET kSpdL
                DWORD lightCyan + (black * 16), 263Ch, OFFSET kFrz, OFFSET kFrzL
                DWORD white + (green * 16), 25D8h, OFFSET kFuel, OFFSET kFuelL

.code

; row offset in the board arrays: eax = eax * boardW (the width follows the window)
MultBy100 PROC
    imul eax, boardW
    ret
MultBy100 ENDP

; Patterned MENU background 120x3 
; a subtle checkerboard effect using different shades of blue/cyan
MenuBackgrnd PROC
    push eax
    push ebx
    push ecx
    push edx
    
    call GetConSize   ;fill the whole window not just 120x30
    ; offsets that center the 120x30 screens in the window
    mov eax, conW
    sub eax, SCREEN_W
    shr eax, 1
    mov offX, eax
    mov eax, conH
    sub eax, SCREEN_H
    shr eax, 1
    mov offY, eax
    mov eax, white + (blue * 16)
    call SetTextColor
    call Clrscr       ;clear everything with the pattern background first
    mov ebx, 0    ;ebx=current row
BgRow:
    mov dh, bl    ;dh=row
    mov dl, 0     ;dl=column
    call Gotoxy   ; to move the cursor to the start of the row

    mov edx, conW     ;edx=columns to draw on this row
    mov eax, conH
    dec eax
    cmp ebx, eax
    jne BgLim
    dec edx           ;last row skips last cell so the window doesnt scroll
BgLim:
    mov ecx, 0
BgCol:
    call PatCell        ;one pattern cell
    
    inc ecx
    cmp ecx, edx
    jl BgCol            ;continue until end of row

    inc ebx
    cmp ebx, conH
    jl BgRow            ; next row
    
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
MenuBackgrnd ENDP

; DRAW border= top bottom
DrawBorder PROC
    push eax
    push ecx
    push edx
    
    mov eax, yellow + (blue * 16)
    call SetTextColor    ; yellow on blue
    ;for top border
    mov dh, 0
    mov dl, 0
    call Gotoxy
    mov ecx, conW
TopB:
    mov ax, 2550h
    call WriteSym
    dec ecx
    jg TopB
    ;bottom border on the last row of the window
    mov eax, conH
    dec eax
    mov dh, al
    mov dl, 0
    call Gotoxy
    mov ecx, conW
    dec ecx          ;skip last cell so it doesnt scroll
BotB:
    mov ax, 2550h
    call WriteSym
    dec ecx
    jg BotB
    
    pop edx
    pop ecx
    pop eax
    ret
DrawBorder ENDP
; string copy from source to destination


CopyStr PROC
    push eax
CpLp:
    cmp ecx, 0
    je CpDn
    mov al, [esi]    
    mov [edi], al
    inc esi
    inc edi
    dec ecx
    jmp CpLp
CpDn:
    pop eax
    ret
CopyStr ENDP

; reads the real console window size into conW and conH
GetConSize PROC
    pushad
    INVOKE GetStdHandle, STD_OUTPUT_HANDLE
    INVOKE GetConsoleScreenBufferInfo, eax, ADDR conInfo
    cmp eax, 0
    je SizeDn          ;failed so keep the old size

    movzx eax, conInfo.srWindow.Right
    movzx ebx, conInfo.srWindow.Left
    sub eax, ebx
    inc eax            ;width=right-left+1
    cmp eax, SCREEN_W
    jge WOk
    mov eax, SCREEN_W  ;never smaller than the game
WOk:
    cmp eax, 250
    jle WMax
    mov eax, 250       ;dl is only a byte
WMax:
    mov conW, eax

    movzx eax, conInfo.srWindow.Bottom
    movzx ebx, conInfo.srWindow.Top
    sub eax, ebx
    inc eax            ;height=bottom-top+1
    cmp eax, SCREEN_H
    jge HOk
    mov eax, SCREEN_H
HOk:
    cmp eax, 250
    jle HMax
    mov eax, 250
HMax:
    mov conH, eax
SizeDn:
    popad
    ret
GetConSize ENDP

; writes one unicode char (ax) at the cursor as utf-8 with WriteString
WriteSym PROC
    pushad
    movzx eax, ax
    mov edi, OFFSET symBuf
    cmp eax, 80h
    jae SymTwo
    mov [edi], al          ;plain ascii
    inc edi
    jmp SymEnd
SymTwo:
    cmp eax, 800h
    jae SymThree
    mov ebx, eax           ;2 bytes
    shr ebx, 6
    or bl, 0C0h
    mov [edi], bl
    and al, 3Fh
    or al, 80h
    mov [edi+1], al
    add edi, 2
    jmp SymEnd
SymThree:
    mov ebx, eax           ;3 bytes
    shr ebx, 12
    or bl, 0E0h
    mov [edi], bl
    mov ebx, eax
    shr ebx, 6
    and bl, 3Fh
    or bl, 80h
    mov [edi+1], bl
    and al, 3Fh
    or al, 80h
    mov [edi+2], al
    add edi, 3
SymEnd:
    mov BYTE PTR [edi], 0
    mov edx, OFFSET symBuf
    call WriteString
    popad
    ret
WriteSym ENDP

; sends a terminal escape string (edx) with vt mode on for a moment
SendVT PROC
    pushad
    mov esi, edx
    INVOKE GetStdHandle, STD_OUTPUT_HANDLE
    mov ebx, eax
    INVOKE GetConsoleMode, ebx, ADDR oldMode
    mov eax, oldMode
    or eax, 4              ;vt processing on
    INVOKE SetConsoleMode, ebx, eax
    cmp eax, 0
    je VtDn                ;old console without vt so skip it
    mov edx, esi
    call WriteString
    INVOKE SetConsoleMode, ebx, oldMode
VtDn:
    popad
    ret
SendVT ENDP

; turns color 6 into orange
SetOrange PROC
    pushad
    INVOKE GetStdHandle, STD_OUTPUT_HANDLE
    mov ebx, eax
    mov conInfoEx.cbSize, SIZEOF CONSOLE_SCREEN_BUFFER_INFOEX
    INVOKE GetConsoleScreenBufferInfoEx, ebx, ADDR conInfoEx
    cmp eax, 0
    je OrVT
    mov conInfoEx.ColorTable[orange * 4], 00008CFFh   ;rgb 255,140,0 stored as bgr
    inc conInfoEx.srWindow.Right    ;the set call shrinks the window by 1 without this
    inc conInfoEx.srWindow.Bottom
    INVOKE SetConsoleScreenBufferInfoEx, ebx, ADDR conInfoEx
OrVT:
    mov edx, OFFSET vtOrange   ;windows terminal ignores the table so send osc 4 too
    call SendVT
    popad
    ret
SetOrange ENDP

; short sound effect, eax=frequency ebx=length in ms (keep it under 80)
PlaySfx PROC
    pushad
    INVOKE Beep, eax, ebx
    popad
    ret
PlaySfx ENDP

; plays a little tune, edx=list of freq,ms pairs ending with 0
PlayNotes PROC
    pushad
    mov esi, edx
NtLp:
    mov eax, [esi]
    cmp eax, 0
    je NtDn
    INVOKE Beep, eax, DWORD PTR [esi+4]
    add esi, 8
    jmp NtLp
NtDn:
    popad
    ret
PlayNotes ENDP


; MAIN
main PROC
    INVOKE SetConsoleTitle, ADDR msgWinTitle   ;window title
    INVOKE SetConsoleOutputCP, 65001           ;utf-8 so all the symbols show up
    call SetOrange
    INVOKE PlaySoundA, ADDR musicFile, 0, SND_ASYNC OR SND_LOOP OR SND_FILENAME OR SND_NODEFAULT   ;loops the music, does nothing if the wav isnt there
    call GetConSize
    call Randomize
    call MainMenu
    INVOKE PlaySoundA, 0, 0, 0    ;stop the music
    mov edx, OFFSET vtReset
    call SendVT          ;give the terminal its normal color 6 back
    mov eax, lightGray + (black * 16)
    call SetTextColor
    call Clrscr
    exit
main ENDP

; MAIN MENU 
MainMenu PROC
    push eax
    push ebx
    push ecx
    push edx
    push esi
    push edi
    
MenuTop:
    call Clrscr
    call MenuBackgrnd
    call DrawBorder

    ; Title at column 35
    mov eax, yellow + (blue * 16)
    call SetTextColor
    
    mov dh, 2
    mov dl, 35
    call GotoxyC
    mov edx, OFFSET titleLine1
    call WriteString
    
    mov dh, 3
    mov dl, 35
    call GotoxyC
    mov edx, OFFSET titleLine2
    call WriteString
    
    mov dh, 4
    mov dl, 35
    call GotoxyC
    mov edx, OFFSET titleLine3
    call WriteString
    
    mov dh, 5
    mov dl, 35
    call GotoxyC
    mov edx, OFFSET titleLine4
    call WriteString
    
    mov dh, 6
    mov dl, 35
    call GotoxyC
    mov edx, OFFSET titleLine5
    call WriteString
    
    ; Yellow taxi left - column 20
    mov eax, yellow + (blue * 16)
    call SetTextColor
    mov dh, 8
    mov dl, 20
    call GotoxyC
    mov edx, OFFSET taxiArt1
    call WriteString
    mov dh, 9
    mov dl, 20
    call GotoxyC
    mov edx, OFFSET taxiArt2
    call WriteString
    mov dh, 10
    mov dl, 20
    call GotoxyC
    mov edx, OFFSET taxiArt3
    call WriteString
    mov dh, 11
    mov dl, 20
    call GotoxyC
    mov edx, OFFSET taxiArt4
    call WriteString
    mov dh, 12
    mov dl, 24
    call GotoxyC
    mov eax, lightGreen + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgFast
    call WriteString
    
    ; Red taxi right - column 80
    mov eax, lightRed + (blue * 16)
    call SetTextColor
    mov dh, 8
    mov dl, 80
    call GotoxyC
    mov edx, OFFSET taxiArt1
    call WriteString
    mov dh, 9
    mov dl, 80
    call GotoxyC
    mov edx, OFFSET taxiArt2
    call WriteString
    mov dh, 10
    mov dl, 80
    call GotoxyC
    mov edx, OFFSET taxiArt3
    call WriteString
    mov dh, 11
    mov dl, 80
    call GotoxyC
    mov edx, OFFSET taxiArt4
    call WriteString
    mov dh, 12
    mov dl, 84
    call GotoxyC
    mov eax, orange + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgSlow
    call WriteString
    
    ; frame around the options
    mov dh, 14
    mov dl, 46
    mov bh, 10
    mov bl, 32
    mov eax, orange + (blue * 16)
    call AddOff
    call DrawBox

    ; Menu options - centered at column 50
    mov dh, 15
    mov dl, 50
    call GotoxyC
    mov eax, lightGreen + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgMenu1
    call WriteString

    mov dh, 16
    mov dl, 50
    call GotoxyC
    mov eax, orange + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgMenu2
    call WriteString

    mov dh, 17
    mov dl, 50
    call GotoxyC
    mov eax, lightGreen + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgMenu3
    call WriteString

    mov dh, 18
    mov dl, 50
    call GotoxyC
    mov eax, orange + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgMenu4
    call WriteString

    mov dh, 19
    mov dl, 50
    call GotoxyC
    mov eax, lightGreen + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgMenu5
    call WriteString


    mov dh, 20
    mov dl, 50
    call GotoxyC
    mov eax, yellow + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgMenuHs
    call WriteString

    mov dh, 21
    mov dl, 50
    call GotoxyC
    mov eax, lightGreen + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgMenuSt
    call WriteString

    mov dh, 22
    mov dl, 50
    call GotoxyC
    mov eax, orange + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgMenu6
    call WriteString
    
    ; Current settings - centered
    mov dh, 25
    mov dl, 42
    call GotoxyC
    mov eax, yellow + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgCurrent
    call WriteString
    mov eax, lightGreen + (blue * 16)
    call SetTextColor
    
    cmp difficulty, DIFF_EASY
    je ShEasyD
    cmp difficulty, DIFF_MEDIUM
    je ShMedD
    mov edx, OFFSET msgDiffHard
    jmp ShDiffD
ShEasyD:
    mov edx, OFFSET msgDiffEasy
    jmp ShDiffD
ShMedD:
    mov edx, OFFSET msgDiffMed
ShDiffD:
    call WriteString
    mov al, ' '
    call WriteChar
    mov al, '|'
    call WriteChar
    mov al, ' '
    call WriteChar
    
    cmp gameMode, MODE_CAREER
    je ShCarM
    cmp gameMode, MODE_TIME
    je ShTimM
    cmp gameMode, MODE_DAILY
    je ShDlyM
    mov edx, OFFSET msgModeEndless
    jmp ShModD
ShDlyM:
    mov edx, OFFSET msgModeDaily
    jmp ShModD
ShCarM:
    mov edx, OFFSET msgModeCareer
    jmp ShModD
ShTimM:
    mov edx, OFFSET msgModeTime
ShModD:
    call WriteString
    mov menuCarX, 0        ;menu taxi starts at the left again

    cmp menuTuneOn, 1
    jne MenuKey
    mov menuTuneOn, 0      ;only once, not on every redraw
    mov edx, OFFSET menuTune
    call PlayNotes
MenuKey:
    mov eax, 50
    call Delay
    call MoveMenuCar       ;keys still work right away
    mov ebx, conW      ;remember old size
    mov ecx, conH
    call GetConSize
    cmp ebx, conW
    jne MenuTop        ;window was resized so redraw the menu
    cmp ecx, conH
    jne MenuTop
    call ReadKey
    jz MenuKey         ;no key yet
    ;menu section handeling
    cmp al, '1'
    je DoNew          ;start new game
    cmp al, '2'
    je DoMode         ;change game mode
    cmp al, '3'
    je DoDiff         ;change difficulty
    cmp al, '4'
    je DoHelp         ;show help
    cmp al, '5'
    je DoCred         ;show credits
    cmp al, '6'
    je DoScores       ;show high scores
    cmp al, '7'
    je DoStats        ;show statistics
    cmp al, '8'
    je DoExit         ;exit game
    jmp MenuTop       ;invalid key,back to the menu

DoNew:
    call ChooseTaxi
    call GetName
    mov helpStart, 1      ;icon key right before the round
    call ShowHelp
    call SetupGame
    call Countdown
    call PlayGame
    mov menuTuneOn, 1     ;jingle again when we get back to the menu
    jmp MenuTop

DoMode:
    call SelectGameMode
    jmp MenuTop

DoDiff:
    call ChooseDifficultyLevel
    jmp MenuTop

DoHelp:
    call ShowHelp
    jmp MenuTop

DoCred:
    call ShowCredits
    jmp MenuTop

DoScores:
    call ShowHighScores
    jmp MenuTop

DoStats:
    call ShowStats
    jmp MenuTop


DoExit:
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
MainMenu ENDP

; SELECT DIFFICULTY SCREEN

ChooseDifficultyLevel PROC
    push eax
    push edx
    
    call Clrscr
    call MenuBackgrnd
    
    mov dh, 5
    mov dl, 50
    call GotoxyC
    mov eax, yellow + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgMenu3
    call WriteString
    
    mov dh, 10
    mov dl, 42
    call GotoxyC
    mov eax, lightGreen + (blue * 16)
    call SetTextColor
    mov al, '['
    call WriteChar
    mov al, '1'
    call WriteChar
    mov al, ']'
    call WriteChar
    mov al, ' '
    call WriteChar
    mov edx, OFFSET msgEasy
    call WriteString
    mov dh, 11
    mov dl, 46
    call GotoxyC
    mov eax, white + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgEasyDesc
    call WriteString
    
    mov dh, 14
    mov dl, 42
    call GotoxyC
    mov eax, orange + (blue * 16)
    call SetTextColor
    mov al, '['
    call WriteChar
    mov al, '2'
    call WriteChar
    mov al, ']'
    call WriteChar
    mov al, ' '
    call WriteChar
    mov edx, OFFSET msgMedium
    call WriteString
    mov dh, 15
    mov dl, 46
    call GotoxyC
    mov eax, white + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgMedDesc
    call WriteString
    
    mov dh, 18
    mov dl, 42
    call GotoxyC
    mov eax, lightRed + (blue * 16)
    call SetTextColor
    mov al, '['
    call WriteChar
    mov al, '3'
    call WriteChar
    mov al, ']'
    call WriteChar
    mov al, ' '
    call WriteChar
    mov edx, OFFSET msgHard
    call WriteString
    mov dh, 19
    mov dl, 46
    call GotoxyC
    mov eax, white + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgHardDesc
    call WriteString
    
    mov dh, 24
    mov dl, 55
    call GotoxyC
    mov edx, OFFSET msgSelect
    call WriteString

    ;display title and three options with descriptions
    ;easy:slow NPCs,180 seconds
    ;Medium:normal speed,120 seconds
    ;Hard:fast NPCs,90sec
    
    call ReadChar
    
    cmp al, '1'
    je SetEasy
    cmp al, '2'
    je SetMed
    cmp al, '3'
    je SetHard
    jmp DiffDone

SetEasy:
    mov difficulty, DIFF_EASY
    mov npcSpeed, 6       ;NPCs move every 6 ticks(slow)
    mov npcBaseSpeed, 6
    mov gameTimer, 180
    jmp DiffDone
SetMed:
    mov difficulty, DIFF_MEDIUM
    mov npcSpeed, 4
    mov npcBaseSpeed, 4
    mov gameTimer, 120
    jmp DiffDone
SetHard:
    mov difficulty, DIFF_HARD
    mov npcSpeed, 2         ;NPCs move evry 2 ticks (fast)
    mov npcBaseSpeed, 2
    mov gameTimer, 90

DiffDone:
    pop edx
    pop eax
    ret
ChooseDifficultyLevel ENDP

; SELECT GAME MODE

SelectGameMode PROC
    push eax
    push edx
    
    call Clrscr
    call MenuBackgrnd
    ;displays three game mode options with detailed descriptions
    
    mov dh, 4
    mov dl, 50
    call GotoxyC
    mov eax, yellow + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgMenu2
    call WriteString
    
    mov dh, 8
    mov dl, 36
    call GotoxyC
    mov eax, lightGreen + (blue * 16)
    call SetTextColor
    mov al, '['
    call WriteChar
    mov al, '1'
    call WriteChar
    mov al, ']'
    call WriteChar
    mov al, ' '
    call WriteChar
    mov edx, OFFSET msgCareer
    call WriteString
    mov dh, 9
    mov dl, 40
    call GotoxyC
    mov eax, white + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgCareerDesc
    call WriteString
    mov dh, 10
    mov dl, 40
    call GotoxyC
    mov edx, OFFSET msgCareerDesc2
    call WriteString
    
    mov dh, 13
    mov dl, 36
    call GotoxyC
    mov eax, orange + (blue * 16)
    call SetTextColor
    mov al, '['
    call WriteChar
    mov al, '2'
    call WriteChar
    mov al, ']'
    call WriteChar
    mov al, ' '
    call WriteChar
    mov edx, OFFSET msgTimeMode
    call WriteString
    mov dh, 14
    mov dl, 40
    call GotoxyC
    mov eax, white + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgTimeDesc
    call WriteString
    mov dh, 15
    mov dl, 40
    call GotoxyC
    mov edx, OFFSET msgTimeDesc2
    call WriteString
    
    mov dh, 18
    mov dl, 36
    call GotoxyC
    mov eax, yellow + (blue * 16)
    call SetTextColor
    mov al, '['
    call WriteChar
    mov al, '3'
    call WriteChar
    mov al, ']'
    call WriteChar
    mov al, ' '
    call WriteChar
    mov edx, OFFSET msgEndless
    call WriteString
    mov dh, 19
    mov dl, 40
    call GotoxyC
    mov eax, white + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgEndlessDesc
    call WriteString
    mov dh, 20
    mov dl, 40
    call GotoxyC
    mov edx, OFFSET msgEndlessDesc2
    call WriteString
    
    mov dh, 23
    mov dl, 36
    call GotoxyC
    mov eax, lightGreen + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgDaily
    call WriteString
    mov dh, 24
    mov dl, 40
    call GotoxyC
    mov eax, white + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgDailyDesc
    call WriteString
    mov dh, 25
    mov dl, 40
    call GotoxyC
    mov edx, OFFSET msgDailyDesc2
    call WriteString
    mov dh, 26
    mov dl, 40
    call GotoxyC
    mov eax, yellow + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgToday
    call WriteString
    call WriteDate

    mov dh, 28
    mov dl, 55
    call GotoxyC
    mov eax, white + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgSelect
    call WriteString

    call ReadChar

    cmp al, '1'
    je SetCar
    cmp al, '2'
    je SetTim
    cmp al, '3'
    je SetEnd
    cmp al, '4'
    je SetDly
    jmp ModeDone

SetCar:
    mov gameMode, MODE_CAREER
    jmp ModeDone
SetTim:
    mov gameMode, MODE_TIME
    jmp ModeDone
SetEnd:
    mov gameMode, MODE_ENDLESS
    jmp ModeDone
SetDly:
    mov gameMode, MODE_DAILY

ModeDone:
    pop edx
    pop eax
    ret
SelectGameMode ENDP

; SHOW CREDITS

ShowCredits PROC
    push eax
    push edx
    
    call Clrscr
    call MenuBackgrnd

    ;centre and display credits text
    ;wait for any key to return
    
    mov dh, 12
    mov dl, 52
    call GotoxyC
    mov eax, yellow + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgCred1
    call WriteString
    
    mov dh, 15
    mov dl, 52
    call GotoxyC
    mov eax, white + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgCred2
    call WriteString
    
    mov dh, 17
    mov dl, 54
    call GotoxyC
    mov eax, lightGreen + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgCred3
    call WriteString
    
    mov dh, 23
    mov dl, 52
    call GotoxyC
    mov eax, lightGray + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgPress
    call WriteString
    
    call ReadChar
    
    pop edx
    pop eax
    ret
ShowCredits ENDP


; SHOW HELP
; displayes "how to play instructions"
ShowHelp PROC
    push eax
    push ecx
    push edx

    call Clrscr       ;to clear the screen
    call MenuBackgrnd   ;patterned blue backgrounf

    ;for the title:"HOW TO PLAY"
    mov eax, yellow + (blue * 16)
    call SetTextColor
    mov dh, 3
    mov dl, 52
    call GotoxyC
    mov edx, OFFSET msgHow1
    call WriteString

    mov eax, white + (blue * 16)
    call SetTextColor

    ;control instructions
    mov dh, 5
    mov dl, 42
    call GotoxyC
    mov edx, OFFSET msgHow2   ;arrow kwys= drive your taxi
    call WriteString

    mov dh, 6
    mov dl, 42
    call GotoxyC
    mov edx, OFFSET msgHow3   ;space= pickup/dropoff passengers
    call WriteString

    mov dh, 7
    mov dl, 42
    call GotoxyC
    mov edx, OFFSET msgHow4   ;pausegame=P and ESC=Quit
    call WriteString

    ;tips
    mov eax, lightGreen + (blue * 16)
    call SetTextColor
    mov dh, 9
    mov dl, 40
    call GotoxyC
    mov edx, OFFSET msgHowTip1
    call WriteString
    mov dh, 10
    mov dl, 40
    call GotoxyC
    mov edx, OFFSET msgHowTip2
    call WriteString

    ;icon key in a box, same list as the stats panel
    mov dh, 13
    mov dl, 18
    mov bh, 8
    mov bl, 80
    mov eax, yellow + (blue * 16)
    call AddOff
    call DrawBox
    mov dh, 12
    mov dl, 50
    call GotoxyC
    mov edx, OFFSET msgKeyHead
    call WriteString
    mov dh, 14
    mov dl, 20
    mov ecx, 1          ;long names
    call AddOff
    call DrawKey

    mov eax, lightGray + (blue * 16)
    call SetTextColor
    mov dh, 23
    mov dl, 50
    call GotoxyC
    mov edx, OFFSET msgPress    ;press any key
    cmp helpStart, 1
    jne HlpMsg
    mov edx, OFFSET msgStart    ;right before a round
HlpMsg:
    call WriteString
    mov helpStart, 0

    call ReadChar           ;wait for any key press

    pop edx
    pop ecx
    pop eax
    ret
ShowHelp ENDP

; CHOOSE TAXI TYPE

ChooseTaxi PROC
    push eax
    push edx
    
    call Clrscr
    call MenuBackgrnd
    ;TITLE
    mov dh, 4
    mov dl, 48
    call GotoxyC
    mov eax, yellow + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgTaxiSel  ;SELECT YOUR TAXI
    call WriteString
    
    ; Yellow taxi - column 25
    mov eax, yellow + (blue * 16)
    call SetTextColor
    mov dh, 8
    mov dl, 25
    call GotoxyC
    mov edx, OFFSET taxiArt1
    call WriteString
    mov dh, 9
    mov dl, 25
    call GotoxyC
    mov edx, OFFSET taxiArt2
    call WriteString
    mov dh, 10
    mov dl, 25
    call GotoxyC
    mov edx, OFFSET taxiArt3
    call WriteString
    mov dh, 11
    mov dl, 25
    call GotoxyC
    mov edx, OFFSET taxiArt4
    call WriteString
    
    mov dh, 13
    mov dl, 27
    call GotoxyC
    mov edx, OFFSET msgYellow    ;[1] YELLOW TAXI
    call WriteString
    mov dh, 14
    mov dl, 27
    call GotoxyC
    mov eax, lightGreen + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgYellowDesc
    call WriteString
    mov dh, 15
    mov dl, 27
    call GotoxyC
    mov eax, white + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgYellowDesc2    ;OBSTACLE:-4PTS
    call WriteString
    mov dh, 16
    mov dl, 27
    call GotoxyC
    mov edx, OFFSET msgYellowDesc3  ;HIT CAR -2 PTS
    call WriteString
    
    ; Red taxi ASCII ART in column 70(right side)
    mov eax, lightRed + (blue * 16)
    call SetTextColor
    mov dh, 8
    mov dl, 70
    call GotoxyC
    mov edx, OFFSET taxiArt1
    call WriteString
    mov dh, 9
    mov dl, 70
    call GotoxyC
    mov edx, OFFSET taxiArt2
    call WriteString
    mov dh, 10
    mov dl, 70
    call GotoxyC
    mov edx, OFFSET taxiArt3
    call WriteString
    mov dh, 11
    mov dl, 70
    call GotoxyC
    mov edx, OFFSET taxiArt4
    call WriteString
    
    mov dh, 13
    mov dl, 74
    call GotoxyC
    mov edx, OFFSET msgRedTaxi    ;[2] red taxi
    call WriteString
    mov dh, 14
    mov dl, 74
    call GotoxyC
    mov eax, orange + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgRedDesc
    call WriteString
    mov dh, 15
    mov dl, 74
    call GotoxyC
    mov eax, white + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgRedDesc2    ;obstacle:-2 pts
    call WriteString
    mov dh, 16
    mov dl, 74
    call GotoxyC
    mov edx, OFFSET msgRedDesc3   ;hit car:-3 pts
    call WriteString
    
    mov dh, 22
    mov dl, 56
    call GotoxyC
    mov edx, OFFSET msgSelect
    call WriteString

TaxiWait:
    call ReadChar
    cmp al, '1'
    je PickYel
    cmp al, '2'
    je PickRed   
    jmp TaxiWait      ;invalid key

PickYel:
    mov taxiColor, 14    ;bright yellow
    mov taxiType, 0      ;1=yellow (fast)
    mov taxiMoveRate, 1  ;moves every 1 tick
    jmp TaxiDone
PickRed:
    mov taxiColor, 12   ;bright red
    mov taxiType, 1     ; 2= red (slow)
    mov taxiMoveRate, 3 ; moves every 3 ticks
TaxiDone:
    pop edx
    pop eax
    ret
ChooseTaxi ENDP


; player name (max 10 characters), defaults to driver

GetName PROC
    push eax
    push ecx
    push edx
    push esi
    push edi
    
    call Clrscr
    call MenuBackgrnd
    
    mov dh, 14
    mov dl, 48
    call GotoxyC
    mov eax, yellow + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgName    ;enetr name
    call WriteString
    
    mov eax, white + (blue * 16)
    call SetTextColor
    mov edx, OFFSET playerName    ; buffer to store name
    mov ecx, 10                   ; max 10 characters
    call ReadString               ; read input string 
    
    cmp eax, 0 
    jne NameOK                    ; if something was entered then skip default
    mov esi, OFFSET defaultName
    mov edi, OFFSET playerName
    mov ecx, 7
    call CopyStr
NameOK:
    pop edi
    pop esi
    pop edx
    pop ecx
    pop eax
    ret
GetName ENDP
; Setup and Board Generation

SetupGame PROC
    push eax
    push ebx
    push ecx
    push edx
    push esi
    push edi
    
    ;reset core game state
    mov gameRunning, 1
    mov gamePaused, 0
    mov score, 0
    mov hasPassenger, 0
    mov showDest, 0
    mov totalDelivered, 0
    mov consecutiveDrops, 0
    mov taxiX, 5
    mov taxiY, 5
    mov animFrame, 0
    mov npcMoveCounter, 0
    mov pplMoveCounter, 0
    mov careerLevel, 1
    mov speedIncreases, 0
    mov wallFlag, 0
    mov collisionFlag, 0
    mov taxiMoveCounter, 0
    mov timerTicks, 0
    mov taxiDir, 3
    mov fuel, FUEL_MAX
    mov shieldOn, 0
    mov speedTicks, 0
    mov freezeTicks, 0
    mov crashTicks, 0
    mov floatTicks, 0
    mov comboMult, 1
    mov comboTimer, 0
    mov bestCombo, 1
    mov bonusType[0], BT_POINTS
    mov bonusType[1], BT_FUEL
    mov bonusType[2], BT_SHIELD
    mov bonusType[3], BT_SPEED
    mov bonusType[4], BT_FREEZE
    ; time attack and daily both use the clock
    mov timedMode, 0
    cmp gameMode, MODE_TIME
    je SetTimed
    cmp gameMode, MODE_DAILY
    jne NotTimed
SetTimed:
    mov timedMode, 1
NotTimed:
    ; daily uses todays date as the seed so the city is the same all day
    cmp gameMode, MODE_DAILY
    jne RndSeed
    call DateSeed
    jmp SeedDn
RndSeed:
    call Random32
    mov rngSeed, eax
SeedDn:
    ; set timer based on difficulty
    cmp difficulty, DIFF_EASY
    jne NotEasyT
    mov gameTimer, 180   ; easy = 180 sec
    mov comboWindow, 450 ; about 30 sec between drops for a combo
    jmp TimSet
NotEasyT:
    cmp difficulty, DIFF_MEDIUM
    jne NotMedT
    mov gameTimer, 120   ; med= 120 secs
    mov comboWindow, 360
    jmp TimSet
NotMedT:
    mov gameTimer, 90    ; hard = 90 sec
    mov comboWindow, 270
TimSet:
    ; reset NPC speed to base value
    mov eax, npcBaseSpeed
    mov npcSpeed, eax
    ; set numberof passengers based on gamed mode
    cmp gameMode, MODE_CAREER
    jne NotCarS
    mov passengersLeft, 5   ; Career: deliver exactly 5
    jmp PassSD
NotCarS:
    mov passengersLeft, 99  ; time/endless:unlimited
PassSD:
    ; reactivate all passengers and bonuses
    mov pass1Active, 1
    mov pass2Active, 1
    mov pass3Active, 1
    mov pass4Active, 1
    mov pass5Active, 1
    
    mov bonus1Active, 1
    mov bonus2Active, 1
    mov bonus3Active, 1
    mov bonus4Active, 1
    mov bonus5Active, 1
    
    ; board fills the window, stats panel goes on the right edge
    call GetConSize
    mov eax, conW
    sub eax, PANEL_W + 1  ;panel and a 1 column gap
    cmp eax, MAX_W
    jle BwMax
    mov eax, MAX_W
BwMax:
    cmp eax, BOARD_W
    jge BwMin
    mov eax, BOARD_W
BwMin:
    mov boardW, eax
    inc eax
    mov statsX, eax
    mov eax, conH
    dec eax               ;last row stays free so nothing scrolls
    cmp eax, MAX_H
    jle BhMax
    mov eax, MAX_H
BhMax:
    cmp eax, BOARD_H
    jge BhMin
    mov eax, BOARD_H
BhMin:
    mov boardH, eax
    ; pause and countdown box goes in the middle of the board
    mov eax, boardW
    sub eax, BOARD_W
    shr eax, 1
    mov offX, eax
    mov eax, boardH
    sub eax, BOARD_H
    shr eax, 1
    mov offY, eax

    call MakeBoard        ; create road layout
    call DecorateBoard    ; lanes, zebras, sidewalks, buildings, parks
    call RandPassengers   ; randomize passenger pickup/dropoff location
    call Randomizenpcs         ; random generation of npcs
    call RandomizeBonuses      ; place bonus items on roads
    mov eax, yellow + (blue * 16)
    call SetTextColor     ; clrscr fills the whole window with this color
    call Clrscr           ; clear screen before game play
    ; controls on the free row under the board
    mov eax, boardW
    sub eax, LENGTHOF msgHint
    shr eax, 1
    mov dl, al
    mov dh, BYTE PTR boardH
    call Gotoxy
    mov edx, OFFSET msgHint
    call WriteString
    
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
SetupGame ENDP


; MAKE BOARD - 100 x 29 or bigger, same pattern repeats over the window

MakeBoard PROC
    push eax
    push ebx
    push ecx
    push edx
    push esi
    push edi
    
    ;filling entire board with value 1 (off-road)
    mov edi, OFFSET gameBoard
    mov ecx, MAX_W * MAX_H
    mov al, 1
FillB:
    mov [edi], al
    inc edi
    dec ecx
    cmp ecx, 0
    jg FillB
    
    ; Horizontal roads, 2 lanes every 6 rows
    mov ebx, 1
HRdLp:
    mov eax, ebx
    inc eax
    mov edx, boardH
    sub edx, 3
    cmp eax, edx
    jg HRdEnd
    call DrawH
    inc ebx
    call DrawH
    add ebx, 5
    jmp HRdLp
HRdEnd:
    mov ebx, boardH
    sub ebx, 2
    call DrawH            ; bottom road

    ; Vertical roads, 2 lanes every 22 columns
    mov ecx, 1
    call DrawV
    mov ecx, 2
    call DrawV
    mov ecx, 20
VRdLp:
    mov eax, ecx
    inc eax
    mov edx, boardW
    sub edx, 7
    cmp eax, edx
    jg VRdEnd
    call DrawV
    inc ecx
    call DrawV
    add ecx, 21
    jmp VRdLp
VRdEnd:
    mov ecx, boardW
    sub ecx, 3
    call DrawV
    inc ecx
    call DrawV            ; right edge road
    
    ; Random segments
    mov eax, 22
    call RandRange
    add eax, 28    ; total random segments 28 to 29
    imul eax, boardW
    imul eax, boardH
    mov edx, 0
    mov ecx, BOARD_W * BOARD_H
    div ecx        ; more segments on a bigger board
    mov ecx, eax
    
RndLp:
    push ecx
    call RandomRoadSegADD ; add one random horizontal or vertical  raod
    pop ecx
    dec ecx
    cmp ecx, 0
    jg RndLp
    
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
MakeBoard ENDP

; DRAW HORIZONTAL ROAD


DrawH PROC
    push eax
    push ecx
    push edi
    
    mov ecx, 0       ; coloumn index
HLp:
    mov eax, ebx
    call MultBy100  ; convert row to offset (rowx100)
    add eax, ecx    ; add column
    mov edi, OFFSET gameBoard
    add edi, eax
    mov BYTE PTR [edi], 0    ;0=road
    
    inc ecx
    cmp ecx, boardW
    jl HLp            ; continue  across full width
    
    pop edi
    pop ecx
    pop eax
    ret
DrawH ENDP


; DRAW VERTICAL ROAD

DrawV PROC
    push eax
    push ebx
    push edi
    
    mov ebx, 0     ; row index
VLp:
    mov eax, ebx
    call MultBy100
    add eax, ecx     ; add column offset
    mov edi, OFFSET gameBoard
    add edi, eax
    mov BYTE PTR [edi], 0   ;0=road
    
    inc ebx
    cmp ebx, boardH
    jl VLp         ;continue down full height
    
    pop edi
    pop ebx
    pop eax
    ret
DrawV ENDP


; ADD RANDOM ROAD SEGMENT


RandomRoadSegADD PROC
    push eax
    push ebx
    push ecx
    push edx
    push esi
    push edi
    
    mov eax, 2
    call RandRange    ; 50% chance horizontal or vertical
    cmp eax, 0
    je HSg
    jmp VSg
    
HSg:
    mov eax, boardH   ; horizontal segment
    sub eax, 6
    call RandRange
    add eax, 3
    mov ebx, eax
    
    mov eax, boardW
    sub eax, 28
    call RandRange
    add eax, 5
    mov ecx, eax       ; starting column
    
    mov eax, 22
    call RandRange
    add eax, 14
    mov edx, eax      ; length (14-35 cells)
    
    mov esi, 2        ; width = 2 lanes
    
DrHS:
    push ebx
    push esi
DrHSW:
    ; bounds check
    cmp ebx, boardH
    jge SkHD
    cmp ecx, boardW
    jge SkHD
    cmp ebx, 0
    jl SkHD
    cmp ecx, 0
    jl SkHD
    
    mov eax, ebx
    call MultBy100
    add eax, ecx
    mov edi, OFFSET gameBoard
    add edi, eax
    mov BYTE PTR [edi], 0     ;carve road
    
SkHD:
    inc ebx
    dec esi
    cmp esi, 0
    jg DrHSW
    pop esi
    pop ebx
    
    inc ecx       ;move right
    dec edx
    cmp edx, 0
    jg DrHS
    jmp SgEnd
    
VSg:                 ;vertical segment
    mov eax, boardW
    sub eax, 6
    call RandRange
    add eax, 3
    mov ecx, eax    ;starting column
    
    mov eax, boardH
    sub eax, 16
    call RandRange
    add eax, 3
    mov ebx, eax    ; starting row
    
    mov eax, 14
    call RandRange
    add eax, 10
    mov edx, eax   ; length (10-23 cells)
     
    mov esi, 2     ;width = 2 lanes
    
DrVS:
    push ecx
    push esi
DrVSW:
    ;bounds check
    cmp ebx, boardH
    jge SkVD
    cmp ecx, boardW
    jge SkVD
    cmp ebx, 0
    jl SkVD
    cmp ecx, 0
    jl SkVD
    
    mov eax, ebx
    call MultBy100
    add eax, ecx
    mov edi, OFFSET gameBoard
    add edi, eax
    mov BYTE PTR [edi], 0
    
SkVD:
    inc ecx
    dec esi
    cmp esi, 0
    jg DrVSW
    pop esi
    pop ecx
    
    inc ebx     ;move down
    dec edx
    cmp edx, 0
    jg DrVS

SgEnd:
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
RandomRoadSegADD ENDP


; RANDOMIZE PASSENGERS LOCATIONS


RandPassengers PROC
    push eax
    push ebx
    push ecx
    push edi
    
TrP1:
    mov eax, boardW
    sub eax, 16
    call RandRange
    add eax, 8
    mov ebx, eax
    mov eax, boardH
    sub eax, 14
    call RandRange
    add eax, 7
    mov ecx, eax
    mov eax, ecx
    call MultBy100
    add eax, ebx
    mov edi, OFFSET gameBoard
    add edi, eax
    cmp BYTE PTR [edi], 0
    jne TrP1
    mov pass1X, ebx
    mov pass1Y, ecx
    
TrD1:
    mov eax, boardW
    sub eax, 16
    call RandRange
    add eax, 8
    mov ebx, eax
    mov eax, boardH
    sub eax, 14
    call RandRange
    add eax, 7
    mov ecx, eax
    mov eax, ecx
    call MultBy100
    add eax, ebx
    mov edi, OFFSET gameBoard
    add edi, eax
    cmp BYTE PTR [edi], 0
    jne TrD1
    mov pass1DestX, ebx
    mov pass1DestY, ecx
    
TrP2:
    mov eax, boardW
    sub eax, 16
    call RandRange
    add eax, 8
    mov ebx, eax
    mov eax, boardH
    sub eax, 14
    call RandRange
    add eax, 7
    mov ecx, eax
    mov eax, ecx
    call MultBy100
    add eax, ebx
    mov edi, OFFSET gameBoard
    add edi, eax
    cmp BYTE PTR [edi], 0
    jne TrP2
    mov pass2X, ebx
    mov pass2Y, ecx
    
TrD2:
    mov eax, boardW
    sub eax, 16
    call RandRange
    add eax, 8
    mov ebx, eax
    mov eax, boardH
    sub eax, 14
    call RandRange
    add eax, 7
    mov ecx, eax
    mov eax, ecx
    call MultBy100
    add eax, ebx
    mov edi, OFFSET gameBoard
    add edi, eax
    cmp BYTE PTR [edi], 0
    jne TrD2
    mov pass2DestX, ebx
    mov pass2DestY, ecx
    
TrP3:
    mov eax, boardW
    sub eax, 16
    call RandRange
    add eax, 8
    mov ebx, eax
    mov eax, boardH
    sub eax, 14
    call RandRange
    add eax, 7
    mov ecx, eax
    mov eax, ecx
    call MultBy100
    add eax, ebx
    mov edi, OFFSET gameBoard
    add edi, eax
    cmp BYTE PTR [edi], 0
    jne TrP3
    mov pass3X, ebx
    mov pass3Y, ecx
    
TrD3:
    mov eax, boardW
    sub eax, 16
    call RandRange
    add eax, 8
    mov ebx, eax
    mov eax, boardH
    sub eax, 14
    call RandRange
    add eax, 7
    mov ecx, eax
    mov eax, ecx
    call MultBy100
    add eax, ebx
    mov edi, OFFSET gameBoard
    add edi, eax
    cmp BYTE PTR [edi], 0
    jne TrD3
    mov pass3DestX, ebx
    mov pass3DestY, ecx
    
TrP4:
    mov eax, boardW
    sub eax, 16
    call RandRange
    add eax, 8
    mov ebx, eax
    mov eax, boardH
    sub eax, 14
    call RandRange
    add eax, 7
    mov ecx, eax
    mov eax, ecx
    call MultBy100
    add eax, ebx
    mov edi, OFFSET gameBoard
    add edi, eax
    cmp BYTE PTR [edi], 0
    jne TrP4
    mov pass4X, ebx
    mov pass4Y, ecx
    
TrD4:
    mov eax, boardW
    sub eax, 16
    call RandRange
    add eax, 8
    mov ebx, eax
    mov eax, boardH
    sub eax, 14
    call RandRange
    add eax, 7
    mov ecx, eax
    mov eax, ecx
    call MultBy100
    add eax, ebx
    mov edi, OFFSET gameBoard
    add edi, eax
    cmp BYTE PTR [edi], 0
    jne TrD4
    mov pass4DestX, ebx
    mov pass4DestY, ecx

TrP5:
    mov eax, boardW
    sub eax, 16
    call RandRange
    add eax, 8
    mov ebx, eax
    mov eax, boardH
    sub eax, 14
    call RandRange
    add eax, 7
    mov ecx, eax
    mov eax, ecx
    call MultBy100
    add eax, ebx
    mov edi, OFFSET gameBoard
    add edi, eax
    cmp BYTE PTR [edi], 0
    jne TrP5
    mov pass5X, ebx
    mov pass5Y, ecx
   
TrD5:
    mov eax, boardW
    sub eax, 16
    call RandRange
    add eax, 8
    mov ebx, eax
    mov eax, boardH
    sub eax, 14
    call RandRange
    add eax, 7
    mov ecx, eax
    mov eax, ecx
    call MultBy100
    add eax, ebx
    mov edi, OFFSET gameBoard
    add edi, eax
    cmp BYTE PTR [edi], 0
    jne TrD5
    mov pass5DestX, ebx
    mov pass5DestY, ecx
    
    call TaxiPlacement
    
    pop edi
    pop ecx
    pop ebx
    pop eax
    ret
RandPassengers ENDP

; PLACE TAXI ON ROAD

TaxiPlacement PROC
    push eax
    push ebx
    push ecx
    push edi
    
TrTxi:
    mov eax, boardW
    sub eax, 20
    call RandRange
    add eax, 10
    mov ebx, eax
    mov eax, boardH
    sub eax, 18
    call RandRange
    add eax, 9
    mov ecx, eax
    mov eax, ecx
    call MultBy100
    add eax, ebx
    mov edi, OFFSET gameBoard
    add edi, eax
    cmp BYTE PTR [edi], 0
    jne TrTxi     ; not road so retry
    mov taxiX, ebx
    mov taxiY, ecx
    
    pop edi
    pop ecx
    pop ebx
    pop eax
    ret
TaxiPlacement ENDP

; RANDOMIZE BONUSES


RandomizeBonuses PROC
    push eax
    push ebx
    push ecx
    push edi
    
TrB1:
    mov eax, boardW
    sub eax, 16
    call RandRange
    add eax, 8
    mov ebx, eax
    mov eax, boardH
    sub eax, 14
    call RandRange
    add eax, 7
    mov ecx, eax
    mov eax, ecx
    call MultBy100
    add eax, ebx
    mov edi, OFFSET gameBoard
    add edi, eax
    cmp BYTE PTR [edi], 0
    jne TrB1
    mov bonus1X, ebx
    mov bonus1Y, ecx
    
TrB2:
    mov eax, boardW
    sub eax, 16
    call RandRange
    add eax, 8
    mov ebx, eax
    mov eax, boardH
    sub eax, 14
    call RandRange
    add eax, 7
    mov ecx, eax
    mov eax, ecx
    call MultBy100
    add eax, ebx
    mov edi, OFFSET gameBoard
    add edi, eax
    cmp BYTE PTR [edi], 0
    jne TrB2
    mov bonus2X, ebx
    mov bonus2Y, ecx
    
TrB3:
    mov eax, boardW
    sub eax, 16
    call RandRange
    add eax, 8
    mov ebx, eax
    mov eax, boardH
    sub eax, 14
    call RandRange
    add eax, 7
    mov ecx, eax
    mov eax, ecx
    call MultBy100
    add eax, ebx
    mov edi, OFFSET gameBoard
    add edi, eax
    cmp BYTE PTR [edi], 0
    jne TrB3
    mov bonus3X, ebx
    mov bonus3Y, ecx
    
TrB4:
    mov eax, boardW
    sub eax, 16
    call RandRange
    add eax, 8
    mov ebx, eax
    mov eax, boardH
    sub eax, 14
    call RandRange
    add eax, 7
    mov ecx, eax
    mov eax, ecx
    call MultBy100
    add eax, ebx
    mov edi, OFFSET gameBoard
    add edi, eax
    cmp BYTE PTR [edi], 0
    jne TrB4
    mov bonus4X, ebx
    mov bonus4Y, ecx
    
TrB5:
    mov eax, boardW
    sub eax, 16
    call RandRange
    add eax, 8
    mov ebx, eax
    mov eax, boardH
    sub eax, 14
    call RandRange
    add eax, 7
    mov ecx, eax
    mov eax, ecx
    call MultBy100
    add eax, ebx
    mov edi, OFFSET gameBoard
    add edi, eax
    cmp BYTE PTR [edi], 0
    jne TrB5
    mov bonus5X, ebx
    mov bonus5Y, ecx
    
    pop edi
    pop ecx
    pop ebx
    pop eax
    ret
RandomizeBonuses ENDP


; RANDOMIZE ALL NPCs

Randomizenpcs PROC
    push eax
    push ebx
    push ecx
    push edi
    
TrC1:
    mov eax, boardW
    sub eax, 16
    call RandRange
    add eax, 8
    mov ebx, eax
    mov eax, boardH
    sub eax, 14
    call RandRange
    add eax, 7
    mov ecx, eax
    mov eax, ecx
    call MultBy100
    add eax, ebx
    mov edi, OFFSET gameBoard
    add edi, eax
    cmp BYTE PTR [edi], 0
    jne TrC1
    mov npcCar1X, ebx
    mov npcCar1Y, ecx
    mov eax, 2
    call RandRange
    add eax, 2
    mov npcCar1Dir, eax
    
TrC2:
    mov eax, boardW
    sub eax, 16
    call RandRange
    add eax, 8
    mov ebx, eax
    mov eax, boardH
    sub eax, 14
    call RandRange
    add eax, 7
    mov ecx, eax
    mov eax, ecx
    call MultBy100
    add eax, ebx
    mov edi, OFFSET gameBoard
    add edi, eax
    cmp BYTE PTR [edi], 0
    jne TrC2
    mov npcCar2X, ebx
    mov npcCar2Y, ecx
    mov eax, 2
    call RandRange
    add eax, 2
    mov npcCar2Dir, eax
    
TrC3:
    mov eax, boardW
    sub eax, 16
    call RandRange
    add eax, 8
    mov ebx, eax
    mov eax, boardH
    sub eax, 14
    call RandRange
    add eax, 7
    mov ecx, eax
    mov eax, ecx
    call MultBy100
    add eax, ebx
    mov edi, OFFSET gameBoard
    add edi, eax
    cmp BYTE PTR [edi], 0
    jne TrC3
    mov npcCar3X, ebx
    mov npcCar3Y, ecx
    mov eax, 2
    call RandRange
    mov npcCar3Dir, eax
    
TrC4:
    mov eax, boardW
    sub eax, 16
    call RandRange
    add eax, 8
    mov ebx, eax
    mov eax, boardH
    sub eax, 14
    call RandRange
    add eax, 7
    mov ecx, eax
    mov eax, ecx
    call MultBy100
    add eax, ebx
    mov edi, OFFSET gameBoard
    add edi, eax
    cmp BYTE PTR [edi], 0
    jne TrC4
    mov npcCar4X, ebx
    mov npcCar4Y, ecx
    mov eax, 2
    call RandRange
    mov npcCar4Dir, eax
    
TrC5:
    mov eax, boardW
    sub eax, 16
    call RandRange
    add eax, 8
    mov ebx, eax
    mov eax, boardH
    sub eax, 14
    call RandRange
    add eax, 7
    mov ecx, eax
    mov eax, ecx
    call MultBy100
    add eax, ebx
    mov edi, OFFSET gameBoard
    add edi, eax
    cmp BYTE PTR [edi], 0
    jne TrC5
    mov npcCar5X, ebx
    mov npcCar5Y, ecx
    mov eax, 2
    call RandRange
    add eax, 2
    mov npcCar5Dir, eax
    
TrC6:
    mov eax, boardW
    sub eax, 16
    call RandRange
    add eax, 8
    mov ebx, eax
    mov eax, boardH
    sub eax, 14
    call RandRange
    add eax, 7
    mov ecx, eax
    mov eax, ecx
    call MultBy100
    add eax, ebx
    mov edi, OFFSET gameBoard
    add edi, eax
    cmp BYTE PTR [edi], 0
    jne TrC6
    mov npcCar6X, ebx
    mov npcCar6Y, ecx
    mov eax, 2
    call RandRange
    add eax, 2
    mov npcCar6Dir, eax
    
TrC7:
    mov eax, boardW
    sub eax, 16
    call RandRange
    add eax, 8
    mov ebx, eax
    mov eax, boardH
    sub eax, 14
    call RandRange
    add eax, 7
    mov ecx, eax
    mov eax, ecx
    call MultBy100
    add eax, ebx
    mov edi, OFFSET gameBoard
    add edi, eax
    cmp BYTE PTR [edi], 0
    jne TrC7
    mov npcCar7X, ebx
    mov npcCar7Y, ecx
    mov eax, 2
    call RandRange
    mov npcCar7Dir, eax
    
TrC8:
    mov eax, boardW
    sub eax, 16
    call RandRange
    add eax, 8
    mov ebx, eax
    mov eax, boardH
    sub eax, 14
    call RandRange
    add eax, 7
    mov ecx, eax
    mov eax, ecx
    call MultBy100
    add eax, ebx
    mov edi, OFFSET gameBoard
    add edi, eax
    cmp BYTE PTR [edi], 0
    jne TrC8
    mov npcCar8X, ebx
    mov npcCar8Y, ecx
    mov eax, 2
    call RandRange
    mov npcCar8Dir, eax
    
    call Randomizenpedestrians
    
    pop edi
    pop ecx
    pop ebx
    pop eax
    ret
Randomizenpcs ENDP


; RANDOMIZE PEOPLE 

Randomizenpedestrians PROC
    push eax
    push ebx
    push ecx
    push edi
    
TrPp1:
    mov eax, boardW
    sub eax, 16
    call RandRange
    add eax, 8
    mov ebx, eax
    mov eax, boardH
    sub eax, 14
    call RandRange
    add eax, 7
    mov ecx, eax
    mov eax, ecx
    call MultBy100
    add eax, ebx
    mov edi, OFFSET gameBoard
    add edi, eax
    cmp BYTE PTR [edi], 0
    jne TrPp1
    mov npcPpl1X, ebx
    mov npcPpl1Y, ecx
    mov eax, 2
    call RandRange
    add eax, 2
    mov npcPpl1Dir, eax
    
TrPp2:
    mov eax, boardW
    sub eax, 16
    call RandRange
    add eax, 8
    mov ebx, eax
    mov eax, boardH
    sub eax, 14
    call RandRange
    add eax, 7
    mov ecx, eax
    mov eax, ecx
    call MultBy100
    add eax, ebx
    mov edi, OFFSET gameBoard
    add edi, eax
    cmp BYTE PTR [edi], 0
    jne TrPp2
    mov npcPpl2X, ebx
    mov npcPpl2Y, ecx
    mov eax, 2
    call RandRange
    add eax, 2
    mov npcPpl2Dir, eax

TrPp3:
    mov eax, boardW
    sub eax, 16
    call RandRange
    add eax, 8
    mov ebx, eax
    mov eax, boardH
    sub eax, 14
    call RandRange
    add eax, 7
    mov ecx, eax
    mov eax, ecx
    call MultBy100
    add eax, ebx
    mov edi, OFFSET gameBoard
    add edi, eax
    cmp BYTE PTR [edi], 0
    jne TrPp3
    mov npcPpl3X, ebx
    mov npcPpl3Y, ecx
    mov eax, 2
    call RandRange
    add eax, 2
    mov npcPpl3Dir, eax

TrPp4:
    mov eax, boardW
    sub eax, 16
    call RandRange
    add eax, 8
    mov ebx, eax
    mov eax, boardH
    sub eax, 14
    call RandRange
    add eax, 7
    mov ecx, eax
    mov eax, ecx
    call MultBy100
    add eax, ebx
    mov edi, OFFSET gameBoard
    add edi, eax
    cmp BYTE PTR [edi], 0
    jne TrPp4
    mov npcPpl4X, ebx
    mov npcPpl4Y, ecx
    mov eax, 2
    call RandRange
    add eax, 2
    mov npcPpl4Dir, eax

TrPp5:
    mov eax, boardW
    sub eax, 16
    call RandRange
    add eax, 8
    mov ebx, eax
    mov eax, boardH
    sub eax, 14
    call RandRange
    add eax, 7
    mov ecx, eax
    mov eax, ecx
    call MultBy100
    add eax, ebx
    mov edi, OFFSET gameBoard
    add edi, eax
    cmp BYTE PTR [edi], 0
    jne TrPp5
    mov npcPpl5X, ebx
    mov npcPpl5Y, ecx
    mov eax, 2
    call RandRange
    add eax, 2
    mov npcPpl5Dir, eax

TrPp6:
    mov eax, boardW
    sub eax, 16
    call RandRange
    add eax, 8
    mov ebx, eax
    mov eax, boardH
    sub eax, 14
    call RandRange
    add eax, 7
    mov ecx, eax
    mov eax, ecx
    call MultBy100
    add eax, ebx
    mov edi, OFFSET gameBoard
    add edi, eax
    cmp BYTE PTR [edi], 0
    jne TrPp6
    mov npcPpl6X, ebx
    mov npcPpl6Y, ecx
    mov eax, 2
    call RandRange
    add eax, 2
    mov npcPpl6Dir, eax
    
    pop edi
    pop ecx
    pop ebx
    pop eax
    ret
Randomizenpedestrians ENDP

; MOVE ALL NPCs in Cars fixed straight line

MoveAllNPCs PROC
    push eax
    push ebx
    push ecx
    push edx
    push edi
    
    call MvC1
    call MvC2
    call MvC3
    call MvC4
    call MvC5
    call MvC6
    call MvC7
    call MvC8
    
    pop edi
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
MoveAllNPCs ENDP

; MOVE ALL PEDESTRIANS

MoveAllPeople PROC
    push eax
    push ebx
    push ecx
    push edx
    push edi
    
    call MvP1
    call MvP2
    call MvP3
    call MvP4
    call MvP5
    call MvP6
    
    pop edi
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
MoveAllPeople ENDP


; MOVE NPC CAR IN FIXED DIRECTION

MvCarFix PROC
    push eax
    push esi
    push edi
    
    mov esi, [ebx]
    mov edi, [ecx]
    mov eax, [edx]
    
    cmp eax, 0
    je TrUp
    cmp eax, 1
    je TrDn
    cmp eax, 2
    je TrLf
    jmp TrRt     ;DEFAULT TO RIGHT
    
TrUp:
    cmp edi, 1
    jle RevV       ;AT TOP EDGE SO REVERSE
    dec edi        ;MOVE UP
    jmp ChkMv
    
TrDn:
    push eax
    mov eax, boardH
    dec eax
    cmp edi, eax
    pop eax
    jge RevV      ;BOTTOM EDGE SO REVERSE
    inc edi       ;MOVE DOWN
    jmp ChkMv
    
TrLf:
    cmp esi, 1
    jle RevH      ;AT LEFT EDGE SO REVERSE
    dec esi       ;MOVE LEFT
    jmp ChkMv
    
TrRt:
    push eax
    mov eax, boardW
    dec eax
    cmp esi, eax
    pop eax
    jge RevH         ;AT RIGHT EDGE SO REVERSE
    inc esi          ;MOVE RIGHT
    jmp ChkMv

RevV:
    mov eax, [edx]
    cmp eax, 0
    je StDn
    mov DWORD PTR [edx], 0
    jmp MvDn
StDn:
    mov DWORD PTR [edx], 1
    jmp MvDn

RevH:
    mov eax, [edx]
    cmp eax, 2
    je StRt
    mov DWORD PTR [edx], 2
    jmp MvDn
StRt:
    mov DWORD PTR [edx], 3
    jmp MvDn
    
ChkMv:
;CHECKING IF THE NEXT TILE IS ROAD (EQUAL TO 0)
    push ebx
    mov eax, edi
    call MultBy100
    add eax, esi
    mov ebx, OFFSET gameBoard
    add ebx, eax
    cmp BYTE PTR [ebx], 0
    pop ebx
    jne RevDir
    
    mov [ebx], esi
    mov [ecx], edi
    jmp MvDn
    
RevDir:

    ; REVERSE DIRECTION WHEN BLOCKED
    mov eax, [edx]
    cmp eax, 0
    je RvDn
    cmp eax, 1
    je RvUp
    cmp eax, 2
    je RvRt
    mov DWORD PTR [edx], 2
    jmp MvDn
RvDn:
    mov DWORD PTR [edx], 1
    jmp MvDn
RvUp:
    mov DWORD PTR [edx], 0
    jmp MvDn
RvRt:
    mov DWORD PTR [edx], 3
    
MvDn:
    pop edi
    pop esi
    pop eax
    ret
MvCarFix ENDP
 
 ;MOVE CARS
MvC1 PROC
    push ebx
    push ecx
    push edx
    mov ebx, OFFSET npcCar1X
    mov ecx, OFFSET npcCar1Y
    mov edx, OFFSET npcCar1Dir
    call MvCarFix
    pop edx
    pop ecx
    pop ebx
    ret
MvC1 ENDP

MvC2 PROC
    push ebx
    push ecx
    push edx
    mov ebx, OFFSET npcCar2X
    mov ecx, OFFSET npcCar2Y
    mov edx, OFFSET npcCar2Dir
    call MvCarFix
    pop edx
    pop ecx
    pop ebx
    ret
MvC2 ENDP

MvC3 PROC
    push ebx
    push ecx
    push edx
    mov ebx, OFFSET npcCar3X
    mov ecx, OFFSET npcCar3Y
    mov edx, OFFSET npcCar3Dir
    call MvCarFix
    pop edx
    pop ecx
    pop ebx
    ret
MvC3 ENDP

MvC4 PROC
    push ebx
    push ecx
    push edx
    mov ebx, OFFSET npcCar4X
    mov ecx, OFFSET npcCar4Y
    mov edx, OFFSET npcCar4Dir
    call MvCarFix
    pop edx
    pop ecx
    pop ebx
    ret
MvC4 ENDP

MvC5 PROC
    push ebx
    push ecx
    push edx
    mov ebx, OFFSET npcCar5X
    mov ecx, OFFSET npcCar5Y
    mov edx, OFFSET npcCar5Dir
    call MvCarFix
    pop edx
    pop ecx
    pop ebx
    ret
MvC5 ENDP

MvC6 PROC
    push ebx
    push ecx
    push edx
    mov ebx, OFFSET npcCar6X
    mov ecx, OFFSET npcCar6Y
    mov edx, OFFSET npcCar6Dir
    call MvCarFix
    pop edx
    pop ecx
    pop ebx
    ret
MvC6 ENDP

MvC7 PROC
    push ebx
    push ecx
    push edx
    mov ebx, OFFSET npcCar7X
    mov ecx, OFFSET npcCar7Y
    mov edx, OFFSET npcCar7Dir
    call MvCarFix
    pop edx
    pop ecx
    pop ebx
    ret
MvC7 ENDP

MvC8 PROC
    push ebx
    push ecx
    push edx
    mov ebx, OFFSET npcCar8X
    mov ecx, OFFSET npcCar8Y
    mov edx, OFFSET npcCar8Dir
    call MvCarFix
    pop edx
    pop ecx
    pop ebx
    ret
MvC8 ENDP


; MOVE PEDESTRIANS 

MvP1 PROC
    push ebx
    push ecx
    push edx
    mov ebx, OFFSET npcPpl1X
    mov ecx, OFFSET npcPpl1Y
    mov edx, OFFSET npcPpl1Dir
    call MvCarFix
    pop edx
    pop ecx
    pop ebx
    ret
MvP1 ENDP

MvP2 PROC
    push ebx
    push ecx
    push edx
    mov ebx, OFFSET npcPpl2X
    mov ecx, OFFSET npcPpl2Y
    mov edx, OFFSET npcPpl2Dir
    call MvCarFix
    pop edx
    pop ecx
    pop ebx
    ret
MvP2 ENDP

MvP3 PROC
    push ebx
    push ecx
    push edx
    mov ebx, OFFSET npcPpl3X
    mov ecx, OFFSET npcPpl3Y
    mov edx, OFFSET npcPpl3Dir
    call MvCarFix
    pop edx
    pop ecx
    pop ebx
    ret
MvP3 ENDP

MvP4 PROC
    push ebx
    push ecx
    push edx
    mov ebx, OFFSET npcPpl4X
    mov ecx, OFFSET npcPpl4Y
    mov edx, OFFSET npcPpl4Dir
    call MvCarFix
    pop edx
    pop ecx
    pop ebx
    ret
MvP4 ENDP

MvP5 PROC
    push ebx
    push ecx
    push edx
    mov ebx, OFFSET npcPpl5X
    mov ecx, OFFSET npcPpl5Y
    mov edx, OFFSET npcPpl5Dir
    call MvCarFix
    pop edx
    pop ecx
    pop ebx
    ret
MvP5 ENDP

MvP6 PROC
    push ebx
    push ecx
    push edx
    mov ebx, OFFSET npcPpl6X
    mov ecx, OFFSET npcPpl6Y
    mov edx, OFFSET npcPpl6Dir
    call MvCarFix
    pop edx
    pop ecx
    pop ebx
    ret
MvP6 ENDP

; box in the middle of the board (rows 12-16, cols 43-56)
DrawMidBox PROC
    pushad
    mov dh, 12
    mov dl, 43
    mov bh, 5
    mov bl, 14
    mov eax, yellow + (blue * 16)
    call AddOff
    call DrawBox
    popad
    ret
DrawMidBox ENDP

; 3 2 1 GO before the round starts
Countdown PROC
    pushad
    call Renderrr
    call RenderrrStats
    mov ecx, 3
CdLp:
    call DrawMidBox
    mov dh, 14
    mov dl, 49
    call GotoxyC
    mov eax, yellow + (blue * 16)
    call SetTextColor
    mov eax, ecx
    call WriteDec
    mov eax, 660
    mov ebx, 80
    call PlaySfx
    mov esi, 6             ;blink the taxi with the YOU label while we count
CdBlink:
    mov eax, esi
    and eax, 1
    call ShowYou
    mov eax, 95
    call Delay
    dec esi
    jnz CdBlink
    dec ecx
    jnz CdLp
    call DrawMidBox
    mov dh, 14
    mov dl, 48
    call GotoxyC
    mov eax, lightGreen + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgGo
    call WriteString
    mov eax, 1
    call ShowYou
    mov eax, 1320
    mov ebx, 80
    call PlaySfx
    mov eax, 400
    call Delay
    call Renderrr          ;board again so the label and the box are gone
    popad
    ret
Countdown ENDP

; PLAY GAME
;MAIN GAME LOOP

PlayGame PROC
    push eax
    push ebx
    push ecx
    push edx
    push esi
    push edi

GameLp:
    cmp gameRunning, 0
    je GameEx         ;EXIT IF GAME OVER
    
    cmp gamePaused, 1
    je ShPaus        ; SHOW PAUSE SCREEN IF PAUSED
    
    call Renderrr      ; DRAW ENTIRE BOARD
    call RenderrrStats ;UPDATE RIGHT-SIDE STATS PANEL
    call DrawFloat     ;+points text over the board
    call HandleInput ;PROCESS PLAYER CONTROLS
    cmp gameRunning, 0
    je GameEx          ;won or quit during input

    call CheckCols   ;CHECKING THE COLLISIONS
    call TickTimers  ;power-ups, combo, flashes

    cmp fuel, 0
    jne FuelOk
    mov gameRunning, 0
    mov endMsg, OFFSET msgNoFuel
    call ShowGameOver  ;out of fuel ends the round, score still saves
    jmp GameEx
FuelOk:
    cmp freezeTicks, 0
    jne SkPpl          ;freeze power-up so nobody moves

    ; NPC car movement
    inc npcMoveCounter
    mov eax, npcMoveCounter
    push edx
    mov edx, 0
    mov ebx, npcSpeed     ;EAX=QUOTIENT, EDX=REMAINDER
    div ebx
    cmp edx, 0
    pop edx
    jne SkNPC
    call MoveAllNPCs     ;TIME TO MOVE CARS
SkNPC:
    
    ; Pedestrian movement (slower)
    inc pplMoveCounter
    mov eax, pplMoveCounter
    push edx
    mov edx, 0
    mov ebx, 8
    div ebx
    cmp edx, 0
    pop edx
    jne SkPpl
    call MoveAllPeople
SkPpl:
    
    ; Timer for TIME and DAILY mode
    cmp timedMode, 1
    jne NoTim
    inc timerTicks
    cmp timerTicks, 15 ; Adjusted for real-time (approx)
    jl NoTim
    mov timerTicks, 0
    cmp gameTimer, 0
    je TimUp
    dec gameTimer
    cmp gameTimer, 0
    jne NoTim
TimUp:
    call ShowTimeUp      ;TIME IS UP SO END GAME
    jmp GameEx
NoTim:
    
    inc animFrame       ;FOR BLINKING EFFECTS
    invoke Sleep, 25    
    jmp GameLp

ShPaus:
    call DrawMidBox      ;box in the middle of the board
    mov dh, 13
    mov dl, 46
    call GotoxyC
    mov eax, blue + (yellow * 16)
    call SetTextColor
    mov edx, OFFSET msgPaused
    call WriteString
    mov dh, 15
    mov dl, 45
    call GotoxyC
    mov eax, lightGray + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgResume
    call WriteString
    call HandleInput     ;STILL ALLOW THE UNPAUSING OF THE GAME
    invoke Sleep, 100
    jmp GameLp

GameEx:
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
PlayGame ENDP


; SHOW TIME UP

ShowTimeUp PROC
    push eax
    push edx
    
    call Clrscr
    call MenuBackgrnd
    call EndFrame
    ; FOR "TIME'S UP"
    mov dh, 4
    mov dl, 50
    call GotoxyC
    mov eax, black + (orange * 16)
    call SetTextColor
    mov edx, OFFSET msgTimeUp
    call WriteString
    mov edx, OFFSET loseTune
    call PlayNotes
    call ShowEndStats    ;delivered, score and the high score table
    mov gameRunning, 0      ; end game
    
    pop edx
    pop eax
    ret
ShowTimeUp ENDP

; RENDERRR STATS PANEL 

RenderrrStats PROC
    push eax
    push ebx
    push ecx
    push edx

    ; dark blue panel with a double line frame
    mov dh, 0
    mov dl, BYTE PTR statsX
    mov bh, BYTE PTR boardH   ;full height
    mov bl, PANEL_W
    mov eax, yellow + (blue * 16)
    call DrawBox

    ; Title
    mov dh, 1
    mov dl, BYTE PTR statsX
    add dl, 4
    call Gotoxy
    mov edx, OFFSET msgScoreTitle
    call WriteString

    ; Driver
    mov dh, 2
    mov dl, BYTE PTR statsX
    add dl, 1
    call Gotoxy
    mov ax, 263Ah            ;driver icon
    call WriteSym
    mov al, ' '
    call WriteChar
    mov eax, lightGreen + (blue * 16)
    call SetTextColor
    mov edx, OFFSET playerName
    call WriteString

    ; Score
    mov dh, 3
    mov dl, BYTE PTR statsX
    add dl, 1
    call Gotoxy
    mov eax, yellow + (blue * 16)
    call SetTextColor
    mov ax, 2666h
    call WriteSym
    mov al, ' '
    call WriteChar
    mov edx, OFFSET msgScore
    call WriteString
    mov al, ' '
    call WriteChar
    mov eax, lightGreen + (blue * 16)
    call SetTextColor
    mov eax, score
    call WriteDec

    ; combo
    cmp comboMult, 1
    jle NoCmbPn
    mov dh, 4
    mov dl, BYTE PTR statsX
    add dl, 4
    call Gotoxy
    mov eax, orange + (blue * 16)
    test animFrame, 4
    jz CmbCol
    mov eax, blue + (orange * 16)    ;flashing
CmbCol:
    call SetTextColor
    mov edx, OFFSET msgCombo
    call WriteString
    mov eax, comboMult
    call WriteDec
    mov al, '!'
    call WriteChar
NoCmbPn:

    ; Timer (timed modes) or passengers
    mov dh, 5
    mov dl, BYTE PTR statsX
    add dl, 1
    call Gotoxy
    mov eax, yellow + (blue * 16)
    call SetTextColor
    cmp timedMode, 1
    jne NoTimDsp
    mov ax, 25BAh
    call WriteSym
    mov al, ' '
    call WriteChar
    mov edx, OFFSET msgTime
    call WriteString
    mov al, ' '
    call WriteChar
    mov eax, gameTimer
    cmp eax, 30
    jg TimNorm
    cmp eax, 10
    jg TimWarn
    mov eax, animFrame
    and eax, 8           ;flash in the last 10 sec
    jz TimFl
    mov eax, blue + (orange * 16)
    jmp TimCol
TimFl:
    mov eax, orange + (blue * 16)
    jmp TimCol
TimWarn:
    mov eax, yellow + (blue * 16)
    jmp TimCol
TimNorm:
    mov eax, lightGreen + (blue * 16)
TimCol:
    call SetTextColor
    mov eax, gameTimer
    call WriteDec
    mov al, 's'
    call WriteChar
    jmp AftTim
NoTimDsp:
    mov ax, 263Bh
    call WriteSym
    mov al, ' '
    call WriteChar
    cmp gameMode, MODE_CAREER
    jne ShDelvL
    mov edx, OFFSET msgLeft
    call WriteString
    mov al, ' '
    call WriteChar
    mov eax, lightGreen + (blue * 16)
    call SetTextColor
    mov eax, passengersLeft
    call WriteDec
    ; career progress bar
    mov dh, 6
    mov dl, BYTE PTR statsX
    add dl, 3
    call Gotoxy
    mov ecx, 0
CarBar:
    cmp ecx, totalDelivered
    jge CarEmpty
    mov eax, lightGreen + (blue * 16)
    call SetTextColor
    mov ax, 25A0h        ;delivered
    jmp CarPut
CarEmpty:
    mov eax, white + (blue * 16)
    call SetTextColor
    mov ax, 25A1h        ;still to go
CarPut:
    call WriteSym
    inc ecx
    cmp ecx, 5
    jl CarBar
    jmp AftTim
ShDelvL:
    mov edx, OFFSET msgDelivered
    call WriteString
    mov al, ' '
    call WriteChar
    mov eax, lightGreen + (blue * 16)
    call SetTextColor
    mov eax, totalDelivered
    call WriteDec
AftTim:

    ; Mode
    mov dh, 7
    mov dl, BYTE PTR statsX
    add dl, 1
    call Gotoxy
    mov eax, yellow + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgMode
    call WriteString
    mov al, ' '
    call WriteChar
    mov eax, orange + (blue * 16)
    call SetTextColor
    mov eax, gameMode
    call ModeName
    call WriteString

    ; Diff
    mov dh, 8
    mov dl, BYTE PTR statsX
    add dl, 1
    call Gotoxy
    mov eax, yellow + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgDiff
    call WriteString
    mov al, ' '
    call WriteChar
    mov eax, orange + (blue * 16)
    call SetTextColor
    cmp difficulty, DIFF_EASY
    je ShEasPn
    cmp difficulty, DIFF_MEDIUM
    je ShMedPn
    mov edx, OFFSET msgDiffHard
    jmp ShDifPn
ShEasPn:
    mov edx, OFFSET msgDiffEasy
    jmp ShDifPn
ShMedPn:
    mov edx, OFFSET msgDiffMed
ShDifPn:
    call WriteString

    ; Taxi
    mov dh, 9
    mov dl, BYTE PTR statsX
    add dl, 1
    call Gotoxy
    mov eax, yellow + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgTaxi
    call WriteString
    mov al, ' '
    call WriteChar
    mov eax, taxiColor
    add eax, (blue * 16)   ;taxi color on the panel blue
    call SetTextColor
    cmp taxiType, 0
    je ShYelPn
    mov edx, OFFSET msgTaxiRed
    jmp ShTaxPn
ShYelPn:
    mov edx, OFFSET msgTaxiYellow
ShTaxPn:
    call WriteString

    ; Speed
    mov dh, 10
    mov dl, BYTE PTR statsX
    add dl, 7
    call Gotoxy
    cmp taxiType, 0
    je ShFastPn
    mov eax, orange + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgSlow
    jmp ShSpdPn
ShFastPn:
    mov eax, lightGreen + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgFast
ShSpdPn:
    call WriteString

    ; Fuel gauge
    mov dh, 11
    mov dl, BYTE PTR statsX
    add dl, 1
    call Gotoxy
    mov eax, yellow + (blue * 16)
    call SetTextColor
    mov ax, 25D8h
    call WriteSym
    mov edx, OFFSET msgFuel
    call WriteString
    mov eax, fuel
    imul eax, 100
    mov edx, 0
    mov ecx, FUEL_MAX
    div ecx              ;eax=percent left
    mov ebx, lightGreen + (blue * 16)
    cmp eax, 50
    jg FuCol
    mov ebx, yellow + (blue * 16)
    cmp eax, 25
    jg FuCol
    mov ebx, orange + (blue * 16)
FuCol:
    mov eax, ebx
    call SetTextColor
    mov eax, fuel
    imul eax, 10
    add eax, FUEL_MAX - 1
    mov edx, 0
    mov ecx, FUEL_MAX
    div ecx              ;eax=full cells (0-10)
    mov ebx, eax
    mov ecx, 0
FuBar:
    mov ax, 2588h        ;full
    cmp ecx, ebx
    jl FuPut
    mov ax, 2591h        ;empty
FuPut:
    call WriteSym
    inc ecx
    cmp ecx, 10
    jl FuBar

    ; Power-ups
    mov dh, 12
    mov dl, BYTE PTR statsX
    add dl, 1
    call Gotoxy
    mov eax, yellow + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgPower
    call WriteString
    mov ecx, 0           ;how many shown
    cmp shieldOn, 1
    jne PwSpd
    mov eax, lightRed + (blue * 16)
    call SetTextColor
    mov ax, 2665h
    call WriteSym
    mov al, ' '
    call WriteChar
    inc ecx
PwSpd:
    cmp speedTicks, 0
    je PwFrz
    mov eax, lightMagenta + (blue * 16)
    call SetTextColor
    mov ax, 00BBh
    call WriteSym
    mov eax, speedTicks
    call TicksToSec
    call WriteDec
    mov al, ' '
    call WriteChar
    inc ecx
PwFrz:
    cmp freezeTicks, 0
    je PwNone
    mov eax, lightCyan + (blue * 16)
    call SetTextColor
    mov ax, 263Ch
    call WriteSym
    mov eax, freezeTicks
    call TicksToSec
    call WriteDec
    inc ecx
PwNone:
    cmp ecx, 0
    jne PwDn
    mov eax, lightGray + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgNone
    call WriteString
PwDn:

    ; Status
    mov dh, 13
    mov dl, BYTE PTR statsX
    add dl, 1
    call Gotoxy
    cmp crashTicks, 0
    je NoCrPn
    mov eax, white + (red * 16)
    test animFrame, 2
    jz CrCol
    mov eax, black + (orange * 16)   ;red and orange flash
CrCol:
    call SetTextColor
    mov edx, OFFSET msgCrash
    call WriteString
    jmp StatEn
NoCrPn:
    cmp hasPassenger, 1
    jne ShFndPn
    mov eax, orange + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgGoToDest
    call WriteString
    jmp StatEn
ShFndPn:
    mov eax, lightGreen + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgFindPass
    call WriteString
StatEn:

    ; arrow to the nearest passenger, or to the drop-off when one is aboard
    mov dh, 14
    mov dl, BYTE PTR statsX
    add dl, 3
    call Gotoxy
    call FindTarget
    cmp eax, 0
    je ArDn
    mov eax, yellow + (blue * 16)
    call SetTextColor
    mov eax, tgtX
    cmp eax, taxiX
    je ArV
    mov ax, 2192h        ;right
    jg ArH
    mov ax, 2190h        ;left
ArH:
    call WriteSym
ArV:
    mov eax, tgtY
    cmp eax, taxiY
    je ArDist
    mov ax, 2193h        ;down
    jg ArV2
    mov ax, 2191h        ;up
ArV2:
    call WriteSym
ArDist:
    mov eax, tgtX
    sub eax, taxiX
    jns ArAx
    neg eax
ArAx:
    mov ebx, eax
    mov eax, tgtY
    sub eax, taxiY
    jns ArAy
    neg eax
ArAy:
    add eax, ebx         ;steps away
    cmp eax, 0
    jne ArNum
    mov edx, OFFSET msgHere
    call WriteString
    jmp ArDn
ArNum:
    push eax
    mov al, ' '
    call WriteChar
    pop eax
    call WriteDec
ArDn:

    ; key at the bottom of the panel
    mov eax, boardH
    sub eax, 9
    mov dh, al
    mov dl, BYTE PTR statsX
    call Gotoxy
    mov eax, yellow + (blue * 16)
    call SetTextColor
    mov ax, 2560h
    call WriteSym
    mov ecx, 17
KeyLn:
    mov ax, 2550h
    call WriteSym
    dec ecx
    jnz KeyLn
    mov ax, 2563h
    call WriteSym
    mov eax, boardH
    sub eax, 8
    mov dh, al
    mov dl, BYTE PTR statsX
    add dl, 8
    call Gotoxy
    mov edx, OFFSET msgKeyTitle
    call WriteString
    mov eax, boardH
    sub eax, 7
    mov dh, al
    mov dl, BYTE PTR statsX
    inc dl
    mov ecx, 0           ;short names
    call DrawKey

    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
RenderrrStats ENDP


; draws one obstacle, al=type ('T' tree or 'B' box)
DrawObst PROC
    push eax
    cmp al, 'T'
    jne ObBox
    mov eax, black + (orange * 16)   ;tree on orange
    call SetTextColor
    mov ax, 2663h          ;club looks like a tree
    call WriteSym
    jmp ObDn
ObBox:
    mov eax, black + (orange * 16)   ;box on orange
    call SetTextColor
    mov ax, 25A1h          ;empty square crate
    call WriteSym
ObDn:
    pop eax
    ret
DrawObst ENDP

; RENDERRR GAME BOARD 

Renderrr PROC
    push eax
    push ebx
    push ecx
    push edx
    push esi
    push edi
    
    mov ebx, 0      ; current row Y
    
DrRow:
    mov dh, bl      ;row = dh
    mov dl, 0       ;start at column 0
    call Gotoxy
    
    mov ecx, 0      ; current column X
    
DrCol:
    push ecx
    push ebx
    
    ; PLAYER Taxi
    cmp ecx, taxiX
    jne NtTxi
    cmp ebx, taxiY
    jne NtTxi
    call DrawTaxi         ;arrow on a bright background
    jmp DnCel
    
NtTxi:
    ; BLINKING Destination
    cmp showDest, 0
    je NoDst
    cmp ecx, destX
    jne NoDst
    cmp ebx, destY
    jne NoDst
    mov eax, animFrame
    and eax, 4      ; PULSES EVERY 4 FRAMES
    jz DstA
    mov eax, black + (lightGreen * 16)   ; BLACK ON BRIGHT GREEN
    jmp DstDr
DstA:
    mov eax, lightGreen + (black * 16)   ; BRIGHT GREEN ON ASPHALT
DstDr:
    call SetTextColor
    mov ax, 25CFh        ;big dot = drop-off
    call WriteSym
    jmp DnCel

NoDst:
    ; Passengers
    cmp pass1Active, 0
    je NP1
    cmp ecx, pass1X
    jne NP1
    cmp ebx, pass1Y
    jne NP1
    mov eax, lightGreen + (black * 16)
    call SetTextColor
    mov ax, 263Bh        ;smiley passenger
    call WriteSym
    jmp DnCel
NP1:
    cmp pass2Active, 0
    je NP2
    cmp ecx, pass2X
    jne NP2
    cmp ebx, pass2Y
    jne NP2
    mov eax, lightGreen + (black * 16)
    call SetTextColor
    mov ax, 263Bh        ;smiley passenger
    call WriteSym
    jmp DnCel
NP2:
    cmp pass3Active, 0
    je NP3
    cmp ecx, pass3X
    jne NP3
    cmp ebx, pass3Y
    jne NP3
    mov eax, lightGreen + (black * 16)
    call SetTextColor
    mov ax, 263Bh        ;smiley passenger
    call WriteSym
    jmp DnCel
NP3:
    cmp pass4Active, 0
    je NP4
    cmp ecx, pass4X
    jne NP4
    cmp ebx, pass4Y
    jne NP4
    mov eax, lightGreen + (black * 16)
    call SetTextColor
    mov ax, 263Bh        ;smiley passenger
    call WriteSym
    jmp DnCel
NP4:
    cmp pass5Active, 0
    je NP5
    cmp ecx, pass5X
    jne NP5
    cmp ebx, pass5Y
    jne NP5
    mov eax, lightGreen + (black * 16)
    call SetTextColor
    mov ax, 263Bh        ;smiley passenger
    call WriteSym
    jmp DnCel
NP5:

    ; Bonuses
    cmp bonus1Active, 0
    je NB1
    cmp ecx, bonus1X
    jne NB1
    cmp ebx, bonus1Y
    jne NB1
    mov eax, 0
    call DrawBonus       ;points or power-up
    jmp DnCel
NB1:
    cmp bonus2Active, 0
    je NB2
    cmp ecx, bonus2X
    jne NB2
    cmp ebx, bonus2Y
    jne NB2
    mov eax, 1
    call DrawBonus       ;points or power-up
    jmp DnCel
NB2:
    cmp bonus3Active, 0
    je NB3
    cmp ecx, bonus3X
    jne NB3
    cmp ebx, bonus3Y
    jne NB3
    mov eax, 2
    call DrawBonus       ;points or power-up
    jmp DnCel
NB3:
    cmp bonus4Active, 0
    je NB4
    cmp ecx, bonus4X
    jne NB4
    cmp ebx, bonus4Y
    jne NB4
    mov eax, 3
    call DrawBonus       ;points or power-up
    jmp DnCel
NB4:
    cmp bonus5Active, 0
    je NB5
    cmp ecx, bonus5X
    jne NB5
    cmp ebx, bonus5Y
    jne NB5
    mov eax, 4
    call DrawBonus       ;points or power-up
    jmp DnCel
NB5:

    ; Obstacles
    cmp ecx, obst1X
    jne NO1
    cmp ebx, obst1Y
    jne NO1
    mov al, obst1Type
    call DrawObst
    jmp DnCel
NO1:
    cmp ecx, obst2X
    jne NO2
    cmp ebx, obst2Y
    jne NO2
    mov al, obst2Type
    call DrawObst
    jmp DnCel
NO2:
    cmp ecx, obst3X
    jne NO3
    cmp ebx, obst3Y
    jne NO3
    mov al, obst3Type
    call DrawObst
    jmp DnCel
NO3:
    cmp ecx, obst4X
    jne NO4
    cmp ebx, obst4Y
    jne NO4
    mov al, obst4Type
    call DrawObst
    jmp DnCel
NO4:

    ; NPC Cars
    cmp ecx, npcCar1X
    jne NC1
    cmp ebx, npcCar1Y
    jne NC1
    mov eax, lightCyan + (black * 16)
    call SetTextColor
    mov ax, 25ACh        ;car
    call WriteSym
    jmp DnCel
NC1:
    cmp ecx, npcCar2X
    jne NC2
    cmp ebx, npcCar2Y
    jne NC2
    mov eax, white + (black * 16)
    call SetTextColor
    mov ax, 25ACh        ;car
    call WriteSym
    jmp DnCel
NC2:
    cmp ecx, npcCar3X
    jne NC3
    cmp ebx, npcCar3Y
    jne NC3
    mov eax, lightBlue + (black * 16)
    call SetTextColor
    mov ax, 25ACh        ;car
    call WriteSym
    jmp DnCel
NC3:
    cmp ecx, npcCar4X
    jne NC4
    cmp ebx, npcCar4Y
    jne NC4
    mov eax, lightCyan + (black * 16)
    call SetTextColor
    mov ax, 25ACh        ;car
    call WriteSym
    jmp DnCel
NC4:
    cmp ecx, npcCar5X
    jne NC5
    cmp ebx, npcCar5Y
    jne NC5
    mov eax, white + (black * 16)
    call SetTextColor
    mov ax, 25ACh        ;car
    call WriteSym
    jmp DnCel
NC5:
    cmp ecx, npcCar6X
    jne NC6
    cmp ebx, npcCar6Y
    jne NC6
    mov eax, lightBlue + (black * 16)
    call SetTextColor
    mov ax, 25ACh        ;car
    call WriteSym
    jmp DnCel
NC6:
    cmp ecx, npcCar7X
    jne NC7
    cmp ebx, npcCar7Y
    jne NC7
    mov eax, lightCyan + (black * 16)
    call SetTextColor
    mov ax, 25ACh        ;car
    call WriteSym
    jmp DnCel
NC7:
    cmp ecx, npcCar8X
    jne NC8
    cmp ebx, npcCar8Y
    jne NC8
    mov eax, white + (black * 16)
    call SetTextColor
    mov ax, 25ACh        ;car
    call WriteSym
    jmp DnCel
NC8:

    ; People
    cmp ecx, npcPpl1X
    jne NPp1
    cmp ebx, npcPpl1Y
    jne NPp1
    mov eax, white + (black * 16)
    call SetTextColor
    mov ax, 2640h        ;person
    call WriteSym
    jmp DnCel
NPp1:
    cmp ecx, npcPpl2X
    jne NPp2
    cmp ebx, npcPpl2Y
    jne NPp2
    mov eax, white + (black * 16)
    call SetTextColor
    mov ax, 2642h        ;person
    call WriteSym
    jmp DnCel
NPp2:
    cmp ecx, npcPpl3X
    jne NPp3
    cmp ebx, npcPpl3Y
    jne NPp3
    mov eax, white + (black * 16)
    call SetTextColor
    mov ax, 2640h        ;person
    call WriteSym
    jmp DnCel
NPp3:
    cmp ecx, npcPpl4X
    jne NPp4
    cmp ebx, npcPpl4Y
    jne NPp4
    mov eax, white + (black * 16)
    call SetTextColor
    mov ax, 2642h        ;person
    call WriteSym
    jmp DnCel
NPp4:
    cmp ecx, npcPpl5X
    jne NPp5
    cmp ebx, npcPpl5Y
    jne NPp5
    mov eax, white + (black * 16)
    call SetTextColor
    mov ax, 2640h        ;person
    call WriteSym
    jmp DnCel
NPp5:
    cmp ecx, npcPpl6X
    jne NPp6
    cmp ebx, npcPpl6Y
    jne NPp6
    mov eax, white + (black * 16)
    call SetTextColor
    mov ax, 2642h        ;person
    call WriteSym
    jmp DnCel
NPp6:

    ; Road or building (the look comes from DecorateBoard)
    call DrawTile

DnCel:
    pop ebx
    pop ecx
    inc ecx
    cmp ecx, boardW
    jl DrCol
    
    inc ebx
    cmp ebx, boardH
    jl DrRow
    
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
Renderrr ENDP

; HANDLE PLAYER INPUT 

HandleInput PROC
    push eax
    push ebx
    push ecx
    push edx
    
    mov extraStep, 0
    cmp speedTicks, 0
    jne DoRead        ;speed boost so no skipping
    ; Red Taxi MOVES SLOWER, SKIPPING EVERY OTHER FRAME
    cmp taxiType, 0   ;YELLOW (FAST)
    je DoRead
    
    inc taxiMoveCounter
    mov eax, taxiMoveCounter
    and eax, 1
    cmp eax, 0
    jne NoInp    ; Skip this frame

DoRead:
    call ReadKey
    jz NoInp              ;NO KEY PRESSED
    
    cmp al, 1Bh           ;ESC
    je DoQuit
    cmp al, 'p'
    je DoPaus
    cmp al, 'P'
    je DoPaus
    cmp al, ' '     ; SPCE=PICKUP/DROPOFF
    je DoSpac
    
    ; Movement is now direct for both, speed controlled by frame skipping above
    cmp ah, 48h     ;UP
    je GoUp
    cmp ah, 50h     ;DOWN
    je GoDn
    cmp ah, 4Bh     ;LEFT
    je GoLf
    cmp ah, 4Dh     ;RIGHT
    je GoRt
    jmp NoInp

GoUp:
    mov taxiDir, 0
    cmp taxiY, 0
    jle NoInp
    dec taxiY
    call ChkWall
    cmp wallFlag, 1
    jne Moved
    inc taxiY      ; Revert move if blocked
    jmp NoInp

GoDn:
    mov taxiDir, 1
    mov eax, taxiY
    inc eax
    cmp eax, boardH
    jge NoInp
    inc taxiY
    call ChkWall
    cmp wallFlag, 1
    jne Moved
    dec taxiY
    jmp NoInp

GoLf:
    mov taxiDir, 2
    cmp taxiX, 0
    jle NoInp
    dec taxiX
    call ChkWall
    cmp wallFlag, 1
    jne Moved
    inc taxiX
    jmp NoInp

GoRt:
    mov taxiDir, 3
    mov eax, taxiX
    inc eax
    cmp eax, boardW
    jge NoInp
    inc taxiX
    call ChkWall
    cmp wallFlag, 1
    jne Moved
    dec taxiX
    jmp NoInp

Moved:
    cmp fuel, 0
    je MvFuel
    dec fuel             ;every move uses a bit of fuel
MvFuel:
    cmp speedTicks, 0
    je NoInp
    cmp extraStep, 1
    je NoInp
    mov extraStep, 1     ;speed boost moves one more cell
    cmp taxiDir, 0
    je GoUp
    cmp taxiDir, 1
    je GoDn
    cmp taxiDir, 2
    je GoLf
    jmp GoRt

DoSpac:
    call TryPickupDropoff
    jmp NoInp

DoPaus:
    cmp gamePaused, 0
    je SetPaus
    mov gamePaused, 0
    jmp NoInp
SetPaus:
    mov gamePaused, 1
    jmp NoInp

DoQuit:
    mov gameRunning, 0
    cmp gameMode, MODE_ENDLESS
    jne QuitSt
    mov endMsg, OFFSET msgGameOver
    call ShowGameOver    ;endless only ends when you quit so save the score here
    jmp NoInp
QuitSt:
    call UpdateStats     ;quitting still counts as a game played

NoInp:
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
HandleInput ENDP

; CHECK WALL (wall=1 if road, 0 if blocked)

ChkWall PROC
    push eax
    push edi
    
    mov eax, taxiY
    call MultBy100
    add eax, taxiX
    mov edi, OFFSET gameBoard
    add edi, eax
    cmp BYTE PTR [edi], 0     ;0=road
    jne YesWal
    mov wallFlag, 0         ;blocked
    jmp WalEn
YesWal: 
    mov wallFlag, 1        ;can move
WalEn:
    pop edi
    pop eax
    ret
ChkWall ENDP

; Check all collisions

CheckCols PROC
    push eax
    push ebx
    
    mov eax, taxiX
    mov ebx, taxiY
    
    call ChkCarCol     ;hit npc car
    call ChkPersCollision    ;hit pedestrian
    call ChkObstCol    ;hit obstacle
    call ChkBonusCol   ; collect bonus
    
    pop ebx
    pop eax
    ret
CheckCols ENDP

; CHECK CAR COLLISION
; Yellow: -2, Red: -3

ChkCarCol PROC
    push eax
    push ebx
    push edx
    
    mov eax, taxiX
    mov ebx, taxiY
    
    cmp eax, npcCar1X
    jne NCC1
    cmp ebx, npcCar1Y
    jne NCC1
    jmp HitCar
NCC1:
    cmp eax, npcCar2X
    jne NCC2
    cmp ebx, npcCar2Y
    jne NCC2
    jmp HitCar
NCC2:
    cmp eax, npcCar3X
    jne NCC3
    cmp ebx, npcCar3Y
    jne NCC3
    jmp HitCar
NCC3:
    cmp eax, npcCar4X
    jne NCC4
    cmp ebx, npcCar4Y
    jne NCC4
    jmp HitCar
NCC4:
    cmp eax, npcCar5X
    jne NCC5
    cmp ebx, npcCar5Y
    jne NCC5
    jmp HitCar
NCC5:
    cmp eax, npcCar6X
    jne NCC6
    cmp ebx, npcCar6Y
    jne NCC6
    jmp HitCar
NCC6:
    cmp eax, npcCar7X
    jne NCC7
    cmp ebx, npcCar7Y
    jne NCC7
    jmp HitCar
NCC7:
    cmp eax, npcCar8X
    jne NoCarC
    cmp ebx, npcCar8Y
    jne NoCarC
    
HitCar:
    cmp shieldOn, 1
    jne NoShC
    mov shieldOn, 0      ;shield takes the hit
    jmp CarCDn
NoShC:
    cmp taxiType, 0
    je YelHitCar
    cmp score, 3
    jl ZeroSC
    sub score, 3
    jmp CarCDn
YelHitCar:
    cmp score, 2
    jl ZeroSC
    sub score, 2
    jmp CarCDn
ZeroSC:
    mov score, 0
CarCDn:
    mov eax, 150
    call CrashFx         ;crash
    call TaxiPlacement

NoCarC:
    pop edx
    pop ebx
    pop eax
    ret
ChkCarCol ENDP


; CHECK PEdestrian COLLISION (-5 pts)

ChkPersCollision PROC
    push eax
    push ebx
    
    mov eax, taxiX
    mov ebx, taxiY
    
    cmp eax, npcPpl1X
    jne NPC1
    cmp ebx, npcPpl1Y
    jne NPC1
    jmp HitPers
NPC1:
    cmp eax, npcPpl2X
    jne NPC2
    cmp ebx, npcPpl2Y
    jne NPC2
    jmp HitPers
NPC2:
    cmp eax, npcPpl3X
    jne NPC3
    cmp ebx, npcPpl3Y
    jne NPC3
    jmp HitPers
NPC3:
    cmp eax, npcPpl4X
    jne NPC4
    cmp ebx, npcPpl4Y
    jne NPC4
    jmp HitPers
NPC4:
    cmp eax, npcPpl5X
    jne NPC5
    cmp ebx, npcPpl5Y
    jne NPC5
    jmp HitPers
NPC5:
    cmp eax, npcPpl6X
    jne NoPersC
    cmp ebx, npcPpl6Y
    jne NoPersC
    
HitPers:
    cmp shieldOn, 1
    jne NoShP
    mov shieldOn, 0
    jmp PersCDn
NoShP:
    cmp score, PTS_HIT_PERSON
    jl ZeroSP
    sub score, PTS_HIT_PERSON
    jmp PersCDn
ZeroSP:
    mov score, 0
PersCDn:
    mov eax, 300
    call CrashFx         ;ouch
    call TaxiPlacement

NoPersC:
    pop ebx
    pop eax
    ret
ChkPersCollision ENDP

; CHECK OBSTACLE COLLISION
; Yellow: -4, Red: -2

ChkObstCol PROC
    push eax
    push ebx
    
    mov eax, taxiX
    mov ebx, taxiY
    
    cmp eax, obst1X
    jne NOC1
    cmp ebx, obst1Y
    jne NOC1
    jmp HitObst
NOC1:
    cmp eax, obst2X
    jne NOC2
    cmp ebx, obst2Y
    jne NOC2
    jmp HitObst
NOC2:
    cmp eax, obst3X
    jne NOC3
    cmp ebx, obst3Y
    jne NOC3
    jmp HitObst
NOC3:
    cmp eax, obst4X
    jne NoObstC
    cmp ebx, obst4Y
    jne NoObstC
    
HitObst:
    cmp shieldOn, 1
    jne NoShO
    mov shieldOn, 0
    jmp ObstCDn
NoShO:
    cmp taxiType, 0
    je YelHitObs
    cmp score, 2
    jl ZeroSO
    sub score, 2
    jmp ObstCDn
YelHitObs:
    cmp score, 4
    jl ZeroSO
    sub score, 4
    jmp ObstCDn
ZeroSO:
    mov score, 0
ObstCDn:
    mov eax, 200
    call CrashFx         ;bonk
    call TaxiPlacement

NoObstC:
    pop ebx
    pop eax
    ret
ChkObstCol ENDP

; CHECK BONUS PICKUP (+10 pts)

ChkBonusCol PROC
    push eax
    push ebx
    push esi
    push edi
    
    mov eax, taxiX
    mov ebx, taxiY
    
    cmp bonus1Active, 0
    je NBC1
    cmp eax, bonus1X
    jne NBC1
    cmp ebx, bonus1Y
    jne NBC1
    mov esi, OFFSET bonus1X
    mov edi, 0
    call CollectBonus    ;points or power-up, then it moves
    jmp BonusDn
NBC1:
    cmp bonus2Active, 0
    je NBC2
    cmp eax, bonus2X
    jne NBC2
    cmp ebx, bonus2Y
    jne NBC2
    mov esi, OFFSET bonus2X
    mov edi, 1
    call CollectBonus    ;points or power-up, then it moves
    jmp BonusDn
NBC2:
    cmp bonus3Active, 0
    je NBC3
    cmp eax, bonus3X
    jne NBC3
    cmp ebx, bonus3Y
    jne NBC3
    mov esi, OFFSET bonus3X
    mov edi, 2
    call CollectBonus    ;points or power-up, then it moves
    jmp BonusDn
NBC3:
    cmp bonus4Active, 0
    je NBC4
    cmp eax, bonus4X
    jne NBC4
    cmp ebx, bonus4Y
    jne NBC4
    mov esi, OFFSET bonus4X
    mov edi, 3
    call CollectBonus    ;points or power-up, then it moves
    jmp BonusDn
NBC4:
    cmp bonus5Active, 0
    je BonusDn
    cmp eax, bonus5X
    jne BonusDn
    cmp ebx, bonus5Y
    jne BonusDn
    mov esi, OFFSET bonus5X
    mov edi, 4
    call CollectBonus    ;points or power-up, then it moves
    

BonusDn:
    pop edi
    pop esi
    pop ebx
    pop eax
    ret
ChkBonusCol ENDP

; TRY PICKUP OR DROP (+10 each)

TryPickupDropoff PROC
    push eax
    push ebx
    push ecx
    push edx
    
    cmp hasPassenger, 1
    je TryDrp
    
    cmp pass1Active, 0
    je CkP2
    mov eax, taxiX
    cmp eax, pass1X
    jne CkP2
    mov eax, taxiY
    cmp eax, pass1Y
    jne CkP2
    mov hasPassenger, 1
    mov pass1Active, 0
    mov eax, PTS_PICKUP
    mov edx, 1
    call GainPts
    mov eax, pass1DestX
    mov destX, eax
    mov eax, pass1DestY
    mov destY, eax
    mov showDest, 1
    mov eax, 880
    mov ebx, 60
    call PlaySfx         ;pickup ding
    jmp PickDn

CkP2:
    cmp pass2Active, 0
    je CkP3
    mov eax, taxiX
    cmp eax, pass2X
    jne CkP3
    mov eax, taxiY
    cmp eax, pass2Y
    jne CkP3
    mov hasPassenger, 1
    mov pass2Active, 0
    mov eax, PTS_PICKUP
    mov edx, 1
    call GainPts
    mov eax, pass2DestX
    mov destX, eax
    mov eax, pass2DestY
    mov destY, eax
    mov showDest, 1
    mov eax, 880
    mov ebx, 60
    call PlaySfx         ;pickup ding
    jmp PickDn

CkP3:
    cmp pass3Active, 0
    je CkP4
    mov eax, taxiX
    cmp eax, pass3X
    jne CkP4
    mov eax, taxiY
    cmp eax, pass3Y
    jne CkP4
    mov hasPassenger, 1
    mov pass3Active, 0
    mov eax, PTS_PICKUP
    mov edx, 1
    call GainPts
    mov eax, pass3DestX
    mov destX, eax
    mov eax, pass3DestY
    mov destY, eax
    mov showDest, 1
    mov eax, 880
    mov ebx, 60
    call PlaySfx         ;pickup ding
    jmp PickDn

CkP4:
    cmp pass4Active, 0
    je CkP5
    mov eax, taxiX
    cmp eax, pass4X
    jne CkP5
    mov eax, taxiY
    cmp eax, pass4Y
    jne CkP5
    mov hasPassenger, 1
    mov pass4Active, 0
    mov eax, PTS_PICKUP
    mov edx, 1
    call GainPts
    mov eax, pass4DestX
    mov destX, eax
    mov eax, pass4DestY
    mov destY, eax
    mov showDest, 1
    mov eax, 880
    mov ebx, 60
    call PlaySfx         ;pickup ding
    jmp PickDn

CkP5:
    cmp pass5Active, 0
    je PickDn
    mov eax, taxiX
    cmp eax, pass5X
    jne PickDn
    mov eax, taxiY
    cmp eax, pass5Y
    jne PickDn
    mov hasPassenger, 1
    mov pass5Active, 0
    mov eax, PTS_PICKUP
    mov edx, 1
    call GainPts
    mov eax, pass5DestX
    mov destX, eax
    mov eax, pass5DestY
    mov destY, eax
    mov showDest, 1
    mov eax, 880
    mov ebx, 60
    call PlaySfx         ;pickup ding
    jmp PickDn

TryDrp:
    mov eax, taxiX
    cmp eax, destX
    jne PickDn
    mov eax, taxiY
    cmp eax, destY
    jne PickDn
    
    mov hasPassenger, 0
    mov showDest, 0
    call ComboUp         ;quick drops multiply the points
    call GainPts
    inc totalDelivered
    inc consecutiveDrops
    mov eax, 1320
    mov ebx, 70
    call PlaySfx         ;dropoff ding
    
    ; Speed up every 2 drops
    mov eax, consecutiveDrops
    and eax, 1
    cmp eax, 0
    jne NoSpdInc
    cmp npcSpeed, 1
    jle NoSpdInc
    dec npcSpeed
NoSpdInc:
    
    cmp gameMode, MODE_CAREER
    jne EndlessC
    dec passengersLeft
    cmp passengersLeft, 0
    jne PickDn
    call ShowWin
    jmp PickDn
    
EndlessC:
    call Respawnpassengerenger

PickDn:
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
TryPickupDropoff ENDP

; RESPAWN PASSENGER

Respawnpassengerenger PROC
    push eax
    push ebx
    push ecx
    push edi
    
    mov eax, 5
    call RandRange
    
    cmp eax, 0
    je Rsp1
    cmp eax, 1
    je Rsp2
    cmp eax, 2
    je Rsp3
    cmp eax, 3
    je Rsp4
    jmp Rsp5
    
Rsp1:
    mov pass1Active, 1
RspP1:
    mov eax, boardW
    sub eax, 16
    call RandRange
    add eax, 8
    mov ebx, eax
    mov eax, boardH
    sub eax, 14
    call RandRange
    add eax, 7
    mov ecx, eax
    mov eax, ecx
    call MultBy100
    add eax, ebx
    mov edi, OFFSET gameBoard
    add edi, eax
    cmp BYTE PTR [edi], 0
    jne RspP1
    mov pass1X, ebx
    mov pass1Y, ecx
    jmp RspDn
    
Rsp2:
    mov pass2Active, 1
RspP2:
    mov eax, boardW
    sub eax, 16
    call RandRange
    add eax, 8
    mov ebx, eax
    mov eax, boardH
    sub eax, 14
    call RandRange
    add eax, 7
    mov ecx, eax
    mov eax, ecx
    call MultBy100
    add eax, ebx
    mov edi, OFFSET gameBoard
    add edi, eax
    cmp BYTE PTR [edi], 0
    jne RspP2
    mov pass2X, ebx
    mov pass2Y, ecx
    jmp RspDn
    
Rsp3:
    mov pass3Active, 1
RspP3:
    mov eax, boardW
    sub eax, 16
    call RandRange
    add eax, 8
    mov ebx, eax
    mov eax, boardH
    sub eax, 14
    call RandRange
    add eax, 7
    mov ecx, eax
    mov eax, ecx
    call MultBy100
    add eax, ebx
    mov edi, OFFSET gameBoard
    add edi, eax
    cmp BYTE PTR [edi], 0
    jne RspP3
    mov pass3X, ebx
    mov pass3Y, ecx
    jmp RspDn
    
Rsp4:
    mov pass4Active, 1
RspP4:
    mov eax, boardW
    sub eax, 16
    call RandRange
    add eax, 8
    mov ebx, eax
    mov eax, boardH
    sub eax, 14
    call RandRange
    add eax, 7
    mov ecx, eax
    mov eax, ecx
    call MultBy100
    add eax, ebx
    mov edi, OFFSET gameBoard
    add edi, eax
    cmp BYTE PTR [edi], 0
    jne RspP4
    mov pass4X, ebx
    mov pass4Y, ecx
    jmp RspDn
    
Rsp5:
    mov pass5Active, 1
RspP5:
    mov eax, boardW
    sub eax, 16
    call RandRange
    add eax, 8
    mov ebx, eax
    mov eax, boardH
    sub eax, 14
    call RandRange
    add eax, 7
    mov ecx, eax
    mov eax, ecx
    call MultBy100
    add eax, ebx
    mov edi, OFFSET gameBoard
    add edi, eax
    cmp BYTE PTR [edi], 0
    jne RspP5
    mov pass5X, ebx
    mov pass5Y, ecx
    
RspDn:
    pop edi
    pop ecx
    pop ebx
    pop eax
    ret
Respawnpassengerenger ENDP

; SHOW WIN

ShowWin PROC
    ; WIN+final score+high score 
    push eax
    push edx
    call Clrscr
    call MenuBackgrnd
    call EndFrame

    mov dh, 4
    mov dl, 48
    call GotoxyC
    mov eax, blue + (yellow * 16)
    call SetTextColor
    mov edx, OFFSET msgYouWin
    call WriteString
    
    mov edx, OFFSET winTune
    call PlayNotes
    call ShowEndStats    ;delivered, score and the high score table
    mov gameRunning, 0   
    pop edx
    pop eax
    ret
ShowWin ENDP

; endless mode only ends when you quit so this is its end screen
ShowGameOver PROC
    push eax
    push edx
    call Clrscr
    call MenuBackgrnd
    call EndFrame
    mov dh, 4
    mov dl, 50
    call GotoxyC
    mov eax, black + (orange * 16)
    call SetTextColor
    mov edx, endMsg        ;game over or out of fuel
    call WriteString
    mov edx, OFFSET loseTune
    call PlayNotes
    call ShowEndStats
    pop edx
    pop eax
    ret
ShowGameOver ENDP

; saves the score then shows delivered, final score and the table
ShowEndStats PROC
    push eax
    push edx
    call AddScore
    call UpdateStats

    mov dh, 7
    mov dl, 50
    call GotoxyC
    mov eax, yellow + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgDelivTot
    call WriteString
    mov eax, lightGreen + (blue * 16)
    call SetTextColor
    mov eax, totalDelivered
    call WriteDec
    
    mov dh, 8
    mov dl, 50
    call GotoxyC
    mov eax, yellow + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgFinal
    call WriteString
    mov eax, lightGreen + (blue * 16)
    call SetTextColor
    mov eax, score
    call WriteDec

    mov dh, 9
    mov dl, 50
    call GotoxyC
    mov eax, yellow + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgBestCombo
    call WriteString
    mov eax, orange + (blue * 16)
    call SetTextColor
    mov eax, bestCombo
    call WriteDec

    mov eax, gameMode
    mov hsMode, eax       ;table for this mode
    mov dh, 11
    call DrawScores
    
    cmp hsNewRank, -1
    je EsNoNew
    mov dh, 19
    mov dl, 53
    call GotoxyC
    mov eax, orange + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgNewHs
    call WriteString
EsNoNew:
    mov dh, 22
    mov dl, 52
    call GotoxyC
    mov eax, lightGray + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgPress
    call WriteString
    call ReadChar
    pop edx
    pop eax
    ret
ShowEndStats ENDP

; HIGH SCORES screen from the menu
ShowHighScores PROC
    push eax
    push ebx
    push edx
    mov eax, gameMode
    mov hsMode, eax       ;start on the mode you play
HsTop:
    call Clrscr
    call MenuBackgrnd
    call DrawBorder
    mov dh, 5
    mov dl, 36
    mov bh, 15
    mov bl, 48
    mov eax, yellow + (blue * 16)
    call AddOff
    call DrawBox
    call LoadScores
    mov hsNewRank, -1     ;nothing to highlight here
    mov dh, 7
    call DrawScores
    mov dh, 16
    mov dl, 39
    call GotoxyC
    mov eax, orange + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgHsKeys
    call WriteString
    mov dh, 17
    mov dl, 50
    call GotoxyC
    mov eax, lightGray + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgHsBack
    call WriteString
    call ReadChar
    movzx ebx, al
    sub ebx, '1'
    cmp ebx, 3
    ja HsBack             ;not 1-4 so leave
    mov hsMode, ebx
    jmp HsTop
HsBack:
    pop edx
    pop ebx
    pop eax
    ret
ShowHighScores ENDP

; draws the top 5 table of hsMode starting at row dh
DrawScores PROC
    pushad
    mov eax, hsMode
    imul eax, 5
    mov hsBase, eax      ;this modes 5 slots
    mov bl, dh           ;bl=current row
    mov dl, 47
    call GotoxyC
    mov eax, yellow + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgHsTitle
    call WriteString
    mov al, ' '
    call WriteChar
    mov eax, orange + (blue * 16)
    call SetTextColor
    mov eax, hsMode
    call ModeName
    call WriteString
    add bl, 2
    mov esi, 0           ;esi=rank
HsRow:
    mov dh, bl
    mov dl, 51
    call GotoxyC
    mov edi, esi
    add edi, hsBase
    shl edi, 4
    add edi, OFFSET hsNames   ;edi=this name
    ; rank
    mov eax, orange + (blue * 16)
    cmp esi, hsNewRank
    jne HsC1
    mov eax, blue + (yellow * 16)    ;players new entry is highlighted
HsC1:
    call SetTextColor
    mov eax, esi
    inc eax
    call WriteDec
    mov al, '.'
    call WriteChar
    mov al, ' '
    call WriteChar
    ; name
    mov eax, white + (blue * 16)
    cmp esi, hsNewRank
    jne HsC2
    mov eax, blue + (yellow * 16)
HsC2:
    call SetTextColor
    cmp BYTE PTR [edi], 0
    jne HsName
    mov edx, OFFSET msgHsEmpty    ;empty slot
    call WriteString
    jmp HsNext
HsName:
    mov ecx, 12            ;name column is 12 wide
HsNm:
    mov al, [edi]
    cmp al, 0
    je HsPad
    inc edi
    jmp HsPut
HsPad:
    mov al, ' '
HsPut:
    call WriteChar
    dec ecx
    jnz HsNm
    ; score
    mov eax, lightGreen + (blue * 16)
    cmp esi, hsNewRank
    jne HsC3
    mov eax, blue + (yellow * 16)
HsC3:
    call SetTextColor
    mov eax, esi
    add eax, hsBase
    mov eax, hsScores[eax*4]
    call WriteDec
HsNext:
    inc bl
    inc esi
    cmp esi, 5
    jl HsRow
    popad
    ret
DrawScores ENDP

; empties all 4 tables
ClearScores PROC
    pushad
    mov edi, OFFSET hsNames
    mov ecx, 4 * 5 * 16
CsNm:
    mov BYTE PTR [edi], 0
    inc edi
    dec ecx
    jnz CsNm
    mov ecx, 0
CsSc:
    mov hsScores[ecx*4], 0
    inc ecx
    cmp ecx, 20
    jl CsSc
    mov ecx, 0
CsFl:
    mov hsFill[ecx*4], 0
    inc ecx
    cmp ecx, 4
    jl CsFl
    popad
    ret
ClearScores ENDP

; reads highscores.txt (lines like name,score,mode) into the tables
; old lines without a mode go to career
LoadScores PROC
    pushad
    call ClearScores       ;no file = empty tables
    mov edx, OFFSET hsFile
    call OpenInputFile
    cmp eax, INVALID_HANDLE_VALUE
    je LsDn                ;no file yet
    mov ebx, eax           ;ebx=handle
    mov edx, OFFSET hsBuf
    mov ecx, HS_BUF_SIZE
    call ReadFromFile
    jnc LsRdOk
    mov eax, 0             ;read failed so treat it as empty
LsRdOk:
    mov hsBuf[eax], 0      ;end of text
    mov eax, ebx
    call CloseFile

    mov esi, OFFSET hsBuf
    mov ebx, 0             ;ebx=lines read
LsLine:
    cmp ebx, 20
    jge LsDn
LsSkip:                    ;skip blank lines
    mov al, [esi]
    cmp al, 0
    je LsDn
    cmp al, 13
    je LsSkipC
    cmp al, 10
    jne LsName
LsSkipC:
    inc esi
    jmp LsSkip
LsName:
    mov edi, OFFSET hsTmpName
    mov ecx, 0             ;name length
LsNm:
    mov al, [esi]
    cmp al, ','
    je LsNmDn
    cmp al, 0
    je LsDn
    cmp al, 13
    je LsDn
    cmp al, 10
    je LsDn                ;broken line so stop here
    cmp ecx, 10
    jge LsNmSk             ;name too long, drop the rest
    mov [edi], al
    inc edi
    inc ecx
LsNmSk:
    inc esi
    jmp LsNm
LsNmDn:
    mov BYTE PTR [edi], 0
    cmp ecx, 0
    je LsDn                ;no name
    inc esi                ;skip the comma
    call GetNum
    cmp ecx, 0
    je LsDn                ;no score
    mov hsTmpScore, eax
    mov eax, MODE_CAREER   ;no mode on the line = career (old files)
    cmp BYTE PTR [esi], ','
    jne LsMode
    inc esi
    movzx eax, BYTE PTR [esi]
    sub eax, '0'
    cmp eax, 3
    jbe LsMode
    mov eax, MODE_CAREER
LsMode:
    mov edx, hsFill[eax*4]
    cmp edx, 5
    jge LsFull             ;that table is full already
    inc hsFill[eax*4]
    imul eax, 5
    add eax, edx           ;eax=slot
    mov edx, hsTmpScore
    mov hsScores[eax*4], edx
    shl eax, 4
    push esi
    lea edi, hsNames[eax]
    mov esi, OFFSET hsTmpName
    mov ecx, 16
    call CopyStr
    pop esi
LsFull:
    inc ebx
LsEol:                     ;skip the rest of the line
    mov al, [esi]
    cmp al, 0
    je LsLine
    cmp al, 13
    je LsLine
    cmp al, 10
    je LsLine
    inc esi
    jmp LsEol
LsDn:
    popad
    ret
LoadScores ENDP

; writes all the tables back to highscores.txt
SaveScores PROC
    pushad
    mov edi, OFFSET hsBuf
    mov ebx, 0             ;slot 0-19
SsLine:
    mov esi, ebx
    shl esi, 4
    add esi, OFFSET hsNames
    cmp BYTE PTR [esi], 0
    je SsNext              ;empty slot
SsNm:
    mov al, [esi]
    cmp al, 0
    je SsNmDn
    mov [edi], al
    inc esi
    inc edi
    jmp SsNm
SsNmDn:
    mov BYTE PTR [edi], ','
    inc edi
    mov eax, hsScores[ebx*4]
    call PutNum
    mov BYTE PTR [edi], ','
    inc edi
    mov eax, ebx
    mov edx, 0
    mov ecx, 5
    div ecx                ;eax=mode
    add al, '0'
    mov [edi], al
    inc edi
    mov BYTE PTR [edi], 13
    mov BYTE PTR [edi+1], 10
    add edi, 2
SsNext:
    inc ebx
    cmp ebx, 20
    jl SsLine
    sub edi, OFFSET hsBuf  ;edi=bytes to write
    mov edx, OFFSET hsFile
    call CreateOutputFile
    cmp eax, INVALID_HANDLE_VALUE
    je SsDn
    mov ebx, eax
    mov edx, OFFSET hsBuf
    mov ecx, edi
    call WriteToFile
    mov eax, ebx
    call CloseFile
SsDn:
    popad
    ret
SaveScores ENDP

; puts the score in the top 5 of this mode if its good enough and saves the file
AddScore PROC
    pushad
    mov hsNewRank, -1
    call LoadScores        ;so the end screen table is right even with 0 points
    cmp score, 0
    je AsDn                ;no points, nothing to save
    mov eax, gameMode
    imul eax, 5
    mov hsBase, eax        ;this modes table
    mov esi, 0
AsFind:
    mov edi, esi
    add edi, hsBase
    shl edi, 4
    cmp hsNames[edi], 0
    je AsFound             ;empty slot so take it
    mov eax, score
    mov edx, esi
    add edx, hsBase
    cmp eax, hsScores[edx*4]
    ja AsFound             ;beat this one
    inc esi
    cmp esi, 5
    jl AsFind
    jmp AsDn               ;didnt make the list
AsFound:
    mov hsNewRank, esi
    mov ecx, 3             ;move everyone below down one
AsShift:
    cmp ecx, esi
    jl AsPut
    mov edx, ecx
    add edx, hsBase
    mov eax, hsScores[edx*4]
    mov hsScores[edx*4 + 4], eax
    push ecx
    push esi
    mov esi, edx
    shl esi, 4
    add esi, OFFSET hsNames
    mov edi, esi
    add edi, 16
    mov ecx, 16
    call CopyStr
    pop esi
    pop ecx
    dec ecx
    jmp AsShift
AsPut:
    mov edx, esi
    add edx, hsBase
    mov eax, score
    mov hsScores[edx*4], eax
    mov edi, edx
    shl edi, 4
    add edi, OFFSET hsNames
    mov esi, OFFSET playerName
    mov ecx, 10            ;max 10 chars
AsNm:
    mov al, [esi]
    cmp al, ','
    jne AsNmOk
    mov al, ' '            ;comma would break the file
AsNmOk:
    mov [edi], al
    cmp al, 0
    je AsSave
    inc esi
    inc edi
    dec ecx
    jnz AsNm
    mov BYTE PTR [edi], 0
AsSave:
    call SaveScores
AsDn:
    popad
    ret
AddScore ENDP

; double line box, dh=top row dl=left col bh=rows bl=cols eax=color (inside gets filled)
DrawBox PROC
    pushad
    call SetTextColor
    mov bxTop, dh
    mov bxLeft, dl
    movzx eax, bh
    mov bxRows, eax
    movzx eax, bl
    sub eax, 2
    mov bxIn, eax           ;cells between the two edges
    mov esi, 0              ;row in the box
BxRow:
    mov eax, esi
    mov dh, bxTop
    add dh, al
    mov dl, bxLeft
    call Gotoxy
    mov bxL, 2554h          ;top corners
    mov bxR, 2557h
    cmp esi, 0
    je BxLine
    mov eax, bxRows
    dec eax
    cmp esi, eax
    jne BxMid
    mov bxL, 255Ah          ;bottom corners
    mov bxR, 255Dh
BxLine:
    mov ax, bxL
    call WriteSym
    mov ecx, bxIn
BxLn:
    cmp ecx, 0
    jle BxEnd
    mov ax, 2550h
    call WriteSym
    dec ecx
    jmp BxLn
BxMid:
    mov ax, 2551h
    call WriteSym
    mov bxR, 2551h
    mov ecx, bxIn
    mov spaceBuf[ecx], 0    ;just enough spaces
    mov edx, OFFSET spaceBuf
    call WriteString
    mov spaceBuf[ecx], ' '
BxEnd:
    mov ax, bxR
    call WriteSym
    inc esi
    cmp esi, bxRows
    jl BxRow
    popad
    ret
DrawBox ENDP

; frame for the end screens
EndFrame PROC
    pushad
    mov dh, 2
    mov dl, 36
    mov bh, 22
    mov bl, 48
    mov eax, yellow + (blue * 16)
    call AddOff
    call DrawBox
    popad
    ret
EndFrame ENDP

; icon key at dh,dl in 2 columns, ecx=0 short names (panel) ecx=1 long names (help)
DrawKey PROC
    pushad
    mov kRow, dh
    mov kCol, dl
    mov esi, OFFSET keyTbl
    mov ebx, 0              ;item
KyLp:
    mov dh, kRow
    mov dl, kCol
    mov eax, ebx
    cmp eax, 6
    jl KyCol
    sub eax, 6              ;second column
    add dl, 9
    cmp ecx, 0
    je KyCol
    add dl, 31              ;long names need more room
KyCol:
    add dh, al
    call Gotoxy
    mov eax, [esi]
    call SetTextColor
    mov eax, [esi+4]
    call WriteSym
    mov eax, white + (blue * 16)
    call SetTextColor
    mov al, ' '
    call WriteChar
    mov edx, [esi+8]
    cmp ecx, 0
    je KyName
    mov edx, [esi+12]
KyName:
    call WriteString
    add esi, 16
    inc ebx
    cmp ebx, KEY_COUNT
    jl KyLp
    popad
    ret
DrawKey ENDP

; player taxi: arrow on its own bright color, flashes red/orange after a crash
DrawTaxi PROC
    push eax
    push ebx
    mov eax, taxiColor
    shl eax, 4             ;taxi color is the background, black arrow
    cmp crashTicks, 0
    je TxCol
    mov eax, white + (red * 16)
    test animFrame, 2
    jz TxCol
    mov eax, black + (orange * 16)
TxCol:
    call SetTextColor
    mov ebx, taxiDir
    mov ax, taxiSyms[ebx*2]
    call WriteSym
    pop ebx
    pop eax
    ret
DrawTaxi ENDP

; draws the taxi (eax=1) or the road under it (eax=0) and a YOU label next to it
ShowYou PROC
    pushad
    mov esi, eax
    mov dh, BYTE PTR taxiY
    mov dl, BYTE PTR taxiX
    call Gotoxy
    cmp esi, 0
    je YouOff
    call DrawTaxi
    jmp YouLbl
YouOff:
    mov ecx, taxiX
    mov ebx, taxiY
    call DrawTile
YouLbl:
    mov eax, black + (yellow * 16)
    call SetTextColor
    mov eax, boardW
    sub eax, 6
    cmp taxiX, eax
    mov eax, taxiX
    jge YouLeft
    mov dh, BYTE PTR taxiY
    mov dl, al
    inc dl
    call Gotoxy
    mov ax, 25C4h
    call WriteSym
    mov edx, OFFSET msgYou
    call WriteString
    jmp YouDn
YouLeft:
    mov dh, BYTE PTR taxiY
    mov dl, al
    sub dl, 5              ;too close to the right edge so label goes left
    call Gotoxy
    mov edx, OFFSET msgYouL
    call WriteString
    mov ax, 25BAh
    call WriteSym
YouDn:
    popad
    ret
ShowYou ENDP

; one board cell from tileAttr/tileChar, ecx=x ebx=y, at the cursor
DrawTile PROC
    push eax
    push esi
    mov eax, ebx
    call MultBy100
    add eax, ecx
    mov esi, eax
    movzx eax, tileAttr[esi]
    call SetTextColor
    movzx esi, tileChar[esi]
    mov ax, tileSym[esi*2]
    call WriteSym
    pop esi
    pop eax
    ret
DrawTile ENDP

; eax=x edx=y, gives eax=1 if that cell is road (outside the board = not road)
RoadAt PROC
    cmp eax, 0
    jl RaNo
    cmp eax, boardW
    jge RaNo
    cmp edx, 0
    jl RaNo
    cmp edx, boardH
    jge RaNo
    push edx
    push eax
    mov eax, edx
    call MultBy100
    pop edx
    add eax, edx
    movzx eax, gameBoard[eax]
    pop edx
    cmp eax, 0
    jne RaNo
    mov eax, 1
    ret
RaNo:
    mov eax, 0
    ret
RoadAt ENDP

; works out how every cell looks: asphalt, lane lines, zebras, sidewalks, buildings, parks
; only for drawing, gameBoard is still what movement and collision use
DecorateBoard PROC
    pushad
    mov ebx, 0              ;y
DcRow:
    mov ecx, 0              ;x
DcCol:
    ; which cells around this one are road
    mov nbMask, 0
    mov esi, 0              ;neighbour 0-11
DcNb:
    mov eax, ecx
    add eax, nbOffs[esi*8]
    mov edx, ebx
    add edx, nbOffs[esi*8 + 4]
    call RoadAt
    cmp eax, 0
    je DcNbN
    push ecx
    mov ecx, esi
    mov eax, 1
    shl eax, cl
    or nbMask, eax
    pop ecx
DcNbN:
    inc esi
    cmp esi, 12
    jl DcNb

    mov eax, ebx
    call MultBy100
    add eax, ecx
    mov edi, eax            ;edi=cell
    mov edx, nbMask
    cmp gameBoard[edi], 0
    jne DcOff

    ; road is dark asphalt
    mov tileAttr[edi], lightGray + (black * 16)
    mov tileChar[edi], T_SPACE
    ; zebra just above a crossing (rows 6, 18, 30...)
    mov eax, edx
    and eax, NB_U + NB_D + NB_DL + NB_DR
    cmp eax, NB_U + NB_D + NB_DL + NB_DR
    jne DcZb2
    mov eax, edx
    and eax, NB_L + NB_R
    cmp eax, NB_L + NB_R
    je DcZb2
    mov eax, ebx
    mov esi, 12
    call ModBy
    cmp eax, 6
    je DcZebV
DcZb2:
    ; zebra just below (rows 9, 21, 33...)
    mov eax, edx
    and eax, NB_U + NB_D + NB_UL + NB_UR
    cmp eax, NB_U + NB_D + NB_UL + NB_UR
    jne DcZb3
    mov eax, edx
    and eax, NB_L + NB_R
    cmp eax, NB_L + NB_R
    je DcZb3
    mov eax, ebx
    mov esi, 12
    call ModBy
    cmp eax, 9
    je DcZebV
DcZb3:
    ; zebra left of a crossing (columns 41, 85, 129...)
    mov eax, edx
    and eax, NB_L + NB_R + NB_UR + NB_DR
    cmp eax, NB_L + NB_R + NB_UR + NB_DR
    jne DcZb4
    mov eax, edx
    and eax, NB_U + NB_D
    cmp eax, NB_U + NB_D
    je DcZb4
    mov eax, ecx
    mov esi, 44
    call ModBy
    cmp eax, 41
    je DcZebH
DcZb4:
    ; zebra right of a crossing (columns 44, 88, 132...)
    mov eax, edx
    and eax, NB_L + NB_R + NB_UL + NB_DL
    cmp eax, NB_L + NB_R + NB_UL + NB_DL
    jne DcLane
    mov eax, edx
    and eax, NB_U + NB_D
    cmp eax, NB_U + NB_D
    je DcLane
    mov eax, ecx
    mov esi, 44
    call ModBy
    cmp eax, 0
    je DcZebH
DcLane:
    ; dashed yellow line between the 2 lanes of a straight road
    mov eax, edx
    and eax, NB_U + NB_D + NB_D2 + NB_L + NB_R
    cmp eax, NB_D + NB_L + NB_R
    jne DcLaneV
    test ecx, 2
    jnz DcNext
    mov tileAttr[edi], yellow + (black * 16)
    mov tileChar[edi], T_DASHH
    jmp DcNext
DcLaneV:
    mov eax, edx
    and eax, NB_L + NB_R + NB_R2 + NB_U + NB_D
    cmp eax, NB_R + NB_U + NB_D
    jne DcNext
    test ebx, 1
    jnz DcNext
    mov tileAttr[edi], yellow + (black * 16)
    mov tileChar[edi], T_DASHV
    jmp DcNext
DcZebV:
    mov tileAttr[edi], white + (black * 16)
    mov tileChar[edi], T_ZEBV
    jmp DcNext
DcZebH:
    mov tileAttr[edi], white + (black * 16)
    mov tileChar[edi], T_ZEBH
    jmp DcNext

DcOff:
    ; sidewalk next to a road, unless its a thin wall between 2 roads
    test edx, NB_L + NB_R + NB_U + NB_D + NB_UL + NB_UR + NB_DL + NB_DR
    jz DcBld
    mov eax, edx
    and eax, NB_L + NB_R
    cmp eax, NB_L + NB_R
    je DcBld
    mov eax, edx
    and eax, NB_U + NB_D
    cmp eax, NB_U + NB_D
    je DcBld
    mov tileAttr[edi], lightGray + (gray * 16)
    mov tileChar[edi], T_SPACE
    jmp DcNext
DcBld:
    ; city block decides park or which building
    push edx
    mov eax, ecx
    add eax, 2
    mov edx, 0
    mov esi, 22
    div esi
    mov blkX, eax
    mov eax, ebx
    add eax, 3
    mov edx, 0
    mov esi, 6
    div esi
    add eax, blkX
    and eax, 3
    pop edx
    mov esi, eax            ;style 0 park, 1-3 buildings
    cmp esi, 0
    jne DcHouse
    ; park: grass with some trees
    mov tileAttr[edi], lightGreen + (green * 16)
    mov tileChar[edi], T_SPACE
    mov eax, ebx
    imul eax, 3
    add eax, ecx
    and eax, 7
    cmp eax, 0
    jne DcPk2
    mov tileChar[edi], T_TREE
    jmp DcNext
DcPk2:
    cmp eax, 4
    jne DcNext
    mov tileChar[edi], T_TREE2
    jmp DcNext
DcHouse:
    movzx eax, bldBg[esi]
    shl eax, 4              ;building color is the background
    ; top row is a darker roof
    test edx, NB_U + NB_U2 + NB_UL + NB_UR
    jz DcWin
    shr eax, 4              ;building color on black looks darker
    mov tileAttr[edi], al
    mov tileChar[edi], T_ROOF
    jmp DcNext
DcWin:
    mov tileChar[edi], T_SPACE
    test ecx, 1
    jnz DcWnC
    mov tileChar[edi], T_WIN
    ; some windows are lit
    push eax
    push ebx
    push ecx
    mov eax, ecx
    imul eax, 5
    imul ebx, 3
    add eax, ebx
    mov edx, 0
    mov ecx, 3
    div ecx
    pop ecx
    pop ebx
    pop eax
    cmp edx, 0
    je DcWnC                ;dark window
    add al, yellow
    cmp esi, 3
    jne DcWnC
    sub al, yellow
    add al, lightCyan       ;this kind has blue lights
DcWnC:
    mov tileAttr[edi], al
DcNext:
    inc ecx
    cmp ecx, boardW
    jl DcCol
    inc ebx
    cmp ebx, boardH
    jl DcRow
    popad
    ret
DecorateBoard ENDP

; one bonus slot (eax=0-4) in the color and symbol of its kind
DrawBonus PROC
    push eax
    push ebx
    movzx ebx, bonusType[eax]
    mov eax, bonusAttr[ebx*4]
    call SetTextColor
    mov ax, bonusSym[ebx*2]
    call WriteSym
    pop ebx
    pop eax
    ret
DrawBonus ENDP

; random road cell, ebx=x ecx=y
PlaceOnRoad PROC
    push eax
PrTry:
    mov eax, boardW
    sub eax, 16
    call RandRange
    add eax, 8
    mov ebx, eax
    mov eax, boardH
    sub eax, 14
    call RandRange
    add eax, 7
    mov ecx, eax
    call MultBy100
    add eax, ebx
    cmp gameBoard[eax], 0
    jne PrTry               ;not road so retry
    pop eax
    ret
PlaceOnRoad ENDP

; taxi got bonus slot edi (esi=its x, y is right after), then it moves somewhere else
CollectBonus PROC
    pushad
    movzx eax, bonusType[edi]
    cmp eax, BT_POINTS
    jne CbFuel
    mov eax, PTS_BONUS
    mov edx, 1
    call GainPts
    jmp CbSnd
CbFuel:
    cmp eax, BT_FUEL
    jne CbShld
    mov fuel, FUEL_MAX      ;full tank
    jmp CbSnd
CbShld:
    cmp eax, BT_SHIELD
    jne CbSpd
    mov shieldOn, 1
    jmp CbSnd
CbSpd:
    cmp eax, BT_SPEED
    jne CbFrz
    mov speedTicks, SPEED_TICKS
    jmp CbSnd
CbFrz:
    mov freezeTicks, FREEZE_TICKS
CbSnd:
    mov eax, 1760
    mov ebx, 40
    call PlaySfx            ;bonus blip
    ; comes back as a random kind
    mov eax, LENGTHOF bonusMix
    call RandRange
    mov al, bonusMix[eax]
    mov bonusType[edi], al
CbPlace:
    call PlaceOnRoad
    cmp ebx, taxiX
    jne CbOk
    cmp ecx, taxiY
    je CbPlace              ;not right under the taxi
CbOk:
    mov [esi], ebx
    mov [esi+4], ecx
    popad
    ret
CollectBonus ENDP

; adds eax points (edx=combo) and shows them floating next to the taxi
GainPts PROC
    pushad
    add score, eax
    mov floatPts, eax
    mov floatMult, edx
    mov floatTicks, 12
    mov eax, taxiX
    inc eax
    mov edx, boardW
    sub edx, 7
    cmp eax, edx
    jle GpX
    mov eax, edx            ;stay on the board
GpX:
    mov floatX, eax
    mov eax, taxiY
    dec eax
    cmp eax, 0
    jge GpY
    mov eax, 1
GpY:
    mov floatY, eax
    popad
    ret
GainPts ENDP

; floating +points, Renderrr wipes it next frame once it runs out
DrawFloat PROC
    pushad
    cmp floatTicks, 0
    je DfDn
    mov dh, BYTE PTR floatY
    mov dl, BYTE PTR floatX
    call Gotoxy
    mov eax, yellow + (black * 16)
    cmp floatMult, 1
    jle DfCol
    mov eax, black + (orange * 16)   ;combo points stand out
DfCol:
    call SetTextColor
    mov al, '+'
    call WriteChar
    mov eax, floatPts
    call WriteDec
    cmp floatMult, 1
    jle DfDn
    mov al, ' '
    call WriteChar
    mov al, 'x'
    call WriteChar
    mov eax, floatMult
    call WriteDec
DfDn:
    popad
    ret
DrawFloat ENDP

; drop-off combo, gives eax=points edx=multiplier
ComboUp PROC
    cmp comboTimer, 0
    je CuOne
    cmp comboMult, 4
    jge CuSet
    inc comboMult           ;fast enough so the combo grows (max x4)
    jmp CuSet
CuOne:
    mov comboMult, 1
CuSet:
    mov eax, comboWindow
    mov comboTimer, eax
    mov eax, comboMult
    cmp eax, bestCombo
    jle CuPts
    mov bestCombo, eax
CuPts:
    mov edx, eax
    imul eax, PTS_DROPOFF
    ret
ComboUp ENDP

; counts down power-ups, combo and flashes once per frame
TickTimers PROC
    cmp speedTicks, 0
    je TtFrz
    dec speedTicks
TtFrz:
    cmp freezeTicks, 0
    je TtCr
    dec freezeTicks
TtCr:
    cmp crashTicks, 0
    je TtFl
    dec crashTicks
TtFl:
    cmp floatTicks, 0
    je TtCb
    dec floatTicks
TtCb:
    cmp comboTimer, 0
    je TtDn
    dec comboTimer
    jnz TtDn
    mov comboMult, 1        ;too slow, combo is over
TtDn:
    ret
TickTimers ENDP

; crash sound (eax=freq), red flash and the combo is gone
CrashFx PROC
    push ebx
    mov ebx, 80
    call PlaySfx
    mov crashTicks, 15      ;about a second
    mov comboMult, 1
    mov comboTimer, 0
    pop ebx
    ret
CrashFx ENDP

; frames to seconds (about 15 frames a second), eax in and out
TicksToSec PROC
    push ecx
    push edx
    add eax, 14
    mov edx, 0
    mov ecx, 15
    div ecx
    pop edx
    pop ecx
    ret
TicksToSec ENDP

; where the panel arrow points: drop-off if someone is aboard, else nearest passenger
; eax=0 if theres nothing to point at
FindTarget PROC
    push ebx
    push ecx
    push edx
    push esi
    cmp hasPassenger, 1
    jne FtPass
    mov eax, destX
    mov tgtX, eax
    mov eax, destY
    mov tgtY, eax
    mov eax, 1
    jmp FtDn
FtPass:
    mov tgtBest, 7FFFFFFFh
    mov esi, OFFSET pass1X  ;each passenger is 17 bytes: x, y, destx, desty, active
    mov ecx, 5
    mov edx, 0              ;found one?
FtLp:
    cmp BYTE PTR [esi+16], 0
    je FtNext
    mov eax, [esi]
    sub eax, taxiX
    jns FtAx
    neg eax
FtAx:
    mov ebx, [esi+4]
    sub ebx, taxiY
    jns FtAy
    neg ebx
FtAy:
    add eax, ebx
    cmp eax, tgtBest
    jge FtNext
    mov tgtBest, eax
    mov eax, [esi]
    mov tgtX, eax
    mov eax, [esi+4]
    mov tgtY, eax
    mov edx, 1
FtNext:
    add esi, 17
    dec ecx
    jnz FtLp
    mov eax, edx
FtDn:
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
FindTarget ENDP

; eax=mode, gives edx=its name
ModeName PROC
    mov edx, OFFSET msgModeCareer
    cmp eax, MODE_TIME
    jne MnEnd
    mov edx, OFFSET msgModeTime
MnEnd:
    cmp eax, MODE_ENDLESS
    jne MnDly
    mov edx, OFFSET msgModeEndless
MnDly:
    cmp eax, MODE_DAILY
    jne MnDn
    mov edx, OFFSET msgModeDaily
MnDn:
    ret
ModeName ENDP

; our own random 0 to eax-1 (seeded so the daily city is always the same)
RandRange PROC
    push ebx
    push edx
    mov ebx, eax
    mov eax, rngSeed
    imul eax, 214013
    add eax, 2531011
    mov rngSeed, eax
    shr eax, 8
    cmp ebx, 0
    je RrZero
    mov edx, 0
    div ebx
    mov eax, edx
    jmp RrDn
RrZero:
    mov eax, 0
RrDn:
    pop edx
    pop ebx
    ret
RandRange ENDP

; seed from todays date like 20261214
DateSeed PROC
    pushad
    INVOKE GetLocalTime, ADDR today
    movzx eax, today.wYear
    imul eax, 10000
    movzx ebx, today.wMonth
    imul ebx, 100
    add eax, ebx
    movzx ebx, today.wDay
    add eax, ebx
    mov rngSeed, eax
    popad
    ret
DateSeed ENDP

; writes todays date as yyyy-mm-dd
WriteDate PROC
    pushad
    INVOKE GetLocalTime, ADDR today
    movzx eax, today.wYear
    call WriteDec
    mov al, '-'
    call WriteChar
    movzx eax, today.wMonth
    call Write2
    mov al, '-'
    call WriteChar
    movzx eax, today.wDay
    call Write2
    popad
    ret
WriteDate ENDP

; eax as 2 digits
Write2 PROC
    push eax
    cmp eax, 10
    jge W2Num
    mov al, '0'
    call WriteChar
W2Num:
    pop eax
    call WriteDec
    ret
Write2 ENDP

; reads a number at esi, gives eax=value ecx=digits, esi moves past it
GetNum PROC
    push edx
    mov eax, 0
    mov ecx, 0
GnLp:
    movzx edx, BYTE PTR [esi]
    sub edx, '0'
    cmp edx, 9
    ja GnDn                 ;not a digit
    imul eax, 10
    add eax, edx
    inc esi
    inc ecx
    jmp GnLp
GnDn:
    pop edx
    ret
GetNum ENDP

; writes eax as digits at edi, edi moves past them
PutNum PROC
    push eax
    push ecx
    push edx
    push esi
    mov ecx, 0
    mov esi, 10
PuDig:                      ;digits come out backwards so push them
    mov edx, 0
    div esi
    push edx
    inc ecx
    cmp eax, 0
    jne PuDig
PuPop:
    pop edx
    add dl, '0'
    mov [edi], dl
    inc edi
    dec ecx
    jnz PuPop
    pop esi
    pop edx
    pop ecx
    pop eax
    ret
PutNum ENDP

; stats.txt is one line: games,delivered,bestcombo,highscore
LoadStats PROC
    pushad
    mov statGames, 0
    mov statDeliv, 0
    mov statCombo, 0
    mov statBest, 0
    mov edx, OFFSET statsFile
    call OpenInputFile
    cmp eax, INVALID_HANDLE_VALUE
    je LtDn                 ;no file yet
    mov ebx, eax
    mov edx, OFFSET hsBuf
    mov ecx, HS_BUF_SIZE
    call ReadFromFile
    jnc LtRd
    mov eax, 0
LtRd:
    mov hsBuf[eax], 0
    mov eax, ebx
    call CloseFile
    mov esi, OFFSET hsBuf
    mov edi, OFFSET statGames
    mov ebx, 4
LtLp:
    call GetNum
    mov [edi], eax
    add edi, 4
    cmp BYTE PTR [esi], ','
    jne LtDn
    inc esi
    dec ebx
    jnz LtLp
LtDn:
    popad
    ret
LoadStats ENDP

SaveStats PROC
    pushad
    mov edi, OFFSET hsBuf
    mov esi, OFFSET statGames
    mov ebx, 4
StLp:
    mov eax, [esi]
    call PutNum
    mov BYTE PTR [edi], ','
    inc edi
    add esi, 4
    dec ebx
    jnz StLp
    dec edi                 ;no comma after the last one
    mov BYTE PTR [edi], 13
    mov BYTE PTR [edi+1], 10
    add edi, 2
    sub edi, OFFSET hsBuf
    mov edx, OFFSET statsFile
    call CreateOutputFile
    cmp eax, INVALID_HANDLE_VALUE
    je StDn
    mov ebx, eax
    mov edx, OFFSET hsBuf
    mov ecx, edi
    call WriteToFile
    mov eax, ebx
    call CloseFile
StDn:
    popad
    ret
SaveStats ENDP

; adds this game to stats.txt
UpdateStats PROC
    pushad
    call LoadStats
    inc statGames
    mov eax, totalDelivered
    add statDeliv, eax
    mov eax, bestCombo
    cmp eax, statCombo
    jbe UsSc
    mov statCombo, eax
UsSc:
    mov eax, score
    cmp eax, statBest
    jbe UsSv
    mov statBest, eax
UsSv:
    call SaveStats
    popad
    ret
UpdateStats ENDP

; STATISTICS screen from the menu
ShowStats PROC
    pushad
    call Clrscr
    call MenuBackgrnd
    call DrawBorder
    call LoadStats
    mov dh, 8
    mov dl, 40
    mov bh, 12
    mov bl, 40
    mov eax, yellow + (blue * 16)
    call AddOff
    call DrawBox
    mov dh, 10
    mov dl, 51
    call GotoxyC
    mov edx, OFFSET msgStTitle
    call WriteString

    mov dh, 12
    mov dl, 46
    call GotoxyC
    mov edx, OFFSET msgStGames
    call WriteString
    mov eax, lightGreen + (blue * 16)
    call SetTextColor
    mov eax, statGames
    call WriteDec

    mov dh, 13
    mov dl, 46
    call GotoxyC
    mov eax, yellow + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgStDeliv
    call WriteString
    mov eax, lightGreen + (blue * 16)
    call SetTextColor
    mov eax, statDeliv
    call WriteDec

    mov dh, 14
    mov dl, 46
    call GotoxyC
    mov eax, yellow + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgStCombo
    call WriteString
    mov eax, orange + (blue * 16)
    call SetTextColor
    mov eax, statCombo
    call WriteDec

    mov dh, 15
    mov dl, 46
    call GotoxyC
    mov eax, yellow + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgStBest
    call WriteString
    mov eax, lightGreen + (blue * 16)
    call SetTextColor
    mov eax, statBest
    call WriteDec

    mov dh, 17
    mov dl, 52
    call GotoxyC
    mov eax, lightGray + (blue * 16)
    call SetTextColor
    mov edx, OFFSET msgPress
    call WriteString
    call ReadChar
    popad
    ret
ShowStats ENDP

; moves the menu taxi one step over the pattern, starts over at the left at the end of the window
MoveMenuCar PROC
    pushad
    ; middle of the space between the settings line and the bottom border
    mov eax, offY
    add eax, conH
    add eax, 23            ;(offY+26) + (conH-2) - 1
    shr eax, 1
    mov ebx, eax           ;top row of the car
    mov eax, conW
    sub eax, 13
    cmp menuCarX, eax
    jl McStep
    mov ecx, menuCarX      ;end of the road so put the pattern back
    mov edx, 12
McWipe:
    call McPat
    inc ecx
    dec edx
    jnz McWipe
    mov menuCarX, 0
    jmp McDraw
McStep:
    mov ecx, menuCarX
    call McPat             ;pattern back where the back of the car was
    inc menuCarX
McDraw:
    mov ecx, menuCarX
    mov esi, OFFSET carTop
    call DrawCarRow
    inc ebx
    mov esi, OFFSET carBot
    call DrawCarRow
    popad
    ret
MoveMenuCar ENDP

; pattern back at column ecx on the 2 car rows (ebx and ebx+1)
McPat PROC
    pushad
    mov dh, bl
    mov dl, cl
    call Gotoxy
    call PatCell
    inc ebx
    mov dh, bl
    mov dl, cl
    call Gotoxy
    call PatCell
    popad
    ret
McPat ENDP

; one row of the menu taxi (esi) at row ebx col ecx, spaces show the pattern
DrawCarRow PROC
    pushad
CrLp:
    mov al, [esi]
    cmp al, 0
    je CrDn
    mov dh, bl
    mov dl, cl
    call Gotoxy
    cmp al, ' '
    jne CrChr
    call PatCell
    jmp CrNx
CrChr:
    push eax
    mov eax, yellow + (blue * 16)
    call SetTextColor
    pop eax
    call WriteChar
CrNx:
    inc esi
    inc ecx
    jmp CrLp
CrDn:
    popad
    ret
DrawCarRow ENDP

; one cell of the blue menu pattern at the cursor, ebx=row ecx=col
PatCell PROC
    pushad
    mov eax, ebx
    add eax, ecx    ;eax=row+col (for pattern)
    and eax, 3      ;mod 4 for pattern
    cmp eax, 0
    je Pat0
    cmp eax, 1
    je Pat1
    cmp eax, 2
    je Pat2
    jmp Pat3        ;default to pattern 3
Pat0:
    mov eax, blue + (blue * 16)
    jmp DrawBg
Pat1:
    mov eax, lightBlue + (blue * 16)
    jmp DrawBg
Pat2:
    mov eax, cyan + (blue * 16)
    jmp DrawBg
Pat3:
    mov eax, lightBlue + (blue * 16)
DrawBg:
    call SetTextColor      ;Apply color
    mov ax, 2591h          ;light shade block for background
    call WriteSym          ;draw one character
    popad
    ret
PatCell ENDP

; moves dh,dl by the centering offsets
AddOff PROC
    add dl, BYTE PTR offX
    add dh, BYTE PTR offY
    ret
AddOff ENDP

; Gotoxy with the centering offsets added
GotoxyC PROC
    push edx
    call AddOff
    call Gotoxy
    pop edx
    ret
GotoxyC ENDP

; eax = eax mod esi
ModBy PROC
    push edx
    mov edx, 0
    div esi
    mov eax, edx
    pop edx
    ret
ModBy ENDP
END main
