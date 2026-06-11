/*
 * Copyright (C) 2026  Nima Fanniasl
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation; version 3.
 *
 * tunlbox is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <http://www.gnu.org/licenses/>.
 */

import QtQuick 2.7
import Lomiri.Components 1.3
//import QtQuick.Controls 2.2
import QtQuick.Layouts 1.3
import Qt.labs.settings 1.0
import Qt.labs.platform 1.0
import Lomiri.Components.Popups 1.3

import io.thp.pyotherside 1.4

MainView {
    id: root
    objectName: 'mainView'
    applicationName: 'com.smartnima.tunlbox'
    automaticOrientation: true

    width: units.gu(45)
    height: units.gu(75)

    property bool initialized: false
    property bool connected: false

    function startConnection() {
        python.call('main.activate', [], function(returnValue) {
                    if (returnValue === "started") {
                        connected = true
                    }
        })

        statusLabel.text = "Connected"
    }

    function stopConnection() {
        python.call('main.deactivate', [], function(returnValue) {
                    if (returnValue === "stopped") {
                        connected = false
                    }
        })

        statusLabel.text = "Disconnected"
    }

    function testConnection() {
        statusLabel.text = "Testing..."
        python.call('main.test_connection', [], function(returnValue) {
                    statusLabel.text = returnValue
        })
    }

    Component {
        id: passwordPopup
        Dialog {
            id: passwordDialog
            title: i18n.tr("Enter password")
            text: i18n.tr("Your password is required to launch the tunnel.")

            signal accepted(string password)

            TextField {
                id: passwordTextField
                echoMode: TextInput.Password
            }
            Button {
                text: i18n.tr("Authenticate")
                color: LomiriColors.green
                onClicked: {
                    python.call('main.system_manager.test_sudo',
                                [passwordTextField.text],
                                function(result){
                                    if(result) {
                                        passwordDialog.accepted(passwordTextField.text)
                                        passwordDialog.text = i18n.tr("Authenticated Succesfully")
                                        PopupUtils.close(passwordDialog)
                                    }
                                    else {
                                        console.log("Passwordcheck failed")
                                        passwordTextField.text = ""
                                        passwordDialog.text = "Wrong Password!"
                                    }
                                });
                }
            }
            // Button {
            //     text: i18n.tr("Cancel")
            //     onClicked: {
            //         passwordDialog.rejected();
            //         PopupUtils.close(passwordDialog)
            //     }
            // }
        }
    }

    Component {
        id: addConfigPopup
        Dialog {
            id: addConfigDialog
            title: i18n.tr("Add new config")
            // text: i18n.tr("Your password is required to launch the tunnel.")

            // signal accepted(string password)

            OptionSelector {
                id: protocolSelector
                text: i18n.tr("Protocol")
                model: [i18n.tr("HTTP"),
                        i18n.tr("SOCKS")]
            }

            TextField {
                id: nameField
                placeholderText: "Name"
            }

            TextField {
                id: serverField
                placeholderText: "Server"
            }

            TextField {
                id: portField
                placeholderText: "Port"
                echoMode: TextInput.Password
                inputMethodHints: Qt.ImhFormattedNumbersOnly
            }

            RowLayout {
                width: parent.width
                spacing: units.gu(1)

                Button {
                    text: i18n.tr("Add")
                    color: LomiriColors.green
                    Layout.fillWidth: true
                    onClicked: {
                        python.call('main.config_manager.add_simple_config', 
                        [nameField.text, protocolSelector.model[protocolSelector.selectedIndex], serverField.text, portField.text],
                        function(returnValue) {
                            console.log('main.config_manager.add_simple_config returned ' + returnValue);

                            configModel.clear()

                            var configs = returnValue.configs

                            for (var i = 0; i < configs.length ; i++) {
                                configModel.append(configs[i])
                            }
                            configList.currentIndex = returnValue.selected
                        })

                        PopupUtils.close(addConfigDialog)
                    }
                }
                Button {
                    text: i18n.tr("Cancel")
                    Layout.fillWidth: true
                    onClicked: {
                        PopupUtils.close(addConfigDialog)
                    }
                }
            }
        }
    }

    Page {
        anchors.fill: parent

        header: PageHeader {
            id: header
            title: i18n.tr('TunlBox')
            trailingActionBar.actions: [
                Action {
                    iconName: "add"
                    text: "Add"
                    onTriggered: {
                        PopupUtils.open(addConfigPopup)
                    }
                }
            ]
            // extension: Sections {
            //     anchors {
            //         left: parent.left
            //         leftMargin: units.gu(2)
            //         bottom: parent.bottom
            //     }
            //     model: ["one", "two", "three"]
            // }
        }


        LomiriListView {
            id: configList
            anchors {
                top: header.bottom
                left: parent.left
                right: parent.right
                bottom: bottomBar.top
            }

            model: ListModel {
                id: configModel
            }
            delegate: ListItem {
                height: units.gu(8)
                onClicked: {
                        python.call('main.config_manager.set_selected', 
                        [model.index],
                        function(returnValue) {
                            console.log('main.config_manager.set_selected returned ' + returnValue);
                            configList.currentIndex = model.index
                        })
                }

                leadingActions: ListItemActions {
                    actions: [
                        Action {
                            iconName: "delete"
                            onTriggered: {
                                python.call('main.config_manager.delete_config', 
                                [model.id],
                                function(returnValue) {
                                    console.log('main.config_manager.delete_config returned ' + returnValue);

                                    configModel.clear()

                                    var configs = returnValue.configs

                                    for (var i = 0; i < configs.length ; i++) {
                                        configModel.append(configs[i])
                                    }
                                    configList.currentIndex = returnValue.selected
                                })
                            }
                        }
                    ]
                }

                Column {
                    anchors {
                        left: parent.left
                        leftMargin: units.gu(2)
                        verticalCenter: parent.verticalCenter
                    }
                    spacing: units.gu(0.5)

                    Label {
                        text: model.name
                        font.bold: true
                        font.pixelSize: 35
                    }

                    Label {
                        text: model.address + ":" + model.port
                        color: theme.palette.normal.backgroundSecondaryText
                    }
                }

                Column {
                    anchors {
                        right: parent.right
                        rightMargin: units.gu(2)
                        verticalCenter: parent.verticalCenter
                    }
                    spacing: units.gu(0.5)

                    Label {
                        text: model.protocol
                        font.bold: true
                        font.pixelSize: 35
                    }

                    Label {
                        text: model.ping
                        color: model.ping === "-" ? "gray" : LomiriColors.green
                    }
                }
            }
        }

        Rectangle {
            id: bottomBar
            anchors {
                left: parent.left
                right: parent.right
                bottom: parent.bottom
            }
            height: units.gu(7)
            color: theme.palette.normal.background

            Rectangle {
                anchors {
                    top: parent.top
                    left: parent.left
                    right: parent.right
                }
                height: 1
                color: theme.palette.normal.base
            }

            MouseArea {
                anchors.fill: parent
                onClicked: testConnection()
            }

            Label {
                id: statusLabel
                text: "Disconnected"
                anchors {
                    left: parent.left
                    leftMargin: units.gu(2)
                    verticalCenter: parent.verticalCenter
                }
            }

            Button {
                // id: startButton
                text: connected ? "Stop" : "Start"
                color: initialized ? (connected ? LomiriColors.red : LomiriColors.green) : "gray"
                anchors {
                    right: parent.right
                    rightMargin: units.gu(2)
                    verticalCenter: parent.verticalCenter
                }

                onClicked: initialized ? (connected ? stopConnection() : startConnection()) : {}
            }
        }
    }

    Python {
        id: python

        Component.onCompleted: {
            addImportPath(Qt.resolvedUrl('../src/'));

            importModule('main', function() {
                console.log('module imported');
                python.call('main.initialize', [], function(returnValue) {
                    console.log('main.initialize returned ' + returnValue);

                    if (returnValue.success === true) {
                        initialized = true

                        var configs = returnValue.configs
                        for (var i = 0; i < configs.length ; i++) {
                            configModel.append(configs[i])
                        }
                        configList.currentIndex = returnValue.selected
                    }
                })
            });

            python.call('main.system_manager.test_sudo',
                        [""], // check with empty password
                        function(result) {
                            if(!result) {
                                var popup = PopupUtils.open(passwordPopup)
                                popup.accepted.connect(function(password) {                            
                                    python.call('main.system_manager.set_root_passwd', [password],
                                        function(result) {}
                                    );
                                });
                            }
                        });
        }

        onError: {
            console.log('python error: ' + traceback);
        }
    }
}