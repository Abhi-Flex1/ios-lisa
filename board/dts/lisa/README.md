# Xiaomi 11 Lite 5G NE (`lisa`)

SM7325 (`yupik`, Snapdragon 778G 5G) device package for HakiOS / Darwin 27.2 (`24B119`).

## Hardware Verified on Connected Unit
- Fastboot product: `lisa`, bootloader `unlocked: yes`, slot `_a`
- RAM: 8 GB (`MemTotal: 7408644 kB`)
- Panel: 1080×2400 command-mode DSC AMOLED (`k9d 36-02-0a` or `42-0d-0b`), **60 / 90 Hz**
  - `36-02-0a` timing switch: DCS `0x2F` (`0x02` = 60 Hz, `0x01` = 90 Hz)
  - `42-0d-0b` timing switch: DCS `0x6C` (`0x00` = 60 Hz, `0x01` = 90 Hz)
  - Brightness: DCS `0x51`, 2 bytes MSB-first, max 2047 (HBM above 2047)
- Touch: Goodix `GT9897T` (`xiaomi,k9-spi`) on `qupv3_se13_spi` (`0xa94000`, GPIO 52–55, IRQ 81, RST 105, IOVDD L2C, AVDD L7C)
- Speakers: 2× NXP `TFA98xx` on `qupv3_se3_i2c` (GPIO 12/13, `0x34` RST 2 IRQ 102 SPK_SW 101, `0x35` RST 6 IRQ 24) + `tfa98xx.cnt`
- Microphones: `WCD938x` over SoundWire (CODEC reset GPIO 83)
- Haptic: Awinic `AW8624` on `qupv3_se4_i2c` (GPIO 16/17, `0x5a`, RST 35, IRQ 18) + `aw8624_haptic.bin`
- Cameras (all D-PHY):
  - Wide 64 MP: Samsung `S5KGW3` (CCI 0 M1, CSIPHY 1, RST 21, MCLK1 GPIO 65, VANA L6I, VDIG L1I, VIO L5I, VAF L3I)
  - Front 20 MP: Samsung `S5K3T2` (CCI 0 M0, CSIPHY 0, RST 20, MCLK0 GPIO 64, VANA GPIO 106, VDIG GPIO 108, VIO L5I)
  - Ultra-wide 8 MP: Sony `IMX355` (CCI 1 M1, CSIPHY 3, RST 78, MCLK3 GPIO 67, VANA L7I, VDIG L2I, VIO L5I)
  - Macro 5 MP: Samsung `S5K5E9` (CCI 1 M0, CSIPHY 2, RST 77, MCLK2 GPIO 66, VANA L4I, VDIG L2I, VIO L5I)
- Sensors (SSC/ADSP): `icm4x6xx` accel/gyro, `ak0991x` mag, `ams_tcs3701_new` ALS, Xiaomi proximity
- Fingerprint: Side capacitive `FPC1020` (IRQ 34, RST 43, VDD L3C 3.3V) — note: Apple Touch ID requires Apple Secure Enclave hardware
