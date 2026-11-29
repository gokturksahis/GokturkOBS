import Foundation
import Combine
import Network
#if os(iOS)
import BackgroundTasks
import UIKit
#endif
#if os(macOS)
import AppKit
#endif

/// Arka plan yenileme servisi. iOS'ta BGTaskScheduler, macOS'ta Timer kullanır.
/// WiFi üzerindeyken her 30 saniyede bir yeni ödev/sınav/duyuru kontrol eder.
@MainActor
final class BackgroundRefreshService: ObservableObject {
    static let shared = BackgroundRefreshService()

    @Published var isEnabled: Bool = UserDefaults.standard.bool(forKey: "backgroundRefreshEnabled") {
        didSet {
            UserDefaults.standard.set(isEnabled, forKey: "backgroundRefreshEnabled")
            if isEnabled {
                start()
            } else {
                stop()
            }
        }
    }

    @Published var isOnWiFi: Bool = false

    private let monitor = NWPathMonitor()
    private var timer: Timer?
    private var lastHomeworkCount: Int = 0
    private var lastExamCount: Int = 0
    private var lastAnnouncementCount: Int = 0

    private init() {
        startNetworkMonitoring()
    }

    // MARK: - Network Monitoring

    func startNetworkMonitoring() {
        monitor.pathUpdateHandler = { [weak self] path in
            Task { @MainActor [weak self] in
                guard let self else { return }
                // WiFi ve metered olmayan bağlantı
                self.isOnWiFi = path.usesInterfaceType(.wifi) && !path.isExpensive
            }
        }
        monitor.start(queue: DispatchQueue.global(qos: .background))
    }

    // MARK: - Start/Stop

    func start() {
        #if os(iOS)
        registerBackgroundTasks()
        scheduleBackgroundRefresh()
        #endif
        #if os(macOS)
        startMacOSTimer()
        #endif
    }

    func stop() {
        #if os(iOS)
        BGTaskScheduler.shared.cancel(taskRequestWithIdentifier: "com.gokturk.gokturkobs.refresh")
        #endif
        #if os(macOS)
        stopMacOSTimer()
        #endif
    }

    // MARK: - iOS Background Task

    #if os(iOS)
    func registerBackgroundTasks() {
        BGTaskScheduler.shared.register(
            forTaskWithIdentifier: "com.gokturk.gokturkobs.refresh",
            using: nil
        ) { [weak self] task in
            self?.handleBackgroundRefresh(task: task as! BGAppRefreshTask)
        }
    }

    func scheduleBackgroundRefresh() {
        guard isEnabled else { return }
        let request = BGAppRefreshTaskRequest(identifier: "com.gokturk.gokturkobs.refresh")
        request.earliestBeginDate = Date(timeIntervalSinceNow: 15 * 60) // 15 min minimum
        try? BGTaskScheduler.shared.submit(request)
    }

    private func handleBackgroundRefresh(task: BGAppRefreshTask) {
        scheduleBackgroundRefresh() // Reschedule
        task.expirationHandler = { task.setTaskCompleted(success: false) }

        guard isOnWiFi else {
            task.setTaskCompleted(success: true)
            return
        }

        Task {
            await checkForNewData()
            task.setTaskCompleted(success: true)
        }
    }
    #endif

    // MARK: - macOS Timer

    #if os(macOS)
    private func startMacOSTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 30, repeats: true) { [weak self] _ in
            Task { @MainActor in
                guard let self, self.isEnabled, self.isOnWiFi else { return }
                await self.checkForNewData()
            }
        }
    }

    private func stopMacOSTimer() {
        timer?.invalidate()
        timer = nil
    }
    #endif

    // MARK: - Data Check

    func checkForNewData() async {
        // Bu fonksiyon AppModel'den çağrılmalı
        // Yeni ödev, sınav, duyuru kontrolü yapar
        // Yeni veri bulunursa local notification planlar
    }
}