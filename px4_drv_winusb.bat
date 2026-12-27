@echo off
rem 使い方：https://enctools.com/px4-drv-winusb-build-bat/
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
rem nns779|tsukumijima
set EDITION=tsukumijima
rem ソースのダウンロード先フォルダ
set REPO_DIR=px4_drv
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
    git clone https://github.com/%EDITION%/px4_drv.git "%REPO_DIR%" || exit /b 1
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
    set BUILD_CONFIG=%CONFIG%-static
) else (
    set BUILD_CONFIG=%CONFIG%
)

rem ビルド
pushd winusb
MSBuild px4_winusb.sln /nologo /m /t:%TARGET% /p:Configuration=%BUILD_CONFIG%;Platform=%ARCH%;PlatformToolset=%TOOLSET% || exit /b 1
popd

if /i "%TARGET%" == "Clean" exit /b 0

set BIN_DIR=winusb\build\%ARCH%\%BUILD_CONFIG%
set DST_DIR=%OUT_DIR%\%ARCH%\%CONFIG%

rem 出力先フォルダの準備
if exist "%DST_DIR%" rd /s /q "%DST_DIR%"
md "%DST_DIR%"
md "%DST_DIR%\BonDriver_PX4"
md "%DST_DIR%\inf"

rem ファイルの配置
copy /v %BIN_DIR%\*.dll           "%DST_DIR%\BonDriver_PX4" >nul || exit /b 1
copy /v %BIN_DIR%\*.exe           "%DST_DIR%\BonDriver_PX4" >nul || exit /b 1
copy /v winusb\pkg\BonDriver_PX4  "%DST_DIR%\BonDriver_PX4" >nul || exit /b 1
copy /v winusb\pkg\DriverHost_PX4 "%DST_DIR%\BonDriver_PX4" >nul || exit /b 1
copy /v winusb\pkg\inf            "%DST_DIR%\inf" >nul || exit /b 1
copy /v fwtool\fwinfo.tsv         "%DST_DIR%\BonDriver_PX4" >nul || exit /b 1
copy /v README.md                 "%DST_DIR%" >nul || exit /b 1

rem バージョン情報の取得
for /f "usebackq tokens=2*" %%i in (`findstr /r /c:"^#define PX4_DRV_VERSION" driver\driver_module.h`) do set VERSION=%%~j
rem コミットの日付を取得
for /f "usebackq tokens=*" %%i in (`git log -1 --format^="%%cd" --date^=format:"%%y%%m%%d"`) do set GIT_DATE=%%i
rem コミットハッシュの取得
for /f "usebackq tokens=*" %%i in (`git rev-parse --short HEAD`) do set GIT_HASH=%%i

set ARCHIVE_SUFFIX=
if /i "%CRT_TYPE%" == "static" set ARCHIVE_SUFFIX=_static
if /i "%CONFIG%"   == "Debug"  set ARCHIVE_SUFFIX=_Debug
set ARCHIVE_NAME=%OUT_DIR%\px4_drv_winusb_%VERSION%_%GIT_DATE%_%GIT_HASH%_%ARCH%%ARCHIVE_SUFFIX%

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