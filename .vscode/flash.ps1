param(
    [ValidateSet('flash','flash-monitor','monitor')]
    [string]$Mode = 'flash'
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

$port = (Get-Content .vscode/port.txt).Trim()
$mcu  = (Get-Content .vscode/mcu.txt).Trim()
$triple = $triples[$mcu]

# Read binary name from Cargo.toml [package] name (assumes single bin matching package name)
$pkg = (Select-String -Path Cargo.toml -Pattern '^name\s*=\s*"([^"]+)"' | Select-Object -First 1).Matches.Groups[1].Value
$bin = "target/$triple/debug/$pkg"

switch ($Mode) {
    'flash'         { Write-Host "Flashing $mcu on $port ($bin)";          espflash flash --port $port $bin }
    'flash-monitor' { Write-Host "Flash + Monitor $mcu on $port ($bin)";   espflash flash --monitor --port $port $bin }
    'monitor'       { Write-Host "Monitor on $port ($bin)";                espflash monitor --port $port --elf $bin }
}
