import SwiftUI
struct Todo: Codable, Identifiable {
 var id = UUID()
 var title: String
 var due: Date
 var done = false
}
@main struct TodoXApp: App {
 var body: some Scene { WindowGroup { Home() } }
}
struct Home: View {
 @AppStorage("tasks") private var data = Data()
 @State private var tasks: [Todo] = []
 @State private var filter = "Today"
 @State private var editing: Todo?
 var visible: [Todo] {
 tasks.filter { t in
 if filter == "Completed" { return t.done }
 if t.done { return false }
 return filter == "Today" ? Calendar.current.startOfDay(for: t.due) <= Calendar.current.startOfDay(for: Date()) : Calendar.current.startOfDay(for: t.due) > Calendar.current.startOfDay(for: Date())
 }
 }
 var body: some View {
 NavigationStack {
 VStack {
 Picker("Tasks", selection: $filter) {
 ForEach(["Today","Upcoming","Completed"], id: \.self) { Text($0) }
 }.pickerStyle(.segmented).padding()
 if visible.isEmpty { ContentUnavailableView("No tasks", systemImage: "checkmark.circle", description: Text("You're all caught up.")) }
 else {
 List(visible) { task in
 HStack {
 Button { if let i = tasks.firstIndex(where: {$0.id == task.id}) { withAnimation { tasks[i].done.toggle(); save() } } } label: { Image(systemName: task.done ? "checkmark.circle.fill" : "circle").font(.title2) }.buttonStyle(.borderless)
 VStack(alignment: .leading) { Text(task.title).strikethrough(task.done); Text(task.due, style: .date).font(.caption).foregroundStyle(.secondary) }
 Spacer()
 Button { editing = task } label: { Image(systemName: "pencil") }.buttonStyle(.borderless)
 }.swipeActions { Button(role: .destructive) { tasks.removeAll { $0.id == task.id }; save() } label: { Label("Delete", systemImage: "trash") } }
 }
 }
 Spacer(minLength: 0)
 }.navigationTitle("Todo X").toolbar { ToolbarItem(placement: .topBarTrailing) { Button { editing = Todo(title: "", due: Date()) } label: { Image(systemName: "plus.circle.fill").font(.title2) } } }
 .sheet(item: $editing) { task in Editor(task: task) { updated in
 if let i = tasks.firstIndex(where: {$0.id == updated.id}) { tasks[i] = updated } else { tasks.append(updated) }
 save()
 } }
 }.tint(.purple).onAppear { tasks = (try? JSONDecoder().decode([Todo].self, from: data)) ?? [] }
 }
 func save() { if let encoded = try? JSONEncoder().encode(tasks) { data = encoded } }
}
struct Editor: View {
 @Environment(\.dismiss) private var dismiss
 @State var task: Todo
 var onSave: (Todo) -> Void
 var body: some View {
 NavigationStack {
 Form { TextField("Task name", text: $task.title); DatePicker("Due date", selection: $task.due, displayedComponents: .date) }
 .navigationTitle("Task").toolbar {
 ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
 ToolbarItem(placement: .confirmationAction) { Button("Save") { task.title = task.title.trimmingCharacters(in: .whitespacesAndNewlines); onSave(task); dismiss() }.disabled(task.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty) }
 }
 }
 }
}
