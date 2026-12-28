# Tarkista-Lahtotilanne.ps1: onko kaikki valmiina ennen asennusta?
# Paluukoodi 0 = voi aloittaa, 1 = jotain puuttuu
param(
    [string]$Lista = 'C:\Automaatio\Data\koneet.txt',
    [string]$Paketti = 'C:\Automaatio\Data\7z2606-x64.msi'
)
. "$PSScriptRoot\Funktiot.ps1"

$puutteita = 0
Write-Loki 'ALKU lahtotilanteen tarkistus'

foreach ($polku in $Lista, $Paketti) {
    try {
        $tiedosto = Get-Item -Path $polku -ErrorAction Stop
        if ($tiedosto.Length -eq 0) { throw 'Tiedosto on tyhja.' }
        Write-Loki "Loytyi $polku, $($tiedosto.Length) tavua"
    }
    catch {
        $puutteita++
        Write-Loki "$($polku): $($_.Exception.Message)" -Taso VIRHE
    }
}

Write-Loki "LOPPU puutteita $puutteita"
if ($puutteita -gt 0) { exit 1 }
exit 0
