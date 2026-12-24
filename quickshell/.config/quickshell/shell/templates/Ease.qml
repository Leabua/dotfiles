import QtQuick
import qs.templates

// the one easing curve, as a drop-in animation for Behaviors
NumberAnimation {
    duration: Theme.normal
    easing.type: Easing.BezierSpline
    easing.bezierCurve: Theme.easeOut
}
