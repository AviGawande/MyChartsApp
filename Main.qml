import QtQuick 2.15
import QtQuick.Window 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Window {
    id: mainWindow
    width: 1024
    height: 768
    visible: true
    title: "Real-Time Chart App"
    color: "#121212"

    // Main layout
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 10
        spacing: 10

        // Header area
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 50
            color: "#1E1E1E"
            radius: 5

            Text {
                anchors.centerIn: parent
                text: "Real-Time Waterfall Chart"
                font.pixelSize: 20
                font.bold: true
                color: "#FFFFFF"
            }
        }

        // Main chart area
        Rectangle {
            id: chartContainer
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: "#1E1E1E"
            radius: 5

            WaterfallChart {
                id: waterfallChart
                anchors.fill: parent
                anchors.margins: 15
                model: dataModel
            }
        }

        // Controls area
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 60
            color: "#1E1E1E"
            radius: 5

            RowLayout {
                anchors.fill: parent
                anchors.margins: 10
                spacing: 20

                Button {
                    text: "Start"
                    onClicked: dataModel.startSimulation()
                }

                Button {
                    text: "Stop"
                    onClicked: dataModel.stopSimulation()
                }

                Item {
                    Layout.fillWidth: true
                }

                Button {
                    text: "Custom Frequency"
                    onClicked: customFrequencyDialog.open()
                }

                Text {
                    text: "Refresh Rate:"
                    color: "#FFFFFF"
                }

                ComboBox {
                    id: refreshRateCombo
                    model: ["50ms", "100ms", "200ms", "500ms"]
                    currentIndex: 1
                    onCurrentTextChanged: {
                        let rate = parseInt(currentText)
                        dataModel.setRefreshRate(rate)
                    }
                }

                // Time Scale Selector
                Text {
                    text: "Time Scale (s):"
                    color: "#FFFFFF"
                }

                ComboBox {
                    id: timeScaleCombo
                    model: ["15", "30", "60", "120"]
                    currentIndex: 0  // Default to 15 seconds
                    onCurrentTextChanged: {
                        let scale = parseInt(currentText)
                        dataModel.setTimeScale(scale)
                        waterfallChart.setTimeScale(scale)
                    }
                }
            }
        }
    }

    // Custom Frequency Dialog
    Dialog {
        id: customFrequencyDialog
        title: "Custom Frequency Signals"
        width: 450
        height: 500
        modal: true
        x: (parent.width - width) / 2
        y: (parent.height - height) / 2

        background: Rectangle {
            color: "#2C2C2C"
            radius: 5
        }

        header: Rectangle {
            height: 40
            color: "#1E1E1E"
            radius: 5

            Text {
                anchors.centerIn: parent
                text: "Custom Frequency Input"
                font.pixelSize: 16
                font.bold: true
                color: "#FFFFFF"
            }
        }

        contentItem: ColumnLayout {
            anchors.fill: parent
            anchors.margins: 10
            spacing: 10

            Text {
                text: "Add specific frequency signals to display (Hz):"
                color: "#FFFFFF"
                font.pixelSize: 14
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
            }

            // Input area for new frequency
            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                TextField {
                    id: frequencyInput
                    Layout.fillWidth: true
                    placeholderText: "Enter frequency in Hz (0-64)"
                    selectByMouse: true
                    color: "#333333"
                    validator: DoubleValidator {
                        bottom: 0
                        top: 64
                        decimals: 2  // Allow for more precise frequencies
                        notation: DoubleValidator.StandardNotation
                    }

                    background: Rectangle {
                        color: "#FFFFFF"
                        radius: 3
                    }
                }

                Button {
                    text: "Add"
                    onClicked: {
                        if (frequencyInput.text.trim() !== "") {
                            let success = waterfallChart.addCustomFrequency(frequencyInput.text.trim());
                            if (success) {
                                frequencyInput.text = "";
                                updateCustomFrequencyListModel();
                            }
                        }
                    }
                }
            }

            Text {
                text: "Active frequencies:"
                color: "#FFFFFF"
                font.pixelSize: 14
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                color: "#222222"
                radius: 3

                ScrollView {
                    anchors.fill: parent
                    anchors.margins: 5
                    clip: true

                    ListView {
                        id: customFrequencyList
                        anchors.fill: parent
                        model: []
                        delegate: Rectangle {
                            width: customFrequencyList.width
                            height: 40
                            color: index % 2 === 0 ? "#2A2A2A" : "#333333"

                            RowLayout {
                                anchors.fill: parent
                                anchors.margins: 5
                                spacing: 10

                                Rectangle {
                                    width: 12
                                    height: 12
                                    color: {
                                        var colors = ["#3498db", "#e67e22", "#e74c3c", "#9b59b6", "#2ecc71", "#f1c40f", "#1abc9c", "#FFFFFF"];
                                        return colors[index % colors.length];
                                    }
                                    radius: 6
                                }

                                Text {
                                    text: modelData.toFixed(2) + " Hz"
                                    color: "#FFFFFF"
                                    Layout.fillWidth: true
                                }

                                Button {
                                    text: "Stop"
                                    onClicked: {
                                        waterfallChart.stopCustomFrequency(modelData);
                                        updateCustomFrequencyListModel();
                                    }
                                }
                            }
                        }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Button {
                    text: "Clear All Frequencies"
                    Layout.fillWidth: true
                    onClicked: {
                        waterfallChart.clearCustomFrequencies();
                        updateCustomFrequencyListModel();
                    }
                }
            }
        }

        footer: Rectangle {
            height: 50
            color: "#1E1E1E"

            RowLayout {
                anchors.fill: parent
                anchors.margins: 10

                Item {
                    Layout.fillWidth: true
                }

                Button {
                    text: "Close"
                    onClicked: customFrequencyDialog.close()
                }
            }
        }

        onOpened: {
            updateCustomFrequencyListModel();
        }
    }

    // Function to update the custom frequency list model
    function updateCustomFrequencyListModel() {
        customFrequencyList.model = waterfallChart.getActiveFrequencies();
    }
}
