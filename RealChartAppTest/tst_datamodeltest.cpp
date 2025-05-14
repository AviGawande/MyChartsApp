// #include <QtTest>
// #include <QCoreApplication>

// // add necessary includes here

// class DataModelTest : public QObject
// {
//     Q_OBJECT

// public:
//     DataModelTest();
//     ~DataModelTest();

// private slots:
//     void test_case1();

// };

// DataModelTest::DataModelTest()
// {

// }

// DataModelTest::~DataModelTest()
// {

// }

// void DataModelTest::test_case1()
// {

// }

// QTEST_MAIN(DataModelTest)

// #include "tst_datamodeltest.moc"





#include <QtTest>
#include <QCoreApplication>
#include <QSignalSpy>
#include "../datamodel.h"  // adding path to datamodel.h

class DataModelTest : public QObject
{
    Q_OBJECT

private slots:
    void testGenerateData();
};

void DataModelTest::testGenerateData()
{
    // Create a DataModel instance
    DataModel model;

    // Set up a signal spy to capture emitted signals
    QSignalSpy spy(&model, &DataModel::dataChanged);
    // listen to dataChanged signal emitted by DataModel

    // Start the simulation to trigger data generation
    model.startSimulation();

    // Wait a bit to ensure data is generated
    QTest::qWait(200);

    // stop the simulation
    model.stopSimulation();

    // verify that at least one signal was emitted
    QVERIFY(spy.count() > 0);

    // get the latest data
    QList<QVariant> arguments = spy.takeLast(); // retrieve the last recorded  signal event
    QVariantList data = arguments.at(0).toList(); // converts QVariant to QVariantList
    qint64 timestamp = arguments.at(1).toLongLong();

    // verify data structure
    QCOMPARE(data.size(), 512);  // should match the number of m_columns

    // Verify data values are in range [0.0, 1.0]
    for (const QVariant &v : data) {
        double value = v.toDouble();
        QVERIFY(value >= 0.0 && value <= 1.0);
    }

    // Verify timestamp is recent
    qint64 currentTime = QDateTime::currentMSecsSinceEpoch();
    QVERIFY(timestamp <= currentTime && timestamp > currentTime - 1000);
}

QTEST_MAIN(DataModelTest)
#include "tst_datamodeltest.moc"
