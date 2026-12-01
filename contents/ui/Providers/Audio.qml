import QtQuick
import org.kde.plasma.private.volume

Item {
    readonly property var sink: PreferredDevice.sink
    readonly property bool available: Context.state === Context.State.Ready
        && sink !== null
        && sink.name !== "auto_null"
    readonly property real volume: sink !== null ? sink.volume / PulseAudio.NormalVolume : 0
    readonly property bool muted: sink !== null ? sink.muted : true

    function setVolume(value) {
        if (sink !== null)
            sink.volume = Math.round(Math.max(0, Math.min(1, value)) * PulseAudio.NormalVolume)
    }

    function toggleMute() {
        GlobalService.globalMuteSinks()
    }
}
