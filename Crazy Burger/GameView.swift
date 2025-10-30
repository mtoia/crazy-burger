//
//  GameView.swift
//  Crazy Burger
//  v1.0
//
//  Matteo Toia
//


import SwiftUI

struct GameView: View {
    @Binding var showGame: Bool
    @Binding var highScore: Int
    @StateObject private var viewModel: GameViewModel
    @State private var flashYellow = false
    
    init(showGame: Binding<Bool>, highScore: Binding<Int>) {
        self._showGame = showGame
        self._highScore = highScore
        
        let screenSize = UIScreen.main.bounds.size
        _viewModel = StateObject(wrappedValue: GameViewModel(screenSize: screenSize))
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Background - lampeggia giallo quando si perde una vita
                if viewModel.gameState == .hitFlash && flashYellow {
                    Color.yellow
                        .ignoresSafeArea()
                } else {
                    LinearGradient(
                        colors: [Color(red: 0.2, green: 0.3, blue: 0.5), Color(red: 0.1, green: 0.1, blue: 0.2)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .ignoresSafeArea()
                }
                
                // Game content
                ZStack {
                    // Platforms
                    ForEach(viewModel.platforms.indices, id: \.self) { index in
                        PlatformView(platform: viewModel.platforms[index], screenWidth: geometry.size.width)
                    }
                    
                    // Scale
                    ForEach(viewModel.ladders) { ladder in
                        LadderView(
                            ladder: ladder,
                            platforms: viewModel.platforms,
                            screenHeight: geometry.size.height
                        )
                    }
                    
                    // Ingredienti
                    ForEach(viewModel.ingredients) { ingredient in
                        IngredientView(ingredient: ingredient)
                    }
                    
                    // Nemici
                    ForEach(viewModel.enemies) { enemy in
                        EnemyView(enemy: enemy)
                    }
                    
                    // Player
                    PlayerView(
                        player: viewModel.player
                    )
                }
                
                // HUD
                VStack {
                    HUDView(
                        score: viewModel.score,
                        lives: viewModel.lives,
                        level: viewModel.level,
                        onPause: {
                            viewModel.pauseGame()
                        },
                        onQuit: {
                            viewModel.stopGame()
                            showGame = false
                            if viewModel.score > highScore {
                                highScore = viewModel.score
                            }
                        }
                    )
                    
                    Spacer()
                }
                
                // Game Over Overlay
                if viewModel.gameState == .gameOver {
                    GameOverView(
                        score: viewModel.score,
                        highScore: max(viewModel.score, highScore),
                        onRestart: {
                            viewModel.restartGame()
                        },
                        onMenu: {
                            viewModel.stopGame()
                            showGame = false
                            if viewModel.score > highScore {
                                highScore = viewModel.score
                            }
                        }
                    )
                }
                
                // Level Complete Overlay
                if viewModel.gameState == .levelComplete {
                    LevelCompleteView(level: viewModel.level)
                }
                
                // Pause Overlay
                if viewModel.gameState == .paused {
                    PauseView(
                        onResume: {
                            viewModel.resumeGame()
                        },
                        onRestart: {
                            viewModel.restartGame()
                        },
                        onMenu: {
                            viewModel.stopGame()
                            showGame = false
                            if viewModel.score > highScore {
                                highScore = viewModel.score
                            }
                        }
                    )
                }
            }
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onEnded { value in
                        handleTouch(at: value.location, startLocation: value.startLocation)
                    }
            )
            .onAppear {
                viewModel.startGame()
            }
            .onDisappear {
                viewModel.stopGame()
            }
            .onChange(of: viewModel.gameState) { oldValue, newValue in
                if newValue == .hitFlash {
                    startFlashEffect()
                }
            }
        }
    }
    
    // Effetto lampeggio giallo (3 cicli)
    private func startFlashEffect() {
        flashYellow = false
        
        // Primo lampeggio
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            flashYellow = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            flashYellow = false
        }
        
        // Secondo lampeggio
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            flashYellow = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) {
            flashYellow = false
        }
        
        // Terzo lampeggio
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
            flashYellow = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.85) {
            flashYellow = false
        }
    }
    
    // MOVIMENTO: Tap destra/sinistra + Swipe verticale
    private func handleTouch(at location: CGPoint, startLocation: CGPoint) {
        let deltaX = abs(location.x - startLocation.x)
        let deltaY = abs(location.y - startLocation.y)
        
        // Valuta se è SWIPE VERTICALE o TAP ORIZZONTALE
        
        // SWIPE VERTICALE: Movimento Y significativo e maggiore di X
        if deltaY > 60 && deltaY > deltaX {
            if location.y > startLocation.y {
                // Swipe verso BASSO
                viewModel.movePlayerDown()
            } else {
                // Swipe verso ALTO
                viewModel.movePlayerUp()
            }
        }
        // TAP ORIZZONTALE: Movimento minimo o X prevalente
        else {
            // Direzione basata sulla posizione del tap rispetto al cuoco
            let currentPlayerX = viewModel.player.position.x
            let direction: CGFloat = startLocation.x > currentPlayerX ? 1.0 : -1.0
            
            // Muove di una sola colonna
            viewModel.movePlayer(to: direction)
        }
    }
}

