pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.settings.ui

ColumnLayout {
    spacing: 14

    SectionCard {
        title: "Screen Recording"
        icon: "screen_record"

        SettingText { icon: "folder"; label: "Recording folder"; placeholder: "~/Videos/Recordings"; configKey: "tools.recordingFolder" }
        SettingSwitch { icon: "volume_up"; label: "Capture system audio"; configKey: "tools.recordingAudio"; defaultValue: true }
    }

    SectionCard {
        title: "Screenshots, OCR & Color Picker"
        icon: "screenshot_frame_2"

        SettingAction {
            icon: "content_cut"
            label: "Area Screenshot"
            buttonText: "Capture"
            onActivated: Quickshell.execDetached(["sh", "-c", "g=$(slurp) && [ -n \"$g\" ] && grim -g \"$g\" - | wl-copy"])
        }
        SettingAction {
            icon: "translate"
            label: "OCR Region to Clipboard"
            buttonText: "OCR"
            onActivated: Quickshell.execDetached(["sh", "-c", "g=$(slurp) && [ -n \"$g\" ] && grim -g \"$g\" - | tesseract stdin stdout 2>/dev/null | wl-copy"])
        }
        SettingAction {
            icon: "colorize"
            label: "Pick Screen Color"
            buttonText: "Pick"
            onActivated: Quickshell.execDetached(["hyprpicker", "-a"])
        }
    }
}
