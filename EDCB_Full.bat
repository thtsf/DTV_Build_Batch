@echo off
rem 使い方：https://enctools.com/edcb-build-bat-full/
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
set LUA=true
set TOOLS=true
set WRITE=true
set EMWUI=true
rem xtne6f|tkntrec
set EDITION=xtne6f
rem ソースのダウンロード先フォルダ
set CLONE_DIR=
rem アーカイブの出力先フォルダ
set OUT_DIR=EDCB\package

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
    if exist EDCB rd /s /q EDCB
    if /i "%B25DEC%" == "true" if exist libaribb25          rd /s /q libaribb25
    if /i "%LUA%"    == "true" if exist lua                 rd /s /q lua
    if /i "%LUA%"    == "true" if exist lua-zlib            rd /s /q lua-zlib
    if /i "%TOOLS%"  == "true" if exist b24tovtt            rd /s /q b24tovtt
    if /i "%TOOLS%"  == "true" if exist psisiarc            rd /s /q psisiarc
    if /i "%TOOLS%"  == "true" if exist psisimux            rd /s /q psisimux
    if /i "%TOOLS%"  == "true" if exist tsmemseg            rd /s /q tsmemseg
    if /i "%TOOLS%"  == "true" if exist tsreadex            rd /s /q tsreadex
    if /i "%WRITE%"  == "true" if exist Write_Multi         rd /s /q Write_Multi
    if /i "%EMWUI%"  == "true" if exist EDCB_Material_WebUI rd /s /q EDCB_Material_WebUI
)
rem ソースのダウンロード
if not exist EDCB git clone https://github.com/%EDITION%/EDCB.git || exit /b 1
if /i "%B25DEC%" == "true" if not exist libaribb25          git clone https://github.com/tkmsst/libaribb25.git || exit /b 1
if /i "%LUA%"    == "true" if not exist lua                 git clone https://github.com/xtne6f/lua.git || exit /b 1
if /i "%LUA%"    == "true" if not exist lua-zlib            git clone https://github.com/xtne6f/lua-zlib.git || exit /b 1
if /i "%TOOLS%"  == "true" if not exist b24tovtt            git clone https://github.com/xtne6f/b24tovtt.git || exit /b 1
if /i "%TOOLS%"  == "true" if not exist psisiarc            git clone https://github.com/xtne6f/psisiarc.git || exit /b 1
if /i "%TOOLS%"  == "true" if not exist psisimux            git clone https://github.com/xtne6f/psisimux.git || exit /b 1
if /i "%TOOLS%"  == "true" if not exist tsmemseg            git clone -b master-with-d https://github.com/xtne6f/tsmemseg.git || exit /b 1
if /i "%TOOLS%"  == "true" if not exist tsreadex            git clone https://github.com/xtne6f/tsreadex.git || exit /b 1
if /i "%WRITE%"  == "true" if not exist Write_Multi         git clone https://github.com/xtne6f/Write_Multi.git || exit /b 1
if /i "%EMWUI%"  == "true" if not exist EDCB_Material_WebUI git clone https://github.com/EMWUI/EDCB_Material_WebUI.git || exit /b 1

rem バージョン情報にコミットハッシュを追加
setlocal
cd EDCB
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

rem プラットフォームツールセットの設定
if "%VisualStudioVersion%" == "18.0" (
    set TOOLSET=v145
) else if "%VisualStudioVersion%" == "17.0" (
    set TOOLSET=v143
) else if "%VisualStudioVersion%" == "16.0" (
    set TOOLSET=v142
) else (
    set TOOLSET=v141
)

rem Windows SDKバージョンの設定
if "%VisualStudioVersion%" == "15.0" (
    set WINDOWS_SDK=10.0.17763.0
) else (
    set WINDOWS_SDK=10.0
)

rem EDCBのビルド
pushd EDCB\Document
MSBuild EDCB_ALL.VS2015.sln /nologo /m /t:%TARGET% /p:Configuration=%CONFIG%;Platform=%PLATFORM% || exit /b 1
popd

if /i "%B25DEC%" == "true" (
    rem B25Decoder（libaribb25）のビルド
    pushd libaribb25
    MSBuild arib_std_b25.sln /nologo /m /t:%TARGET% /p:Configuration=%CONFIG%;Platform=%PLATFORM%;PlatformToolset=%TOOLSET%;WindowsTargetPlatformVersion=%WINDOWS_SDK% || exit /b 1
    popd
)

