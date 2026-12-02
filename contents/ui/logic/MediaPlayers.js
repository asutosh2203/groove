.pragma library
.import "Utils.js" as Utils

// Which MPRIS player the island shows (D-39), and how its times read. A "player-like" is anything with the fields below:
// playbackStatus, track, artist, album, artUrl, url, length, identity, desktopEntry, canControl, canPlay, canPause, and the
// times startedAt / stoppedAt that the service records. `status` is { playing, paused, stopped }: the
// numeric values of Mpris.PlaybackStatus, handed in so this file needs no Plasma import.

function text(value) {
    return String(value || "").replace(/\s+/g, " ").trim();
}

function hasMetadata(player) {
    if (!player)
        return false;

    return text(player.track).length > 0 || text(player.artist).length > 0 || text(player.album).length > 0 || text(player.artUrl).length > 0 || Utils.finiteNumber(player.length, 0) > 0;
}

function isBrowserish(player) {
    if (!player)
        return false;

    const name = (text(player.identity) + " " + text(player.desktopEntry)).toLowerCase();
    // D-78: short names ("edge", "opera", "zen") only count as whole words, so "Knowledge" or "operator" are not browsers.
    return name.indexOf("vivaldi") !== -1 || name.indexOf("chromium") !== -1 || name.indexOf("chrome") !== -1 || name.indexOf("firefox") !== -1 || name.indexOf("browser") !== -1 || /(^|[^a-z])(edge|opera|zen|brave)([^a-z]|$)/.test(name);
}

const urlRecheckMs = 1500;

