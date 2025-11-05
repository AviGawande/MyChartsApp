import QtQuick
import QtCharts
import QtQuick.Controls
import QtQuick.Layouts
import com.example.ChartManager 1.0

Rectangle {
    width: 1000
    height: 850
    visible: true
    color: "black"
    id: chartRect

    // Create an instance of ChartManager
    ChartManager {
        id: chartManager
    }
    property int minXAxisValue: chartManager.minXAxisValue
    property int maxXAxisValue: chartManager.maxXAxisValue

    // Access and modify properties from C++
    property int minYAxisValue: chartManager.minYAxisValue
    property int maxYAxisValue: chartManager.maxYAxisValue
    property var ranges: chartManager.ranges
    property int timeStep: chartManager.timeStep


    // Range of the Top axis
    property int firstValue
    property int secondValue

    function updateYAxisLabels(currentRangeIndex) {
        // Update the min and max values of the yAxis based on the selected range
        yAxis.min = ranges[currentRangeIndex].min
        yAxis.max = ranges[currentRangeIndex].max

        var preLabels =  yAxis.categoriesLabels
        // prevLable = yAxis.categoriesLabels

        for(var i=0; i < preLabels.length; i++) { yAxis.remove(preLabels[i])}
        // Add the new labels based on the selected range
        var newLabels = ranges[currentRangeIndex].labels;
        for (var i = 0; i < newLabels.length; i++) {
            if (newLabels[i]) { // Only append non-empty labels
                yAxis.append(newLabels[i], parseInt(newLabels[i]));
            }
        }
        console.log("Updated Labels:", yAxis.categoriesLabels)
    }

    function updateSeriesLabelPosition() {
        // Example series data point (use actual series data)
        let seriesDataX = 100.9;  // X coordinate of the data point
        let seriesDataY = 30.3;   // Y coordinate of the data point

        // Map the data point (seriesDataX, seriesDataY) to pixel coordinates
        let mappedPosition = chartView.mapToPosition(Qt.point(seriesDataX, seriesDataY), lineSeries1);

        // Calculate the label's X position (centered around the mapped position)
        let labelX = Math.max(chartView.plotArea.x, Math.min(mappedPosition.x, chartView.plotArea.x + chartView.plotArea.width - seriesLabel.width)) - seriesLabel.width / 2;
        if (topAxis.min <= seriesDataX && seriesDataX <= topAxis.max ){
            seriesLabel.x = labelX;
            seriesLabel.visible = true;
        }
        else{
            seriesLabel.visible = false;
        }
    }

    function updateSeriesLabelPosition2() {
        // Example series data point (use actual series data)
        let seriesDataX = 180;  // X coordinate of the data point
        let seriesDataY = 0;   // Y coordinate of the data point

        // Map the data point (seriesDataX, seriesDataY) to pixel coordinates
        let mappedPosition = chartView.mapToPosition(Qt.point(seriesDataX, seriesDataY), lineSeries2);

        // Calculate the label's X position (centered around the mapped position)
        let labelX = Math.max(chartView.plotArea.x, Math.min(mappedPosition.x, chartView.plotArea.x + chartView.plotArea.width - seriesLabel2.width)) - seriesLabel2.width / 2;
        if (topAxis.min <= seriesDataX && seriesDataX <= topAxis.max ){
            seriesLabel2.x = labelX;
            seriesLabel2.visible = true;
        }
        else{
            seriesLabel2.visible = false;
        }
    }

    // Function to format value as hours and minutes
    function formatToHoursMinutes(value) {
        var hours = Math.floor(value / 60)
        var minutes = Math.floor(value % 60)
        return hours + ":" + (minutes < 10 ? "0" + minutes : minutes)
    }

    // Variable to track the current range index
    property int currentRangeIndex: 0
    property int currentAngle: 40
    Rectangle{
        id: btnBar
        height: 50
        width: parent.width
        anchors.top: parent.top
        color: "black"


            Row{
                anchors.fill:parent
                spacing: 5
                Button{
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

                    background: Rectangle{
                        opacity: enabled ? 1 : 0.3
                        border.color: timeRange.down ? "#17a81a" : "#21be2b"
                        border.width: 1
                        radius: 2
                    }

                    // Click event
                    onClicked: {
                        minorTickCount: 2
                        console.log("Button clicked")
                        // Cycle through the ranges sequentially
                        currentRangeIndex = (chartRect.currentRangeIndex + 1) % chartRect.ranges.length
                        // Update yAxis min and max based on the current range
                        // Update the labels based on the new range
                        chartRect.updateYAxisLabels(currentRangeIndex);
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
                        source: "qrc:/icons/zoom.png"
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
                        yAxis.min = -7;
                        yAxis.max = 240;
                    }
                }
            }

    }

    Rectangle{
        id: rangeSliderRect
        width: parent.width
        height: 200
        anchors.top: btnBar.bottom
        anchors.right: parent.right
        anchors.left: parent.left
        anchors.leftMargin: 50
        anchors.rightMargin: 20
        color: "black"

        RangeSliderWaterFall{
            id: rangeSlider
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

            Rectangle{
                id: tooltipRect
                width: labelName.width + 10
                height: labelName.height + 10
                border.color: "white"
                radius: 2
                color: "black"

                Text {
                    id: labelName
                    color: "white"
                    text: qsTr("ToolTip")
                    anchors.centerIn: parent
                    anchors.margins: 10 // Adds padding around the text
                    font.family: "Ubuntu"
                    font.pointSize: 7
                    font.weight: 500
                }
                visible: false
            }

            ValueAxis {
                id: topAxis
                // min: chartRect.minXAxisValue
                // max: chartRect.maxXAxisValue
                min: chartRect.firstValue
                max: chartRect.secondValue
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
                min: -7
                max: 240
                reverse: true
                labelsColor: "white"
                labelsPosition: CategoryAxis.AxisLabelsPositionOnValue
                minorTickCount: 2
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
                XYPoint { x: 360; y: -13}
            }

            LineSeries {
                id: lineSeries1
                name: "Own System"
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
            MouseTrackerTooltip{
                id: tooltip
            }

            TrackLabel{
                id: seriesLabel
                labelName: "OWN"
                x: {
                    let position = chartView.mapToPosition(Qt.point(100, 0), lineSeries1);
                    // Ensure it stays within the chart's plot area
                    Math.max(chartView.plotArea.x, Math.min(position.x, chartView.plotArea.x + chartView.plotArea.width - width)) - width/2;
                }
                y: {
                    let position = chartView.mapToPosition(Qt.point(100, 0), lineSeries1);
                    // Ensure it stays within the chart's plot area
                    Math.max(chartView.plotArea.y, Math.min(position.y, chartView.plotArea.y + chartView.plotArea.height - height)) - height/2 - 10;
                }
            }
            TrackLabel{
                id: seriesLabel2
                labelName: "MN220"
                x: {
                    let position = chartView.mapToPosition(Qt.point(180, 0), lineSeries2);
                    // Ensure it stays within the chart's plot area
                    Math.max(chartView.plotArea.x, Math.min(position.x, chartView.plotArea.x + chartView.plotArea.width - width)) - width/2;
                }
                y: {
                    let position = chartView.mapToPosition(Qt.point(180, 0), lineSeries2);
                    // Ensure it stays within the chart's plot area
                    Math.max(chartView.plotArea.y, Math.min(position.y, chartView.plotArea.y + chartView.plotArea.height - height)) - height/2 - 10;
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
                    // console.log("Mouse position: " + mouseX + ", " + mouseY)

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
