import Foundation
import os.log

// MARK: - Logger

/// A comprehensive logging system for FluidTransitions with file, line, and function tracking.
///
/// Usage:
/// ```swift
/// FTLogger.debug("View size changed", context: ["width": geometry.size.width, "height": geometry.size.height])
/// FTLogger.info("Transition started", context: ["id": transitionID])
/// FTLogger.warning("Matched geometry conflict detected")
/// FTLogger.error("Animation failed", error: error)
/// ```
public enum FTLogger {
    
    // MARK: - Log Level
    
    /// Log level for filtering messages
    public enum Level: Int, Comparable {
        case verbose = 0
        case debug = 1
        case info = 2
        case warning = 3
        case error = 4
        case none = 5
        
        public static func < (lhs: Level, rhs: Level) -> Bool {
            lhs.rawValue < rhs.rawValue
        }
        
        public var emoji: String {
            switch self {
            case .verbose: return "💬"
            case .debug: return "🔍"
            case .info: return "ℹ️"
            case .warning: return "⚠️"
            case .error: return "❌"
            case .none: return ""
            }
        }
        
        public var name: String {
            switch self {
            case .verbose: return "VERBOSE"
            case .debug: return "DEBUG"
            case .info: return "INFO"
            case .warning: return "WARNING"
            case .error: return "ERROR"
            case .none: return "NONE"
            }
        }
        
        public var osLogType: OSLogType {
            switch self {
            case .verbose: return .debug
            case .debug: return .debug
            case .info: return .info
            case .warning: return .default
            case .error: return .error
            case .none: return .default
            }
        }
    }
    
    // MARK: - Configuration
    
    /// Global log level. Only messages at or above this level will be logged.
    public static var logLevel: Level = .debug
    
    /// Whether to use emoji in log output
    public static var useEmoji: Bool = true
    
    /// Whether to include timestamps
    public static var includeTimestamp: Bool = true
    
    /// Whether to include file location (file:line)
    public static var includeFileLocation: Bool = true
    
    /// Whether to include function name
    public static var includeFunctionName: Bool = true
    
    /// Custom log handler for redirecting logs
    public static var customHandler: ((Level, String, String, Int, String, String, [String: Any]?) -> Void)?
    
    // MARK: - Logging Methods
    
    /// Log a verbose message
    public static func verbose(
        _ message: String,
        context: [String: Any]? = nil,
        file: String = #file,
        line: Int = #line,
        function: String = #function
    ) {
        log(level: .verbose, message: message, context: context, file: file, line: line, function: function)
    }
    
    /// Log a debug message
    public static func debug(
        _ message: String,
        context: [String: Any]? = nil,
        file: String = #file,
        line: Int = #line,
        function: String = #function
    ) {
        log(level: .debug, message: message, context: context, file: file, line: line, function: function)
    }
    
    /// Log an info message
    public static func info(
        _ message: String,
        context: [String: Any]? = nil,
        file: String = #file,
        line: Int = #line,
        function: String = #function
    ) {
        log(level: .info, message: message, context: context, file: file, line: line, function: function)
    }
    
    /// Log a warning message
    public static func warning(
        _ message: String,
        context: [String: Any]? = nil,
        file: String = #file,
        line: Int = #line,
        function: String = #function
    ) {
        log(level: .warning, message: message, context: context, file: file, line: line, function: function)
    }
    
    /// Log an error message
    public static func error(
        _ message: String,
        error: Error? = nil,
        context: [String: Any]? = nil,
        file: String = #file,
        line: Int = #line,
        function: String = #function
    ) {
        var fullContext = context ?? [:]
        if let error = error {
            fullContext["error"] = String(describing: error)
        }
        log(level: .error, message: message, context: fullContext, file: file, line: line, function: function)
    }
    
    // MARK: - Core Logging
    
    private static func log(
        level: Level,
        message: String,
        context: [String: Any]?,
        file: String,
        line: Int,
        function: String
    ) {
        guard level >= logLevel else { return }
        
        let fileName = (file as NSString).lastPathComponent
        let formattedMessage = formatMessage(
            level: level,
            message: message,
            context: context,
            file: fileName,
            line: line,
            function: function
        )
        
        // Custom handler
        if let handler = customHandler {
            handler(level, message, fileName, line, function, formattedMessage, context)
            return
        }
        
        // Default: print to console
        print(formattedMessage)
        
        // Also log to system if available
        #if canImport(OSLog)
        if #available(iOS 14.0, macOS 11.0, *) {
            let logger = os.Logger(subsystem: IdentifierConstants.loggerSubsystem, category: IdentifierConstants.loggerCategory)
            logger.log(level: level.osLogType, "\(formattedMessage)")
        }
        #endif
    }
    
    private static func formatMessage(
        level: Level,
        message: String,
        context: [String: Any]?,
        file: String,
        line: Int,
        function: String
    ) -> String {
        var components: [String] = []
        
        // Timestamp
        if includeTimestamp {
            let timestamp = DateFormatter.logTimestamp.string(from: Date())
            components.append(timestamp)
        }
        
        // Level
        let levelString = useEmoji ? "\(level.emoji) [\(level.name)]" : "[\(level.name)]"
        components.append(levelString)
        
        // Location
        if includeFileLocation {
            components.append("[\(file):\(line)]")
        }
        
        // Function
        if includeFunctionName {
            components.append("[\(function)]")
        }
        
        // Message
        components.append(message)
        
        // Context
        if let context = context, !context.isEmpty {
            let contextString = context.map { "\($0.key)=\($0.value)" }.joined(separator: ", ")
            components.append("{\(contextString)}")
        }
        
        return components.joined(separator: " ")
    }
}

