#!/bin/bash

# Get serial number
cat /sys/bus/i2c/devices/1-0017/information

# Get BM1684 Core temprature
cat /sys/class/thermal/thermal_zone0/temp

# Get Core chip temprature
cat /sys/class/thermal/thermal_zone1/temp

# 读取功耗信息
sudo pmbus -d 0 -s 0x5c -i
