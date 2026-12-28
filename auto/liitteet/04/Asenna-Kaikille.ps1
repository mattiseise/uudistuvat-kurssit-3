# Asenna-Kaikille.ps1: asentaa saman ohjelman listan koneille
param(
    [string]$Lista = 'C:\Automaatio\Data\koneet.txt',
    [string]$Paketti = 'C:\Automaatio\Data\7z2606-x64.msi',
    [string]$Nimi = '7-Zip*',
    [string]$Lokikansio = 'C:\Automaatio\Lokit'
)
. "$PSScriptRoot\Funktiot.ps1"
$loki = "$Lokikansio\automaatio.log"
$raportti = "$Lokikansio\asennusraportti.csv"

try {
    $koneet = @(Get-Konelista -Polku $Lista)
    if ($koneet.Count -eq 0) { throw 'Listassa ei ole yhtaan konetta.' }
    Get-Item -Path $Paketti -ErrorAction Stop | Out-Null
}
catch {
    Write-Loki "Ei voitu aloittaa: $($_.Exception.Message)" -Taso VIRHE -Loki $loki
    exit 1
}

Write-Loki "ALKU $($koneet.Count) konetta, $Paketti" -Loki $loki
$tulokset = foreach ($kone in $koneet) {
    $rivi = Install-Ohjelma -Kone $kone -Paketti $Paketti -Nimi $Nimi -Lokikansio $Lokikansio
    $taso = if ($rivi.Tulos -eq 'VIRHE') { 'VIRHE' } else { 'OK' }
    Write-Loki "$($rivi.Kone) $($rivi.Tulos) $($rivi.Selitys)" -Taso $taso -Loki $loki
    $rivi
}

$tulokset | Export-Csv -Path $raportti -Delimiter ';' -Encoding UTF8 -NoTypeInformation
$tulokset | Format-Table -AutoSize
$virheita = @($tulokset | Where-Object Tulos -eq 'VIRHE').Count
Write-Loki "LOPPU virheita $virheita" -Loki $loki
if ($virheita -gt 0) { exit 1 }
exit 0
