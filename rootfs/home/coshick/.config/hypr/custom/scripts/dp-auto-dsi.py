#!/usr/bin/env python3
import fcntl, glob, json, os, pathlib, socket, subprocess, sys, time

FLAG = pathlib.Path.home() / '.config/hypr/custom/auto-disable-dsi'
SH = str(pathlib.Path.home() / '.config/hypr/custom/scripts/phone-screen.sh')
BYPASS = '/usr/local/bin/r8q-bypass-ctl'
ORIENT_FLIP = '/usr/local/bin/r8q-dp-orient-flip'
DP_MODE_NODE = pathlib.Path('/sys/bus/i2c/devices/0-0025/dp_mode')
DROLE_NODE = pathlib.Path('/sys/class/typec/port0/data_role')
BYPASS_NODE = pathlib.Path('/sys/class/power_supply/max77705-charger/device/bypass_charging')
CHG_DIR = pathlib.Path('/sys/class/power_supply/max77705-charger')
BATT_CAP_NODE = pathlib.Path('/sys/class/power_supply/max170xx_battery/capacity')
BYPASS_ENABLE_SOC = 80
BYPASS_DISABLE_SOC = 78
LOCK_PATH = f'/tmp/dp-auto-dsi-{os.getuid()}.lock'

_lock_fp = open(LOCK_PATH, 'w')
try:
    fcntl.flock(_lock_fp.fileno(), fcntl.LOCK_EX | fcntl.LOCK_NB)
    _lock_fp.write(f'{os.getpid()}\n')
    _lock_fp.flush()
except BlockingIOError:
    sys.exit(0)

def get_env():
    env = os.environ.copy()
    xdg = env.setdefault('XDG_RUNTIME_DIR', f'/run/user/{os.getuid()}')
    dirs = sorted(glob.glob(f'{xdg}/hypr/*'), key=os.path.getmtime, reverse=True)
    if dirs:
        env['HYPRLAND_INSTANCE_SIGNATURE'] = os.path.basename(dirs[0])
    return env

def drm_dp_connected():
    for p in glob.glob('/sys/class/drm/card*-DP-*/status'):
        try:
            if pathlib.Path(p).read_text().strip() == 'connected':
                return True
        except Exception:
            pass
    return False

def drm_dp_enabled():
    for p in glob.glob('/sys/class/drm/card*-DP-*/enabled'):
        try:
            if pathlib.Path(p).read_text().strip() == 'enabled':
                return True
        except Exception:
            pass
    return False

def drm_dsi_enabled():
    for p in glob.glob('/sys/class/drm/card*-DSI-*/enabled'):
        try:
            if pathlib.Path(p).read_text().strip() == 'enabled':
                return True
        except Exception:
            pass
    return False

def has_real_ext(ms):
    return any(
        m['name'] not in ('DSI-1', 'FALLBACK')
        and not m['name'].startswith('HEADLESS')
        and not m.get('disabled')
        and m.get('width', 0) > 0
        for m in ms
    )

def read_actual_bypass():
    try:
        return BYPASS_NODE.read_text().strip() == '1'
    except Exception:
        return None

def can_enable_bypass():
    try:
        online = (CHG_DIR / 'online').read_text().strip() == '1'
        ilim = int((CHG_DIR / 'input_current_limit').read_text().strip())
        return online and ilim >= 1000000
    except Exception:
        return False

def read_battery_capacity():
    try:
        return int(BATT_CAP_NODE.read_text().strip())
    except Exception:
        return None

