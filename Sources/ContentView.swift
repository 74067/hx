
import SwiftUI
import UniformTypeIdentifiers
import UIKit

struct ContentView: View {
    @StateObject private var manager = SettingsManager()
    @State private var showingImporter = false
    @State private var showingExporter = false
    @State private var showingAlert = false
    @State private var alertMessage = ""
    @State private var exportDocument = JSONFileDocument(data: Data("{}".utf8))

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color(red: 0.04, green: 0.08, blue: 0.15)
                    .ignoresSafeArea(.all)

                ScrollView {
                    VStack(spacing: 22) {
                        Image(systemName: "snowflake")
                            .font(.system(size: 55))
                            .foregroundColor(.cyan)

                        Text("SNOW MODIFIER")
                            .font(.largeTitle.bold())
                            .foregroundColor(.white)

                        Text("滑雪大冒险辅助控制中心")
                            .foregroundColor(.gray)

                        feature("无限金币", "本地配置开关", "bitcoinsign.circle.fill", \.unlimitedCoins)
                        feature("无限道具", "本地配置开关", "gift.fill", \.unlimitedItems)
                        feature("人物无敌", "本地配置开关", "shield.fill", \.invincible)
                        feature("全部角色解锁", "本地配置开关", "person.3.fill", \.unlockCharacters)

                        Divider().background(Color.gray)

                        Text("快捷设置")
                            .font(.headline)
                            .foregroundColor(.white)

                        Button {
                            updateAll(true)
                            alertMessage = "四个配置开关已全部开启！"
                            showingAlert = true
                        } label: {
                            Label("全部开启", systemImage: "checkmark.circle.fill")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.green.opacity(0.2))
                                .foregroundColor(.green)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }

                        Button {
                            updateAll(false)
                            alertMessage = "四个配置开关已全部关闭！"
                            showingAlert = true
                        } label: {
                            Label("全部关闭", systemImage: "xmark.circle.fill")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.orange.opacity(0.2))
                                .foregroundColor(.orange)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }

                        Button {
                            manager.settings = GameSettings()
                            alertMessage = "已恢复默认设置！"
                            showingAlert = true
                        } label: {
                            Label("恢复默认设置", systemImage: "arrow.counterclockwise")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.white.opacity(0.1))
                                .foregroundColor(.white)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }

                        Divider().background(Color.gray)

                        Text("配置管理")
                            .font(.headline)
                            .foregroundColor(.white)

                        Button {
                            do {
                                let encoder = JSONEncoder()
                                encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
                                let data = try encoder.encode(manager.settings)
                                exportDocument = JSONFileDocument(data: data)
                                showingExporter = true
                            } catch {
                                alertMessage = "导出失败：" + error.localizedDescription
                                showingAlert = true
                            }
                        } label: {
                            Label("导出配置文件", systemImage: "square.and.arrow.up")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.cyan.opacity(0.2))
                                .foregroundColor(.cyan)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }

                        Button {
                            showingImporter = true
                        } label: {
                            Label("导入配置文件", systemImage: "square.and.arrow.down")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.cyan.opacity(0.2))
                                .foregroundColor(.cyan)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }

                        VStack(spacing: 8) {
                            Text("目标游戏：滑雪大冒险")
                            Text("参考版本：2.4.1")
                            Text("游戏连接状态：尚未连接")
                            Text("当前版本：SnowModifier 1.1.0")
                        }
                        .font(.caption)
                        .foregroundColor(.gray)

                        Text("注意：当前开关仅保存本地配置，不会直接修改游戏数据。")
                            .font(.caption2)
                            .foregroundColor(.orange)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 30)
                    .frame(maxWidth: 600)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: geometry.size.height)
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .ignoresSafeArea()
        .sheet(isPresented: $showingImporter) {
            JSONDocumentPicker { result in
                showingImporter = false

                switch result {
                case .success(let url):
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                        importConfiguration(url)
                    }

                case .failure(let error):
                    if (error as NSError).code != NSUserCancelledError {
                        alertMessage = "文件选择失败：" + error.localizedDescription
                        showingAlert = true
                    }
                }
            }
        }
        .fileExporter(
            isPresented: $showingExporter,
            document: exportDocument,
            contentType: .json,
            defaultFilename: "SnowModifier"
        ) { result in
            switch result {
            case .success:
                alertMessage = "配置文件导出成功！"
            case .failure(let error):
                alertMessage = "导出失败：" + error.localizedDescription
            }
            showingAlert = true
        }
        .alert("配置管理", isPresented: $showingAlert) {
            Button("确定", role: .cancel) { }
        } message: {
            Text(alertMessage)
        }
    }

    private func updateAll(_ value: Bool) {
        manager.settings.unlimitedCoins = value
        manager.settings.unlimitedItems = value
        manager.settings.invincible = value
        manager.settings.unlockCharacters = value
    }

    private func feature(
        _ name: String,
        _ detail: String,
        _ icon: String,
        _ keyPath: WritableKeyPath<GameSettings, Bool>
    ) -> some View {
        HStack(spacing: 15) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.cyan)
                .frame(width: 35)

            VStack(alignment: .leading) {
                Text(name).bold().foregroundColor(.white)
                Text(detail).font(.caption).foregroundColor(.gray)
            }

            Spacer()

            Toggle("", isOn: Binding(
                get: { manager.settings[keyPath: keyPath] },
                set: { manager.settings[keyPath: keyPath] = $0 }
            ))
            .labelsHidden()
            .tint(.cyan)
        }
        .padding()
        .background(Color.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func importConfiguration(_ url: URL) {
        do {
            let data = try Data(contentsOf: url)
            let settings = try JSONDecoder().decode(GameSettings.self, from: data)
            manager.settings = settings
            alertMessage = "配置导入成功！"
        } catch {
            alertMessage = "导入失败：" + error.localizedDescription
        }

        showingAlert = true
    }
}

private struct JSONFileDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json] }

    var data: Data

    init(data: Data) {
        self.data = data
    }

    init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents else {
            throw CocoaError(.fileReadCorruptFile)
        }
        self.data = data
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}

private struct JSONDocumentPicker: UIViewControllerRepresentable {
    let completion: (Result<URL, Error>) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(completion: completion)
    }

    func makeUIViewController(context: Context) -> UIDocumentPickerViewController {
        let picker = UIDocumentPickerViewController(
            forOpeningContentTypes: [.json],
            asCopy: true
        )
        picker.delegate = context.coordinator
        picker.allowsMultipleSelection = false
        return picker
    }

    func updateUIViewController(
        _ controller: UIDocumentPickerViewController,
        context: Context
    ) {}

    final class Coordinator: NSObject, UIDocumentPickerDelegate {
        let completion: (Result<URL, Error>) -> Void

        init(completion: @escaping (Result<URL, Error>) -> Void) {
            self.completion = completion
        }

        func documentPicker(
            _ controller: UIDocumentPickerViewController,
            didPickDocumentsAt urls: [URL]
        ) {
            guard let url = urls.first else {
                completion(.failure(NSError(
                    domain: "SnowModifier",
                    code: 1,
                    userInfo: [NSLocalizedDescriptionKey: "没有选择文件"]
                )))
                return
            }

            completion(.success(url))
        }

        func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
            completion(.failure(NSError(
                domain: NSCocoaErrorDomain,
                code: NSUserCancelledError
            )))
        }
    }
}
