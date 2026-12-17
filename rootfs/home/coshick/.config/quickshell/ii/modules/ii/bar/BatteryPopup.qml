import qs.modules.common
import qs.modules.common.widgets
import qs.services
import QtQuick
import QtQuick.Layouts

StyledPopup {
    id: root
    
    ColumnLayout {
        id: columnLayout
        anchors.centerIn: parent
        spacing: 4

        // Header
        StyledPopupHeaderRow {
            icon: "battery_android_full"
            label: Translation.tr("Battery")
        }

        StyledPopupValueRow {
            visible: {
                let timeValue = Battery.isCharging ? Battery.timeToFull : Battery.timeToEmpty;
                let power = Battery.energyRate;
                let fullIdle = Battery.isPluggedIn && !Battery.isCharging && !Battery.bypassActive;
                return !(fullIdle || timeValue <= 0 || power <= 0.01);
            }
            icon: "schedule"
            label: Battery.isCharging ? Translation.tr("Time to full:") : Translation.tr("Time to empty:")
            value: {
                function formatTime(seconds) {
                    var h = Math.floor(seconds / 3600);
                    var m = Math.floor((seconds % 3600) / 60);
                    if (h > 0)
                        return `${h}h, ${m}m`;
                    else
                        return `${m}m`;
                }
                if (Battery.isCharging)
                    return formatTime(Battery.timeToFull);
                else
                    return formatTime(Battery.timeToEmpty);
            }
        }

        StyledPopupValueRow {
            visible: !(Battery.isPluggedIn && !Battery.isCharging && !Battery.bypassActive && Battery.energyRate == 0)
            icon: "bolt"
            label: {
                if (!Battery.isPluggedIn) {
                    return Translation.tr("Discharging:");
                } else if (Battery.bypassActive) {
                    return Translation.tr("Bypass (AC)");
                } else if (Battery.isCharging) {
                    return Translation.tr("Charging:");
                } else {
                    return Translation.tr("Fully charged");
                }
            }
            value: {
                if (Battery.isPluggedIn && !Battery.isCharging && !Battery.bypassActive) {
                    return "";
                } else if (Battery.bypassActive) {
                    return "";
                } else {
                    return `${Battery.energyRate.toFixed(2)}W`;
                }
            }
        }

        StyledPopupValueRow {
            icon: "heart_check"
            label: Translation.tr("Health:")
            value: `${(Battery.health).toFixed(1)}%`
        }
    }
}
