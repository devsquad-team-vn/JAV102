<#
.SYNOPSIS
    Script bien dich va dong goi file CODEJAV102.war sach (khong kem thong tin nhay cam cuc bo) + goi san pham nop Assignment JAV102.
    @author Quý (Nhóm PolyCoffee - JAV102)
#>
param(
    [string]$ProjectRoot = "",
    [string]$OutputWar = "c:\JAV102\Lab8\CODEJAV102.war"
)

$ErrorActionPreference = "Stop"
if ([string]::IsNullOrWhiteSpace($ProjectRoot)) {
    $ProjectRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
}

$m2 = "$env:USERPROFILE\.m2\repository"
$javaHome = if ($env:JAVA_HOME -and (Test-Path (Join-Path $env:JAVA_HOME "bin\javac.exe"))) {
    $env:JAVA_HOME
} else {
    "C:\Program Files\Java\jdk-21.0.12"
}
$javacExe = Join-Path $javaHome "bin\javac.exe"
$jarExe = Join-Path $javaHome "bin\jar.exe"

if (-not (Test-Path $javacExe)) { throw "Khong tim thay javac.exe tai: $javacExe" }
if (-not (Test-Path $jarExe)) { throw "Khong tim thay jar.exe tai: $jarExe" }

$compileJars = @(
    "$m2\org\projectlombok\lombok\1.18.48\lombok-1.18.48.jar",
    "$m2\com\microsoft\sqlserver\mssql-jdbc\12.4.2.jre11\mssql-jdbc-12.4.2.jre11.jar",
    "$m2\jakarta\servlet\jakarta.servlet-api\6.0.0\jakarta.servlet-api-6.0.0.jar",
    "$m2\jakarta\websocket\jakarta.websocket-api\2.1.1\jakarta.websocket-api-2.1.1.jar",
    "$m2\jakarta\websocket\jakarta.websocket-client-api\2.1.1\jakarta.websocket-client-api-2.1.1.jar",
    "$m2\jakarta\servlet\jsp\jstl\jakarta.servlet.jsp.jstl-api\3.0.0\jakarta.servlet.jsp.jstl-api-3.0.0.jar",
    "$m2\com\sun\mail\jakarta.mail\2.0.1\jakarta.mail-2.0.1.jar",
    "$m2\jakarta\mail\jakarta.mail-api\2.0.1\jakarta.mail-api-2.0.1.jar",
    "$m2\com\sun\activation\jakarta.activation\2.0.1\jakarta.activation-2.0.1.jar"
)

# Thu vien runtime dong goi vao WEB-INF/lib (Tomcat 10.1 da co san servlet-api & websocket-api)
$warRuntimeJars = @(
    "$m2\com\microsoft\sqlserver\mssql-jdbc\12.4.2.jre11\mssql-jdbc-12.4.2.jre11.jar",
    "$m2\jakarta\servlet\jsp\jstl\jakarta.servlet.jsp.jstl-api\3.0.0\jakarta.servlet.jsp.jstl-api-3.0.0.jar",
    "$m2\org\glassfish\web\jakarta.servlet.jsp.jstl\3.0.1\jakarta.servlet.jsp.jstl-3.0.1.jar",
    "$m2\com\sun\mail\jakarta.mail\2.0.1\jakarta.mail-2.0.1.jar",
    "$m2\jakarta\mail\jakarta.mail-api\2.0.1\jakarta.mail-api-2.0.1.jar",
    "$m2\com\sun\activation\jakarta.activation\2.0.1\jakarta.activation-2.0.1.jar"
)

$staging = Join-Path $env:TEMP "polycoffee_war_staging"
if (Test-Path $staging) { Remove-Item $staging -Recurse -Force }
$classesDir = Join-Path $staging "WEB-INF\classes"
$libDir = Join-Path $staging "WEB-INF\lib"
New-Item -ItemType Directory -Path $classesDir, $libDir -Force | Out-Null

# 1. Copy webapp (JSP, WEB-INF, static resources)
$webappDir = Join-Path $ProjectRoot "src\main\webapp"
Get-ChildItem $webappDir -Recurse -File | Where-Object { $_.Name -notin @('desktop.ini', 'Thumbs.db') } | ForEach-Object {
    $rel = $_.FullName.Substring($webappDir.Length + 1)
    $dest = Join-Path $staging $rel
    New-Item -ItemType Directory -Path (Split-Path $dest -Parent) -Force | Out-Null
    Copy-Item $_.FullName $dest -Force
}

# 2. Copy resources an toan (loai tru application-local.properties, PolyCoffee_DB.sql & file he thong)
$resDir = Join-Path $ProjectRoot "src\main\resources"
$excludedResources = @('application-local.properties', 'PolyCoffee_DB.sql', 'desktop.ini', 'Thumbs.db')
if (Test-Path $resDir) {
    Get-ChildItem $resDir -Recurse -File | Where-Object { $_.Name -notin $excludedResources } | ForEach-Object {
        $rel = $_.FullName.Substring($resDir.Length + 1)
        $dest = Join-Path $classesDir $rel
        New-Item -ItemType Directory -Path (Split-Path $dest -Parent) -Force | Out-Null
        Copy-Item $_.FullName $dest -Force
    }
}

# 3. Bien dich Java -> WEB-INF/classes
$javaFiles = Get-ChildItem (Join-Path $ProjectRoot "src\main\java") -Recurse -Filter *.java | ForEach-Object { $_.FullName -replace '\\','/' }
$argFile = Join-Path $env:TEMP "war_build_sources.txt"
$utf8NoBom = New-Object System.Text.UTF8Encoding $false
[System.IO.File]::WriteAllLines($argFile, ($javaFiles | ForEach-Object { "`"$_`"" }), $utf8NoBom)
$cp = ($compileJars -join ';')
& $javacExe -encoding UTF-8 --release 21 -d $classesDir -cp $cp -processor 'lombok.launch.AnnotationProcessorHider$AnnotationProcessor' "@$argFile"
if ($LASTEXITCODE -ne 0) { throw "Bien dich Java that bai (Exit $LASTEXITCODE)" }

# 4. Copy runtime dependencies vao WEB-INF/lib
foreach ($jarPath in $warRuntimeJars) {
    if (Test-Path $jarPath) {
        Copy-Item $jarPath $libDir -Force
    }
}

# 5. Dong goi WAR
$warParent = Split-Path $OutputWar -Parent
New-Item -ItemType Directory -Path $warParent -Force | Out-Null
if (Test-Path $OutputWar) { Remove-Item $OutputWar -Force }
Push-Location $staging
try {
    & $jarExe -cf $OutputWar .
    if ($LASTEXITCODE -ne 0) { throw "Dong goi WAR that bai" }
} finally {
    Pop-Location
}

Write-Host "PROJECT_ROOT=$ProjectRoot"
Write-Host "WAR_BUILT=$OutputWar"
Write-Host "WAR_SIZE_BYTES=$((Get-Item $OutputWar).Length)"
