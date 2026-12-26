import SwiftUI

struct BulkApplyView: View {
    @EnvironmentObject var store: AppStore
    @State private var selectedJobs: Set<UUID> = []
    @State private var customParagraph = ""
    @State private var showingConfirmation = false
    @State private var showingPreview: JobOpportunity?
    @State private var showingSuccess = false

    var selectedList: [JobOpportunity] {
        store.jobs.filter { selectedJobs.contains($0.id) }
    }

    var body: some View {
        NavigationStack {
            Group {
                if store.jobs.isEmpty {
                    emptyState
                } else {
                    Form {
                        jobSelectionSection
                        if !selectedJobs.isEmpty {
                            customParagraphSection
                            previewSection
                            applySection
                        }
                    }
                }
            }
            .navigationTitle("Apply")
            .alert("Mark \(selectedJobs.count) as applied?",
                   isPresented: $showingConfirmation) {
                Button("Mark as applied") { submitApplications() }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This adds them to your Tracker. Nothing is sent to employers, so submit each application yourself.")
            }
            .alert("Added to Tracker", isPresented: $showingSuccess) {
                Button("Done") {
                    selectedJobs.removeAll()
                    customParagraph = ""
                }
            } message: {
                Text("Open the Tracker tab to copy or share each cover letter.")
            }
            .sheet(item: $showingPreview) { job in
                CoverLetterPreviewView(job: job, customParagraph: customParagraph)
            }
        }
    }

    // MARK: - Sections

    var jobSelectionSection: some View {
        Section {
            ForEach(store.jobs) { job in
                SelectableJobRow(job: job, isSelected: selectedJobs.contains(job.id)) {
                    if selectedJobs.contains(job.id) {
                        selectedJobs.remove(job.id)
                    } else {
                        selectedJobs.insert(job.id)
                    }
                }
            }
        } header: {
            HStack {
                Text("Choose roles")
                Spacer()
                if !store.jobs.isEmpty {
                    Button(selectedJobs.count == store.jobs.count ? "Deselect all" : "Select all") {
                        if selectedJobs.count == store.jobs.count {
                            selectedJobs.removeAll()
                        } else {
                            selectedJobs = Set(store.jobs.map(\.id))
                        }
                    }
                    .font(.caption.bold())
                    .foregroundStyle(Brand.violet)
                    .textCase(nil)
                }
            }
        } footer: {
            if !store.jobs.isEmpty {
                Text("\(selectedJobs.count) of \(store.jobs.count) selected")
                    .monospacedDigit()
                    .font(.caption)
                    .foregroundStyle(selectedJobs.isEmpty ? .secondary : Brand.violet)
            }
        }
    }

    var customParagraphSection: some View {
        Section("Personal note") {
            TextEditor(text: $customParagraph)
                .frame(minHeight: 100)
                .overlay(alignment: .topLeading) {
                    if customParagraph.isEmpty {
                        Text("Add a line specific to this batch of roles…")
                            .foregroundStyle(.tertiary)
                            .padding(.top, 8)
                            .padding(.leading, 4)
                            .allowsHitTesting(false)
                    }
                }
        }
    }

    var previewSection: some View {
        Section("Review cover letters") {
            ForEach(selectedList, id: \.id) { job in
                Button {
                    showingPreview = job
                } label: {
                    HStack(spacing: 12) {
                        CompanyAvatar(name: job.company, size: 36)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(job.position).font(.subheadline.bold())
                            Text(job.company).font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Image(systemName: "eye")
                            .foregroundStyle(Brand.violet)
                            .font(.subheadline)
                    }
                }
                .foregroundStyle(.primary)
            }
        }
    }

    var applySection: some View {
        Section {
            Button {
                showingConfirmation = true
            } label: {
                Label(
                    "Mark \(selectedJobs.count) as applied",
                    systemImage: "checkmark"
                )
            }
            .buttonStyle(PrimaryButtonStyle())
            .listRowBackground(Color.clear)
            .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
        }
    }

    var emptyState: some View {
        VStack(spacing: 20) {
            AccentIcon(systemName: "paperplane", size: 56)
            VStack(spacing: 8) {
                Text("Your list is empty")
                    .font(.title2.bold())
                Text("Save roles in the Jobs tab, then come back to prepare your cover letters.")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 40)
        }
    }

    private func submitApplications() {
        store.submitApplications(for: selectedList, customParagraph: customParagraph)
        showingSuccess = true
    }
}

// MARK: - Selectable Row

struct SelectableJobRow: View {
    let job: JobOpportunity
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                SelectionCircle(isSelected: isSelected)

                CompanyAvatar(name: job.company, size: 36)

                VStack(alignment: .leading, spacing: 2) {
                    Text(job.position).font(.subheadline.bold())
                    Text(job.company).font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                if let deadline = job.deadline {
                    Text(deadline.formatted(date: .abbreviated, time: .omitted))
                        .font(.caption2)
                        .monospacedDigit()
                        .foregroundStyle(deadline < Date() ? .red : Brand.violet)
                }
            }
        }
        .foregroundStyle(.primary)
    }
}

#Preview {
    BulkApplyView()
        .environmentObject(AppStore())
}
