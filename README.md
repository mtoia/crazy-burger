# 🍔 Crazy Burger

Un classico gioco arcade ispirato a BurgerTime, sviluppato in Swift per iOS.

## 📱 Descrizione

Crazy Burger è un gioco arcade in cui controlli un cuoco che deve preparare hamburger facendo cadere gli ingredienti dall'alto verso il basso, evitando gli ingredienti nemici (cetrioli e uova). Il gioco presenta un sistema a griglia con piattaforme e scale, nemici con comportamenti imprevedibili, e una progressione di livelli con difficoltà crescente.

## 🎮 Caratteristiche

### Gameplay
- **Sistema a griglia 9x4**: 9 colonne e 4 livelli di piattaforme
- **Movimento del player**: tocca i lati dello schermo per muoverti, swipe verticale per salire/scendere le scale
- **Ingredienti**: fai cadere gli ingredienti camminandoci sopra, creando reazioni a catena
- **Nemici intelligenti**: cetrioli 🥒 e uova 🥚 con movimenti imprevedibili e comportamenti speciali
- **Effetti visivi**: lampeggio dello schermo quando si perde una vita, animazioni fluide
- **Sistema di vite**: 3 vite, con respawn dopo ogni colpo

### Progressione
- **Livelli infiniti**: difficoltà crescente con più nemici e velocità aumentata
- **Sistema di punteggio**:
  - Ingrediente fatto cadere: 100 punti
  - Reazione a catena: 50 punti per ingrediente
  - Burger completato: 1000 punti
  - Livello completato: 2000 punti bonus
- **High Score**: salvataggio automatico del record personale

### Audio
- **Suono start**: quando si clicca "GIOCA"
- **Suono hit**: quando si viene colpiti da un nemico
- **Suono level-up**: al completamento di un livello

### UI/UX
- **Menu principale**: con record, istruzioni e credits
- **Schermata di gioco**: con HUD che mostra punteggio, livello e vite
- **Game Over**: con punteggio finale e record
- **Level Complete**: schermata di transizione tra i livelli
- **Istruzioni complete**: guida dettagliata al gameplay
- **Info & Credits**: informazioni sull'app e lo sviluppatore

## 🛠 Tecnologie Utilizzate

- **Swift**: linguaggio di programmazione
- **SwiftUI**: framework UI
- **AVFoundation**: gestione audio
- **Combine**: reactive programming per game loop
- **UserDefaults**: persistenza del high score

## 📂 Struttura del Progetto

```
Crazy Burger/
├── CrazyBurgerApp.swift       # Entry point dell'app
├── ContentView.swift           # Menu principale
├── GameView.swift              # Vista principale del gioco
├── GameViewModel.swift         # Logica di gioco (game loop, collisioni, etc)
├── GameModels.swift            # Modelli dati (Player, Enemy, Ingredient, etc)
├── SoundManager.swift          # Sistema di gestione audio
├── InstructionsView.swift      # Schermata istruzioni
├── InfoView.swift              # Schermata info e credits
└── Assets/
    ├── start.wav               # Suono avvio gioco
    ├── hit.wav                 # Suono colpo nemico
    └── level-up.wav            # Suono completamento livello
```

## 🎯 Logica di Gioco Principale

### Sistema a Griglia
- **9 colonne (0-8)**: per il movimento orizzontale
- **4 livelli**: piattaforme con ingredienti
- **Scale dinamiche**: posizionate strategicamente per collegare i livelli

### Movimento Player
- **Orizzontale**: tap sui lati dello schermo (sinistra/destra al 40%)
- **Verticale**: swipe up/down sulle scale
- **Posizione mezza scala**: il player può trovarsi a metà strada tra due livelli (platformLevel 0.5, 1.5, 2.5...)

### Nemici
- **Comportamento base**: movimento orizzontale con direzione casuale
- **Pausa ai bordi**: 1 secondo di pausa quando raggiungono le colonne 0 o 8
- **Azioni speciali**: 
  - Luccichio prima di un'azione imprevedibile
  - Cambio direzione improvviso
  - Salto di livello (solo per le uova)
- **Velocità**: aumenta con il livello (formula: 1.0 + level × 0.1)

### Ingredienti e Burger
- **Caduta**: quando il player passa sopra un ingrediente, inizia a cadere
- **Reazione a catena**: un ingrediente che cade può far cadere altri ingredienti sotto di lui
- **Completamento burger**: quando 4 ingredienti (uno per livello) sono tutti al fondo nella stessa colonna

### Collisioni
- **Hitbox player**: 30px di raggio
- **Hitbox nemici**: 25px di raggio
- **Controllo continuo**: ad ogni frame del game loop (30 FPS)

## 🎨 Design e Grafica

- **Emoji-based**: tutti gli elementi visivi usano emoji per semplicità e appeal
- **Glassmorphism**: effetti vetro sfumato per HUD e overlay

## 📝 Note di Sviluppo

### Ottimizzazioni Implementate
- **Game Loop ottimizzato**: 30 FPS con Timer.publish
- **Audio preloading**: suoni caricati all'avvio dell'app per zero latenza
- **Thread separation**: riproduzione audio su thread separato per evitare lag
- **Efficient collision detection**: controllo ottimizzato delle collisioni

### Caratteristiche Uniche
- **Lampeggio su hit**: feedback visivo immediato quando si perde una vita
- **Nemici imprevedibili**: comportamenti random per aumentare la difficoltà
- **Reazioni a catena**: sistema di combo per punteggi più alti

## 👨‍💻 Sviluppatore

**zteo**
- Website: [app.zteo.org](http://app.zteo.org)

## 📄 Versione

**v1.0** - Prima release completa

## 🎮 Come Giocare

1. Tocca "GIOCA" per iniziare
2. Tocca i lati dello schermo per muovere il cuoco
3. Swipe verticalmente sulle scale per salire/scendere
4. Passa sopra gli ingredienti per farli cadere
5. Evita cetrioli e uova!
6. Completa tutti i burger per passare al livello successivo
