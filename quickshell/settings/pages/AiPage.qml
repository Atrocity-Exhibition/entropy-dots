pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.settings.ui

ColumnLayout {
    spacing: 14

    SectionCard {
        title: "Providers & Models"
        icon: "neurology"

        SettingChoice {
            icon: "cloud"
            label: "AI Provider"
            configKey: "ai.provider"
            defaultValue: "openai"
            choices: ["openai", "anthropic", "gemini", "openrouter", "ollama"]
        }
        SettingText { icon: "psychology"; label: "Model ID"; placeholder: "gpt-4o / claude-sonnet-4-5 / gemini-2.5-pro"; configKey: "ai.model" }
        SettingText { icon: "link"; label: "Custom Endpoint URL (optional)"; placeholder: "http://localhost:11434/v1"; configKey: "ai.endpoint" }
    }

    SectionCard {
        title: "Assistant Behavior & Voice"
        icon: "auto_awesome"

        SettingText { icon: "edit_note"; label: "System Prompt"; placeholder: "Concise desktop assistant..."; configKey: "ai.systemPrompt" }
        SettingSlider { icon: "thermostat"; label: "Temperature"; configKey: "ai.temperature"; from: 0.0; to: 1.5; stepSize: 0.1; defaultValue: 0.7 }
        SettingSwitch { icon: "mic"; label: "Enable voice input"; configKey: "ai.voiceInput"; defaultValue: false }
    }
}
