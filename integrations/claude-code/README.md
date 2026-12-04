# Claude Code → Kove

Shows your Claude Code sessions in the island as a native Live activity, and sends notifications. Design: D-57 in
`docs/DECISIONS.md` (it replaces the KDE-job version of D-49).

## What shows where
- **Live page:** a tile per session. Working shows what Claude is doing ("Editing PresetEditor.qml", "Running: npm test…") and
  the elapsed minutes; with a task list it also shows the current task, "3 of 7" and a progress bar. Waiting shows
  "Needs your OK" in an accent colour with a dot on the glyph and "Wants to run: <command>". Done shows "Done · 18 min" and the
  first sentence of Claude's last message, and fades after 10 s. A busy page turns agents into compact rows above the transfers.
- **Timer, countdown and subagents (D-58).** The tile has one bar and one clock. Top right is only "3 of 7". The bar
  is the countdown while one runs, else the task progress. The bottom right is the only clock: the countdown remaining
  ("3:12 left", held at "0:00" until the command ends), else how long the current command has run (m:ss, once it passes
  10 s), else the session's minutes. **Exact-sleep rule:** only a Bash command that is *exactly* `sleep <number>[s|m|h]`
  (`sleep 300`, `sleep 5m`, `sleep 0.5`) is a countdown; `sleep 5 && x`, `sleep $N`, `sleep 1 2`, pipes, loops and
  background runs are normal "Running: ..." lines. While subagents run the action line says "2 subagents · Explore, General
  purpose" and a small second prompt sits behind the glyph. A command that waited for your permission shows no timer.
- **Closed island:** the agent glyph and "project · 3 of 7" with a task list, during a countdown "project · 4 min left" with the thin bar (never seconds), "project · 2 subagents" while subagents run, else "project · editing" (or running, reading, searching, working); the verb rolls when it changes. While Claude waits for you it shows
  "Needs your OK" with the accent dot.
- **Click** a tile or an opened row to raise the window Claude runs in. Kove finds it from the process chain (and, for a
  Flatpak, the app id); it never guesses. If no window is found the tile is simply not clickable.
- **Notifications** (work without Kove): "Needs your OK" immediately at Critical urgency, and "Done" for runs of at least
  `KOVE_CLAUDE_DONE_MIN_SECONDS` (default 30) with Claude's first sentence. Clicking one raises the same window when Kove is running.
- There are **no approve/reject buttons** in v1; that is deliberately deferred.

## When a tile goes away (D-79)
- **A turn ends:** Done for 10 s, then gone. A late event cannot bring it back; a new prompt, a tool call or a request for you can.
- **You interrupt (Esc, Ctrl-C), also on a permission prompt:** Claude Code runs no hook for this, so the aggregator reads the
  end of the transcript (see Privacy). The tile disappears within about 25 s, with no Done and no notification.
- **The process dies or its window is closed:** gone within about 15 s.
- **Background subagents:** the tile stays working until they finish. A background shell command shows Done, then a new turn
  when it ends.
- **Anything else that goes silent:** dropped after 10 minutes. A request waiting for you has no time limit.

## Install
Needs `python-dbus` and PyGObject (Arch `python-dbus python-gobject`, Debian/Ubuntu `python3-dbus python3-gi`, Fedora
`python3-dbus python3-gobject`, openSUSE `python3-dbus-python python3-gobject`). `./install.sh` copies the scripts to
`~/.local/share/kove/claude-code/` and prints the hooks snippet; `./install.sh --merge` also adds it to
`~/.claude/settings.json` after a timestamped backup. A session that was already running picked the hooks up on a later
tool call in testing; if yours does not, start a new session. Check that a prompt creates a tile.

## The Claude Code widget and the status line (opt-in, D-60)
The widget shows your plan's usage (or an estimated spend on an API key) and what your sessions got done. That needs the
status-line payload, which Claude Code pipes to a `statusLine` command on every render; the hooks do not carry it.
- **Enable:** `./install.sh --statusline`. It saves your current `statusLine` (it is restored as it was), writes a timestamped
  `settings.json.bak-<date>`, replaces the command with `kove_statusline.py` and prints the before and after.
  **Disable:** `./install.sh --statusline-remove` (restores your original, or removes the key when you had none).
- **Chaining:** the helper runs your original status line every time, through the shell with the same environment, working
  directory and stdin and no timeout, and passes its output and exit status through unchanged. With no original it prints
  nothing, so your terminal looks exactly as before.
- **What is collected:** the 5 h and 7 d usage percentages and reset times, context %, session cost, lines added and removed,
  and the session id. Nothing else: no transcript path, folder, model, prompt or file content. It lives in the aggregator's
  memory; finished sessions the widget remembers (at most 5) live in plasmashell's memory and are gone when it restarts.
