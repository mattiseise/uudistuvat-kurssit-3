# Funktiot.ps1: automaatiotiimin yhteiset funktiot
# Lataa skriptin alussa: . "$PSScriptRoot\Funktiot.ps1"

function Get-Konelista {
    param([Parameter(Mandatory)][string]$Polku)
    Get-Content -Path $Polku -ErrorAction Stop |
        ForEach-Object { $_.Trim() } |
        Where-Object { $_ -ne '' -and $_ -notlike '#*' } |
        Sort-Object -Unique
}

function Write-Loki {
    param(
        [Parameter(Mandatory)][string]$Teksti,
        [ValidateSet('OK', 'HUOM', 'VIRHE')][string]$Taso = 'OK',
        [string]$Loki = 'C:\Automaatio\Lokit\automaatio.log'
    )
    $aika = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
    Add-Content -Path $Loki -Value "$aika $Taso $Teksti" -Encoding UTF8
}

function Get-Ohjelma {
    param([Parameter(Mandatory)][string]$Nimi)
    $paikat = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*',
              'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*'
    Get-ItemProperty -Path $paikat -ErrorAction SilentlyContinue |
        Where-Object { $_.DisplayName -like $Nimi } |
        Select-Object DisplayName, DisplayVersion, PSChildName
}

function Get-KoodinSelitys {
    param([Parameter(Mandatory)][int]$Koodi)
    switch ($Koodi) {
        0       { 'onnistui' }
        3010    { 'onnistui, kone pitaa kaynnistaa uudelleen' }
        1641    { 'onnistui, kone kaynnistyy uudelleen' }
        1603    { 'asennus keskeytyi, lue asennusloki' }
        1605    { 'tuotetta ei ole asennettu' }
        1618    { 'toinen asennus on kesken' }
        1619    { 'pakettia ei voi avata, tarkista polku' }
        1620    { 'paketti on rikki tai vaaranlainen' }
        1622    { 'asennuslokia ei voi avata, tarkista kansio' }
        default { "tuntematon koodi $Koodi" }
    }
}

function Install-Ohjelma {
    param(
        [Parameter(Mandatory)][string]$Kone,
        [Parameter(Mandatory)][string]$Paketti,
        [Parameter(Mandatory)][string]$Nimi,
        [string]$Lokikansio = 'C:\Automaatio\Lokit'
    )
    $kansio = 'C:\Program Files\Automaatio\Asennus'
    $tiedosto = Split-Path -Path $Paketti -Leaf
    $etaPaketti = "$kansio\$tiedosto"
    $etaLoki = "$kansio\$tiedosto.log"
    $istunto = $null
    $koodi = $null
    try {
        # 1. Yhteys
        $istunto = New-PSSession -ComputerName $Kone -ErrorAction Stop

        # 2. Onko ohjelma jo koneessa?
        $vanha = Invoke-Command -Session $istunto -ScriptBlock ${function:Get-Ohjelma} -ArgumentList $Nimi -ErrorAction Stop
        if ($vanha) {
            $tulos = 'ON JO'
            $selitys = "$($vanha.DisplayName)"
        }
        else {
            # 3. Paketti koneeseen
            Invoke-Command -Session $istunto -ErrorAction Stop -ScriptBlock {
                New-Item -Path $using:kansio -ItemType Directory -Force | Out-Null
            }
            Copy-Item -Path $Paketti -Destination $etaPaketti -ToSession $istunto -ErrorAction Stop

            # 4. Asennus
            $koodi = Invoke-Command -Session $istunto -ErrorAction Stop -ScriptBlock {
                $valinnat = "/i `"$using:etaPaketti`" /qn /norestart /l*v `"$using:etaLoki`""
                $prosessi = Start-Process -FilePath 'msiexec.exe' -ArgumentList $valinnat -Wait -PassThru
                $prosessi.ExitCode
            }
            $selitys = Get-KoodinSelitys -Koodi $koodi

            # Asennusloki talteen hallintakoneelle
            Copy-Item -Path $etaLoki -Destination "$Lokikansio\$Kone-$tiedosto.log" -FromSession $istunto -ErrorAction SilentlyContinue

            # 5. Onko ohjelma nyt oikeasti koneessa?
            $uusi = Invoke-Command -Session $istunto -ScriptBlock ${function:Get-Ohjelma} -ArgumentList $Nimi -ErrorAction Stop
            if ($koodi -in 0, 3010, 1641 -and $uusi) { $tulos = 'ASENNETTU' }
            else { $tulos = 'VIRHE' }
            if ($koodi -in 0, 3010, 1641 -and -not $uusi) { $selitys = 'koodi oli hyva, mutta ohjelmaa ei loydy' }
        }
    }
    catch {
        $tulos = 'VIRHE'
        $selitys = $_.Exception.Message
    }
    finally {
        if ($istunto) { Remove-PSSession -Session $istunto }
    }
    [pscustomobject]@{ Kone = $Kone; Tulos = $tulos; Koodi = $koodi; Selitys = $selitys }
}

