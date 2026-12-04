import unittest
import json
import os
import subprocess
import sys
import tempfile
from kove_logic import *


class T(unittest.TestCase):
    def test_project(self):
        self.assertEqual(project_name("/a/b/groove/", lambda p: False), "groove")
        self.assertEqual(project_name("", lambda p: False), "project")

    def test_project_is_the_git_root(self):
        d = tempfile.mkdtemp()
        repo, sub, wt, plain = (os.path.join(d, x) for x in ("groove", "groove/contents/ui", "tree", "notes/today"))
        for p in (sub, wt, plain):
            os.makedirs(p)
        os.mkdir(os.path.join(repo, ".git"))
        with open(os.path.join(wt, ".git"), "w") as f:
            f.write("gitdir: /elsewhere")  # a worktree's .git is a file
        self.assertEqual(project_name(sub), "groove")
        self.assertEqual(project_name(repo), "groove")
        self.assertEqual(project_name(wt), "tree")
        self.assertEqual(project_name(plain), "today")

    def test_routes(self):
        r = Routes(cap=2)
        r.remember(1, "a")
        r.remember(2, "b")
        r.remember(3, "c")
        self.assertIsNone(r.session_for(1, "default"))  # evicted
        self.assertEqual(r.session_for(3, "default"), "c")
        self.assertIsNone(r.session_for(3, "other"))
        self.assertIsNone(r.session_for(99, "default"))

    def test_notifications_carry_their_session(self):
        out = Hub().handle(self.ev("PermissionRequest", tool_name="Bash", tool_input={}), 1)
        self.assertEqual(out[0]["sid"], "s1")

    def test_action(self):
        self.assertEqual(action_for_tool("Edit", {"file_path": "/x/main.qml"}), ("edit", "main.qml"))
        self.assertEqual(action_for_tool("Bash", {"command": "npm  test --  --watch all now"}), ("run", "npm test -- --watch"))
        self.assertEqual(action_for_tool("Grep", {}), ("search", ""))
        self.assertEqual(action_for_tool("Weird", None), ("other", ""))
        self.assertEqual(waiting_command("Bash", {"command": "rm -rf  build"}), "rm -rf build")
        self.assertEqual(waiting_command("Edit", {"file_path": "a/m.qml"}), "Editing m.qml")

    def test_scope(self):
        self.assertEqual(scope_app_id("app-com.microsoft.VSCode-3386.scope"), "com.microsoft.VSCode")
        self.assertEqual(scope_app_id("app-flatpak-org.mozilla.firefox-99.scope"), "org.mozilla.firefox")
        self.assertEqual(scope_app_id("app-gnome-code-12.scope"), "code")
        self.assertEqual(scope_app_id("app-org.x.my-app-3.scope"), "org.x.my-app")
        self.assertEqual(scope_app_id("tab(1547).scope"), "")
        self.assertEqual(scope_app_id(""), "")

    def test_status(self):
        self.assertEqual(status_for_tool("Edit", {"file_path": "/x/main.qml"}), "Editing main.qml")
        self.assertEqual(status_for_tool("Bash", {"command": "node --test tests/*.cjs"}), "Running tests")
        self.assertEqual(status_for_tool("Bash", {"command": "ls"}), "Running a command")
        self.assertEqual(status_for_tool("WebSearch", {}), "Searching the web")
        self.assertEqual(status_for_tool("Weird", None), "Working")

    def test_sentence(self):
        self.assertEqual(first_sentence("**Done.** Fixed `foo`.\n\n```py\nx=1\n```"), "Done.")
        self.assertEqual(first_sentence("I fixed `foo` in [bar](http://x). More."), "I fixed foo in bar.")
        self.assertEqual(first_sentence("# Title\nSomething v1.2 works"), "Title Something v1.2 works")
        self.assertEqual(len(first_sentence("a" * 200)), 80)
        self.assertEqual(first_sentence(None), "")

    def test_counts(self):
        self.assertEqual(task_counts({}), (0, 0, ""))
        t = {"1": {"subject": "A", "status": "completed"}, "2": {"subject": "B", "status": "in_progress"},
             "3": {"subject": "C", "status": "pending"}}
        self.assertEqual(task_counts(t), (1, 3, "B"))

    def test_threshold(self):
        self.assertTrue(done_ping(30, 30))
        self.assertFalse(done_ping(29.9, 30))

    def ev(self, kind, **kw):
        return dict(hook_event_name=kind, session_id="s1", cwd="/p/groove", **kw)

    def snap(self, hub, i=0):
        return hub.snapshot()["sessions"][i]

    def test_sleep_grammar(self):
        ok = {"sleep 5": 5, "sleep 5s": 5, "sleep 5m": 300, "sleep 2h": 7200, "sleep 0.5": 0.5, "  sleep   90 \n": 90, "sleep 1.5m": 90}
        for cmd, total in ok.items():
            self.assertEqual(parse_sleep(cmd), total, cmd)
        for cmd in ("sleep 5 && x", "sleep 5; x", "sleep $N", "sleep 1 2", "sleep 5 &", "sleep", "sleep 0", "sleep -1", "sleep 5d",
                    "sleep 5 | cat", "x && sleep 5", "sleep 5\nls", "sleep 1e3", "sleep inf", "while true; do sleep 1; done",
                    "./sleep 5", "sleep 5m # wait", "sleep $(echo 5)", "", None):
            self.assertIsNone(parse_sleep(cmd), cmd)

    def test_sleep_loops_and_a_trailing_echo(self):
        ok = {"for i in $(seq 1 30); do sleep 1; done; echo done": 30, "for i in $(seq 1 30); do sleep 1; done": 30,
              "for n in $(seq 10); do sleep 0.5; done && echo \"all done\"": 5, "for i in {1..20}; do sleep 2s; done": 40,
              "for i in $(seq 5 9); do sleep 1m; done; echo ok": 300}
        for cmd, total in ok.items():
            self.assertEqual(parse_sleep(cmd), total, cmd)
        for cmd in ("for i in $(seq 1 $N); do sleep 1; done", "for i in $(seq 1 30); do sleep $i; done",
                    "for i in $(seq 1 30); do sleep 1; echo $i; done", "for i in $(seq 1 30); do sleep 1; done; rm -rf x",
                    "for i in $(seq 1 30); do sleep 1; done; echo $(whoami)", "for i in $(seq 1 30); do sleep 1; done; echo `id`",
                    "for i in $(seq 1 30); do sleep 1; done & echo hi", "for i in $(seq 30 1); do sleep 1; done",
                    "for i in $(seq 1 999999999); do sleep 1; done", "for i in $(seq 1 3); do sleep 0; done",
                    "for i in $(seq 1 30); do sleep 1; done | cat", "sleep 30; echo done; ls", "echo hi; sleep 5", "sleep 30 && echo done"):
            self.assertIsNone(parse_sleep(cmd), cmd)

    def bash(self, h, tid, cmd, now, **kw):
        return h.handle(self.ev("PreToolUse", tool_name="Bash", tool_use_id=tid, tool_input={"command": cmd}, **kw), now)

    def test_command_timer_and_countdown(self):
        h = Hub()
        self.bash(h, "t1", "npm test", 100)
        s = self.snap(h)
        self.assertEqual((s["toolStartedAt"], s["countdown"]), (100, None))
        h.handle(self.ev("PostToolUse", tool_use_id="t1"), 130)
        self.assertEqual(self.snap(h)["toolStartedAt"], 0)
        self.bash(h, "t2", "sleep 5m", 200)
        self.assertEqual(self.snap(h)["countdown"], {"total": 300, "startedAt": 200})
        h.handle(self.ev("PostToolUseFailure", tool_use_id="t2"), 210)  # a failed or interrupted tool ends too
        self.assertIsNone(self.snap(h)["countdown"])
        self.bash(h, "t3", "sleep 5 && echo hi", 300)
        self.assertIsNone(self.snap(h)["countdown"])
        self.assertEqual(self.snap(h)["toolStartedAt"], 300)

    def test_subagent_tools_do_not_drive_the_timer_and_stop_clears(self):
        h = Hub()
        h.handle(self.ev("UserPromptSubmit"), 1)
        self.bash(h, "t1", "sleep 60", 10, agent_id="a1")
        self.assertEqual(self.snap(h)["toolStartedAt"], 0)
        self.bash(h, "t2", "make", 20)
        self.bash(h, "t3", "sleep 30", 25)
        self.assertEqual(self.snap(h)["countdown"]["startedAt"], 25)  # the latest running tool leads
        h.handle(self.ev("PostToolUse", tool_use_id="t3"), 30)
        self.assertEqual(self.snap(h)["toolStartedAt"], 20)
        h.handle(self.ev("PermissionDenied", tool_use_id="t2"), 31)
        self.assertEqual(self.snap(h)["toolStartedAt"], 0)
        self.bash(h, "t4", "make", 40)
        h.handle(self.ev("Stop"), 50)
        self.assertEqual(self.snap(h)["toolStartedAt"], 0)

    def test_permission_prompt_drops_the_unknown_start(self):
        h = Hub()
        self.bash(h, "t1", "sleep 30", 10)
        h.handle(self.ev("PermissionRequest", tool_name="Bash", tool_input={"command": "sleep 30"}), 11)
        self.assertEqual((self.snap(h)["toolStartedAt"], self.snap(h)["countdown"]), (0, None))

    def test_idle_prompt_is_quiet(self):
        h = Hub()
        idle = self.ev("Notification", notification_type="idle_prompt", message="Claude is waiting for your input")
        self.assertEqual(h.handle(idle, 1), [])
        self.assertEqual(h.snapshot()["sessions"], [])  # a ping alone creates no session
        self.bash(h, "t1", "ls", 10)
        before = self.snap(h)
        self.assertEqual(h.handle(idle, 20), [])
        self.assertEqual(self.snap(h), before)  # nothing changes, not even the update time
        h.handle(self.ev("PermissionRequest", tool_name="Bash", tool_input={"command": "ls"}), 30)
        self.assertEqual(h.handle(idle, 40), [])
        self.assertEqual(self.snap(h)["state"], "waiting")  # a real request is not answered by an idle ping
        out = h.handle(self.ev("Notification", notification_type="elicitation_dialog", message="Pick one"), 50)
        self.assertEqual((out[0]["op"], self.snap(h)["state"]), ("notify", "waiting"))

    def test_subagents_tracked_and_bounded(self):
        h = Hub()
        h.handle(self.ev("UserPromptSubmit"), 0)
        h.handle(self.ev("SubagentStart", agent_id="a1", agent_type="Explore"), 1)
        h.handle(self.ev("SubagentStart", agent_id="a2", agent_type="Plan"), 2)
        self.assertEqual(self.snap(h)["subagents"], [{"id": "a1", "type": "Explore"}, {"id": "a2", "type": "Plan"}])
        h.handle(self.ev("SubagentStop", agent_id="a1", agent_type="Explore"), 3)
        self.assertEqual(self.snap(h)["subagents"], [{"id": "a2", "type": "Plan"}])
        h.handle(self.ev("SubagentStop", agent_id="nope"), 4)
        for i in range(40):
            h.handle(self.ev("SubagentStart", agent_id="x%d" % i), 5)
        self.assertEqual(len(self.snap(h)["subagents"]), MAX_TRACKED)
        h.handle(self.ev("UserPromptSubmit"), 6)
        self.assertEqual(self.snap(h)["subagents"], [])

    def test_running_tools_bounded(self):
        h = Hub()
        for i in range(50):
            self.bash(h, "t%d" % i, "make", i)
        self.assertEqual(len(h.sessions["s1"].running), MAX_TRACKED)

    def test_snapshot_never_carries_the_command(self):
        h = Hub()
        self.bash(h, "t1", "sleep 5m", 1)  # only the existing short target (D-57) shows it; the new fields are numbers
        s = self.snap(h)
        self.assertEqual(set(s["countdown"]), {"total", "startedAt"})
        self.assertNotIn("command", json.dumps(s).replace("waitingCommand", ""))

    def test_deadline(self):
        h = Hub()
        self.assertEqual(h.deadline(5, 60), 65)  # empty: the idle exit
        self.assertEqual(h.deadline(30, 60), 65)
        self.bash(h, "t1", "make", 100)
        self.assertEqual(h.deadline(101, 60), 100 + IDLE_TIMEOUT)
        h.handle(self.ev("PermissionRequest", tool_name="Bash", tool_input={}), 110)
        self.assertIsNone(h.deadline(111, 60))  # waiting never expires: no wakeup at all
        h.handle(self.ev("Stop"), 120)
        self.assertEqual(h.deadline(121, 60), 120 + DONE_LINGER)

    def test_working_and_done(self):
        h = Hub()
        h.handle(self.ev("PreToolUse", tool_name="Edit", tool_input={"file_path": "a/m.qml"}), 1)
        s = self.snap(h)
        self.assertEqual((s["state"], s["action"], s["target"], s["project"], s["agent"]), ("working", "edit", "m.qml", "groove", "claude-code"))
        self.assertNotIn("lastMessage", s)
        out = h.handle(self.ev("Stop", last_assistant_message="All set. Bye"), 40)
        s = self.snap(h)
        self.assertEqual((s["state"], s["lastMessage"]), ("done", "All set."))
        self.assertEqual(out[0]["summary"], "groove · All set.")
        self.assertEqual(json.loads(json.dumps(h.snapshot()))["v"], 1)

    def test_short_run_no_ping(self):
        h = Hub()
        h.handle(self.ev("PreToolUse", tool_name="Read", tool_input={}), 0)
        self.assertEqual(h.handle(self.ev("Stop", last_assistant_message="ok."), 5), [])

    def test_waiting_notifies_and_clears(self):
        h = Hub()
        out = h.handle(self.ev("PermissionRequest", tool_name="Bash", tool_input={"command": "rm -rf build"}), 1)
        self.assertTrue(out[0]["urgent"])
        self.assertEqual(out[0]["summary"], "groove · Needs your OK")
        s = self.snap(h)
        self.assertEqual((s["state"], s["waitingCommand"], s["waitingAction"]), ("waiting", "rm -rf build", "run"))
        h.handle(self.ev("PostToolUse", tool_name="Bash", tool_input={}), 2)
        self.assertEqual(self.snap(h)["state"], "working")
        self.assertEqual((self.snap(h)["waitingCommand"], self.snap(h)["waitingAction"]), ("", ""))
        h.handle(self.ev("PermissionRequest", tool_name="Edit", tool_input={"file_path": "a/m.qml"}), 3)
        self.assertEqual((self.snap(h)["waitingCommand"], self.snap(h)["waitingAction"]), ("Editing m.qml", "edit"))

    def test_todos_and_task_events(self):
        h = Hub()
        todos = [{"content": "A", "status": "completed"}, {"content": "B", "status": "in_progress"}]
        h.handle(self.ev("PreToolUse", tool_name="TodoWrite", tool_input={"todos": todos}), 1)
        s = self.snap(h)
        self.assertEqual((s["done"], s["total"], s["task"]), (1, 2, "B"))
        g = Hub()
        g.handle(self.ev("UserPromptSubmit"), 0)
        g.handle(self.ev("TaskCreated", task_id="1", task_subject="A"), 1)
        g.handle(self.ev("TaskCreated", task_id="2", task_subject="B"), 1)
        g.handle(self.ev("TaskCompleted", task_id="1"), 2)
        self.assertEqual((self.snap(g)["done"], self.snap(g)["total"]), (1, 2))

    def test_linger_then_gone_and_new_prompt_restarts(self):
        h = Hub()
        h.handle(self.ev("PreToolUse", tool_name="Read", tool_input={}), 0)
        h.handle(self.ev("Stop", last_assistant_message="x."), 1)
        self.assertFalse(h.tick(10.9))
        self.assertTrue(h.tick(11))
        self.assertEqual(h.snapshot()["sessions"], [])
        h.handle(self.ev("PreToolUse", tool_name="Read", tool_input={}), 20)
        h.handle(self.ev("Stop", last_assistant_message="x."), 20)
        h.handle(self.ev("PreToolUse", tool_name="Read", tool_input={}), 21)  # straggler
        self.assertEqual(self.snap(h)["state"], "done")
        h.handle(self.ev("UserPromptSubmit"), 22)
        self.assertEqual((self.snap(h)["state"], self.snap(h)["startedAt"]), ("working", 22))

    def test_expiry_spares_waiting(self):
        h = Hub()
        h.handle(self.ev("PermissionRequest", tool_name="Bash", tool_input={}), 0)
        h.handle(dict(self.ev("PreToolUse", tool_name="Read", tool_input={}), session_id="s2"), 0)
        self.assertTrue(h.tick(IDLE_TIMEOUT + 1))
        self.assertEqual([s["id"] for s in h.snapshot()["sessions"]], ["s1"])

    def test_session_start_end_and_idle(self):
        h = Hub()
        h.handle(self.ev("SessionStart"), 0)
        self.assertEqual(h.snapshot()["sessions"], [])
        self.assertEqual(h.idle_for(0), 0)
        self.assertEqual(h.idle_for(61), 61)
        h.handle(self.ev("UserPromptSubmit"), 62)
        self.assertEqual(h.idle_for(63), 0)
        h.handle(self.ev("SessionEnd"), 64)
        self.assertEqual(h.snapshot()["sessions"], [])

    def test_pids_and_scope(self):
        h = Hub()
        h.handle(self.ev("UserPromptSubmit", pids=[502116, 3646, 3386], scope="app-com.microsoft.VSCode-3386.scope"), 0)
        s = self.snap(h)
        self.assertEqual((s["pids"], s["scopeApp"]), ([502116, 3646, 3386], "com.microsoft.VSCode"))
        self.assertNotIn("scope", s)
        self.assertNotIn("cwd", s)

    def test_ordering_by_start(self):
        h = Hub()
        h.handle(dict(self.ev("UserPromptSubmit"), session_id="b"), 5)
        h.handle(dict(self.ev("UserPromptSubmit"), session_id="a"), 1)
        self.assertEqual([s["id"] for s in h.snapshot()["sessions"]], ["a", "b"])

    def test_log_never_has_content(self):
        logged = []
        secret = "SECRET-COMMAND-rm-rf"
        ingest(Hub(), ('{"session_id": "x", "tool_input": {"command": "%s"' % secret).encode(), 0, logged.append)
        ingest(Hub(), b"[1]", 0, logged.append)
        ingest(Hub(), json.dumps({"session_id": "x", "hook_event_name": "PreToolUse", "tool_name": secret,
                                  "tool_input": {"command": secret, "file_path": secret}}).encode(), 0, logged.append)
        self.assertEqual(len(logged), 1)
        self.assertNotIn(secret, " ".join(logged))