if /i "%LUA%" == "true" (
    rem luaのビルド
    pushd lua
    MSBuild lua52.sln /nologo /m /t:%TARGET% /p:Configuration=%CONFIG%;Platform=%ARCH% || exit /b 1
    popd

    rem lua-zlibのビルド
    pushd lua-zlib
    MSBuild zlib52.sln /nologo /m /t:%TARGET% /p:Configuration=%CONFIG%;Platform=%ARCH% || exit /b 1
    popd
)

if /i "%TOOLS%" == "true" (
    rem b24tovttのビルド
    pushd b24tovtt
    MSBuild b24tovtt.sln /nologo /m /t:%TARGET% /p:Configuration=%CONFIG%;Platform=%ARCH%;PlatformToolset=%TOOLSET% || exit /b 1
    popd

    rem psisiarcのビルド
    pushd psisiarc
    MSBuild psisiarc.sln /nologo /m /t:%TARGET% /p:Configuration=%CONFIG%;Platform=%ARCH%;PlatformToolset=%TOOLSET% || exit /b 1
    popd

    rem psisimuxのビルド
    pushd psisimux
    MSBuild psisimux.sln /nologo /m /t:%TARGET% /p:Configuration=%CONFIG%;Platform=%ARCH% || exit /b 1
    popd

    rem tsmemsegのビルド
    pushd tsmemseg
    MSBuild tsmemseg.sln /nologo /m /t:%TARGET% /p:Configuration=%CONFIG%;Platform=%ARCH% || exit /b 1
    popd

    rem tsreadexのビルド
    pushd tsreadex
    MSBuild tsreadex.sln /nologo /m /t:%TARGET% /p:Configuration=%CONFIG%;Platform=%ARCH% || exit /b 1
    popd
)

if /i "%WRITE%" == "true" (
    rem Write_Multiのビルド
    pushd Write_Multi
    MSBuild Write_Multi.sln /nologo /m /t:%TARGET% /p:Configuration=%CONFIG%;Platform=%ARCH%;PlatformToolset=%TOOLSET%;WindowsTargetPlatformVersion=%WINDOWS_SDK% || exit /b 1
    popd
)

if /i "%TARGET%" == "Clean" exit /b 0

set BIN_DIR=%ARCH%\%CONFIG%
if /i "%ARCH%" == "x86" (
    set ARCH_BIN_DIR=%CONFIG%
) else (
    set ARCH_BIN_DIR=%BIN_DIR%
)
set DST_DIR=%OUT_DIR%\%ARCH%\%CONFIG%

rem 出力先フォルダの準備
if exist "%DST_DIR%" rd /s /q "%DST_DIR%"
md "%DST_DIR%"
md "%DST_DIR%\BonDriver"
md "%DST_DIR%\EdcbPlugIn"
md "%DST_DIR%\HttpPublic"
md "%DST_DIR%\PostBatExamples"
md "%DST_DIR%\RecName"
md "%DST_DIR%\Setting"
md "%DST_DIR%\Tools"
md "%DST_DIR%\Write"

