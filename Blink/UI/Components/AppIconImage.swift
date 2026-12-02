//
//  AppIconImage.swift
//  Blink
//

import SwiftUI

struct AppIconImage: View {
    var body: some View {
        Image(nsImage: NSApp.applicationIconImage)
            .resizable()
            .aspectRatio(contentMode: .fit)
    }
}
