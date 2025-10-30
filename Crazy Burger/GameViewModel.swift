//
//  GameViewModel.swift
//  Crazy Burger
//  v1.0
//
//  Matteo Toia
//

import Foundation
import SwiftUI
import Combine

class GameViewModel: ObservableObject {
    @Published var player: Player
    @Published var platforms: [Platform] = []
    @Published var ingredients: [Ingredient] = []
    @Published var enemies: [Enemy] = []
    @Published var ladders: [Ladder] = []
    @Published var score: Int = 0
    @Published var lives: Int = 3
    @Published var level: Int = 1
    @Published var gameState: GameState = .playing
    @Published var completedBurgers: Int = 0
    
    private var timer: Timer?
    private var enemyTimer: Timer?
    private var enemyActionTimer: Timer?
    var screenSize: CGSize
    private let platformHeight: CGFloat = 60
    private let ingredientSize: CGFloat = 50
    private let playerSize: CGFloat = 40
    
    private let totalColumns: Int = 9
    private let ingredientColumns: [Int] = [1, 3, 5, 7]  // Colonne fisse per ingredienti
    private var playerColumn: Int = 4  // Colonna corrente del player
    
    var levelConfig: LevelConfig {
        return LevelConfig.config(for: level)
    }
    
    // Converte colonna in posizione X sullo schermo
    private func columnToX(_ column: Int) -> CGFloat {
        let columnWidth = screenSize.width / CGFloat(totalColumns)
        return columnWidth * (CGFloat(column) + 0.5)  // +0.5 per centrare
    }
    
    // Trova la colonna più vicina data una posizione X
    private func xToColumn(_ x: CGFloat) -> Int {
        let columnWidth = screenSize.width / CGFloat(totalColumns)
        let column = Int(x / columnWidth)
        return max(0, min(totalColumns - 1, column))
    }
    
    init(screenSize: CGSize) {
        self.screenSize = screenSize
        self.playerColumn = 0  // Inizia a SINISTRA (colonna 0)
        
        // Calcola la posizione X iniziale direttamente
        let columnWidth = screenSize.width / CGFloat(totalColumns)
        let initialX = columnWidth * (CGFloat(playerColumn) + 0.5)
        
        self.player = Player(
            position: CGPoint(x: initialX, y: screenSize.height - 100),
            platformLevel: -1
        )
        
        setupLevel()
    }
    
    // MARK: - Level Setup
    func setupLevel() {
        platforms.removeAll()
        ingredients.removeAll()
        enemies.removeAll()
        ladders.removeAll()
        completedBurgers = 0
        
        // Create platforms
        let topMargin: CGFloat = 120
        let bottomMargin: CGFloat = 150
        let availableHeight = screenSize.height - topMargin - bottomMargin
        let platformSpacing = availableHeight / CGFloat(levelConfig.platformCount + 1)
        
        for i in 0..<levelConfig.platformCount {
            let yPos = screenSize.height - bottomMargin - platformSpacing * CGFloat(i + 1)
            let platform = Platform(level: i, yPosition: yPos)
            platforms.append(platform)
        }
        
        // Create ladders
        setupLadders()
        
        setupIngredients()
        
        // Reset player
        playerColumn = 0  // Inizia a SINISTRA (colonna 0)
        if let firstPlatform = platforms.first {
            player = Player(
                position: CGPoint(x: columnToX(playerColumn), y: firstPlatform.yPosition + 50),
                platformLevel: -1
            )
        } else {
            player = Player(
                position: CGPoint(x: columnToX(playerColumn), y: screenSize.height - 100),
                platformLevel: -1
            )
        }
        
        setupEnemies()
    }
    
