#ifndef DATAMODEL_H
#define DATAMODEL_H

#include <QObject>
#include <QVariantList>
#include <QTimer>
#include <QRandomGenerator>
#include <QDateTime>
#include <deque>
#include <utility> // For std::pair

class DataModel : public QObject
{
    Q_OBJECT

public:
    explicit DataModel(QObject *parent = nullptr);
    ~DataModel();

    Q_INVOKABLE void startSimulation();
    Q_INVOKABLE void stopSimulation();
    Q_INVOKABLE void setRefreshRate(int msec);
    Q_INVOKABLE void setMaxSignals(int maxSignals);
    Q_INVOKABLE void setTimeScale(int scale);

signals:
    // Updated signal to include timestamp
    void dataChanged(const QVariantList &data, qint64 timestamp);
    void timeScaleChanged(int scale);

private slots:
    void generateData();

private:
    QTimer *m_timer;
    int m_columns;
    int m_refreshRate;
    int m_maxSignals;
    int m_timeScale;

    // Changed to store timestamp and data pairs
    std::deque<std::pair<qint64, QVariantList>> m_signalBuffer;

    int convertTimeToSeconds(int minutes);
};

#endif // DATAMODEL_H
