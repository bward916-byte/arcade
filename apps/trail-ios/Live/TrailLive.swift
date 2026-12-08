import ActivityKit
import WidgetKit
import SwiftUI

// The lock screen (and Dynamic Island) status while a track is recording: miles and time.
@main
struct TrailLiveBundle: WidgetBundle {
    var body: some Widget { TrailLiveActivity() }
}

struct TrailLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: TrailActivity.self) { context in
            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Circle().fill(context.state.paused ? Color.orange : Color.red).frame(width: 9, height: 9)
                        Text(context.state.paused ? "PAUSED" : "RECORDING").font(.caption2.weight(.heavy))
                            .foregroundColor(context.state.paused ? .orange : .red)
                    }
                    Text("Trail").font(.headline).foregroundColor(.white)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 1) {
                    Text(String(format: "%.2f mi", context.state.miles)).font(.title2.weight(.bold)).monospacedDigit().foregroundColor(.white)
                    RecordedTime(state: context.state).font(.subheadline).foregroundColor(.white.opacity(0.75))
                }
            }
            .padding(16)
            .activityBackgroundTint(Color.black.opacity(0.78))
            .activitySystemActionForegroundColor(.white)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Label("Trail", systemImage: "record.circle").foregroundColor(.red)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text(String(format: "%.2f mi", context.state.miles)).monospacedDigit()
                }
                DynamicIslandExpandedRegion(.bottom) {
                    RecordedTime(state: context.state)
                }
            } compactLeading: {
                Image(systemName: "record.circle").foregroundColor(.red)
            } compactTrailing: {
                Text(String(format: "%.1f mi", context.state.miles)).monospacedDigit()
            } minimal: {
                Image(systemName: "record.circle").foregroundColor(.red)
            }
        }
    }
}

// The recorded time. While recording it counts by itself; while paused it stands still.
struct RecordedTime: View {
    let state: TrailActivity.ContentState
    var body: some View {
        if state.paused {
            Text(state.clock).monospacedDigit()
        } else {
            Text(timerInterval: state.started...Date.distantFuture, countsDown: false)
                .monospacedDigit().multilineTextAlignment(.trailing).frame(maxWidth: 96, alignment: .trailing)
        }
    }
}
