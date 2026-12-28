//
//  F1NavigationBar.swift
//  Formula Facts
//
//  Created by Jeges Gábor on 2026. 12. 28..
//

import SwiftUI

extension View {
    func f1NavigationBar(_ title: String = "") -> some View {
        background(Color.screenBackground)
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.f1Red, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
    }
}
