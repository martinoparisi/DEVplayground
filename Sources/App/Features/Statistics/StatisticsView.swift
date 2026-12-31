import Charts
import SwiftUI

struct StatisticsView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        let p = model.progress
        let days = model.activeDays
        let secondsByDay = (try? model.database.studySecondsByDay()) ?? [:]
        let totalSeconds = secondsByDay.values.reduce(0, +)
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.xl) {
                PageHeader(title: "Progress & Statistics", subtitle: "Every number on this page is computed from activities you completed.")

                LazyVGrid(columns: [GridItem(.adaptive(minimum: 170), spacing: Spacing.m)], spacing: Spacing.m) {
                    StatTile(title: "Lessons completed", value: "\(p.lessons.values.filter { $0 == .completed }.count)", caption: String(localized: "of \(model.library.lessons.count) available"), symbol: "book")
                    StatTile(title: "Exercises passed", value: "\(p.passedExercises.count)", caption: String(localized: "\(p.attemptedExercises.count) attempted"), symbol: "checkmark.seal")
                    StatTile(title: "Projects completed", value: "\(model.database.allProjectStates().filter { $0.completedAt != nil }.count)", symbol: "hammer")
                    StatTile(title: "Answer accuracy", value: p.totalAnswers == 0 ? "—" : (Double(p.correctAnswers) / Double(p.totalAnswers)).percentString, caption: String(localized: "\(p.totalAnswers) answers"), symbol: "target")
                    StatTile(title: "Time studied", value: totalSeconds.studyTimeString, caption: String(localized: "\(secondsByDay.count) days"), symbol: "clock")
                    StatTile(title: "Current streak", value: pluralDays(StreakCalculator.current(activeDays: days)), caption: String(localized: "Longest \(StreakCalculator.longest(activeDays: days))"), symbol: "flame", tint: Palette.warning)
                }

                VStack(alignment: .leading, spacing: Spacing.m) {
                    SectionHeader("Study time — last 14 days")
                    let points = (0..<14).reversed().map { offset -> (Date, Double) in
                        let day = Calendar.current.date(byAdding: .day, value: -offset, to: Calendar.current.startOfDay(for: Date()))!
                        return (day, (secondsByDay[DayKey.string(day)] ?? 0) / 60)
                    }
                    Chart(points, id: \.0) { point in
                        BarMark(x: .value("Day", point.0, unit: .day), y: .value("Minutes", point.1))
                            .foregroundStyle(Color.accentColor.gradient)
                        RuleMark(y: .value("Goal", model.profile.dailyMinutes))
                            .foregroundStyle(.secondary)
                            .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
                    }
                    .chartYAxisLabel("minutes")
                    .frame(height: 180)
                    .accessibilityLabel("Minutes studied per day over the last two weeks")
                }
                .surface()

                ActivityHeatmap(counts: (try? model.database.activityCountByDay()) ?? [:])

                ForEach(model.selectedTechnologies.filter { !model.library.courses(for: $0.id).isEmpty }) { tech in
                    VStack(alignment: .leading, spacing: Spacing.m) {
                        HStack(spacing: Spacing.s) {
                            TechIcon(technology: tech, size: 24)
                            Text(tech.name).font(.headline)
                            Spacer()
                            let byTech = (try? model.database.studySecondsByTechnology()[tech.id]) ?? 0
                            Text(String(localized: "\(byTech.studyTimeString) studied")).font(.callout).foregroundStyle(.secondary)
                        }
                        ForEach(model.library.courses(for: tech.id)) { course in
                            Text(course.title).font(.callout.weight(.medium)).foregroundStyle(.secondary)
                            SkillGrid(scores: MasteryCalculator.scores(for: course, library: model.library, progress: p))
                        }
                    }
                }

                DisclosureGroup("How mastery is calculated") {
                    VStack(alignment: .leading, spacing: Spacing.s) {
                        Text("Each skill is tagged on lessons, knowledge checks and exercises. Its score combines:")
                        Text("• lessons completed — 20%\n• knowledge checks whose latest answer is correct — 35%\n• exercises passed — 45%")
                        Text("Missing components are dropped and the weights renormalized. Levels: Introduced < 35% ≤ Practicing < 65% ≤ Proficient < 90% ≤ Mastered. A skill with no activity is “Not started”.")
                    }
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .padding(.top, Spacing.s)
                }
            }
            .padding(Spacing.xl)
        }
        .navigationTitle("Progress")
    }
}

private func pluralDays(_ n: Int) -> String { n == 1 ? String(localized: "1 day") : String(localized: "\(n) days") }

/// GitHub-style grid of activity for the last 18 weeks.
struct ActivityHeatmap: View {
    let counts: [String: Int]
    private let weeks = 18

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.m) {
            SectionHeader("Activity")
            let calendar = Calendar.current
            let today = calendar.startOfDay(for: Date())
            let weekday = calendar.component(.weekday, from: today) - 1
            // First cell = the week-start day (weeks - 1) weeks ago, so today lands in the last column.
            let start = calendar.date(byAdding: .day, value: -weekday - (weeks - 1) * 7, to: today)!
            HStack(alignment: .top, spacing: 3) {
                ForEach(0..<weeks, id: \.self) { week in
                    VStack(spacing: 3) {
                        ForEach(0..<7, id: \.self) { day in
                            let date = calendar.date(byAdding: .day, value: week * 7 + day, to: start)!
                            let count = counts[DayKey.string(date)] ?? 0
                            RoundedRectangle(cornerRadius: 2)
                                .fill(date > today ? Color.clear : count == 0 ? Color.secondary.opacity(0.12) : Color.accentColor.opacity(min(1, 0.25 + Double(count) * 0.15)))
                                .frame(width: 12, height: 12)
                                .help(count == 1 ? "\(date.formatted(date: .abbreviated, time: .omitted)): 1 activity" : "\(date.formatted(date: .abbreviated, time: .omitted)): \(count) activities")
                        }
                    }
                }
            }
            .accessibilityElement()
            .accessibilityLabel("Activity over the last \(weeks) weeks: \(counts.values.reduce(0, +)) recorded activities")
        }
        .surface()
    }
}
