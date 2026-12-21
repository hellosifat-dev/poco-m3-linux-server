#!/bin/sh
# Copies the kernel's leds-qcom-flash.c to $2 and adds the PMI632 flash block: subtype 5, the
# registers of the PMI8998 (both are "flash LED v2" in the stock firmware), two channels.
set -e
cp "$1/drivers/leds/flash/leds-qcom-flash.c" "$2/leds-qcom-flash.c"
cd "$2"
sed -i 's/^#define FLASH_SUBTYPE_3CH_PMI8998_VAL\t0x03$/&\n#define FLASH_SUBTYPE_2CH_PMI632_VAL\t0x05/' leds-qcom-flash.c
sed -i 's/} else if (val == FLASH_SUBTYPE_3CH_PMI8998_VAL) {/} else if (val == FLASH_SUBTYPE_3CH_PMI8998_VAL || val == FLASH_SUBTYPE_2CH_PMI632_VAL) {/' leds-qcom-flash.c
sed -i '/val == FLASH_SUBTYPE_2CH_PMI632_VAL) {/{n;n;s/flash_data->max_channels = 3;/flash_data->max_channels = val == FLASH_SUBTYPE_2CH_PMI632_VAL ? 2 : 3;/}' leds-qcom-flash.c
grep -q "FLASH_SUBTYPE_2CH_PMI632_VAL ? 2 : 3" leds-qcom-flash.c
