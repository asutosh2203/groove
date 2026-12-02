import QtQuick
import QtTest
import "../contents/ui/shell/editor"

// A search that was replaced, edited away or cleared must not report anything later (D-78).
TestCase {
    id: tc

    name: "LocationSearch"
    when: windowShown

    property var requests: []

    // Like QML's own request: abort() also fires the handler, at DONE with status 0.
    function makeRequest() {
        const r = { "readyState": 1, "status": 0, "responseText": "", "aborted": false };
        r.open = () => {};
        r.send = () => {};
        r.abort = () => {
            r.aborted = true;
            r.readyState = XMLHttpRequest.DONE;
            r.onreadystatechange();
        };
        tc.requests.push(r);
        return r;
    }

    LocationSearch {
        id: search

        strings: ({ "editSearching": "", "editSearchShort": "", "editSearchFailed": "", "editSearchNone": "" })
        createRequest: () => tc.makeRequest()
    }

    function init() {
        search.clear();
        tc.requests = [];
    }

    function test_clearing_cancels_the_request() {
        search.submit("Berlin");
        search.clear();
        compare(tc.requests[0].aborted, true);
        compare(search.status, "");
    }

    function test_typing_cancels_the_request() {
        search.submit("Berlin");
        search.typed("Berli");
        compare(tc.requests[0].aborted, true);
        compare(search.status, "");
    }

    function test_too_short_query_cancels_the_request() {
        search.submit("Berlin");
        search.submit("B");
        compare(tc.requests[0].aborted, true);
        compare(search.status, "short");
    }

    function test_resubmitting_keeps_searching() {
        search.submit("Berlin");
        search.submit("Berlin");
        compare(tc.requests[0].aborted, true);
        compare(search.status, "searching");
    }

    function test_the_current_answer_is_reported() {
        search.submit("Berlin");
        const r = tc.requests[0];
        r.readyState = XMLHttpRequest.DONE;
        r.status = 500;
        r.onreadystatechange();
        compare(search.status, "failed");
    }
}
