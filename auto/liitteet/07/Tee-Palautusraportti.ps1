# Tee-Palautusraportti.ps1
# Laskee viikon palautukset syittäin ja kerää epäselvät rivit erikseen.
param(
    [string]$Lista = 'C:\Automaatio\Data\palautukset.csv',
    [string]$Kansio = 'C:\Automaatio\Data'
)
$syyt = 'Väärä koko', 'Viallinen', 'Ei miellyttänyt'

function Test-Palautus {
    param($Rivi)
    if (-not $Rivi.Tilaus) { return 'tilausnumero puuttuu' }
    if ($Rivi.Syy -notin $syyt) { return "tuntematon syy: $($Rivi.Syy)" }
    if ([int]$Rivi.Maara -lt 1) { return 'määrä on alle 1' }
    return ''
}

# 1. Lue lista
$rivit = Import-Csv -Path $Lista -Delimiter ';' -Encoding UTF8

# 2. Tarkista jokainen rivi
$hyvat = @()
$selvitettavat = @()
foreach ($r in $rivit) {
    $vika = Test-Palautus -Rivi $r
    if ($vika) {
        $selvitettavat += [pscustomobject]@{ Tilaus = $r.Tilaus; Tuote = $r.Tuote; Vika = $vika }
    }
    else { $hyvat += $r }
}

# 3. Laske parit syittäin
$raportti = foreach ($syy in $syyt) {
    $parit = 0
    foreach ($r in $hyvat) {
        if ($r.Syy -eq $syy) { $parit += [int]$r.Maara }
    }
    [pscustomobject]@{ Syy = $syy; Pareja = $parit }
}

# 4. Poimi isot palautukset
$isot = @($hyvat | Where-Object { $_.Maara -gt 5 })

# 5. Tallenna ja kerro tulos
$raportti | Export-Csv -Path (Join-Path $Kansio 'raportti.csv') -Delimiter ';' -Encoding UTF8 -NoTypeInformation
$selvitettavat | Export-Csv -Path (Join-Path $Kansio 'selvitettavat.csv') -Delimiter ';' -Encoding UTF8 -NoTypeInformation
foreach ($rivi in $raportti) { "$($rivi.Syy): $($rivi.Pareja) paria" }
"Hyväksyttyjä rivejä: $($hyvat.Count)"
"Selvitettäviä rivejä: $($selvitettavat.Count)"
"Isoja palautuksia: $($isot.Count)"
exit 0
