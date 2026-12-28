# Asenna-Ohjelma.ps1: asentaa yhden MSI-paketin tahan koneeseen
param(
    [string]$Paketti = 'C:\Automaatio\Data\7z2606-x64.msi',
    [string]$Asennusloki = 'C:\Automaatio\Lokit\7zip-asennus.log'
)
. "$PSScriptRoot\Funktiot.ps1"

Write-Loki "ALKU asennus $Paketti"
$valinnat = "/i `"$Paketti`" /qn /norestart /l*v `"$Asennusloki`""
$prosessi = Start-Process -FilePath 'msiexec.exe' -ArgumentList $valinnat -Wait -PassThru
$koodi = $prosessi.ExitCode
$selitys = Get-KoodinSelitys -Koodi $koodi

if ($koodi -in 0, 3010, 1641) {
    Write-Loki "Asennus $($koodi): $selitys"
    exit 0
}
Write-Loki "Asennus $($koodi): $selitys" -Taso VIRHE
exit 1
