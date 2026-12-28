# Odota-Kone.ps1
# Kysyy koneelta, vastaako se etahallintaan. Lopettaa, kun kone vastaa tai yritykset loppuvat.
param(
    [string]$Kone = 'Client02',
    [int]$Yrityksia = 10,
    [int]$Tauko = 5
)
$yritys = 0
$vastasi = $false
while (-not $vastasi -and $yritys -lt $Yrityksia) {
    $yritys++
    "Yritys $yritys / $Yrityksia"
    if (Test-WSMan -ComputerName $Kone -ErrorAction SilentlyContinue) {
        $vastasi = $true
    }
    elseif ($yritys -lt $Yrityksia) {
        Start-Sleep -Seconds $Tauko
    }
}
if ($vastasi) { "$Kone vastasi yrityksella $yritys" }
else { "$Kone ei vastannut. Yrityksia oli $Yrityksia." }
