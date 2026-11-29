$ErrorActionPreference = "Stop"

$dir = $PSScriptRoot
$compiler = (Get-Command pdflatex.exe -ErrorAction SilentlyContinue).Source
if (-not $compiler) {
    $candidates = @(
        "C:\Program Files\MiKTeX\miktex\bin\x64\pdflatex.exe",
        (Join-Path $env:LOCALAPPDATA "Programs\MiKTeX\miktex\bin\x64\pdflatex.exe")
    )
    foreach ($candidate in $candidates) {
        if (Test-Path $candidate) { $compiler = $candidate; break }
    }
}
if (-not $compiler) { throw "pdflatex.exe was not found. Install MiKTeX or put pdflatex on PATH." }

Push-Location $dir
try {
    foreach ($pass in 1..2) {
        & $compiler -interaction=nonstopmode -halt-on-error .\slides.tex
        if ($LASTEXITCODE -ne 0) { throw "LaTeX compilation pass $pass failed." }
    }
}
finally { Pop-Location }

Write-Output "Slides written to $dir\slides.pdf"
