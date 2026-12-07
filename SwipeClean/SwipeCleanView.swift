import SwiftUI
import Photos

// MARK: - 单张照片加载

private struct PhotoImage: View {
    let asset: PHAsset
    let targetSize: CGSize

    @State private var image: UIImage?
    @State private var requestID: PHImageRequestID?

    var body: some View {
        ZStack {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
            } else {
                ProgressView()
                    .tint(.white)
            }
        }
        .onAppear(perform: load)
        .onDisappear {
            if let requestID {
                PHImageManager.default().cancelImageRequest(requestID)
            }
        }
        .onChange(of: asset.localIdentifier) { _ in
            load()
        }
    }

    private func load() {
        if let requestID {
            PHImageManager.default().cancelImageRequest(requestID)
        }
        image = nil

        let options = PHImageRequestOptions()
        options.isNetworkAccessAllowed = true
        options.deliveryMode = .highQualityFormat
        options.resizeMode = .fast

        requestID = PHImageManager.default().requestImage(
            for: asset,
            targetSize: targetSize,
            contentMode: .aspectFit,
            options: options
        ) { img, _ in
            DispatchQueue.main.async {
                self.image = img
            }
        }
    }
}

// MARK: - 滑动主界面

struct SwipeCleanView: View {
    @EnvironmentObject var library: PhotoLibrary

    @State private var index = 0
    @State private var drag = CGSize.zero
    @State private var showDeleteConfirm = false
    @State private var toast: String?

    /// 触发操作的最小滑动距离（点）
    private let threshold: CGFloat = 90

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.black.ignoresSafeArea()

