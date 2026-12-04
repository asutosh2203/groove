pragma ComponentBehavior: Bound

import QtQuick

// D-78: QML's XMLHttpRequest ignores `timeout`, so a request that is accepted and never answered would hang forever.
// Watch it, call release() when it answers; otherwise it is aborted and `timedOut` fires (one request at a time).
Timer {
    id: dog

    property var request: null
    property int timeoutMs: 15000

    signal timedOut

    function watch(req) {
        dog.release(true);
        dog.request = req;
        dog.restart();
    }

    function release(abort) {
        dog.stop();
        const req = dog.request;
        dog.request = null;
        if (abort && req)
            req.abort();
    }

    interval: dog.timeoutMs
    onTriggered: {
        dog.release(true);
        dog.timedOut();
    }
}
