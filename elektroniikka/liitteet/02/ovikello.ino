const int NAPPI = 2;
const int SUMMERI = 8;

void setup() {
  pinMode(NAPPI, INPUT_PULLUP);      // lukee nappia
  pinMode(SUMMERI, OUTPUT);
}

void loop() {
  if (digitalRead(NAPPI) == LOW) {   // nappi on painettu
    tone(SUMMERI, 659);              // korkea ääni
    delay(300);
    tone(SUMMERI, 523);              // matala ääni
    delay(500);
    noTone(SUMMERI);                 // hiljaa
    while (digitalRead(NAPPI) == LOW) {
      delay(10);                     // odota, että nappi vapautetaan
    }
    delay(30);
  }
}
