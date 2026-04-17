// MatchView.swift
// Card-based matching board: pick your engineer hand, flip job cards to see coverage.

import SwiftUI
import SwiftData

struct MatchView: View {
    @Query(sort: \Engineer.name) private var engineers: [Engineer]
    @Query(sort: \Job.scheduledDate) private var jobs: [Job]
    @Query(filter: #Predicate<ServiceKit> { $0.owner == nil })
    private var sharedKits: [ServiceKit]

    @State private var selectedEngineer: Engineer?
    @State private var flippedCards: Set<UUID> = []
    @State private var detailJob: Job?
    @State private var appeared = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                engineerHand
                Divider()
                jobBoard
            }
            .navigationTitle("Board")
            .sheet(item: $detailJob) { job in
                if let eng = selectedEngineer {
                    NavigationStack {
                        ScrollView {
                            CoverageReportView(
                                result: CoverageAnalyzer.analyze(engineer: eng, job: job, sharedServiceKits: sharedKits),
                                engineer: eng,
                                job: job
                            )
                            .padding()
                        }
                        .navigationTitle("Coverage Detail")
                        .toolbar {
                            ToolbarItem(placement: .confirmationAction) {
                                Button("Done") { detailJob = nil }
                            }
                        }
                    }
                }
            }
        }
    }

    // MARK: - Engineer hand

    private var engineerHand: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("YOUR HAND")
                .font(.system(.caption2, design: .monospaced, weight: .semibold))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 20)
                .padding(.top, 12)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(engineers) { eng in
                        engineerCard(eng)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 12)
            }
        }
        .background(.bar)
    }

    private func engineerCard(_ eng: Engineer) -> some View {
        let isSelected = selectedEngineer?.id == eng.id
        return VStack(alignment: .leading, spacing: 4) {
            Text(eng.name)
                .font(.system(.subheadline, weight: .semibold))
                .lineLimit(1)
            HStack(spacing: 6) {
                Text(eng.employeeNumber)
                    .font(.system(.caption2, design: .monospaced))
                Text(eng.homeBase)
                    .font(.caption2)
            }
            .foregroundStyle(.secondary)
            HStack(spacing: 4) {
                Image(systemName: "doc.text")
                Text("\(eng.certifications.count)")
                Image(systemName: "gauge.with.dots.needle.33percent")
                Text("\(eng.referenceEquipment.count)")
                Image(systemName: "wrench")
                Text("\(eng.serviceKits.count)")
            }
            .font(.system(.caption2, design: .monospaced))
            .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .frame(minWidth: 150, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: 12)
                .fill(isSelected ? Color.accentColor.opacity(0.12) : Color(.secondarySystemGroupedBackground))
        }
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(isSelected ? Color.accentColor : .clear, lineWidth: 2)
        }
        .scaleEffect(isSelected ? 1.04 : 1.0)
        .animation(.spring(duration: 0.3), value: isSelected)
        .onTapGesture {
            withAnimation(.spring(duration: 0.3)) {
                selectedEngineer = (selectedEngineer?.id == eng.id) ? nil : eng
                flippedCards.removeAll()
            }
        }
    }

    // MARK: - Job board

    private var jobBoard: some View {
        ScrollView {
            if jobs.isEmpty {
                ContentUnavailableView("No Jobs", systemImage: "tray", description: Text("Add jobs from the Jobs tab."))
                    .padding(.top, 60)
            } else if selectedEngineer == nil {
                VStack(spacing: 8) {
                    Image(systemName: "hand.tap")
                        .font(.largeTitle)
                        .foregroundStyle(.tertiary)
                    Text("Pick an engineer above")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 80)
            } else {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 160), spacing: 16)], spacing: 16) {
                    ForEach(Array(jobs.enumerated()), id: \.element.id) { index, job in
                        jobCard(job, delay: Double(index) * 0.06)
                    }
                }
                .padding(20)
            }
        }
        .background(Color(.systemGroupedBackground))
    }

    // MARK: - Job card

    private func jobCard(_ job: Job, delay: Double) -> some View {
        let isFlipped = flippedCards.contains(job.id)
        let result = selectedEngineer.map { CoverageAnalyzer.analyze(engineer: $0, job: job, sharedServiceKits: sharedKits) }

        return ZStack {
            // FRONT
            jobCardFront(job: job, result: result)
                .opacity(isFlipped ? 0 : 1)
                .rotation3DEffect(.degrees(isFlipped ? -180 : 0), axis: (x: 0, y: 1, z: 0), perspective: 0.4)

            // BACK
            jobCardBack(job: job, result: result)
                .opacity(isFlipped ? 1 : 0)
                .rotation3DEffect(.degrees(isFlipped ? 0 : 180), axis: (x: 0, y: 1, z: 0), perspective: 0.4)
        }
        .frame(minHeight: 200)
        .onTapGesture {
            withAnimation(.spring(duration: 0.5, bounce: 0.2)) {
                if isFlipped {
                    flippedCards.remove(job.id)
                } else {
                    flippedCards.insert(job.id)
                }
            }
        }
    }

    // MARK: - Card front

    private func jobCardFront(job: Job, result: CoverageResult?) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            // Status strip
            statusStrip(result?.overallStatus)

            VStack(alignment: .leading, spacing: 8) {
                // Customer
                Text(job.customer?.name ?? "Unknown")
                    .font(.system(.subheadline, weight: .semibold))
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)

                // Machine
                VStack(alignment: .leading, spacing: 2) {
                    Text(job.equipment?.machineModel ?? "—")
                        .font(.system(.caption, design: .monospaced))
                    if let lc = job.targetLoadcell {
                        Text(formatForce(lc.capacity))
                            .font(.system(.caption, design: .monospaced))
                            .foregroundStyle(.secondary)
                    }
                }

                Spacer(minLength: 0)

                // Bottom: standard + date
                HStack {
                    Text(job.standard.displayName)
                        .font(.system(.caption2, design: .monospaced))
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text(job.scheduledDate.formatted(.dateTime.month(.abbreviated).day()))
                        .font(.system(.caption2, design: .monospaced))
                        .foregroundStyle(.secondary)
                }

                // Status label
                if let result {
                    statusLabel(result)
                }
            }
            .padding(12)
        }
        .background {
            RoundedRectangle(cornerRadius: 14)
                .fill(Color(.secondarySystemGroupedBackground))
        }
        .overlay {
            RoundedRectangle(cornerRadius: 14)
                .strokeBorder(borderColor(result?.overallStatus).opacity(0.4), lineWidth: 1.5)
        }
        .shadow(color: .black.opacity(0.06), radius: 4, y: 2)
    }

    // MARK: - Card back

    private func jobCardBack(job: Job, result: CoverageResult?) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            statusStrip(result?.overallStatus)

            VStack(alignment: .leading, spacing: 10) {
                if let result {
                    // Coverage bar
                    let covered = result.pointResults.filter { $0.reason == .covered }.count
                    let total = result.pointResults.count

                    HStack(spacing: 6) {
                        Text("\(covered)/\(total)")
                            .font(.system(.title2, design: .monospaced, weight: .bold))
                        Text("points")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    ProgressView(value: Double(covered), total: Double(max(total, 1)))
                        .tint(statusColor(result.overallStatus))

                    // Cert + kit compact
                    VStack(alignment: .leading, spacing: 4) {
                        ForEach(Array(result.certificationStatus.results.enumerated()), id: \.offset) { _, cr in
                            HStack(spacing: 4) {
                                Image(systemName: cr.status == .valid || cr.status == .expiringSoon ? "checkmark" : "xmark")
                                    .font(.caption2)
                                    .foregroundStyle(cr.status == .valid || cr.status == .expiringSoon ? .green : .red)
                                Text(cr.type.displayName)
                                    .font(.caption2)
                                    .lineLimit(1)
                            }
                        }
                        HStack(spacing: 4) {
                            Image(systemName: result.serviceKitStatus.isMet ? "checkmark" : "xmark")
                                .font(.caption2)
                                .foregroundStyle(result.serviceKitStatus.isMet ? .green : .red)
                            Text("Service Kit")
                                .font(.caption2)
                        }
                    }

                    Spacer(minLength: 0)

                    // Gaps summary
                    if result.gaps.isEmpty {
                        Label("Ready to go", systemImage: "hand.thumbsup.fill")
                            .font(.caption2)
                            .foregroundStyle(.green)
                    } else {
                        Button {
                            detailJob = job
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .foregroundStyle(.orange)
                                Text("\(result.gaps.count) gap\(result.gaps.count == 1 ? "" : "s") — Details")
                            }
                            .font(.caption2)
                        }
                    }
                } else {
                    Text("Select engineer")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(12)
        }
        .background {
            RoundedRectangle(cornerRadius: 14)
                .fill(Color(.secondarySystemGroupedBackground))
        }
        .overlay {
            RoundedRectangle(cornerRadius: 14)
                .strokeBorder(borderColor(result?.overallStatus).opacity(0.4), lineWidth: 1.5)
        }
        .shadow(color: .black.opacity(0.06), radius: 4, y: 2)
    }

    // MARK: - Shared card pieces

    private func statusStrip(_ status: CoverageStatus?) -> some View {
        Rectangle()
            .fill(statusColor(status))
            .frame(height: 5)
            .clipShape(UnevenRoundedRectangle(topLeadingRadius: 14, topTrailingRadius: 14))
    }

    private func statusLabel(_ result: CoverageResult) -> some View {
        HStack(spacing: 5) {
            Circle()
                .fill(statusColor(result.overallStatus))
                .frame(width: 8, height: 8)
            Text(result.overallStatus.label)
                .font(.system(.caption2, design: .monospaced, weight: .bold))
        }
    }

    private func statusColor(_ status: CoverageStatus?) -> Color {
        switch status {
        case .fullMatch: .green
        case .partialMatch: .orange
        case .noMatch: .red
        case nil: Color(.separator)
        }
    }

    private func borderColor(_ status: CoverageStatus?) -> Color {
        switch status {
        case .fullMatch: .green
        case .partialMatch: .orange
        case .noMatch: .red
        case nil: .clear
        }
    }

    private func formatForce(_ n: Double) -> String {
        if n >= 1000 {
            let kn = n / 1000
            if kn.truncatingRemainder(dividingBy: 1) == 0 { return "\(Int(kn)) kN" }
            return String(format: "%.1f kN", kn)
        }
        if n.truncatingRemainder(dividingBy: 1) == 0 { return "\(Int(n)) N" }
        return String(format: "%.1f N", n)
    }
}

