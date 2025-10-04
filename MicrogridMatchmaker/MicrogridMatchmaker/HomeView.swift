//
//  HomeView.swift
//  MicrogridMatchmaker
//
//  Created by Nathaniel Lee on 10/3/25.
//


import SwiftUI

struct HomeView: View {
    var body: some View {
        VStack(spacing: 16) {
            Text("Microgrid Matchmaker").font(.largeTitle.bold())
            Text("Route local renewable supply to nearby demand.")
                .foregroundColor(.secondary).multilineTextAlignment(.center)

            Image("placeholder")                // add this image to Assets.xcassets
                .resizable()
                .scaledToFit()
                .frame(maxWidth: 320)
                .cornerRadius(16)
                .shadow(radius: 8)

            NavigationLink("Globe Test") { 
                GlobeTestScreen() 
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)

            Spacer()
        }
        .padding()
    }
}
