import tkinter as tk
import random

# =========================
# Configuración general
# =========================
GRID_SIZE = 10
CELL = 35
MARGIN = 20

SHIP_LENS = [5, 4, 3, 3, 2]

EMPTY = 0
SHIP  = 1
HIT   = 2
MISS  = 3

COL_EMPTY = "#87cefa"
COL_SHIP  = "#555555"
COL_HIT   = "#ff3333"
COL_MISS  = "#ffffff"

COL_CURSOR_P1 = "#00aa00"
COL_CURSOR_P2 = "#aa0000"

FONT_TITLE = ("Arial", 12, "bold")
FONT_INFO  = ("Arial", 10)

# =========================
# UART config
# =========================
UART_ENABLED = True
UART_PORT = "COM8"
UART_BAUD = 115200

ser = None
if UART_ENABLED:
    try:
        import serial
        ser = serial.Serial(UART_PORT, UART_BAUD, timeout=0.1)
        print("[UART] Abierto:", UART_PORT, UART_BAUD)
    except Exception as e:
        print("[UART] No pude abrir UART:", e)
        UART_ENABLED = False


# =========================
# UART helpers
# =========================

def build_byte(b7,b6,b5,b4,b3,b2,b1,b0):
    return (b7<<7)|(b6<<6)|(b5<<5)|(b4<<4)|(b3<<3)|(b2<<2)|(b1<<1)|(b0<<0)

def uart_send(byte_val, tag=""):
    if UART_ENABLED and ser:
        ser.write(bytes([byte_val & 0xFF]))
    print(f"[UART]{' '+tag if tag else ''} 0x{byte_val:02X}  {byte_val:08b}")

def uart_init(jugador):
    return build_byte(0,0,0,0, 1 if jugador==1 else 0, 1 if jugador==2 else 0, 0,0)

def uart_config(jugador):
    return build_byte(0,0,0,0, 1 if jugador==1 else 0, 1 if jugador==2 else 0, 0,1)

def uart_config_dato1(x, rot, size):
    return build_byte(rot, (x>>3)&1, (x>>2)&1, (x>>1)&1, (x>>0)&1,
                      (size>>2)&1, (size>>1)&1, (size>>0)&1)

def uart_config_dato2(y, rot, size):
    return build_byte(rot, (y>>3)&1, (y>>2)&1, (y>>1)&1, (y>>0)&1,
                      (size>>2)&1, (size>>1)&1, (size>>0)&1)

# === FUNCION ===
def uart_turn(turno, vict1=0, vict2=0):
    b7 = 0
    b6 = 1 if vict1 else 0
    b5 = 1 if vict2 else 0
    b4 = 1 if turno == 1 else 0
    b3 = 1 if turno == 2 else 0
    b2 = 1   # marca mensaje TURN
    b1 = 0
    b0 = 0
    return build_byte(b7,b6,b5,b4,b3,b2,b1,b0)

def uart_disparo_p1(x,y):
    pos = y*10 + x
    return build_byte(0,
                      (pos>>3)&1,(pos>>2)&1,(pos>>1)&1,(pos>>0)&1,
                      0,0,0)

def uart_disparo_p2(x,y):
    pos = y*10 + x
    return build_byte(0,
                      (pos>>3)&1,(pos>>2)&1,(pos>>1)&1,(pos>>0)&1,
                      1,1,1)

def uart_end(winner):
    return build_byte(0,0,0,0, 1 if winner==1 else 0, 1 if winner==2 else 0, 1,1)

# =========================
# Tablero utils
# =========================

def empty_board():
    return [[EMPTY for _ in range(GRID_SIZE)] for _ in range(GRID_SIZE)]

def in_bounds(x,y):
    return 0 <= x < GRID_SIZE and 0 <= y < GRID_SIZE

def can_place(board,x,y,orient,L):
    if orient == 0:
        if x+L > GRID_SIZE: return False
        for i in range(L):
            if board[y][x+i] != EMPTY: return False
    else:
        if y+L > GRID_SIZE: return False
        for i in range(L):
            if board[y+i][x] != EMPTY: return False
    return True

def place_ship(board,x,y,orient,L):
    if orient == 0:
        for i in range(L):
            board[y][x+i] = SHIP
    else:
        for i in range(L):
            board[y+i][x] = SHIP

def random_place_all(board):
    for L in SHIP_LENS:
        ok = False
        for _ in range(1000):
            x = random.randint(0,9)
            y = random.randint(0,9)
            o = random.randint(0,1)
            if can_place(board,x,y,o,L):
                place_ship(board,x,y,o,L)
                ok = True
                break
        if not ok:
            raise RuntimeError("Falló random_place_all()")

def count_ships(board):
    return sum(1 for r in board for v in r if v == SHIP)

# =========================
#     APP PRINCIPAL
# =========================

