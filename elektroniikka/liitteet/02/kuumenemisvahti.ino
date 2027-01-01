const int ANTURI = A0;
const int SUMMERI = 8;
const int LEDI = 9;
const float RAJA = 27.0;           // vaihda tähän oma raja

void setup() {
  pinMode(SUMMERI, OUTPUT);
  pinMode(LEDI, OUTPUT);
  Serial.begin(9600);
}

void loop() {
  int arvo = analogRead(ANTURI);
  float jannite = arvo * 5.0 / 1024;       // voltteina
  float asteet = (jannite - 0.5) * 100;    // celsiusasteina
  Serial.println(asteet);

  if (asteet > RAJA) {
    digitalWrite(LEDI, HIGH);
    tone(SUMMERI, 880);
  } else {
    digitalWrite(LEDI, LOW);
    noTone(SUMMERI);
  }
  delay(500);
}
