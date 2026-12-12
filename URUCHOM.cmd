@echo off
REM 2026-11-11: te same cache co BUILD.cmd — GRADLE_USER_HOME i reszta poza C:\Users.
set "PACZKAHUB_ENV_ROOT=D:\Users\Admin\BuildEnvironments"
if not exist "%PACZKAHUB_ENV_ROOT%\Gradle\" set "PACZKAHUB_ENV_ROOT=D:\Users\Admin\Srodowiska"
if not exist "%PACZKAHUB_ENV_ROOT%\Gradle\" if exist "D:\Users\Admin\Środowiska\Gradle\" set "PACZKAHUB_ENV_ROOT=D:\Users\Admin\Środowiska"
set "GRADLE_USER_HOME=%PACZKAHUB_ENV_ROOT%\Gradle"
set "ANDROID_USER_HOME=%PACZKAHUB_ENV_ROOT%\Android_User"
set "ANDROID_HOME=%PACZKAHUB_ENV_ROOT%\Android_SDK"
set "ANDROID_SDK_ROOT=%ANDROID_HOME%"
set "JAVA_HOME=%PACZKAHUB_ENV_ROOT%\JDK_17"
echo PaczkaHub: cache w %PACZKAHUB_ENV_ROOT%
echo GRADLE_USER_HOME=%GRADLE_USER_HOME%
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0build.ps1" %*
if errorlevel 1 pause
