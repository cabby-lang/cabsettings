#!/usr/bin/env python3
# A pretend pactl (PipeWire's pipewire-pulse), for the Sound page's
# tests: two speakers and a microphone (and a speaker's monitor, which
# isn't one), kept in $PACTL_STATE, each change made there.
import json, os, sys

path = os.environ["PACTL_STATE"]
if os.path.exists(path):
    st = json.load(open(path))
else:
    st = {"sinks": [{"name": "alsa_output.analog", "description": "Built-in Audio Analog Stereo", "level": 45, "mute": False},
                    {"name": "bluez_output.headphones", "description": "WH-1000XM4", "level": 30, "mute": False}],
          "sources": [{"name": "alsa_output.analog.monitor", "description": "Monitor of Built-in Audio", "level": 100, "mute": False, "monitor_of_sink": "alsa_output.analog"},
                      {"name": "alsa_input.mic", "description": "Built-in Audio Microphone", "level": 70, "mute": False}],
          "sink": "alsa_output.analog", "source": "alsa_input.mic"}

def save():
    json.dump(st, open(path, "w"))

a = sys.argv[1:]
if a[:3] == ["-f", "json", "list"]:
    out = []
    for d in st[a[3]]:
        o = {"name": d["name"], "description": d["description"], "mute": d["mute"],
             "volume": {"front-left": {"value_percent": "%d%%" % d["level"]}, "front-right": {"value_percent": "%d%%" % d["level"]}}}
        o["monitor_of_sink"] = d.get("monitor_of_sink", "n/a")
        out.append(o)
    print(json.dumps(out))
elif a[0] in ("get-default-sink", "get-default-source"):
    print(st[a[0][12:]])
elif a[0] in ("set-default-sink", "set-default-source"):
    st[a[0][12:]] = a[1]
    save()
elif a[0] in ("set-sink-volume", "set-source-volume", "set-sink-mute", "set-source-mute"):
    kind = "sinks" if "sink" in a[0] else "sources"
    for d in st[kind]:
        if d["name"] == a[1]:
            if a[0].endswith("volume"):
                d["level"] = int(a[2].rstrip("%"))
            else:
                d["mute"] = a[2] == "1"
    save()
else:
    sys.exit(1)
