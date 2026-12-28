# Siivouskoe.ps1: tekee harjoituskansion, jossa poistoa saa kokeilla
$kansio = 'C:\Automaatio\Siivouskoe'
New-Item -Path $kansio -ItemType Directory -Force | Out-Null
foreach ($nimi in '7z2606-x64.msi', '7z2606-x64.msi.log', 'kassaohjelma.msi', 'varaston-muistio.txt') {
    Set-Content -Path "$kansio\$nimi" -Value 'harjoitustiedosto'
}
Get-ChildItem -Path $kansio | Select-Object -ExpandProperty Name
