import QtQuick
import Quickshell
import Quickshell.Wayland
import "core"

// One wallpaper window per screen, below everything, cross-fading when the
// wallpaper changes. Without a wallpaper it paints a plain dark background.
Variants {
    model: Quickshell.screens

    PanelWindow {
        id: win
        required property var modelData
        screen: modelData

        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        color: Theme.bg
        WlrLayershell.layer: WlrLayer.Background
        WlrLayershell.namespace: "quietloop-wallpaper"

        readonly property string source: Store.wallpaper !== "" ? "file://" + Store.wallpaper : ""

        onSourceChanged: {
            if (source === "") {
                back.source = "";
                front.source = "";
                front.opacity = 0;
                return;
            }
            back.source = front.source;
            front.opacity = 0;
            front.source = source;
        }

        Image {
            id: back
            anchors.fill: parent
            fillMode: Image.PreserveAspectCrop
            sourceSize.width: win.modelData.width * 1.25
            asynchronous: true
            cache: false
        }

        Image {
            id: front
            anchors.fill: parent
            fillMode: Image.PreserveAspectCrop
            sourceSize.width: win.modelData.width * 1.25
            asynchronous: true
            cache: false
            source: win.source
            opacity: 0

            onStatusChanged: if (status === Image.Ready) fade.restart()

            NumberAnimation {
                id: fade
                target: front
                property: "opacity"
                from: 0
                to: 1
                duration: 600
                easing.type: Easing.InOutQuad
                onFinished: back.source = front.source
            }
        }
    }
}
