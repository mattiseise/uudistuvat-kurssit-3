const int SAADIN = A0;
const int LEDI = 9;

void setup() {
  pinMode(LEDI, OUTPUT);
  Serial.begin(9600);              // avaa yhteyden tietokoneeseen
}

void loop() {
  int arvo = analogRead(SAADIN);   // 0 - 1023
  int kirkkaus = arvo / 4;         // 0 - 255
  analogWrite(LEDI, kirkkaus);
  Serial.println(arvo);            // näytä luku ruudulla
  delay(50);
}
