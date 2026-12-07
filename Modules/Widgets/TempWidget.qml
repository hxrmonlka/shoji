import QtQuick
import QtQuick.Shapes
import qs.Commons

Item {
    id: root

    readonly property bool fahrenheit: Settings.get("widgetTempUnit") === "fahrenheit"
    readonly property var gauges: {
        const list = [];
        if (Thermal.hasCpu || !Thermal.ready)
            list.push({
                label: "CPU",
                value: Thermal.cpu
            });
        if (Thermal.hasGpu)
            list.push({
                label: "GPU",
                value: Thermal.gpu
            });
        return list;
    }

    implicitWidth: Math.max(1, gauges.length) * 108 + 24
    implicitHeight: 140

    Component.onCompleted: Thermal.acquire()
    Component.onDestruction: Thermal.release()

    WidgetCard {
        anchors.fill: parent
    }

    Row {
        anchors.centerIn: parent
        spacing: 0

        Repeater {
            model: root.gauges

            Item {
                id: gauge

                required property var modelData
                readonly property real celsius: isFinite(modelData.value) ? modelData.value : 0
                readonly property real level: Motion.clamp01((celsius - 20) / 80)
                readonly property color tone: celsius >= 85 ? "#ffb4ab" : celsius >= 70 ? Theme.m3Tertiary : Theme.m3Primary
                readonly property real shown: isFinite(modelData.value) ? Math.round(fahrenheit ? celsius * 9 / 5 + 32 : celsius) : NaN

                width: 108
                height: 108

                Spring {
                    id: arc

                    target: gauge.level
                    token: Motion.effectsSlow
                }

                ColorSpring {
                    id: toneFill

                    target: gauge.tone
                }

                Shape {
                    anchors.centerIn: parent
                    width: 88
                    height: 88
                    preferredRendererType: Shape.CurveRenderer

                    ShapePath {
                        strokeColor: Theme.m3SurfaceContainerHighest
                        strokeWidth: 10
                        fillColor: "transparent"
                        capStyle: ShapePath.RoundCap

                        PathAngleArc {
                            centerX: 44
                            centerY: 44
                            radiusX: 39
                            radiusY: 39
                            startAngle: 135
                            sweepAngle: 270
                        }
                    }

                    ShapePath {
                        strokeColor: toneFill.color
                        strokeWidth: 10
                        fillColor: "transparent"
                        capStyle: ShapePath.RoundCap

                        PathAngleArc {
                            centerX: 44
                            centerY: 44
                            radiusX: 39
                            radiusY: 39
                            startAngle: 135
                            sweepAngle: Math.max(0.1, arc.value * 270)
                        }
                    }
                }

                Column {
                    anchors.centerIn: parent
                    spacing: -2

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: isFinite(gauge.shown) ? gauge.shown + "\u00b0" : "--"
                        color: Theme.m3OnSurface
                        font.family: Theme.fontClock
                        font.pixelSize: 24
                        font.weight: Font.DemiBold
                    }

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: gauge.modelData.label
                        color: Theme.m3OnSurfaceVariant
                        font.family: Theme.fontUi
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                    }
                }
            }
        }
    }
}
