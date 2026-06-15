#include <Arduino.h>

void setup() {
  Serial.begin(115200);
  delay(1000);

  Serial.println();
  Serial.println("ESP32 virtual elevator test boot");
  Serial.println("Environment setup and basic upload test");
}

void loop() {
  static unsigned long lastPrint = 0;
  const unsigned long now = millis();

  if (now - lastPrint >= 1000) {
    lastPrint = now;
    Serial.printf("System alive, uptime = %lu ms\n", now);
  }
}
