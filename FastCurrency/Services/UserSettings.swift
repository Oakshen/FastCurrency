//
//  UserSettings.swift
//  FastCurrency
//
//  Created by 申学 on 2025/8/17.
//

import Foundation
import Combine

class UserSettings: ObservableObject {
    static let shared = UserSettings()
    
    @Published var baseCurrency: String {
        didSet {
            UserDefaults.standard.set(baseCurrency, forKey: "base_currency")
        }
    }
    
    @Published var watchedCurrencies: [String] {
        didSet {
            UserDefaults.standard.set(watchedCurrencies, forKey: "watched_currencies")
        }
    }
    
    @Published var showInMenuBar: Bool {
        didSet {
            UserDefaults.standard.set(showInMenuBar, forKey: "show_in_menu_bar")
        }
    }
    
    @Published var appLanguage: AppLanguage {
        didSet {
            UserDefaults.standard.set(appLanguage.rawValue, forKey: "app_language")
            LanguageManager.shared.currentLanguage = appLanguage
        }
    }
    
    private init() {
        baseCurrency = UserDefaults.standard.string(forKey: "base_currency") ?? "CNY"
        watchedCurrencies = UserDefaults.standard.stringArray(forKey: "watched_currencies") ?? ["JPY"]
        showInMenuBar = UserDefaults.standard.bool(forKey: "show_in_menu_bar")
        
        let savedLanguage = UserDefaults.standard.string(forKey: "app_language") ?? "zh-Hans"
        appLanguage = AppLanguage(rawValue: savedLanguage) ?? .chinese
        
        // 如果是首次启动，设置默认值
        if UserDefaults.standard.object(forKey: "show_in_menu_bar") == nil {
            showInMenuBar = true
        }
    }
    
    func addWatchedCurrency(_ currency: String) {
        if !watchedCurrencies.contains(currency) && currency != baseCurrency {
            watchedCurrencies.append(currency)
        }
    }
    
    func removeWatchedCurrency(_ currency: String) {
        watchedCurrencies.removeAll { $0 == currency }
    }
}