class StuckTest(unittest.TestCase):
    """D-79: the event sequences recorded from Claude Code 2.1.330/2.1.332."""

    def setUp(self):
        self.procs, self.marks = {10: 111}, {}
        self.h = Hub(started_at=self.procs.get, interrupted_at=self.marks.get)

    def send(self, kind, now, **kw):
        return self.h.handle(dict(hook_event_name=kind, session_id="s", cwd="/p/x", **kw), now)

    def prompt(self, now):
        self.send("UserPromptSubmit", now, transcript_path="t", pids=[10, 1], owner=[10, 111])

    def run_until(self, end):
        """Wakes the hub only at its own deadlines, as the daemon does."""
        for _ in range(1000):
            due = self.h.deadline(self.now, 60)
            if due is None or due > end:
                break
            self.now = due
            self.h.tick(due)
            if not self.h.sessions:
                break
        return [s["state"] for s in self.h.snapshot()["sessions"]]

    def test_interrupts_drop_silently_within_the_check(self):
        for events in ([], [("PreToolUse", {"tool_name": "Bash", "tool_use_id": "t", "tool_input": {"command": "sleep 60"}})],
                       [("PermissionRequest", {"tool_name": "Bash"}), ("Notification", {"notification_type": "permission_prompt"})]):
            self.setUp()
            self.prompt(100)
            for i, (kind, kw) in enumerate(events):
                self.send(kind, 101 + i * 6, **kw)
            self.marks["t"], self.now = 110, 110
            self.assertEqual(self.run_until(110 + QUIET + CHECK_EVERY), [], events)

    def test_permission_prompt_does_not_answer_the_request(self):
        self.prompt(0)
        self.send("PermissionRequest", 1, tool_name="Bash")
        self.assertEqual(self.send("Notification", 7, notification_type="permission_prompt"), [])
        self.now = 7
        self.assertEqual(self.run_until(5000), ["waiting"])  # no marker, live process: it keeps waiting

    def test_late_events_never_revive(self):
        self.prompt(0)
        self.send("Stop", 5)
        self.h.tick(16)
        for kind, kw in (("SubagentStop", {"agent_id": "a"}), ("PostToolUse", {}), ("PostToolUseFailure", {}), ("Stop", {}),
                         ("SubagentStart", {"agent_id": "a"}), ("PreToolUse", {"agent_id": "a", "tool_name": "Bash"}),
                         ("Notification", {"notification_type": "agent_completed"}), ("TaskCompleted", {"task_id": "1"})):
            self.send(kind, 20, **kw)
            self.assertEqual(self.h.sessions, {}, kind)
        for kind, kw in (("PreToolUse", {"tool_name": "Read"}), ("PermissionRequest", {}),
                         ("Notification", {"notification_type": "elicitation_dialog"}), ("UserPromptSubmit", {})):
            self.h.sessions.clear()
            self.send(kind, 30, **kw)
            self.assertEqual(len(self.h.sessions), 1, kind)

    def test_a_request_during_the_linger_revives(self):
        self.prompt(0)
        self.send("Stop", 5)
        self.send("PermissionRequest", 6)
        self.h.tick(100)
        self.assertEqual(self.h.sessions["s"].state, "waiting")

    def background(self):
        self.prompt(0)
        self.send("SubagentStart", 3, agent_id="a", agent_type="general-purpose")
        self.send("Stop", 4, bg_subagents=1)
        self.send("SubagentStop", 5, agent_id="internal")  # an untracked one changes nothing
        self.send("PreToolUse", 6, agent_id="a", tool_name="Bash")
        self.assertEqual(self.h.sessions["s"].state, "working")

    def test_background_subagent_keeps_working_until_it_stops(self):
        self.background()
        self.send("SubagentStop", 26, agent_id="a")
        self.assertEqual(self.h.sessions["s"].state, "done")
        self.send("UserPromptSubmit", 26.1)
        self.send("Stop", 28, bg_subagents=0)
        self.assertEqual(self.h.sessions["s"].state, "done")

    def test_background_count_without_a_tracked_subagent_is_done(self):
        self.prompt(0)  # the SubagentStart was missed: nothing could ever end the wait
        self.send("Stop", 4, bg_subagents=1)
        self.assertEqual(self.h.sessions["s"].state, "done")

    def test_one_done_ping_per_turn_with_a_background_subagent(self):
        self.prompt(0)
        self.send("SubagentStart", 3, agent_id="a")
        self.assertEqual(len(self.send("Stop", 40, bg_subagents=1, last_assistant_message="Started it.")), 1)
        self.assertEqual(self.send("SubagentStop", 90, agent_id="a"), [])
        self.send("UserPromptSubmit", 90.1)  # the report-back is a new turn with its own clock
        self.assertEqual(self.send("Stop", 92, bg_subagents=0, last_assistant_message="It is done."), [])

    def test_background_subagent_that_never_reports_expires(self):
        self.background()
        self.now = 6
        self.assertEqual(self.run_until(6 + IDLE_TIMEOUT - 1), ["working"])
        self.h.tick(6 + IDLE_TIMEOUT + 1)
        self.assertEqual(self.h.sessions, {})

    def test_dead_process_drops_and_unknown_owner_does_not(self):
        self.prompt(0)
        del self.procs[10]
        self.now = 1
        self.assertEqual(self.run_until(1 + CHECK_EVERY), [])
        for owner in (None, [99, 5], [10, 222]):  # absent, a sandbox's pid, a reused pid
            self.setUp()
            self.send("UserPromptSubmit", 0, pids=[99], owner=owner)
            self.now = 1
            self.assertEqual(self.run_until(500), ["working"], owner)
            self.assertIsNone(self.h.next_check)

    def test_old_marker_long_tool_and_countdown_survive(self):
        self.marks["t"] = 50  # an interrupt of the turn before this one
        self.prompt(100)
        self.send("PreToolUse", 101, tool_name="Bash", tool_use_id="t", tool_input={"command": "sleep 5m"})
        self.now = 101
        self.assertEqual(self.run_until(400), ["working"])
        self.assertEqual(self.h.snapshot()["sessions"][0]["countdown"]["total"], 300)
        del self.marks["t"]  # no transcript, or a format we do not know
        self.assertEqual(self.run_until(600), ["working"])

    def test_no_check_without_a_live_session(self):
        self.assertEqual(self.h.deadline(0, 60), 60)
        self.prompt(1)
        self.send("Stop", 2)
        self.assertEqual(self.h.deadline(2, 60), 2 + DONE_LINGER)


