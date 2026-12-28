# Kysy-Koneilta.ps1: keraa perustiedot listan koneilta, ei muuta mitaan
param(
    [string]$Lista = 'C:\Automaatio\Data\koneet.txt',
    [string]$Asema = 'C:'
)
. "$PSScriptRoot\Funktiot.ps1"

$vastaukset = foreach ($kone in Get-Konelista -Polku $Lista) {
    try {
        Invoke-Command -ComputerName $kone -ErrorAction Stop -ScriptBlock {
            $jarjestelma = Get-CimInstance -ClassName Win32_OperatingSystem
            $levy = Get-CimInstance -ClassName Win32_LogicalDisk -Filter "DeviceID='$using:Asema'"
            [pscustomobject]@{
                Kone           = $env:COMPUTERNAME
                Vastasi        = 'kylla'
                Kaynnistyi     = $jarjestelma.LastBootUpTime
                VapaaGigatavua = [math]::Round($levy.FreeSpace / 1GB, 1)
            }
        }
    }
    catch {
        Write-Loki "$($kone) ei vastannut: $($_.Exception.Message)" -Taso VIRHE
        [pscustomobject]@{ Kone = $kone; Vastasi = 'ei'; Kaynnistyi = $null; VapaaGigatavua = $null }
    }
}
$vastaukset | Select-Object Kone, Vastasi, Kaynnistyi, VapaaGigatavua | Format-Table
