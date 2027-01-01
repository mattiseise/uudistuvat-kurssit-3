const int ANTURI = A0;
const int LEDI = 9;
const int RAJA = 400;              // vaihda tähän oma raja

void setup() {
  pinMode(LEDI, OUTPUT);
  Serial.begin(9600);
}

void loop() {
  int valo = analogRead(ANTURI);
  Serial.println(valo);

  if (valo < RAJA) {               // on pimeää
    digitalWrite(LEDI, HIGH);
  } else {                         // on valoisaa
    digitalWrite(LEDI, LOW);
  }
  delay(100);
}
