import QtQuick 2.15

Item {
    id: root

    property var model
    property int maxRows: 200
    property int maxColumns: 64
    property real yMin: 0.0
    property real yMax: 1.0
    property color lineColor: "#FFFFFF"
    property real lineWidth: 1.0
    property int lineSpacing: 16
    property int maxCustomSignals: 30

    property int timeScale: 15

    // Mapping of time scales
    property var timeScaleMapping: {
        15: 15,
        30: 30,
        60: 60,
        120: 120
    }

    property var customFrequencies: []

    function addCustomFrequency(frequency) {
        let freq = parseFloat(frequency);
        if (!isNaN(freq) && freq > 0 && freq < maxColumns) {
            let exists = customFrequencies.some(f => f.frequency === freq && f.endRowIndex === null);
            if (!exists) {
                if (customFrequencies.filter(f => f.endRowIndex === null).length >= maxCustomSignals) {
                    let oldestActiveSignal = customFrequencies.find(f => f.endRowIndex === null);
                    if (oldestActiveSignal) {
                        oldestActiveSignal.endRowIndex = canvas.currentRowIndex;
                    }
                }
                customFrequencies.push({
                    frequency: freq,
                    startRowIndex: canvas.currentRowIndex,
                    endRowIndex: null
                });
                canvas.requestPaint();
                return true;
            }
        }
        return false;
    }

    function stopCustomFrequency(frequency) {
        let freq = parseFloat(frequency);
        for (let i = 0; i < customFrequencies.length; i++) {
            if (customFrequencies[i].frequency === freq && customFrequencies[i].endRowIndex === null) {
                customFrequencies[i].endRowIndex = canvas.currentRowIndex;
                canvas.requestPaint();
                return true;
            }
        }
        return false;
    }

    function removeCustomFrequency(frequency) {
        let freq = parseFloat(frequency);
        for (let i = 0; i < customFrequencies.length; i++) {
            if (customFrequencies[i].frequency === freq) {
                customFrequencies.splice(i, 1);
                canvas.requestPaint();
                break;
            }
        }
    }

    function getActiveFrequencies() {
        let activeFreqs = [];
        for (let i = 0; i < customFrequencies.length; i++) {
            if (customFrequencies[i].endRowIndex === null) {
                activeFreqs.push(customFrequencies[i].frequency);
            }
        }
        return activeFreqs;
    }

    // Frequency axis label at the top
    Text {
        id: frequencyAxisLabel
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 10
        text: "Frequency (Hz)"
        color: "#FFFFFF"
        font.pixelSize: 14
        font.bold: true
    }

    Item {
        id: frequencyAxisTicks
        anchors.bottom: canvas.top
        anchors.bottomMargin: 5
        anchors.left: canvas.left
        anchors.right: canvas.right
        height: 20

        Repeater {
            model: 9  // 0 to 8 labels
            Text {
                x: index * (parent.width / 8)
                width: 50
                height: parent.height
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignBottom
                text: Math.round(index * (maxColumns / 8)) + " Hz"
                color: "#FFFFFF"
                font.pixelSize: 12
            }
        }
    }

    Canvas {
        id: canvas
        anchors.fill: parent
        anchors.margins: 50
        anchors.topMargin: 70

        property var dataRows: []  // Now stores objects with timestamp and data
        property int currentRowIndex: 0
        property var lastTimestamp: 0

        Component.onCompleted: {
            model.dataChanged.connect(onDataChanged);
        }

        function onDataChanged(rowData, timestamp) {
            // Add new data with its timestamp
            dataRows.unshift({ timestamp: timestamp, data: rowData });

            // Remove data older than the time scale
            let currentTime = timestamp;
            while (dataRows.length > 0 && (currentTime - dataRows[dataRows.length - 1].timestamp) > (timeScale * 1000)) {
                dataRows.pop();
            }

            // Keep the buffer within maxRows as a safety limit
            if (dataRows.length > maxRows) {
                dataRows.pop();
            }

            currentRowIndex++;
            lastTimestamp = timestamp;
            requestPaint();
        }

        onPaint: {
            var ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            ctx.fillStyle = "#000000";
            ctx.fillRect(0, 0, width, height);
            ctx.strokeStyle = "#FFFFFF";
            ctx.lineWidth = 2;
            ctx.strokeRect(0, 0, width, height);

            var cellWidth = width / maxColumns;
            var cellHeight = height / maxRows;

            var frequencyColors = [
                "#3498db", "#e67e22", "#e74c3c", "#9b59b6",
                "#2ecc71", "#f1c40f", "#1abc9c", "#FFFFFF"
            ];

            if (customFrequencies.length > 0) {
                for (var f = 0; f < customFrequencies.length; f++) {
                    var freqObj = customFrequencies[f];
                    var freqValue = freqObj.frequency;
                    var startRowIdx = freqObj.startRowIndex;
                    var endRowIdx = freqObj.endRowIndex;

                    var xPosition = (freqValue / maxColumns) * width;
                    if (xPosition < 0 || xPosition >= width) continue;

                    var colorIndex = f % frequencyColors.length;
                    ctx.strokeStyle = frequencyColors[colorIndex];
                    ctx.lineWidth = lineWidth * 1.5;

                    ctx.beginPath();

                    for (var rowIdx = 0; rowIdx < dataRows.length - 1; rowIdx++) {
                        if (currentRowIndex - rowIdx < startRowIdx) continue;
                        if (endRowIdx !== null && currentRowIndex - rowIdx > endRowIdx) continue;

                        var dataIndex = Math.min(Math.floor(freqValue), dataRows[rowIdx].data.length - 1);
                        if (dataIndex >= dataRows[rowIdx].data.length || dataIndex >= dataRows[rowIdx + 1].data.length) continue;

                        var curValue = dataRows[rowIdx].data[dataIndex];
                        var nxtValue = dataRows[rowIdx + 1].data[dataIndex];

                        var curXOffset = ((curValue - yMin) / (yMax - yMin) - 0.5) * cellWidth * 0.8;
                        var nxtXOffset = ((nxtValue - yMin) / (yMax - yMin) - 0.5) * cellWidth * 0.8;

                        ctx.moveTo(xPosition + curXOffset, rowIdx * cellHeight);
                        ctx.lineTo(xPosition + nxtXOffset, (rowIdx + 1) * cellHeight);
                    }
                    ctx.stroke();
                }
            }
        }
    }

    Text {
        id: timeAxisLabel
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        text: "Time (s)"
        color: "#FFFFFF"
        font.pixelSize: 14
        rotation: -90
        anchors.leftMargin: 5
        font.bold: true
        bottomPadding: 40
    }

    Item {
        id: timeAxisTicks
        anchors.right: canvas.left
        anchors.rightMargin: 5
        anchors.top: canvas.top
        anchors.bottom: canvas.bottom
        width: 40

        Repeater {
            model: 6
            Text {
                y: index * (parent.height / 5)
                width: parent.width
                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignVCenter
                text: {
                    var maxSeconds = timeScaleMapping[timeScale];
                    var labelValue = (index / 5) * maxSeconds;
                    return labelValue.toFixed(1);
                }
                color: "#FFFFFF"
                font.pixelSize: 12
            }
        }
    }

    function setTimeScale(scale) {
        if (timeScaleMapping.hasOwnProperty(scale)) {
            timeScale = scale;
            canvas.requestPaint();
        }
    }
}