_last_bypass_attempt = 0.0
def sync_bypass(has_ext):
    global _last_bypass_attempt
    try:
        actual = read_actual_bypass()
        if actual is None:
            return
        if not (has_ext and can_enable_bypass()):
            desired = False
        else:
            cap = read_battery_capacity()
            if cap is None:
                desired = actual
            elif actual:
                desired = cap >= BYPASS_DISABLE_SOC
            else:
                desired = cap >= BYPASS_ENABLE_SOC
        if desired == actual:
            return
        now = time.monotonic()
        if desired and now - _last_bypass_attempt < 1.5:
            return
        _last_bypass_attempt = now
        subprocess.run(['sudo', '-n', BYPASS, 'on' if desired else 'off'],
                       check=False, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    except Exception:
        pass

# Orientation fallback must use its own timer; sharing _dp_disc_since with the
# unplug debounce below caused the flip to be reset before it could fire.
_orient_since = 0.0
_orient_retried = False
def maybe_recover_dp_orient():
    global _orient_since, _orient_retried
    try:
        is_host = '[host]' in DROLE_NODE.read_text()
    except Exception:
        is_host = False
    if not is_host:
        _orient_since = 0.0
        _orient_retried = False
        return
    try:
        dp_mode = DP_MODE_NODE.read_text().strip() == '1'
    except Exception:
        return
    if not dp_mode or drm_dp_connected():
        _orient_since = 0.0
        if drm_dp_connected():
            _orient_retried = False
        return
    if _orient_retried:
        return
    now = time.monotonic()
    if _orient_since == 0.0:
        _orient_since = now
        return
    if now - _orient_since >= 0.6:
        _orient_retried = True
        _orient_since = 0.0
        subprocess.run(['sudo', '-n', ORIENT_FLIP],
                       check=False, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

_ext_since = 0.0
_ext_lost_since = 0.0
_dp_disc_since = 0.0
_had_ext = False
_wake_dsi_until = 0.0
_last_wake_attempt = 0.0
_stuck_dsi_since = 0.0
_last_dsi_nudge = 0.0
_dsi_nudge_count = 0
def sync(env, delay_off=False):
    global _ext_since, _ext_lost_since, _dp_disc_since, _had_ext, _wake_dsi_until, _last_wake_attempt
    global _stuck_dsi_since, _last_dsi_nudge, _dsi_nudge_count
    try:
        out = subprocess.check_output(['hyprctl', 'monitors', 'all', '-j'], env=env, text=True)
        ms = json.loads(out)
        has_ext = has_real_ext(ms) and drm_dp_enabled()
        dsi_on = any(m['name'] == 'DSI-1' and not m.get('disabled') for m in ms)
        dsi_dpms = any(m['name'] == 'DSI-1' and not m.get('disabled') and bool(m.get('dpmsStatus', True)) for m in ms)
        if not has_ext:
            _dsi_nudge_count = 0
            _stuck_dsi_since = 0.0
            _ext_since = 0.0
            now = time.monotonic()
            # DP cable still connected: this is DPMS off / modeset / transient
            # Hyprland state, NOT an unplug. Never wake DSI or touch bypass here.
            if drm_dp_connected():
                _ext_lost_since = 0.0
                _dp_disc_since = 0.0
                return
            # Run orientation recovery on every poll (own 0.6s timer), not only
            # after the 1s physical-disconnect debounce.
            maybe_recover_dp_orient()
            # Physically disconnected: debounce briefly before waking DSI.
            if _dp_disc_since == 0.0:
                _dp_disc_since = now
                return
            # Dock power-loss glitches (unplugging its charger) drop DP for
            # ~2.5s while the dock reboots. Wait 4s before waking DSI so a
            # transient dock power cycle never triggers the DP<->DSI switch.
            if now - _dp_disc_since < 4.0:
                return
            _dp_disc_since = 0.0
            _ext_lost_since = 0.0
            sync_bypass(False)
            if _had_ext:
                _had_ext = False
                _wake_dsi_until = max(_wake_dsi_until, now + 5.0)
            if not dsi_on:
                _wake_dsi_until = max(_wake_dsi_until, now + 5.0)
                _last_wake_attempt = now
                subprocess.run([SH, 'on'], env=env, check=False)
            elif now < _wake_dsi_until:
                if dsi_dpms and drm_dsi_enabled():
                    _wake_dsi_until = 0.0
                elif now - _last_wake_attempt >= 0.6:
                    _last_wake_attempt = now
                    if not drm_dsi_enabled():
                        subprocess.run([SH, 'on'], env=env, check=False)
                    else:
                        subprocess.run([
                            'hyprctl', 'dispatch', 'hl.dsp.dpms({ action = "enable" })'
                        ], env=env, check=False, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
            return
        _had_ext = True
        _wake_dsi_until = 0.0
        _ext_lost_since = 0.0
        _dp_disc_since = 0.0
        sync_bypass(True)
        if not dsi_on:
            _ext_since = 0.0
            if FLAG.exists() and drm_dsi_enabled():
                now = time.monotonic()
                if _stuck_dsi_since == 0.0:
                    _stuck_dsi_since = now
                    return
                if (now - _stuck_dsi_since >= 1.5
                        and _dsi_nudge_count < 3
                        and now - _last_dsi_nudge >= 10.0):
                    _last_dsi_nudge = now
                    _dsi_nudge_count += 1
                    _stuck_dsi_since = 0.0
                    subprocess.run([
                        'hyprctl', 'eval',
                        "hl.monitor({ output = 'DSI-1', disabled = false, mode = '1080x2400@120', position = '0x0', scale = 2.4, transform = 0 })"
                    ], env=env, check=False, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
                    time.sleep(0.4)
                    subprocess.run([SH, 'off'], env=env, check=False)
            else:
                _stuck_dsi_since = 0.0
            return
        _stuck_dsi_since = 0.0
        _dsi_nudge_count = 0
        if not FLAG.exists():
            return
        now = time.monotonic()
        if _ext_since == 0.0:
            _ext_since = now
            return
        if now - _ext_since < 1.8:
            return
        subprocess.run([SH, 'off'], env=env, check=False)
    except Exception:
        pass

while True:
    env = get_env()
    sig = env.get('HYPRLAND_INSTANCE_SIGNATURE', '')
    xdg = env['XDG_RUNTIME_DIR']
    sock_path = f'{xdg}/hypr/{sig}/.socket2.sock'
    try:
        sync(env)
        with socket.socket(socket.AF_UNIX, socket.SOCK_STREAM) as s:
            s.connect(sock_path)
            s.settimeout(0.3)
            buf = b''
            while True:
                try:
                    d = s.recv(4096)
                except socket.timeout:
                    sync(env)
                    continue
                if not d:
                    break
                buf += d
                while b'\n' in buf:
                    line, buf = buf.split(b'\n', 1)
                    ev = line.decode(errors='ignore')
                    if ev.startswith(('monitoradded>>', 'monitoraddedv2>>')):
                        sync(env, delay_off=True)
                    elif ev.startswith(('monitorremoved>>', 'monitorremovedv2>>')):
                        time.sleep(0.1)
                        sync(env, delay_off=False)
    except Exception:
        time.sleep(1)
