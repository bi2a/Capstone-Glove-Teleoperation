# Robotic-Hand-Capstone-Project
# Sensor Glove Teleoperation for the SO-ARM100 Robot Arm

Capstone project: a wearable glove that captures arm and hand motion to teleoperate a simulated robot arm in MATLAB and, later, a physical follower arm with a camera.

> **Status:** work in progress. The initial code has not yet been validated on hardware.

## Objectives

1. Capture arm, wrist and finger motion with low-cost wearable sensors.
2. Stream the data wirelessly from an ESP32 to a PC.
3. Control an SO-ARM100 simulation in MATLAB.
4. Teleoperate the physical follower arm.

## System Overview

```
3x BNO086 IMUs + 3x flex sensors -> ESP32 --(Wi-Fi, UDP)--> MATLAB -> Simulation -> Robot arm
```

## Hardware

- ESP32 development board
- 3x BNO086 IMU (upper arm, forearm, hand)
- 3x flex sensors (thumb, index, middle) with 10–47 kΩ resistors
- SO-ARM100 follower arm with camera

## Wiring

| Component | ESP32 pins | I2C address |
|---|---|---|
| Upper arm IMU | SDA 21, SCL 22 | 0x4B |
| Forearm IMU | SDA 25, SCL 26 | 0x4B |
| Hand IMU | SDA 25, SCL 26 | 0x4A |
| Flex: thumb, index, middle | GPIO 32, 34, 35 | n/a |

All sensors run at 3.3 V. Addresses assume SparkFun BNO086 breakouts, with the ADR jumper closed on the hand IMU only.

## Joint Mapping

| Human motion | Robot joint |
|---|---|
| Upper arm heading | `shoulder_pan` |
| Upper arm elevation | `shoulder_lift` |
| Elbow bend | `elbow_flex` |
| Wrist bend | `wrist_flex` |
| Forearm/wrist rotation | `wrist_roll` |
| Finger flexion | `gripper` |

## Software

| File | Description |
|---|---|
| `guante.ino` | ESP32 firmware: reads the sensors and sends UDP packets at 50 Hz |
| `tiny_bno085.h` | I2C driver for multiple IMUs, modified from [bno085-multi](https://github.com/molanocortes/bno085-multi) (MIT) |
| `receptor_guante.m` | MATLAB receiver: calibration and joint angle estimation |

Packet format (CSV): `time_ms, q1[w,x,y,z], q2[w,x,y,z], q3[w,x,y,z], flex_thumb, flex_index, flex_middle`

## Getting Started

1. Set your Wi-Fi name, password and PC IP address in `guante.ino`. **Do not commit real credentials.**
2. Check that the I2C addresses in `guante.ino` match the wiring table.
3. Upload the firmware to the ESP32.
4. Run `receptor_guante` in MATLAB.
5. Follow the calibration prompts: arm straight forward, palm down, hand open; then make a fist.

## Roadmap

- [ ] Read all sensors on a breadboard
- [ ] Calibration and wireless streaming to MATLAB
- [ ] Glove assembly and simulation control
- [ ] Physical robot teleoperation with speed limits
- [ ] Evaluation: angle error, latency and drift

## References

- B. Fang, D. Guo, F. Sun, H. Liu, Y. Wu, "A robotic hand-arm teleoperation system using human arm/hand with a novel data glove," IEEE ROBIO, 2015.
- B. Fang, F. Sun, H. Liu, D. Guo, "A novel data glove using inertial and magnetic sensors for motion capture and robotic arm-hand teleoperation," *Industrial Robot*, 44(2), 2017.
- [SO-ARM100 repository](https://github.com/TheRobotStudio/SO-ARM100)

## Team

- Bianca Garay: Glove hardware and calibration
- Tamara Id: Design, MATLAB
- Alma Segovia: MATLAB Sim
