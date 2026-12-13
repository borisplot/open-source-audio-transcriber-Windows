# Windows Audio Transcriber

An open-source Windows desktop app for transcribing audio and video locally with [faster-whisper](https://github.com/SYSTRAN/faster-whisper).

## Download

[Download the latest portable ZIP](https://github.com/borisplot/open-source-audio-transcriber-Windows/releases/latest/download/Windows-Audio-Transcriber-Portable.zip) from GitHub Releases. Extract it and run `Windows Audio Transcriber.exe`. Version tags beginning with `v` build and publish a release automatically. Until the first versioned release is published, use the ZIP artifact from a successful run on the [Actions page](https://github.com/borisplot/open-source-audio-transcriber-Windows/actions/workflows/build-windows.yml).

## Portable app

The app is distributed as a portable folder inside a ZIP. Extract the complete ZIP to a folder you can write to, then run `Windows Audio Transcriber.exe`. No installer, Python installation, or separate setup is required. Keep the executable and `_internal` library folder together; you can move the complete app folder to another writable location or USB drive.

The first transcription downloads the selected Whisper model and needs an internet connection. Model downloads, diagnostic and success logs, and temporary files are stored in `model_cache`, `logs`, and `temp` beside the executable. This keeps the app's runtime files together and lets you move the whole folder to another Windows PC. Use a writable folder (for example, Documents or a USB drive), not `Program Files`.

## Features

- Drag and drop or browse for audio and video files
- CPU transcription with `tiny`, `base`, `small`, or `medium` Whisper models
- Automatic language detection or a selectable language
- Timestamped transcript, saved beside the source recording
- Transcript preview and a copy in Downloads
- Success and diagnostic logs saved in the portable folder's `logs` directory

Supported formats include MP3, WAV, M4A, FLAC, OGG, AAC, WMA, MP4, MOV, and MKV.

## Build from source

Use 64-bit Windows 10 or 11 and Python 3.12 with Tcl/Tk support.

```powershell
py -3.12 -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements-build.txt
.\build_windows.ps1
```

The portable folder and `dist\Windows-Audio-Transcriber-Portable.zip` are written under `dist`. The build collects Tkinter, faster-whisper's model assets, and the drag-and-drop extension. The GitHub Actions workflow builds the ZIP on every push and on manual runs. Download the ZIP from the workflow run's artifact.

## License

MIT. See [LICENSE](LICENSE).
