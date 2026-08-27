# EBO microphone ASR

`ebo_asr_listener.py` is the pinned guide listener adapted to this engine
checkout. It reads the audio track from the bridge's RTSP stream, enables the
microphone through the bridge API without opening another RTC session, and
transcribes speech with faster-whisper. Each transcript is appended as a
small JSONL record to `EBO_ASR_TRANSCRIPT_FILE` (default:
`<engine>/data/ebo-asr-transcripts.jsonl`) and can also be sent through the
guide's one optional webhook or command adapter.

Run it on an x86_64 host with `requirements.txt` installed. The local
`ebo.execute` `listen` action controls the upstream microphone and returns the
latest transcript record when one is available; it never pretends that
enabling the microphone alone is an ASR transcript.
