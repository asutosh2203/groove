pragma ComponentBehavior: Bound

// Quick Timer 1x1 (D-80): the presets, or the timer once one is tapped.
QuickBase {
    id: view

    QuickFace {
        anchors.fill: parent
        base: view
        withChips: true
    }
}
