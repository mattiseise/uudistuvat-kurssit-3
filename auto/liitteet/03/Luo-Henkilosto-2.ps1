# Luo-Henkilosto.ps1, versio 2
# Vertaa listaa toimialueeseen ja muuttaa vain sen, mika puuttuu tai on toisin.
[CmdletBinding(SupportsShouldProcess)]
param(
    [string]$Lista = 'C:\Automaatio\Data\henkilosto.csv',
    [string]$Raportti = 'C:\Automaatio\Lokit\henkilosto-tulos.csv',
    [int]$Enintaan = 1
)
$kansio = 'OU=Henkilosto,OU=Sukkasato,DC=demo,DC=local'
$ryhmat = 'Toimisto', 'Varasto', 'Asiakaspalvelu'
$rivit = @(Import-Csv -Path $Lista -Delimiter ';' -Encoding UTF8 | Select-Object -First $Enintaan)

# 0. Viallinen rivi pysayttaa kaiken ennen ensimmaista muutosta
$vialliset = @($rivit | Where-Object {
    ([string]$_.Ryhma).Trim() -notin $ryhmat -or
    ([string]$_.Etunimi).Trim() -eq '' -or
    ([string]$_.Sukunimi).Trim() -eq '' -or
    ([string]$_.Titteli).Trim() -eq ''
})
if ($vialliset.Count -gt 0) {
    $vialliset | Format-Table -AutoSize
    "Viallisia riveja $($vialliset.Count). Mitaan ei muutettu."
    return
}

$tulokset = foreach ($rivi in $rivit) {
    $muutokset = @()

    # 1. Tee nimesta tunnus
    $etunimi = $rivi.Etunimi.Trim()
    $sukunimi = $rivi.Sukunimi.Trim()
    $osoite = "$etunimi.$sukunimi".ToLower().Replace('ä', 'a').Replace('å', 'a').Replace('ö', 'o')
    $tunnus = $osoite
    if ($tunnus.Length -gt 20) { $tunnus = $tunnus.Substring(0, 20) }
    $titteli = $rivi.Titteli.Trim()
    $oikeaRyhma = $rivi.Ryhma.Trim()

    # 2. Kysy ensin. Luo vain, jos tunnusta ei ole.
    $kayttaja = Get-ADUser -Filter "SamAccountName -eq '$tunnus'" -Properties Title
    if (-not $kayttaja) {
        $tiedot = @{
            Name              = "$etunimi $sukunimi"
            GivenName         = $etunimi
            Surname           = $sukunimi
            SamAccountName    = $tunnus
            UserPrincipalName = "$tunnus@demo.local"
            EmailAddress      = "$osoite@sukkasato.example"
            Title             = $titteli
            Path              = $kansio
        }
        New-ADUser @tiedot
        $kayttaja = Get-ADUser -Filter "SamAccountName -eq '$tunnus'" -Properties Title
        if ($kayttaja) { $muutokset += 'luotu' } else { $muutokset += 'ei syntynyt' }
    }

    if ($kayttaja) {
        # 3. Vaihda titteli vain, jos se on toinen kuin listassa
        if ($kayttaja.Title -ne $titteli) {
            Set-ADUser -Identity $tunnus -Title $titteli
            $muutokset += 'titteli'
        }

        # 4. Vertaa jokaista kolmea ryhmaa listaan
        foreach ($ryhma in $ryhmat) {
            $onJasen = $tunnus -in @(Get-ADGroupMember -Identity $ryhma).SamAccountName
            if ($ryhma -eq $oikeaRyhma -and -not $onJasen) {
                Add-ADGroupMember -Identity $ryhma -Members $tunnus
                $muutokset += "lisatty: $ryhma"
            }
            if ($ryhma -ne $oikeaRyhma -and $onJasen) {
                Remove-ADGroupMember -Identity $ryhma -Members $tunnus -Confirm:$false
                $muutokset += "poistettu: $ryhma"
            }
        }
    }

    # 5. Kirjaa tulos
    if ($muutokset.Count -eq 0) { $muutokset += 'ennallaan' }
    [pscustomobject]@{ Tunnus = $tunnus; Ryhma = $oikeaRyhma; Tulos = $muutokset -join ', ' }
}
$tulokset | Export-Csv -Path $Raportti -Delimiter ';' -Encoding UTF8 -NoTypeInformation -WhatIf:$false
$tulokset | Group-Object Tulos -NoElement | Format-Table -AutoSize
