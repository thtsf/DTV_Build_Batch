@echo off
rem 使い方：https://enctools.com/tvtest-build-bat-full/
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
rem true|false
set TVCAS=true
set BON_UDP=true
set VIDEO_DEC=true
set TVTPLAY=true
set NICOJK=true
set TVCAPTION=true
set TVTDATA=false
set TVTCOMMENT=false
set TTREC=false
set NXKAKOLOG=false
set ANNICT_REC=false
rem ソースのダウンロード先フォルダ
set CLONE_DIR=
rem アーカイブの出力先フォルダ
set OUT_DIR=TVTest\package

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
    if exist TVTest rd /s /q TVTest
    if /i "%TVCAS%"      == "true" if exist CasProcessor           rd /s /q CasProcessor
    if /i "%TVCAS%"      == "true" if exist TvCas                  rd /s /q TvCas
    if /i "%BON_UDP%"    == "true" if exist BonDriver_UDP-TCP      rd /s /q BonDriver_UDP-TCP
    if /i "%VIDEO_DEC%"  == "true" if exist TVTestVideoDecoder     rd /s /q TVTestVideoDecoder
    if /i "%TVTPLAY%"    == "true" if exist TvtPlay                rd /s /q TvtPlay
    if /i "%NICOJK%"     == "true" if exist NicoJK                 rd /s /q NicoJK
    if /i "%NICOJK%"     == "true" if exist jkcnsl                 rd /s /q jkcnsl
    if /i "%TVCAPTION%"  == "true" if exist TVCaptionMod2          rd /s /q TVCaptionMod2
    if /i "%TVTDATA%"    == "true" if exist TVTDataBroadcastingWV2 rd /s /q TVTDataBroadcastingWV2
    if /i "%TVTCOMMENT%" == "true" if exist TVTComment             rd /s /q TVTComment
    if /i "%TTREC%"      == "true" if exist TTRec                  rd /s /q TTRec
    if /i "%NXKAKOLOG%"  == "true" if exist NXKakolog              rd /s /q NXKakolog
    if /i "%ANNICT_REC%" == "true" if exist TVTestAnnictRecorder   rd /s /q TVTestAnnictRecorder
)
rem ソースのダウンロード
if not exist TVTest git clone -b develop --recursive https://github.com/DBCTRADO/TVTest.git || exit /b 1
if /i "%TVCAS%"      == "true" if not exist CasProcessor           git clone https://github.com/logue/CasProcessor.git || exit /b 1
if /i "%TVCAS%"      == "true" if not exist TvCas                  git clone https://github.com/logue/TvCas.git || exit /b 1
if /i "%BON_UDP%"    == "true" if not exist BonDriver_UDP-TCP      git clone https://github.com/AngieKawai-4649/BonDriver_UDP-TCP.git || exit /b 1
if /i "%VIDEO_DEC%"  == "true" if not exist TVTestVideoDecoder     git clone https://github.com/DBCTRADO/TVTestVideoDecoder.git || exit /b 1
if /i "%TVTPLAY%"    == "true" if not exist TvtPlay                git clone -b work-plus https://github.com/xtne6f/TvtPlay.git || exit /b 1
if /i "%NICOJK%"     == "true" if not exist NicoJK                 git clone https://github.com/xtne6f/NicoJK.git || exit /b 1
if /i "%NICOJK%"     == "true" if not exist jkcnsl                 git clone https://github.com/xtne6f/jkcnsl.git || exit /b 1
if /i "%TVCAPTION%"  == "true" if not exist TVCaptionMod2          git clone https://github.com/xtne6f/TVCaptionMod2.git || exit /b 1
if /i "%TVTDATA%"    == "true" if not exist TVTDataBroadcastingWV2 git clone https://github.com/otya128/TVTDataBroadcastingWV2.git || exit /b 1
if /i "%TVTCOMMENT%" == "true" if not exist TVTComment             git clone --recursive https://github.com/noriokun4649/TVTComment.git || exit /b 1
if /i "%TTREC%"      == "true" if not exist TTRec                  git clone https://github.com/xtne6f/TTRec.git || exit /b 1
if /i "%NXKAKOLOG%"  == "true" if not exist NXKakolog              git clone https://github.com/xtne6f/NXKakolog.git || exit /b 1
if /i "%ANNICT_REC%" == "true" if not exist TVTestAnnictRecorder   git clone https://github.com/SlashNephy/TVTestAnnictRecorder.git || exit /b 1

