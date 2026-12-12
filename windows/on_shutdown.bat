@echo off
powershell -ExecutionPolicy Bypass -Command "& 'C:\mc_scripts\send_rcon.ps1' ('say ' + [char]0x00A7 + '6[' + [char]0x00A7 + 'e' + [char]0x7CFB + [char]0x7D71 + [char]0x00A7 + '6] ' + [char]0x00A7 + 'f' + [char]0x5DF2 + [char]0x6536 + [char]0x5230 + [char]0x6307 + [char]0x4EE4 + [char]0xFF01 + [char]0x6B63 + [char]0x5728 + [char]0x5132 + [char]0x5B58 + [char]0x4E16 + [char]0x754C + [char]0x4E26 + [char]0x555F + [char]0x52D5 + ' ' + [char]0x00A7 + 'aRaspberry Pi 4 ' + [char]0x00A7 + 'f(' + [char]0x7D04 + ' 150 ' + [char]0x79D2 + ')' + [char]0xFF0C + [char]0x8ACB + [char]0x7559 + [char]0x5728 + [char]0x904A + [char]0x6232 + [char]0x5167 + '...')"
powershell -ExecutionPolicy Bypass -File "C:\mc_scripts\send_rcon.ps1" "save-all flush"
timeout /t 1 /nobreak >nul
robocopy "D:\mc_aot_pc\world" "\\YOUR_PI_IP\nas\minecraft\world" /MIR /XF session.lock DistantHorizons.sqlite* /R:2 /W:1 /NP

:: ?? Pi 4 ?????????? 300 ?
ssh -i "C:\Users\YOUR_USER\.ssh\id_ed25519" -o StrictHostKeyChecking=no -o UserKnownHostsFile=NUL pi@YOUR_PI_IP "~/minecraft_switch.sh prestart_pi"
powershell -ExecutionPolicy Bypass -File "C:\mc_scripts\wait_port.ps1" -TargetHost "YOUR_PI_IP" -Port 25565 -TimeoutSec 300

:: Port ????????? 60 ??? Pi 4 ??????????
timeout /t 60 /nobreak >nul

powershell -ExecutionPolicy Bypass -Command "& 'C:\mc_scripts\send_rcon.ps1' ('say ' + [char]0x00A7 + '6[' + [char]0x00A7 + 'e' + [char]0x7CFB + [char]0x7D71 + [char]0x00A7 + '6] ' + [char]0x00A7 + 'aRaspberry Pi 4 ' + [char]0x00A7 + 'f' + [char]0x5DF2 + [char]0x5B8C + [char]0x5168 + [char]0x5C31 + [char]0x7DD2 + [char]0xFF01 + [char]0x6B63 + [char]0x5728 + [char]0x7121 + [char]0x7E2B + [char]0x8F49 + [char]0x79FB + [char]0x73A9 + [char]0x5BB6 + '...')"
powershell -ExecutionPolicy Bypass -File "C:\mc_scripts\send_rcon.ps1" "save-all flush"
timeout /t 1 /nobreak >nul
robocopy "D:\mc_aot_pc\world\playerdata" "\\YOUR_PI_IP\nas\minecraft\world\playerdata" /MIR /Z /R:3 /W:1 /NP
robocopy "D:\mc_aot_pc\world" "\\YOUR_PI_IP\nas\minecraft\world" level.dat /R:2 /W:1 /NP

ssh -i "C:\Users\YOUR_USER\.ssh\id_ed25519" -o StrictHostKeyChecking=no -o UserKnownHostsFile=NUL pi@YOUR_PI_IP "~/minecraft_switch.sh cutover_to_pi"
powershell -ExecutionPolicy Bypass -File "C:\mc_scripts\send_rcon.ps1" "transfer your-domain.duckdns.org 25565 @a"
timeout /t 3 /nobreak >nul
powershell -ExecutionPolicy Bypass -File "C:\mc_scripts\send_rcon.ps1" "stop"
