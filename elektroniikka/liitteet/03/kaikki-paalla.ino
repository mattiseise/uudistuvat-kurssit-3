const int PUNAINEN = 8;
const int KELTAINEN = 9;
const int VIHREA = 10;

void setup() {
  pinMode(PUNAINEN, OUTPUT);
  pinMode(KELTAINEN, OUTPUT);
  pinMode(VIHREA, OUTPUT);
  digitalWrite(PUNAINEN, HIGH);   // kaikki kolme palavat
  digitalWrite(KELTAINEN, HIGH);
  digitalWrite(VIHREA, HIGH);
}

void loop() {
  // tyhjä: mikään ei muutu mittauksen aikana
}
