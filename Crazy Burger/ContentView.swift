//
//  ContentView.swift
//  Crazy Burger
//  v1.0
//
//  Matteo Toia
//


import SwiftUI

struct ContentView: View {
    @State private var showGame = false
    @State private var showInfo = false
    @State private var showInstructions = false
    @State private var highScore = UserDefaults.standard.integer(forKey: "highScore")
    
    var body: some View {
        ZStack {
            // Sfondo
            LinearGradient(
                colors: [Color(red: 1.0, green: 0.8, blue: 0.4), Color(red: 1.0, green: 0.6, blue: 0.2)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            if showGame {
                GameView(showGame: $showGame, highScore: $highScore)
                    .transition(.opacity)
            } else {
                menuView
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: showGame)
        .sheet(isPresented: $showInfo) {
            InfoView()
        }
        .sheet(isPresented: $showInstructions) {
            InstructionsView()
        }
    }
    
    var menuView: some View {
        VStack(spacing: 30) {
            Spacer()
            
            // Titolo
            VStack(spacing: 10) {
                Text("🍔")
                    .font(.system(size: 80))
                
                Text("CRAZY BURGER")
                    .font(.system(size: 48, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(0.3), radius: 5, x: 0, y: 3)
                    .multilineTextAlignment(.center)
                    .lineLimit(nil)
                    .minimumScaleFactor(0.5)
                    .padding(.horizontal, 20)
            }
            
            Spacer()
            
            // High Score
            VStack(spacing: 8) {
                Text("RECORD")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white.opacity(0.8))
                
                Text("\(highScore)")
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 15)
                    .fill(Color.black.opacity(0.3))
            )
            
            // Play Button
            Button(action: {
                SoundManager.shared.play("start")
                showGame = true
            }) {
                Text("GIOCA")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .frame(width: 200, height: 60)
                    .background(
                        RoundedRectangle(cornerRadius: 30)
                            .fill(Color.red)
                            .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 4)
                    )
            }
            
            // Instruzioni
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("👈👉")
                        .font(.system(size: 24))
                    Text("Tocca i lati per muoverti")
                        .font(.system(size: 14, weight: .medium))
                }
                HStack {
                    Text("👆👇")
                        .font(.system(size: 24))
                    Text("Swipe per salire / scendere")
                        .font(.system(size: 14, weight: .medium))
                }
                HStack {
                    Text("🍔")
                        .font(.system(size: 24))
                    Text("Fai cadere gli ingredienti")
                        .font(.system(size: 14, weight: .medium))
                }
                HStack {
                    Text("🥒")
                        .font(.system(size: 24))
                    Text("Evita i nemici!")
                        .font(.system(size: 14, weight: .medium))
                }
                
                // Link alle istruzioni complete
                Button(action: {
                    showInstructions = true
                }) {
                    Text("📖 Clicca per le istruzioni complete")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.yellow)
                        .underline()
                        .padding(.top, 8)
                }
            }
            .foregroundColor(.white)
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 15)
                    .fill(Color.black.opacity(0.2))
            )
            
            Spacer()
            
            // Credits
            Button(action: {
                showInfo = true
            }) {
                Text("developed by zteo")
                    .font(.system(size: 14, weight: .regular, design: .serif))
                    .italic()
                    .foregroundColor(.white.opacity(0.7))
            }
            .padding(.bottom, 20)
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