class TranscriptTest(unittest.TestCase):
    AT = "2026-12-04T21:55:04.500Z"

    def line(self, kind, content, **kw):
        return json.dumps(dict(type=kind, timestamp=self.AT, message={"content": content}, **kw)).encode() + b"\n"

    def marker(self, text="[Request interrupted by user]", **kw):
        return self.line("user", [{"type": "text", "text": text}], **kw)

    def test_marker_is_the_last_conversation_entry(self):
        books = b'{"type": "cost-state"}\n{"type": "last-prompt"}\n'
        for m in INTERRUPT_MARKERS:
            self.assertAlmostEqual(interrupt_time(b"half a li\n" + self.marker(m) + books), 1796421304.5)
        for tail in (b"", b"garbage", self.marker() + b"{cut", self.marker() + self.line("assistant", []),
                     self.marker() + self.line("user", "go on"), self.line("user", "[Request interrupted by user]"),
                     self.marker("[Request interrupted by user] and more"), self.marker(isSidechain=True), b"[1]\n",
                     b'{"type": "user"}\n', self.line("assistant", [{"type": "tool_use"}])):
            self.assertIsNone(interrupt_time(tail), tail)

    def test_only_a_regular_transcript_under_projects_is_read(self):
        import kove_daemon as D
        root, other = tempfile.mkdtemp(), tempfile.mkdtemp()
        good, outside = os.path.join(root, "a.jsonl"), os.path.join(other, "a.jsonl")
        for p in (good, outside, os.path.join(root, "a.txt")):
            with open(p, "wb") as f:
                f.write(b"x" * (2 * D.TAIL) + b"\n" + self.marker())  # only the tail is read
        os.symlink(outside, os.path.join(root, "link.jsonl"))
        os.mkfifo(os.path.join(root, "pipe.jsonl"))
        self.assertIsNotNone(D.interrupted_at(good, root))
        for p in (outside, os.path.join(root, "a.txt"), os.path.join(root, "link.jsonl"), os.path.join(root, "pipe.jsonl"),
                  os.path.join(root, "..", os.path.basename(other), "a.jsonl"), os.path.join(root, "none.jsonl"), root, "\0.jsonl"):
            self.assertIsNone(D.interrupted_at(p, root), p)


