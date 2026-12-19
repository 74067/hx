
import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {

    @StateObject private var manager = SettingsManager()
    @State private var showingImporter = false
    @State private var showingAlert = false
    @State private var alertMessage = ""

    private var exportJSON: String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]

        guard let data = try? encoder.encode(manager.settings),
              let json = String(data: data, encoding: .utf8) else {
            return "{}"
        }

        return json
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.04, green: 0.08, blue: 0.15)
                    .ignoresSafeArea()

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

                        feature(
                            "无限金币",
                            "本地配置开关",
                            "bitcoinsign.circle.fill",
                            \.unlimitedCoins
                        )

                        feature(
                            "无限道具",
                            "本地配置开关",
                            "gift.fill",
                            \.unlimitedItems
                        )

                        feature(
                            "人物无敌",
                            "本地配置开关",
                            "shield.fill",
                            \.invincible
                        )

                        feature(
                            "全部角色解锁",
                            "本地配置开关",
                            "person.3.fill",
                            \.unlockCharacters
                        )

                        Divider()
                            .background(Color.gray)

                        Text("配置管理")
                            .font(.headline)
                            .foregroundColor(.white)

                        ShareLink(
                            item: exportJSON,
                            preview: SharePreview("SnowModifier 配置")
                        ) {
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
                    .padding()
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .fileImporter(
                isPresented: $showingImporter,
                allowedContentTypes: [.json],
                allowsMultipleSelection: false
            ) { result in
                importConfiguration(result)
            }
            .alert("配置管理", isPresented: $showingAlert) {
                Button("确定", role: .cancel) { }
            } message: {
                Text(alertMessage)
            }
        }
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
                Text(name)
                    .bold()
                    .foregroundColor(.white)

                Text(detail)
                    .font(.caption)
                    .foregroundColor(.gray)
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

    private func importConfiguration(
        _ result: Result<[URL], Error>
    ) {
        do {
            let urls = try result.get()

            guard let url = urls.first else {
                return
            }

            let hasAccess = url.startAccessingSecurityScopedResource()
            defer {
                if hasAccess {
                    url.stopAccessingSecurityScopedResource()
                }
            }

            let data = try Data(contentsOf: url)
            let settings = try JSONDecoder().decode(
                GameSettings.self,
                from: data
            )

            manager.settings = settings
            alertMessage = "配置导入成功。"
        } catch {
            alertMessage = "导入失败：\(error.localizedDescription)"
        }

        showingAlert = true
    }
}