    // Setup scale usando il sistema a griglia (colonne 1, 3, 5, 7)
    private func setupLadders() {
        // Le scale possono essere solo sulle colonne degli ingredienti: 1, 3, 5, 7
        let availableColumns = ingredientColumns.shuffled()
        
        let ladder1 = Ladder(
            xPosition: columnToX(availableColumns[0]),
            fromLevel: 0,
            toLevel: 1
        )
        ladders.append(ladder1)
        
        let ladder2 = Ladder(
            xPosition: columnToX(availableColumns[1]),
            fromLevel: 0,
            toLevel: 1
        )
        ladders.append(ladder2)
        
        var usedColumns: Set<Int> = [availableColumns[0], availableColumns[1]]
        
        if levelConfig.platformCount > 2 {
            let availableForLevel1 = ingredientColumns.filter { !usedColumns.contains($0) }
            if let chosenColumn = availableForLevel1.randomElement() {
                let ladder3 = Ladder(
                    xPosition: columnToX(chosenColumn),
                    fromLevel: 1,
                    toLevel: 2
                )
                ladders.append(ladder3)
                usedColumns.insert(chosenColumn)
            }
        }
        
        if levelConfig.platformCount > 3 {
            let availableForLevel2 = ingredientColumns.filter { !usedColumns.contains($0) }
            if let chosenColumn = (availableForLevel2.isEmpty ? ingredientColumns.randomElement() : availableForLevel2.randomElement()) {
                let ladder4 = Ladder(
                    xPosition: columnToX(chosenColumn),
                    fromLevel: 2,
                    toLevel: 3
                )
                ladders.append(ladder4)
            }
        }
    }
    
    private func setupIngredients() {
        let ingredientTypes: [IngredientType] = [.bottomBun, .cheese, .patty, .tomato, .lettuce, .topBun]
        
        for (platformIndex, platform) in platforms.enumerated() {
            let ingredientType = ingredientTypes[min(platformIndex, ingredientTypes.count - 1)]
            
            // Gli ingredienti sono sempre sulle colonne 1, 3, 5, 7
            for column in ingredientColumns {
                let xPos = columnToX(column)
                let ingredient = Ingredient(
                    type: ingredientType,
                    position: CGPoint(x: xPos, y: platform.yPosition),
                    platformLevel: platformIndex
                )
                ingredients.append(ingredient)
            }
        }
    }
    
    private func setupEnemies() {
        for i in 0..<levelConfig.enemyCount {
            let platformLevel = i % platforms.count
            let enemyType = EnemyType.allCases.randomElement() ?? .pickle
            
            var xPos: CGFloat
            var attempts = 0
            repeat {
                xPos = CGFloat.random(in: 50...(screenSize.width - 50))
                attempts += 1
            } while Double(platformLevel) == player.platformLevel &&
                    abs(xPos - player.position.x) < 150 &&
                    attempts < 10
            
            let enemy = Enemy(
                type: enemyType,
                position: CGPoint(x: xPos, y: platforms[platformLevel].yPosition),
                platformLevel: platformLevel
            )
            enemies.append(enemy)
        }
    }
    
    
    // MARK: - Game Loop
    func startGame() {
        gameState = .playing
        
        timer = Timer.scheduledTimer(withTimeInterval: 1.0/60.0, repeats: true) { [weak self] _ in
            self?.update()
        }
        
        enemyTimer = Timer.scheduledTimer(withTimeInterval: 1.0/30.0, repeats: true) { [weak self] _ in
            self?.updateEnemies()
        }
        
        // Timer per azione nemico ogni 10 secondi
        enemyActionTimer = Timer.scheduledTimer(withTimeInterval: 10.0, repeats: true) { [weak self] _ in
            self?.triggerSingleEnemyAction()
        }
    }
    
    func stopGame() {
        timer?.invalidate()
        enemyTimer?.invalidate()
        enemyActionTimer?.invalidate()
    }
    
    private func update() {
        guard gameState == .playing else { return }
        
        // Sincronizza sempre la posizione X del player con la colonna corrente
        // (importante per la modalità protetta e per mantenere l'allineamento)
        // Sincronizza anche quando è al livello -1 (posizione iniziale/respawn)
        let isOnFullLevel = player.platformLevel.truncatingRemainder(dividingBy: 1.0) == 0.0
        if isOnFullLevel || player.platformLevel == -1 {
            player.position.x = columnToX(playerColumn)
        }
        
        updateFallingIngredients()
        checkCollisions()
        checkLevelCompletion()
    }
    
    private func updateFallingIngredients() {
        for i in 0..<ingredients.count {
            if ingredients[i].isFalling && !ingredients[i].hasFallen {
                ingredients[i].position.y += 3.0
                
                let targetPlatformLevel = ingredients[i].platformLevel - 1
                
                if targetPlatformLevel < 0 {
                    if let firstPlatform = platforms.first {
                        if ingredients[i].position.y >= firstPlatform.yPosition + 50 {
                            ingredients[i].hasFallen = true
                            ingredients[i].isFalling = false
                            checkBurgerCompletion()
                        }
                    }
                } else if targetPlatformLevel >= 0 && targetPlatformLevel < platforms.count {
                    let targetY = platforms[targetPlatformLevel].yPosition
                    if ingredients[i].position.y >= targetY {
                        ingredients[i].position.y = targetY
                        ingredients[i].platformLevel = targetPlatformLevel
                        ingredients[i].isFalling = false
                        
                        triggerChainReaction(at: ingredients[i].position, level: targetPlatformLevel)
                    }
                }
            }
        }
    }
    