// YouTube plays a muted preview when the pointer rests on a thumbnail, and the browser publishes it like real media. Its
// page URL is the browsing page, never a player page. Only youtube.com: music.youtube.com plays from its home page.
function isPreviewUrl(url) {
    const m = /^https?:\/\/([^/?#]+)(\/[^?#]*)?/i.exec(text(url));
    if (!m || !/^(www\.|m\.)?youtube\.com$/i.test(m[1]))
        return false;
    return !/^\/(watch$|shorts\/|live\/|embed\/)/.test(m[2] || "/");
}

function isPreview(player) {
    return isBrowserish(player) && isPreviewUrl(player.url);
}

// A browser's URL is read asynchronously (undefined until answered); showing it before then would flash a preview.
function isUrlPending(player) {
    return isBrowserish(player) && player.url === undefined;
}

// Whether a player may be shown at all. Stopped players never are, a hover preview never is, and a player that is not
// playing needs some metadata to be worth showing (an idle player with nothing to say is not).
function eligible(player, status) {
    if (!player || isPreview(player) || isUrlPending(player))
        return false;
    if (player.playbackStatus === status.stopped)
        return false;
    return player.playbackStatus === status.playing || hasMetadata(player);
}

// A browser with no metadata: usually an idle tab or a ghost (D-39 ranks it last).
function isDemoted(player) {
    return isBrowserish(player) && !hasMetadata(player);
}

// Whether the player really counts as playing, which is what the 30 s idle rule (D-35) asks: it is Playing, and it is not
// a demoted browser tab. A ghost tab that claims to be playing therefore never keeps the media pill up.
function countsAsPlaying(player, status) {
    return !!player && player.playbackStatus === status.playing && !isDemoted(player);
}

// How much the player has to show: a number used only as the last tie-break between otherwise equal players.
function richness(player) {
    let points = 0;
    if (text(player.track).length > 0)
        points += 80;
    if (text(player.artist).length > 0)
        points += 45;
    if (text(player.album).length > 0)
        points += 20;
    if (text(player.artUrl).length > 0)
        points += 20;
    if (Utils.finiteNumber(player.length, 0) > 0)
        points += 25;
    if (player.canControl)
        points += 10;
    if (player.canPlay || player.canPause)
        points += 10;
    return points;
}

// The player's recency: when it last started playing while it plays, when it last stopped once it does not
// (`startedAt` / `stoppedAt`, ms, 0 when never seen playing).
function activeAt(player, status) {
    const t = player.playbackStatus === status.playing ? player.startedAt : player.stoppedAt;
    return Utils.finiteNumber(t, 0);
}

// Orders two eligible players, negative when `a` comes first (D-39). The keys, in order:
//   1. a browser with no metadata comes last (usually an idle tab; the old -400 penalty);
//   2. a playing player before one that is not;
//   3. the most recently active first: the one that started playing last, or among players that are not playing the
//      one that stopped last, so a just-paused player stays up;
//   4. a native player before a browser;
//   5. the richer metadata first.
// Anything still equal keeps the model's order (the caller picks the first).
function compare(a, b, status) {
    const bareA = isDemoted(a);
    const bareB = isDemoted(b);
    if (bareA !== bareB)
        return bareA ? 1 : -1;
    const playingA = a.playbackStatus === status.playing;
    const playingB = b.playbackStatus === status.playing;
    if (playingA !== playingB)
        return playingA ? -1 : 1;
    const recentA = activeAt(a, status);
    const recentB = activeAt(b, status);
    if (recentA !== recentB)
        return recentB - recentA;
    const browserA = isBrowserish(a);
    const browserB = isBrowserish(b);
    if (browserA !== browserB)
        return browserA ? 1 : -1;
    return richness(b) - richness(a);
}

// The player to show among the candidates: the first of the best by `compare`, among the eligible ones. Returns
// { source: "candidate", index } or { source: "none" }.
function pick(candidates, status) {
    let best = -1;
    for (let i = 0; i < candidates.length; ++i) {
        if (!eligible(candidates[i], status))
            continue;
        if (best < 0 || compare(candidates[i], candidates[best], status) < 0)
            best = i;
    }
    return best < 0 ? { "source": "none" } : { "source": "candidate", "index": best };
}

// Does a change in a player's playback status deserve the island's attention? Something happening in the player does
// (play, pause, stop); a player that merely appeared and settled from Stopped into its restored Paused state does not.
function announcesStatus(prev, next, status) {
    return prev !== next && !(prev === status.stopped && next === status.paused);
}

// Did something happen in the shown player? `pending` holds the keys of the players that changed since the last check.
function announcesShown(pending, shownKey) {
    return !!pending && shownKey !== null && shownKey !== undefined && pending[shownKey] === true;
}

// A track change does; metadata arriving for a player that had no track yet (it just appeared) does not.
function announcesTrack(prev, next) {
    return String(prev || "").length > 0 && String(next || "").length > 0 && prev !== next;
}

// A player's activity record after its playback status was seen: { playing, startedAt, stoppedAt }. A player first
// seen already playing starts at the discovery time; one first seen not playing has never been seen playing (0). A change
// into Playing stamps startedAt, a change out of it stamps stoppedAt; seeing the same state again changes nothing.
function noteStatus(record, playing, nowMs) {
    if (!record)
        return { "playing": playing, "startedAt": playing ? nowMs : 0, "stoppedAt": 0 };
    if (playing && !record.playing)
        return { "playing": true, "startedAt": nowMs, "stoppedAt": record.stoppedAt };
    if (!playing && record.playing)
        return { "playing": false, "startedAt": record.startedAt, "stoppedAt": nowMs };
    return record;
}

// Identifies one track on one player, so a length held across metadata updates never leaks to another (MediaLength.js).
function lengthKey(player) {
    return player ? text(player.identity) + "|" + text(player.track) + "|" + text(player.artist) : "";
}

// MPRIS times are in microseconds.
function formatTime(value) {
    const seconds = Math.max(0, Math.floor(Utils.finiteNumber(value, 0) / 1000000));
    const minutes = Math.floor(seconds / 60);
    const remainder = seconds % 60;
    return minutes + ":" + (remainder < 10 ? "0" : "") + remainder;
}

function formatProgress(position, length) {
    return formatTime(position) + " / " + formatTime(length);
}

// What the media card says: the shown player's own track and artist, whichever activity owns the capsule (D-46).
function cardText(player) {
    if (!player)
        return { "title": "Media", "subtitle": "" };
    return {
        "title": player.track || player.identity || "Media",
        "subtitle": player.artist || player.album || player.identity || ""
    };
}

const videoPlayers = ["haruna", "vlc", "mpv", "celluloid", "totem", "smplayer", "mplayer", "dragon", "kaffeine", "parole"];

// "video" or "music": what is playing, which also decides the Pill disc (D-68). The model exposes no stream URL, so this goes
// by the player (a known video player), a video file name as the title, or a browser whose art is a YouTube thumbnail.
function mediaKind(player) {
    if (!player)
        return "music";
    const name = (text(player.identity) + " " + text(player.desktopEntry)).toLowerCase();
    if (videoPlayers.some(v => name.indexOf(v) !== -1))
        return "video";
    if (/\.(mkv|mp4|m4v|webm|avi|mov|wmv|flv|ts|mpg|mpeg)$/i.test(text(player.track)))
        return "video";
    if (isBrowserish(player) && /(^|[/.])(ytimg\.com|youtube\.com)\//i.test(text(player.artUrl)))
        return "video";
    return "music";
}

// The glyph shown when there is no artwork: a browser counts as video, since browsers mostly play video and browser music
// (Spotify's web player) brings its own art. Only the stand-in changes; `mediaKind` still decides the disc.
function placeholderKind(player) {
    return mediaKind(player) === "video" || isBrowserish(player) ? "video" : "music";
}
