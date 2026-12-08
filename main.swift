import SwiftUI
import AppKit

struct Todo: Identifiable, Codable {
    var id = UUID()
    var title: String
    var done = false
}

@MainActor
final class TodoStore: ObservableObject {
    @Published private(set) var items: [Todo] = []
    @Published var error: String?
    private let file: URL

    init(file: URL? = nil) {
        self.file = file ?? FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("SwiftTodo/tasks.json")
        do {
            if FileManager.default.fileExists(atPath: self.file.path) {
                items = try JSONDecoder().decode([Todo].self, from: Data(contentsOf: self.file))
            }
        } catch { self.error = "读取任务失败：\(error.localizedDescription)" }
    }

    func add(_ title: String) {
        let clean = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { return }
        commit(items + [Todo(title: clean)])
    }

    func toggle(_ id: UUID) {
        var next = items
        guard let index = next.firstIndex(where: { $0.id == id }) else { return }
        next[index].done.toggle()
        commit(next)
    }

    func remove(_ id: UUID) { commit(items.filter { $0.id != id }) }

    private func commit(_ next: [Todo]) {
        do {
            try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
            try JSONEncoder().encode(next).write(to: file, options: .atomic)
            items = next
        } catch { self.error = "保存失败：\(error.localizedDescription)" }
    }
}

struct ContentView: View {
    @StateObject private var store = TodoStore()
    @State private var draft = ""
    @State private var onlyPending = false
    @FocusState private var inputFocused: Bool

    private var visible: [Todo] { store.items.filter { !onlyPending || !$0.done } }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 5) {
                    Text("小小待办").font(.largeTitle.bold())
                    Text("把今天的小事，一件件做好。")
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 38)).foregroundStyle(.teal)
                    .accessibilityHidden(true)
            }

            HStack {
                TextField("接下来想做什么？", text: $draft)
                    .textFieldStyle(.roundedBorder)
                    .focused($inputFocused)
                    .onSubmit(add)
                    .accessibilityLabel("新任务")
                Button("添加", action: add)
                    .buttonStyle(.borderedProminent)
                    .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }

            HStack {
                Text("\(store.items.filter { !$0.done }.count) 项待完成")
                    .font(.subheadline).foregroundStyle(.secondary)
                Spacer()
                Toggle("只看未完成", isOn: $onlyPending).toggleStyle(.switch)
            }

            if visible.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "tray").font(.system(size: 36)).foregroundStyle(.teal)
                    Text(store.items.isEmpty ? "从一件小事开始" : "目前没有待完成的任务")
                        .font(.headline)
                    Text(store.items.isEmpty ? "输入任务后按回车，即可添加。" : "关闭筛选可以查看已完成的任务。")
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(spacing: 10) {
                        ForEach(visible) { item in
                            HStack(spacing: 12) {
                                Button { store.toggle(item.id) } label: {
                                    Image(systemName: item.done ? "checkmark.circle.fill" : "circle")
                                        .font(.title2).foregroundStyle(item.done ? .teal : .secondary)
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel(item.done ? "标为未完成：\(item.title)" : "完成：\(item.title)")
                                Text(item.title)
                                    .strikethrough(item.done)
                                    .foregroundStyle(item.done ? .secondary : .primary)
                                    .textSelection(.enabled)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                Button { store.remove(item.id) } label: {
                                    Image(systemName: "trash").foregroundStyle(.secondary)
                                }
                                .buttonStyle(.borderless)
                                .help("删除任务")
                                .accessibilityLabel("删除：\(item.title)")
                            }
                            .padding(14)
                            .background(.background, in: RoundedRectangle(cornerRadius: 12))
                        }
                    }
                }
            }
            Text("自动保存在本机 · 回车添加 · 点击圆圈完成")
                .font(.caption).foregroundStyle(.secondary)
        }
        .padding(28)
        .frame(minWidth: 480, idealWidth: 560, minHeight: 420, idealHeight: 580)
        .background(Color(nsColor: .windowBackgroundColor))
        .tint(.teal)
        .onAppear { inputFocused = true }
        .alert("操作未完成", isPresented: Binding(get: { store.error != nil }, set: { if !$0 { store.error = nil } })) {
            Button("知道了") { store.error = nil }
        } message: { Text(store.error ?? "") }
    }

    private func add() {
        store.add(draft)
        if store.error == nil { draft = "" }
        inputFocused = true
    }
}

@main
struct SwiftTodoApp: App {
    init() {
        if CommandLine.arguments.contains("--self-test") {
            let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
            defer { try? FileManager.default.removeItem(at: folder) }
            let file = folder.appendingPathComponent("tasks.json")
            let store = TodoStore(file: file)
            store.add("  学习 Swift  ")
            store.add("  ")
            precondition(store.items.count == 1 && store.items[0].title == "学习 Swift")
            let id = store.items[0].id
            store.toggle(id)
            let reopened = TodoStore(file: file)
            precondition(reopened.items.count == 1 && reopened.items[0].done)
            reopened.remove(id)
            precondition(TodoStore(file: file).items.isEmpty)
            print("PASS: 添加、空白过滤、完成、保存恢复、删除")
            exit(0)
        }
    }

    var body: some Scene {
        WindowGroup("小小待办") { ContentView() }
            .defaultSize(width: 560, height: 580)
    }
}
