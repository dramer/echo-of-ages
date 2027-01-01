// NotificationManager.swift
// EchoOfAges
//
// Manages local push notifications that remind players to return
// after 3 days of inactivity. Notifications forward automatically
// to Apple Watch via the iOS companion relationship — no Watch app needed.

import SwiftUI
import UserNotifications

@Observable
final class NotificationManager {

    // MARK: - State

    var isEnabled: Bool = false
    var isAuthorized: Bool = false
    var showDeniedAlert: Bool = false

    // MARK: - Init

    init() {
        isEnabled = UserDefaults.standard.bool(forKey: "EOA_notificationsEnabled")
        checkAuthorizationStatus()
    }

    // MARK: - Permission

    /// Called when the user toggles the switch ON. Requests permission if needed,
    /// then enables and schedules. Surfaces an alert if the user has denied permission.
    func requestPermissionAndEnable() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                switch settings.authorizationStatus {
                case .authorized, .provisional:
                    self.isAuthorized = true
                    self.enable()
                case .notDetermined:
                    UNUserNotificationCenter.current()
                        .requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
                            DispatchQueue.main.async {
                                self.isAuthorized = granted
                                if granted {
                                    self.enable()
                                } else {
                                    self.isEnabled = false
                                    self.showDeniedAlert = true
                                }
                            }
                        }
                default:
                    // Denied or restricted — point user to iOS Settings
                    self.isEnabled = false
                    self.showDeniedAlert = true
                }
            }
        }
    }

    /// Reads current iOS authorization state without prompting.
    func checkAuthorizationStatus() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                self.isAuthorized = settings.authorizationStatus == .authorized
                    || settings.authorizationStatus == .provisional
                // If user revoked permission in iOS Settings, keep isEnabled flag
                // but nothing will fire — the toggle will appear greyed.
            }
        }
    }

    // MARK: - Scheduling

    /// Cancels any pending reminder and schedules a new one 3 days from now.
    /// Call this every time the app comes to the foreground.
    func reschedule(playerName: String? = nil) {
        guard isEnabled && isAuthorized else { return }

        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: ["EOA_engagement"])

        let name = playerName ?? UserDefaults.standard.string(forKey: "EOA_playerName") ?? "archaeologist"

        // Rotate through messages so repeated notifications feel fresh
        let count = UserDefaults.standard.integer(forKey: "EOA_notifRotation")
        let messages: [(title: String, body: String)] = [
            // Egyptian
            (
                "𓂀 Your Tablets Await",
                "The ancient inscriptions are calling, \(name). Return to the dig."
            ),
            // Norse
            (
                "ᚱ The Runes Grow Cold",
                "The runestones have been silent for three days, \(name). The Futhark calls you back."
            ),
            // Sumerian
            (
                "𒀭 A Scribe Left Unfinished",
                "The clay hardens and the symbols wait, \(name). Return before the record is lost."
            ),
            // Maya
            (
                "🌿 The Wheel Turns Without You",
                "The calendar moves on, \(name). Step back into the cycle — your glyph is overdue."
            ),
            // Celtic
            (
                "ᚁ The Ogham Speaks",
                "The standing stones murmur in the mist, \(name). The Druids await your return."
            ),
            // Chinese
            (
                "☰ The Trigrams Shift",
                "Three days have passed, \(name). The celestial order is incomplete — the board needs you."
            ),
            // General mystery
            (
                "𓏏 Unfinished Inscriptions",
                "Somewhere across six civilizations a cipher remains unsolved, \(name). The answer is near."
            ),
            // Tree of Life hint
            (
                "🌳 The Tree Waits to Bloom",
                "You are closer than you think, \(name). Return and the next key may reveal itself."
            ),
        ]
        UserDefaults.standard.set((count + 1) % messages.count, forKey: "EOA_notifRotation")

        let msg = messages[count]
        let content = UNMutableNotificationContent()
        content.title = msg.title
        content.body  = msg.body
        content.sound = .default

        // 3 days = 259200 seconds
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 259_200, repeats: false)
        let request = UNNotificationRequest(identifier: "EOA_engagement",
                                            content: content,
                                            trigger: trigger)
        center.add(request)
    }

    // MARK: - Enable / Disable

    private func enable() {
        isEnabled = true
        UserDefaults.standard.set(true, forKey: "EOA_notificationsEnabled")
        reschedule()
    }

    func disable() {
        isEnabled = false
        UserDefaults.standard.set(false, forKey: "EOA_notificationsEnabled")
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: ["EOA_engagement"])
    }
}
