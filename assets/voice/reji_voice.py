"""Speaks with VoxCPM2 on Apple Silicon.

Reads one JSON request per line and answers with one JSON line. The voice of
each character is made once and reused, so every sentence sounds like the same
person.
"""

import json
import os
import sys

REPO = "mlx-community/VoxCPM2-8bit"
REVISION = "d52725898a0675703f7f9ddc5a4d1a3cdbb99032"
MODEL = sys.argv[1]

answers = os.fdopen(os.dup(1), "w", encoding="utf-8")
# Libraries print to stdout too.
os.dup2(2, 1)


def answer(**fields):
    answers.write(json.dumps(fields, ensure_ascii=False) + "\n")
    answers.flush()


def install():
    from huggingface_hub import snapshot_download

    snapshot_download(REPO, revision=REVISION, local_dir=MODEL)
    open(os.path.join(MODEL, ".complete"), "w").close()


class Speaker:
    def __init__(self):
        from mlx_audio.tts.utils import load

        self.model = load(MODEL)

    def generate(self, text, seed, **options):
        import mlx.core as mx
        import numpy as np

        mx.random.seed(seed)
        parts = [
            np.array(part.audio).reshape(-1)
            for part in self.model.generate(text=text, **options)
        ]
        return np.concatenate(parts)

    def speak(self, request):
        import soundfile

        rate = self.model.sample_rate
        reference = request["reference"]
        if not os.path.exists(reference):
            audio = self.generate(
                request["reference_text"], 7, instruct=request["instruct"]
            )
            soundfile.write(reference, audio, rate)

        # Now and then a sentence is cut short or drags on. Good speech has a
        # steady number of letters per second.
        text = request["text"]
        letters = sum(c.isalnum() for c in text)
        best = None
        for seed in range(7, 11):
            audio = self.generate(text, seed, ref_audio=reference)
            pace = letters / (len(audio) / rate)
            distance = max(0, 9 - pace, pace - 19)
            if best is None or distance < best[0]:
                best = (distance, audio)
            if distance == 0:
                break
        soundfile.write(request["output"], best[1], rate)
        return len(best[1]) / rate


def main():
    speaker = None
    for line in sys.stdin:
        try:
            request = json.loads(line)
            if request["command"] == "install":
                install()
                answer(ok=True)
                continue
            speaker = speaker or Speaker()
            answer(ok=True, seconds=speaker.speak(request))
        except Exception as error:  # noqa: BLE001
            answer(ok=False, error=f"{type(error).__name__}: {error}")


main()