    private func triggerChainReaction(at position: CGPoint, level: Int) {
        for i in 0..<ingredients.count {
            if ingredients[i].platformLevel == level &&
               !ingredients[i].isFalling &&
               abs(ingredients[i].position.x - position.x) < ingredientSize {
                ingredients[i].isFalling = true
                score += ingredients[i].type.points / 2
            }
        }
    }
    
    private func updateEnemies() {
        guard gameState == .playing else { return }
        
        for i in 0..<enemies.count {
            // Aggiorna cooldown per il luccichio
            if enemies[i].actionCooldown > 0 {
                enemies[i].actionCooldown -= 1.0/30.0
                
                // Dopo 0.5 secondi di luccichio, esegui l'azione
                if enemies[i].isGlowing && enemies[i].actionCooldown <= 0 {
                    performEnemyAction(index: i)
                    enemies[i].isGlowing = false
                }
            }
            
            // Gestione pausa ai bordi
            if enemies[i].pauseTime > 0 {
                enemies[i].pauseTime -= 1.0/30.0
                continue  // Salta il movimento se in pausa
            }
            
            // Movimento normale
            let speed = enemies[i].type.speed * levelConfig.enemySpeed * enemies[i].direction / 60.0
            enemies[i].position.x += speed
            
            // Verifica se il nemico ha raggiunto le colonne estreme (0 o 8)
            let enemyColumn = xToColumn(enemies[i].position.x)
            
            if enemies[i].position.x < 30 {
                enemies[i].position.x = 30
                
                // Se è nella colonna 0, attiva la pausa di 1 secondo
                if enemyColumn == 0 {
                    enemies[i].pauseTime = 1.0
                }
                enemies[i].direction = 1.0
            } else if enemies[i].position.x > screenSize.width - 30 {
                enemies[i].position.x = screenSize.width - 30
                
                // Se è nella colonna 8, attiva la pausa di 1 secondo
                if enemyColumn == 8 {
                    enemies[i].pauseTime = 1.0
                }
                enemies[i].direction = -1.0
            }
        }
    }
    
    // Attiva un'azione per un singolo nemico casuale ogni 10 secondi
    private func triggerSingleEnemyAction() {
        guard gameState == .playing && !enemies.isEmpty else { return }
        
        // Scegli un nemico casuale che non stia già luccichiando
        let availableEnemies = enemies.indices.filter { !enemies[$0].isGlowing }
        
        if let randomIndex = availableEnemies.randomElement() {
            // Inizia il luccichio
            enemies[randomIndex].isGlowing = true
            enemies[randomIndex].actionCooldown = 0.5  // 0.5 secondi di luccichio
        }
    }
    
    // Esegue l'azione del nemico (cambio direzione O salita/discesa scala)
    private func performEnemyAction(index: Int) {
        guard index < enemies.count else { return }
        
        // 50% cambio direzione, 50% prova a salire/scendere scala
        if Bool.random() {
            // Cambio direzione
            enemies[index].direction *= -1.0
        } else {
            // Prova a salire/scendere una scala
            tryEnemyClimbLadder(index: index)
        }
    }
    
    // Prova a far salire/scendere il nemico su una scala
    private func tryEnemyClimbLadder(index: Int) {
        guard index < enemies.count else { return }
        
        let enemy = enemies[index]
        let enemyColumn = xToColumn(enemy.position.x)
        
        // Cerca una scala vicina
        for ladder in ladders {
            let ladderColumn = xToColumn(ladder.xPosition)
            
            // Se il nemico è vicino a una scala (entro 1 colonna)
            if abs(enemyColumn - ladderColumn) <= 1 &&
               (ladder.fromLevel == enemy.platformLevel || ladder.toLevel == enemy.platformLevel) {
                
                // Determina livello target
                let targetLevel: Int
                if ladder.fromLevel == enemy.platformLevel {
                    targetLevel = ladder.toLevel
                } else {
                    targetLevel = ladder.fromLevel
                }
                
                // Verifica validità
                if targetLevel >= 0 && targetLevel < platforms.count {
                    // Muovi il nemico sulla scala e cambia livello
                    enemies[index].position.x = ladder.xPosition
                    enemies[index].platformLevel = targetLevel
                    enemies[index].position.y = platforms[targetLevel].yPosition
                    
                    let generator = UIImpactFeedbackGenerator(style: .light)
                    generator.impactOccurred()
                }
                
                break
            }
        }
    }
    
