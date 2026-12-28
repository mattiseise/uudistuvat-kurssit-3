# Tarkista-Henkilosto.ps1
# Tarkistaa listan rivit. Ei muuta mitaan toimialueessa.
param(
    [string]$Lista = 'C:\Automaatio\Data\henkilosto-raaka.csv',
    [string]$Raportti = 'C:\Automaatio\Data\tarkistus.csv'
)
$sallitut = 'Toimisto', 'Varasto', 'Asiakaspalvelu'
$rivit = @(Import-Csv -Path $Lista -Delimiter ';' -Encoding UTF8)

# Nimet, jotka ovat listassa useammin kuin kerran
$kahdesti = @($rivit | Group-Object Etunimi, Sukunimi | Where-Object { $_.Count -gt 1 }).Name

$rivinumero = 1
$tulokset = foreach ($rivi in $rivit) {
    $rivinumero++
    $syyt = @()

    # Saanto 1: etunimi puuttuu
    if (([string]$rivi.Etunimi).Trim() -eq '') { $syyt += 'etunimi puuttuu' }

    # Saanto 2: ryhma on sallittujen listassa
    if (([string]$rivi.Ryhma).Trim() -notin $sallitut) { $syyt += "ryhmaa '$($rivi.Ryhma)' ei ole" }

    # Lisaa tahan omat saantosi

    [pscustomobject]@{
        Rivi = $rivinumero
        Nimi = "$($rivi.Etunimi) $($rivi.Sukunimi)"
        Syyt = $syyt -join ', '
    }
}
$hylatyt = @($tulokset | Where-Object { $_.Syyt -ne '' })
$tulokset | Export-Csv -Path $Raportti -Delimiter ';' -Encoding UTF8 -NoTypeInformation
$hylatyt | Format-Table -AutoSize
"Riveja $($rivit.Count), hylattyja $($hylatyt.Count), kunnossa $($rivit.Count - $hylatyt.Count)"
