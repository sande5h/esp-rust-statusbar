param(
    [Parameter(Mandatory=$true)]
    [ValidateSet('esp32','esp32s2','esp32s3','esp32c2','esp32c3','esp32c6','esp32h2')]
    [string]$Mcu
)

$triples = @{
    'esp32'   = 'xtensa-esp32-espidf'
    'esp32s2' = 'xtensa-esp32s2-espidf'
    'esp32s3' = 'xtensa-esp32s3-espidf'
    'esp32c2' = 'riscv32imc-esp-espidf'
    'esp32c3' = 'riscv32imc-esp-espidf'
    'esp32c6' = 'riscv32imac-esp-espidf'
    'esp32h2' = 'riscv32imac-esp-espidf'
}
$triple = $triples[$Mcu]

Set-Content -Path .vscode/mcu.txt -Value $Mcu -NoNewline

$cfg = Get-Content .cargo/config.toml -Raw
$cfg = $cfg -replace 'target = "[^"]+"', "target = `"$triple`""
$cfg = $cfg -replace 'MCU = "[^"]+"',     "MCU = `"$Mcu`""
Set-Content -Path .cargo/config.toml -Value $cfg -NoNewline

Write-Host "MCU set to: $Mcu"
Write-Host "Target triple: $triple"
Write-Host "Next build will be a full recompile (esp-idf-sys rebuilds for the new target)."