if /i "%TVCAS%" == "true" (
    copy /v /y TVTest\src\TVTestInterface.h CasProcessor >nul || exit /b 1
    copy /v /y TVTest\src\TVTestPlugin.h    CasProcessor >nul || exit /b 1
)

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

rem LibISDBとTVTestのソリューション構成の設定
if /i "%CRT_TYPE%" == "dynamic" (
    set TVTEST_CONFIG=%CONFIG%_MD
) else (
    set TVTEST_CONFIG=%CONFIG%
)

rem TVTest同梱プラグインのソリューション構成の設定
if /i "%CRT_TYPE%" == "static" (
    set PLUGIN_CONFIG=%CONFIG%_static
) else (
    set PLUGIN_CONFIG=%CONFIG%
)

rem LibISDBのビルド
pushd TVTest\src\LibISDB\Projects
MSBuild LibISDB.sln /nologo /m /t:%TARGET% /p:Configuration=%TVTEST_CONFIG%;Platform=%ARCH% || exit /b 1
popd

rem TVTestのビルド
pushd TVTest\src
MSBuild TVTest.sln /nologo /m /t:%TARGET% /p:Configuration=%TVTEST_CONFIG%;Platform=%PLATFORM% || exit /b 1
popd

rem TVTest同梱プラグインのビルド
pushd TVTest\sdk\Samples
MSBuild Samples.sln /nologo /m /t:%TARGET% /p:Configuration=%PLUGIN_CONFIG%;Platform=%PLATFORM% || exit /b 1
popd

if /i "%TVCAS%" == "true" (
    rem CasProcessorのビルド
    pushd CasProcessor
    MSBuild CasProcessor.sln /nologo /m /t:%TARGET% /p:Configuration=%CONFIG%;Platform=%PLATFORM%;PlatformToolset=%TOOLSET%;WindowsTargetPlatformVersion=10.0 || exit /b 1
    popd

    rem B25.tvcasのビルド
    pushd TvCas
    MSBuild TvCas.sln /nologo /m /t:%TARGET% /p:Configuration=%CONFIG%;Platform=%ARCH%;PlatformToolset=%TOOLSET%;WindowsTargetPlatformVersion=10.0 || exit /b 1
    popd
)

if /i "%BON_UDP%" == "true" (
    rem BonDriver_UDP-TCPのビルド
    pushd BonDriver_UDP-TCP\BonDriver_UDP-TCP
    MSBuild BonDriver_UDP-TCP.sln /nologo /m /t:%TARGET% /p:Configuration=%CONFIG%;Platform=%ARCH%;PlatformToolset=%TOOLSET% || exit /b 1
    popd
)

if /i "%VIDEO_DEC%" == "true" (
    rem TVTestVideoDecoderのビルド
    pushd TVTestVideoDecoder\src
    MSBuild TVTestVideoDecoder.sln /nologo /m /t:%TARGET% /p:Configuration=%CONFIG%;Platform=%PLATFORM% || exit /b 1
    popd
)

if /i "%TVTPLAY%" == "true" (
    rem TvtPlayのビルド
    pushd TvtPlay\src
    MSBuild TvtPlay.sln /nologo /m /t:%TARGET% /p:Configuration=%CONFIG%;Platform=%PLATFORM% || exit /b 1
    popd

    rem BonDriver_Pipeのビルド
    pushd TvtPlay\BonDriver_Pipe_src
    MSBuild BonDriver_Pipe.sln /nologo /m /t:%TARGET% /p:Configuration=%CONFIG%;Platform=%PLATFORM% || exit /b 1
    popd

    rem TvtAudioStretchFilterに必要なBaseClassesのビルド
    pushd TvtPlay\TvtAudioStretchFilter_src\baseclasses
    MSBuild BaseClasses_VC14.sln /nologo /m /t:%TARGET% /p:Configuration=%CONFIG%;Platform=%PLATFORM% || exit /b 1
    popd

    rem TvtAudioStretchFilterに必要なSoundTouchのビルド
    pushd TvtPlay\TvtAudioStretchFilter_src\soundtouch\source\SoundTouch
    MSBuild SoundTouch.sln /nologo /m /t:%TARGET% /p:Configuration=%CONFIG%;Platform=%PLATFORM% || exit /b 1
    popd

    rem TvtAudioStretchFilterのビルド
    pushd TvtPlay\TvtAudioStretchFilter_src
    MSBuild TvtAudioStretchFilter.sln /nologo /m /t:%TARGET% /p:Configuration=%CONFIG%;Platform=%PLATFORM% || exit /b 1
    popd
)

