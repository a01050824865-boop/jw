import subprocess
import sys
import os
import ctypes

def main():
    base_dir = os.path.dirname(os.path.abspath(sys.executable if getattr(sys, 'frozen', False) else __file__))
    godot_exe = os.path.join(base_dir, "Godot_v4.6.3-stable_win64.exe")
    
    if os.path.exists(godot_exe):
        # Run Godot engine targeting the current directory to start the game directly
        subprocess.Popen([godot_exe, "--path", base_dir])
    else:
        ctypes.windll.user32.MessageBoxW(0, "고도 엔진(Godot_v4.6.3-stable_win64.exe) 파일을 찾을 수 없습니다.", "실행 오류", 0)

if __name__ == "__main__":
    main()
