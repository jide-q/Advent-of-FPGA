# elf_dial.py

DIAL_START = 5             # Starting position of the dial
DIAL_MAX = 99               # Maximum position of the dial
DIAL_POSITION = DIAL_START  # Global Positions of the dial

def turn_dial(left_right, distance):
    global DIAL_POSITION

    new_position = DIAL_POSITION

    if(left_right == "L"):
        new_position = calc_position(DIAL_POSITION - distance, distance)
        print(f"Dial turned left by {distance}. New position: {new_position}")

    elif(left_right == "R"):
        new_position = calc_position(DIAL_POSITION + distance, distance)
        print(f"Dial turned right by {distance}. New position: {new_position}")

    DIAL_POSITION = new_position

def calc_position(a, r):
    MOD = DIAL_MAX + 1
    
    r = a % MOD
    if (r < 0): r = r + MOD
    return r

if __name__ == "__main__":

    # User sends turn of dial
    turn_dial("L", 1010000)
    turn_dial("R", 5)

