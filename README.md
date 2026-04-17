# CalMatch (JOB_Match)

A local-only iOS app that tells a field service calibration engineer whether they can perform a given job — and if not, **exactly what certification, reference equipment, or service kit is missing**, with gaps expressed in engineering terms (force range, accuracy class, TUR, expiry date).

## How to Run

1. Open `JOB_Match.xcodeproj` in Xcode 26+.
2. Select an iOS 26 simulator (iPhone 17 or iPad).
3. Build and run. Seed data is loaded automatically on first launch.
4. Navigate to the **Match** tab, pick an engineer and a job.

## Matching Algorithm

The core of the app is `CoverageAnalyzer.analyze(engineer:job:)`. It checks three things:

### 1. Test Point Coverage

For each test point (a force value the machine must be verified at):

- Compute the maximum allowed uncertainty: `jobAccuracy / TUR_TARGET` (default TUR = 4:1 per ISO 17025).
- Find all reference equipment (proving cells, deadweight sets) that are:
  - Valid calibration on the scheduled date,
  - Calibrated range covers the test point force,
  - Uncertainty ≤ maximum allowed.
- If candidates exist, pick the best one (lowest uncertainty, tiebreak by smallest nominal capacity).
- If no candidate, attribute the most actionable near-miss reason: *calibration expired* > *insufficient TUR* > *below valid range* > *above valid range* > *no candidate*.

### 2. Certification Check

Each calibration standard requires specific certifications (e.g. ISO 7500-1 Class 0.5 requires an ISO 7500-1 cert). The analyzer checks that the engineer holds each required cert with an expiry date on or after the job date. Certs expiring within 30 days produce a warning.

### 3. Service Kit Check

The job specifies a machine family (e.g. "5900"). The analyzer checks that the engineer (or the shared pool) has a service kit compatible with that family.

### Overall Status

- **FULL MATCH**: All test points covered + all certs valid + service kit available.
- **NO MATCH**: Certs missing/expired, or zero test points covered.
- **PARTIAL MATCH**: Everything else.

## Seed Data

On first launch, the app creates:

- **Engineer A** (Alice Lindström) — well-equipped with 100 kN, 10 kN, 1 kN proving cells, deadweight set, valid certs, service kits for 5900 and 8800 families.
- **Engineer B** (Erik Nilsson) — ISO 7500-1 cert expired, only a 10 kN cell with narrower range, no 5900-family service kit.
- **2 customers** (Volvo Cars, Sandvik Coromant) with Instron machines.
- **3 jobs** of increasing difficulty:
  - Job 1: Standard 10 kN calibration — full match for Engineer A.
  - Job 2: Extended low-force calibration — partial match (needs deadweights for lowest points).
  - Job 3: 100 kN dynamic machine — no match for Engineer B (expired cert).

## Project Structure

```
JOB_Match/
  App/                   (empty — app files at root for Xcode compat)
  Models/                @Model classes + domain enums
  Matching/              CoverageAnalyzer + result types (pure, no SwiftData)
  Views/
    Jobs/                List, detail, form
    Engineers/            List, detail, forms for certs/equipment/kits
    Customers/           List, detail, forms for equipment
    Match/               Coverage report screen
    Shared/              StatusChip
  SeedData/              First-launch sample data
JOB_MatchTests/
  CoverageAnalyzerTests.swift   (6 test cases)
```

## Tech Stack

- Swift 5 with strict concurrency (MainActor default isolation)
- SwiftUI (iOS 26+)
- SwiftData for local persistence
- Swift Testing framework for unit tests
- No third-party dependencies

## Known Limitations / Assumptions

- **Force-only matching**: The analyzer only matches force references (proving cells, deadweight sets). Extensometer and other measurement types are modeled but not matched.
- **Direction ignored**: Test points specify tension/compression/both, but the matching algorithm treats all reference equipment as direction-agnostic. A real implementation would track whether a proving cell is rated for tension, compression, or both.
- **Single-quantity matching**: Each test point is matched to a single reference standard. Real calibrations sometimes stack multiple deadweights for a single test point.
- **Shared kits**: The "shared pool" concept is modeled (service kits with no owner) but the UI doesn't yet have a dedicated screen for managing shared kits.
- **No offline data export**: All data is local to the device.
- **SI units only**: All force values stored and displayed in newtons/kilonewtons. No imperial unit support.
