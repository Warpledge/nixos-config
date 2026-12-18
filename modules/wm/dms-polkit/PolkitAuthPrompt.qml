import QtQuick
import qs.Modals

// Main polkit prompt for dms.service, loaded by modules/wm/dms-polkit in place
// of upstream's floating PolkitAuthModal. As a DModal it holds the keyboard
// until it closes, sits on the overlay layer, and dims the other monitors.
PolkitAuthSurfaceModal {
    id: root

    useOverlayLayer: true

    PolkitScreenBlockers {
        prompt: root
    }
}
