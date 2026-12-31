# 환경 준비

기기마다 한 번 한다. `check_env.sh`가 빠진 것을 알려 준다.

## ffmpeg-full과 auto-editor

```bash
brew install ffmpeg-full auto-editor
echo 'export PATH=/opt/homebrew/opt/ffmpeg-full/bin:$PATH' >> ~/.zshrc
```

ffmpeg-full은 Homebrew가 `PATH`에 연결하지 않는 formula(keg-only)라서 `PATH` 맨 앞에 직접 넣는다. 기본 `ffmpeg` formula에는 자막 입히기와 `drawtext`에 필요한 libass, freetype, zimg가 없다.

## whisper model

단어 단위 전사에 쓴다.

```bash
mkdir -p ~/.local/share/whisper.cpp
curl -L -o ~/.local/share/whisper.cpp/ggml-small.bin https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-small.bin
echo 'export WHISPER_MODEL=$HOME/.local/share/whisper.cpp/ggml-small.bin' >> ~/.zshrc
```

`ggml-small`은 합성 음성 시험에서 한국어와 영어의 군더더기를 모두 남겼다. model이 없으면 macOS의 `apple` backend로 전사하는데, 영어의 "um"과 "uh"를 제대로 남기지 못한다.
