//
//  View+KeyboardDismiss.swift
//  加班吗 (Jiābān Ma)
//
//  Created on 23/1/26.
//

import SwiftUI
import UIKit

extension View {
    /// Adds tap gesture to dismiss keyboard when tapping outside of text fields
    func dismissKeyboardOnTap() -> some View {
        self.onTapGesture {
            hideKeyboard()
        }
    }
    
    /// Comprehensive keyboard dismissal that works with complex view hierarchies
    /// Uses simultaneousGesture to not interfere with other gestures
    func hideKeyboardOnTap() -> some View {
        self.simultaneousGesture(
            TapGesture().onEnded {
                hideKeyboard()
            }
        )
    }
    
    /// Enables dismissing keyboard via scroll gesture (works best with ScrollView)
    func dismissKeyboardInteractively() -> some View {
        if #available(iOS 16.0, *) {
            return AnyView(self.scrollDismissesKeyboard(.interactively))
        } else {
            return AnyView(self)
        }
    }
}
/// Global function to hide keyboard
func hideKeyboard() {
    UIApplication.shared.sendAction(
        #selector(UIResponder.resignFirstResponder),
        to: nil,
        from: nil,
        for: nil
    )
}

