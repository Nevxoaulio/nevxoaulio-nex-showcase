#!/usr/bin/env python3
"""Live UART telemetry decoder & CLI dashboard for NEX-SiC-Ctrl Arty A7 demo."""
import argparse
import struct
import sys
import time
import serial

def parse_frame(buf: bytes):
    theta, omega, id_q15, iq_q15, status, rdc_fault = struct.unpack(">HhhhBB", buf)
    return {
        "theta_deg": (theta / 65536.0) * 360.0,
        "omega": omega,
        "id_q15": id_q15,
        "iq_q15": iq_q15,
        "sim_mode": bool(status & 0x01),
        "core_en": bool(status & 0x02),
        "fault_latch": bool(status & 0x04),
        "cause": (status >> 3) & 0x07,
        "dt_active": bool(status & 0x40),
        "pd_iso": bool(status & 0x80),
        "rdc_fault": rdc_fault,
    }

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--port", default="/dev/ttyUSB1", help="Arty A7 USB-UART port")
    ap.add_argument("--baud", type=int, default=115200)
    args = ap.parse_args()

    with serial.Serial(args.port, args.baud, timeout=0.5) as ser:
        print(f"Connected to {args.port} @ {args.baud} bps. Press Ctrl+C to exit.")
        print("Hardware fault injection: BTN1=DESAT, BTN2=OC, BTN3=ESTOP, BTN0=UNLOCK")
        while True:
            if ser.read(1) != b"\xAA":
                continue
            if ser.read(1) != b"\x55":
                continue
            payload = ser.read(10)
            if len(payload) != 10:
                continue
            d = parse_frame(payload)
            sys.stdout.write(
                f"\rtheta={d['theta_deg']:6.1f}deg | w={d['omega']:6d} | "
                f"Id={d['id_q15']:6d} | Iq={d['iq_q15']:6d} | "
                f"DT={'ON' if d['dt_active'] else 'OK'} | "
                f"ISO={int(d['pd_iso'])} | FLT={int(d['fault_latch'])}(0x{d['cause']:X}) | "
                f"RDC=0x{d['rdc_fault']:02X}   "
            )
            sys.stdout.flush()
            time.sleep(0.01)

if __name__ == "__main__":
    main()
