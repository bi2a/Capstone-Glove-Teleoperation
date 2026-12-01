# Hardware

Glove build files: wiring, photos and 3D-printed mounts.

> **Status:** waiting for components.

## Components

| Qty | Part | Use |
|---|---|---|
| 1 | ESP32 development board | Reads the sensors and sends the data |
| 3 | BNO086 IMU | Upper arm, forearm and hand orientation |
| 3 | Flex sensor | Thumb, index and middle finger bending |
| 3 | Resistor, 10–47 kΩ | Flex sensor voltage dividers |

## Wiring

See [docs/wiring.md](../docs/wiring.md).

Flex voltage divider: `3V3 -> flex sensor -> GPIO -> resistor -> GND`

## IMU Mounting

Mount each IMU with X pointing toward the fingers and Z pointing up (palm down).

## Robot Arm

The arm parts and bill of materials come from [TheRobotStudio/SO-ARM100](https://github.com/TheRobotStudio/SO-ARM100) (Apache-2.0).
