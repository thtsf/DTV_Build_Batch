@echo off
rem 使い方：https://enctools.com/bondriverproxyexd-build-bat/
setlocal
cd /d "%~dp0"

rem デフォルト設定
rem x86|x64|Both
set ARCH=x86
rem Build|Rebuild|Clean
set TARGET=Build
rem Debug|Release
set CONFIG=Release
rem keep|del
set REPO_ACTION=keep
rem true|false
set B25DEC=true
rem ソースのダウンロード先フォルダ
set CLONE_DIR=
rem アーカイブの出力先フォルダ
set OUT_DIR=BonDriverProxyExD\package

rem 引数の取得
for %%i in (%*) do (
    if /i "%%i" == "help"    goto Help
    if /i "%%i" == "x86"     set ARCH=x86
    if /i "%%i" == "x64"     set ARCH=x64
    if /i "%%i" == "Both"    set ARCH=Both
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
    if exist BonDriverProxyExD rd /s /q BonDriverProxyExD
    if /i "%B25DEC%" == "true" if exist aribb25 rd /s /q aribb25
)
rem ソースのダウンロード
if not exist BonDriverProxyExD git clone https://github.com/AngieKawai-4649/BonDriverProxyExD.git || exit /b 1
if /i "%B25DEC%" == "true" if not exist aribb25 git clone https://github.com/AngieKawai-4649/aribb25.git || exit /b 1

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
) else (
    set TOOLSET=v143
)

rem BonDriverProxyExDのビルド
pushd BonDriverProxyExD\BonDriverProxyExD
MSBuild BonDriverProxyExD.sln /nologo /m /t:%TARGET% /p:Configuration=%CONFIG%;Platform=%ARCH%;PlatformToolset=%TOOLSET% || exit /b 1
popd

if /i "%B25DEC%" == "true" (
    rem aribb25のビルド
    pushd aribb25\aribb25
    MSBuild aribb25.sln /nologo /m /t:%TARGET% /p:Configuration=%CONFIG%;Platform=%ARCH%;PlatformToolset=%TOOLSET% || exit /b 1
    popd
)

if /i "%TARGET%" == "Clean" exit /b 0

set BIN_DIR=%PLATFORM%\%CONFIG%
set DST_DIR=%OUT_DIR%\%ARCH%\%CONFIG%

rem 出力先フォルダの準備
if exist "%DST_DIR%" rd /s /q "%DST_DIR%"
md "%DST_DIR%"
md "%DST_DIR%\server"
md "%DST_DIR%\client"

rem ファイルの配置
copy /v BonDriverProxyExD\BonDriverProxyExD\%BIN_DIR%\*.exe                  "%DST_DIR%\server" >nul || exit /b 1
copy /v BonDriverProxyExD\BonDriverProxyExD\%BIN_DIR%\BonDriver_Proxy.dll    "%DST_DIR%\client" >nul || exit /b 1
copy /v BonDriverProxyExD\BonDriverProxyExD\Doc\BonDriverProxyExD_sample.ini "%DST_DIR%\server" >nul || exit /b 1
copy /v BonDriverProxyExD\BonDriverProxyExD\Doc\BonDriver_Proxy_sample.ini   "%DST_DIR%\client" >nul || exit /b 1
copy /v BonDriverProxyExD\BonDriverProxyExD\Doc\*.txt                        "%DST_DIR%" >nul || exit /b 1
if /i "%B25DEC%" == "true" (
    copy /v aribb25\aribb25\%BIN_DIR%\libaribb25.dll "%DST_DIR%\server" >nul || exit /b 1
)

rem コミットの日付とハッシュの取得
for /f "usebackq tokens=*" %%i in (`git -C BonDriverProxyExD log -1 --format^="%%cd_%%h" --date^=format:"%%y%%m%%d"`) do set GIT_VERSION=%%i

set ARCHIVE_SUFFIX=
if /i "%CONFIG%" == "Debug" set ARCHIVE_SUFFIX=_Debug
set ARCHIVE_NAME=%OUT_DIR%\BonDriverProxyExD_%GIT_VERSION%_%ARCH%%ARCHIVE_SUFFIX%

rem アーカイブの作成
if exist "%ARCHIVE_NAME%.7z" del "%ARCHIVE_NAME%.7z"
"%SystemRoot%\System32\tar.exe" -cavf "%ARCHIVE_NAME%.7z" --options="7zip:compression=lzma2,compression-level=9" -C "%DST_DIR%" . || exit /b 1

exit /b 0

:Help
echo.
echo Usage:
echo %~nx0 [x86^|x64^|Both] [Build^|Rebuild^|Clean] [Debug^|Release] [keep^|del]
echo.
echo Default:
echo %~nx0 %ARCH% %TARGET% %CONFIG% %REPO_ACTION%

exit /b 0