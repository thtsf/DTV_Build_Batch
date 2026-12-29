@echo off
rem 使い方：https://enctools.com/radi-sh-bondriver-build-bat/
setlocal
cd /d "%~dp0"

rem デフォルト設定
rem x86|x64|Both
set ARCH=x86
rem dynamic|static
set CRT_TYPE=dynamic
rem Build|Rebuild|Clean
set TARGET=Build
rem Debug|Release
set CONFIG=Release
rem keep|del
set REPO_ACTION=keep
rem ソースのダウンロード先フォルダ
set CLONE_DIR=
rem アーカイブの出力先フォルダ
set OUT_DIR=package

rem 引数の取得
for %%i in (%*) do (
    if /i "%%i" == "help"    goto Help
    if /i "%%i" == "x86"     set ARCH=x86
    if /i "%%i" == "x64"     set ARCH=x64
    if /i "%%i" == "Both"    set ARCH=Both
    if /i "%%i" == "dynamic" set CRT_TYPE=dynamic
    if /i "%%i" == "MD"      set CRT_TYPE=dynamic
    if /i "%%i" == "static"  set CRT_TYPE=static
    if /i "%%i" == "MT"      set CRT_TYPE=static
    if /i "%%i" == "Build"   set TARGET=Build
    if /i "%%i" == "Rebuild" set TARGET=Rebuild
    if /i "%%i" == "Clean"   set TARGET=Clean
    if /i "%%i" == "Debug"   set CONFIG=Debug
    if /i "%%i" == "Release" set CONFIG=Release
    if /i "%%i" == "keep"    set REPO_ACTION=keep
    if /i "%%i" == "del"     set REPO_ACTION=del
)

rem ダウンロード先フォルダに移動
if defined CLONE_DIR (
    if not exist "%CLONE_DIR%" md "%CLONE_DIR%"
    cd /d "%CLONE_DIR%" || exit /b 1
)

rem Visual Studioのインストールパスの取得
for /f "usebackq tokens=*" %%i in (`"%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe" -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath`) do (
    set VS_INSTALL_DIR=%%i
)

rem Visual Studio付属のGitをPATHに追加
set "PATH=%VS_INSTALL_DIR%\Common7\IDE\CommonExtensions\Microsoft\TeamFoundation\Team Explorer\Git\cmd;%PATH%"

rem ソースの削除
if /i "%REPO_ACTION%" == "del" (
    if exist BonDriver_BDA     rd /s /q BonDriver_BDA
    if exist BDASpecial-PlexPX rd /s /q BDASpecial-PlexPX
    if exist Rijndael4plex     rd /s /q Rijndael4plex
    if exist BDASpecial-IT35   rd /s /q BDASpecial-IT35
    if exist BDASpecial-DD     rd /s /q BDASpecial-DD
    if exist BDASpecial-LWire  rd /s /q BDASpecial-LWire
)
rem ソースのダウンロード
if not exist BonDriver_BDA     git clone --recursive https://github.com/radi-sh/BonDriver_BDA.git || exit /b 1
if not exist BDASpecial-PlexPX git clone https://github.com/radi-sh/BDASpecial-PlexPX.git || exit /b 1
if not exist Rijndael4plex     git clone https://github.com/radi-sh/Rijndael4plex.git || exit /b 1
if not exist BDASpecial-IT35   git clone https://github.com/radi-sh/BDASpecial-IT35.git || exit /b 1
if not exist BDASpecial-DD     git clone https://github.com/radi-sh/BDASpecial-DD.git || exit /b 1
if not exist BDASpecial-LWire  git clone https://github.com/radi-sh/BDASpecial-LWire.git || exit /b 1

rem BDASpecialプラグインの配置
xcopy /e /v /y BDASpecial-PlexPX BonDriver_BDA >nul || exit /b 1
xcopy /e /v /y Rijndael4plex     BonDriver_BDA >nul || exit /b 1
xcopy /e /v /y BDASpecial-IT35   BonDriver_BDA >nul || exit /b 1
xcopy /e /v /y BDASpecial-DD     BonDriver_BDA >nul || exit /b 1
xcopy /e /v /y BDASpecial-LWire  BonDriver_BDA >nul || exit /b 1

cd BonDriver_BDA

