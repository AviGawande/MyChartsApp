import QtQuick
import QtCharts
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    width: 640
    height: 480
    visible: true
    color: "black"
    id: chartRect

    property int minYAxisValue: 0
    property int maxYAxisValue: 240
    property int minXAxisValue: 0
    property int maxXAxisValue: 360

    property int timeStep: 50
    // Define the different ranges
    property var ranges: [
        {min: 0, max: 15},
        {min: 0, max: 30},
        {min: 0, max: 60},
        {min: 0, max: 120},
        {min: 0, max: 240}
    ]
    // Function to format value as hours and minutes
    function formatToHoursMinutes(value) {
        var hours = Math.floor(value / 60)
        var minutes = Math.floor(value % 60)
        return hours + ":" + (minutes < 10 ? "0" + minutes : minutes)
    }

    // Variable to track the current range index
    property int currentRangeIndex: 0

    Rectangle {
        id: btnBar
        height: 50
        width: parent.width
        anchors.top: parent.top
        color: "black"

        Row{
            anchors.fill:parent
            spacing: 5
            Button {
                id: timeRange
                height: btnBar.height - 5
                width: 50

                Image {
                    id: resizeImage
                    width: 35
                    height: 35
                    anchors.centerIn: parent
                    z: 100
                    source: "qrc:/icons/resize.png"
                }

                background: Rectangle {
                    opacity: enabled ? 1 : 0.3
                    border.color: timeRange.down ? "#17a81a" : "#21be2b"
                    border.width: 1
                    radius: 2
                }

                // Click event
                onClicked: {
                    console.log("Button clicked")
                    // Cycle through the ranges sequentially
                    currentRangeIndex = (chartRect.currentRangeIndex + 1) % chartRect.ranges.length
                    // Update yAxis min and max based on the current range
                    yAxis.min = ranges[currentRangeIndex].min
                    yAxis.max = ranges[currentRangeIndex].max
                }
            }
            Button{
                id:courseUp
                height: btnBar.height-5

                width: 50
                Image {
                    id: courseImage
                    width: 35
                    height: 35
                    anchors.centerIn: parent
                    z: 100
                    source: "qrc:/icons/resize.png"
                }
                background: Rectangle {
                    opacity: enabled ? 1 : 0.3
                    border.color: timeRange.down ? "#17a81a" : "#21be2b"
                    border.width: 1
                    radius: 2
                }
            }
            Button{
                id:zoom
                height: btnBar.height-5

                width: 50
                Image {
                    id: zoomImage
                    width: 35
                    height: 35
                    anchors.centerIn: parent
                    z: 100
                    source: "qrc:/icons/reset.png"
                }
                background: Rectangle {
                    opacity: enabled ? 1 : 0.3
                    border.color: timeRange.down ? "#17a81a" : "#21be2b"
                    border.width: 1
                    radius: 2
                }
                // Click event
                onClicked: {
                    console.log("Reset Button clicked")
                    topAxis.min = 0;
                    topAxis.max= 360;
                    yAxis.min = 0;
                    yAxis.max = 240;
                }
            }
        }
    }

    Rectangle{
        id: rangeSliderRect
        width: parent.width
        height: 40
        anchors.top: btnBar.bottom
        anchors.right: parent.right
        anchors.left: parent.left
        anchors.leftMargin: 50
        anchors.rightMargin: 20
        color: "black"

        RangeSlider {
            id: rangeSlider
            from: 0
            to: 360
            first.value:0
            second.value: 360
            anchors{
                fill: parent
            }

            background: Rectangle {
                id:selectedRangeRect
                x: rangeSlider.leftPadding
                y: rangeSlider.topPadding + rangeSlider.availableHeight / 2 - height / 2
                implicitWidth: 200
                implicitHeight: 26
                width: rangeSlider.availableWidth
                height: implicitHeight
                radius: 2
                color: "#bdbebf"

                Rectangle {
                    x: rangeSlider.first.visualPosition * parent.width
                    width: rangeSlider.second.visualPosition * parent.width - x
                    height: parent.height
                    color: "#21be2b"
                    radius: 2

                    // Trying to slider the selected Range ###NOT WORKING###
                    MouseArea {
                        anchors.fill: parent
                        property real dx: 0
                        onPressed: dx = mouseX
                        onPositionChanged: {
                            var d = ((mouseX - dx) / rangeSlider.width) * Math.abs(rangeSlider.to - rangeSlider.from)
                            if ((d + rangeSlider.first.value) < rangeSlider.from) d = rangeSlider.from - rangeSlider.first.value
                            if ((d + rangeSlider.second.value) > rangeSlider.to) d = rangeSlider.to - rangeSlider.second.value
                            rangeSlider.first.value += d
                            rangeSlider.second.value += d
                            dx = mouseX
                        }
                    }

                }
            }

            first.handle: Rectangle {
                x: rangeSlider.leftPadding + rangeSlider.first.visualPosition * (rangeSlider.availableWidth - width)
                y: rangeSlider.topPadding + rangeSlider.availableHeight / 2 - height / 2
                implicitWidth: 15
                implicitHeight: 28
                radius: 3
                color: rangeSlider.first.pressed ? "#f0f0f0" : "#f6f6f6"
                border.color: "#bdbebf"
            }

            second.handle: Rectangle {
                x: rangeSlider.leftPadding + rangeSlider.second.visualPosition * (rangeSlider.availableWidth - width)
                y: rangeSlider.topPadding + rangeSlider.availableHeight / 2 - height / 2
                implicitWidth: 15
                implicitHeight: 28
                radius: 3
                color: rangeSlider.second.pressed ? "#f0f0f0" : "#f6f6f6"
                border.color: "#bdbebf"
            }

            first.onMoved:{ topAxis.min= first.value}
            second.onMoved:{ topAxis.max= second.value}
        }
    }

    Item {
        id: waterfall
        anchors.top: rangeSliderRect.bottom // Position Item just below the btnBar
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom // Extend Item to bottom of parent

        ChartView {
            id: chartView
            anchors.fill: parent


            Layout.fillWidth: true
            Layout.fillHeight: true
            antialiasing: true
            backgroundColor: "black"
            legend.visible: false
            margins { left: 0; right: 0; top: 0; bottom: 0 } // Example margins

            ToolTip {
                id: toolTip
                visible: false
            }

            Rectangle{
                id: tooltipRect
                width: labelName.width + 10
                height: labelName.height + 10
                border.color: "white"
                radius: 5
                color: "black"

                Text {
                    id: labelName
                    color: "white"
                    text: qsTr("ToolTip")
                    anchors.centerIn: parent
                    anchors.margins: 10 // Adds padding around the text
                    font.pointSize: 5
                }
                visible: false
            }

            ValueAxis {
                id: topAxis
                min: chartRect.minXAxisValue
                max: chartRect.maxXAxisValue
                color: "white"
                tickCount: 13
                gridVisible: false
                labelsColor: "white"
                labelFormat: "%d"
                minorTickCount:5
                minorGridVisible: false
                // visible:false
            }
            CategoryAxis {
                id: yAxis
                min: -10
                max: 240
                reverse: true
                labelsColor: "white"
                labelsPosition: CategoryAxis.AxisLabelsPositionOnValue
                gridVisible:false
                // Adding categories at specific points
                CategoryRange {
                    label: ""
                    endValue: -10
                }
                CategoryRange {
                    label: "000"
                    endValue: 0
                }
                CategoryRange {
                    label: "040"
                    endValue: 40
                }
                CategoryRange {
                    label: "080"
                    endValue: 80
                }
                CategoryRange {
                    label: "120"
                    endValue: 120
                }
                CategoryRange {
                    label: "160"
                    endValue: 160
                }
                CategoryRange {
                    label: "200"
                    endValue: 200
                }
                CategoryRange {
                    label: "240"
                    endValue: 240
                }
            }

            LineSeries {
                id: horizontalSeparation
                name: "horizontalSeparation"
                axisXTop: topAxis
                axisY: yAxis
                color: "white"
                width: 1
                XYPoint { x: 0; y: 0 }
                XYPoint { x: 360; y: 0}

            }
            LineSeries {
                id: verticalSeparation
                name: "verticalSeparation"
                axisXTop: topAxis
                axisY: yAxis
                color: "white"
                width: 1
                XYPoint { x: 360; y: 0 }
                XYPoint { x: 360; y: -25}
            }
            LineSeries {
                id: lineSeries1
                name: " System"
                axisXTop: topAxis
                axisY: yAxis
                color: "blue"
                width:2
                // Applying style to the line
                style: {
                    lineWidth: 3   // Set the width of the line
                    // dashOffset: 5      // Set the dash offset for dashed lines
                }
                XYPoint { x: 100; y: 0 }
                XYPoint { x: 100.1; y: 20.1 }
                XYPoint { x: 100.9; y: 30.3 }
                XYPoint { x: 100.1; y: 40.1 }
                XYPoint { x: 100.9; y: 40.9 }
                XYPoint { x: 100.4; y: 50.0 }
                XYPoint { x: 100.1; y: 50.3 }
                onClicked: console.log("onClicked: " + lineSeries1.name)
                onDoubleClicked: console.log("onDoubleClicked: " + lineSeries1.name);

                onHovered: function(point, state) {
                    labelName.text = lineSeries1.name+ "\nBearing: "+point.x.toFixed(2) + "\nTime: " + chartRect.formatToHoursMinutes(point.y)
                    tooltipRect.visible = state
                    let p = chartView.mapToPosition(point, lineSeries1)
                    tooltipRect.x = p.x
                    tooltipRect.y = p.y - tooltipRect.height
                    tooltip.visible = !state
                }
            }

            LineSeries {
                id: lineSeries2
                name: "Line"
                axisXTop: topAxis
                axisY: yAxis
                color: "green"
                width:2
                style: {
                    lineWidth: 3   // Set the width of the line
                }
                XYPoint { x: 180; y: 0 }
                XYPoint { x: 180.1; y: 20.1 }
                XYPoint { x: 180.9; y: 30.3 }
                XYPoint { x: 180.1; y: 40.1 }
                XYPoint { x: 180.9; y: 40.9 }
                XYPoint { x: 180.4; y: 50.0 }
                XYPoint { x: 180.1; y: 50.3 }
                XYPoint { x: 180; y: 60 }
                XYPoint { x: 180.1; y: 70.1 }
                XYPoint { x: 180.9; y: 80.3 }
                XYPoint { x: 180.1; y: 90.1 }
                XYPoint { x: 180.9; y: 140.9 }
                XYPoint { x: 180.4; y: 150.0 }
                XYPoint { x: 180.1; y: 150.3 }

                onClicked: console.log("onClicked: " + lineSeries2.name)
                onDoubleClicked: console.log("onDoubleClicked: " + lineSeries2.name);

                onHovered: function(point, state) {
                    labelName.text = lineSeries2.name+ "\nBearing: "+point.x.toFixed(2) + "\nTime: " + chartRect.formatToHoursMinutes(point.y)
                    tooltipRect.visible = state
                    let p = chartView.mapToPosition(point, lineSeries2)

                    tooltipRect.x = p.x
                    tooltipRect.y = p.y - tooltipRect.height
                    tooltip.visible = !state
                }
            }

            // Tooltip Text for showing data near the cursor
            Text {
                id: tooltip
                visible: false
                color: "white"
                font.pixelSize: 12
                anchors.horizontalCenterOffset: 10
                anchors.verticalCenterOffset: -10
                font.pointSize: 10 // Change this value to the desired pixel size
            }

            Rectangle {
                id: seriesLabel
                width: seriesLabelName.width + 10
                height: seriesLabelName.height + 10
                border.color: "white"
                radius: 5
                color: "black"
                z: parent.z + 1
                visible: true

                // Dynamically position based on mapToPosition
                x: {
                    let position = chartView.mapToPosition(Qt.point(100, 0), lineSeries1);
                    // Ensure it stays within the chart's plot area
                    Math.max(chartView.plotArea.x, Math.min(position.x, chartView.plotArea.x + chartView.plotArea.width - width)) - width/2;
                }
                y: {
                    let position = chartView.mapToPosition(Qt.point(100, 0), lineSeries1);
                    // Ensure it stays within the chart's plot area
                    Math.max(chartView.plotArea.y, Math.min(position.y, chartView.plotArea.y + chartView.plotArea.height - height)) - height/2 - 17;
                }

                Text {
                    id: seriesLabelName
                    color: "white"
                    text: qsTr("M001")
                    anchors.centerIn: parent
                    font.pointSize: 12 // Change this value to the desired pixel size
                    font.family: "Ubuntu"
                    font.weight: 500
                }
                MouseArea{
                    anchors.fill: parent
                    onClicked: {
                        console.log("clicked on the label")
                    }
                }
                Component.onCompleted: {
                    let mappedPosition = chartView.mapToPosition(Qt.point(100.9, 30.3), lineSeries1);
                    console.log("Mapped Position:", mappedPosition);
                }
            }

            /* tracking mouse tooltip */
            MouseArea {
                id: chartMouseArea
                anchors.fill: parent
                hoverEnabled: true

                property real plotLeft: chartView.plotArea.x
                property real plotRight: chartView.plotArea.x + chartView.plotArea.width
                property real plotTop: chartView.plotArea.y
                property real plotBottom: chartView.plotArea.y + chartView.plotArea.height

                // Minimum Y position to trigger the tooltip (below horizontalSeparation line)
                property real minY: 0  // This is the Y value for horizontalSeparation line (set to 0)

                onPositionChanged: {
                    console.log("Mouse position: " + mouseX + ", " + mouseY)

                    // Check if mouse is within plotArea and below horizontalSeparation
                    if (mouseX > plotLeft && mouseX < plotRight && mouseY > plotTop && mouseY < plotBottom) {
                        var chartX = topAxis.min + ((mouseX - plotLeft) / (plotRight - plotLeft)) * (topAxis.max - topAxis.min)
                        var chartY = yAxis.min + ((mouseY - plotTop) / (plotBottom - plotTop)) * (yAxis.max - yAxis.min)

                        // Only show the tooltip below the horizontalSeparation series (i.e., chartY > 0)
                        if (chartY > minY) {
                            tooltip.text = "Bearing: " + chartX.toFixed(1) + ", Time: " + chartRect.formatToHoursMinutes(chartY)
                            tooltip.x = mouseX + 10
                            tooltip.y = mouseY - 10
                            tooltip.visible = true
                        } else {
                            tooltip.visible = false
                        }
                    } else {
                        tooltip.visible = false
                    }
                }

                onExited: {
                    tooltip.visible = false
                }
            }


        }
        // Dummy Timer to update the values in lineseries
        Timer {
            interval: 1000
            repeat: true
            running: true
            onTriggered: {
                chartRect.timeStep += 1;
                var x =  100
                var y = chartRect.timeStep
                lineSeries1.append(x, y );
            }
        }
    }
}

