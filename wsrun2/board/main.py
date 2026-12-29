import time
from utils import upload_bitstream

# Keep the FPGA under reset
reset_n = machine.Pin(1, machine.Pin.OUT)
reset_n(0)

#upload_bitstream("bitstreams/rgb.bit", 100_000)
#time.sleep(2)


# use fpga_pad[42]/GPIO13 as clock
upload_bitstream("bitstreams/rgb_pwm.bit", machine.Pin(13, machine.Pin.OUT), 100_000)
time.sleep(2)

# use fpga_pad[42]/GPIO13 as clock
#upload_bitstream("bitstreams/vga_test.bit", machine.Pin(13, machine.Pin.OUT), 10_000_000)
#time.sleep(10)

# use fpga_pad[42]/GPIO13 as clock
#upload_bitstream("bitstreams/vga_demo.bit", machine.Pin(13, machine.Pin.OUT), 25_175_000)
#time.sleep(10)
