import Foundation
import AVFoundation

class SoundManager {
    static let shared = SoundManager()
    var backgroundPlayer: AVAudioPlayer?
    var effectPlayer: AVAudioPlayer?
    
    init() {
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
        try? AVAudioSession.sharedInstance().setActive(true)
    }
    
    func playBackgroundMusic() {
        guard let url = Bundle.main.url(forResource: "bg_music", withExtension: "mp3") else { return }
        do {
            backgroundPlayer = try AVAudioPlayer(contentsOf: url)
            backgroundPlayer?.numberOfLoops = -1
            backgroundPlayer?.play()
        } catch {
            print("Error playing background music")
        }
    }
    
    func pauseBackgroundMusic() {
        backgroundPlayer?.pause()
    }
    
    func resumeBackgroundMusic() {
        backgroundPlayer?.play()
    }
    
    func playEffect(soundName: String) {
        guard let url = Bundle.main.url(forResource: soundName, withExtension: "mp3") else { return }
        do {
            effectPlayer = try AVAudioPlayer(contentsOf: url)
            effectPlayer?.play()
        } catch {
            print("Error playing effect: \(soundName)")
        }
    }
}
