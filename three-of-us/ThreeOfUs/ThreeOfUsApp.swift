import SwiftUI
import UIKit

@main
struct ThreeOfUsApp: App {
    var body: some Scene {
        WindowGroup { HomeView().preferredColorScheme(.dark) }
    }
}

private enum Palette {
    static let bg = Color(red: 0.045, green: 0.052, blue: 0.105)
    static let panel = Color(red: 0.10, green: 0.12, blue: 0.20)
    static let gold = Color(red: 1.0, green: 0.80, blue: 0.47)
    static let lilac = Color(red: 0.78, green: 0.68, blue: 0.98)
}

private struct Friend: Identifiable {
    let id: Int
    let title: String
    let emoji: String
    let line: String
    let color: Color
    // Position relative to the image, based on the original 2048 × 1218 photograph.
    let point: CGPoint
}

private let friends: [Friend] = [
    Friend(id: 0, title: "左边的冒险家", emoji: "✦", line: "第一顶帽子，先替我们飞向未来。", color: Palette.gold, point: CGPoint(x: 0.36, y: 0.46)),
    Friend(id: 1, title: "中间的记录者", emoji: "✧", line: "镜头记下的，是我们一起起跳的瞬间。", color: Palette.lilac, point: CGPoint(x: 0.54, y: 0.45)),
    Friend(id: 2, title: "右边的梦想家", emoji: "★", line: "等下一次重逢，再拍一张更精彩的。", color: Color.cyan, point: CGPoint(x: 0.69, y: 0.43))
]

struct HomeView: View {
    @AppStorage("threeOfUsUnlocked") private var unlocked = 0
    @State private var selected = 1
    @State private var showMoment = false
    @State private var toss = false
    @State private var confetti = false
    @State private var showCollection = false
    @State private var message = "轻点照片里的一个人，听听他的心声"
    @State private var cycle = 0
    @State private var showShare = false
    private let prompts = ["出发吧，下一站是无限可能。", "再远的路，也有同行的人。", "毕业不是句号，是我们的新章节。", "愿我们都保持这天起跳的勇气。"]

