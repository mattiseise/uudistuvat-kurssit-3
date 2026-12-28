# Laske-Yhteenveto.ps1: lukee asennusten tulokset ja kertoo, onnistuiko ilta
# VAROITUS: skriptissa on nelja virhetta. Etsi ne testeilla.
param([string]$Tulokset = 'C:\Automaatio\Data\testi1.csv')

$rivit = Import-Csv -Path $Tulokset -Delimiter ';' -Encoding UTF8
$onnistui = 0
$virheita = 0
foreach ($rivi in $rivit) {
    if ($rivi.Koodi -eq 0) { $onnistui++ }
    elseif ($rivi.Koodi -ne '') { $virheita++ }
}
"Koneita $($onnistui + $virheita), onnistui $onnistui, virheita $virheita"
if ($virheita -gt 1) { exit 1 }
exit 0
