import SwiftUI
import Photos

struct ContentView: View {
    @EnvironmentObject var library: PhotoLibrary

    var body: some View {
        Group {
            switch library.authorizationStatus {
            case .authorized, .limited:
                SwipeCleanView()
            case .notDetermined:
                VStack(spacing: 12) {
                    ProgressView()
                    Text("正在请求相册权限…")
                        .foregroundStyle(.gray)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.black)
            case .denied, .restricted:
                VStack(spacing: 16) {
                    Image(systemName: "photo.on.rectangle.angled")
                        .font(.system(size: 52))
                        .foregroundStyle(.blue)
                    Text("需要相册权限")
                        .font(.title2.weight(.bold))
                    Text("请到「设置 > 照片」中把权限改为「所有照片」，才能滑动删除和收藏。")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                    Button("打开系统设置") {
                        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
                        UIApplication.shared.open(url)
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding(32)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(.systemBackground))
                .foregroundStyle(.primary)
            @unknown default:
                EmptyView()
            }
        }
        .alert("操作失败", isPresented: Binding(
            get: { library.lastError != nil },
            set: { if !$0 { library.lastError = nil } }
        )) {
            Button("好", role: .cancel) {
                library.lastError = nil
            }
        } message: {
            Text(library.lastError ?? "")
        }
    }
}
