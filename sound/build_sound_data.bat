@echo off

REM ---------------------------------------------------------------
REM Script to build the sound.bnp on server/sound/ryzom_data_packed
REM ---------------------------------------------------------------


echo Building sound.bnp...
echo NB : You must have launch the client to update the packed sheet 
echo      before running this script.

REM set SRC_DIR=R:\code\ryzom\data\sound_raw
rem set SRC_DIR=.
set SRC_DIR=\\server\sound\ryzom_data_raw
set RAW_DIR=\\server\sound\ryzom_data
set PACKED_DIR=\\server\sound\ryzom_data_packed
set BIN_DIR=\\server\code\bin


REM ------------------------------------------
REM cleaning the raw directory

echo Initializing raw dest directory...

REM redo and redo2 are used when dir erasing fail, and it fail !
:redo
rd /S /Q %RAW_DIR%
if exist %RAW_DIR% goto redo
:redo2
rd /S /Q %PACKED_DIR%
if exist %PACKED_DIR% goto redo2

mkdir %RAW_DIR%
mkdir %PACKED_DIR%

pause

REM ------------------------------------------
REM beginning copy

echo Copying DFN...
xcopy /S %SRC_DIR%\DFN %RAW_DIR%\DFN\


echo Copying sound_anim...
xcopy /S %SRC_DIR%\animations %RAW_DIR%\animations\

echo Copying background sound...
mkdir %RAW_DIR%\background_sounds
copy %SRC_DIR%\background_sounds\*.primitive %RAW_DIR%\background_sounds\


echo Copying sample banks...
mkdir %RAW_DIR%\samplebanks
copy %SRC_DIR%\samplebanks\*.sample_bank %RAW_DIR%\samplebanks\

echo Copying config file...
copy %SRC_DIR%\default.mixer_config %RAW_DIR%\

echo Adding packed sheets files
copy %SRC_DIR%\*.packed_sheets %RAW_DIR%\


echo Copying music...
xcopy /S %SRC_DIR%\music %RAW_DIR%\music\


echo Copy done.

REM ------------------------------------------
REM Building the bnp file

echo Building sound.bnp in %PACKED_DIR%...

mkdir %PACKED_DIR%
mkdir %PACKED_DIR%\sound
%BIN_DIR%\bnp_make /p %RAW_DIR% %PACKED_DIR%\sound sound.bnp


echo Done.



pause