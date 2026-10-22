# Compiles Java sources under src/ into WebRoot/WEB-INF/classes using javac directly.
# Bypasses the VS Code Java Language Server build, which has proven unreliable for this
# legacy (non-Maven/Gradle) project: "Clean Java Language Server Workspace" wipes the
# output folder but does not reliably finish rebuilding it.
#
# Incremental by default: only .java files that are newer than their compiled .class
# (or have no .class yet) are passed to javac. -sourcepath is set so javac still
# auto-recompiles any dependent sources it discovers are out of date (e.g. a class
# whose method signature changed), so callers stay consistent without a full rebuild.
# Pass -Full to force recompiling every source file.

param(
    [switch]$Full
)

$ErrorActionPreference = "Stop"

$jdk = "C:\Program Files\Java\jdk1.8.0_231\bin\javac.exe"
$proj = $PSScriptRoot
$srcDir = "$proj\src"
$outDir = "$proj/WebRoot/WEB-INF/classes" -replace '\\','/'

New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$libJars = Get-ChildItem "$proj\WebRoot\WEB-INF\lib\*.jar" -File | ForEach-Object { $_.FullName -replace '\\','/' }
$tomcatJars = @(
  "D:/Java/apache-tomcat/lib/el-api.jar",
  "D:/Java/apache-tomcat/lib/jsp-api.jar",
  "D:/Java/apache-tomcat/lib/ojdbc14.jar",
  "D:/Java/apache-tomcat/lib/servlet-api.jar"
)
# outDir goes on the classpath too, so already-compiled classes resolve during an
# incremental (partial file list) compile.
$cp = (($tomcatJars + $libJars + @($outDir)) -join ";")

# Copy non-Java resources (iBatis sqlmap .xml, .properties, ...) that are new or changed,
# since WEB-INF/classes is no longer tracked in git and javac does not copy them.
$copied = 0
Get-ChildItem $srcDir -Recurse -File | Where-Object { $_.Extension -ne '.java' } | ForEach-Object {
    $target = Join-Path $outDir ($_.FullName.Substring($srcDir.Length + 1))
    if ($Full -or -not (Test-Path $target) -or ((Get-Item $target).LastWriteTime -lt $_.LastWriteTime)) {
        New-Item -ItemType Directory -Force -Path (Split-Path $target) | Out-Null
        Copy-Item $_.FullName $target -Force
        $copied++
    }
}
if ($copied -gt 0) { Write-Host "Copied $copied resource file(s)." }

$allSources = Get-ChildItem $srcDir -Recurse -Filter *.java

if ($Full) {
    $toCompile = $allSources
    Write-Host "Full rebuild requested ($($allSources.Count) source files)."
} else {
    $toCompile = $allSources | Where-Object {
        $rel = $_.FullName.Substring($srcDir.Length + 1) -replace '\.java$', '.class' -replace '\\','/'
        $classFile = "$outDir/$rel"
        -not (Test-Path $classFile) -or ((Get-Item $classFile).LastWriteTime -lt $_.LastWriteTime)
    }
}

if ($toCompile.Count -eq 0) {
    Write-Host "No changed .java files - nothing to compile."
    exit 0
}

Write-Host "Compiling $($toCompile.Count) changed file(s) (of $($allSources.Count) total)..."

$tmp = New-Item -ItemType Directory -Force -Path "$env:TEMP\hanwha_hae_build"
$utf8NoBom = New-Object System.Text.UTF8Encoding $false

$optsFile = "$tmp\javac_opts.txt"
[System.IO.File]::WriteAllLines($optsFile, @(
  "-encoding UTF-8"
  "-nowarn"
  "-g"
  "-d ""$outDir"""
  "-cp ""$cp"""
  "-sourcepath ""$($srcDir -replace '\\','/')"""
), $utf8NoBom)

$sourcesFile = "$tmp\sources.txt"
$sourceLines = $toCompile | ForEach-Object { '"' + ($_.FullName -replace '\\','/') + '"' }
[System.IO.File]::WriteAllLines($sourcesFile, $sourceLines, $utf8NoBom)

& $jdk "@$optsFile" "@$sourcesFile"
if ($LASTEXITCODE -ne 0) {
    Write-Error "javac failed with exit code $LASTEXITCODE"
    exit $LASTEXITCODE
}

$count = (Get-ChildItem $outDir -Recurse -Filter *.class | Measure-Object).Count
Write-Host "Compiled OK - $count class files in WebRoot/WEB-INF/classes"