function Remove-Ohjelma {
    param(
        [Parameter(Mandatory)][string]$Kone,
        [Parameter(Mandatory)][string]$Nimi
    )
    $koodi = $null
    $istunto = $null
    try {
        $istunto = New-PSSession -ComputerName $Kone -ErrorAction Stop
        $loydot = @(Invoke-Command -Session $istunto -ScriptBlock ${function:Get-Ohjelma} -ArgumentList $Nimi -ErrorAction Stop)
        if ($loydot.Count -eq 0) {
            $tulos = 'EI OLLUT'
            $selitys = 'poistettavaa ei ole'
        }
        elseif ($loydot.Count -gt 1) {
            $tulos = 'VIRHE'
            $selitys = "nimi sopii $($loydot.Count) ohjelmaan, tarkenna sita"
        }
        elseif ($loydot[0].PSChildName -notlike '{*}') {
            $tulos = 'VIRHE'
            $selitys = 'ohjelmaa ei ole asennettu MSI-paketista'
        }
        else {
            $tuote = $loydot[0].PSChildName
            $koodi = Invoke-Command -Session $istunto -ErrorAction Stop -ScriptBlock {
                $prosessi = Start-Process -FilePath 'msiexec.exe' -ArgumentList "/x $using:tuote /qn /norestart" -Wait -PassThru
                $prosessi.ExitCode
            }
            $selitys = Get-KoodinSelitys -Koodi $koodi
            if ($koodi -in 0, 3010, 1641) { $tulos = 'POISTETTU' } else { $tulos = 'VIRHE' }
        }
    }
    catch {
        $tulos = 'VIRHE'
        $selitys = $_.Exception.Message
    }
    finally {
        if ($istunto) { Remove-PSSession -Session $istunto }
    }
    [pscustomobject]@{ Kone = $Kone; Tulos = $tulos; Koodi = $koodi; Selitys = $selitys }
}

function Remove-Asennustiedosto {
    param(
        [Parameter(Mandatory)][string]$Kone,
        [Parameter(Mandatory)][string]$Tiedosto
    )
    if ($Tiedosto -notmatch '^[\w.-]+\.msi$') { throw "Tiedoston nimi ei kelpaa: $Tiedosto" }
    Invoke-Command -ComputerName $Kone -ErrorAction Stop -ScriptBlock {
        $omat = "C:\Program Files\Automaatio\Asennus\$using:Tiedosto", "C:\Program Files\Automaatio\Asennus\$using:Tiedosto.log"
        foreach ($polku in $omat) {
            if (Test-Path -LiteralPath $polku -PathType Leaf) {
                Remove-Item -LiteralPath $polku -ErrorAction Stop
                "Poistettu $polku"
            }
        }
    }
}
