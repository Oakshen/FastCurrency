//
//  SettingsView.swift
//  FastCurrency
//
//  Created by 申学 on 2025/8/17.
//

import SwiftUI

enum SettingsTab: String, CaseIterable {
    case general = "general"
    case currency = "currency"
    case data = "data"
    
    var title: String {
        switch self {
        case .general: return "通用"
        case .currency: return "货币"
        case .data: return "数据"
        }
    }
    
    var icon: String {
        switch self {
        case .general: return "gear"
        case .currency: return "dollarsign.circle"
        case .data: return "chart.line.uptrend.xyaxis"
        }
    }
    
    var iconColor: Color {
        switch self {
        case .general: return .blue
        case .currency: return .green
        case .data: return .orange
        }
    }
}

struct SettingsView: View {
    @StateObject private var userSettings = UserSettings.shared
    @StateObject private var exchangeService = ExchangeRateService.shared
    @StateObject private var languageManager = LanguageManager.shared
    @State private var selectedCurrencyToAdd = "USD"
    @State private var selectedTab: SettingsTab = .general
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        HStack(spacing: 0) {
            // 左侧边栏
            VStack(spacing: 0) {
                // 侧边栏标题
                HStack {
                    Text("设置")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(primaryTextColor)
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.top, 20)
                .padding(.bottom, 16)
                
                // 侧边栏菜单
                VStack(spacing: 4) {
                    ForEach(SettingsTab.allCases, id: \.self) { tab in
                        sidebarButton(tab: tab)
                    }
                }
                .padding(.horizontal, 8)
                
                Spacer()
            }
            .frame(width: 180)
            .background(sidebarBackgroundColor)
            
            // 分隔线
            Divider()
            
            // 右侧内容区域
            VStack(spacing: 0) {
                // 内容标题
                HStack {
                    Image(systemName: selectedTab.icon)
                        .font(.title2)
                        .foregroundColor(selectedTab.iconColor)
                    
                    Text(selectedTab.title)
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(primaryTextColor)
                    
                    Spacer()
                }
                .padding(.horizontal, 24)
                .padding(.top, 20)
                .padding(.bottom, 16)
                
                // 内容区域
                ScrollView {
                    VStack(spacing: 20) {
                        switch selectedTab {
                        case .general:
                            generalSettingsView
                        case .currency:
                            currencySettingsView
                        case .data:
                            dataSettingsView
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 24)
                }
            }
            .frame(maxWidth: .infinity)
        }
        .frame(width: 700, height: 500)
        .background(backgroundColor)
        .onAppear {
            updateSelectedCurrency()
        }
    }
    
    private var availableCurrencies: [Currency] {
        Currency.supportedCurrencies.filter { currency in
            currency.code != userSettings.baseCurrency &&
            !userSettings.watchedCurrencies.contains(currency.code)
        }
    }
    
    private var relevantCurrencies: [Currency] {
        let codes = Set([userSettings.baseCurrency] + userSettings.watchedCurrencies)
        return Currency.supportedCurrencies.filter { codes.contains($0.code) }
    }
    
