const int ANTURI = A0;             // yövalosta
const int SUMMERI = 8;             // ovikellosta
const int RAJA = 300;

void setup() {
  pinMode(SUMMERI, OUTPUT);
  Serial.begin(9600);
}

void loop() {
  int valo = analogRead(ANTURI);
  Serial.println(valo);

  if (valo > RAJA) {               // kaappi on auki, valoa pääsee sisään
    tone(SUMMERI, 880);
    delay(200);
    noTone(SUMMERI);
    delay(200);
  }
  delay(100);
}
