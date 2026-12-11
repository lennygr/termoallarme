import ActivityKit
import SwiftUI
import WidgetKit

/// Configurazione della Live Activity "Monitoraggio calore".
struct HeatLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: HeatActivityAttributes.self) { context in
            LiveLockView(state: context.state)
                .activityBackgroundTint(context.state.level.activityTint)
                .activitySystemActionForegroundColor(.white)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) { IslandExpandedLeading(state: context.state) }
                DynamicIslandExpandedRegion(.center) { IslandExpandedCenter(state: context.state) }
                DynamicIslandExpandedRegion(.trailing) { IslandExpandedTrailing(state: context.state) }
                DynamicIslandExpandedRegion(.bottom) { IslandExpandedBottom(state: context.state) }
            } compactLeading: {
                IslandCompactLeading(state: context.state)
            } compactTrailing: {
                IslandCompactTrailing(state: context.state)
            } minimal: {
                IslandCompactLeading(state: context.state)
            }
        }
    }
}
