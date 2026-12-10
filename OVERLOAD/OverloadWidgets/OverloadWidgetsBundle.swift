import WidgetKit
import SwiftUI

@main
struct OverloadWidgetsBundle: WidgetBundle {
    var body: some Widget {
        TodayWidget()
        NextWorkoutWidget()
        WeekWidget()
        RecordsWidget()
        ConsistencyWidget()
        BodyweightWidget()
        ChallengeWidget()
        WorkoutLiveActivity()
    }
}
