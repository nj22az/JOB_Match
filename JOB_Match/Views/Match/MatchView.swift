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

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                engineerHand
                Rectangle()
                    .fill(Color(.separator))
                    .frame(height: 2)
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
                .font(.system(.caption2, design: .monospaced, weight: .heavy))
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
        return VStack(alignment: .leading, spacing: 6) {
            Text(eng.name)
                .font(.system(.subheadline, weight: .bold))
                .lineLimit(1)
            HStack(spacing: 6) {
                Text(eng.employeeNumber)
                    .font(.system(.caption2, design: .monospaced, weight: .semibold))
                Text(eng.homeBase)
                    .font(.caption2)
            }
            .foregroundStyle(.secondary)
            HStack(spacing: 6) {
                statCount(systemImage: "doc.text", count: eng.certifications.count)
                statCount(systemImage: "gauge.with.dots.needle.33percent", count: eng.referenceEquipment.count)
                statCount(systemImage: "wrench", count: eng.serviceKits.count)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .frame(minWidth: 150, alignment: .leading)
        .flatCard(
            borderColor: isSelected ? Color.accentColor : Color(.separator),
            lineWidth: isSelected ? Theme.heavyStroke : Theme.stroke,
            radius: 12
        )
        .scaleEffect(isSelected ? 1.03 : 1.0)
        .animation(.spring(duration: 0.3), value: isSelected)
        .onTapGesture {
            withAnimation(.spring(duration: 0.3)) {
                selectedEngineer = (selectedEngineer?.id == eng.id) ? nil : eng
                flippedCards.removeAll()
            }
        }
    }

    private func statCount(systemImage: String, count: Int) -> some View {
        HStack(spacing: 3) {
            Image(systemName: systemImage)
                .flatIcon()
            Text("\(count)")
        }
        .font(.system(.caption2, design: .monospaced, weight: .bold))
        .foregroundStyle(.secondary)
    }

    // MARK: - Job board

    private var jobBoard: some View {
        ScrollView {
            if jobs.isEmpty {
                ContentUnavailableView("No Jobs", systemImage: "tray", description: Text("Add jobs from the Jobs tab."))
                    .padding(.top, 60)
            } else if selectedEngineer == nil {
                VStack(spacing: 10) {
                    Image(systemName: "hand.tap")
                        .font(.system(size: 38, weight: .bold))
                        .foregroundStyle(.tertiary)
                    Text("Pick an engineer above")
                        .font(.system(.subheadline, weight: .semibold))
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 80)
            } else {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 160), spacing: 16)], spacing: 16) {
                    ForEach(jobs) { job in
                        jobCard(job)
                    }
                }
                .padding(20)
            }
        }
        .background(Color(.systemGroupedBackground))
    }

    // MARK: - Job card

    private func jobCard(_ job: Job) -> some View {
        let isFlipped = flippedCards.contains(job.id)
        let result = selectedEngineer.map { CoverageAnalyzer.analyze(engineer: $0, job: job, sharedServiceKits: sharedKits) }

        return ZStack {
            jobCardFront(job: job, result: result)
                .opacity(isFlipped ? 0 : 1)
                .rotation3DEffect(.degrees(isFlipped ? -180 : 0), axis: (x: 0, y: 1, z: 0), perspective: 0.4)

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
            statusStrip(result?.overallStatus)

            VStack(alignment: .leading, spacing: 8) {
                Text(job.customer?.name ?? "Unknown")
                    .font(.system(.subheadline, weight: .bold))
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)

                VStack(alignment: .leading, spacing: 2) {
                    Text(job.equipment?.machineModel ?? "—")
                        .font(.system(.caption, design: .monospaced, weight: .semibold))
                    if let lc = job.targetLoadcell {
                        Text(ForceFormat.string(lc.capacity))
                            .font(.system(.caption, design: .monospaced))
                            .foregroundStyle(.secondary)
                    }
                }

                Spacer(minLength: 0)

                HStack {
                    Text(job.standard.displayName)
                        .font(.system(.caption2, design: .monospaced, weight: .semibold))
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text(job.scheduledDate.formatted(.dateTime.month(.abbreviated).day()))
                        .font(.system(.caption2, design: .monospaced, weight: .semibold))
                        .foregroundStyle(.secondary)
                }

                if let result {
                    StatusChip(status: result.overallStatus, compact: true)
                }
            }
            .padding(12)
        }
        .flatCard(borderColor: Theme.statusColor(result?.overallStatus))
    }

    // MARK: - Card back

    private func jobCardBack(job: Job, result: CoverageResult?) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            statusStrip(result?.overallStatus)

            VStack(alignment: .leading, spacing: 10) {
                if let result {
                    let covered = result.pointResults.filter { $0.reason == .covered }.count
                    let total = result.pointResults.count

                    HStack(spacing: 6) {
                        Text("\(covered)/\(total)")
                            .font(.system(.title2, design: .monospaced, weight: .heavy))
                        Text("points")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    thickProgressBar(covered: covered, total: max(total, 1), color: Theme.statusColor(result.overallStatus))

                    VStack(alignment: .leading, spacing: 4) {
                        ForEach(Array(result.certificationStatus.results.enumerated()), id: \.offset) { _, cr in
                            checkRow(label: cr.type.displayName, passed: cr.status == .valid || cr.status == .expiringSoon)
                        }
                        checkRow(label: "Service Kit", passed: result.serviceKitStatus.isMet)
                    }

                    Spacer(minLength: 0)

                    if result.gaps.isEmpty {
                        HStack(spacing: 5) {
                            Image(systemName: "checkmark")
                                .flatIcon(.heavy)
                            Text("Ready to go")
                        }
                        .font(.system(.caption2, weight: .bold))
                        .foregroundStyle(.green)
                    } else {
                        Button {
                            detailJob = job
                        } label: {
                            HStack(spacing: 5) {
                                Image(systemName: "exclamationmark.triangle")
                                    .flatIcon(.heavy)
                                    .foregroundStyle(.orange)
                                Text("\(result.gaps.count) gap\(result.gaps.count == 1 ? "" : "s") — Details")
                            }
                            .font(.system(.caption2, weight: .bold))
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
        .flatCard(borderColor: Theme.statusColor(result?.overallStatus))
    }

    // MARK: - Shared card pieces

    private func statusStrip(_ status: CoverageStatus?) -> some View {
        Rectangle()
            .fill(Theme.statusColor(status))
            .frame(height: Theme.statusBarHeight)
            .clipShape(UnevenRoundedRectangle(topLeadingRadius: Theme.cardRadius, topTrailingRadius: Theme.cardRadius))
    }

    private func checkRow(label: String, passed: Bool) -> some View {
        HStack(spacing: 5) {
            Image(systemName: passed ? "checkmark" : "xmark")
                .flatIcon(.heavy)
                .foregroundStyle(passed ? .green : .red)
            Text(label)
                .font(.system(.caption2, weight: .semibold))
                .lineLimit(1)
        }
    }

    private func thickProgressBar(covered: Int, total: Int, color: Color) -> some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color(.tertiarySystemFill))
                Capsule()
                    .fill(color)
                    .frame(width: geo.size.width * CGFloat(covered) / CGFloat(total))
            }
        }
        .frame(height: 8)
    }
}

