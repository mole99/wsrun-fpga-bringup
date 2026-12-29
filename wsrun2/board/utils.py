import os
import time
import machine

def upload_bitstream(bitstream, user_clock=None, freq=10_000_000):

    print(f"machine freq: {machine.freq()}")

    # Setup
    system_clk   = machine.Pin(0, machine.Pin.OUT)
    system_rstn  = machine.Pin(1, machine.Pin.OUT)

    # SPI
    fpga_miso = machine.Pin(4, machine.Pin.IN)
    fpga_cs_n = machine.Pin(5, machine.Pin.OUT)
    fpga_sclk = machine.Pin(6, machine.Pin.OUT)
    fpga_mosi = machine.Pin(7, machine.Pin.OUT)

    fpga_spi = machine.SPI(
        mosi=fpga_mosi,
        sck=fpga_sclk,
        miso=fpga_miso,
        polarity=0,
        phase=1,
        baudrate=1_000_000, # Let's try 1 MBaud/s
        bits=8,
        firstbit=machine.SPI.MSB,
    )


    fpga_mode = machine.Pin(2, machine.Pin.OUT)
    fpga_mode(1) # Passive SPI mode
    
    fpga_busy = machine.Pin(3, machine.Pin.IN)

    print(f"fpga_mode: {fpga_mode.value()}")
    print(f"fpga_busy: {fpga_busy.value()}")

    fpga_pad_47 = machine.Pin(8, machine.Pin.IN)
    fpga_pad_46 = machine.Pin(9, machine.Pin.IN)
    fpga_pad_45 = machine.Pin(10, machine.Pin.IN)
    fpga_pad_44 = machine.Pin(11, machine.Pin.IN)
    fpga_pad_43 = machine.Pin(12, machine.Pin.IN)
    fpga_pad_42 = machine.Pin(13, machine.Pin.IN)

    print(f"Starting the system_clk!")
    
    pwm0 = machine.PWM(system_clk, freq=10_000_000, duty_u16=32768) # 50% duty
    print(f"system_clk: {pwm0.freq()}")

    print(f"Reset!")

    system_rstn(0)
    time.sleep_ms(10)
    system_rstn(1)

    # Start the user clock (if given)
    if user_clock:
        pwm0 = machine.PWM(user_clock, freq=freq, duty_u16=32768) # 50% duty
        print(f"user_clock: {pwm0.freq()}")


    def write_bitstream_spi(filename, spi_master, cs, active_low=True):
        with open(filename, 'br') as f:
            data = f.read(4)
            while data:
                try:
                    cs(not active_low)
                    spi_master.write(data)
                finally:
                    cs(active_low)
                
                # Next word
                data = f.read(4)

    print(f"Writing the bitstream {bitstream} !")
    write_bitstream_spi(bitstream, fpga_spi, fpga_cs_n)
    
    print("Done!")
