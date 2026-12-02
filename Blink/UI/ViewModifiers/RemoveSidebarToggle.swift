//
//  RemoveSidebarToggle.swift
//  Blink
//
//  Created by Ben on 3/25/26.
//

import SwiftUI

extension View {
    func removeSidebarToggle() -> some View {
        toolbar(removing: .sidebarToggle)
    }
}
