const int ANTURI = A0;
const int LEDI = 9;
const int SYTYTYS = 400;           // alle tämän valo syttyy
const int SAMMUTUS = 500;          // yli tämän valo sammuu

void setup() {
  pinMode(LEDI, OUTPUT);
  Serial.begin(9600);
}

void loop() {
  int valo = analogRead(ANTURI);
  Serial.println(valo);

  if (valo < SYTYTYS) {
    digitalWrite(LEDI, HIGH);
  }
  if (valo > SAMMUTUS) {
    digitalWrite(LEDI, LOW);
  }
  delay(100);
}
