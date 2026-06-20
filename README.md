 WakeSnap 

> Every time your laptop wakes up, it takes a selfie.

WakeSnap automatically takes a photo every time you unlock your screen or log in. Use it to catch anyone who sneaks onto your computer — or just build a fun visual diary of your daily desk life.


What it does 

-  Silently captures a photo whenever the screen is unlocked 
-  Saves each photo with a timestamp 
-  All photos stay “local” — nothing is uploaded 
-  Windows only (for now) 


Example 

Photos are saved like this 

D:\GuardPhotos\
  2026-06-10_09-15-32__Alice@MyPC.jpg
  2026-06-10_14-03-11__Alice@MyPC.jpg
  2026-06-11_08-44-55__Alice@MyPC.jpg


Requirements 

- Windows 10 / 11
- Python 3.13 ([download ](https://www.python.org/downloads/release/python-3131/))
- A webcam 


Installation 

1. Download `photo_guard.py` and `setup.ps1`, put them in the same folder

2. Open “PowerShell as Administrator” (`Win + X` → `A`)

3. Run ：

   Set-ExecutionPolicy Bypass -Scope Process; & "your path\setup.ps1"
   
4. Type `Y` when prompted, wait for “Install complete!”

5. Test: press `Win + L` to lock, then unlock — check `D:\GuardPhotos\` for a photo


Uninstall 

powershell
schtasks /delete /tn "PhotoGuard_UnlockCapture" /f
Remove-Item "$env:USERPROFILE\AppData\Local\PhotoGuard" -Recurse -Force

Then delete your `GuardPhotos` folder manually.


 Configuration 

Open `photo_guard.py` in Notepad to change settings.

| Setting  | Default | Description  |
|---|---|---|
| `SAVE_DIR` | `D:\GuardPhotos` | Where photos are saved |
| `CAMERA_INDEX` | `0` | Camera to use  |
| `WARMUP_SECONDS` | `1.5` | Wait before capturing  |


 Privacy 

- Photos are saved locally only 
- No data is collected or transmitted
- You can delete photos anytime 


 License

MIT