    // MARK: - Player Movement
    func movePlayer(to direction: CGFloat) {
        guard gameState == .playing else { return }
        
        // Blocca il movimento orizzontale se il player è su una scala (livello x.5)
        if player.platformLevel.truncatingRemainder(dividingBy: 1.0) == 0.5 {
            return
        }
        
        // Movimento discreto: spostamento di 1 colonna alla volta
        let newColumn = playerColumn + Int(direction)
        
        // Controlla i limiti (colonne da 0 a 8)
        if newColumn >= 0 && newColumn < totalColumns {
            playerColumn = newColumn
            player.position.x = columnToX(playerColumn)
        }
    }
    
    func movePlayerToPosition(_ position: CGFloat) {
        guard gameState == .playing else { return }
        
        // Blocca il movimento orizzontale se il player è su una scala (livello x.5)
        if player.platformLevel.truncatingRemainder(dividingBy: 1.0) == 0.5 {
            return
        }
        
        // Converti la posizione toccata in colonna
        let targetColumn = xToColumn(position)
        
        // Muovi verso la colonna target di uno step alla volta
        if targetColumn > playerColumn && playerColumn < totalColumns - 1 {
            playerColumn += 1
        } else if targetColumn < playerColumn && playerColumn > 0 {
            playerColumn -= 1
        }
        
        player.position.x = columnToX(playerColumn)
    }
    
    // Movimento verticale con livelli intermedi (0.5)
    func movePlayerUp() {
        guard gameState == .playing else { return }
        
        // Da livello -1 a 0 è sempre possibile (no scala richiesta)
        if player.platformLevel == -1 {
            player.platformLevel = 0
            player.position.y = platforms[0].yPosition
            
            let generator = UIImpactFeedbackGenerator(style: .medium)
            generator.impactOccurred()
            return
        }
        
        // Controlla se è su un livello intero o mezzo
        let currentLevel = player.platformLevel
        let isOnHalfLevel = currentLevel.truncatingRemainder(dividingBy: 1.0) == 0.5
        
        if isOnHalfLevel {
            // Su livello intermedio (es. 0.5) vai al livello sopra (es. 1)
            let targetLevel = Int(currentLevel.rounded(.up))
            
            if targetLevel < platforms.count {
                player.platformLevel = Double(targetLevel)
                player.position.y = platforms[targetLevel].yPosition
                
                let generator = UIImpactFeedbackGenerator(style: .medium)
                generator.impactOccurred()
            }
        } else {
            // Su livello intero (es. 0) vai a mezzo livello (es. 0.5) se c'è scala
            let currentIntLevel = Int(currentLevel)
            let nextIntLevel = currentIntLevel + 1
            
            if let ladder = findNearestLadder(from: currentIntLevel, to: nextIntLevel) {
                // Aggiorna la colonna del player alla colonna della scala
                playerColumn = xToColumn(ladder.xPosition)
                player.position.x = ladder.xPosition
                
                // Sale a mezzo livello
                player.platformLevel = currentLevel + 0.5
                
                // Posizione Y a metà tra i due livelli
                if nextIntLevel < platforms.count {
                    let currentY = platforms[currentIntLevel].yPosition
                    let nextY = platforms[nextIntLevel].yPosition
                    player.position.y = (currentY + nextY) / 2.0
                    
                    let generator = UIImpactFeedbackGenerator(style: .medium)
                    generator.impactOccurred()
                }
            }
        }
    }
    
