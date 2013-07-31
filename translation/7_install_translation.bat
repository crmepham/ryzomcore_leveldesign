@echo off
echo Installing translation file into ryzom...

xcopy /Y translated\*.uxt ..\data\gamedev\language\
REM Yoyo: must also copy some data for client
xcopy /Y translated\skill_*.txt ..\data\gamedev\language\
REM xcopy /Y translated\brick_*.txt ..\data\gamedev\language\
xcopy /Y translated\item_*.txt ..\data\gamedev\language\
xcopy /Y translated\creature_*.txt ..\data\gamedev\language\
xcopy /Y translated\sbrick_*.txt ..\data\gamedev\language\
xcopy /Y translated\sphrase_*.txt ..\data\gamedev\language\
REM xcopy /Y translated\tribe_*.txt ..\data\gamedev\language\
xcopy /Y translated\place_*.txt ..\data\gamedev\language\
xcopy /Y translated\faction_*.txt ..\data\gamedev\language\
xcopy /Y translated\title_*.txt ..\data\gamedev\language\
xcopy /Y translated\outpost_*.txt ..\data\gamedev\language\

	
xcopy /Y translated\*.txt ..\data_shard\language\

echo Done.

pause