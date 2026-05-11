import SwiftUI

struct DialTimerView: View {
    @ObservedObject var model: DialTimerModel
    @ObservedObject var preferences: TimerPreferences

    var body: some View {
        GeometryReader { proxy in
            let size = min(proxy.size.width, proxy.size.height)
            let center = CGPoint(x: proxy.size.width / 2, y: proxy.size.height / 2)
            let tickRadius = size * 0.36
            let faceRadius = size * 0.37
            let numberRadius = size * 0.43

            ZStack {
                RoundedRectangle(cornerRadius: 30, style: .continuous)
                    .fill(Color.timerCream)
                    .shadow(color: .black.opacity(0.10), radius: 10, x: 0, y: 4)

                Circle()
                    .fill(Color.timerFace)
                    .frame(width: faceRadius * 2, height: faceRadius * 2)
                    .shadow(color: .black.opacity(0.10), radius: 3, x: 0, y: 2)

                MinuteSector(minutes: model.dialMinutes)
                    .fill(preferences.accentColor.color)
                    .frame(width: faceRadius * 2, height: faceRadius * 2)
                    .clipShape(Circle())

                ForEach(0..<60, id: \.self) { minute in
                    tickMark(minute: minute, center: center, radius: tickRadius)
                }

                ForEach(Array(stride(from: 0, through: 55, by: 5)), id: \.self) { minute in
                    numberLabel(minute: minute, center: center, radius: numberRadius)
                }

                Circle()
                    .fill(Color.timerFace)
                    .frame(width: size * 0.21, height: size * 0.21)
                    .shadow(color: .black.opacity(0.18), radius: 4, x: 0, y: 2)
                    .overlay(
                        Circle()
                            .stroke(Color.white, lineWidth: 2)
                    )

            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        model.setMinutes(minutes(for: value.location, center: center))
                    }
            )
            .overlay(
                ScrollWheelTrackingView { delta in
                    model.adjustMinutes(by: delta)
                }
            )
        }
        .aspectRatio(1, contentMode: .fit)
    }

    private func tickMark(minute: Int, center: CGPoint, radius: CGFloat) -> some View {
        let major = minute % 5 == 0
        let angle = angleForMinute(minute)
        let dotRadius = major ? CGFloat(2.0) : CGFloat(1.35)
        let point = pointOnCircle(center: center, radius: radius, angle: angle)

        return Circle()
            .fill(Color.timerInk)
            .frame(width: dotRadius * 2, height: dotRadius * 2)
            .position(point)
    }

    private func numberLabel(minute: Int, center: CGPoint, radius: CGFloat) -> some View {
        let point = pointOnCircle(center: center, radius: radius, angle: angleForMinute(minute))

        return Text("\(minute)")
            .font(.system(size: 15, weight: .medium, design: .rounded))
            .monospacedDigit()
            .foregroundStyle(Color.timerInk)
            .frame(width: 30, height: 22)
            .position(point)
    }

    private func minutes(for location: CGPoint, center: CGPoint) -> Int {
        let dx = location.x - center.x
        let dy = location.y - center.y
        var degrees = atan2(dx, -dy) * 180 / .pi

        if degrees < 0 {
            degrees += 360
        }

        let rawMinutes = Int((degrees / 360 * 60).rounded())
        return min(max(rawMinutes, DialTimerModel.minimumMinutes), DialTimerModel.maximumMinutes)
    }

    private func angleForMinute(_ minute: Int) -> Angle {
        .degrees(-90 + Double(minute) / 60 * 360)
    }

    private func pointOnCircle(center: CGPoint, radius: CGFloat, angle: Angle) -> CGPoint {
        let radians = angle.radians
        return CGPoint(
            x: center.x + cos(radians) * radius,
            y: center.y + sin(radians) * radius
        )
    }
}

struct MinuteSector: Shape {
    let minutes: Double

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let clampedMinutes = min(max(minutes, 0), 60)

        guard clampedMinutes > 0 else {
            return path
        }

        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2
        let endAngle = Angle.degrees(-90 + clampedMinutes / 60 * 360)

        path.move(to: center)
        path.addArc(
            center: center,
            radius: radius,
            startAngle: .degrees(-90),
            endAngle: endAngle,
            clockwise: false
        )
        path.closeSubpath()

        return path
    }
}
