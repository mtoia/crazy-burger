//
//  InfoView.swift
//  Crazy Burger
//  v1.0
//
//  Matteo Toia
//

import SwiftUI

struct InfoView: View {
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
            
            VStack(spacing: 10) {
                Spacer()
                
                // Logo
                Text("🍔")
                    .font(.system(size: 80))
                    .padding(.bottom, 20)
                
                // App info
                Text("Crazy Burger")
                    .font(.system(size: 32, weight: .bold, design: .serif))
                    .italic()
                    .foregroundColor(.white)
                
                Text("by zteo")
                    .font(.system(size: 20, weight: .regular, design: .serif))
                    .italic()
                    .foregroundColor(.white.opacity(0.9))
                
                Text("Versione 1.0")
                    .font(.system(size: 18, weight: .regular, design: .serif))
                    .italic()
                    .foregroundColor(.white.opacity(0.8))
                    .padding(.top, 10)
                
                // Spacer
                Rectangle()
                    .fill(Color.clear)
                    .frame(height: 30)
                
                Link("http://app.zteo.org", destination: URL(string: "http://app.zteo.org")!)
                    .font(.system(size: 18, weight: .regular, design: .serif))
                    .italic()
                    .foregroundColor(.blue)
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.white.opacity(0.9))
                    )
                
                Spacer()
                
                // Close button
                Button(action: {
                    dismiss()
                }) {
                    Text("CHIUDI")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .frame(width: 150, height: 50)
                        .background(
                            RoundedRectangle(cornerRadius: 25)
                                .fill(Color.red)
                                .shadow(color: .black.opacity(0.3), radius: 5, x: 0, y: 3)
                        )
                }
                .padding(.bottom, 40)
            }
            .padding(.top, 60)
            .multilineTextAlignment(.center)
        }
    }
}

#Preview {
    InfoView()
}