class HookTest(unittest.TestCase):
    def test_owner_skips_shells(self):
        import kove_hook
        proc = tempfile.mkdtemp()
        for pid, comm in ((40, "sh"), (30, "claude")):
            os.mkdir(os.path.join(proc, str(pid)))
            with open(os.path.join(proc, str(pid), "stat"), "w") as f:
                f.write("%d (%s) S 1 %s %d 0" % (pid, comm, " ".join("0" * 17), 700 + pid))
        self.assertEqual(kove_hook.owner([40, 30], proc), [30, 730])
        self.assertIsNone(kove_hook.owner([99], proc))
        self.assertEqual(kove_hook.background_subagents([{"type": "subagent", "status": "running"}, {"type": "shell", "status": "running"}, 1]), 1)
        self.assertEqual(kove_hook.background_subagents(None), 0)

    def test_ancestors_stop_before_systemd(self):
        import kove_hook
        proc = tempfile.mkdtemp()
        for pid, comm, ppid in ((30, "claude", 20), (20, "code (x)", 10), (10, "systemd", 1)):
            os.mkdir(os.path.join(proc, str(pid)))
            with open(os.path.join(proc, str(pid), "stat"), "w") as f:
                f.write("%d (%s) S %d 0" % (pid, comm, ppid))
        self.assertEqual(kove_hook.ancestors(30, proc), [30, 20])

    def sandboxed(self, d_state, d_run):
        info = os.path.join(d_state, "flatpak-info")
        open(info, "w").close()
        ev = json.dumps({"session_id": "s", "hook_event_name": "UserPromptSubmit"}).encode()
        here = os.path.dirname(os.path.abspath(__file__))
        env = dict(os.environ, XDG_RUNTIME_DIR=d_run, XDG_STATE_HOME=d_state, KOVE_FLATPAK_INFO=info)
        return subprocess.run([sys.executable, "-S", os.path.join(here, "kove_hook.py")], input=ev, env=env, capture_output=True, timeout=10)

    def test_sandbox_never_spawns_and_hints_once(self):
        import time
        st, run = tempfile.mkdtemp(), tempfile.mkdtemp()
        for _ in range(2):
            r = self.sandboxed(st, run)
            self.assertEqual((r.returncode, r.stdout, r.stderr), (0, b"", b""))
        time.sleep(1)
        self.assertFalse(os.path.exists(os.path.join(run, "kove")))  # a spawned aggregator would have made its socket dir
        with open(os.path.join(st, "kove", "claude-code.log")) as f:
            self.assertEqual(f.read().count("sandboxed"), 1)

    def run_hook(self, event, env_extra=None):
        d = tempfile.mkdtemp()
        env = dict(os.environ, XDG_RUNTIME_DIR=d, XDG_STATE_HOME=d, **(env_extra or {}))
        here = os.path.dirname(os.path.abspath(__file__))
        r = subprocess.run([sys.executable, "-S", os.path.join(here, "kove_hook.py")], input=json.dumps(event).encode(),
                           env=env, capture_output=True, timeout=10)
        return r, d

    def test_silent_exit_zero_without_aggregator_for_other_events(self):
        r, d = self.run_hook({"session_id": "s", "hook_event_name": "PreToolUse", "tool_name": "Bash",
                              "tool_input": {"command": "SECRET"}})
        self.assertEqual((r.returncode, r.stdout, r.stderr), (0, b"", b""))
        self.assertFalse(os.path.exists(os.path.join(d, "kove")))

    def test_no_runtime_dir_sends_nothing_spawns_nothing_and_hints_once(self):
        import time
        d = tempfile.mkdtemp()
        env = {k: v for k, v in os.environ.items() if k != "XDG_RUNTIME_DIR"}
        env["XDG_STATE_HOME"] = d
        here = os.path.dirname(os.path.abspath(__file__))
        ev = json.dumps({"session_id": "s", "hook_event_name": "UserPromptSubmit"}).encode()  # a spawning event
        for _ in range(2):
            r = subprocess.run([sys.executable, "-S", os.path.join(here, "kove_hook.py")], input=ev, env=env,
                               capture_output=True, timeout=10)
            self.assertEqual((r.returncode, r.stdout, r.stderr), (0, b"", b""))
        time.sleep(0.5)
        with open(os.path.join(d, "kove", "claude-code.log")) as f:
            log = f.read()
        self.assertEqual(log.count("XDG_RUNTIME_DIR is unset"), 1)
        self.assertNotIn("daemon", log)  # a spawned aggregator would have logged its own refusal

    def test_garbage_input_logs_type_only(self):
        d = tempfile.mkdtemp()
        here = os.path.dirname(os.path.abspath(__file__))
        r = subprocess.run([sys.executable, "-S", os.path.join(here, "kove_hook.py")], input=b"SECRET{",
                           env=dict(os.environ, XDG_RUNTIME_DIR=d, XDG_STATE_HOME=d), capture_output=True)
        self.assertEqual((r.returncode, r.stdout, r.stderr), (0, b"", b""))
        with open(os.path.join(d, "kove", "claude-code.log")) as f:
            self.assertNotIn("SECRET", f.read())


