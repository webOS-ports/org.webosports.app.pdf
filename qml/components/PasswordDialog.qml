/*
 * (c) 2026 Herman van Hazendonk <github.com@herrie.org>
 *
 * This program is free software: you can redistribute it and/or modify it
 * under the terms of the GNU General Public License version 3, as published
 * by the Free Software Foundation.
 *
 * This program is distributed in the hope that it will be useful, but
 * WITHOUT ANY WARRANTY; without even the implied warranties of
 * MERCHANTABILITY, SATISFACTORY QUALITY, or FITNESS FOR A PARTICULAR
 * PURPOSE.  See the GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License along
 * with this program.  If not, see <http://www.gnu.org/licenses/>.
 */

import QtQuick

import LunaNext.Common 0.1
import LuneOS.Components 1.0

/*
 * The password of a protected document, in the platform's dialog (as
 * PromptDialog: a line to type in, then the green key and Cancel). Kept
 * nowhere: asked each time.
 */
Dialog {
    id: dialog

    // Above the keyboard, and set out as a heading over its message: the
    // dialog's own title is smaller than the 12pt message under it.
    keepClearOfKeyboard: true
    visible: false
    titlePixelSize: FontUtils.sizeToPixels("18pt")
    messageAlignment: Text.AlignHCenter

    property string fileName
    // Asked again after a wrong one.
    property bool wrong: false

    signal passwordEntered(string password)
    signal rejected()

    function accept() {
        close();
        passwordEntered(field.typedText());
    }

    function reject() {
        close();
        rejected();
    }

    title: "Password"
    // Not "wrong password": the guidelines ask for no negative phrasing.
    message: wrong ? "Try the password for “" + fileName + "” again."
                   : "“" + fileName + "” is protected by a password."
    dialogWidth: Units.gu(30)
    dialogHeight: Units.gu(23.5)
    // The keys side by side: one row fewer.
    compactDialogHeight: Units.gu(20.5)
    readonly property real keyWidth: compact ? Units.gu(12.75) : Units.gu(26)

    onAboutToShow: {
        field.text = "";
        Qt.callLater(function() { field.textInput.forceActiveFocus(); });
    }

    // The line just over the keys, 2 units above them, at the top of a box
    // that holds it whole. It used to sit 2 units above the middle of a
    // 2-unit Row, mostly outside it: Qt 6.12 then gave a tap on the line (or
    // its Show) to the dialog behind, and the dialog, sized to its contents,
    // left too little room and the line covered the message.
    Item {
        width: field.width
        height: field.height + Units.gu(1.5)
        DialogLineInput {
            id: field
            objectName: "passwordField"
            anchors.verticalCenter: undefined
            anchors.top: parent.top
            echoMode: TextInput.Password
            // Show/Hide at its right, to check what was typed before Open;
            // masked again when the line is emptied or the dialog closes.
            revealable: true
            // A dot Prelude has (the default one is not in it, and nothing
            // showed), and no capitals or guesses in a password.
            passwordCharacter: "\u2022"
            inputMethodHints: Qt.ImhHiddenText | Qt.ImhSensitiveData | Qt.ImhNoPredictiveText
                              | Qt.ImhNoAutoUppercase | Qt.ImhPreferLowercase
            onAccepted: dialog.accept()
        }
    }
    // The keys one over the other, or, where the keyboard leaves too little
    // room, side by side: Cancel on the left, Open on the right, as the
    // guidelines place a confirmation's.
    Grid {
        columns: dialog.compact ? 2 : 1
        layoutDirection: dialog.compact ? Qt.RightToLeft : Qt.LeftToRight
        spacing: Units.gu(0.5)
        DialogButton {
            objectName: "passwordOpenButton"
            text: "Open"
            // The green of an accepting key (LuneOSButton.affirmativeColor).
            color: "#2aa100"
            fontcolor: "white"
            buttonWidth: dialog.keyWidth
            onClicked: dialog.accept()
        }
        DialogButton {
            objectName: "passwordCancelButton"
            text: "Cancel"
            color: "transparent"
            fontcolor: "#444444"
            buttonWidth: dialog.keyWidth
            onClicked: dialog.reject()
        }
    }
}