    func movePlayerDown() {
        guard gameState == .playing else { return }
        
        // Da livello 0 a -1 è sempre possibile (no scala richiesta)
        if player.platformLevel == 0 {
            player.platformLevel = -1
            if let firstPlatform = platforms.first {
                player.position.y = firstPlatform.yPosition + 50
            }
            
            let generator = UIImpactFeedbackGenerator(style: .medium)
            generator.impactOccurred()
            return
        }
        
        // Controlla se è su un livello intero o mezzo
        let currentLevel = player.platformLevel
        let isOnHalfLevel = currentLevel.truncatingRemainder(dividingBy: 1.0) == 0.5
        
        if isOnHalfLevel {
            // Su livello intermedio (es. 1.5) vai al livello sotto (es. 1)
            let targetLevel = Int(currentLevel.rounded(.down))
            
            if targetLevel >= 0 {
                player.platformLevel = Double(targetLevel)
                player.position.y = platforms[targetLevel].yPosition
                
                let generator = UIImpactFeedbackGenerator(style: .medium)
                generator.impactOccurred()
            }
        } else {
            // Su livello intero (es. 1) vai a mezzo livello sotto (es. 0.5) se c'è scala
            let currentIntLevel = Int(currentLevel)
            let prevIntLevel = currentIntLevel - 1
            
            if let ladder = findNearestLadder(from: currentIntLevel, to: prevIntLevel) {
                // Aggiorna la colonna del player alla colonna della scala
                playerColumn = xToColumn(ladder.xPosition)
                player.position.x = ladder.xPosition
                
                // Scende a mezzo livello
                player.platformLevel = currentLevel - 0.5
                
                // Posizione Y a metà tra i due livelli
                if prevIntLevel >= 0 {
                    let currentY = platforms[currentIntLevel].yPosition
                    let prevY = platforms[prevIntLevel].yPosition
                    player.position.y = (currentY + prevY) / 2.0
                    
                    let generator = UIImpactFeedbackGenerator(style: .medium)
                    generator.impactOccurred()
                }
            }
        }
    }
    
    // Trova la scala più vicina al player per salire/scendere
    private func findNearestLadder(from: Int, to: Int) -> Ladder? {
        for ladder in ladders {
            // Controlla se la scala collega i due livelli
            if (ladder.fromLevel == from && ladder.toLevel == to) ||
               (ladder.fromLevel == to && ladder.toLevel == from) {
                
                // Controlla se il player è sulla stessa colonna della scala
                let ladderColumn = xToColumn(ladder.xPosition)
                if playerColumn == ladderColumn {
                    return ladder
                }
            }
        }
        
        return nil
    }
    
    private func canClimb(from: Int, to: Int) -> Bool {
        return findNearestLadder(from: from, to: to) != nil
    }
    
    func movePlayerToPlatform(_ platformLevel: Double) {
        guard platformLevel >= 0 && platformLevel < Double(platforms.count) else { return }
        player.platformLevel = platformLevel
        
        // Se il player è su una scala (es. 0.5, 1.5), calcola la posizione intermedia
        let lowerLevel = Int(platformLevel)
        let upperLevel = lowerLevel + 1
        
        if platformLevel.truncatingRemainder(dividingBy: 1.0) == 0.5 {
            // Player è a metà scala
            if upperLevel < platforms.count {
                let lowerY = platforms[lowerLevel].yPosition
                let upperY = platforms[upperLevel].yPosition
                player.position.y = (lowerY + upperY) / 2
            }
        } else {
            // Player è su una piattaforma
            player.position.y = platforms[Int(platformLevel)].yPosition
        }
    }
    
    // MARK: - Collisions
    private func checkCollisions() {
        // Gli ingredienti e nemici sono solo su livelli interi
        // Collisione solo quando il player è su livello intero (non 0.5)
        let playerIntLevel = Int(player.platformLevel.rounded())
        let isOnFullLevel = player.platformLevel.truncatingRemainder(dividingBy: 1.0) == 0.0
        
        if isOnFullLevel {
            for i in 0..<ingredients.count {
                if !ingredients[i].isFalling &&
                   !ingredients[i].hasFallen &&
                   ingredients[i].platformLevel == playerIntLevel {
                    
                    // Collisione solo orizzontale - il cuoco deve passare SOPRA l'ingrediente
                    let horizontalDistance = abs(player.position.x - ingredients[i].position.x)
                    
                    // Il cuoco deve essere quasi sopra l'ingrediente (tolleranza ridotta)
                    if horizontalDistance < 25 {  // Metà del playerSize
                        ingredients[i].isFalling = true
                        score += ingredients[i].type.points
                        
                        let generator = UIImpactFeedbackGenerator(style: .medium)
                        generator.impactOccurred()
                    }
                }
            }
        }
        
        if isOnFullLevel {
            for enemy in enemies {
                if enemy.platformLevel == playerIntLevel &&
                   distance(from: player.position, to: enemy.position) < (playerSize + 40) / 2 {
                    playerHit()
                }
            }
        }
    }
    
