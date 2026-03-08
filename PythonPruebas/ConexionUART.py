import serial
import threading
import time

# ============================================================
#  HILO DE LECTURA CONTINUA DESDE LA FPGA
# ============================================================
def fpga_listener(ser):
    """Lee bytes continuamente desde la FPGA y los imprime."""
    while True:
        if ser.in_waiting > 0:
            data = ser.read(ser.in_waiting)

            # Representación textual y hex
            try:
                txt = data.decode(errors="ignore").strip()
            except:
                txt = ""

            hex_bytes = " ".join(f"{b:02X}" for b in data)

            print(f"[FPGA] HEX=[{hex_bytes}]  TXT='{txt}'")

        time.sleep(0.05) # reduce carga de CPU


# ============================================================
#  VALIDACIÓN DE ENTRADA
# ============================================================
def validate_number(n):
    """Valida que el número esté en el rango 0–255."""
    if not (0 <= n <= 255):
        print(f"[ERROR] El valor {n} está fuera del rango 0–255.")
        return False
    return True


# ============================================================
#  PROGRAMA PRINCIPAL
# ============================================================
def main():
    print("======= PRUEBA UART FPGA =======")
    puerto = input("Ingrese el puerto serie (ejemplo COM8): ").strip()

    try:
        ser = serial.Serial(puerto, baudrate=115200, timeout=0.1)
        time.sleep(2)  # esperar a que el puerto se estabilice
        print(f"[OK] Conexión abierta en {ser.port}\n")
    except Exception as e:
        print(f"[ERROR] No se pudo abrir el puerto: {e}")
        return

    # Lanzar hilo de escucha
    thread = threading.Thread(target=fpga_listener, args=(ser,), daemon=True)
    thread.start()

    print("Escuchando bytes de la FPGA...\n")
    print("Ingrese un número (0–255) para enviarlo a FPGA (opcional).")
    print("La FPGA debería imprimir datos si el firmware actual los transmite.\n")
    print("Ctrl+C para salir.\n")

    # Loop de envío opcional
    try:
        while True:
            user_in = input("> ").strip()

            if user_in == "":
                continue
                
            if not user_in.isdigit():
                print("[ERROR] Debe ingresar un número entero.")
                continue

            num = int(user_in)

            if not validate_number(num):
                continue

            ser.write(bytes([num]))
            print(f"[PC] Enviado: {num} (0x{num:02X})\n")

    except KeyboardInterrupt:
        print("\n[OK] Terminando programa...")

    finally:
        ser.close()
        print("[OK] Puerto cerrado.")


if __name__ == "__main__":
    main()




