# Robot

Code for controlling the SO-ARM100 follower arm and camera.

> **Status:** not started.

## Based on

- [SO-ARM100](https://github.com/TheRobotStudio/SO-ARM100) by TheRobotStudio (Apache-2.0): arm design, assembly and simulation models
- [SO100 URDF](https://github.com/TheRobotStudio/SO-ARM100/tree/main/Simulation/SO100): model for the simulation
- [LeRobot SO-101 guide](https://huggingface.co/docs/lerobot/so101): motor setup and calibration (written for the SO-101)

## Planned Work

- [ ] Assemble the follower arm and set up the motors
- [ ] Receive joint angles from MATLAB
- [ ] Map glove angles to the robot's zero positions and directions
- [ ] Enforce joint and speed limits
- [ ] Add an emergency stop
- [ ] Stream the camera feed

## Joints

`shoulder_pan`, `shoulder_lift`, `elbow_flex`, `wrist_flex`, `wrist_roll`, `gripper`
