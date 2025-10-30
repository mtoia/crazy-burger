//
//  InstructionsView.swift
//  Crazy Burger
//  v1.0
//
//  Matteo Toia
//

import SwiftUI

struct InstructionsView: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            // Sfondo
            LinearGradient(
                colors: [Color(red: 1.0, green: 0.8, blue: 0.4), Color(red: 1.0, green: 0.6, blue: 0.2)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 20) {
                    // Titolo
                    Text("📖 ISTRUZIONI")
                        .font(.system(size: 36, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                        .padding(.top, 60)
                        .padding(.bottom, 10)
                    
                    // Obiettivo del gioco
                    InstructionSection(
                        icon: "❤️",
                        title: "STORIA",
                        description: "Confezionate il vostro super burger! Il vostro cuoco deve preparare un burger meraviglioso e voi dovete aiutarlo a raccogliere in giro per lo schermo gli ingredienti giusti evitando cetrioli e uova."
                    )
                    
                    // Obiettivo del gioco
                    InstructionSection(
                    icon: "🎯",
                    title: "OBIETTIVO",
                    description: "Fai cadere tutti gli ingredienti dall'alto verso il basso per completare i burger. Ogni livello richiede di far cadere tutti gli ingredienti sul fondo."
                    )
                    
                    
                    // Ingredienti
                    InstructionSection(
                        icon: "🍔",
                        title: "FAR CADERE GLI INGREDIENTI",
                        description: "Passa sopra un ingrediente per farlo cadere. Gli ingredienti cadono verso il basso. Quando tutti gli ingredienti raggiungono il fondo, il livello è completo!"
                    )
                    
                    // Punti
                    InstructionSection(
                        icon: "⭐",
                        title: "PUNTEGGIO",
                        description: "• Ogni ingrediente fatto cadere: 100 punti\n• Reazione a catena: 50 punti per ingrediente\n• Burger completato: 1000 punti\n• Livello completato: 2000 punti bonus"
                    )
                    
                    // Nemici
                    InstructionSection(
                        icon: "🥒",
                        title: "NEMICI",
                        description: "Evita i cetrioli 🥒 e le uova 🥚! Se ti toccano, perdi una vita e ricominci dal basso. Quando perdi tutte le vite, il gioco finisce. I nemici si muovono sulle piattaforme e quando raggiungono i bordi si fermano per 1 secondo prima di girarsi. Attenzione: alle volte gli ingredienti nemici fanno delle mosse inaspettate, ma prima di ciò, brillano per un istante."
                    )
                    
                    // Livelli
                    InstructionSection(
                        icon: "📈",
                        title: "LIVELLI",
                        description: "Completa ogni livello facendo cadere tutti gli ingredienti. I livelli successivi sono più difficili con nemici più veloci e numerosi."
                    )
                    
                    // Tips
                    InstructionSection(
                        icon: "💡",
                        title: "SUGGERIMENTI",
                        description: "• Usa le scale strategicamente per evitare i nemici\n• Sfrutta la pausa dei nemici ai bordi per passare\n• Pianifica il percorso prima di muoverti"
                    )
                    
                    // Pulsante chiudi
                    Button(action: {
                        dismiss()
                    }) {
                        Text("CHIUDI")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .frame(width: 200, height: 50)
                            .background(
                                RoundedRectangle(cornerRadius: 25)
                                    .fill(Color.red)
                                    .shadow(color: .black.opacity(0.3), radius: 5, x: 0, y: 3)
                            )
                    }
                    .padding(.top, 20)
                    .padding(.bottom, 40)
                }
                .padding(.horizontal, 20)
            }
        }
    }
}

// MARK: - Sezione istruzioni
struct InstructionSection: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(icon)
                    .font(.system(size: 32))
                
                Text(title)
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
            }
            
            Text(description)
                .font(.system(size: 15, weight: .regular))
                .foregroundColor(.white.opacity(0.95))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 15)
                .fill(Color.black.opacity(0.3))
        )
    }
}

#Preview {
    InstructionsView()
}
