# copy the generated FPGA_bitstream_MCU.bin onto the board with that exact name.
import shrike

print("MINICORE CPU")
print("============\n")
print("Configuring FPGA...")
# GPIO1 is SPI chip-select while this runs, so do NOT configure UART yet.
shrike.flash("FPGA_bitstream_MCU.bin")

# reclaim GPIO1 for UART RX after FPGA programming has finished.
from machine import UART, Pin
uart = UART(0, baudrate=115200, bits=8, parity=None, stop=1, rx=Pin(1))
print("FPGA configured; UART ready; waiting for CPU output.\n")

while True:
    data = uart.read(1)
    if data:
        value = data[0] & 0x0F
        print("OUT: {} (0x{:X}, {:04b})".format(value, value, value))
        if value == 12:
            # the fixed demo ROM's final OUT is 12; the link has no HALT packet.
            import time
            time.sleep_ms(10)
            print("\nCPU HALTED.")
            break
