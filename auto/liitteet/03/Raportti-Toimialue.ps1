# Raportti-Toimialue.ps1
# Kirjoittaa Sukkasadon kayttajat taulukkotiedostoon. Ei muuta mitaan toimialueessa.
param(
    [string]$Raportti = 'C:\Automaatio\Lokit\toimialue.csv'
)
$kansio = 'OU=Henkilosto,OU=Sukkasato,DC=demo,DC=local'
$ryhmat = 'Toimisto', 'Varasto', 'Asiakaspalvelu'

# Hae jasenet kerran ja pida ne muistissa
$jasenet = @{}
foreach ($ryhma in $ryhmat) {
    $jasenet[$ryhma] = @(Get-ADGroupMember -Identity $ryhma).SamAccountName
}

$kayttajat = @(Get-ADUser -Filter * -SearchBase $kansio -Properties EmailAddress, Title, Created)
$tulokset = foreach ($k in $kayttajat) {
    $omat = @($ryhmat | Where-Object { $k.SamAccountName -in $jasenet[$_] })
    $huomiot = @()
    if ($omat.Count -eq 0) { $huomiot += 'ei ryhmaa' }
    if ($omat.Count -gt 1) { $huomiot += 'monta ryhmaa' }
    if (-not $k.EmailAddress) { $huomiot += 'sahkoposti puuttuu' }
    [pscustomobject]@{
        Nimi       = $k.Name
        Tunnus     = $k.SamAccountName
        Ryhma      = $omat -join ', '
        Titteli    = $k.Title
        Sahkoposti = $k.EmailAddress
        Luotu      = $k.Created.ToString('yyyy-MM-dd HH:mm')
        Kaytossa   = $k.Enabled
        Huomio     = $huomiot -join ', '
    }
}
$tulokset | Sort-Object Ryhma, Nimi | Export-Csv -Path $Raportti -Delimiter ';' -Encoding UTF8 -NoTypeInformation
$huomattavaa = @($tulokset | Where-Object { $_.Huomio -ne '' })
$huomattavaa | Format-Table Nimi, Ryhma, Huomio -AutoSize
"Kayttajia $($tulokset.Count), huomioita $($huomattavaa.Count)"
