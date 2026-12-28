# Laskee odottavat paketit ja niiden painon ja tallentaa raportin.
param(
    [int]$Raja = 1000,
    [string]$Kansio = 'C:\Automaatio\Data'
)

$paketit = @(
    [pscustomobject]@{ Numero = 6001; Paino = 450;  Tila = 'odottaa';   Hinta = '4,90' }
    [pscustomobject]@{ Numero = 6002; Paino = 1300; Tila = 'odottaa';   Hinta = '7,50' }
    [pscustomobject]@{ Numero = 6003; Paino = 200;  Tila = 'lahetetty'; Hinta = '4,90' }
    [pscustomobject]@{ Numero = 6004; Paino = 2100; Tila = 'odottaa';   Hinta = '9,90' }
    [pscustomobject]@{ Numero = 6005; Paino = 800;  Tila = 'pakattu';   Hinta = '5,90' }
)

$odottavat = @($paketit | Where-Object { $_.Tilla -eq 'odottaa' })
$painavat = @($odottavat | Where-Object { $_.Paino -gt $Raja }
$paino = ($odottavat | Measure-Object -Property Paino -Sum).Sum
$ekaHinta = [double]$paketit[0].Hinta

if ($painavat.Count = 0) {
    $huomio = 'ei painavia paketteja'
}
else {
    $huomio = "painavia paketteja $($painavat.Count)"
}

$rivit = @(
    "Odottaa: $odottavat.Count"
    "Paino yhteensa: $($paino / 1000) kiloa"
    "Ensimmaisen paketin hinta: $ekaHinta euroa"
    "Huomio: $huomio"
)
$polku = Join-Path -Path $Kansoi -ChildPath 'lahetysraportti.txt'
$rivit | Set-Content -Path $polku -Encoding UTF8
"Valmis: $polku"