// MARK: - DateFormatter Extension

private extension DateFormatter {
    static let logTimestamp: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm:ss.SSS"
        return formatter
    }()
}

// MARK: - Geometry Logging Helpers

public extension FTLogger {
    /// Log geometry information
    static func geometry(
        _ label: String,
        size: CGSize,
        frame: CGRect? = nil,
        safeArea: EdgeInsets? = nil,
        file: String = #file,
        line: Int = #line,
        function: String = #function
    ) {
        var context: [String: Any] = [
            "width": size.width,
            "height": size.height
        ]
        
        if let frame = frame {
            context["frame.origin.x"] = frame.origin.x
            context["frame.origin.y"] = frame.origin.y
            context["frame.size.width"] = frame.size.width
            context["frame.size.height"] = frame.size.height
        }
        
        if let safeArea = safeArea {
            context["safeArea.top"] = safeArea.top
            context["safeArea.bottom"] = safeArea.bottom
            context["safeArea.leading"] = safeArea.leading
            context["safeArea.trailing"] = safeArea.trailing
        }
        
        debug(label, context: context, file: file, line: line, function: function)
    }
    
    /// Log transition state
    static func transition(
        _ label: String,
        id: Any,
        isExpanded: Bool,
        isSource: Bool? = nil,
        file: String = #file,
        line: Int = #line,
        function: String = #function
    ) {
        var context: [String: Any] = [
            "id": String(describing: id),
            "isExpanded": isExpanded
        ]
        
        if let isSource = isSource {
            context["isSource"] = isSource
        }
        
        debug(label, context: context, file: file, line: line, function: function)
    }
    
    /// Log animation parameters
    static func animation(
        _ label: String,
        duration: Double,
        delay: Double? = nil,
        curve: String? = nil,
        file: String = #file,
        line: Int = #line,
        function: String = #function
    ) {
        var context: [String: Any] = [
            "duration": duration
        ]
        
        if let delay = delay {
            context["delay"] = delay
        }
        
        if let curve = curve {
            context["curve"] = curve
        }
        
        debug(label, context: context, file: file, line: line, function: function)
    }
}

// MARK: - Performance Logging

public extension FTLogger {
    /// Measure and log execution time of a block
    static func measure<T>(
        _ label: String,
        file: String = #file,
        line: Int = #line,
        function: String = #function,
        block: () throws -> T
    ) rethrows -> T {
        let start = CFAbsoluteTimeGetCurrent()
        defer {
            let elapsed = (CFAbsoluteTimeGetCurrent() - start) * 1000 // ms
            debug("\(label) took \(String(format: "%.2f", elapsed))ms", file: file, line: line, function: function)
        }
        return try block()
    }
    
    /// Async version of measure
    static func measure<T>(
        _ label: String,
        file: String = #file,
        line: Int = #line,
        function: String = #function,
        block: () async throws -> T
    ) async rethrows -> T {
        let start = CFAbsoluteTimeGetCurrent()
        defer {
            let elapsed = (CFAbsoluteTimeGetCurrent() - start) * 1000 // ms
            debug("\(label) took \(String(format: "%.2f", elapsed))ms", file: file, line: line, function: function)
        }
        return try await block()
    }
}

// MARK: - Scoped Logger

/// A scoped logger for tracking operations
public struct ScopedLogger {
    let label: String
    let file: String
    let line: Int
    let function: String
    let startTime: CFAbsoluteTime
    
    public init(
        _ label: String,
        file: String = #file,
        line: Int = #line,
        function: String = #function
    ) {
        self.label = label
        self.file = file
        self.line = line
        self.function = function
        self.startTime = CFAbsoluteTimeGetCurrent()
        
        FTLogger.debug("➡️ Start: \(label)", file: file, line: line, function: function)
    }
    
    public func end(context: [String: Any]? = nil) {
        let elapsed = (CFAbsoluteTimeGetCurrent() - startTime) * 1000 // ms
        var fullContext = context ?? [:]
        fullContext["elapsed_ms"] = String(format: "%.2f", elapsed)
        
        FTLogger.debug("⬅️ End: \(label)", context: fullContext, file: file, line: line, function: function)
    }
}

// MARK: - ViewGeometry Logging Extension

import SwiftUI

public extension ViewGeometry {
    /// Log this geometry with a label
    func log(_ label: String, file: String = #file, line: Int = #line, function: String = #function) {
        FTLogger.geometry(
            label,
            size: size,
            frame: frame,
            safeArea: safeAreaInsets,
            file: file,
            line: line,
            function: function
        )
    }
}