    private var dateTimeFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .medium
        return formatter
    }
    
    // MARK: - Helper Methods
    
    private func updateSelectedCurrency() {
        if let firstAvailable = availableCurrencies.first {
            selectedCurrencyToAdd = firstAvailable.code
        }
    }
    
    // MARK: - UI Components
    
    @ViewBuilder
    private func sidebarButton(tab: SettingsTab) -> some View {
        Button(action: {
            selectedTab = tab
        }) {
            HStack(spacing: 12) {
                Image(systemName: tab.icon)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(selectedTab == tab ? tab.iconColor : secondaryTextColor)
                    .frame(width: 20)
                
                Text(tab.title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(selectedTab == tab ? primaryTextColor : secondaryTextColor)
                
                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(selectedTab == tab ? selectionBackgroundColor : Color.clear)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    // MARK: - Settings Views
    
    @ViewBuilder
    private var generalSettingsView: some View {
        VStack(alignment: .leading, spacing: 20) {
            settingsGroup(title: "语言设置") {
                VStack(alignment: .leading, spacing: 12) {
                    Text("界面语言")
                        .font(.headline)
                        .foregroundColor(primaryTextColor)
                    
                    Picker("Language", selection: $userSettings.appLanguage) {
                        ForEach(AppLanguage.allCases, id: \.self) { language in
                            Text(language.displayName)
                                .tag(language)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    .frame(maxWidth: 300)
                    
                    Text("选择应用界面的显示语言")
                        .font(.caption)
                        .foregroundColor(secondaryTextColor)
                }
            }
        }
    }
    
    @ViewBuilder
    private var currencySettingsView: some View {
        VStack(alignment: .leading, spacing: 20) {
            settingsGroup(title: "本国货币") {
                VStack(alignment: .leading, spacing: 12) {
                    Picker("本国货币", selection: $userSettings.baseCurrency) {
                        ForEach(Currency.supportedCurrencies, id: \.code) { currency in
                            HStack {
                                Text(currency.symbol)
                                    .frame(width: 20)
                                Text("\(currency.name) (\(currency.code))")
                            }
                            .tag(currency.code)
                        }
                    }
                    .pickerStyle(MenuPickerStyle())
                    .frame(maxWidth: 300)
                    
                    Text("选择您的本国货币，其他货币将自动转换为此货币")
                        .font(.caption)
                        .foregroundColor(secondaryTextColor)
                }
            }
            
            settingsGroup(title: "关注的货币") {
                VStack(alignment: .leading, spacing: 16) {
                    Text("除了本国货币外，还想同时显示哪些货币的转换结果？")
                        .font(.caption)
                        .foregroundColor(secondaryTextColor)
                    
                    // 已关注的货币列表
                    if !userSettings.watchedCurrencies.isEmpty {
                        LazyVGrid(columns: [
                            GridItem(.adaptive(minimum: 150))
                        ], spacing: 8) {
                            ForEach(userSettings.watchedCurrencies, id: \.self) { currencyCode in
                                if let currency = Currency.currency(for: currencyCode) {
                                    currencyCard(currency: currency) {
                                        userSettings.removeWatchedCurrency(currencyCode)
                                    }
                                }
                            }
                        }
                    }
                    
                    // 添加货币
                    HStack {
                        Picker("添加货币", selection: $selectedCurrencyToAdd) {
                            ForEach(availableCurrencies, id: \.code) { currency in
                                HStack {
                                    Text(currency.symbol)
                                        .frame(width: 20)
                                    Text("\(currency.name) (\(currency.code))")
                                }
                                .tag(currency.code)
                            }
                        }
                        .pickerStyle(MenuPickerStyle())
                        .frame(maxWidth: 200)
                        
                        Button(action: {
                            userSettings.addWatchedCurrency(selectedCurrencyToAdd)
                            updateSelectedCurrency()
                        }) {
                            Image(systemName: "plus.circle.fill")
                                .foregroundColor(.blue)
                        }
                        .buttonStyle(PlainButtonStyle())
                        .disabled(availableCurrencies.isEmpty)
                    }
                }
            }
        }
    }
    
    @ViewBuilder
    private var dataSettingsView: some View {
        VStack(alignment: .leading, spacing: 20) {
            settingsGroup(title: "数据源") {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        VStack(alignment: .leading, spacing: 6) {
                            if let lastUpdated = exchangeService.lastUpdated {
                                Text("最后更新: \(lastUpdated, formatter: dateTimeFormatter)")
                                    .font(.caption)
                                    .foregroundColor(secondaryTextColor)
                            } else {
                                Text("尚未获取汇率数据")
                                    .font(.caption)
                                    .foregroundColor(.orange)
                            }
                            
                            Text("数据来源: ExchangeRate-API")
                                .font(.caption)
                                .foregroundColor(secondaryTextColor)
                        }
                        
                        Spacer()
                        
                        Button(action: {
                            exchangeService.fetchExchangeRates()
                        }) {
                            HStack(spacing: 6) {
                                if exchangeService.isLoading {
                                    ProgressView()
                                        .scaleEffect(0.7)
                                } else {
                                    Image(systemName: "arrow.clockwise")
                                }
                                Text("刷新")
                            }
                            .foregroundColor(.blue)
                        }
                        .buttonStyle(PlainButtonStyle())
                        .disabled(exchangeService.isLoading)
                    }
                }
            }
            
            if !relevantCurrencies.isEmpty {
                settingsGroup(title: "当前汇率 (基于 USD)") {
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(relevantCurrencies, id: \.code) { currency in
                            HStack {
                                Text("\(currency.symbol) \(currency.name)")
                                    .foregroundColor(primaryTextColor)
                                
                                Spacer()
                                
                                if let rate = exchangeService.exchangeRates[currency.code] {
                                    Text(String(format: "%.4f", rate))
                                        .font(.system(.body, design: .monospaced))
                                        .foregroundColor(secondaryTextColor)
                                } else {
                                    Text("--")
                                        .font(.system(.body, design: .monospaced))
                                        .foregroundColor(.orange)
                                }
                            }
                            .padding(.vertical, 2)
                        }
                    }
                }
            }
        }
    }
    
    @ViewBuilder
    private func settingsGroup<Content: View>(
        title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
                .foregroundColor(primaryTextColor)
            
            content()
        }
        .padding(20)
        .background(cardBackgroundColor)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
    
    @ViewBuilder
    private func currencyCard(currency: Currency, onRemove: @escaping () -> Void) -> some View {
        HStack {
            Text(currency.symbol)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .frame(width: 32, height: 32)
                .background(
                    Circle()
                        .fill(currencyColor(for: currency.code))
                )
            
            VStack(alignment: .leading, spacing: 2) {
                Text(currency.name)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(primaryTextColor)
                
                Text(currency.code)
                    .font(.caption2)
                    .foregroundColor(secondaryTextColor)
            }
            
            Spacer()
            
            Button(action: onRemove) {
                Image(systemName: "xmark.circle.fill")
                    .foregroundColor(.red)
                    .font(.caption)
            }
            .buttonStyle(PlainButtonStyle())
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(cardBackgroundColor)
                .overlay(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                )
        )
    }
    
    private func currencyColor(for code: String) -> Color {
        switch code {
        case "CNY": return .red
        case "JPY": return .orange
        case "USD": return .green
        case "EUR": return .blue
        case "GBP": return .purple
        case "KRW": return .pink
        default: return .gray
        }
    }
    
    // MARK: - Color Scheme Support
    
    private var backgroundColor: Color {
        colorScheme == .dark ? Color(NSColor.windowBackgroundColor) : Color(NSColor.windowBackgroundColor)
    }
    
    private var primaryTextColor: Color {
        colorScheme == .dark ? .white : Color(red: 0.1, green: 0.1, blue: 0.15)
    }
    
    private var secondaryTextColor: Color {
        colorScheme == .dark ? .white.opacity(0.7) : Color(red: 0.4, green: 0.4, blue: 0.5)
    }
    
    private var cardBackgroundColor: Color {
        colorScheme == .dark ? Color(NSColor.controlBackgroundColor) : Color.white
    }
    
    private var sidebarBackgroundColor: Color {
        colorScheme == .dark ? Color(NSColor.controlBackgroundColor) : Color(NSColor.controlBackgroundColor)
    }
    
    private var selectionBackgroundColor: Color {
        colorScheme == .dark ? Color.blue.opacity(0.2) : Color.blue.opacity(0.1)
    }
}

#Preview {
    SettingsView()
}
