@echo off
ssh -i "C:\Users\YOUR_USER\.ssh\id_ed25519" -o StrictHostKeyChecking=no -o UserKnownHostsFile=NUL pi@YOUR_PI_IP "~/minecraft_switch.sh flush"
robocopy "\\YOUR_PI_IP\nas\minecraft\world" "D:\mc_aot_pc\world" /MIR /XF session.lock DistantHorizons.sqlite* /R:2 /W:1 /NP

powershell -Command "$p='D:\mc_aot_pc\server.properties'; (Get-Content $p) -replace '^server-port=.*','server-port=25566' -replace '^max-players=.*','max-players=10' -replace '^view-distance=.*','view-distance=12' -replace '^simulation-distance=.*','simulation-distance=10' -replace '^accepts-transfers=.*','accepts-transfers=true' | Set-Content -Encoding ASCII $p"

powershell -Command "Start-Process -FilePath 'C:\Program Files\Eclipse Adoptium\jre-21.0.13.10002-hotspot\bin\java.exe' -ArgumentList '-Xmx8G -Xms4G -XX:+UseZGC -XX:+ZGenerational -jar fabric-server-launch.jar nogui' -WorkingDirectory 'D:\mc_aot_pc' -WindowStyle Hidden"

powershell -ExecutionPolicy Bypass -File "C:\mc_scripts\wait_port.ps1" -TargetHost "127.0.0.1" -Port 25566 -TimeoutSec 45
if errorlevel 1 exit /b 1

timeout /t 5 /nobreak >nul

robocopy "\\YOUR_PI_IP\nas\minecraft\world\playerdata" "D:\mc_aot_pc\world\playerdata" /MIR /Z /R:3 /W:1 /NP
ssh -i "C:\Users\YOUR_USER\.ssh\id_ed25519" -o StrictHostKeyChecking=no -o UserKnownHostsFile=NUL pi@YOUR_PI_IP "~/minecraft_switch.sh handoff_to_pc"
