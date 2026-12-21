// The Users page: who can log in, the user's git identity (the schema's "Users" page),
// and for admins adding someone (api.py's `people` and `checkPerson`, then the job
// service's `person` job)
import QtQuick
import QtQuick.Layouts
import Quickshell

ColumnLayout {
    id: page
    required property var view
    property var people: null
    property string error: ""
    readonly property bool ready: !!people || error !== ""
    property string problem: ""
    property bool existing: false  // users/<name>/ is set up already, from another computer
    property bool admin: false
    readonly property bool allowed: view.info.direct && view.info.canApply
    readonly property string name: nameField.text.trim()
    readonly property bool mismatch: !!passField.text && !!againField.text && passField.text !== againField.text
    readonly property bool addable: name !== "" && problem === "" && !mismatch && !!passField.text
                                    && passField.text === againField.text
    spacing: 6

    function load() {
        Backend.call("people", {}, reply => {
            if (!page)
                return  // the tab was left before the reply came
            if (reply.ok) {
                people = reply.data
                error = ""
            } else {
                error = reply.error
            }
        })
    }

    Component.onCompleted: load()

    //--- Checks the name once typing pauses; a reply for an older name is dropped
    Timer {
        id: checkTimer
        interval: 250
        onTriggered: {
            const asked = page.name
            if (!asked) {
                page.problem = ""
                page.existing = false
                return
            }
            Backend.call("checkPerson", { name: asked }, reply => {
                if (asked !== page.name)
                    return
                page.problem = reply.ok ? reply.data.problem : reply.error
                page.existing = reply.ok && reply.data.existing
            })
        }
    }

    function add() {
        if (view.pendingCount) {
            view.say("Apply or discard your changes first")
            return
        }
        if (Jobs.running) {
            view.say("Another job is running; wait for it to finish")
            return
        }
        const args = existing ? { name, password: passField.text }
            : { name, password: passField.text, admin, gitName: gitNameField.text, gitEmail: gitEmailField.text }
        view.startJob("person", args)
        passField.text = againField.text = ""
    }

    Text {
        visible: page.error !== ""
        text: page.error
        color: Theme.error
        wrapMode: Text.Wrap
        Layout.fillWidth: true
        Layout.margins: 6
    }

    //--- Who's here
    RowGroup {
        visible: !!page.people
        title: "On This Computer"
        icon: "group"
        Repeater {
            model: page.people || []
            Rectangle {
                id: personRow
                required property var modelData
                Layout.fillWidth: true
                implicitHeight: personLayout.implicitHeight + 22
                radius: 14
                color: Theme.itemFill(false)
                RowLayout {
                    id: personLayout
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.leftMargin: 10
                    anchors.rightMargin: 12
                    spacing: 10
                    Badge { icon: "person" }
                    ColumnLayout {
                        spacing: 1
                        Layout.fillWidth: true
                        Text {
                            text: personRow.modelData.name
                            color: Theme.text
                            font.pixelSize: 16
                            font.weight: Font.DemiBold
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                        Text {
                            text: `users/${personRow.modelData.name}/settings.nix`
                            color: Theme.dim
                            font.pixelSize: 13
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                    }
                    Chip { tappable: false; visible: personRow.modelData.you; accent: true; text: "You" }
                    Chip { tappable: false; visible: personRow.modelData.owner; text: "Owns the config" }
                    Chip { tappable: false; visible: personRow.modelData.admin; text: "Admin" }
                }
            }
        }
    }

    //--- Commit As: the user's own settings, so anyone can change them
    Repeater {
        model: page.view.info.pages["people"] ? page.view.info.pages["people"].groups : []
        SettingGroup {
            required property var modelData
            settings: modelData.settings
            title: modelData.title
            info: modelData.description
            view: page.view
            pageGlyph: "person"
        }
    }

    //--- The shell's own User Accounts tab sets it through AccountsService. No
    //--- password change here: passwd leaves the login keyring on the old one
    ListRow {
        icon: "account_circle"
        title: "Profile Picture"
        info: "Your picture on the lock screen, the login screen and the Control Center."
        trailing: "open_in_new"
        Layout.fillWidth: true
        onClicked: Quickshell.execDetached(["dms", "ipc", "call", "settings", "openWith", "user_accounts"])
    }

    //--- Add a person
    RowGroup {
        title: "Add a Person"
        icon: "person"
        info: "Makes their settings file from the template, lets them log in here, and rebuilds. "
              + "They can change their apps afterwards from their own account."
        Text {
            visible: !page.allowed
            text: "Only an admin can add people."
            color: Theme.caution
            font.pixelSize: 14
            wrapMode: Text.Wrap
            Layout.fillWidth: true
            Layout.leftMargin: 6
        }
        Rectangle {
            visible: page.allowed
            Layout.fillWidth: true
            implicitHeight: form.implicitHeight + 24
            radius: 14
            color: Theme.itemFill(false)
            ColumnLayout {
                id: form
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 12
                spacing: 8
                Field {
                    id: nameField
                    placeholder: "Login name"
                    icon: "person"
                    border.width: input.activeFocus || page.problem !== "" ? 2 : 0
                    border.color: page.problem !== "" ? Theme.error : Theme.primary
                    onTextChanged: checkTimer.restart()
                }
                RowLayout {
                    Layout.fillWidth: true
                    opacity: page.existing ? 0.45 : 1
                    spacing: 10
                    Text {
                        text: "Admin"
                        color: Theme.text
                        font.pixelSize: 18
                        font.weight: Font.DemiBold
                        TitleTip { tip: "Can use sudo, rebuild and change this computer's settings" }
                    }
                    Item { Layout.fillWidth: true }
                    Toggle {
                        enabled: !page.existing
                        checked: page.admin
                        onToggled: on => page.admin = on
                    }
                }
                Field {
                    id: gitNameField
                    enabled: !page.existing
                    opacity: enabled ? 1 : 0.45
                    placeholder: "Name on git commits (optional)"
                }
                Field {
                    id: gitEmailField
                    enabled: !page.existing
                    opacity: enabled ? 1 : 0.45
                    placeholder: "Email on git commits (optional)"
                }
                Field {
                    id: passField
                    placeholder: "Password"
                    icon: "key"
                    input.echoMode: TextInput.Password
                }
                Field {
                    id: againField
                    placeholder: "Password again"
                    icon: "key"
                    input.echoMode: TextInput.Password
                    onAccepted: if (page.addable) page.add()
                }
                Text {
                    readonly property string message: page.problem !== "" ? page.problem
                        : page.mismatch ? "The passwords don't match."
                        : page.existing ? `users/${page.name}/ is already set up, from another computer. Adding them `
                                          + "here uses it as it is." : ""
                    visible: message !== ""
                    text: message
                    color: page.problem !== "" || page.mismatch ? Theme.error : Theme.dim
                    font.pixelSize: 13
                    wrapMode: Text.Wrap
                    Layout.fillWidth: true
                }
                Pill {
                    Layout.alignment: Qt.AlignRight
                    enabled: page.addable
                    text: "Add and Rebuild"
                    onClicked: page.add()
                }
            }
        }
    }
}
