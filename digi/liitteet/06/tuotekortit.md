# Tuotekortit: kolme uutta myyntituotetta

Valitse yksi. Mitat ovat millimetrejä. Blenderissä syötät ne metreinä, eli 90 millimetriä on `0.09`. Tuotteita ei ole vielä tehty, joten tuotekuva on ainoa, minkä tilaaja näkee.

## Herkkupurkki

Samun leipomia keksejä varten, puinen kansi.

| Osa | Mitta |
|---|---|
| Purkin halkaisija | 90 |
| Purkin korkeus ilman kantta | 110 |
| Seinän paksuus | 4 |
| Kannen halkaisija | 94 |
| Kannen korkeus | 18 |

- Aloita: **Mesh > Cylinder**, Radius `0.045`, Depth `0.11` ja Location Z `0.055`. Kansi on toinen lieriö: Radius `0.047`, Depth `0.018` ja Location Z `0.119`.
- Ympäri kiertävä kuva: 2827 kertaa 1100 pikseliä.
- Sama työtapa kuin mukissa. Tämä on helpoin valinta, jos mukin tekeminen tuntui vaikealta.

## Ruokakuppi

Kissan kuppi, jonka vieras voi ostaa kotiin. Pohja on kapeampi kuin suu.

| Osa | Mitta |
|---|---|
| Suun halkaisija | 150 |
| Pohjan halkaisija | 130 |
| Korkeus | 50 |
| Seinän paksuus | 5 |

- Aloita: **Mesh > Cone**, Radius 1 `0.065`, Radius 2 `0.075`, Depth `0.049` ja Location Z `0.0245`. Poista yläpinta. Seinän paksuus nostaa vinon reunan yläosaa noin millimetrin, ja valmis korkeus on 50.
- Ympäri kiertävä kuva: 4398 kertaa 500 pikseliä.
- Kylki on vino, joten kuva venyy hieman suun puolella. Pidä kuvio pienenä.

## Lautanen

Kakkulautanen, jonka kuvio paljastuu, kun kakku on syöty.

| Osa | Mitta |
|---|---|
| Reunan halkaisija | 180 |
| Pohjan halkaisija | 120 |
| Korkeus | 20 |
| Paksuus | 4 |

- Aloita: **Mesh > Cone**, Radius 1 `0.06`, Radius 2 `0.09`, Depth `0.017` ja Location Z `0.0085`. Poista yläpinta. Paksuus nostaa vinon reunan yläosaa noin kolme millimetriä, ja valmis korkeus on 20.
- Pohjan kuva: 1200 kertaa 1200 pikseliä.
- Kuva ei kierrä reunaa vaan on litteällä pohjalla. Levitä pohja ylhäältä: **UV > Project from View (Bounds)**.

## Sama kaikille

- Kuviossa on kahvilan logo tai kissakuvio, jonka teit Illustratorissa.
- Kappaleen pohja on korkeudella 0.
- Värit otetaan [Asiakas-sivulta](../../asiakas.html).
- Mitoista saa poiketa, jos muutoskortti pyytää sitä.
