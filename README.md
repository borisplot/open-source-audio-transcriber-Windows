# Windows Audio Transcriber

An open-source Windows desktop app for transcribing audio and video locally with [faster-whisper](https://github.com/SYSTRAN/faster-whisper).

## Portable app

The app is distributed as one Windows executable. It does not need an installer, Python, or a separate package setup. Download [`Windows Audio Transcriber.exe`](downloads/Windows%20Audio%20Transcriber.exe) from this repository and run it. The **Build Windows portable executable** workflow also builds it from source for each push.

The first transcription downloads the selected Whisper model and needs an internet connection. The model cache is stored in `%LOCALAPPDATA%\OpenSourceAudioTranscriber\model_cache`; transcription then runs locally on the CPU. The executable can be copied and run from another folder or a USB drive.

## Features

- Drag and drop or browse for audio and video files
- CPU transcription with `tiny`, `base`, `small`, or `medium` Whisper models
- Automatic language detection or a selectable language
- Timestamped transcript, saved beside the source recording
- Transcript preview and a copy in Downloads
- Diagnostic details saved to `%LOCALAPPDATA%\OpenSourceAudioTranscriber\transcription_error.log` when an error occurs

Supported formats include MP3, WAV, M4A, FLAC, OGG, AAC, WMA, MP4, MOV, and MKV.

## Build from source

Use 64-bit Windows 10 or 11 and Python 3.12 with Tcl/Tk support.

```powershell
py -3.12 -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements-build.txt
.\build_windows.ps1
```

The executable is written to `dist\Windows Audio Transcriber.exe`. The build collects Tkinter, faster-whisper's model assets, and the drag-and-drop extension. The GitHub Actions workflow builds the same portable executable on every push and on manual runs. Download the executable from the workflow run's artifact.

## License

MIT. See [LICENSE](LICENSE).