- **Known limitation: usage comes only from terminal sessions.** If you use Claude Code only through the VS Code extension (or
  any other non-terminal front end), the widget cannot show your plan usage; it shows what it last saw (with its age) or nothing.
  This is a limit of what Claude Code exposes, not a Kove setting.
- **Where usage comes from (for now):** Pro and Max usage needs a **terminal** `claude` session. The status line is a terminal
  feature: the VS Code extension runs Claude Code headless and never calls it, hooks carry no `rate_limits`, the extension's
  rate-limit events are not readable by us, and Claude Code keeps no local rate-limit file. Until it does, a VS Code-only setup
  shows no usage; sessions running with none ever seen make the 1x1's hover say "Usage comes from terminal sessions". The
  aggregator already accepts `rate_limits` from any hook payload (same parsing, numbers only), so VS Code sessions will report
  with no change here if Claude Code ever adds it.
- **Last known usage:** the widget keeps the 5 h and 7 d windows (percent, reset time and when they were reported, nothing
  else) in the plasmoid's settings, so a restart still shows the last ring until the window resets. Usage not reported for
  10 minutes is shown with its age ("updated 12 min ago") in place of the detail line.
- **Why we don't read your token:** Claude's own usage page is fed by an undocumented OAuth endpoint. Using it would mean
  reading your login token from disk and calling Anthropic's API on your behalf, which this project does not do: nothing here
  touches credentials or makes network requests for Claude.
- **Pro/Max vs API key:** plan usage (`rate_limits`) exists only for Claude.ai subscribers, after the first response of a
  session. Subscribers see the usage ring and never dollars. With an API key (or behind a gateway) there is no plan usage, so
  the widget shows the estimated cost of the sessions seen since plasmashell started; Claude Code computes that estimate
  client-side, so treat it as approximate.
- **Cost:** about 15 ms per render, and a report is sent only when a value changed, at most once per 2 s per session.

## Privacy
**The transcript's last entry is read (D-79).** An interrupt leaves no hook, only a line in the session's transcript. While a
session is working or waiting and has been quiet for 10 s, the aggregator reads at most the last 256 KB of that transcript
(only a `.jsonl` file under `~/.claude/projects`, or `$CLAUDE_CONFIG_DIR`) and checks whether the last entry is "interrupted by
user". Nothing from the file is stored, logged or sent anywhere.

Command text, file names, the task list and Claude's message are held in memory to be displayed; none of it is written to
disk or to the logs (`${XDG_STATE_HOME:-~/.local/state}/kove/claude-code.log` carries error types only). The aggregator also
records each session's process ids (no names or command lines) so Kove can find the right window. The "needs your OK" and
"done" notifications do carry the project name and Claude's first sentence: they go to the desktop's notification history
and, if KDE Connect's notification sync is on, to your phone.

## How it works
Hooks write one JSON event to `$XDG_RUNTIME_DIR/kove/agents.sock` (about 15 ms, always exit 0 and print nothing). The first
SessionStart or UserPromptSubmit starts one aggregator per user. It owns `io.github.asutosh2203.Kove.Agents` on the session
bus (`Agents1`: `List`, `Changed`, `RaiseRequested`, versioned JSON), and exits 60 s after its last session. Kove only
watches that name, so nothing runs while no session does. The protocol is agent-agnostic (kind "agent"): another agent can
use the same interface with no Kove change.

## Limits
- **tmux, screen, systemd services:** a session whose process chain has no window (and no app scope) is not clickable.
  It still shows, and notifications still work. A tmux lookup to make such tiles clickable is planned (`docs/ROADMAP.md`).
- **Flatpak terminals and editors** are sandboxed: their hooks never start the aggregator, and they can only reach it if you
  expose the socket directory, once per app:
  `flatpak override --user --filesystem=xdg-run/kove <app-id>`. Without it they log a one-time hint and do nothing.
- An event fired within milliseconds of the prompt that starts the aggregator can be dropped; real prompts and tool calls are
  seconds apart.

## Uninstall
Run `./install.sh --statusline-remove` if you enabled the status line. Remove the hook entries pointing at `kove_hook.py`
from `~/.claude/settings.json` by hand: there is no removal flag for the hooks (restoring a `settings.json.bak-kove-<time>`
backup also undoes later changes). Then `rm -r ~/.local/share/kove/claude-code ~/.local/state/kove`, and delete the
`settings.json.bak-*` backups when you no longer need them. `$XDG_RUNTIME_DIR/kove/` is cleared at logout.

## Tests
`cd integrations/claude-code && python3 -m unittest -q` (the end-to-end tests need a session bus and no running aggregator and
skip otherwise).