// MARK: - Full Coverage Report (shown in detail sheet)

struct CoverageReportView: View {
    let result: CoverageResult
    let engineer: Engineer
    let job: Job

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Status band
            HStack {
                Text(result.overallStatus.label)
                    .font(.system(.body, design: .monospaced, weight: .bold))
                    .foregroundStyle(.white)
                if result.gapCount > 0 {
                    Text("— \(result.gapCount) gap\(result.gapCount == 1 ? "" : "s")")
                        .font(.system(.body, design: .monospaced))
                        .foregroundStyle(.white.opacity(0.85))
                }
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(statusColor, in: RoundedRectangle(cornerRadius: 8))

            // Test points
            VStack(alignment: .leading, spacing: 6) {
                Text("Test Points")
                    .font(.headline)
                ForEach(Array(result.pointResults.enumerated()), id: \.offset) { _, pr in
                    testPointRow(pr)
                }
            }

            // Certs
            VStack(alignment: .leading, spacing: 6) {
                Text("Certifications")
                    .font(.headline)
                ForEach(Array(result.certificationStatus.results.enumerated()), id: \.offset) { _, cr in
                    HStack {
                        Image(systemName: cr.status == .valid || cr.status == .expiringSoon ? "checkmark.circle.fill" : "xmark.circle.fill")
                            .foregroundStyle(cr.status == .valid || cr.status == .expiringSoon ? .green : .red)
                        Text(cr.type.displayName)
                        Spacer()
                        if let cert = cr.certification {
                            Text(cert.expiryDate.formatted(date: .abbreviated, time: .omitted))
                                .font(.system(.caption, design: .monospaced))
                                .foregroundStyle(cr.expiryWarning ? .orange : .secondary)
                        } else {
                            Text("Missing")
                                .font(.caption)
                                .foregroundStyle(.red)
                        }
                    }
                }
            }

            // Service kit
            HStack {
                Image(systemName: result.serviceKitStatus.isMet ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .foregroundStyle(result.serviceKitStatus.isMet ? .green : .red)
                Text("Service Kit")
                    .font(.headline)
                Spacer()
                Text(result.serviceKitStatus.matchedKit?.name ?? "Missing")
                    .font(.caption)
                    .foregroundStyle(result.serviceKitStatus.isMet ? Color.secondary : Color.red)
            }

            // Gaps
            if !result.gaps.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Gaps")
                        .font(.headline)
                    ForEach(Array(result.gaps.enumerated()), id: \.offset) { _, gap in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(gap.detail)
                                .font(.caption)
                            Text(gap.suggestedResolution)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                        .padding(8)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.red.opacity(0.06), in: RoundedRectangle(cornerRadius: 6))
                    }
                }
            }
        }
    }

    private var statusColor: Color {
        switch result.overallStatus {
        case .fullMatch: .green
        case .partialMatch: .orange
        case .noMatch: .red
        }
    }

    private func testPointRow(_ pr: TestPointCoverage) -> some View {
        let isGap = pr.reason != .covered
        return HStack(spacing: 8) {
            Circle()
                .fill(isGap ? Color.red : Color.green)
                .frame(width: 8, height: 8)
            Text(formatForce(pr.testPoint.absoluteForce))
                .font(.system(.caption, design: .monospaced))
                .frame(width: 60, alignment: .trailing)
            if let ref = pr.coveredBy, pr.reason == .covered {
                Text("\(ref.manufacturer) \(ref.model)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            } else {
                Text(reasonLabel(pr.reason))
                    .font(.caption)
                    .foregroundStyle(.red)
            }
            Spacer()
            Text(pr.tur.map { String(format: "%.1f:1", $0) } ?? "—")
                .font(.system(.caption2, design: .monospaced))
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 2)
    }

    private func formatForce(_ n: Double) -> String {
        if n >= 1000 {
            let kn = n / 1000
            if kn.truncatingRemainder(dividingBy: 1) == 0 { return "\(Int(kn)) kN" }
            return String(format: "%.1f kN", kn)
        }
        if n.truncatingRemainder(dividingBy: 1) == 0 { return "\(Int(n)) N" }
        return String(format: "%.1f N", n)
    }

    private func reasonLabel(_ r: CoverageReason) -> String {
        switch r {
        case .covered: "Covered"
        case .belowValidRange: "Below range"
        case .aboveValidRange: "Above range"
        case .calibrationExpired: "Cal. expired"
        case .insufficientTUR: "TUR too low"
        case .noCandidate: "No reference"
        }
    }
}
