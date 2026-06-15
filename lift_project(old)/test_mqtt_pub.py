import paho.mqtt.client as mqtt
import json
import time

client = mqtt.Client()
client.connect("localhost", 1883, 60)

msg = {
    "request_id": "test_001",
    "action": "call_up",
    "hold_ms": 500
}

client.publish("elevator/cmd/call_up", json.dumps(msg))
print("✅ 發送成功")

client.disconnect()