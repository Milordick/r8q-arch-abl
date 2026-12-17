#!/usr/bin/env python3
import os, re, select, subprocess, time

MARKERS = (
    "responded to the NMI",
    "BUG: workqueue lockup",
    "watchdog: BUG: soft lockup",
    "Watchdog detected hard LOCKUP",
    "INFO: rcu_preempt detected stalls",
)

INCIDENT_LOG = "/var/log/r8q-incidents.log"
INCIDENT_RE = re.compile(
    r"geni_i2c.*Timeout|IRQ read failed|hangcheck|gpu lockup|panel dead event|"
    r"wait for commit done|Oops:|Unable to handle kernel|Kernel panic|"
    r"Internal error|SError|hung_task|blocked for more than",
    re.I,
)
_last_incident_ts = 0.0


def arm_ftrace():
    t = "/sys/kernel/tracing"
    cmds = [
        (f"{t}/tracing_on", "0"),
        (f"{t}/events/sched/sched_switch/enable", "1"),
        (f"{t}/events/irq/irq_handler_entry/enable", "1"),
        (f"{t}/events/irq/irq_handler_exit/enable", "1"),
        (f"{t}/events/ipi/ipi_entry/enable", "1"),
        (f"{t}/events/workqueue/workqueue_execute_start/enable", "1"),
        (f"{t}/buffer_size_kb", "2048"),
        (f"{t}/tracing_on", "1"),
    ]
    for path, val in cmds:
        try:
            with open(path, "w") as f:
                f.write(val)
        except Exception:
            pass


def read_small(path):
    try:
        with open(path) as f:
            return f.read().strip()
    except Exception:
        return "?"


def log_incident(line):
    global _last_incident_ts
    now = time.monotonic()
    if now - _last_incident_ts < 10.0:
        return
    _last_incident_ts = now
    ts = time.strftime("%Y-%m-%d %H:%M:%S")
    try:
        if os.path.exists(INCIDENT_LOG) and os.path.getsize(INCIDENT_LOG) > 5 * 1024 * 1024:
            os.replace(INCIDENT_LOG, INCIDENT_LOG + ".1")
        f0 = read_small("/sys/devices/system/cpu/cpufreq/policy0/scaling_cur_freq")
        f4 = read_small("/sys/devices/system/cpu/cpufreq/policy4/scaling_cur_freq")
        f7 = read_small("/sys/devices/system/cpu/cpufreq/policy7/scaling_cur_freq")
        temp = read_small("/sys/class/thermal/thermal_zone0/temp")
        ftrace_tail = b""
        try:
            ftrace_tail = subprocess.check_output(
                ["tail", "-n", "120", "/sys/kernel/tracing/trace"],
                stderr=subprocess.STDOUT, timeout=2
            )
        except Exception:
            pass
        with open(INCIDENT_LOG, "ab") as il:
            hdr = f"\n=== {ts} freq={f0}/{f4}/{f7} temp={temp} ===\n{line.strip()}\n"
            il.write(hdr.encode(errors="replace"))
            if ftrace_tail:
                il.write(b"--- ftrace tail ---\n" + ftrace_tail)
            il.flush()
            os.fsync(il.fileno())
    except Exception:
        pass

arm_ftrace()

fd = os.open("/dev/kmsg", os.O_RDONLY | os.O_NONBLOCK)
os.lseek(fd, 0, os.SEEK_END)
poller = select.poll()
poller.register(fd, select.POLLIN)

while True:
    events = poller.poll(5000)
    if not events:
        continue
    while True:
        try:
            raw = os.read(fd, 8192)
        except BlockingIOError:
            break
        except OSError:
            time.sleep(0.2)
            break
        line = raw.decode(errors="replace")
        if any(m in line for m in MARKERS):
            ts = time.strftime("%Y-%m-%d %H:%M:%S")
            try:
                with open("/var/log/r8q-wedge-guard.log", "a") as lf:
                    lf.write(ts + " TRIGGER: " + line.strip() + "\n")
                    lf.flush()
                    os.fsync(lf.fileno())
            except Exception:
                pass
            try:
                out = subprocess.check_output(["dmesg"], stderr=subprocess.STDOUT, timeout=2)
                tail = b"\n".join(out.splitlines()[-250:]) + b"\n"
                with open("/var/log/r8q-wedge-dmesg.log", "wb") as df:
                    df.write((ts + " [PRE]\n").encode() + tail)
                    df.flush()
                    os.fsync(df.fileno())
            except Exception:
                pass
            # Freeze ftrace immediately and dump the locked CPU ring buffer
            try:
                with open("/sys/kernel/tracing/tracing_on", "w") as tf:
                    tf.write("0")
            except Exception:
                pass
            try:
                subprocess.call("gzip -1 -c /sys/kernel/tracing/trace > /var/log/r8q-wedge-trace.gz", shell=True, timeout=8)
            except Exception:
                pass
            m_cpu = re.search(r"hard LOCKUP on cpu (\d+)", line)
            target_cpu = int(m_cpu.group(1)) if m_cpu else None
            try:
                with open("/var/log/r8q-wedge-ftrace.log", "wb") as ff:
                    ff.write((f"{ts} TARGET_CPU={target_cpu}\n").encode())
                    if target_cpu is not None:
                        out = subprocess.check_output(
                            ["tail", "-n", "2000", f"/sys/kernel/tracing/per_cpu/cpu{target_cpu}/trace"],
                            stderr=subprocess.STDOUT, timeout=3
                        )
                        ff.write(f"=== CPU{target_cpu} ===\n".encode() + out)
                    for c in range(8):
                        if c == target_cpu:
                            continue
                        try:
                            out = subprocess.check_output(
                                ["tail", "-n", "400", f"/sys/kernel/tracing/per_cpu/cpu{c}/trace"],
                                stderr=subprocess.STDOUT, timeout=2
                            )
                            ff.write(f"=== CPU{c} ===\n".encode() + out)
                        except Exception:
                            pass
                    ff.flush()
                    os.fsync(ff.fileno())
            except Exception as e:
                try:
                    with open("/var/log/r8q-wedge-ftrace.log", "a") as ff:
                        ff.write(f"ERR: {e}\n")
                except Exception:
                    pass
            if "Watchdog detected hard LOCKUP" in line:
                time.sleep(12.0)
            for key in ("l", "w"):
                try:
                    with open("/proc/sysrq-trigger", "w") as sf:
                        sf.write(key)
                        sf.flush()
                except Exception:
                    pass
                time.sleep(0.3)
            try:
                out = subprocess.check_output(["dmesg"], stderr=subprocess.STDOUT, timeout=2)
                tail = b"\n".join(out.splitlines()[-400:]) + b"\n"
                with open("/var/log/r8q-wedge-dmesg.log", "wb") as df:
                    df.write((ts + " [FULL]\n").encode() + tail)
                    df.flush()
                    os.fsync(df.fileno())
            except Exception:
                pass
            time.sleep(0.5)
            for key in ("s", "b"):
                try:
                    with open("/proc/sysrq-trigger", "w") as sf:
                        sf.write(key)
                        sf.flush()
                except Exception:
                    pass
                time.sleep(0.3)
            time.sleep(10)
        elif INCIDENT_RE.search(line):
            log_incident(line)
