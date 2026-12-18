#!/usr/bin/env python3
# A pretend CUPS, for the Printers page's tests: lpstat, lpoptions, lp,
# cancel, lpinfo, lpadmin and cupsenable (run by the names they're linked
# as), and sudo. Two printers (one stopped), a job waiting, and two found
# nearby (one already added), kept in $CUPS_STATE, each change made there.
# With $CUPS_FORBID set, lpadmin and cupsenable say Forbidden, as CUPS does
# to one who isn't an admin; sudo, given the password "secret", runs them
# as the system would.
import json, os, sys

path = os.environ["CUPS_STATE"]
if os.path.exists(path):
    st = json.load(open(path))
else:
    st = {"printers": [{"name": "Office", "said": "Brother HL-L2350DW", "uri": "ipp://192.168.1.20/ipp/print", "stopped": False},
                       {"name": "Kitchen", "said": "HP LaserJet P1102", "uri": "usb://HP/LaserJet%20P1102", "stopped": True}],
          "default": "Office",
          "jobs": [{"id": "Office-12", "owner": "thomas", "size": 4096}],
          "next": 13, "printed": [], "said": []}

def save():
    json.dump(st, open(path, "w"))

me = os.path.basename(sys.argv[0])
a = sys.argv[1:]
st["said"].append(" ".join([me] + a))

def admin_ok():
    if os.environ.get("CUPS_FORBID") and not os.environ.get("CUPS_AS_ROOT"):
        print(me + ": Forbidden", file=sys.stderr)
        save()
        sys.exit(1)

def named(n):
    for p in st["printers"]:
        if p["name"] == n:
            return p
    return None

if me == "sudo":
    # (sudo -S -k -p '' COMMAND...: the password from its input)
    while a and a[0].startswith("-"):
        if a[0] == "-p":
            a = a[2:]
        else:
            a = a[1:]
    pw = sys.stdin.readline().rstrip("\n")
    save()
    if pw != "secret":
        print("Sorry, try again.")
        sys.exit(1)
    os.environ["CUPS_AS_ROOT"] = "1"
    os.execvp(a[0], a)
elif me == "lpstat":
    if a == ["-l", "-p"]:
        for p in st["printers"]:
            busy = any(j["id"].startswith(p["name"] + "-") for j in st["jobs"])
            if p["stopped"]:
                print("printer %s disabled since Sat 19 Dec 2026 07:00:00 -" % p["name"])
                print("\tPaused")
            elif busy:
                print("printer %s now printing %s-%d.  enabled since Sat 19 Dec 2026 07:00:00" % (p["name"], p["name"], st["next"] - 1))
            else:
                print("printer %s is idle.  enabled since Sat 19 Dec 2026 07:00:00" % p["name"])
            print("\tForm mounted:")
            print("\tDescription: %s" % p["said"])
            print("\tLocation: ")
    elif a == ["-v"]:
        for p in st["printers"]:
            print("device for %s: %s" % (p["name"], p["uri"]))
    elif a == ["-d"]:
        print("system default destination: %s" % st["default"] if st["default"] else "no system default destination")
    elif a == ["-o"]:
        for j in st["jobs"]:
            print("%-22s %-12s %8d   Sat 19 Dec 2026 07:10:00" % (j["id"], j["owner"], j["size"]))
elif me == "lpoptions" and a[:1] == ["-d"]:
    if named(a[1]):
        st["default"] = a[1]
elif me == "lp":
    n = a[a.index("-d") + 1]
    if not named(n):
        print("lp: The printer or class does not exist.")
        save()
        sys.exit(1)
    jid = "%s-%d" % (n, st["next"])
    st["next"] += 1
    st["printed"].append({"printer": n, "file": a[-1]})
    st["jobs"].append({"id": jid, "owner": "thomas", "size": 2048})
    print("request id is %s (1 file(s))" % jid)
elif me == "cancel":
    st["jobs"] = [j for j in st["jobs"] if j["id"] != a[0]]
elif me == "lpinfo":
    print("network http")
    print("network ipp")
    print("network dnssd://Canon%20MF640C%20Series._ipp._tcp.local/?uuid=6d4ff0ce-6b11")
    print("network ipp://192.168.1.20/ipp/print")
    print("direct usb://HP/LaserJet%20P1102")
    print("network lpd")
elif me == "lpadmin":
    admin_ok()
    if a[:1] == ["-x"]:
        st["printers"] = [p for p in st["printers"] if p["name"] != a[1]]
        if st["default"] == a[1]:
            st["default"] = ""
    else:
        n = a[a.index("-p") + 1]
        st["printers"].append({"name": n, "said": a[a.index("-D") + 1] if "-D" in a else n,
                               "uri": a[a.index("-v") + 1], "stopped": "-E" not in a})
elif me == "cupsenable":
    admin_ok()
    p = named(a[0])
    if p:
        p["stopped"] = False
save()