rem 開発者コマンドプロンプトの起動
set "VSCMD_START_DIR=%CD%"
call "%VS_INSTALL_DIR%\Common7\Tools\VsDevCmd.bat" -no_logo >nul || exit /b 1

rem ビルドサブルーチンの呼び出し
if /i "%ARCH%" == "Both" (
    call :Build x86 || exit /b 1
    call :Build x64 || exit /b 1
) else (
    call :Build %ARCH% || exit /b 1
)

exit /b 0

rem ビルドサブルーチン
:Build
set ARCH=%1

if /i "%ARCH%" == "x86" (
    set PLATFORM=Win32
) else (
    set PLATFORM=%ARCH%
)

rem プラットフォームツールセットの設定
if "%VisualStudioVersion%" == "18.0" (
    set TOOLSET=v145
) else if "%VisualStudioVersion%" == "17.0" (
    set TOOLSET=v143
) else (
    set TOOLSET=v142
)

if /i "%CONFIG%" == "Debug" set CRT_TYPE=

rem ソリューション構成の設定
if /i "%CRT_TYPE%" == "static" (
    set BUILD_CONFIG=%CONFIG%_Static
) else (
    set BUILD_CONFIG=%CONFIG%
)

rem ビルド
MSBuild BonDriver_BDA.sln /nologo /m /t:%TARGET% /p:Configuration=%BUILD_CONFIG%;Platform=%PLATFORM%;PlatformToolset=%TOOLSET% || exit /b 1

if /i "%TARGET%" == "Clean" exit /b 0

set BIN_DIR=%PLATFORM%\%BUILD_CONFIG%
set DST_DIR=%OUT_DIR%\%ARCH%\%CONFIG%

rem 出力先フォルダの準備
if exist "%DST_DIR%" rd /s /q "%DST_DIR%"
md "%DST_DIR%"
md "%DST_DIR%\bin"
md "%DST_DIR%\ini"
md "%DST_DIR%\doc"

rem ファイルの配置
copy /v %BIN_DIR%\*.dll            "%DST_DIR%\bin" >nul || exit /b 1
copy /v %BIN_DIR%\x3U4Remocon.tvtp "%DST_DIR%\bin" >nul || exit /b 1
copy /v doc\*.ini                  "%DST_DIR%\ini" >nul || exit /b 1
copy /v doc\WinSCard-x3U4          "%DST_DIR%\ini" >nul || exit /b 1
copy /v doc\x3U4Remocon            "%DST_DIR%\ini" >nul || exit /b 1
copy /v doc\*.txt                  "%DST_DIR%\doc" >nul || exit /b 1
copy /v doc\*.md                   "%DST_DIR%\doc" >nul || exit /b 1

if /i "%CONFIG%" == "Release" ren "%DST_DIR%\bin\WinSCard-x3U4.dll" WinSCard.dll || exit /b 1

rem コミットの日付を取得
for /f "usebackq tokens=*" %%i in (`git log -1 --format^="%%cd" --date^=format:"%%y%%m%%d"`) do set GIT_DATE=%%i
rem コミットハッシュの取得
for /f "usebackq tokens=*" %%i in (`git rev-parse --short HEAD`) do set GIT_HASH=%%i

set ARCHIVE_SUFFIX=
if /i "%CRT_TYPE%" == "static" set ARCHIVE_SUFFIX=_static
if /i "%CONFIG%"   == "Debug"  set ARCHIVE_SUFFIX=_Debug
set ARCHIVE_NAME=%OUT_DIR%\BonDriver_BDA_%GIT_DATE%_%GIT_HASH%_%ARCH%%ARCHIVE_SUFFIX%

rem アーカイブの作成
if exist "%ARCHIVE_NAME%.7z" del "%ARCHIVE_NAME%.7z"
"%SystemRoot%\System32\tar.exe" -cavf "%ARCHIVE_NAME%.7z" --options="7zip:compression=lzma2,compression-level=9" -C "%DST_DIR%" . || exit /b 1

exit /b 0

:Help
echo.
echo Usage:
echo %~nx0 [x86^|x64^|Both] [dynamic^|static] [Build^|Rebuild^|Clean] [Debug^|Release] [keep^|del]
echo.
echo Default:
echo %~nx0 %ARCH% %CRT_TYPE% %TARGET% %CONFIG% %REPO_ACTION%

exit /b 0