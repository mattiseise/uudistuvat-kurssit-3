# Luo-Henkilosto.ps1
# Luo henkiloston tunnukset listasta. Tunnukset jaavat pois kaytosta.
[CmdletBinding(SupportsShouldProcess)]
param(
    [string]$Lista = 'C:\Automaatio\Data\henkilosto.csv',
    [string]$Raportti = 'C:\Automaatio\Lokit\henkilosto-tulos.csv',
    [int]$Enintaan = 1
)
$kansio = 'OU=Henkilosto,OU=Sukkasato,DC=demo,DC=local'
$rivit = @(Import-Csv -Path $Lista -Delimiter ';' -Encoding UTF8 | Select-Object -First $Enintaan)

$tulokset = foreach ($rivi in $rivit) {
    # 1. Tee nimesta tunnus
    $etunimi = $rivi.Etunimi.Trim()
    $sukunimi = $rivi.Sukunimi.Trim()
    $osoite = "$etunimi.$sukunimi".ToLower().Replace('ä', 'a').Replace('å', 'a').Replace('ö', 'o')
    $tunnus = $osoite
    if ($tunnus.Length -gt 20) { $tunnus = $tunnus.Substring(0, 20) }

    # 2. Luo kayttaja
    $tiedot = @{
        Name              = "$etunimi $sukunimi"
        GivenName         = $etunimi
        Surname           = $sukunimi
        SamAccountName    = $tunnus
        UserPrincipalName = "$tunnus@demo.local"
        EmailAddress      = "$osoite@sukkasato.example"
        Title             = $rivi.Titteli.Trim()
        Path              = $kansio
    }
    New-ADUser @tiedot

    # 3. Tarkista, etta tunnus syntyi, ja lisaa se ryhmaan
    $kayttaja = Get-ADUser -Filter "SamAccountName -eq '$tunnus'"
    if ($kayttaja) {
        Add-ADGroupMember -Identity $rivi.Ryhma.Trim() -Members $tunnus
        $tulos = 'luotu'
    }
    else {
        $tulos = 'ei syntynyt'
    }

    # 4. Kirjaa tulos
    [pscustomobject]@{ Tunnus = $tunnus; Ryhma = $rivi.Ryhma.Trim(); Tulos = $tulos }
}
$tulokset | Export-Csv -Path $Raportti -Delimiter ';' -Encoding UTF8 -NoTypeInformation -WhatIf:$false
$tulokset | Group-Object Tulos -NoElement | Format-Table -AutoSize
