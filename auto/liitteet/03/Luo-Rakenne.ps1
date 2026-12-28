# Luo-Rakenne.ps1
# Luo Sukkasadon organisaatioyksikot ja ryhmat toimialueeseen demo.local.
$toimialue = 'DC=demo,DC=local'
New-ADOrganizationalUnit -Name 'Sukkasato' -Path $toimialue

foreach ($nimi in 'Henkilosto', 'Koneet', 'Ryhmat') {
    New-ADOrganizationalUnit -Name $nimi -Path "OU=Sukkasato,$toimialue"
}

foreach ($nimi in 'Toimisto', 'Varasto', 'Asiakaspalvelu') {
    New-ADGroup -Name $nimi -GroupScope Global -GroupCategory Security -Path "OU=Ryhmat,OU=Sukkasato,$toimialue"
}
