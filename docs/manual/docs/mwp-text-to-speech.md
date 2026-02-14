Text to Speech
==============

## Overview

A built in speech library may be (dynamically) loaded at run time by setting the setting `speech-api` to `platform`.

* Posix: espeak / espeak-ng
* Windows: SAPI

Otherwise, an external `TTS` (Text to speech) application may be defined by the `--voice-command` option.

In most cases, using `speech-api` set to `platform` will be sufficient.

### External Commands

Any external speech command should:

* Read lines of text to be spoken from `stdin` (standard input)
* Directly output the synthesised speech
* Only require invoking _once_, reading `stdin` for new text until it is closed.

#### External command usage

The simplest way is to add a `--voice-command` line to your  [cmdopts](mwp-Configuration.md#cmdopts) file.

Examples:

```
# Espeak-ng
--voice-command="espeak-ng"
```

```
# Speech Dispatcher
--voice-command="spd-say -t female2 -e"
```

```
# piper-tts
# Choose your model, I have like the Scottish lady ...
#VMODEL=/usr/share/piper-voices/en/en_GB/jenny_dioco/medium/en_GB-jenny_dioco-medium.onnx
#VMODEL=/usr/share/piper-voices/en/en_GB/aru/medium/en_GB-aru-medium.onnx
VMODEL=/usr/share/piper-voices/en/en_GB/alba/medium/en_GB-alba-medium.onnx
--voice-command="sh -c \"piper-tts -q --model $VMODEL --output-raw | aplay -q -r 22050 -f S16_LE -t raw -\""
```

In the `piper-tts` example, (by far the best TTS for Linux), the voice model file is defined by an environment variable `VMODEL` which is evaluated by mwp before the voice command is invoked, making it easy to test out different voices.
