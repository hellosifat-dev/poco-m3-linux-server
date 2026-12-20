// SPDX-License-Identifier: GPL-2.0-only
/*
 * Switch battery charging on and off on the PMI632 (SMB5 charger block).
 * With charging off and USB connected the phone runs from USB and the battery rests.
 * Register names follow Qualcomm's downstream smb5-reg.h.
 */
#include <linux/mod_devicetable.h>
#include <linux/module.h>
#include <linux/platform_device.h>
#include <linux/regmap.h>
#include <linux/sysfs.h>

#define CHGR_STATUS_1		0x1006
#define CHARGING_ENABLE_CMD	0x1042
#define CHARGING_ENABLE_BIT	BIT(0)
#define USBIN_INT_RT_STS	0x1310

static ssize_t charging_enabled_show(struct device *dev, struct device_attribute *attr, char *buf)
{
	unsigned int val;
	int ret = regmap_read(dev_get_drvdata(dev), CHARGING_ENABLE_CMD, &val);

	return ret ? ret : sysfs_emit(buf, "%u\n", val & CHARGING_ENABLE_BIT);
}

static ssize_t charging_enabled_store(struct device *dev, struct device_attribute *attr,
				      const char *buf, size_t count)
{
	bool on;
	int ret = kstrtobool(buf, &on);

	if (!ret)
		ret = regmap_update_bits(dev_get_drvdata(dev), CHARGING_ENABLE_CMD,
					 CHARGING_ENABLE_BIT, on ? CHARGING_ENABLE_BIT : 0);
	return ret ? ret : count;
}
static DEVICE_ATTR_RW(charging_enabled);

static ssize_t charger_status_show(struct device *dev, struct device_attribute *attr, char *buf)
{
	unsigned int chg, usb;
	int ret = regmap_read(dev_get_drvdata(dev), CHGR_STATUS_1, &chg);

	if (!ret)
		ret = regmap_read(dev_get_drvdata(dev), USBIN_INT_RT_STS, &usb);
	return ret ? ret : sysfs_emit(buf, "charger 0x%02x usbin 0x%02x\n", chg, usb);
}
static DEVICE_ATTR_RO(charger_status);

static struct attribute *pmi632_charge_attrs[] = {
	&dev_attr_charging_enabled.attr,
	&dev_attr_charger_status.attr,
	NULL
};
ATTRIBUTE_GROUPS(pmi632_charge);

static int pmi632_charge_probe(struct platform_device *pdev)
{
	struct regmap *map = dev_get_regmap(pdev->dev.parent, NULL);

	if (!map)
		return -ENODEV;
	platform_set_drvdata(pdev, map);
	return 0;
}

/* Never leave the phone unable to charge. */
static void pmi632_charge_enable(struct platform_device *pdev)
{
	regmap_update_bits(platform_get_drvdata(pdev), CHARGING_ENABLE_CMD,
			   CHARGING_ENABLE_BIT, CHARGING_ENABLE_BIT);
}

static const struct of_device_id pmi632_charge_match[] = {
	{ .compatible = "pocketlinux,pmi632-charge-limit" },
	{ }
};
MODULE_DEVICE_TABLE(of, pmi632_charge_match);

static struct platform_driver pmi632_charge_driver = {
	.probe = pmi632_charge_probe,
	.remove = pmi632_charge_enable,
	.shutdown = pmi632_charge_enable,
	.driver = {
		.name = "pmi632-charge-limit",
		.of_match_table = pmi632_charge_match,
		.dev_groups = pmi632_charge_groups,
	},
};
module_platform_driver(pmi632_charge_driver);

MODULE_DESCRIPTION("PMI632 battery charging switch");
MODULE_LICENSE("GPL");
