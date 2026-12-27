@echo off
rem 使い方：https://enctools.com/edcb-build-bat/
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
rem xtne6f|tkntrec
set EDITION=xtne6f
rem ソースのダウンロード先フォルダ
set REPO_DIR=EDCB
rem アーカイブの出力先フォルダ
set OUT_DIR=package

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
    git clone https://github.com/%EDITION%/EDCB.git "%REPO_DIR%" || exit /b 1
)
cd /d "%REPO_DIR%"

rem バージョン情報にコミットハッシュを追加
setlocal
if /i "%TARGET%" == "Clean" (
    call versionhashclean.bat
) else (
    call versionhashgen.bat
)
endlocal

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

rem ビルド
pushd Document
MSBuild EDCB_ALL.VS2015.sln /nologo /m /t:%TARGET% /p:Configuration=%CONFIG%;Platform=%PLATFORM% || exit /b 1
popd

if /i "%TARGET%" == "Clean" exit /b 0

set BIN_DIR=%ARCH%\%CONFIG%
set DST_DIR=%OUT_DIR%\%ARCH%\%CONFIG%

rem 出力先フォルダの準備
if exist "%DST_DIR%" rd /s /q "%DST_DIR%"
md "%DST_DIR%"
md "%DST_DIR%\BonDriver"
md "%DST_DIR%\EdcbPlugIn"
md "%DST_DIR%\HttpPublic"
md "%DST_DIR%\PostBatExamples"
md "%DST_DIR%\RecName"
md "%DST_DIR%\Tools"
md "%DST_DIR%\Write"

rem ファイルの配置
copy /v %BIN_DIR%\*.dll                             "%DST_DIR%" >nul || exit /b 1
copy /v %BIN_DIR%\*.exe                             "%DST_DIR%" >nul || exit /b 1
copy /v %BIN_DIR%\EpgTimer.exe                      "%DST_DIR%\EpgTimerNW.exe" >nul || exit /b 1
copy /v %BIN_DIR%\EdcbPlugIn.tvtp                   "%DST_DIR%\EdcbPlugIn" >nul || exit /b 1
copy /v %BIN_DIR%\EpgTimerPlugIn.tvtp               "%DST_DIR%" >nul || exit /b 1
copy /v %BIN_DIR%\RecName\RecName_Macro.dll         "%DST_DIR%\RecName" >nul || exit /b 1
copy /v %BIN_DIR%\Tools\*.exe                       "%DST_DIR%\Tools" >nul || exit /b 1
copy /v %BIN_DIR%\Write\Write_Default.dll           "%DST_DIR%\Write" >nul || exit /b 1
copy /v %BIN_DIR%\Write\Write_OneService.dll        "%DST_DIR%\EdcbPlugIn" >nul || exit /b 1
copy /v Document\*.txt                              "%DST_DIR%" >nul || exit /b 1
copy /v EdcbPlugIn\EdcbPlugIn\ch2chset.bat          "%DST_DIR%\EdcbPlugIn" >nul || exit /b 1
copy /v EdcbPlugIn\EdcbPlugIn\ch2chset.js           "%DST_DIR%\EdcbPlugIn" >nul || exit /b 1
copy /v EdcbPlugIn\EdcbPlugIn\EdcbPlugIn.ini        "%DST_DIR%\EdcbPlugIn" >nul || exit /b 1
copy /v EdcbPlugIn\EdcbPlugIn\EdcbPlugIn_Readme.txt "%DST_DIR%\EdcbPlugIn" >nul || exit /b 1
copy /v ini                                         "%DST_DIR%" >nul || exit /b 1
xcopy /e /v ini\HttpPublic                          "%DST_DIR%\HttpPublic" >nul || exit /b 1
copy /v ini\PostBatExamples                         "%DST_DIR%\PostBatExamples" >nul || exit /b 1
copy /v Tools\tsidmove_helper.bat                   "%DST_DIR%\Tools" >nul || exit /b 1

rem バージョン情報の取得
for /f "usebackq tokens=2*" %%i in (`findstr /r /c:"^#define EDCB_VERSION_TAG" Common\CommonResource.h`) do set VERSION=%%~j
rem コミットハッシュの取得
for /f "usebackq tokens=*" %%i in (`git rev-parse --short HEAD`) do set GIT_HASH=%%i

set ARCHIVE_SUFFIX=
if /i "%CONFIG%" == "Debug" set ARCHIVE_SUFFIX=_Debug
set ARCHIVE_NAME=%OUT_DIR%\EDCB_%VERSION%_%GIT_HASH%_%ARCH%%ARCHIVE_SUFFIX%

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