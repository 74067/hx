import SwiftUI

struct ContentView: View {

    @StateObject private var manager = SettingsManager()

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

                        Text("滑雪大冒险辅助控制中心")
                            .foregroundColor(.gray)

                        feature(
                            "无限金币",
                            "金币配置开关",
                            "bitcoinsign.circle.fill",
                            \.unlimitedCoins
                        )

                        feature(
                            "无限道具",
                            "道具配置开关",
                            "gift.fill",
                            \.unlimitedItems
                        )

                        feature(
                            "人物无敌",
                            "无敌模式配置",
                            "shield.fill",
                            \.invincible
                        )

                        feature(
                            "全部角色解锁",
                            "角色配置开关",
                            "person.3.fill",
                            \.unlockCharacters
                        )

                        Text("VERSION 1.0.0")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    .padding()
                }
            }
            .toolbar(.hidden, for: .navigationBar)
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
                Text(name).bold()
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
}