if /i "%NICOJK%" == "true" (
    rem NicoJKのビルド
    pushd NicoJK
    MSBuild NicoJK.sln /nologo /m /t:%TARGET% /p:Configuration=%CONFIG%;Platform=%PLATFORM% || exit /b 1
    popd

    rem jkcnslのビルド
    pushd jkcnsl || exit /b 1
    if /i not "%TARGET%" == "Build" (
        if exist bin                   rd /s /q bin
        if exist obj                   rd /s /q obj
        if exist JkcnslLoginWindow\bin rd /s /q JkcnslLoginWindow\bin
        if exist JkcnslLoginWindow\obj rd /s /q JkcnslLoginWindow\obj
    )
    if /i not "%TARGET%" == "Clean" (
        set DOTNET_CLI_TELEMETRY_OPTOUT=1
        dotnet publish jkcnsl.csproj -c %CONFIG% -r win-%ARCH% --self-contained true /p:Platform=AnyCPU;PublishSingleFile=true;PublishTrimmed=true || exit /b 1
        dotnet publish JkcnslLoginWindow\JkcnslLoginWindow.csproj -c %CONFIG% -r win-%ARCH% --self-contained true /p:Platform=AnyCPU;PublishSingleFile=true;IncludeNativeLibrariesForSelfExtract=true || exit /b 1
    )
    popd
)

if /i "%TVCAPTION%" == "true" (
    rem TVCaptionMod2に必要なCaptionのビルド
    pushd TVCaptionMod2\Caption_src
    MSBuild Caption.sln /nologo /m /t:%TARGET% /p:Configuration=%CONFIG%;Platform=%PLATFORM%;PlatformToolset=%TOOLSET% || exit /b 1
    popd

    rem TVCaptionMod2（TVCaption2）のビルド
    pushd TVCaptionMod2\src
    MSBuild TVCaption2.sln /nologo /m /t:%TARGET% /p:Configuration=%CONFIG%;Platform=%PLATFORM%;PlatformToolset=%TOOLSET% || exit /b 1
    popd
)

rem TVTDataBroadcastingWV2に埋め込むバージョン情報の取得
if /i "%TVTDATA%" == "true" for /f "usebackq tokens=*" %%i in (`git -C TVTDataBroadcastingWV2 log -1 --abbrev^=12 --format^="%%cd-%%h" --date^=format:"%%Y-%%m-%%d-%%H-%%M-%%S"`) do set TVTDATA_VERSION=%%i-%ARCH%

if /i "%TVTDATA%" == "true" (
    rem TVTDataBroadcastingWV2のビルド
    pushd TVTDataBroadcastingWV2
    MSBuild TVTDataBroadcastingWV2.sln /nologo /m /t:%TARGET% /restore /p:Configuration=%CONFIG%;Platform=%ARCH%;PlatformToolset=%TOOLSET%;RestorePackagesConfig=true "/p:TVTDataBroadcastingWV2Version=L\" ^(%TVTDATA_VERSION%^)\"" || exit /b 1
    popd

    rem TVTDataBroadcastingWV2に必要なweb-bmlのビルド
    pushd TVTDataBroadcastingWV2\browser
    if /i not "%TARGET%" == "Build" if exist dist\TVTDataBroadcastingWV2.js del dist\TVTDataBroadcastingWV2.js
    if /i not "%TARGET%" == "Clean" if not exist dist\TVTDataBroadcastingWV2.js (
        call npm ci --allow-remote=all || exit /b 1
        call npm run build || exit /b 1
    )
    popd
)

