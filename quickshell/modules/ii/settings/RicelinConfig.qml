import QtQuick
import QtQuick.Layouts
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.ii.kit

/**
 * Ricelin Island surfaces live here. Pill bar behavior lives under Bar › Pill.
 */
ContentPage {
    id: root
    settingsPageIndex: 21
    settingsPageName: Translation.tr("Ricelin")

    SettingsCardSection {
        id: islandSurfacesSection
        expanded: true
        icon: "layers"
        title: Translation.tr("Island surfaces")

        SettingsGroup {
            SettingsTaskLoader {
                requested: islandSurfacesSection.expanded
                sourceComponent: Component {
                    RicelinIslandEditor {
                        width: parent?.width ?? implicitWidth
                    }
                }
            }
        }
    }
}
