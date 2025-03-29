#include "datamodel.h"
#include <QDebug>
#include <cmath>

DataModel::DataModel(QObject *parent)
    : QObject(parent),
    m_timer(new QTimer(this)),
    m_columns(512),
    m_refreshRate(100),
    m_maxSignals(30),
    m_timeScale(15)
{
    connect(m_timer, &QTimer::timeout, this, &DataModel::generateData);
}

DataModel::~DataModel()
{
    m_timer->stop();
}

void DataModel::startSimulation()
{
    m_timer->start(m_refreshRate);
}

void DataModel::stopSimulation()
{
    m_timer->stop();
}

void DataModel::setRefreshRate(int msec)
{
    m_refreshRate = msec;
    if (m_timer->isActive()) {
        m_timer->setInterval(msec);
    }
}

void DataModel::setMaxSignals(int maxSignals)
{
    m_maxSignals = maxSignals;
}

void DataModel::setTimeScale(int scale)
{
    // Validate the scale
    if (scale == 15 || scale == 30 || scale == 60 || scale == 120) {
        m_timeScale = scale;
        emit timeScaleChanged(scale);
    }
}

int DataModel::convertTimeToSeconds(int minutes)
{
    // Mapping time scales to seconds
    switch(minutes) {
    case 15: return 15;
    case 30: return 30;
    case 60: return 60;
    case 120: return 120;
    default: return 15;
    }
}

void DataModel::generateData()
{
    qint64 currentTime = QDateTime::currentMSecsSinceEpoch();

    while (!m_signalBuffer.empty() && (currentTime - m_signalBuffer.front().first) > (m_timeScale * 1000)) {
        m_signalBuffer.pop_front();
    }

    // Generate a row of data
    QVariantList rowData;
    for (int i = 0; i < m_columns; ++i) {
        double value = 0.0;
        double baseFreq = 0.1 + 0.4 * QRandomGenerator::global()->generateDouble();
        double time = currentTime / 1000.0; // Current time in seconds
        value = 0.5 + 0.4 * sin(baseFreq * i + time);
        value += 0.1 * QRandomGenerator::global()->generateDouble() - 0.05;
        value = qBound(0.0, value, 1.0);
        rowData.append(value);
    }

    // Add the new data with its timestamp to the buffer
    m_signalBuffer.push_back(std::make_pair(currentTime, rowData));

    // Emit the signal with the new data and its timestamp
    emit dataChanged(rowData, currentTime);
}
