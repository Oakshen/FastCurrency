//
//  LanguageManager.swift
//  FastCurrency
//
//  Created by 申学 on 2025/8/17.
//

import Foundation
import SwiftUI

enum AppLanguage: String, CaseIterable {
    case chinese = "zh-Hans"
    case english = "en"
    
    var displayName: String {
        switch self {
        case .chinese:
            return "中文"
        case .english:
            return "English"
        }
    }
    
    var localizedDisplayName: String {
        switch self {
        case .chinese:
            return NSLocalizedString("Chinese", comment: "Language name")
        case .english:
            return NSLocalizedString("English", comment: "Language name")
        }
    }
}

class LanguageManager: ObservableObject {
    static let shared = LanguageManager()
    
    @Published var currentLanguage: AppLanguage {
        didSet {
            UserDefaults.standard.set(currentLanguage.rawValue, forKey: "app_language")
            Bundle.setLanguage(currentLanguage.rawValue)
        }
    }
    
    private init() {
        let savedLanguage = UserDefaults.standard.string(forKey: "app_language") ?? "zh-Hans"
        self.currentLanguage = AppLanguage(rawValue: savedLanguage) ?? .chinese
        Bundle.setLanguage(currentLanguage.rawValue)
    }
}

// Bundle extension for language switching
extension Bundle {
    private static var bundle: Bundle!
    
    public static func localizedBundle() -> Bundle! {
        if bundle == nil {
            return main
        }
        return bundle
    }
    
    public static func setLanguage(_ language: String) {
        guard let path = Bundle.main.path(forResource: language, ofType: "lproj") else {
            bundle = Bundle.main
            return
        }
        bundle = Bundle(path: path)
    }
}

// String extension for localization
extension String {
    var localized: String {
        return NSLocalizedString(self, bundle: Bundle.localizedBundle(), comment: "")
    }
    
    func localized(with arguments: [CVarArg]) -> String {
        return String(format: self.localized, arguments: arguments)
    }
}
