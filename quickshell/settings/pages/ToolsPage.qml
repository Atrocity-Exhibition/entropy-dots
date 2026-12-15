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
        SettingSlider { icon: "speed"; label: "Recording FPS"; configKey: "tools.recordingFps"; from: 24; to: 120; stepSize: 6; unit: " fps"; defaultValue: 60 }
        SettingSwitch { icon: "volume_up"; label: "Capture system audio"; configKey: "tools.recordingAudio"; defaultValue: true }
        SettingSwitch { icon: "mic"; label: "Capture microphone"; configKey: "tools.recordingMic"; defaultValue: false }
        SettingSwitch { icon: "forum"; label: "Compress recordings for Discord"; configKey: "tools.discordCompression"; defaultValue: false }
    }

    SectionCard {
        title: "Screenshots, OCR & Color Picker"
        icon: "screenshot_frame_2"

        SettingText { icon: "folder"; label: "Screenshot folder"; placeholder: "~/Pictures/Screenshots"; configKey: "tools.screenshotFolder" }
        SettingText { icon: "translate"; label: "Tesseract OCR languages"; placeholder: "eng"; configKey: "tools.ocrLanguages" }
        SettingChoice { icon: "colorize"; label: "Color picker format"; configKey: "tools.colorFormat"; defaultValue: "hex"; choices: ["hex", "rgb", "hsl"] }
        SettingAction {
            icon: "content_cut"
            label: "Test Area Screenshot"
            buttonText: "Capture"
            onActivated: Quickshell.execDetached(["sh", "-c", "g=$(slurp) && [ -n \"$g\" ] && grim -g \"$g\" - | wl-copy"])
        }
        SettingAction {
            icon: "colorize"
            label: "Pick Screen Color"
            buttonText: "Pick"
            onActivated: Quickshell.execDetached(["hyprpicker", "-a"])
        }
    }
}
