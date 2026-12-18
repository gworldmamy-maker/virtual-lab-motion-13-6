# Run the local Motion 13.6 solver against a prepared run directory.
[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string] $InputFile,

    [string] $SolverLauncher
)

$solverInput = Get-Item -LiteralPath $InputFile -ErrorAction Stop
if ($solverInput.PSIsContainer -or $solverInput.Extension -ne '.LMSMotionSolverInput') {
    throw 'InputFile must be an existing .LMSMotionSolverInput file.'
}
# The vendor launcher forwards the file name through cmd.exe.
if ($solverInput.BaseName -notmatch '^[A-Za-z0-9][A-Za-z0-9_.-]*$') {
    throw 'Give the prepared input copy an ASCII basename using letters, digits, dots, hyphens, or underscores.'
}

if (-not $SolverLauncher) {
    if (-not $env:VL_MOTION_ROOT) {
        throw 'Specify -SolverLauncher or set VL_MOTION_ROOT to the VirtualLab installation directory.'
    }
    $SolverLauncher = Join-Path $env:VL_MOTION_ROOT 'DynMotionSolver\execute\vlmotionslv.bat'
}
$launcher = Get-Item -LiteralPath $SolverLauncher -ErrorAction Stop
if ($launcher.PSIsContainer -or $launcher.Extension -notin @('.bat', '.cmd')) {
    throw 'SolverLauncher must be a batch file.'
}
if ($launcher.FullName.Contains('%')) {
    throw 'The solver launcher path cannot contain a percent sign because cmd.exe expands it.'
}

$infoPath = Join-Path $solverInput.DirectoryName ($solverInput.BaseName + '.LMSMotionInfo')
$resultsPath = Join-Path $solverInput.DirectoryName ($solverInput.BaseName + '.LMSMotionResults')
foreach ($outputPath in @($infoPath, $resultsPath)) {
    if (Test-Path -LiteralPath $outputPath) {
        throw "An output already exists at $outputPath. Use a new run directory or input basename."
    }
}

$runId = [guid]::NewGuid().ToString('N').Substring(0, 8)
$consolePath = Join-Path $solverInput.DirectoryName ("motion-console-$runId.log")
$errorPath = Join-Path $solverInput.DirectoryName ("motion-stderr-$runId.log")
$command = '/d /s /c ""{0}" {1}"' -f $launcher.FullName, $solverInput.Name
$process = Start-Process -FilePath $env:ComSpec -ArgumentList $command -WorkingDirectory $solverInput.DirectoryName -WindowStyle Hidden -RedirectStandardOutput $consolePath -RedirectStandardError $errorPath -Wait -PassThru -ErrorAction Stop
$solverExit = $process.ExitCode

if ($solverExit -ne 0) {
    throw "Motion solver exit code $solverExit. See $consolePath and $errorPath."
}
if (-not (Select-String -LiteralPath $consolePath -SimpleMatch -Pattern 'Execution successfully completed.' -Quiet)) {
    throw "Motion did not report successful completion. See $consolePath."
}

$infoFile = Get-Item -LiteralPath $infoPath -ErrorAction SilentlyContinue
$resultsFile = Get-Item -LiteralPath $resultsPath -ErrorAction SilentlyContinue
if (-not $infoFile.Length -or -not $resultsFile.Length) {
    throw "Motion did not produce both non-empty output files. See $consolePath."
}
$timeLine = Select-String -LiteralPath $infoPath -Pattern '^\s*Current time\s*=\s*(.+)$' | Select-Object -Last 1
$finalTimeSeconds = $null
if ($timeLine) {
    $finalTimeSeconds = $timeLine.Matches[0].Groups[1].Value.Trim()
}

[pscustomobject]@{
    InputFile = $solverInput.FullName
    SolverExitCode = $solverExit
    FinalTimeSeconds = $finalTimeSeconds
    MotionInfo = $infoFile.FullName
    MotionResults = $resultsFile.FullName
    ConsoleLog = $consolePath
    StandardErrorLog = $errorPath
}