    private func distance(from p1: CGPoint, to p2: CGPoint) -> CGFloat {
        let dx = p1.x - p2.x
        let dy = p1.y - p2.y
        return sqrt(dx * dx + dy * dy)
    }
    
    private func playerHit() {
        lives -= 1
        
        // Suono quando si viene colpiti
        SoundManager.shared.play("hit")
        
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.error)
        
        // Ferma il gioco (congela lo schermo)
        gameState = .hitFlash
        stopGame()
        
        if lives <= 0 {
            // Dopo i lampeggi, mostra il game over
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) { [weak self] in
                self?.gameOver()
            }
        } else {
            // Dopo i lampeggi, resetta il player alla colonna 0
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) { [weak self] in
                guard let self = self else { return }
                
                self.playerColumn = 0
                if let firstPlatform = self.platforms.first {
                    self.player.position = CGPoint(x: self.columnToX(self.playerColumn), y: firstPlatform.yPosition + 50)
                    self.player.platformLevel = -1
                }
                
                self.respawnEnemiesAwayFromPlayer()
                
                // Riprendi il gioco
                self.gameState = .playing
                self.startGame()
            }
        }
    }
    
    private func respawnEnemiesAwayFromPlayer() {
        for i in 0..<enemies.count {
            if Double(enemies[i].platformLevel) == player.platformLevel {
                let playerIntLevel = Int(player.platformLevel)
                let newLevel = (playerIntLevel + 1 + i) % platforms.count
                enemies[i].platformLevel = newLevel
                enemies[i].position.y = platforms[newLevel].yPosition
                
                let distanceFromPlayer = abs(enemies[i].position.x - player.position.x)
                if distanceFromPlayer < 150 {
                    if player.position.x < screenSize.width / 2 {
                        enemies[i].position.x = screenSize.width - 80
                    } else {
                        enemies[i].position.x = 80
                    }
                }
            }
        }
    }
    
    private func checkBurgerCompletion() {
        guard let firstPlatform = platforms.first else { return }
        let bottomY = firstPlatform.yPosition + 50
        let bottomIngredients = ingredients.filter { $0.hasFallen && $0.position.y >= bottomY }
        
        var columns: [CGFloat: [Ingredient]] = [:]
        
        for ingredient in bottomIngredients {
            let roundedX = round(ingredient.position.x / 50) * 50
            if columns[roundedX] == nil {
                columns[roundedX] = []
            }
            columns[roundedX]?.append(ingredient)
        }
        
        for (_, columnIngredients) in columns {
            if columnIngredients.count >= 6 {
                completedBurgers += 1
                score += 1000
                
                let idsToRemove = columnIngredients.map { $0.id }
                ingredients.removeAll { idsToRemove.contains($0.id) }
                
                let generator = UINotificationFeedbackGenerator()
                generator.notificationOccurred(.success)
            }
        }
    }
    
    private func checkLevelCompletion() {
        let allFallen = ingredients.allSatisfy { $0.hasFallen || $0.position.y >= (platforms.first?.yPosition ?? 0) + 50 }
        
        if allFallen && ingredients.count > 0 {
            levelComplete()
        }
    }
    
    // MARK: - Game State Changes
    private func levelComplete() {
        gameState = .levelComplete
        stopGame()
        
        // Suono quando si completa un livello
        SoundManager.shared.play("level-up")
        
        score += 2000
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { [weak self] in
            self?.nextLevel()
        }
    }
    
    private func nextLevel() {
        level += 1
        setupLevel()
        gameState = .playing
        startGame()
    }
    
    private func gameOver() {
        gameState = .gameOver
        stopGame()
        
        let currentHighScore = UserDefaults.standard.integer(forKey: "highScore")
        if score > currentHighScore {
            UserDefaults.standard.set(score, forKey: "highScore")
        }
    }
    
    func restartGame() {
        score = 0
        lives = 3
        level = 1
        setupLevel()
        gameState = .playing
        startGame()
    }
    
    func pauseGame() {
        if gameState == .playing {
            gameState = .paused
            stopGame()
        }
    }
    
    func resumeGame() {
        if gameState == .paused {
            gameState = .playing
            startGame()
        }
    }
}
