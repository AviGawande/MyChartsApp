import QtQuick 2.15
import QtTest 1.0

TestCase {
    name: "WaterfallTest"


    Loader {
        id: chartLoader
        source: Qt.resolvedUrl("../WaterfallChart.qml")
    }

    function test_sanity() {
        compare(1 + 1, 2, "Basic sanity check")
        verify(true)
    }

    function initTestCase() {
        wait(500)
        // Give the loader time to load the component
        console.log("Starting WaterfallChart tests")
        if (chartLoader.status === Loader.Error) {
            console.log("Error message: " + chartLoader.sourceComponent.errorString())
        }
        compare(chartLoader.status, Loader.Ready, "Component should load successfully")
    }

    function cleanupTestCase() {
        console.log("All WaterfallChart tests completed")
    }

    function test_initialProperties() {
        let chart = chartLoader.item
        verify(chart !== null, "Chart should be instantiated")

        compare(chart.maxRows, 200, "Chart should have 200 max rows by default")
        compare(chart.maxColumns, 64, "Chart should have 64 max columns by default")
        compare(chart.yMin, 0.0, "Chart yMin should be 0.0 by default")
        compare(chart.yMax, 1.0, "Chart yMax should be 1.0 by default")
        compare(chart.timeScale, 15, "Chart timeScale should be 15 by default")
    }

    function test_customFrequencies() {
        let chart = chartLoader.item
        verify(chart !== null, "Chart should be instantiated")

        var success = chart.addCustomFrequency("20.5")
        verify(success, "Should successfully add custom frequency")

        var activeFreqs = chart.getActiveFrequencies()
        compare(activeFreqs.length, 1, "Should have 1 active frequency")
        compare(activeFreqs[0], 20.5, "Active frequency = 20.5")

        success = chart.stopCustomFrequency(20.5)
        verify(success, "Should successfully stop custom frequency")

        activeFreqs = chart.getActiveFrequencies()
        compare(activeFreqs.length, 0, "Should have 0 active frequencies after stopping")
    }

    function test_timeScaleSetting() {
        let chart = chartLoader.item
        verify(chart !== null, "Chart should be initialized")

        chart.setTimeScale(30)
        compare(chart.timeScale, 30, "Time scale should be updated to 30")

        chart.setTimeScale(60)
        compare(chart.timeScale, 60, "Time scale should be updated to 60")

        // setting default value
        chart.setTimeScale(15)
    }


}