if /i "%TVTCOMMENT%" == "true" (
    rem TVTCommentのビルド
    pushd TVTComment
    if /i not "%TARGET%" == "Build" (
        if exist TVTComment\bin rd /s /q TVTComment\bin
        if exist TVTComment\obj rd /s /q TVTComment\obj
    )
    if /i not "%TARGET%" == "Clean" (
        dotnet publish TVTComment\TVTComment.csproj -c %CONFIG% /p:Platform=AnyCPU;PublishProfile=%CONFIG%Profile || exit /b 1
    )
    MSBuild Viewer\Viewer.vcxproj /nologo /m /t:%TARGET% /p:Configuration=%CONFIG%;Platform=%PLATFORM%;PlatformToolset=%TOOLSET% || exit /b 1
    popd
)

if /i "%TTREC%" == "true" (
    rem TTRecのビルド
    pushd TTRec\src
    MSBuild TTRec.VS2015.sln /nologo /m /t:%TARGET% /p:Configuration=%CONFIG%;Platform=%ARCH%;PlatformToolset=%TOOLSET% || exit /b 1
    popd
)

if /i "%NXKAKOLOG%" == "true" (
    rem NXKakologのビルド
    pushd NXKakolog\src
    MSBuild NXKakolog.sln /nologo /m /t:%TARGET% /p:Configuration=%CONFIG%;Platform=%ARCH%;PlatformToolset=%TOOLSET% || exit /b 1
    popd
)

if /i "%ANNICT_REC%" == "true" (
    rem TVTestAnnictRecorderのビルド
    pushd TVTestAnnictRecorder
    MSBuild TVTestAnnictRecorder.sln /nologo /m /t:%TARGET% /p:Configuration=%CONFIG%;Platform=%ARCH%;PlatformToolset=%TOOLSET% "/p:ForceImportAfterCppProps=%VCPKG_ROOT%\scripts\buildsystems\msbuild\vcpkg.props" "/p:ForceImportAfterCppTargets=%VCPKG_ROOT%\scripts\buildsystems\msbuild\vcpkg.targets" || exit /b 1
    popd
)

if /i "%TARGET%" == "Clean" exit /b 0

set TVTEST_BIN_DIR=src\%PLATFORM%\%TVTEST_CONFIG%
set PLUGIN_BIN_DIR=sdk\Samples\%PLATFORM%\%PLUGIN_CONFIG%
set BIN_DIR=%PLATFORM%\%CONFIG%
if /i "%ARCH%" == "x86" (
    set LOGO_DIR=data
    set ARCH_BIN_DIR=%CONFIG%
) else (
    set LOGO_DIR=data\Data_x64
    set ARCH_BIN_DIR=%BIN_DIR%
)
set DST_DIR=%OUT_DIR%\%ARCH%\%CONFIG%

rem 出力先フォルダの準備
if exist "%DST_DIR%" rd /s /q "%DST_DIR%"
md "%DST_DIR%"
md "%DST_DIR%\Plugins"
md "%DST_DIR%\Themes"
if /i "%NICOJK%"     == "true" md "%DST_DIR%\Plugins\NicoJK"
if /i "%TVTDATA%"    == "true" md "%DST_DIR%\Plugins\TVTDataBroadcastingWV2\resources\dist"
if /i "%TVTCOMMENT%" == "true" md "%DST_DIR%\Plugins\TvtComment"