// MARK: - Scale
struct LadderView: View {
    let ladder: Ladder
    let platforms: [Platform]
    let screenHeight: CGFloat
    
    var body: some View {
        let fromY = ladder.fromLevel == -1 ?
            (platforms.first?.yPosition ?? 0) + 50 :
            platforms[ladder.fromLevel].yPosition
        
        let toY = platforms[ladder.toLevel].yPosition
        let ladderHeight = fromY - toY
        
        VStack {
            Spacer()
                // Abbassamento della scala di 15 punti per allinearla alle piattaforme
                .frame(height: toY + 15)
            
            HStack {
                Spacer()
                    .frame(width: ladder.xPosition - 20)
                
                // Scala visuale
                ZStack {
                    // Montanti laterali
                    HStack(spacing: 28) {
                        Rectangle()
                            .fill(Color.orange.opacity(0.8))
                            .frame(width: 4, height: ladderHeight)
                        
                        Rectangle()
                            .fill(Color.orange.opacity(0.8))
                            .frame(width: 4, height: ladderHeight)
                    }
                    
                    // Pioli orizzontali
                    VStack(spacing: 15) {
                        ForEach(0..<Int(ladderHeight / 20), id: \.self) { _ in
                            Rectangle()
                                .fill(Color.orange.opacity(0.6))
                                .frame(width: 34, height: 3)
                        }
                    }
                }
                .frame(width: 40, height: ladderHeight)
                
                Spacer()
            }
            
            Spacer()
        }
    }
}

// MARK: - Platform View
struct PlatformView: View {
    let platform: Platform
    let screenWidth: CGFloat
    
    var body: some View {
        VStack {
            Spacer()
                // Abbassamento della piattaforma di 15 punti per creare l'effetto scaffale
                // (20 punti di offset - 5 punti dell'originale per eliminare il gap)
                .frame(height: platform.yPosition + 15)
            
            Rectangle()
                .fill(Color.brown)
                .frame(width: screenWidth, height: 10)
                .overlay(
                    Rectangle()
                        .fill(Color.orange.opacity(0.3))
                        .frame(height: 5)
                    , alignment: .top
                )
            
            Spacer()
        }
    }
}

// MARK: - Ingredient View
struct IngredientView: View {
    let ingredient: Ingredient
    
    var body: some View {
        VStack {
            Spacer()
                .frame(height: ingredient.position.y - 25)
            
            HStack {
                Spacer()
                    .frame(width: ingredient.position.x - 25)
                
                Text(ingredient.type.emoji)
                    .font(.system(size: 40))
                    .shadow(color: .black.opacity(0.3), radius: 2, x: 0, y: 2)
                    .opacity(ingredient.hasFallen ? 0.8 : 1.0)
                
                Spacer()
            }
            
            Spacer()
        }
        .animation(.linear(duration: 0.1), value: ingredient.position)
    }
}

// MARK: - Enemy View
struct EnemyView: View {
    let enemy: Enemy
    @State private var glowAnimation = false
    
    var body: some View {
        ZStack {
            // Luccichio quando sta per fare un'azione speciale
            if enemy.isGlowing {
                Circle()
                    .fill(Color.yellow)
                    .frame(width: 50, height: 50)
                    .opacity(glowAnimation ? 0.8 : 0.3)
                    .scaleEffect(glowAnimation ? 1.3 : 1.0)
                    .position(x: enemy.position.x, y: enemy.position.y)
                    .onAppear {
                        withAnimation(.easeInOut(duration: 0.3).repeatForever(autoreverses: true)) {
                            glowAnimation = true
                        }
                    }
            }
            
            // Indicatore di pausa
            if enemy.isPaused {
                Text("💤")
                    .font(.system(size: 20))
                    .position(x: enemy.position.x, y: enemy.position.y - 30)
                    .opacity(glowAnimation ? 0.3 : 0.7)
                    .onAppear {
                        withAnimation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true)) {
                            glowAnimation = true
                        }
                    }
            }
            
            Text(enemy.type.emoji)
                .font(.system(size: 35))
                .shadow(color: enemy.isGlowing ? .yellow : (enemy.isPaused ? .blue : .red.opacity(0.5)),
                       radius: enemy.isGlowing ? 5 : 3,
                       x: 0, y: 0)
                .scaleEffect(x: enemy.direction > 0 ? 1 : -1, y: 1)
                .opacity(enemy.isPaused ? 0.5 : 1.0)  // Più trasparente quando in pausa
                .position(x: enemy.position.x, y: enemy.position.y)
                .animation(.linear(duration: 0.2), value: enemy.position)  // Animazione più rapida per step
        }
    }
}

// MARK: - Player View
struct PlayerView: View {
    let player: Player
    
