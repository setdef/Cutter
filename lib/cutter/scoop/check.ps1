# Writes, as a JSON array, the errors that Scoop's validator finds in the
# manifest by Scoop's schema, both of which are in a copy of Scoop. It loads
# the validator as Scoop's bucket tests do, and runs nothing of the manifest.
param([Parameter(Mandatory)][string]$Scoop, [Parameter(Mandatory)][string]$Manifest)
$ErrorActionPreference = 'Stop'
$bin = Join-Path $Scoop 'supporting/validator/bin'
foreach ($dll in 'Newtonsoft.Json', 'Newtonsoft.Json.Schema', 'Scoop.Validator') {
    Add-Type -Path (Join-Path $bin "$dll.dll")
}
$validator = New-Object Scoop.Validator((Join-Path $Scoop 'schema.json'), $true)
$null = $validator.Validate($Manifest)
ConvertTo-Json -InputObject @($validator.Errors)
