//
//  CookingTimerView.swift
//  Cena3
//
//  Created by Sayaka Sasaki on 2025/11/21.
//

import SwiftUI
import AudioToolbox

struct CookingTimerView: View {
    let duration: Int // 秒
    @State private var timeRemaining: Int
    @State private var isRunning: Bool = false
    @State private var timer: Timer?
    var onStop: (() -> Void)? = nil
    
    init(duration: Int, onStop: (() -> Void)? = nil) {
        self.duration = duration
        self.onStop = onStop
        _timeRemaining = State(initialValue: duration)
    }
    
    var body: some View {
        VStack(spacing: 16) {
            Text("タイマー")
                .font(.headline)
            
            Text(formatTime(timeRemaining))
                .font(.system(size: 48, weight: .bold))
                .monospacedDigit()
            
            HStack(spacing: 20) {
                Button(action: {
                    if isRunning {
                        pauseTimer()
                    } else {
                        startTimer()
                    }
                }) {
                    Image(systemName: isRunning ? "pause.circle.fill" : "play.circle.fill")
                        .font(.system(size: 40))
                        .foregroundColor(.yellow)
                }
                
                Button(action: {
                    resetTimer()
                }) {
                    Image(systemName: "arrow.counterclockwise.circle.fill")
                        .font(.system(size: 40))
                        .foregroundColor(.gray)
                }
            }
        }
        .padding()
        .background(Color.yellow.opacity(0.1))
        .cornerRadius(16)
        .onDisappear {
            stopTimer()
        }
    }
    
    private func startTimer() {
        isRunning = true
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if timeRemaining > 0 {
                timeRemaining -= 1
            } else {
                timerFinished()
            }
        }
    }
    
    private func pauseTimer() {
        isRunning = false
        timer?.invalidate()
    }
    
    private func resetTimer() {
        isRunning = false
        timer?.invalidate()
        timeRemaining = duration
    }
    
    private func stopTimer() {
        isRunning = false
        timer?.invalidate()
        onStop?()
    }
    
    private func timerFinished() {
        isRunning = false
        timer?.invalidate()
        // 通知を送信（将来的に実装）
        // 音を鳴らす
        let systemSoundID: SystemSoundID = 1057
        AudioServicesPlaySystemSound(systemSoundID)
    }
    
    private func formatTime(_ seconds: Int) -> String {
        let minutes = seconds / 60
        let remainingSeconds = seconds % 60
        return String(format: "%02d:%02d", minutes, remainingSeconds)
    }
}

#Preview {
    CookingTimerView(duration: 300)
        .padding()
}

