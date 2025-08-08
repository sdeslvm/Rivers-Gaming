import Foundation
import SwiftUI

struct RiversEntryScreen: View {
    @StateObject private var loader: RiversWebLoader

    init(loader: RiversWebLoader) {
        _loader = StateObject(wrappedValue: loader)
    }

    var body: some View {
        ZStack {
            RiversWebViewBox(loader: loader)
                .opacity(loader.state == .finished ? 1 : 0.5)
            switch loader.state {
            case .progressing(let percent):
                RiversProgressIndicator(value: percent)
            case .failure(let err):
                RiversErrorIndicator(err: err)  // err теперь String
            case .noConnection:
                RiversOfflineIndicator()
            default:
                EmptyView()
            }
        }
    }
}

private struct RiversProgressIndicator: View {
    let value: Double
    var body: some View {
        GeometryReader { geo in
            RiversLoadingOverlay(progress: value)
                .frame(width: geo.size.width, height: geo.size.height)
                .background(Color.black)
        }
    }
}

private struct RiversErrorIndicator: View {
    let err: String  // было Error, стало String
    var body: some View {
        Text("Ошибка: \(err)").foregroundColor(.red)
    }
}

private struct RiversOfflineIndicator: View {
    var body: some View {
        Text("Нет соединения").foregroundColor(.gray)
    }
}
