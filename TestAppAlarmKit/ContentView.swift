//
//  ContentView.swift
//  TestAppAlarmKit
//
//  Created by Boris Georgiev on 9.02.26.
//

import SwiftUI
import AlarmKit
import AppIntents

public struct SampleAlarmMetadata: AlarmMetadata {
    private let uuid: UUID
    public init(uuid: UUID) {
        self.uuid = uuid
    }
}

public struct AlarmStopIntent: LiveActivityIntent {
    public static var title: LocalizedStringResource = "Alarm Stop Intent"
    
    public init() {
    }
    
    public func perform() async throws -> some IntentResult {
        print("The Alarm Stop Intent works!")
        return .result()
    }
}

public typealias AlarmConfiguration = AlarmManager.AlarmConfiguration<SampleAlarmMetadata>

struct ContentView: View {
    
    private func requestAlarmPermissions() async {
        do {
            let authorizationState = try await AlarmManager.shared.requestAuthorization()
            print("Autorization state: \(authorizationState)")
        } catch {
            print("Failed to request authorization: \(error.localizedDescription)")
        }
    }
    
    private func createAlarm() async {
        await requestAlarmPermissions()
        
        let alarmTime: Date = .now.addingTimeInterval(60)
        print("Alarm will be set for: \(alarmTime)")
        
        let alarmId = UUID()
        let alarmMetadata = SampleAlarmMetadata(uuid: alarmId)
        
        let alertPresentation: AlarmPresentation.Alert = .init(title: "Alarm Title")
        
        let alarmConfiguration = AlarmConfiguration(schedule: .fixed(alarmTime),attributes: .init(presentation: .init(alert: alertPresentation), metadata: alarmMetadata, tintColor: .blue), stopIntent: AlarmStopIntent())
        
        do {
            _ = try await AlarmManager.shared.schedule(id: alarmId, configuration: alarmConfiguration)
            print("Successfully scheduled alarm!")
        } catch {
            print("Failed to schedule alarm: \(error.localizedDescription)")
        }
    }
    
    var body: some View {
        VStack {
            Image(systemName: "globe")
                .imageScale(.large)
                .foregroundStyle(.tint)
            Text("Hello, world!")
            Button(action: {
                Task {
                    await createAlarm()
                }
            }) {
                Text("Create alarm")
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(8)
            }
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
