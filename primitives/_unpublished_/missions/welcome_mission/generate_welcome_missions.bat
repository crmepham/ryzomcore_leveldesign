@echo off

set LOCDRIVE=l:
set LOC=%LOCDRIVE%\primitives\missions\welcome_mission
set PERL=perl.exe
set DICTPATH=%LOC%\dictionaries
set DICTSUFFIX=dict.txt
set TEMPLATE=%LOC%\template_welcome_mission.primitive
set TEMPLATE_ENCYCLO=%LOC%\template_encyclopedia_mission.primitive
set OUTPUTPATH=%LOC%\output
set OUTPUTPREFIXENCYCLO=encyclopedia_tutorial
set OUTPUTPREFIX=welcome_mission
set OUTPUTSUFFIX=.primitive
set COMPILERDRIVE=c:
set COMPILERPATH=%COMPILERDRIVE%\tools\mission_compiler
set COMPILEREXE=mission_compiler_fe_rd.exe

rem village is indicated to choose the dictionary used
call :GENERATE_ENCYCLOPEDIA_MISSION fyros aegus 

call :GENERATE_VILLAGE fyros aegus
call :GENERATE_VILLAGE fyros kaemon
call :GENERATE_VILLAGE fyros sekovix
call :GENERATE_VILLAGE fyros phyxon
call :GENERATE_VILLAGE fyros galemus

call :GENERATE_ENCYCLOPEDIA_MISSION matis stalli

call :GENERATE_VILLAGE matis stalli
call :GENERATE_VILLAGE matis borea
call :GENERATE_VILLAGE matis nistia
call :GENERATE_VILLAGE matis rosilio
call :GENERATE_VILLAGE matis miani

call :GENERATE_ENCYCLOPEDIA_MISSION tryker aubermouth

call :GENERATE_VILLAGE tryker aubermouth
call :GENERATE_VILLAGE tryker barkdell
call :GENERATE_VILLAGE tryker hobwelly
call :GENERATE_VILLAGE tryker waverton
call :GENERATE_VILLAGE tryker dingleton

call :GENERATE_ENCYCLOPEDIA_MISSION zorai qailo

call :GENERATE_VILLAGE zorai qailo
call :GENERATE_VILLAGE zorai shengwo
call :GENERATE_VILLAGE zorai menxing
call :GENERATE_VILLAGE zorai koizun
call :GENERATE_VILLAGE zorai yinpiang

goto :EOF

:GENERATE_ENCYCLOPEDIA_MISSION
REM %1 : continent name
REM %2 : village name

echo Generating encyclopedia tutorial for %1

%LOCDRIVE%
cd %LOC%
%PERL% batch_replacer.pl %TEMPLATE_ENCYCLO% %OUTPUTPATH%\%OUTPUTPREFIXENCYCLO%_%1%OUTPUTSUFFIX% %DICTPATH%\%1_%2_%DICTSUFFIX%

%COMPILERDRIVE%
cd %COMPILERPATH% 
%COMPILERPATH%\%COMPILEREXE% -c%OUTPUTPATH%\%OUTPUTPREFIXENCYCLO%_%1%OUTPUTSUFFIX%
IF ERRORLEVEL 0 (
	echo %1 encyclopedia tutorial mission succesfully compiled
 	) ELSE (
 	echo COMPILE ERROR in %1 encyclopedia tutorial mission, see %COMPILERPATH%\log.log
 	)
 	
goto :EOF

:GENERATE_VILLAGE
REM %1 : continent name
REM %2 : village name

echo Generating welcome missions for %1 %2

%LOCDRIVE%
cd %LOC%
%PERL% batch_replacer.pl %TEMPLATE% %OUTPUTPATH%\%OUTPUTPREFIX%_%1_%2%OUTPUTSUFFIX% %DICTPATH%\%1_%2_%DICTSUFFIX%

echo Compiling welcome mission for %1 %2

%COMPILERDRIVE%
cd %COMPILERPATH% 
%COMPILERPATH%\%COMPILEREXE% -c%OUTPUTPATH%\%OUTPUTPREFIX%_%1_%2%OUTPUTSUFFIX%
IF ERRORLEVEL 0 (
	echo Village %1 %2 succesfully compiled
 	) ELSE (
 	echo COMPILE ERROR in %1 %2, see %COMPILERPATH%\log.log
 	)

