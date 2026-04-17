// JobsListView.swift
// List of all calibration jobs with status chips reflecting coverage for a selected engineer.

import SwiftUI
import SwiftData

struct JobsListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Job.scheduledDate) private var jobs: [Job]
    @Query(sort: \Engineer.name) private var engineers: [Engineer]

    @State private var selectedEngineer: Engineer?
    @State private var showingAddJob = false

    var body: some View {
        NavigationStack {
            List {
                if !engineers.isEmpty {
                    Section {
                        Picker("Show coverage for", selection: $selectedEngineer) {
                            Text("None").tag(nil as Engineer?)
                            ForEach(engineers) { eng in
                                Text(eng.name).tag(eng as Engineer?)
                            }
                        }
                    }
                }

                Section {
                    ForEach(jobs) { job in
                        NavigationLink(destination: JobDetailView(job: job)) {
                            jobRow(job)
                        }
                    }
                    .onDelete(perform: deleteJobs)
                }
            }
            .navigationTitle("Jobs")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button { showingAddJob = true } label: {
                        Label("Add Job", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddJob) {
                JobFormView()
            }
        }
    }

    private func jobRow(_ job: Job) -> some View {
        HStack(spacing: 10) {
            if let engineer = selectedEngineer {
                let result = CoverageAnalyzer.analyze(engineer: engineer, job: job)
                StatusChip(status: result.overallStatus, compact: true)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(job.displayLabel)
                    .font(.system(.body, weight: .semibold))
                HStack(spacing: 8) {
                    Text(job.standard.displayName)
                    Text(job.scheduledDate.formatted(date: .abbreviated, time: .omitted))
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }
        }
    }

    private func deleteJobs(offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(jobs[index])
        }
    }
}