rem ファイルの配置
copy /v EDCB\%BIN_DIR%\*.dll                             "%DST_DIR%" >nul || exit /b 1
copy /v EDCB\%BIN_DIR%\*.exe                             "%DST_DIR%" >nul || exit /b 1
copy /v EDCB\%BIN_DIR%\EpgTimer.exe                      "%DST_DIR%\EpgTimerNW.exe" >nul || exit /b 1
copy /v EDCB\%BIN_DIR%\EdcbPlugIn.tvtp                   "%DST_DIR%\EdcbPlugIn" >nul || exit /b 1
copy /v EDCB\%BIN_DIR%\EpgTimerPlugIn.tvtp               "%DST_DIR%" >nul || exit /b 1
copy /v EDCB\%BIN_DIR%\RecName\RecName_Macro.dll         "%DST_DIR%\RecName" >nul || exit /b 1
copy /v EDCB\%BIN_DIR%\Tools\*.exe                       "%DST_DIR%\Tools" >nul || exit /b 1
copy /v EDCB\%BIN_DIR%\Write\Write_Default.dll           "%DST_DIR%\Write" >nul || exit /b 1
copy /v EDCB\%BIN_DIR%\Write\Write_OneService.dll        "%DST_DIR%\EdcbPlugIn" >nul || exit /b 1
copy /v EDCB\Document\*.txt                              "%DST_DIR%" >nul || exit /b 1
copy /v EDCB\EdcbPlugIn\EdcbPlugIn\ch2chset.bat          "%DST_DIR%\EdcbPlugIn" >nul || exit /b 1
copy /v EDCB\EdcbPlugIn\EdcbPlugIn\ch2chset.js           "%DST_DIR%\EdcbPlugIn" >nul || exit /b 1
copy /v EDCB\EdcbPlugIn\EdcbPlugIn\EdcbPlugIn.ini        "%DST_DIR%\EdcbPlugIn" >nul || exit /b 1
copy /v EDCB\EdcbPlugIn\EdcbPlugIn\EdcbPlugIn_Readme.txt "%DST_DIR%\EdcbPlugIn" >nul || exit /b 1
copy /v EDCB\ini                                         "%DST_DIR%" >nul || exit /b 1
xcopy /e /v EDCB\ini\HttpPublic                          "%DST_DIR%\HttpPublic" >nul || exit /b 1
copy /v EDCB\ini\PostBatExamples                         "%DST_DIR%\PostBatExamples" >nul || exit /b 1
copy /v EDCB\Tools\tsidmove_helper.bat                   "%DST_DIR%\Tools" >nul || exit /b 1
if /i "%B25DEC%" == "true" (
    copy /v libaribb25\%PLATFORM%\%CONFIG%\libaribb25.dll "%DST_DIR%\B25Decoder.dll" >nul || exit /b 1
)
if /i "%LUA%" == "true" (
    copy /v lua\%ARCH_BIN_DIR%\lua52.dll       "%DST_DIR%" >nul || exit /b 1
    copy /v lua-zlib\%ARCH_BIN_DIR%\zlib52.dll "%DST_DIR%" >nul || exit /b 1
)
if /i "%TOOLS%" == "true" (
    copy /v b24tovtt\%ARCH_BIN_DIR%\b24tovtt.exe "%DST_DIR%\Tools" >nul || exit /b 1
    copy /v psisiarc\%ARCH_BIN_DIR%\psisiarc.exe "%DST_DIR%\Tools" >nul || exit /b 1
    copy /v psisimux\%ARCH_BIN_DIR%\psisimux.exe "%DST_DIR%\Tools" >nul || exit /b 1
    copy /v tsmemseg\%ARCH_BIN_DIR%\tsmemseg.exe "%DST_DIR%\Tools" >nul || exit /b 1
    copy /v tsreadex\%ARCH_BIN_DIR%\tsreadex.exe "%DST_DIR%\Tools" >nul || exit /b 1
    copy /v tsreadex\%ARCH_BIN_DIR%\tsreadex.exe "%DST_DIR%\Tools\edcbnosuspend.exe" >nul || exit /b 1
)
if /i "%WRITE%" == "true" (
    copy /v Write_Multi\%ARCH_BIN_DIR%\Write_Multi.dll "%DST_DIR%\EdcbPlugIn" >nul || exit /b 1
)
if /i "%EMWUI%" == "true" (
    xcopy /e /v EDCB_Material_WebUI\HttpPublic "%DST_DIR%\HttpPublic" >nul || exit /b 1
    copy /v EDCB_Material_WebUI\Setting        "%DST_DIR%\Setting" >nul || exit /b 1
    copy /v EDCB_Material_WebUI\README.md      "%DST_DIR%\Readme_EMWUI.md" >nul || exit /b 1
)

pushd EDCB
rem バージョン情報の取得
for /f "usebackq tokens=2*" %%i in (`findstr /r /c:"^#define EDCB_VERSION_TAG" Common\CommonResource.h`) do set VERSION=%%~j
rem コミットハッシュの取得
for /f "usebackq tokens=*" %%i in (`git rev-parse --short HEAD`) do set GIT_HASH=%%i
popd

set ARCHIVE_SUFFIX=
if /i "%CONFIG%" == "Debug" set ARCHIVE_SUFFIX=_Debug
set ARCHIVE_NAME=%OUT_DIR%\EDCB_full_%VERSION%_%GIT_HASH%_%ARCH%%ARCHIVE_SUFFIX%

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