const int LEDI = 8;          // ledi on liittimessä 8

void setup() {
  pinMode(LEDI, OUTPUT);     // liitin antaa virtaa
}

void loop() {
  digitalWrite(LEDI, HIGH);  // valo päälle
  delay(1000);               // odota 1000 millisekuntia
  digitalWrite(LEDI, LOW);   // valo pois
  delay(1000);
}
