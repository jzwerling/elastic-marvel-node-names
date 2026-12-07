@echo off
setlocal EnableExtensions EnableDelayedExpansion

rem Picks a random node name from config\node-names.txt and starts Elasticsearch.
rem Extra arguments are forwarded, for example:
rem   elasticsearch-random-node.bat -E cluster.name=my-cluster

set "NAMEFILE=%~dp0..\config\names.txt"

if not exist "%NAMEFILE%" (
  echo Node name file not found: "%NAMEFILE%"
  exit /b 1
)

set "COUNT=0"
for /f "usebackq eol=# delims=" %%L in ("%NAMEFILE%") do (
  set /a COUNT+=1
  set "NAME_!COUNT!=%%L"
)

if "!COUNT!"=="0" (
  echo No node names found in "%NAMEFILE%"
  exit /b 1
)

set /a "PICK=(!RANDOM! %% COUNT) + 1"
call set "NODENAME=%%NAME_!PICK!%%"

echo Starting Elasticsearch with node.name=!NODENAME!

setlocal DisableDelayedExpansion
call "%~dp0elasticsearch.bat" -E "node.name=%NODENAME%" %*
set "RC=%ERRORLEVEL%"
endlocal & exit /b %RC%