// MARK: - Full Coverage Report (shown in detail sheet)

struct CoverageReportView: View {
    let result: CoverageResult
    let engineer: Engineer
    let job: Job

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack {
                Text(result.overallStatus.label)
                    .font(.system(.body, design: .monospaced, weight: .heavy))
                    .foregroundStyle(.white)
                if result.gapCount > 0 {
                    Text("— \(result.gapCount) gap\(result.gapCount == 1 ? "" : "s")")
                        .font(.system(.body, design: .monospaced, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.9))
                }
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Theme.statusColor(result.overallStatus), in: RoundedRectangle(cornerRadius: 10))

            VStack(alignment: .leading, spacing: 8) {
                Text("Test Points")
                    .font(.system(.headline, weight: .bold))
                ForEach(Array(result.pointResults.enumerated()), id: \.offset) { _, pr in
                    testPointRow(pr)
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Certifications")
                    .font(.system(.headline, weight: .bold))
                ForEach(Array(result.certificationStatus.results.enumerated()), id: \.offset) { _, cr in
                    HStack {
                        Image(systemName: cr.status == .valid || cr.status == .expiringSoon ? "checkmark.circle" : "xmark.circle")
                            .flatIcon(.heavy)
                            .foregroundStyle(cr.status == .valid || cr.status == .expiringSoon ? .green : .red)
                        Text(cr.type.displayName)
                            .font(.system(.body, weight: .semibold))
                        Spacer()
                        if let cert = cr.certification {
                            Text(cert.expiryDate.formatted(date: .abbreviated, time: .omitted))
                                .font(.system(.caption, design: .monospaced, weight: .semibold))
                                .foregroundStyle(cr.expiryWarning ? .orange : .secondary)
                        } else {
                            Text("Missing")
                                .font(.system(.caption, weight: .bold))
                                .foregroundStyle(.red)
                        }
                    }
                }
            }

            HStack {
                Image(systemName: result.serviceKitStatus.isMet ? "checkmark.circle" : "xmark.circle")
                    .flatIcon(.heavy)
                    .foregroundStyle(result.serviceKitStatus.isMet ? .green : .red)
                Text("Service Kit")
                    .font(.system(.headline, weight: .bold))
                Spacer()
                Text(result.serviceKitStatus.matchedKit?.name ?? "Missing")
                    .font(.system(.caption, weight: .semibold))
                    .foregroundStyle(result.serviceKitStatus.isMet ? Color.secondary : Color.red)
            }

            if !result.gaps.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Gaps")
                        .font(.system(.headline, weight: .bold))
                    ForEach(Array(result.gaps.enumerated()), id: \.offset) { _, gap in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(gap.detail)
                                .font(.caption)
                            Text(gap.suggestedResolution)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                        .padding(10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.red.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .strokeBorder(Color.red.opacity(0.35), lineWidth: 2)
                        )
                    }
                }
            }
        }
    }

    private func testPointRow(_ pr: TestPointCoverage) -> some View {
        let isGap = pr.reason != .covered
        return HStack(spacing: 8) {
            Circle()
                .fill(isGap ? Color.red : Color.green)
                .frame(width: 10, height: 10)
            Text(ForceFormat.string(pr.testPoint.absoluteForce))
                .font(.system(.caption, design: .monospaced, weight: .semibold))
                .frame(width: 60, alignment: .trailing)
            if let ref = pr.coveredBy, pr.reason == .covered {
                Text("\(ref.manufacturer) \(ref.model)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            } else {
                Text(reasonLabel(pr.reason))
                    .font(.system(.caption, weight: .semibold))
                    .foregroundStyle(.red)
            }
            Spacer()
            Text(pr.tur.map { String(format: "%.1f:1", $0) } ?? "—")
                .font(.system(.caption2, design: .monospaced, weight: .semibold))
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 2)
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