    var body: some View {
        ZStack {
            Palette.bg.ignoresSafeArea()
            RadialGradient(colors: [Palette.lilac.opacity(0.18), .clear], center: .topLeading, startRadius: 40, endRadius: 480).ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {
                    header
                    photoCard
                    statusCard
                    actionRow
                    memoryCard
                    Text("用照片留住这一天 · 所有互动仅在本机运行")
                        .font(.caption2).foregroundStyle(.white.opacity(0.42))
                        .frame(maxWidth: .infinity).padding(.bottom, 20)
                }.padding(.horizontal, 20).padding(.top, 18)
            }
        }
        .sheet(isPresented: $showCollection) { collectionSheet }
        .sheet(isPresented: $showShare) { ShareSheet(items: [UIImage(named: "Graduation")!]) }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("OUR LITTLE UNIVERSE  /  2026").font(.caption2.weight(.bold)).tracking(3).foregroundStyle(Palette.gold)
            Text("三人同行").font(.system(size: 42, weight: .black, design: .rounded))
            Text("那天我们把帽子抛向天空，也把故事交给了未来。")
                .font(.subheadline).foregroundStyle(.white.opacity(0.67))
        }.frame(maxWidth: .infinity, alignment: .leading)
    }

    private var photoCard: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let height = geometry.size.height
            ZStack {
                Image("Graduation").resizable().scaledToFill().frame(width: width, height: height).clipped()
                LinearGradient(colors: [.clear, .black.opacity(0.05), .black.opacity(0.64)], startPoint: .top, endPoint: .bottom)
                ForEach(friends) { friend in
                    Button {
                        selected = friend.id
                        message = friend.line
                        showMoment = true
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    } label: {
                        ZStack {
                            Circle().fill(friend.color.opacity(selected == friend.id ? 0.45 : 0.20))
                                .frame(width: 62, height: 62).blur(radius: 12)
                            Circle().stroke(.white.opacity(0.86), lineWidth: 1.4).frame(width: 43, height: 43)
                            Text(friend.emoji).font(.title2.bold()).foregroundStyle(.white)
                        }.frame(width: 72, height: 72)
                    }.buttonStyle(.plain)
                        .position(x: friend.point.x * width, y: friend.point.y * height)
                        .accessibilityLabel("点按\(friend.title)")
                }
                if toss {
                    Text("🎓").font(.system(size: 43))
                        .position(x: width * 0.5, y: confetti ? -30 : height * 0.67)
                        .rotationEffect(.degrees(confetti ? 600 : 0))
                        .opacity(confetti ? 0 : 1)
                    ForEach(0..<16, id: \.self) { index in
                        Circle().fill([Palette.gold, Palette.lilac, .cyan, .white][index % 4])
                            .frame(width: 5 + CGFloat(index % 3) * 3)
                            .position(x: confetti ? width * (0.05 + CGFloat((index * 37) % 90) / 100) : width / 2,
                                      y: confetti ? height * (0.12 + CGFloat((index * 29) % 70) / 100) : height / 2)
                            .opacity(confetti ? 0 : 1)
                    }
                }
                VStack {
                    Spacer()
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(showMoment ? friends[selected].title : "轻触三位主角")
                                .font(.headline).foregroundStyle(.white)
                            Text("每个人都有一句留给今天的话")
                                .font(.caption).foregroundStyle(.white.opacity(0.78))
                        }
                        Spacer()
                        Image(systemName: "hand.tap.fill").foregroundStyle(Palette.gold)
                    }.padding(17)
                }
            }
            .frame(width: width, height: height).clipShape(RoundedRectangle(cornerRadius: 26))
            .overlay(RoundedRectangle(cornerRadius: 26).stroke(.white.opacity(0.18)))
        }.frame(height: 310)
    }

    private var statusCard: some View {
        HStack(alignment: .top, spacing: 14) {
            Text("\" ").font(.system(size: 32, weight: .black)).foregroundStyle(Palette.gold)
            VStack(alignment: .leading, spacing: 8) {
                Text(message).font(.system(size: 17, weight: .semibold, design: .rounded)).fixedSize(horizontal: false, vertical: true)
                Text(showMoment ? "已点亮 · \(friends[selected].title)" : "等待你来开启故事")
                    .font(.caption).foregroundStyle(Palette.lilac)
            }
            Spacer(minLength: 0)
        }.padding(18).frame(maxWidth: .infinity, alignment: .leading)
            .background(Palette.panel, in: RoundedRectangle(cornerRadius: 22))
    }

    private var actionRow: some View {
        HStack(spacing: 12) {
            actionButton(icon: "graduationcap.fill", title: "一起抛帽", color: Palette.gold) { throwHats() }
            actionButton(icon: "sparkles", title: "未来寄语", color: Palette.lilac) {
                cycle += 1; message = prompts[(cycle - 1) % prompts.count]; showMoment = true
                UIImpactFeedbackGenerator(style: .soft).impactOccurred()
            }
        }
    }

    private func actionButton(icon: String, title: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 9) { Image(systemName: icon); Text(title) }
                .font(.subheadline.weight(.bold)).foregroundStyle(Palette.bg)
                .frame(maxWidth: .infinity).frame(height: 54)
                .background(color.gradient, in: RoundedRectangle(cornerRadius: 17))
        }.buttonStyle(.plain)
    }

    private var memoryCard: some View {
        Button { showCollection = true } label: {
            HStack(spacing: 14) {
                Image(systemName: "rectangle.stack.fill").font(.title2).foregroundStyle(Palette.gold)
                    .frame(width: 44, height: 44).background(Palette.gold.opacity(0.12), in: RoundedRectangle(cornerRadius: 13))
                VStack(alignment: .leading, spacing: 4) {
                    Text("回忆收藏册").font(.headline)
                    Text("已解锁 \(unlocked)/3 张纪念卡 · 抛帽即可收集")
                        .font(.caption).foregroundStyle(.white.opacity(0.58))
                }
                Spacer()
                Image(systemName: "chevron.right").font(.caption.bold()).foregroundStyle(.white.opacity(0.4))
            }.padding(17).background(Palette.panel, in: RoundedRectangle(cornerRadius: 22))
        }.buttonStyle(.plain)
    }

    private var collectionSheet: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    ForEach(friends) { friend in
                        HStack(spacing: 16) {
                            Text(unlocked > friend.id ? friend.emoji : "🔒")
                                .font(.largeTitle).frame(width: 56, height: 56)
                                .background(friend.color.opacity(0.12), in: RoundedRectangle(cornerRadius: 17))
                            VStack(alignment: .leading, spacing: 5) {
                                Text(unlocked > friend.id ? friend.title : "尚未解锁").font(.headline)
                                Text(unlocked > friend.id ? friend.line : "再抛一次帽子，揭晓这张卡片")
                                    .font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                        }.padding(16).background(Palette.panel, in: RoundedRectangle(cornerRadius: 20))
                    }
                    if unlocked == 3 {
                        Button { showShare = true } label: {
                            Label("分享我们的合照", systemImage: "square.and.arrow.up")
                                .frame(maxWidth: .infinity).padding(16)
                                .background(Palette.gold, in: RoundedRectangle(cornerRadius: 16))
                                .foregroundStyle(Palette.bg).fontWeight(.bold)
                        }.padding(.top, 8)
                    }
                }.padding(20)
            }
            .background(Palette.bg).navigationTitle("回忆收藏册")
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("完成") { showCollection = false } } }
            .preferredColorScheme(.dark)
        }
    }

    private func throwHats() {
        toss = true; confetti = false
        message = "三、二、一！愿我们顶峰相见。"
        showMoment = true
        if unlocked < 3 { unlocked += 1 }
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        withAnimation(.easeOut(duration: 1.6)) { confetti = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) { toss = false; confetti = false }
    }
}

private struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}
