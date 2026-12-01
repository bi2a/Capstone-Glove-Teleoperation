# Wiring

| Component | ESP32 pins | I2C address |
|---|---|---|
| Upper arm IMU | SDA 21, SCL 22 | 0x4B |
| Forearm IMU | SDA 25, SCL 26 | 0x4B |
| Hand IMU | SDA 25, SCL 26 | 0x4A |
| Flex: thumb, index, middle | GPIO 32, 34, 35 | n/a |

## Notes

- All sensors run at 3.3 V with a common GND. Do not use 5 V.
- Addresses assume SparkFun BNO086 breakouts, with the ADR jumper closed on the hand IMU only.
- Leave the PS0 and PS1 jumpers open to use I2C.

## Flex Sensor Voltage Divider

`3V3 -> flex sensor -> GPIO -> 10–47 kΩ resistor -> GND`

Use one resistor per flex sensor.

