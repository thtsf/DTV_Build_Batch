@echo off
rem 使い方：https://enctools.com/tvtest-build-bat/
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
set REPO_DIR=TVTest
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

rem Visual Studioのインストールパスの取得
for /f "usebackq tokens=*" %%i in (`"%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe" -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath`) do (
    set VS_INSTALL_DIR=%%i
)

rem Visual Studio付属のGitをPATHに追加
set "PATH=%VS_INSTALL_DIR%\Common7\IDE\CommonExtensions\Microsoft\TeamFoundation\Team Explorer\Git\cmd;%PATH%"

rem ソースの削除
if /i "%REPO_ACTION%" == "del" (
    if exist "%REPO_DIR%" rd /s /q "%REPO_DIR%"
)
rem ソースのダウンロード
if not exist "%REPO_DIR%" (
    git clone -b develop --recursive https://github.com/DBCTRADO/TVTest.git "%REPO_DIR%" || exit /b 1
)
cd /d "%REPO_DIR%"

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

if /i "%CONFIG%" == "Debug" set CRT_TYPE=

rem LibISDBとTVTestのソリューション構成の設定
if /i "%CRT_TYPE%" == "dynamic" (
    set TVTEST_CONFIG=%CONFIG%_MD
) else (
    set TVTEST_CONFIG=%CONFIG%
)

rem プラグインのソリューション構成の設定
if /i "%CRT_TYPE%" == "static" (
    set PLUGIN_CONFIG=%CONFIG%_static
) else (
    set PLUGIN_CONFIG=%CONFIG%
)

rem LibISDBのビルド
pushd src\LibISDB\Projects
MSBuild LibISDB.sln /nologo /m /t:%TARGET% /p:Configuration=%TVTEST_CONFIG%;Platform=%ARCH% || exit /b 1
popd

rem TVTestのビルド
pushd src
MSBuild TVTest.sln /nologo /m /t:%TARGET% /p:Configuration=%TVTEST_CONFIG%;Platform=%PLATFORM% || exit /b 1
popd

rem プラグインのビルド
pushd sdk\Samples
MSBuild Samples.sln /nologo /m /t:%TARGET% /p:Configuration=%PLUGIN_CONFIG%;Platform=%PLATFORM% || exit /b 1
popd

if /i "%TARGET%" == "Clean" exit /b 0

set TVTEST_BIN_DIR=src\%PLATFORM%\%TVTEST_CONFIG%
set PLUGIN_BIN_DIR=sdk\Samples\%PLATFORM%\%PLUGIN_CONFIG%
if /i "%ARCH%" == "x86" (
    set LOGO_DIR=data
) else (
    set LOGO_DIR=data\Data_x64
)
set DST_DIR=%OUT_DIR%\%ARCH%\%CONFIG%

rem 出力先フォルダの準備
if exist "%DST_DIR%" rd /s /q "%DST_DIR%"
md "%DST_DIR%"
md "%DST_DIR%\Plugins"
md "%DST_DIR%\Themes"

rem ファイルの配置
copy /v %TVTEST_BIN_DIR%\TVTest.exe              "%DST_DIR%" >nul || exit /b 1
copy /v %TVTEST_BIN_DIR%\TVTest_Image.dll        "%DST_DIR%" >nul || exit /b 1
copy /v %TVTEST_BIN_DIR%\TVTest.chm              "%DST_DIR%" >nul || exit /b 1
copy /v %PLUGIN_BIN_DIR%\*.tvtp                  "%DST_DIR%\Plugins" >nul || exit /b 1
copy /v %PLUGIN_BIN_DIR%\HDUSRemocon_KeyHook.dll "%DST_DIR%\Plugins" >nul || exit /b 1
copy /v doc                                      "%DST_DIR%" >nul || exit /b 1
copy /v data\*.ini                               "%DST_DIR%" >nul || exit /b 1
copy /v %LOGO_DIR%\TVTest_Logo.bmp               "%DST_DIR%" >nul || exit /b 1
copy /v data\Themes                              "%DST_DIR%\Themes" >nul || exit /b 1

rem バージョン情報の取得
for /f "usebackq tokens=2*" %%i in (`findstr /r /c:"^#define VERSION_TEXT_A" src\TVTestVersion.h`) do set VERSION=%%~j
rem コミットの日付を取得
for /f "usebackq tokens=*" %%i in (`git log -1 --format^="%%cd" --date^=format:"%%y%%m%%d"`) do set GIT_DATE=%%i
rem コミットハッシュの取得
for /f "usebackq tokens=*" %%i in (`git rev-parse --short HEAD`) do set GIT_HASH=%%i

set ARCHIVE_SUFFIX=
if /i "%CRT_TYPE%" == "static" set ARCHIVE_SUFFIX=_static
if /i "%CONFIG%"   == "Debug"  set ARCHIVE_SUFFIX=_Debug
set ARCHIVE_NAME=%OUT_DIR%\TVTest_%VERSION%_%GIT_DATE%_%GIT_HASH%_%ARCH%%ARCHIVE_SUFFIX%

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