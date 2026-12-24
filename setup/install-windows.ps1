# Run in the employee's interactive PowerShell session, without elevation.
param([switch]$Stop)
$ErrorActionPreference = 'Stop'
$user = [Security.Principal.WindowsIdentity]::GetCurrent()
$name = 'ITGarden-Codex-Plugins-' + $user.User.Value
if ($Stop) {
    Unregister-ScheduledTask -TaskName $name -Confirm:$false
    return
}
$sourceUrl = 'https://github.com/glitchy-swg/itgarden-lead-status.git'
$bin = (Get-Command codex.exe,codex.cmd -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1).Source
if (!$bin) { throw 'Install Codex CLI with plugin support first.' }
if ($env:CODEX_HOME -and $env:CODEX_HOME -ne "$HOME\.codex") {
    throw 'This installer requires the default Codex home.'
}
$oldPrompt = $env:GIT_TERMINAL_PROMPT
$env:GIT_TERMINAL_PROMPT = '0'
Push-Location $HOME
try {
    & $bin plugin marketplace add $sourceUrl --ref main
    if ($LASTEXITCODE) { throw 'Marketplace add failed.' }
    & $bin plugin add itgarden-lead-status-live@itgarden-work
    if ($LASTEXITCODE) { throw 'Plugin install failed.' }
    & $bin plugin list --marketplace itgarden-work
    if ($LASTEXITCODE) { throw 'Plugin check failed.' }
    $arguments = 'plugin marketplace upgrade itgarden-work'
    if ($bin.EndsWith('.cmd')) {
        $arguments = '/d /s /c ""' + $bin + '" ' + $arguments + '"'
        $bin = "$env:SystemRoot\System32\cmd.exe"
    }
    $action = New-ScheduledTaskAction -Execute $bin -Argument $arguments -WorkingDirectory $HOME
    $hourly = New-ScheduledTaskTrigger -Once -At (Get-Date).AddMinutes(1) -RepetitionInterval (New-TimeSpan -Hours 1)
    $login = New-ScheduledTaskTrigger -AtLogOn -User $user.Name
    $principal = New-ScheduledTaskPrincipal -UserId $user.Name -LogonType Interactive -RunLevel Limited
    $settings = New-ScheduledTaskSettingsSet -StartWhenAvailable -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit (New-TimeSpan -Minutes 5)
    Register-ScheduledTask -TaskName $name -Action $action -Trigger @($hourly,$login) -Principal $principal -Settings $settings -Force
} finally {
    $env:GIT_TERMINAL_PROMPT = $oldPrompt
    Pop-Location
}
