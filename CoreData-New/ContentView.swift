//
//  ContentView.swift
//  CoreData-New
//
//  Created by Aadhil Abdulla on 24/10/25.
//

import SwiftUI
import CoreData

struct ContentView: View {
    @Environment(\.managedObjectContext) private var viewContext

    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Students.name, ascending: true)],
        animation: .default)
    private var students: FetchedResults<Students>
    
    // MARK: - Add/Edit Sheet State
    @State private var showAddSheet = false
    @State private var showEditSheet = false
    @State private var editingName: String = ""
    @State private var editingRoll: Int32 = 0
    @State private var studentToEdit: Students?

    var body: some View {
        NavigationView {
            List {
                ForEach(students, id: \.objectID) { student in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(student.name ?? "Anonymous")
                                .font(.headline)
                            Text("Roll: \(student.roll)")
                                .font(.subheadline)
                        }
                        Spacer()
                        Button("Edit") {
                            studentToEdit = student
                            editingName = student.name ?? ""
                            editingRoll = student.roll
                            showEditSheet = true
                        }
                    }
                }
                .onDelete(perform: deleteItems)
            }
            .navigationTitle("Students")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { showAddSheet = true }) {
                        Label("Add", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $showAddSheet) {
                StudentForm(name: "", roll: 0) { name, roll in
                    addStudent(name: name, roll: roll)
                    showAddSheet = false
                }
            }
            .sheet(isPresented: $showEditSheet) {
                StudentForm(name: editingName, roll: editingRoll) { name, roll in
                    if let student = studentToEdit {
                        updateStudent(student: student, name: name, roll: roll)
                    }
                    showEditSheet = false
                }
            }
        }
    }


    private func addStudent(name: String, roll: Int32) {
        withAnimation {
            let newStudent = Students(context: viewContext)
            newStudent.name = name
            newStudent.roll = roll
            saveContext()
        }
    }

    private func updateStudent(student: Students, name: String, roll: Int32) {
        withAnimation {
            student.name = name
            student.roll = roll
            saveContext()
        }
    }

    private func deleteItems(offsets: IndexSet) {
        withAnimation {
            offsets.map { students[$0] }.forEach(viewContext.delete)
            saveContext()
        }
    }

    private func saveContext() {
        do {
            try viewContext.save()
        } catch {
            let nsError = error as NSError
            fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
        }
    }
}

struct StudentForm: View {
    @State var name: String
    @State var roll: Int32

    var onSave: (String, Int32) -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationView {
            Form {
                TextField("Name", text: $name)
                TextField("Roll", value: $roll, formatter: NumberFormatter())
                    .keyboardType(.numberPad)
            }
            .navigationTitle("Student")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(name, roll)
                        dismiss()
                    }
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Preview
#Preview {
    ContentView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
