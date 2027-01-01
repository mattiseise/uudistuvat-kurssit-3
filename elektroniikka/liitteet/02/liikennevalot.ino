const int PUNAINEN = 8;
const int KELTAINEN = 9;
const int VIHREA = 10;

void setup() {
  pinMode(PUNAINEN, OUTPUT);
  pinMode(KELTAINEN, OUTPUT);
  pinMode(VIHREA, OUTPUT);
}

// Oma käsky: kertoo jokaisen valon tilan ja ajan
void nayta(int punainen, int keltainen, int vihrea, int aika) {
  digitalWrite(PUNAINEN, punainen);
  digitalWrite(KELTAINEN, keltainen);
  digitalWrite(VIHREA, vihrea);
  delay(aika);
}

void loop() {
  nayta(HIGH, LOW, LOW, 4000);   // punainen
  nayta(HIGH, HIGH, LOW, 1000);  // punainen ja keltainen
  nayta(LOW, LOW, HIGH, 4000);   // vihreä
  nayta(LOW, HIGH, LOW, 2000);   // keltainen
}
