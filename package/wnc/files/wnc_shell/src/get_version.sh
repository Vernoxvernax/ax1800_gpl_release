#!/bin/sh
major=$(uci get -q router.firmware.fw_version)
minor=$(uci get -q router.firmware.fw_build)
echo -n ${major}"."${minor}
