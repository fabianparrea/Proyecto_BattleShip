import tkinter as tk
import random

# =========================
# Configuración general
# =========================
GRID_SIZE = 10
CELL = 35
MARGIN = 20

SHIP_LENS = [5, 4, 3, 3, 2]

# Códigos de celda (igual idea que en ensamblador)
EMPTY = 0
SHIP  = 1
HIT   = 2
MISS  = 3

# Colores
COL_EMPTY = "white"
COL_GRID  = "black"
COL_SHIP  = "#9a9a9a"   # gris barco
COL_HIT   = "#ff5a5a"   # rojo hit
COL_MISS  = "#6aa8ff"   # azul miss

COL_CURSOR_P1 = "#00aa00"   # verde
COL_CURSOR_P2 = "#ffaa00"   # amarillo

FONT_TITLE = ("Arial", 14, "bold")
FONT_INFO  = ("Arial", 11)

# =========================
# Utilidades de tablero
# =========================
def empty_board():
    return [[EMPTY for _ in range(GRID_SIZE)] for _ in range(GRID_SIZE)]

def in_bounds(x, y):
    return 0 <= x < GRID_SIZE and 0 <= y < GRID_SIZE

def can_place(board, x, y, orient, L):
    # orient: 0=H, 1=V
    if orient == 0:
        if x + L > GRID_SIZE: return False
        for i in range(L):
            if board[y][x+i] != EMPTY:
                return False
    else:
        if y + L > GRID_SIZE: return False
        for i in range(L):
            if board[y+i][x] != EMPTY:
                return False
    return True

def place_ship(board, x, y, orient, L):
    if orient == 0:
        for i in range(L):
            board[y][x+i] = SHIP
    else:
        for i in range(L):
            board[y+i][x] = SHIP

def random_place_all(board):
    for L in SHIP_LENS:
        placed = False
        tries = 0
        while not placed and tries < 1000:
            tries += 1
            orient = random.randint(0,1)
            x = random.randint(0, GRID_SIZE-1)
            y = random.randint(0, GRID_SIZE-1)
            if can_place(board, x, y, orient, L):
                place_ship(board, x, y, orient, L)
                placed = True
        if not placed:
            raise RuntimeError("No pude colocar barcos random. (raro)")

def count_ships(board):
    c = 0
    for row in board:
        for v in row:
            if v == SHIP:
                c += 1
    return c

