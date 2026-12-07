import Foundation
import Photos
import SwiftUI

/// 相册数据层：负责权限、读取照片、收藏、删除，以及监听相册变化。
final class PhotoLibrary: ObservableObject {
    @Published private(set) var assets: [PHAsset] = []
    @Published private(set) var authorizationStatus: PHAuthorizationStatus = .notDetermined
    @Published var lastError: String?

    private var observer: LibraryChangeObserver?

    init() {
        let observer = LibraryChangeObserver { [weak self] in
            self?.reloadAssets()
        }
        self.observer = observer
        PHPhotoLibrary.shared().register(observer)
        requestAccess()
    }

    deinit {
        if let observer {
            PHPhotoLibrary.shared().unregisterChangeObserver(observer)
        }
    }

    // MARK: - 权限

    func requestAccess() {
        let status = PHPhotoLibrary.authorizationStatus(for: .readWrite)
        DispatchQueue.main.async { self.authorizationStatus = status }

        switch status {
        case .notDetermined:
            PHPhotoLibrary.requestAuthorization(for: .readWrite) { newStatus in
                DispatchQueue.main.async { self.authorizationStatus = newStatus }
                if Self.canAccess(newStatus) {
                    self.reloadAssets()
                }
            }
        case .authorized, .limited:
            reloadAssets()
        default:
            break
        }
    }

    private static func canAccess(_ status: PHAuthorizationStatus) -> Bool {
        status == .authorized || status == .limited
    }

    // MARK: - 读取

    func reloadAssets() {
        let options = PHFetchOptions()
        options.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
        let result = PHAsset.fetchAssets(with: .image, options: options)

        var list: [PHAsset] = []
        list.reserveCapacity(result.count)
        result.enumerateObjects { asset, _, _ in
            list.append(asset)
        }

        DispatchQueue.main.async {
            self.assets = list
        }
    }

    // MARK: - 收藏（切换系统「个人收藏」）

    func toggleFavorite(_ asset: PHAsset) {
        PHPhotoLibrary.shared().performChanges {
            let request = PHAssetChangeRequest(for: asset)
            request.isFavorite = !asset.isFavorite
        } completionHandler: { [weak self] success, error in
            DispatchQueue.main.async {
                if success {
                    self?.reloadAssets()
                } else {
                    self?.lastError = error?.localizedDescription ?? "收藏失败，请检查相册权限。"
                }
            }
        }
    }

    // MARK: - 删除（移到「最近删除」，可恢复）

    func delete(_ asset: PHAsset) {
        PHPhotoLibrary.shared().performChanges {
            PHAssetChangeRequest.deleteAssets([asset] as NSArray)
        } completionHandler: { [weak self] success, error in
            DispatchQueue.main.async {
                guard let self else { return }
                if success {
                    // 先乐观移除，避免等待系统回调时界面停在已删除的照片上
                    self.assets.removeAll { $0.localIdentifier == asset.localIdentifier }
                    self.reloadAssets()
                } else {
                    self.lastError = error?.localizedDescription ?? "删除失败，请确认已授予「所有照片」权限。"
                }
            }
        }
    }
}

/// 监听系统相册变化（其他 App 修改、iCloud 同步等）。
private final class LibraryChangeObserver: NSObject, PHPhotoLibraryChangeObserver {
    private let onChange: () -> Void

    init(onChange: @escaping () -> Void) {
        self.onChange = onChange
        super.init()
    }

    func photoLibraryDidChange(_ changeInstance: PHChange) {
        onChange()
    }
}
