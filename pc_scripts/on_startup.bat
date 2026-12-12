@echo off
chcp 65001 >nul
if exist "C:\mc_scripts\migrating.lock" exit /b 0
echo running > "C:\mc_scripts\migrating.lock"
powershell -ExecutionPolicy Bypass -File "C:\mc_scripts\notify.ps1" "start_to_pc"
ssh -i "<YOUR_SSH_KEY_PATH>" -o ConnectTimeout=10 -o StrictHostKeyChecking=no -o UserKnownHostsFile=NUL <PI_USER>@<PI_IP> "~/minecraft_switch.sh flush"
if %errorlevel% neq 0 goto :START_LOCAL
robocopy "\\<PI_IP>\nas\minecraft\world" "<PC_SERVER_DIR>\world" /MIR /XF session.lock DistantHorizons.sqlite* /R:2 /W:1 /NP
:START_LOCAL
powershell -ExecutionPolicy Bypass -Command "$p='<PC_SERVER_DIR>\server.properties'; (Get-Content $p) -replace '^server-port=.*','server-port=25566' -replace '^max-players=.*','max-players=10' -replace '^view-distance=.*','view-distance=12' -replace '^simulation-distance=.*','simulation-distance=10' -replace '^accepts-transfers=.*','accepts-transfers=true' | Set-Content -Encoding ASCII $p"
if exist "C:\mc_scripts\fix_pc_motd.ps1" powershell -ExecutionPolicy Bypass -File "C:\mc_scripts\fix_pc_motd.ps1"
powershell -ExecutionPolicy Bypass -Command "Start-Process -FilePath 'C:\Program Files\Eclipse Adoptium\jre-21.0.13.10002-hotspot\bin\java.exe' -ArgumentList '-Xmx8G -Xms4G -XX:+UseZGC -XX:+ZGenerational -jar fabric-server-launch.jar nogui' -WorkingDirectory '<PC_SERVER_DIR>' -WindowStyle Hidden"
powershell -ExecutionPolicy Bypass -File "C:\mc_scripts\wait_port.ps1" -TargetHost "127.0.0.1" -Port 25566 -TimeoutSec 45
if %errorlevel% neq 0 (
    powershell -ExecutionPolicy Bypass -File "C:\mc_scripts\notify.ps1" "err_to_pc"
    del /f /q "C:\mc_scripts\migrating.lock" 2>nul
    exit /b 1
)
timeout /t 5 /nobreak >nul
robocopy "\\<PI_IP>\nas\minecraft\world\playerdata" "<PC_SERVER_DIR>\world\playerdata" /MIR /Z /R:3 /W:1 /NP
ssh -i "<YOUR_SSH_KEY_PATH>" -o ConnectTimeout=10 -o StrictHostKeyChecking=no -o UserKnownHostsFile=NUL <PI_USER>@<PI_IP> "~/minecraft_switch.sh handoff_to_pc"
timeout /t 3 /nobreak >nul
if exist "C:\mc_scripts\replay_chat.ps1" powershell -ExecutionPolicy Bypass -File "C:\mc_scripts\replay_chat.ps1" -Action import
del /f /q "C:\mc_scripts\migrating.lock" 2>nul
powershell -ExecutionPolicy Bypass -File "C:\mc_scripts\notify.ps1" "done_to_pc"