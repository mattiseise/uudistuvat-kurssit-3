# Luo-Lahetteet.ps1
# Tekee keksittyjä lähetteitä, joilla lajittelua voi kokeilla.
param([string]$Kansio = 'C:\Automaatio\Data\Saapuneet')
New-Item -Path $Kansio -ItemType Directory -Force | Out-Null
$nimet = 'lahete_10412_2026-11.txt', 'lahete_10415_2026-11.txt', 'lahete_10420_2026-12.txt',
    'lahete_10431_2026-13.txt', 'lahete_104_2026-12.txt', 'Kopio lahete_10412_2026-11.txt', 'muistio.docx'
foreach ($nimi in $nimet) {
    Set-Content -Path (Join-Path $Kansio $nimi) -Value "Lähete $nimi" -Encoding UTF8
}
New-Item -Path (Join-Path $Kansio 'lahete_10440_2026-12.txt') -ItemType File -Force | Out-Null
"Kansiossa $Kansio on $(@(Get-ChildItem -Path $Kansio -File).Count) tiedostoa."
