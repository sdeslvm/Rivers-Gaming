import SwiftUI

// MARK: - Протоколы для улучшения расширяемости

protocol ProgressDisplayable {
    var progressPercentage: Int { get }
}

protocol BackgroundProviding {
    associatedtype BackgroundContent: View
    func makeBackground() -> BackgroundContent
}

// MARK: - Расширенная структура загрузки

struct RiversLoadingOverlay: View, ProgressDisplayable {
    let progress: Double
    @State private var pulse = false
    var progressPercentage: Int { Int(progress * 100) }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Фон: logo + затемнение
                Image("logo")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()
                    .ignoresSafeArea()
                    .overlay(Color.black.opacity(0.45))

                VStack {
                    Spacer()
                    // Пульсирующий логотип
                    Image("logo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: geo.size.width * 0.38)
                        .scaleEffect(pulse ? 1.02 : 0.82)
                        .shadow(color: .black.opacity(0.25), radius: 16, y: 8)
                        .animation(
                            Animation.easeInOut(duration: 1.1).repeatForever(autoreverses: true),
                            value: pulse
                        )
                        .onAppear { pulse = true }
                        .padding(.bottom, 36)
                    // Прогрессбар и проценты
                    VStack(spacing: 14) {
                        Text("Loading \(progressPercentage)%")
                            .font(.system(size: 24, weight: .medium))
                            .foregroundColor(.white)
                            .shadow(radius: 1)
                        RiversProgressBar(value: progress)
                            .frame(width: geo.size.width * 0.52, height: 10)
                    }
                    .padding(14)
                    .background(Color.black.opacity(0.22))
                    .cornerRadius(14)
                    .padding(.bottom, geo.size.height * 0.18)
                    Spacer()
                }
                .frame(width: geo.size.width, height: geo.size.height)
            }
        }
    }
}

// MARK: - Фоновые представления

struct RiversBackground: View, BackgroundProviding {
    func makeBackground() -> some View {
        Image("background")
            .resizable()
            .scaledToFill()
            .ignoresSafeArea()
    }

    var body: some View {
        makeBackground()
    }
}

// MARK: - Индикатор прогресса с анимацией

struct RiversProgressBar: View {
    let value: Double
    @State private var waveOffset: CGFloat = 0
    @State private var flowOffset: CGFloat = 0

    var body: some View {
        GeometryReader { geometry in
            progressContainer(in: geometry)
                .onAppear {
                    startAnimations()
                }
        }
    }

    private func progressContainer(in geometry: GeometryProxy) -> some View {
        ZStack(alignment: .leading) {
            backgroundTrack(height: geometry.size.height)
            progressTrack(in: geometry)
        }
    }

    private func backgroundTrack(height: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: height / 2)
            .fill(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(hex: "#1a1d29").opacity(0.8),
                        Color(hex: "#2d3142").opacity(0.8),
                        Color(hex: "#1a1d29").opacity(0.8),
                    ]),
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(height: height)
            .overlay(
                RoundedRectangle(cornerRadius: height / 2)
                    .stroke(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color(hex: "#4fd3ff").opacity(0.3),
                                Color(hex: "#2196f3").opacity(0.5),
                                Color(hex: "#4fd3ff").opacity(0.3),
                            ]),
                            startPoint: .leading,
                            endPoint: .trailing
                        ),
                        lineWidth: 1.5
                    )
            )
            .shadow(color: Color.black.opacity(0.3), radius: 4, y: 3)
    }

    private func progressTrack(in geometry: GeometryProxy) -> some View {
        let width = CGFloat(value) * geometry.size.width
        let height = geometry.size.height

        return ZStack {
            // Основной поток воды
            RoundedRectangle(cornerRadius: height / 2)
                .fill(
                    LinearGradient(
                        gradient: Gradient(stops: [
                            .init(color: Color(hex: "#00d4ff"), location: 0.0),
                            .init(color: Color(hex: "#0099cc"), location: 0.3),
                            .init(color: Color(hex: "#0066ff"), location: 0.6),
                            .init(color: Color(hex: "#004499"), location: 1.0),
                        ]),
                        startPoint: UnitPoint(x: flowOffset, y: 0),
                        endPoint: UnitPoint(x: flowOffset + 1, y: 0)
                    )
                )
                .frame(width: width, height: height)
                .clipShape(RoundedRectangle(cornerRadius: height / 2))

            // Волновой эффект сверху
            WaveShape(offset: waveOffset, amplitude: height * 0.15)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(hex: "#66e5ff").opacity(0.7),
                            Color(hex: "#33ccff").opacity(0.5),
                        ]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: width, height: height)
                .clipShape(RoundedRectangle(cornerRadius: height / 2))

            // Световые блики
            RoundedRectangle(cornerRadius: height / 2)
                .fill(
                    LinearGradient(
                        gradient: Gradient(stops: [
                            .init(color: Color.white.opacity(0.6), location: 0.0),
                            .init(color: Color.white.opacity(0.2), location: 0.3),
                            .init(color: Color.clear, location: 0.7),
                        ]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: width, height: height * 0.4)
                .offset(y: -height * 0.2)
        }
        .shadow(color: Color(hex: "#0099ff").opacity(0.4), radius: 8, y: 0)
        .animation(.easeOut(duration: 0.3), value: value)
    }

    private func startAnimations() {
        // Анимация волн
        withAnimation(Animation.linear(duration: 2.0).repeatForever(autoreverses: false)) {
            waveOffset = 360
        }

        // Анимация течения
        withAnimation(Animation.linear(duration: 3.0).repeatForever(autoreverses: false)) {
            flowOffset = 1.0
        }
    }
}

// Кастомная форма волны
struct WaveShape: Shape {
    var offset: CGFloat
    var amplitude: CGFloat

    var animatableData: CGFloat {
        get { offset }
        set { offset = newValue }
    }

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let width = rect.width
        let height = rect.height
        let midHeight = height / 2

        path.move(to: CGPoint(x: 0, y: midHeight))

        for x in stride(from: 0, through: width, by: 1) {
            let relativeX = x / width
            let sine = sin((relativeX + offset / 180 * .pi) * 4 * .pi)
            let y = midHeight + sine * amplitude
            path.addLine(to: CGPoint(x: x, y: y))
        }

        path.addLine(to: CGPoint(x: width, y: height))
        path.addLine(to: CGPoint(x: 0, y: height))
        path.closeSubpath()

        return path
    }
}

// MARK: - Превью

#Preview("Vertical") {
    RiversLoadingOverlay(progress: 0.2)
}

#Preview("Horizontal") {
    RiversLoadingOverlay(progress: 0.2)
        .previewInterfaceOrientation(.landscapeRight)
}
