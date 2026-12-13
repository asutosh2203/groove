pragma ComponentBehavior: Bound

import QtQuick
import "../../controlcenter/Tokens.js" as T

// The three presets side by side. `long` writes "5 min" where there is room, else the bare number.
Row {
    id: chips

    required property var base
    property bool long: false
    property real chipHeight: T.quickChipHeight
    // The minute-ticking now of the clock service: set, each chip says when it would end if tapped.
    property double endsFrom: 0

    spacing: T.deckSpacing

    Repeater {
        model: chips.base.presets

        delegate: Chip {
            required property int index
            required property int modelData

            objectName: "preset" + (index + 1)
            width: (chips.width - 2 * chips.spacing) / 3
            height: chips.chipHeight
            sub: chips.endsFrom > 0 ? chips.base.s.quickEnds(chips.base.atText(chips.endsFrom + modelData * 60000)) : ""
            text: chips.long ? chips.base.s.pomodoroDuration(modelData) : String(modelData)
            hint: chips.base.s.quickStart(chips.base.s.pomodoroDuration(modelData))
            reduceMotion: chips.base.reduceMotion
            onClicked: chips.base.start(modelData)
        }
    }
}
