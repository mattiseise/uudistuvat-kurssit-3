// Servo saa virran omasta syötöstä. Yhteinen maa (GND).
#include <Servo.h>

const int NAPPI = 2;
const int MOOTTORI = 9;
const int KIINNI = 10;             // asteina
const int AUKI = 100;              // asteina
Servo portti;

void setup() {
  pinMode(NAPPI, INPUT_PULLUP);
  portti.write(KIINNI);            // aloituskulma ennen kuin moottori herää
  portti.attach(MOOTTORI);
}

void loop() {
  if (digitalRead(NAPPI) == LOW) {
    for (int kulma = KIINNI; kulma <= AUKI; kulma++) {
      portti.write(kulma);         // aukeaa aste kerrallaan
      delay(15);
    }
    delay(3000);                   // portti on auki 3 sekuntia
    for (int kulma = AUKI; kulma >= KIINNI; kulma--) {
      portti.write(kulma);         // sulkeutuu
      delay(15);
    }
    while (digitalRead(NAPPI) == LOW) {
      delay(10);                   // odota, että nappi vapautetaan
    }
    delay(30);
  }
}
