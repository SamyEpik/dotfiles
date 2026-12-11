# Claude instructions for this repo

## Git
- Never add a `Co-Authored-By: Claude ...` trailer (or any other Claude/AI attribution) to commit messages or PR descriptions in this repo.
- Use the commit message exactly as given.

## Known issues

### Black screen after unlock following lid-close suspend (seen once: 2026-12-10)
Not reproduced. If it happens again, investigate before changing config.

**What happened.** The lid was closed and the laptop suspended (suspend-then-hibernate, via logind). On lid open, the hyprlock screen was visible. The screen went black right after the unlock. The unlock was by fingerprint, about 1 s after resume (10:52:21 resume, 10:52:22 unlock). Hyprland did not crash. `hyprctl monitors` showed `dpmsStatus: 0` for eDP-1 (panel powered off, not disabled). After a second lock and unlock the panel came back on.

**Recovery (from another TTY):**
```sh
hyprctl -i 0 dispatch 'hl.dsp.dpms({action = "on"})'
# if Hyprland ignores it while its VT is inactive:
(sleep 5; hyprctl -i 0 dispatch 'hl.dsp.dpms({action = "on"})') &   # then Ctrl+Alt+F1
```

**Guesses (unconfirmed):**
- The 30 s listener in `hypr/hypridle.conf` (`pidof hyprlock && dpms off`) is most likely involved. It can fire before suspend, or soon after resume while hyprlock still runs. `after_sleep_cmd` turns the panel back on, but hypridle still counts the session as idle.
- A fingerprint unlock (hyprlock `auth:fingerprint`; on this ThinkPad the reader may be in the power button) is not a keyboard or pointer event. So the idle listeners' `on-resume = dpms on` never runs, and the panel can stay off after the lock goes away.
- A race at resume between `after_sleep_cmd` (dpms on) and aquamarine restoring the CRTC / re-enabling the seat.
- Possible fixes, not applied: make the 30 s listener check again that hyprlock runs right before it turns the panel off; remove the 30 s listener (the 330 s one remains); add a dpms-on hook that runs on unlock.

**Ruled out:**
- `lid.sh`: it disables eDP-1 only when an external monitor is connected, and none was. The panel was dpms off, not `disabled`.
- The dpms dispatcher syntax: `hyprctl dispatch 'hl.dsp.dpms({action = "on"})'` returns `ok` and works (tested on Hyprland 0.57.2).
- A Hyprland or hyprlock crash: the same Hyprland instance kept running, and hyprlock exited normally after auth.
- The `spd5118 ... resume ... error -6` kernel message on every resume: it appears on all resumes, including normal ones (RAM temperature sensor).
- The pam_unix `conversation failed` lines from hyprlock: they appear on every fingerprint unlock, including normal ones.

**Where to look:** `journalctl -b` (Lid/PM/suspend events), `journalctl --user -b | grep hyprlock` (unlock times), `$XDG_RUNTIME_DIR/hypr/<instance>/hyprland.log` (no timestamps; search `Restoring crtc`, `Disabling seat`). Versions at the time: hyprland 0.57.2, hypridle 0.1.8, hyprlock 0.9.7.