def _bus_has_aggregator():
    try:
        if subprocess.run(["busctl", "--user", "list"], capture_output=True, timeout=5).returncode != 0:
            return None  # no session bus (CI container)
        r = subprocess.run(["busctl", "--user", "status", "io.github.asutosh2203.Kove.Agents"], capture_output=True, timeout=5)
        return r.returncode == 0
    except (OSError, subprocess.TimeoutExpired):
        return None  # no busctl or session bus: skip


@unittest.skipUnless(_bus_has_aggregator() is False, "needs a session bus with no Kove aggregator running")
class AggregatorTest(unittest.TestCase):
    def test_hook_spawns_serves_snapshot_and_exits_idle(self):
        import time
        d = tempfile.mkdtemp()
        env = dict(os.environ, XDG_RUNTIME_DIR=d, XDG_STATE_HOME=d, KOVE_CLAUDE_IDLE_EXIT_SECONDS="3")
        here = os.path.dirname(os.path.abspath(__file__))
        ev = {"session_id": "t1", "cwd": "/p/groove", "hook_event_name": "UserPromptSubmit"}
        subprocess.run([sys.executable, "-S", os.path.join(here, "kove_hook.py")], input=json.dumps(ev).encode(), env=env, timeout=10)
        out = ""
        for _ in range(30):
            time.sleep(0.2)
            r = subprocess.run(["busctl", "--user", "call", "io.github.asutosh2203.Kove.Agents", "/io/github/asutosh2203/Kove/Agents",
                                "io.github.asutosh2203.Kove.Agents1", "List"], capture_output=True, text=True)
            if r.returncode == 0:
                out = r.stdout
                break
        self.assertIn("groove", out)
        end = dict(ev, hook_event_name="SessionEnd")
        subprocess.run([sys.executable, "-S", os.path.join(here, "kove_hook.py")], input=json.dumps(end).encode(), env=env, timeout=10)
        for _ in range(60):
            time.sleep(0.2)
            if _bus_has_aggregator() is False:
                return
        self.fail("aggregator did not exit")

    def test_notification_click_emits_raise_requested(self):
        import time
        d = tempfile.mkdtemp()
        env = dict(os.environ, XDG_RUNTIME_DIR=d, XDG_STATE_HOME=d, KOVE_CLAUDE_IDLE_EXIT_SECONDS="3", KOVE_TEST_NO_NOTIFY="1")
        here = os.path.dirname(os.path.abspath(__file__))
        hook = lambda ev: subprocess.run([sys.executable, "-S", os.path.join(here, "kove_hook.py")],
                                         input=json.dumps(ev).encode(), env=env, timeout=10)
        mon = subprocess.Popen(["busctl", "--user", "monitor", "--json=short", "-N", "1",
                                "--match", "type='signal',interface='io.github.asutosh2203.Kove.Agents1',member='RaiseRequested'"],
                               stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True)
        hook({"session_id": "t2", "cwd": "/p/x", "hook_event_name": "UserPromptSubmit"})  # only prompts spawn it
        for _ in range(30):
            time.sleep(0.2)
            if _bus_has_aggregator():
                break
        hook({"session_id": "t2", "cwd": "/p/x", "hook_event_name": "PermissionRequest", "tool_name": "Bash", "tool_input": {}})
        time.sleep(0.5)
        emit = ["busctl", "--user", "emit", "/org/freedesktop/Notifications", "org.freedesktop.Notifications", "ActionInvoked", "us"]
        subprocess.run(emit + ["999", "default"], timeout=5)  # unknown id: nothing
        subprocess.run(emit + ["1000", "default"], timeout=5)
        out, _ = mon.communicate(timeout=10)
        self.assertIn("t2", out)
        hook({"session_id": "t2", "cwd": "/p/x", "hook_event_name": "SessionEnd"})
        for _ in range(60):
            time.sleep(0.2)
            if _bus_has_aggregator() is False:
                return
        self.fail("aggregator did not exit")


if __name__ == "__main__":
    unittest.main()
