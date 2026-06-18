import SwiftUI

// Accent color for each tool category
func toolCategoryColor(_ category: String) -> Color {
    switch category {
    case "Pressure Calibrators":         return .blue
    case "Pressure & Vacuum Hand Pumps": return .teal
    case "Loop Calibrators":             return .cyan
    case "Multimeters":                  return .indigo
    case "HART Communicators":           return .purple
    case "Insulation Testers":           return .orange
    case "Temperature Calibrators":      return .red
    default:                             return .blue
    }
}

// SF Symbol + accent color for each troubleshooting device type
func troubleshootDeviceStyle(_ deviceType: String) -> (icon: String, color: Color) {
    switch deviceType {
    case "Pressure Transmitter":        return ("gauge",              .blue)
    case "Temperature Sensor (RTD / TC)": return ("thermometer.medium", .red)
    case "4-20 mA Loop":                return ("waveform.path",      .cyan)
    case "Control Valve":               return ("dial.medium",         .purple)
    case "VFD / Motor Drive":           return ("bolt.circle",         .orange)
    case "Valtek Beta Positioner":      return ("arrow.up.and.down",   .purple)
    case "REXA XPAC Series 3":          return ("bolt",                .orange)
    case "Fisher 3582 Positioner":      return ("arrow.up.and.down",   .teal)
    case "BECK Drive 11-480 Actuator":  return ("gearshape",           .green)
    case "Mercoid Pressure Switch":       return ("switch.2",              .blue)
    case "Magnetrol Float Level Switch":  return ("water.waves",           .teal)
    case "Ground Fault Monitor":          return ("exclamationmark.shield", .yellow)
    case "Bentley Nevada Proximitor":     return ("waveform.path.ecg",     .cyan)
    case "Bentley Nevada Proximity Probe": return ("waveform.path.ecg",   .cyan)
    default:                              return ("questionmark.circle",   .secondary)
    }
}

// SF Symbol + accent color for each glossary category
func glossaryCategoryStyle(_ category: String) -> (icon: String, color: Color) {
    switch category {
    case "Controllers & Systems":   return ("cpu",                                  .blue)
    case "Control Theory":          return ("waveform.path.ecg",                    .purple)
    case "Drives & Motors":         return ("bolt.circle",                          .orange)
    case "Communication Protocols": return ("antenna.radiowaves.left.and.right",    .cyan)
    case "Field Instruments":       return ("gauge",                                .teal)
    case "Wiring & Installation":   return ("cable.connector",                      .green)
    case "I/O & Hardware":          return ("square.grid.2x2",                      .indigo)
    case "Safety Systems":          return ("shield.checkered",                     .red)
    default:                        return ("questionmark.circle",                  .secondary)
    }
}
