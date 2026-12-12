@echo off
chcp 65001 >nul
if exist "C:\mc_scripts\migrating.lock" exit /b 0
echo running > "C:\mc_scripts\migrating.lock"
set DO_SHUTDOWN=%~1
if "%DO_SHUTDOWN%"=="SHUTDOWN_PC" (
    powershell -ExecutionPolicy Bypass -File "C:\mc_scripts\notify.ps1" "start_shutdown"
) else (
    powershell -ExecutionPolicy Bypass -File "C:\mc_scripts\notify.ps1" "start_to_pi"
)
powershell -ExecutionPolicy Bypass -Command "& 'C:\mc_scripts\send_rcon.ps1' ('say ' + [char]0x00A7 + '6[' + [char]0x00A7 + 'e' + [char]0x7CFB + [char]0x7D71 + [char]0x00A7 + '6] ' + [char]0x00A7 + 'f' + [char]0x5DF2 + [char]0x6536 + [char]0x5230 + [char]0x6307 + [char]0x4EE4 + [char]0xFF01 + [char]0x6B63 + [char]0x5728 + [char]0x5132 + [char]0x5B58 + [char]0x4E16 + [char]0x754C + [char]0x4E26 + [char]0x555F + [char]0x52D5 + ' ' + [char]0x00A7 + 'aRaspberry Pi 4 ' + [char]0x00A7 + 'f(' + [char]0x7D04 + ' 150 ' + [char]0x79D2 + ')' + [char]0xFF0C + [char]0x8ACB + [char]0x7559 + [char]0x5728 + [char]0x904A + [char]0x6232 + [char]0x5167 + '...')"
powershell -ExecutionPolicy Bypass -File "C:\mc_scripts\send_rcon.ps1" "save-all flush"
timeout /t 1 /nobreak >nul
robocopy "<PC_SERVER_DIR>\world" "\\<PI_IP>\nas\minecraft\world" /MIR /XF session.lock DistantHorizons.sqlite* /R:2 /W:1 /NP
ssh -i "<YOUR_SSH_KEY_PATH>" -o ConnectTimeout=10 -o StrictHostKeyChecking=no -o UserKnownHostsFile=NUL <PI_USER>@<PI_IP> "~/minecraft_switch.sh prestart_pi"
if %errorlevel% neq 0 goto :STOP_LOCAL
powershell -ExecutionPolicy Bypass -File "C:\mc_scripts\wait_port.ps1" -TargetHost "<PI_IP>" -Port 25565 -TimeoutSec 300
timeout /t 60 /nobreak >nul
powershell -ExecutionPolicy Bypass -Command "& 'C:\mc_scripts\send_rcon.ps1' ('say ' + [char]0x00A7 + '6[' + [char]0x00A7 + 'e' + [char]0x7CFB + [char]0x7D71 + [char]0x00A7 + '6] ' + [char]0x00A7 + 'aRaspberry Pi 4 ' + [char]0x00A7 + 'f' + [char]0x5DF2 + [char]0x5B8C + [char]0x5168 + [char]0x5C31 + [char]0x7DD2 + [char]0xFF01 + [char]0x6B63 + [char]0x5728 + [char]0x7121 + [char]0x7E2B + [char]0x8F49 + [char]0x79FB + [char]0x73A9 + [char]0x5BB6 + '...')"
powershell -ExecutionPolicy Bypass -File "C:\mc_scripts\send_rcon.ps1" "save-all flush"
timeout /t 1 /nobreak >nul
robocopy "<PC_SERVER_DIR>\world\playerdata" "\\<PI_IP>\nas\minecraft\world\playerdata" /MIR /Z /R:3 /W:1 /NP
robocopy "<PC_SERVER_DIR>\world" "\\<PI_IP>\nas\minecraft\world" level.dat /R:2 /W:1 /NP
ssh -i "<YOUR_SSH_KEY_PATH>" -o ConnectTimeout=10 -o StrictHostKeyChecking=no -o UserKnownHostsFile=NUL <PI_USER>@<PI_IP> "~/minecraft_switch.sh cutover_to_pi"
if exist "C:\mc_scripts\replay_chat.ps1" powershell -ExecutionPolicy Bypass -File "C:\mc_scripts\replay_chat.ps1" -Action export
powershell -ExecutionPolicy Bypass -File "C:\mc_scripts\send_rcon.ps1" "transfer <YOUR_DOMAIN> 25565 @a"
timeout /t 3 /nobreak >nul
:STOP_LOCAL
powershell -ExecutionPolicy Bypass -File "C:\mc_scripts\send_rcon.ps1" "stop"
timeout /t 5 /nobreak >nul
del /f /q "C:\mc_scripts\migrating.lock" 2>nul
if "%DO_SHUTDOWN%"=="SHUTDOWN_PC" (
    powershell -ExecutionPolicy Bypass -File "C:\mc_scripts\notify.ps1" "done_shutdown"
    timeout /t 3 /nobreak >nul
    shutdown /s /f /t 0
) else (
    powershell -ExecutionPolicy Bypass -File "C:\mc_scripts\notify.ps1" "done_to_pi"
)