# Tarkista-Ymparisto.ps1
# Tarkistaa harjoitusympariston. Skripti vain lukee tietoa eika muuta mitaan.
# Suorita koneessa Client01 ikkunassa, jonka avasit tunnuksella DEMO\yllapito.

$tulokset = @()

# 1. Oikea kone ja oikea toimialue
$kone = Get-CimInstance -ClassName Win32_ComputerSystem
$tulokset += [pscustomobject]@{ Tarkistus = 'Kone on Client01'; Kunnossa = ($kone.Name -eq 'Client01') }
$tulokset += [pscustomobject]@{ Tarkistus = 'Toimialue on demo.local'; Kunnossa = ($kone.Domain -eq 'demo.local') }

# 2. Tyokansiot
foreach ($kansio in 'Skriptit', 'Data', 'Lokit') {
    $polku = "C:\Automaatio\$kansio"
    $tulokset += [pscustomobject]@{ Tarkistus = "Kansio $polku"; Kunnossa = (Test-Path -Path $polku) }
}

# 3. Tunnukset toimialueessa
foreach ($nimi in 'oppija', 'yllapito') {
    $tili = Get-ADUser -Filter "SamAccountName -eq '$nimi'"
    $tulokset += [pscustomobject]@{ Tarkistus = "Tunnus $nimi"; Kunnossa = [bool]$tili.Enabled }
}

# 4. Etahallinta: kone vastaa omalla nimellaan
foreach ($kohde in 'DC1', 'Client02') {
    $vastaus = Invoke-Command -ComputerName $kohde -ScriptBlock { $env:COMPUTERNAME } -ErrorAction SilentlyContinue
    $tulokset += [pscustomobject]@{ Tarkistus = "Etahallinta $kohde"; Kunnossa = ($vastaus -eq $kohde) }
}

# 5. Jaettu kansio
$tulokset += [pscustomobject]@{ Tarkistus = 'Jaettu kansio \\DC1\Jako'; Kunnossa = (Test-Path -Path '\\DC1\Jako') }

$tulokset | Format-Table -AutoSize
$puuttuu = @($tulokset | Where-Object { -not $_.Kunnossa }).Count
"Korjattavia kohtia: $puuttuu"