class BattleshipApp:
    def __init__(self, root):
        self.root = root
        root.title("Battleship - Tkinter")

        self.state = "INIT"
        self.turn = 1
        self.msg = "SPACE para iniciar."

        self.score_p1 = 0
        self.score_p2 = 0

        self.p1 = empty_board()
        self.p2 = empty_board()

        self.ship_index = 0
        self.place_orient = 0
        self.cx1, self.cy1 = 0,0

        self.shot_x, self.shot_y = 0,0
        self.last_shot = None

        self.ai_available = [(x,y) for y in range(10) for x in range(10)]

        self.build_ui()
        self.bind_keys()
        self.redraw()

        if UART_ENABLED and ser:
            self.root.after(50, self.poll_uart)

    # ---------------- UI ----------------

    def build_ui(self):
        top = tk.Frame(self.root)
        top.pack(pady=10)

        board_w = GRID_SIZE * CELL + 2 * MARGIN
        board_h = GRID_SIZE * CELL + 2 * MARGIN

        # --------- P1 ----------
        p1_frame = tk.Frame(top)
        p1_frame.grid(row=0, column=0, padx=10)

        lbl_p1 = tk.Label(p1_frame, text="P1 (Propio)", font=FONT_TITLE)
        lbl_p1.pack(pady=(0, 5))

        self.c1 = tk.Canvas(p1_frame, width=board_w, height=board_h, bg="white")
        self.c1.pack()

        # --------- P2 ----------
        p2_frame = tk.Frame(top)
        p2_frame.grid(row=0, column=1, padx=10)

        lbl_p2 = tk.Label(p2_frame, text="P2 (Enemigo)", font=FONT_TITLE)
        lbl_p2.pack(pady=(0, 5))

        self.c2 = tk.Canvas(p2_frame, width=board_w, height=board_h, bg="white")
        self.c2.pack()

        # --------- Barra de estado ----------
        bottom = tk.Frame(self.root)
        bottom.pack(fill="x", pady=5)

        self.lbl_state = tk.Label(bottom, text="", font=FONT_INFO)
        self.lbl_state.pack(side="left", padx=10)

        self.lbl_turn = tk.Label(bottom, text="", font=FONT_INFO)
        self.lbl_turn.pack(side="left", padx=10)

        self.lbl_msg = tk.Label(bottom, text="", font=FONT_INFO)
        self.lbl_msg.pack(side="left", padx=10)

        self.lbl_score = tk.Label(bottom, text="", font=FONT_INFO)
        self.lbl_score.pack(side="right", padx=10)

        # --------- Ayuda ----------
        help_text = (
            "Controles:\n"
            "SPACE: iniciar\n"
            "ENTER: colocar / disparar\n"
            "Flechas: mover\n"
            "O: rotar barco"
        )
        tk.Label(self.root, text=help_text,
                 font=("Arial", 9), justify="left").pack(
                     anchor="w", padx=15, pady=4
                 )


    def bind_keys(self):
        self.root.bind("<space>", self.on_space)
        self.root.bind("<Return>", self.on_enter)
        self.root.bind("o", self.on_rotate)
        self.root.bind("O", self.on_rotate)
        self.root.bind("<Up>",lambda e:self.on_move(0,-1))
        self.root.bind("<Down>",lambda e:self.on_move(0,1))
        self.root.bind("<Left>",lambda e:self.on_move(-1,0))
        self.root.bind("<Right>",lambda e:self.on_move(1,0))

    # ---------------- EVENTOS ----------------

    def on_space(self, e):
        if self.state == "INIT":
            self.state = "PLACE_P1"
            self.msg = f"Colocá barco 1/5 (L={SHIP_LENS[0]})"
            uart_send(uart_init(1), "INIT P1")
        elif self.state == "GAME_OVER":
            self.__init__(self.root)
        self.redraw()

    def on_rotate(self,e):
        if self.state=="PLACE_P1":
            self.place_orient ^= 1
            self.redraw()

    def on_enter(self,e):
        if self.state=="PLACE_P1":
            self.place_current_ship()
        elif self.state=="PLAY" and self.turn==1:
            self.player_shoot()

    def on_move(self,dx,dy):
        if self.state=="PLACE_P1":
            nx,ny = self.cx1+dx, self.cy1+dy
            if in_bounds(nx,ny):
                self.cx1,self.cy1 = nx,ny
        elif self.state=="PLAY" and self.turn==1:
            nx,ny = self.shot_x+dx, self.shot_y+dy
            if in_bounds(nx,ny):
                self.shot_x,self.shot_y = nx,ny
        self.redraw()

    # ---------------- PLACE ----------------

    def place_current_ship(self):
        L = SHIP_LENS[self.ship_index]

        if not can_place(self.p1,self.cx1,self.cy1,self.place_orient,L):
            self.msg = "No se puede colocar ahí."
            return

        place_ship(self.p1,self.cx1,self.cy1,self.place_orient,L)

        uart_send(uart_config_dato1(self.cx1,self.place_orient,L),
                  f"P1 D1 X={self.cx1}")
        uart_send(uart_config_dato2(self.cy1,self.place_orient,L),
                  f"P1 D2 Y={self.cy1}")

        self.ship_index += 1

        if self.ship_index >= len(SHIP_LENS):
            random_place_all(self.p2)
            self.state = "PLAY"
            self.turn = 1
            self.msg = "¡Listo! Dispará en P2."
            uart_send(uart_turn(1), "TURN P1")
        else:
            self.msg = f"Colocá barco {self.ship_index+1}/5 (L={SHIP_LENS[self.ship_index]})"

        self.redraw()

    # ---------------- PLAY ----------------

    def player_shoot(self):
        x,y = self.shot_x,self.shot_y
        cell = self.p2[y][x]

        if cell in (HIT,MISS):
            self.msg = "Ya disparaste ahí."
            return

        uart_send(uart_disparo_p1(x,y), f"SHOT P1")

        if cell == SHIP:
            self.p2[y][x] = HIT
            self.last_shot = (1,x,y,True)
            self.msg = "HIT en P2!"
            self.score_p1 += 1
        else:
            self.p2[y][x] = MISS
            self.last_shot = (1,x,y,False)
            self.msg = "MISS"
        if self.check_game_over():
            return

        self.turn = 2
        uart_send(uart_turn(2), "TURN P2")
        self.redraw()

    def ai_shoot(self):
        if self.state!="PLAY" or self.turn!=2:
            return

        random.shuffle(self.ai_available)
        x,y = self.ai_available.pop()

        uart_send(uart_disparo_p2(x,y),"SHOT P2")

        cell = self.p1[y][x]
        if cell == SHIP:
            self.p1[y][x] = HIT
            self.last_shot = (2,x,y,True)
            self.msg = "P2 hizo HIT!"
            self.score_p2 += 1
        else:
            if cell == EMPTY:
                self.p1[y][x] = MISS
            self.last_shot = (2,x,y,False)
            self.msg = "P2 falló"

        if self.check_game_over():
            return

        self.turn = 1
        uart_send(uart_turn(1),"TURN P1")
        self.redraw()

    # ---------------- GAME OVER ----------------

    def check_game_over(self):
        if count_ships(self.p1)==0:
            self.state = "GAME_OVER"
            self.msg = "Ganó P2"
            uart_send(uart_end(2),"END P2")
            return True
        if count_ships(self.p2)==0:
            self.state = "GAME_OVER"
            self.msg = "Ganó P1"
            uart_send(uart_end(1),"END P1")
            return True
        return False

    # ---------------- DRAW ----------------

    def redraw(self):
        self.draw_board(
            self.c1,self.p1,True,
            cursor=(self.cx1,self.cy1) if self.state=="PLACE_P1" else None,
            cursor_color=COL_CURSOR_P1,
            highlight_last_for_player=2
        )
        self.draw_board(
            self.c2,self.p2,False,
            cursor=(self.shot_x,self.shot_y) if (self.state=="PLAY" and self.turn==1) else None,
            cursor_color=COL_CURSOR_P2,
            highlight_last_for_player=1
        )

        self.lbl_state.config(text=f"STATE: {self.state}")
        self.lbl_turn.config(text=f"TURN: P{self.turn}" if self.state=="PLAY" else "")
        self.lbl_msg.config(text=f"{self.msg}")
        self.lbl_score.config(text=f"P1: {self.score_p1}  |  P2: {self.score_p2}")

    def draw_board(self,canvas,board,show_ships,cursor,cursor_color,highlight_last_for_player):
        canvas.delete("cell")

        for y in range(10):
            for x in range(10):
                px0 = MARGIN + x*CELL
                py0 = MARGIN + y*CELL
                px1 = px0 + CELL
                py1 = py0 + CELL

                v = board[y][x]
                fill = COL_EMPTY
                if v==SHIP and show_ships: fill = COL_SHIP
                elif v==HIT: fill = COL_HIT
                elif v==MISS: fill = COL_MISS

                canvas.create_rectangle(px0,py0,px1,py1,
                                        fill=fill,outline="black",tags="cell")

        if cursor:
            x,y = cursor
            px0 = MARGIN + x*CELL
            py0 = MARGIN + y*CELL
            px1 = px0 + CELL
            py1 = py0 + CELL
            canvas.create_rectangle(px0+3,py0+3,px1-3,py1-3,
                                    outline=cursor_color,width=2,tags="cell")

        if self.last_shot and self.last_shot[0] == highlight_last_for_player:
            _,x,y,hit_flag = self.last_shot
            px0 = MARGIN + x*CELL
            py0 = MARGIN + y*CELL
            px1 = px0 + CELL
            py1 = py0 + CELL
            col = "#00cc00" if hit_flag else "#cc0000"
            canvas.create_rectangle(px0+6,py0+6,px1-6,py1-6,
                                    outline=col,width=2,tags="cell")

    # ---------------- UART Polling ----------------

    def poll_uart(self):
        if UART_ENABLED and ser:
            try:
                data = ser.read(1)
                if data:
                    self.handle_uart_byte(data[0])
            except:
                pass
        self.root.after(50,self.poll_uart)

    def handle_uart_byte(self,b):
        print(f"[UART RX] 0x{b:02X}")
        if b == ord('B'):
            if self.state=="PLAY" and self.turn==2:
                self.ai_shoot()


# =============================
#        MAIN
# =============================
if __name__ == "__main__":
    root = tk.Tk()
    BattleshipApp(root)
    root.mainloop()