rem ファイルの配置
copy /v TVTest\%TVTEST_BIN_DIR%\TVTest.exe              "%DST_DIR%" >nul || exit /b 1
copy /v TVTest\%TVTEST_BIN_DIR%\TVTest_Image.dll        "%DST_DIR%" >nul || exit /b 1
copy /v TVTest\%TVTEST_BIN_DIR%\TVTest.chm              "%DST_DIR%" >nul || exit /b 1
copy /v TVTest\%PLUGIN_BIN_DIR%\*.tvtp                  "%DST_DIR%\Plugins" >nul || exit /b 1
copy /v TVTest\%PLUGIN_BIN_DIR%\HDUSRemocon_KeyHook.dll "%DST_DIR%\Plugins" >nul || exit /b 1
copy /v TVTest\doc                                      "%DST_DIR%" >nul || exit /b 1
copy /v TVTest\data\*.ini                               "%DST_DIR%" >nul || exit /b 1
copy /v TVTest\%LOGO_DIR%\TVTest_Logo.bmp               "%DST_DIR%" >nul || exit /b 1
copy /v TVTest\data\Themes                              "%DST_DIR%\Themes" >nul || exit /b 1
if /i "%TVCAS%" == "true" (
    copy /v CasProcessor\%BIN_DIR%\CasProcessor.tvtp "%DST_DIR%\Plugins" >nul || exit /b 1
    copy /v TvCas\%BIN_DIR%\B25.tvcas                "%DST_DIR%" >nul || exit /b 1
)
if /i "%BON_UDP%" == "true" (
    copy /v BonDriver_UDP-TCP\BonDriver_UDP-TCP\%BIN_DIR%\*.dll   "%DST_DIR%" >nul || exit /b 1
    copy /v BonDriver_UDP-TCP\BonDriver_UDP-TCP\BonDriver_UDP.txt "%DST_DIR%" >nul || exit /b 1
)
if /i "%VIDEO_DEC%" == "true" (
    copy /v TVTestVideoDecoder\src\%BIN_DIR%\TVTestVideoDecoder.ax "%DST_DIR%" >nul || exit /b 1
    copy /v TVTestVideoDecoder\doc\TVTestVideoDecoder.txt          "%DST_DIR%" >nul || exit /b 1
)
if /i "%TVTPLAY%" == "true" (
    copy /v TvtPlay\src\%ARCH_BIN_DIR%\TvtPlay.tvtp                                   "%DST_DIR%\Plugins" >nul || exit /b 1
    copy /v TvtPlay\src\Buttons24.bmp                                                 "%DST_DIR%\Plugins\TvtPlay_Buttons24.bmp" >nul || exit /b 1
    copy /v TvtPlay\src\Buttons32.bmp                                                 "%DST_DIR%\Plugins\TvtPlay_Buttons32.bmp" >nul || exit /b 1
    copy /v TvtPlay\BonDriver_Pipe_src\%ARCH_BIN_DIR%\BonDriver_Pipe.dll              "%DST_DIR%" >nul || exit /b 1
    copy /v TvtPlay\TvtAudioStretchFilter_src\%ARCH_BIN_DIR%\TvtAudioStretchFilter.ax "%DST_DIR%" >nul || exit /b 1
    copy /v TvtPlay\TvtPlay_Readme.txt                                                "%DST_DIR%\Plugins" >nul || exit /b 1
)
if /i "%NICOJK%" == "true" (
    copy /v NicoJK\%ARCH_BIN_DIR%\*.exe                                                                    "%DST_DIR%\Plugins\NicoJK" >nul || exit /b 1
    copy /v NicoJK\%ARCH_BIN_DIR%\NicoJK.tvtp                                                              "%DST_DIR%\Plugins" >nul || exit /b 1
    copy /v NicoJK\NicoJK.ini                                                                              "%DST_DIR%\Plugins" >nul || exit /b 1
    copy /v NicoJK\Readme.txt                                                                              "%DST_DIR%\Plugins\NicoJK_Readme.txt" >nul || exit /b 1
    copy /v jkcnsl\bin\%CONFIG%\net10.0\win-%ARCH%\publish\jkcnsl.exe                                      "%DST_DIR%" >nul || exit /b 1
    copy /v jkcnsl\JkcnslLoginWindow\bin\%CONFIG%\net10.0-windows\win-%ARCH%\publish\JkcnslLoginWindow.exe "%DST_DIR%" >nul || exit /b 1
    copy /v jkcnsl\Readme.txt                                                                              "%DST_DIR%\jkcnsl.txt" >nul || exit /b 1
)
if /i "%TVCAPTION%" == "true" (
    copy /v TVCaptionMod2\src\%ARCH_BIN_DIR%\TVCaptionMod2.tvtp "%DST_DIR%\Plugins" >nul || exit /b 1
    copy /v TVCaptionMod2\TVCaptionMod2_Readme.txt              "%DST_DIR%\Plugins" >nul || exit /b 1
)
if /i "%TVTDATA%" == "true" (
    copy /v TVTDataBroadcastingWV2\%ARCH_BIN_DIR%\TVTDataBroadcastingWV2.tvtp "%DST_DIR%\Plugins" >nul || exit /b 1
    copy /v TVTDataBroadcastingWV2\browser\dist\TVTDataBroadcastingWV2.js     "%DST_DIR%\Plugins\TVTDataBroadcastingWV2\resources\dist" >nul || exit /b 1
    copy /v TVTDataBroadcastingWV2\browser\node_modules\web-bml-fonts\*.woff2 "%DST_DIR%\Plugins\TVTDataBroadcastingWV2\resources\dist" >nul || exit /b 1
    copy /v TVTDataBroadcastingWV2\browser\TVTDataBroadcastingWV2.html        "%DST_DIR%\Plugins\TVTDataBroadcastingWV2\resources" >nul || exit /b 1
    copy /v TVTDataBroadcastingWV2\README.md                                  "%DST_DIR%\Plugins\TVTDataBroadcastingWV2_Readme.md" >nul || exit /b 1
)
if /i "%TVTCOMMENT%" == "true" (
    copy /v TVTComment\Viewer\%BIN_DIR%\TvtComment.tvtp                               "%DST_DIR%\Plugins" >nul || exit /b 1
    copy /v TVTComment\TVTComment\bin\%CONFIG%\net10.0-windows\publish\TvtComment.exe "%DST_DIR%\Plugins\TvtComment" >nul || exit /b 1
    copy /v TVTComment\TVTComment\Data                                                "%DST_DIR%\Plugins\TvtComment" >nul || exit /b 1
    copy /v TVTComment\Viewer\TvtComment.ini                                          "%DST_DIR%\Plugins" >nul || exit /b 1
    copy /v TVTComment\README.md                                                      "%DST_DIR%\Plugins\TvtComment_Readme.md" >nul || exit /b 1
    copy /v TVTComment\CHANGELOG.md                                                   "%DST_DIR%\Plugins\TvtComment_Changelog.md" >nul || exit /b 1
)
if /i "%TTREC%" == "true" (
    copy /v TTRec\src\%ARCH_BIN_DIR%\TTRec.tvtp "%DST_DIR%\Plugins" >nul || exit /b 1
    copy /v TTRec\TTRec_Exec.bat                "%DST_DIR%\Plugins" >nul || exit /b 1
    copy /v TTRec\TTRec_Exec.vbs                "%DST_DIR%\Plugins" >nul || exit /b 1
    copy /v TTRec\TTRec_Readme.txt              "%DST_DIR%\Plugins" >nul || exit /b 1
)
if /i "%NXKAKOLOG%" == "true" (
    copy /v NXKakolog\src\%ARCH_BIN_DIR%\NXKakolog.tvtp "%DST_DIR%\Plugins" >nul || exit /b 1
    copy /v NXKakolog\Readme.txt                        "%DST_DIR%\Plugins\NXKakolog_Readme.txt" >nul || exit /b 1
)
if /i "%ANNICT_REC%" == "true" (
    copy /v TVTestAnnictRecorder\%ARCH%\%CONFIG%\*.dll               "%DST_DIR%" >nul || exit /b 1
    copy /v TVTestAnnictRecorder\%ARCH%\%CONFIG%\AnnictRecorder.tvtp "%DST_DIR%\Plugins" >nul || exit /b 1
    copy /v TVTestAnnictRecorder\AnnictRecorder.ini                  "%DST_DIR%\Plugins" >nul || exit /b 1
    copy /v TVTestAnnictRecorder\README.md                           "%DST_DIR%\Plugins\AnnictRecorder_Readme.md" >nul || exit /b 1
)

pushd TVTest
rem バージョン情報の取得
for /f "usebackq tokens=2*" %%i in (`findstr /r /c:"^#define VERSION_TEXT_A" src\TVTestVersion.h`) do set VERSION=%%~j
rem コミットの日付とハッシュの取得
for /f "usebackq tokens=*" %%i in (`git log -1 --format^="%%cd_%%h" --date^=format:"%%y%%m%%d"`) do set GIT_VERSION=%%i
popd

set ARCHIVE_SUFFIX=
if /i "%CRT_TYPE%" == "static" set ARCHIVE_SUFFIX=_static
if /i "%CONFIG%"   == "Debug"  set ARCHIVE_SUFFIX=_Debug
set ARCHIVE_NAME=%OUT_DIR%\TVTest_full_%VERSION%_%GIT_VERSION%_%ARCH%%ARCHIVE_SUFFIX%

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