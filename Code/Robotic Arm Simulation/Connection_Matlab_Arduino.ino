void setup() {
  Serial.begin(115200);
}

void loop() {
  float t = millis() / 1000.0;
  float codo   = 65 * (1 - cos(2 * PI * 0.15 * t));   // 0 a 130 grados
  float roll   = 60 * sin(2 * PI * 0.1 * t);          // +-60 grados
  float muneca = 40 * sin(2 * PI * 0.4 * t);          // +-40 grados
  float dedos  = 0.5 * (1 - cos(2 * PI * 0.3 * t));   // 0 abierto, 1 cerrado
  Serial.printf("%.2f,%.2f,%.2f,%.3f\n", codo, roll, muneca, dedos);
  delay(20);
}
