import QtQuick
import QtTest
import "../contents/ui/services"

// A request nobody answers is aborted after the interval and reported once (D-78).
TestCase {
    id: tc

    name: "RequestWatchdog"
    when: windowShown

    property int timeouts: 0

    function makeRequest() {
        return { "aborted": 0, "abort": function () { this.aborted++; } };
    }

    RequestWatchdog {
        id: dog

        timeoutMs: 20
        onTimedOut: tc.timeouts++
    }

    function init() {
        dog.release(false);
        tc.timeouts = 0;
    }

    function test_unanswered_request_is_aborted_and_reported() {
        const req = makeRequest();
        dog.watch(req);
        tryCompare(tc, "timeouts", 1);
        compare(req.aborted, 1);
        compare(dog.request, null);
    }

    function test_answered_request_is_left_alone() {
        const req = makeRequest();
        dog.watch(req);
        dog.release(false);
        wait(60);
        compare(tc.timeouts, 0);
        compare(req.aborted, 0);
    }

    function test_new_request_replaces_the_old_one() {
        const a = makeRequest();
        const b = makeRequest();
        dog.watch(a);
        dog.watch(b);
        compare(a.aborted, 1);
        tryCompare(tc, "timeouts", 1);
        compare(b.aborted, 1);
    }
}
