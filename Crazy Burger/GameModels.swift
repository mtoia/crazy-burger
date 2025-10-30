//
//  GameModels.swift
//  Crazy Burger
//  v1.0
//
//  Matteo Toia
//

import Foundation
import CoreGraphics

// MARK: - Ingredient Types
enum IngredientType: String, CaseIterable {
    case topBun = "🍔"
    case lettuce = "🥬"
    case tomato = "🍅"
    case patty = "🥩"
    case cheese = "🧀"
    case bottomBun = "🍞"
    
    var emoji: String {
        return self.rawValue
    }
    
    var points: Int {
        return 100
    }
}

// MARK: - Enemy Types
enum EnemyType: String, CaseIterable {
    case pickle = "🥒"
    case egg = "🥚"
    
    var emoji: String {
        return self.rawValue
    }
    
    var speed: CGFloat {
        switch self {
        case .pickle: return 80
        case .egg: return 100
        }
    }
}

// MARK: - Scale
struct Ladder: Identifiable {
    let id = UUID()
    var xPosition: CGFloat
    var fromLevel: Int  // Livello di partenza (basso)
    var toLevel: Int    // Livello di arrivo (alto)
    
    init(xPosition: CGFloat, fromLevel: Int, toLevel: Int) {
        self.xPosition = xPosition
        self.fromLevel = fromLevel
        self.toLevel = toLevel
    }
}

// MARK: - Platform
struct Platform {
    var level: Int
    var yPosition: CGFloat
    var ingredients: [Ingredient]
    
    init(level: Int, yPosition: CGFloat) {
        self.level = level
        self.yPosition = yPosition
        self.ingredients = []
    }
}

// MARK: - Ingredienti
struct Ingredient: Identifiable {
    let id = UUID()
    var type: IngredientType
    var position: CGPoint
    var platformLevel: Int
    var isFalling: Bool = false
    var hasFallen: Bool = false
    
    init(type: IngredientType, position: CGPoint, platformLevel: Int) {
        self.type = type
        self.position = position
        self.platformLevel = platformLevel
    }
}

// MARK: - Nemici
struct Enemy: Identifiable {
    let id = UUID()
    var type: EnemyType
    var position: CGPoint
    var platformLevel: Int
    var direction: CGFloat = 1.0 // 1 = right, -1 = left
    
    // Comportamenti imprevedibili
    var isGlowing: Bool = false  // Luccichio prima di un'azione
    var isPaused: Bool = false   // Nemico fermo
    var actionCooldown: TimeInterval = 0  // Tempo prima della prossima azione speciale
    var pauseTime: TimeInterval = 0  // Tempo di pausa ai bordi (colonne 0 e 8)
    
    init(type: EnemyType, position: CGPoint, platformLevel: Int) {
        self.type = type
        self.position = position
        self.platformLevel = platformLevel
    }
}

// MARK: - Player
struct Player {
    var position: CGPoint
    var platformLevel: Double
    var lives: Int = 3
    
    init(position: CGPoint, platformLevel: Double = 0) {
        self.position = position
        self.platformLevel = platformLevel
    }
}

// MARK: - Game State
enum GameState {
    case playing
    case paused
    case gameOver
    case levelComplete
    case hitFlash  // Effetto lampeggio quando si perde una vita
}

// MARK: - Burger
struct Burger: Identifiable {
    let id = UUID()
    var ingredients: [IngredientType] = []
    var position: CGPoint
    var isComplete: Bool {
        return ingredients.count == 6
    }
    
    func isValidOrder() -> Bool {
        guard ingredients.count == 6 else { return false }
        return ingredients[0] == .bottomBun &&
               ingredients[5] == .topBun
    }
}

// MARK: - Configurazione del livello
struct LevelConfig {
    var levelNumber: Int
    var platformCount: Int
    var ingredientSetsPerPlatform: Int
    var enemyCount: Int
    var enemySpeed: CGFloat
    
    static func config(for level: Int) -> LevelConfig {
        return LevelConfig(
            levelNumber: level,
            platformCount: 4,
            ingredientSetsPerPlatform: 4,
            enemyCount: min(2 + level, 6),
            enemySpeed: 1.0 + CGFloat(level) * 0.1
        )
    }
}
