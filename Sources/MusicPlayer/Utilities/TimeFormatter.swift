import Foundation

public struct TimeFormatter {
    
    public static func formatTime(_ timeInterval: TimeInterval) -> String {
        let totalSeconds = Int(timeInterval)
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        let seconds = totalSeconds % 60
        
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%d:%02d", minutes, seconds)
        }
    }
    
    public static func formatTimeDescriptive(_ timeInterval: TimeInterval) -> String {
        let totalSeconds = Int(timeInterval)
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        let seconds = totalSeconds % 60
        
        var components: [String] = []
        
        if hours > 0 {
            components.append("\(hours) hr")
        }
        
        if minutes > 0 {
            components.append("\(minutes) min")
        }
        
        if seconds > 0 || components.isEmpty {
            components.append("\(seconds) sec")
        }
        
        return components.joined(separator: " ")
    }
    
    public static func formatProgress(current: TimeInterval, total: TimeInterval) -> String {
        let currentFormatted = formatTime(current)
        let totalFormatted = formatTime(total)
        return "\(currentFormatted) / \(totalFormatted)"
    }
    
    public static func formatRemainingTime(current: TimeInterval, total: TimeInterval) -> String {
        let remaining = max(0, total - current)
        return "-\(formatTime(remaining))"
    }
}