                if library.assets.isEmpty {
                    emptyView
                } else if index < library.assets.count {
                    let asset = library.assets[index]

                    PhotoImage(
                        asset: asset,
                        targetSize: CGSize(
                            width: geo.size.width * UIScreen.main.scale,
                            height: geo.size.height * UIScreen.main.scale
                        )
                    )
                    .offset(drag)
                    .scaleEffect(scale)
                    .animation(.interactiveSpring(response: 0.25, dampingFraction: 0.85), value: drag)

                    directionHints

                    VStack {
                        header(asset: asset)
                        Spacer()
                        footer(asset: asset)
                    }
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 24)
                    .onChanged { value in
                        guard !library.assets.isEmpty else { return }
                        drag = value.translation
                    }
                    .onEnded { value in
                        handleSwipe(value.translation)
                    }
            )
        }
        .ignoresSafeArea()
        .alert("删除这张照片？", isPresented: $showDeleteConfirm) {
            Button("取消", role: .cancel) {}
            Button("删除", role: .destructive) {
                deleteCurrent()
            }
        } message: {
            Text("照片会移到「最近删除」，30 天内可以在相册中恢复。")
        }
        .overlay(alignment: .top) {
            toastView
        }
        .onChange(of: library.assets.count) { newCount in
            if newCount == 0 {
                index = 0
            } else {
                index = min(index, newCount - 1)
            }
        }
    }

    // MARK: 手势判定

    private func handleSwipe(_ translation: CGSize) {
        let absX = abs(translation.width)
        let absY = abs(translation.height)

        withAnimation {
            drag = .zero
        }

        guard max(absX, absY) >= threshold else { return }

        if absY > absX {
            // 纵向优先
            if translation.height < 0 {
                showDeleteConfirm = true          // 上滑：删除
            } else {
                favoriteCurrent()                  // 下滑：收藏
            }
        } else {
            // 横向优先
            if translation.width < 0 {
                move(1)                             // 左滑：下一张
            } else {
                move(-1)                            // 右滑：上一张
            }
        }
    }

    private var scale: CGFloat {
        1 - min(hypot(drag.width, drag.height) / 3000, 0.08)
    }

    // MARK: 操作

    private func move(_ delta: Int) {
        guard !library.assets.isEmpty else { return }
        let target = index + delta
        guard target >= 0, target < library.assets.count else {
            showToast(delta > 0 ? "已经是最后一张" : "已经是第一张")
            return
        }
        withAnimation(.easeOut(duration: 0.18)) {
            index = target
        }
    }

    private func favoriteCurrent() {
        guard index < library.assets.count else { return }
        let asset = library.assets[index]
        library.toggleFavorite(asset)
        showToast(asset.isFavorite ? "已取消收藏" : "已收藏")
    }

    private func deleteCurrent() {
        guard index < library.assets.count else { return }
        library.delete(library.assets[index])
        showToast("已移到最近删除")
    }

    private func showToast(_ text: String) {
        withAnimation {
            toast = text
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) {
            withAnimation {
                toast = nil
            }
        }
    }

    // MARK: 界面组件

    @ViewBuilder
    private var directionHints: some View {
        let up = max(0, -drag.height) / threshold
        let down = max(0, drag.height) / threshold
        let left = max(0, -drag.width) / threshold
        let right = max(0, drag.width) / threshold

        ZStack {
            if up > 0.15 {
                hint("上滑删除", color: .red, opacity: min(up, 1), alignment: .top)
            }
            if down > 0.15 {
                hint("下滑收藏", color: .yellow, opacity: min(down, 1), alignment: .bottom)
            }
            if left > 0.15 {
                hint("下一张 →", color: .blue, opacity: min(left, 1), alignment: .trailing)
            }
            if right > 0.15 {
                hint("← 上一张", color: .blue, opacity: min(right, 1), alignment: .leading)
            }
        }
        .allowsHitTesting(false)
    }

    @ViewBuilder
    private func hint(_ text: String, color: Color, opacity: CGFloat, alignment: Alignment) -> some View {
        Text(text)
            .font(.headline.weight(.bold))
            .foregroundStyle(.white)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(color.opacity(0.88), in: Capsule())
            .opacity(opacity)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: alignment)
            .padding(48)
    }

    private func header(asset: PHAsset) -> some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text("第 \(index + 1) / \(library.assets.count) 张")
                    .font(.subheadline.weight(.semibold))
                if asset.isFavorite {
                    Label("已收藏", systemImage: "heart.fill")
                        .font(.caption)
                        .foregroundStyle(.yellow)
                }
            }
            Spacer()
            Button {
                favoriteCurrent()
            } label: {
                Image(systemName: asset.isFavorite ? "heart.fill" : "heart")
                    .font(.title2)
                    .foregroundStyle(asset.isFavorite ? .yellow : .white)
                    .padding(10)
                    .background(.black.opacity(0.35), in: Circle())
            }
        }
        .padding()
        .foregroundStyle(.white)
    }

    private func footer(asset: PHAsset) -> some View {
        HStack(spacing: 28) {
            Button {
                move(-1)
            } label: {
                Image(systemName: "chevron.left")
                    .font(.title2)
            }
            Button {
                showDeleteConfirm = true
            } label: {
                Image(systemName: "trash")
                    .font(.title2)
                    .foregroundStyle(.red)
            }
            Button {
                favoriteCurrent()
            } label: {
                Image(systemName: asset.isFavorite ? "heart.fill" : "heart")
                    .font(.title2)
                    .foregroundStyle(asset.isFavorite ? .yellow : .white)
            }
            Button {
                move(1)
            } label: {
                Image(systemName: "chevron.right")
                    .font(.title2)
            }
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 30)
        .padding(.vertical, 14)
        .background(.black.opacity(0.45), in: Capsule())
        .padding(.bottom, 28)
    }

    private var toastView: some View {
        Group {
            if let toast {
                Text(toast)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 9)
                    .background(.black.opacity(0.72), in: Capsule())
                    .padding(.top, 56)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
    }

    private var emptyView: some View {
        VStack(spacing: 14) {
            Image(systemName: "photo.stack")
                .font(.system(size: 52))
                .foregroundStyle(.gray)
            Text("相册里还没有照片")
                .font(.title3.weight(.semibold))
            Text("导入一些照片后，就可以用滑动来整理相册了。")
                .font(.subheadline)
                .foregroundStyle(.gray)
                .multilineTextAlignment(.center)
        }
        .padding()
    }
}