    var body: some View {
        VStack {
            Spacer()
                .frame(height: player.position.y - 20)
            
            HStack {
                Spacer()
                    .frame(width: player.position.x - 20)
                
                Text("👨‍🍳")
                    .font(.system(size: 35))
                    .shadow(color: .black.opacity(0.3),
                           radius: 2,
                           x: 0, y: 2)
                
                Spacer()
            }
            
            Spacer()
        }
    }
}

// MARK: - HUD View
struct HUDView: View {
    let score: Int
    let lives: Int
    let level: Int
    let onPause: () -> Void
    let onQuit: () -> Void
    
    var body: some View {
        HStack {
            HStack(spacing: 4) {
                ForEach(0..<lives, id: \.self) { _ in
                    Text("❤️")
                        .font(.system(size: 20))
                }
                ForEach(0..<(3-lives), id: \.self) { _ in
                    Text("🖤")
                        .font(.system(size: 20))
                }
            }
            
            Spacer()
            
            VStack(spacing: 2) {
                Text("LIVELLO \(level)")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(.yellow)
                
                Text("\(score)")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
            }
            
            Spacer()
            
            HStack(spacing: 10) {
                Button(action: onPause) {
                    Image(systemName: "pause.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.white)
                        .frame(width: 35, height: 35)
                        .background(Circle().fill(Color.blue))
                }
                
                Button(action: onQuit) {
                    Image(systemName: "xmark")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 35, height: 35)
                        .background(Circle().fill(Color.red))
                }
            }
        }
        .padding()
        .background(
            Rectangle()
                .fill(Color.black.opacity(0.3))
                .ignoresSafeArea(edges: .top)
        )
    }
}

// MARK: - Game Over View
struct GameOverView: View {
    let score: Int
    let highScore: Int
    let onRestart: () -> Void
    let onMenu: () -> Void
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.8)
                .ignoresSafeArea()
            
            VStack(spacing: 30) {
                Text("GAME OVER")
                    .font(.system(size: 48, weight: .black, design: .rounded))
                    .foregroundColor(.red)
                
                VStack(spacing: 15) {
                    HStack {
                        Text("PUNTEGGIO:")
                            .font(.system(size: 20, weight: .bold))
                        Spacer()
                        Text("\(score)")
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                    }
                    
                    Divider()
                        .background(Color.white)
                    
                    HStack {
                        Text("RECORD:")
                            .font(.system(size: 20, weight: .bold))
                        Spacer()
                        Text("\(highScore)")
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                            .foregroundColor(.yellow)
                    }
                }
                .foregroundColor(.white)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 15)
                        .fill(Color.black.opacity(0.5))
                )
                .padding(.horizontal, 40)
                
                VStack(spacing: 15) {
                    Button(action: onRestart) {
                        Text("RIGIOCA")
                            .font(.system(size: 22, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .frame(width: 200, height: 50)
                            .background(
                                RoundedRectangle(cornerRadius: 25)
                                    .fill(Color.green)
                            )
                    }
                    
                    Button(action: onMenu) {
                        Text("MENU")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .frame(width: 200, height: 50)
                            .background(
                                RoundedRectangle(cornerRadius: 25)
                                    .fill(Color.gray)
                            )
                    }
                }
            }
        }
    }
}

// MARK: - Level Complete View
struct LevelCompleteView: View {
    let level: Int
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.6)
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                Text("🎉")
                    .font(.system(size: 80))
                
                Text("LIVELLO \(level)")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                Text("COMPLETATO!")
                    .font(.system(size: 40, weight: .black, design: .rounded))
                    .foregroundColor(.yellow)
            }
        }
    }
}

// MARK: - Pause View
struct PauseView: View {
    let onResume: () -> Void
    let onRestart: () -> Void
    let onMenu: () -> Void
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.8)
                .ignoresSafeArea()
            
            VStack(spacing: 30) {
                Text("PAUSA")
                    .font(.system(size: 48, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                
                VStack(spacing: 15) {
                    Button(action: onResume) {
                        HStack {
                            Image(systemName: "play.fill")
                            Text("RIPRENDI")
                        }
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .frame(width: 220, height: 50)
                        .background(
                            RoundedRectangle(cornerRadius: 25)
                                .fill(Color.green)
                        )
                    }
                    
                    Button(action: onRestart) {
                        HStack {
                            Image(systemName: "arrow.clockwise")
                            Text("RICOMINCIA")
                        }
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .frame(width: 220, height: 50)
                        .background(
                            RoundedRectangle(cornerRadius: 25)
                                .fill(Color.blue)
                        )
                    }
                    
                    Button(action: onMenu) {
                        HStack {
                            Image(systemName: "house.fill")
                            Text("MENU")
                        }
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .frame(width: 220, height: 50)
                        .background(
                            RoundedRectangle(cornerRadius: 25)
                                .fill(Color.gray)
                        )
                    }
                }
            }
        }
    }
}

#Preview {
    GameView(showGame: .constant(true), highScore: .constant(0))
}
