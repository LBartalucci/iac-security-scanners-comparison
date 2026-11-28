$ErrorActionPreference = "Stop"

$reportDirectory = $PSScriptRoot
$compiler = (Get-Command pdflatex.exe -ErrorAction SilentlyContinue).Source
if (-not $compiler) {
    $candidates = @(
        "C:\Program Files\MiKTeX\miktex\bin\x64\pdflatex.exe",
        (Join-Path $env:LOCALAPPDATA "Programs\MiKTeX\miktex\bin\x64\pdflatex.exe")
    )
    foreach ($candidate in $candidates) {
        if (Test-Path $candidate) {
            $compiler = $candidate
            break
        }
    }
}

if (-not $compiler) {
    throw "pdflatex.exe was not found. Install MiKTeX or pass a compiler on PATH."
}

Push-Location $reportDirectory
try {
    & $compiler -interaction=nonstopmode -halt-on-error .\main.tex
    if ($LASTEXITCODE -ne 0) {
        throw "First LaTeX compilation failed."
    }
    & $compiler -interaction=nonstopmode -halt-on-error .\main.tex
    if ($LASTEXITCODE -ne 0) {
        throw "Second LaTeX compilation failed."
    }
}
finally {
    Pop-Location
}

Write-Output "Report written to $reportDirectory\main.pdf"