# =========================
# App principal
# =========================
class BattleshipApp:
    def __init__(self, root):
        self.root = root
        root.title("Battleship - Tkinter (Simulado sin UART)")

        # Estado de juego
        self.state = "INIT"           # INIT, PLACE_P1, PLAY, GAME_OVER
        self.turn = 1                 # 1 o 2
        self.msg = "Presioná SPACE para empezar."

        # Tableros
        self.p1 = empty_board()
        self.p2 = empty_board()

        # Colocación
        self.ship_index = 0
        self.place_orient = 0         # 0=H,1=V
        self.cx1, self.cy1 = 0, 0

        # Disparo
        self.shot_x, self.shot_y = 0, 0
        self.last_shot = None         # (player, x, y, hit_bool)

        # IA para P2
        self.ai_available = [(x,y) for y in range(GRID_SIZE) for x in range(GRID_SIZE)]

        # UI
        self.build_ui()
        self.bind_keys()
        self.redraw()

    def build_ui(self):
        top = tk.Frame(self.root)
        top.pack(padx=10, pady=10)

        board_w = GRID_SIZE * CELL + 2 * MARGIN
        board_h = GRID_SIZE * CELL + 2 * MARGIN

        # ====== Contenedor P1 ======
        p1_frame = tk.Frame(top)
        p1_frame.grid(row=0, column=0, padx=10)

        lbl_p1 = tk.Label(p1_frame, text="Tablero P1 (propio)", font=FONT_TITLE)
        lbl_p1.pack(pady=(0, 5))  # un poquito de espacio debajo del texto

        self.c1 = tk.Canvas(p1_frame, width=board_w, height=board_h, bg="white")
        self.c1.pack()

        # ====== Contenedor P2 ======
        p2_frame = tk.Frame(top)
        p2_frame.grid(row=0, column=1, padx=10)

        lbl_p2 = tk.Label(p2_frame, text="Tablero P2 (enemigo)", font=FONT_TITLE)
        lbl_p2.pack(pady=(0, 5))

        self.c2 = tk.Canvas(p2_frame, width=board_w, height=board_h, bg="white")
        self.c2.pack()

        # ========== Info abajo ==========
        bottom = tk.Frame(self.root)
        bottom.pack(fill="x", padx=10, pady=5)

        self.lbl_state = tk.Label(bottom, text="", font=FONT_INFO)
        self.lbl_state.pack(side="left", padx=10)

        self.lbl_turn = tk.Label(bottom, text="", font=FONT_INFO)
        self.lbl_turn.pack(side="left", padx=10)

        self.lbl_msg = tk.Label(bottom, text="", font=FONT_INFO)
        self.lbl_msg.pack(side="left", padx=10)

        # Ayuda
        help_txt = (
            "Controles:\n"
            "SPACE: iniciar / avanzar\n"
            "Flechas: mover cursor\n"
            "O: rotar barco (solo PLACE)\n"
            "ENTER: colocar barco / disparar\n"
        )
        self.lbl_help = tk.Label(self.root, text=help_txt,
                                 font=("Arial", 10), justify="left")
        self.lbl_help.pack(anchor="w", padx=12, pady=5)


    def bind_keys(self):
        self.root.bind("<space>", self.on_space)
        self.root.bind("<Return>", self.on_enter)
        self.root.bind("o", self.on_rotate)
        self.root.bind("O", self.on_rotate)

        self.root.bind("<Up>", lambda e: self.move_cursor(0, -1))
        self.root.bind("<Down>", lambda e: self.move_cursor(0,  1))
        self.root.bind("<Left>", lambda e: self.move_cursor(-1, 0))
        self.root.bind("<Right>", lambda e: self.move_cursor( 1, 0))

    # =========================
    # Eventos
    # =========================
    def on_space(self, _e=None):
        if self.state == "INIT":
            self.state = "PLACE_P1"
            self.msg = f"Colocá barco {self.ship_index+1}/5 (L={SHIP_LENS[self.ship_index]})."
        self.redraw()

    def on_rotate(self, _e=None):
        if self.state == "PLACE_P1":
            self.place_orient ^= 1
            self.msg = "Orientación: " + ("Horizontal" if self.place_orient==0 else "Vertical")
            self.redraw()

    def on_enter(self, _e=None):
        if self.state == "PLACE_P1":
            self.place_current_ship()
        elif self.state == "PLAY":
            if self.turn == 1:
                self.player_shoot()
        self.redraw()

    def move_cursor(self, dx, dy):
        if self.state == "PLACE_P1":
            nx = self.cx1 + dx
            ny = self.cy1 + dy
            if in_bounds(nx, ny):
                self.cx1, self.cy1 = nx, ny

        elif self.state == "PLAY" and self.turn == 1:
            nx = self.shot_x + dx
            ny = self.shot_y + dy
            if in_bounds(nx, ny):
                self.shot_x, self.shot_y = nx, ny

        self.redraw()

    # =========================
    # Lógica PLACE
    # =========================
    def place_current_ship(self):
        L = SHIP_LENS[self.ship_index]
        if not can_place(self.p1, self.cx1, self.cy1, self.place_orient, L):
            self.msg = "No se puede colocar ahí (límite/solape)."
            return

        place_ship(self.p1, self.cx1, self.cy1, self.place_orient, L)
        self.ship_index += 1

        if self.ship_index >= len(SHIP_LENS):
            # P2 coloca random
            random_place_all(self.p2)

            self.state = "PLAY"
            self.turn = 1
            self.msg = "¡Listo! Dispará en P2."
        else:
            self.msg = f"Colocá barco {self.ship_index+1}/5 (L={SHIP_LENS[self.ship_index]})."

    # =========================
    # Lógica PLAY
    # =========================
    def player_shoot(self):
        x, y = self.shot_x, self.shot_y
        cell = self.p2[y][x]

        if cell in (HIT, MISS):
            self.msg = "Ya disparaste ahí."
            return

        if cell == SHIP:
            self.p2[y][x] = HIT
            self.last_shot = (1, x, y, True)
            self.msg = "HIT en P2!"
        else:
            self.p2[y][x] = MISS
            self.last_shot = (1, x, y, False)
            self.msg = "MISS en P2."

        if self.check_game_over():
            return

        self.turn = 2
        self.redraw()
        self.root.after(300, self.ai_shoot)  # IA dispara

    def ai_shoot(self):
        if self.state != "PLAY" or self.turn != 2:
            return

        random.shuffle(self.ai_available)
        x, y = self.ai_available.pop()

        cell = self.p1[y][x]
        if cell == SHIP:
            self.p1[y][x] = HIT
            self.last_shot = (2, x, y, True)
            self.msg = "P2 hizo HIT en tu tablero!"
        else:
            if cell == EMPTY:
                self.p1[y][x] = MISS
            self.last_shot = (2, x, y, False)
            self.msg = "P2 falló (MISS)."

        if self.check_game_over():
            return

        self.turn = 1
        self.redraw()

    def check_game_over(self):
        p1_left = count_ships([[SHIP if v==SHIP else EMPTY for v in row] for row in self.p1])
        p2_left = count_ships([[SHIP if v==SHIP else EMPTY for v in row] for row in self.p2])

        if p1_left == 0:
            self.state = "GAME_OVER"
            self.msg = "GAME OVER: Ganó P2."
            return True

        if p2_left == 0:
            self.state = "GAME_OVER"
            self.msg = "GAME OVER: Ganaste vos (P1)."
            return True

        return False

    # =========================
    # Dibujado
    # =========================
    def redraw(self):
        self.draw_board(self.c1, self.p1, show_ships=True,
                        cursor=(self.cx1, self.cy1) if self.state=="PLACE_P1" else None,
                        cursor_color=COL_CURSOR_P1,
                        highlight_last_for_player=2)

        self.draw_board(self.c2, self.p2, show_ships=False,
                        cursor=(self.shot_x, self.shot_y) if (self.state=="PLAY" and self.turn==1) else None,
                        cursor_color=COL_CURSOR_P2,
                        highlight_last_for_player=1)

        self.lbl_state.config(text=f"STATE: {self.state}")
        self.lbl_turn.config(text=f"TURN: P{self.turn}" if self.state=="PLAY" else "")
        self.lbl_msg.config(text=f"MSG: {self.msg}")

    def draw_board(self, canvas, board, show_ships, cursor, cursor_color, highlight_last_for_player):
        canvas.delete("cell")

        # Grilla
        for y in range(GRID_SIZE):
            for x in range(GRID_SIZE):
                px0 = MARGIN + x*CELL
                py0 = MARGIN + y*CELL
                px1 = px0 + CELL
                py1 = py0 + CELL

                v = board[y][x]
                fill = COL_EMPTY

                if v == SHIP and show_ships:
                    fill = COL_SHIP
                elif v == HIT:
                    fill = COL_HIT
                elif v == MISS:
                    fill = COL_MISS

                canvas.create_rectangle(px0, py0, px1, py1,
                                        fill=fill, outline=COL_GRID, tags="cell")

        # Cursor
        if cursor is not None:
            x, y = cursor
            px0 = MARGIN + x*CELL
            py0 = MARGIN + y*CELL
            px1 = px0 + CELL
            py1 = py0 + CELL
            canvas.create_rectangle(px0+2, py0+2, px1-2, py1-2,
                                    outline=cursor_color, width=3, tags="cell")

        # Resaltar último disparo del jugador indicado
        if self.last_shot and self.last_shot[0] == highlight_last_for_player:
            _, x, y, hit_bool = self.last_shot
            px0 = MARGIN + x*CELL
            py0 = MARGIN + y*CELL
            px1 = px0 + CELL
            py1 = py0 + CELL
            color = "#00cc00" if hit_bool else "#cc0000"
            canvas.create_rectangle(px0+6, py0+6, px1-6, py1-6,
                                    outline=color, width=2, tags="cell")


if __name__ == "__main__":
    root = tk.Tk()
    app = BattleshipApp(root)
    root.mainloop()

