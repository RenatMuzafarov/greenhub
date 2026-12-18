"""Імітатор датчиків теплиці GreenHub.

Публікує показники в MQTT-брокер кожні N секунд:
    <prefix>/sensor/temperature    °C
    <prefix>/sensor/air_humidity   %
    <prefix>/sensor/soil_moisture  %
    <prefix>/sensor/light          клк

Запуск:
    pip install paho-mqtt
    python tools/sensor_publisher.py                 # нормальний режим
    python tools/sensor_publisher.py --alarm         # спека: 31-33 °C
"""

import argparse
import json
import random
import time

import paho.mqtt.client as mqtt

# Діапазони «типової» теплиці та межі, щоб значення не втікали.
SENSORS = {
    "temperature": (23.0, 15.0, 35.0, 0.4),
    "air_humidity": (66.0, 40.0, 90.0, 1.5),
    "soil_moisture": (52.0, 30.0, 70.0, 1.0),
    "light": (12.0, 2.0, 40.0, 0.8),
}


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--host", default="broker.hivemq.com")
    parser.add_argument("--port", type=int, default=1883)
    parser.add_argument("--prefix", default="greenhub/gh-7d2c")
    parser.add_argument("--interval", type=float, default=2.0)
    parser.add_argument("--alarm", action="store_true", help="перегрів")
    args = parser.parse_args()

    client = mqtt.Client(mqtt.CallbackAPIVersion.VERSION2)
    client.connect(args.host, args.port, keepalive=30)
    client.loop_start()

    values = {name: start for name, (start, *_rest) in SENSORS.items()}
    if args.alarm:
        values["temperature"] = 32.0
    print(f"Публікую в {args.host}:{args.port} / {args.prefix}/sensor/#")
    try:
        while True:
            for name, (_, low, high, step) in SENSORS.items():
                values[name] += random.uniform(-step, step)
                values[name] = max(low, min(high, values[name]))
                payload = json.dumps({"value": round(values[name], 1)})
                client.publish(f"{args.prefix}/sensor/{name}", payload, qos=1)
            print(
                " | ".join(f"{k}={v:.1f}" for k, v in values.items()),
                flush=True,
            )
            time.sleep(args.interval)
    except KeyboardInterrupt:
        pass
    finally:
        client.loop_stop()
        client.disconnect()


if __name__ == "__main__":
    main()
