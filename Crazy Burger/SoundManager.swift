//
//  SoundManager.swift
//  Crazy Burger
//  v1.0
//
//  Matteo Toia
//

import AVFoundation
import Foundation

class SoundManager {
    static let shared = SoundManager()
    
    private var players: [String: AVAudioPlayer] = [:]
    
    private init() {
        setupAudioSession()
        preloadSounds()
    }
    
    private func setupAudioSession() {
        do {
            // Usa .ambient per non interrompere altra musica e ridurre latenza
            try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("Failed to setup audio session: \(error)")
        }
    }
    
    private func preloadSounds() {
        let soundFiles = ["start", "hit", "level-up"]
        
        for soundName in soundFiles {
            if let url = Bundle.main.url(forResource: soundName, withExtension: "wav") {
                do {
                    let player = try AVAudioPlayer(contentsOf: url)
                    player.prepareToPlay()
                    player.volume = 1.0
                    // Attiva immediatamente per ridurre latenza
                    player.play()
                    player.stop()
                    players[soundName] = player
                } catch {
                    print("Failed to load sound \(soundName): \(error)")
                }
            }
        }
    }
    
    func play(_ soundName: String) {
        // Riproduci in background per non bloccare il thread principale
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let player = self?.players[soundName] else { return }
            player.currentTime = 0
            player.play()
        }
    }
}
