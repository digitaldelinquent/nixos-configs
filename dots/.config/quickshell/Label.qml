import QtQuick

// Text in the bar's font and colors; `small` and `section` cover the popups' other text styles.
Text {
    property bool small: false
    property bool section: false

    color: small || section ? Theme.subtext : Theme.text
    font.family: Theme.fontFamily
    font.pixelSize: small || section ? Theme.smallFontSize : Theme.fontSize
    font.letterSpacing: section ? 1 : 0
    font.capitalization: section ? Font.AllUppercase : Font.MixedCase
    elide: Text.ElideRight
}
