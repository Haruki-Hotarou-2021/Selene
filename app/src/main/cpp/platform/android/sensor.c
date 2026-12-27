/*
 * Selene Android sensor adapter.
 *
 * This implementation uses the Android NDK sensor APIs directly and does
 * not depend on legacy native-app or JNI helpers.
 */

#include <android/looper.h>
#include <android/sensor.h>

#include "raylib.h"

#include <stdbool.h>
#include <stddef.h>
#include <string.h>

enum {
    SELENE_SENSOR_ACCELEROMETER = 0,
    SELENE_SENSOR_GYROSCOPE = 1,
    SELENE_SENSOR_COUNT = 2
};

typedef struct SeleneSensorInputs {
    Vector3 accelerometer;
    Vector3 gyroscope;
} SeleneSensorInputs;

static struct {
    ASensorManager *manager;
    ASensorEventQueue *queue;
    const ASensor *sensors[SELENE_SENSOR_COUNT];
    SeleneSensorInputs inputs;
    bool initialized;
} g_sensors;

static const char *SeleneSensorName(int sensor)
{
    switch (sensor) {
        case SELENE_SENSOR_ACCELEROMETER: return "accelerometer";
        case SELENE_SENSOR_GYROSCOPE: return "gyroscope";
        default: return "unknown";
    }
}

static int SeleneSensorIndex(int sensor)
{
    return sensor >= 0 && sensor < SELENE_SENSOR_COUNT;
}

static int SeleneSensorEventCallback(int fd, int events, void *data)
{
    (void)fd;
    (void)events;
    (void)data;

    if (g_sensors.queue == NULL) return 1;

    ASensorEvent event;
    while (ASensorEventQueue_getEvents(g_sensors.queue, &event, 1) > 0) {
        switch (event.type) {
            case ASENSOR_TYPE_ACCELEROMETER:
                g_sensors.inputs.accelerometer.x = event.acceleration.x;
                g_sensors.inputs.accelerometer.y = event.acceleration.y;
                g_sensors.inputs.accelerometer.z = event.acceleration.z;
                break;

            case ASENSOR_TYPE_GYROSCOPE:
                g_sensors.inputs.gyroscope.x = event.gyro.x;
                g_sensors.inputs.gyroscope.y = event.gyro.y;
                g_sensors.inputs.gyroscope.z = event.gyro.z;
                break;

            default:
                break;
        }
    }

    return 1;
}

/*
 * Selene Android sensor API.
 * The Sensor enum values are kept stable: accelerometer=0, gyroscope=1.
 */
void SeleneAndroidSensorsInitialize(void)
{
    if (g_sensors.initialized) return;

    memset(&g_sensors, 0, sizeof(g_sensors));

    g_sensors.manager = ASensorManager_getInstance();
    if (g_sensors.manager == NULL) {
        TraceLog(LOG_ERROR, "Android sensor manager is unavailable.");
        return;
    }

    ASensorList list = NULL;
    int count = ASensorManager_getSensorList(g_sensors.manager, &list);
    if (count < 0 || (count > 0 && list == NULL)) {
        TraceLog(LOG_ERROR, "Unable to enumerate Android sensors.");
        return;
    }

    for (int i = 0; i < count; ++i) {
        const ASensor *sensor = list[i];
        if (sensor == NULL) continue;

        int supported = 1;
        switch (ASensor_getType(sensor)) {
            case ASENSOR_TYPE_ACCELEROMETER:
                g_sensors.sensors[SELENE_SENSOR_ACCELEROMETER] = sensor;
                break;

            case ASENSOR_TYPE_GYROSCOPE:
                g_sensors.sensors[SELENE_SENSOR_GYROSCOPE] = sensor;
                break;

            default:
                supported = 0;
                break;
        }

        TraceLog(LOG_INFO,
            "Android sensor: %s | vendor: %s | supported: %s",
            ASensor_getName(sensor) ? ASensor_getName(sensor) : "unknown",
            ASensor_getVendor(sensor) ? ASensor_getVendor(sensor) : "unknown",
            supported ? "yes" : "no");
    }

    ALooper *looper = ALooper_forThread();
    if (looper == NULL) {
        looper = ALooper_prepare(ALOOPER_PREPARE_ALLOW_NON_CALLBACKS);
    }
    if (looper == NULL) {
        TraceLog(LOG_ERROR, "Unable to prepare Android sensor looper.");
        memset(&g_sensors, 0, sizeof(g_sensors));
        return;
    }

    g_sensors.queue = ASensorManager_createEventQueue(
        g_sensors.manager,
        looper,
        1,
        SeleneSensorEventCallback,
        NULL);

    if (g_sensors.queue == NULL) {
        TraceLog(LOG_ERROR, "Unable to create Android sensor event queue.");
        memset(&g_sensors, 0, sizeof(g_sensors));
        return;
    }

    g_sensors.initialized = true;
}

void SeleneAndroidSensorEnable(int sensor)
{
    if (!SeleneSensorIndex(sensor) || !g_sensors.initialized ||
        g_sensors.queue == NULL) {
        TraceLog(LOG_WARNING, "Cannot enable invalid or uninitialized sensor: %s",
            SeleneSensorName(sensor));
        return;
    }

    const ASensor *native_sensor = g_sensors.sensors[sensor];
    if (native_sensor == NULL) {
        TraceLog(LOG_WARNING, "Android sensor is not available: %s",
            SeleneSensorName(sensor));
        return;
    }

    if (ASensorEventQueue_enableSensor(g_sensors.queue, native_sensor) != 0) {
        TraceLog(LOG_ERROR, "Unable to enable Android sensor: %s",
            SeleneSensorName(sensor));
        return;
    }

    /*
     * A 60 Hz sampling period matches the normal rendering cadence while
     * keeping sensor delivery responsive. The NDK interprets this in us.
     */
    if (ASensor_getMinDelay(native_sensor) > 0) {
        int delay = ASensor_getMinDelay(native_sensor);
        if (delay < 16667) delay = 16667;
        (void)ASensorEventQueue_setEventRate(g_sensors.queue, native_sensor, delay);
    }
}

void SeleneAndroidSensorDisable(int sensor)
{
    if (!SeleneSensorIndex(sensor) || !g_sensors.initialized ||
        g_sensors.queue == NULL) {
        TraceLog(LOG_WARNING, "Cannot disable invalid or uninitialized sensor: %s",
            SeleneSensorName(sensor));
        return;
    }

    const ASensor *native_sensor = g_sensors.sensors[sensor];
    if (native_sensor == NULL) {
        TraceLog(LOG_WARNING, "Android sensor is not available: %s",
            SeleneSensorName(sensor));
        return;
    }

    if (ASensorEventQueue_disableSensor(g_sensors.queue, native_sensor) != 0) {
        TraceLog(LOG_ERROR, "Unable to disable Android sensor: %s",
            SeleneSensorName(sensor));
    }
}

bool SeleneAndroidSensorIsAvailable(int sensor)
{
    return SeleneSensorIndex(sensor) && g_sensors.initialized &&
        g_sensors.sensors[sensor] != NULL;
}

Vector3 SeleneAndroidGetAccelerometerAxis(void)
{
    return g_sensors.inputs.accelerometer;
}

Vector3 SeleneAndroidGetGyroscopeAxis(void)
{
    return g_sensors.inputs.gyroscope;
}
