//
//  MenuBarView.swift
//  FastCurrency
//
//  Created by 申学 on 2025/8/17.
//

import SwiftUI

enum MenuBarPage {
    case main
    case settings
}

struct MenuBarView: View {
    @StateObject private var converter = CurrencyConverter.shared
    @StateObject private var exchangeService = ExchangeRateService.shared
    @StateObject private var userSettings = UserSettings.shared
    @State private var inputText = ""
    @State private var currentPage: MenuBarPage = .main
    @State private var showingBaseCurrencySubmenu = false
    @State private var showingWatchedCurrencySubmenu = false
    @FocusState private var isInputFieldFocused: Bool
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        ZStack {
            GeometryReader { geometry in
                HStack(spacing: 0) {
                    // 主页面
                    mainPageView
                        .frame(width: geometry.size.width)
                        .offset(x: currentPage == .main ? 0 : -geometry.size.width)
                    
                    // 设置页面
                    settingsPageView
                        .frame(width: geometry.size.width)
                        .offset(x: currentPage == .settings ? -geometry.size.width : 0)
                }
                .animation(.easeInOut(duration: 0.3), value: currentPage)
            }
            
            // 本国货币选择附属菜单
            if showingBaseCurrencySubmenu && currentPage == .settings {
                baseCurrencySubmenuOverlay
            }
            
            // 监听货币选择附属菜单
            if showingWatchedCurrencySubmenu && currentPage == .settings {
                watchedCurrencySubmenuOverlay
            }
        }
        .frame(width: 420, height: 500)
        .background(backgroundGradient)
        .clipped()
        .onChange(of: currentPage) { newPage in
            if newPage == .main {
                // 延迟聚焦，确保动画完成后再聚焦
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    isInputFieldFocused = true
                }
            }
        }
        .onAppear {
            // 初始加载时聚焦输入框
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                isInputFieldFocused = true
            }
        }
    }
    
    // MARK: - Main Page
    private var mainPageView: some View {
        VStack(spacing: 0) {
            // 顶部标题区域
            topHeaderView
            
            // 输入区域
            inputSectionView
            
            // 转换结果区域
            resultsSectionView
            
            // 底部状态栏
            bottomStatusView
        }
    }
    
    // MARK: - Settings Page
    private var settingsPageView: some View {
        VStack(spacing: 0) {
            // 设置页面顶部
            settingsHeaderView
            
            // 设置内容
            settingsContentView
            
            Spacer()
        }
    }
    
    // 设置页面标题
    private var settingsHeaderView: some View {
        HStack {
            Button(action: {
                currentPage = .main
            }) {
                HStack(spacing: 8) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 14, weight: .medium))
                    Text("返回")
                        .font(.system(size: 14, weight: .medium))
                }
                .foregroundColor(.blue)
            }
            .buttonStyle(PlainButtonStyle())
            
            Spacer()
            
            Text("设置")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(primaryTextColor)
            
            Spacer()
            
            // 空占位，保持居中
            HStack(spacing: 8) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 14, weight: .medium))
                Text("返回")
                    .font(.system(size: 14, weight: .medium))
            }
            .opacity(0)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
    }
    
    // 设置内容
    private var settingsContentView: some View {
        VStack(spacing: 0) {
            // 语言设置
            settingsRow(
                title: "语言",
                subtitle: userSettings.appLanguage.displayName,
                icon: "globe",
                showChevron: true
            ) {
                // 切换语言逻辑
                toggleLanguage()
            }
            
            Divider()
                .padding(.leading, 60)
            
            // 本国货币选择
            settingsRow(
                title: "本国货币",
                subtitle: getCurrencyDisplayName(userSettings.baseCurrency),
                icon: "house.circle",
                showChevron: true
            ) {
                withAnimation(.easeInOut(duration: 0.2)) {
                    showingBaseCurrencySubmenu.toggle()
                }
            }
            
            Divider()
                .padding(.leading, 60)
            
            // 监听货币选择
            settingsRow(
                title: "监听货币",
                subtitle: getWatchedCurrenciesDisplayName(),
                icon: "eye.circle",
                showChevron: true
            ) {
                withAnimation(.easeInOut(duration: 0.2)) {
                    showingWatchedCurrencySubmenu.toggle()
                }
            }
            
            Divider()
                .padding(.leading, 60)
            
            // 外观设置
            settingsRow(
                title: "外观",
                subtitle: "跟随系统",
                icon: "paintbrush",
                showChevron: false
            ) {
                // 外观设置逻辑
            }
            
            Divider()
                .padding(.leading, 60)
            
            // 快捷键设置
            settingsRow(
                title: "快捷键",
                subtitle: "⌘⇧C",
                icon: "keyboard",
                showChevron: true
            ) {
                // 快捷键设置逻辑 - 可以后续扩展
            }
            
            Divider()
                .padding(.leading, 60)
            
            // 小数点位数
            settingsRow(
                title: "小数点位数",
                subtitle: "2位",
                icon: "number",
                showChevron: true
            ) {
                // 小数点设置逻辑
            }
        }
        .padding(.top, 8)
    }
    
    // MARK: - Base Currency Submenu Overlay
    private var baseCurrencySubmenuOverlay: some View {
        HStack(spacing: 0) {
            // 左侧透明区域（可点击关闭菜单）
            Rectangle()
                .fill(Color.clear)
                .contentShape(Rectangle())
                .onTapGesture {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        showingBaseCurrencySubmenu = false
                    }
                }
            
            // 右侧货币菜单
            VStack(spacing: 0) {
                // 菜单标题
                HStack {
                    Text("选择本国货币")
                        .font(.headline)
                        .foregroundColor(primaryTextColor)
                    Spacer()
                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            showingBaseCurrencySubmenu = false
                        }
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.gray)
                            .font(.system(size: 16))
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color(NSColor.controlBackgroundColor))
                
                Divider()
                
                // 货币选项列表
                ScrollView {
                    VStack(spacing: 0) {
                        ForEach(popularCurrenciesWithFlags, id: \.code) { currency in
                            baseCurrencySubmenuRow(currency: currency)
                            
                            if currency.code != popularCurrenciesWithFlags.last?.code {
                                Divider()
                                    .padding(.leading, 44)
                            }
                        }
                    }
                }
                .frame(maxHeight: 320)
            }
            .frame(width: 280)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(colorScheme == .dark ? Color(NSColor.controlBackgroundColor) : Color.white)
                    .shadow(color: .black.opacity(0.2), radius: 12, x: -2, y: 4)
            )
            .padding(.trailing, 20)
            .padding(.top, 80) // 调整菜单位置
        }
        .transition(.asymmetric(
            insertion: .move(edge: .trailing).combined(with: .opacity),
            removal: .move(edge: .trailing).combined(with: .opacity)
        ))
    }
    
    // 本国货币子菜单行
    private func baseCurrencySubmenuRow(currency: CurrencyWithFlag) -> some View {
        Button(action: {
            userSettings.baseCurrency = currency.code
            withAnimation(.easeInOut(duration: 0.2)) {
                showingBaseCurrencySubmenu = false
            }
        }) {
            HStack(spacing: 12) {
                // 国旗
                Text(currency.flag)
                    .font(.system(size: 20))
                    .frame(width: 28, height: 20)
                
                // 货币信息
                VStack(alignment: .leading, spacing: 1) {
                    Text(currency.name)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(primaryTextColor)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    Text(currency.code)
                        .font(.system(size: 12))
                        .foregroundColor(secondaryTextColor)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                
                // 选中标记
                if currency.code == userSettings.baseCurrency {
                    Image(systemName: "checkmark")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.blue)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .contentShape(Rectangle())
        }
        .buttonStyle(PlainButtonStyle())
        .background(
            Rectangle()
                .fill(currency.code == userSettings.baseCurrency ? 
                      Color.blue.opacity(0.1) : Color.clear)
        )
    }
    
    // MARK: - Watched Currency Submenu Overlay
    private var watchedCurrencySubmenuOverlay: some View {
        HStack(spacing: 0) {
            // 左侧透明区域（可点击关闭菜单）
            Rectangle()
                .fill(Color.clear)
                .contentShape(Rectangle())
                .onTapGesture {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        showingWatchedCurrencySubmenu = false
                    }
                }
            
            // 右侧货币菜单
            VStack(spacing: 0) {
                // 菜单标题
                HStack {
                    Text("选择监听货币")
                        .font(.headline)
                        .foregroundColor(primaryTextColor)
                    Spacer()
                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            showingWatchedCurrencySubmenu = false
                        }
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.gray)
                            .font(.system(size: 16))
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color(NSColor.controlBackgroundColor))
                
                Divider()
                
                // 货币选项列表
                ScrollView {
                    VStack(spacing: 0) {
                        ForEach(popularCurrenciesWithFlags, id: \.code) { currency in
                            watchedCurrencySubmenuRow(currency: currency)
                            
                            if currency.code != popularCurrenciesWithFlags.last?.code {
                                Divider()
                                    .padding(.leading, 44)
                            }
                        }
                    }
                }
                .frame(maxHeight: 320)
            }
            .frame(width: 280)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(colorScheme == .dark ? Color(NSColor.controlBackgroundColor) : Color.white)
                    .shadow(color: .black.opacity(0.2), radius: 12, x: -2, y: 4)
            )
            .padding(.trailing, 20)
            .padding(.top, 120) // 调整菜单位置（比本国货币菜单低一些）
        }
        .transition(.asymmetric(
            insertion: .move(edge: .trailing).combined(with: .opacity),
            removal: .move(edge: .trailing).combined(with: .opacity)
        ))
    }
    
    // 监听货币子菜单行
    private func watchedCurrencySubmenuRow(currency: CurrencyWithFlag) -> some View {
        Button(action: {
            // 多选逻辑：切换选中状态
            if userSettings.watchedCurrencies.contains(currency.code) {
                userSettings.removeWatchedCurrency(currency.code)
            } else {
                userSettings.addWatchedCurrency(currency.code)
            }
        }) {
            HStack(spacing: 12) {
                // 国旗
                Text(currency.flag)
                    .font(.system(size: 20))
                    .frame(width: 28, height: 20)
                
                // 货币信息
                VStack(alignment: .leading, spacing: 1) {
                    Text(currency.name)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(primaryTextColor)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    Text(currency.code)
                        .font(.system(size: 12))
                        .foregroundColor(secondaryTextColor)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                
                // 选中标记
                if userSettings.watchedCurrencies.contains(currency.code) {
                    Image(systemName: "checkmark")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.blue)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .contentShape(Rectangle())
        }
        .buttonStyle(PlainButtonStyle())
        .background(
            Rectangle()
                .fill(userSettings.watchedCurrencies.contains(currency.code) ? 
                      Color.blue.opacity(0.1) : Color.clear)
        )
    }
    
    // 设置行组件
    private func settingsRow(
        title: String,
        subtitle: String,
        icon: String,
        showChevron: Bool = true,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 16) {
                // 图标
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.blue)
                    .frame(width: 24, height: 24)
                
                // 文字内容
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(primaryTextColor)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    Text(subtitle)
                        .font(.system(size: 13))
                        .foregroundColor(secondaryTextColor)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                
                if showChevron {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(tertiaryTextColor)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(PlainButtonStyle())
    }
    

    
    // MARK: - Helper Methods
    
    private func toggleLanguage() {
        withAnimation(.easeInOut(duration: 0.2)) {
            switch userSettings.appLanguage {
            case .chinese:
                userSettings.appLanguage = .english
            case .english:
                userSettings.appLanguage = .chinese
            }
            // 同步到语言管理器
            LanguageManager.shared.currentLanguage = userSettings.appLanguage
        }
    }
    
    private func getCurrencyDisplayName(_ code: String) -> String {
        if let currency = Currency.currency(for: code) {
            return "\(currency.symbol) \(currency.name)"
        }
        return code
    }
    
    private func getWatchedCurrenciesDisplayName() -> String {
        if userSettings.watchedCurrencies.isEmpty {
            return "未选择"
        } else if userSettings.watchedCurrencies.count == 1 {
            return getCurrencyDisplayName(userSettings.watchedCurrencies.first!)
        } else {
            return "\(userSettings.watchedCurrencies.count) 种货币"
        }
    }
    
    // 带国旗的货币数据结构
    struct CurrencyWithFlag {
        let code: String
        let name: String
        let flag: String
    }
    
    private var popularCurrenciesWithFlags: [CurrencyWithFlag] {
        [
            CurrencyWithFlag(code: "CNY", name: "人民币", flag: "🇨🇳"),
            CurrencyWithFlag(code: "USD", name: "美元", flag: "🇺🇸"),
            CurrencyWithFlag(code: "EUR", name: "欧元", flag: "🇪🇺"),
            CurrencyWithFlag(code: "JPY", name: "日元", flag: "🇯🇵"),
            CurrencyWithFlag(code: "GBP", name: "英镑", flag: "🇬🇧"),
            CurrencyWithFlag(code: "HKD", name: "港币", flag: "🇭🇰"),
            CurrencyWithFlag(code: "KRW", name: "韩元", flag: "🇰🇷"),
            CurrencyWithFlag(code: "SGD", name: "新币", flag: "🇸🇬"),
            CurrencyWithFlag(code: "AUD", name: "澳元", flag: "🇦🇺"),
            CurrencyWithFlag(code: "CAD", name: "加元", flag: "🇨🇦"),
            CurrencyWithFlag(code: "CHF", name: "瑞士法郎", flag: "🇨🇭"),
            CurrencyWithFlag(code: "SEK", name: "瑞典克朗", flag: "🇸🇪")
        ]
    }
    
    private var popularCurrencies: [Currency] {
        [
            Currency(code: "CNY", name: "人民币", symbol: "¥"),
            Currency(code: "USD", name: "美元", symbol: "$"),
            Currency(code: "EUR", name: "欧元", symbol: "€"),
            Currency(code: "JPY", name: "日元", symbol: "¥"),
            Currency(code: "GBP", name: "英镑", symbol: "£"),
            Currency(code: "HKD", name: "港币", symbol: "HK$"),
            Currency(code: "KRW", name: "韩元", symbol: "₩"),
            Currency(code: "SGD", name: "新币", symbol: "S$")
        ]
    }
    
    // 顶部标题区域
    private var topHeaderView: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("FastCurrency")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(primaryTextColor)
                
                Text("快捷汇率转换器")
                    .font(.caption)
                    .foregroundColor(secondaryTextColor)
            }
            
            Spacer()
            
            HStack(spacing: 12) {
                modernButton(systemName: "arrow.clockwise", color: .blue) {
                    converter.refreshRates()
                }
                .help("刷新汇率")
                
                modernButton(systemName: "gear", color: .gray) {
                    currentPage = .settings
                }
                .help("设置")
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
    }
    
    // 输入区域
    private var inputSectionView: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "textformat.alt")
                    .foregroundColor(.blue)
                    .font(.system(size: 14, weight: .medium))
                
                Text("输入金额和货币")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(primaryTextColor)
            }
            
            HStack {
                TextField("输入如: 100 美元, $100, 100 USD", text: $inputText, prompt: Text("输入如: 100 美元, $100, 100 USD").foregroundColor(placeholderTextColor))
                    .textFieldStyle(PlainTextFieldStyle())
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(primaryTextColor)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(inputBackgroundColor)
                            .overlay(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .stroke(inputBorderColor, lineWidth: 1)
                            )
                    )
                    .onSubmit {
                        converter.convertFromInput(inputText)
                    }
                    .onChange(of: inputText) { newValue in
                        converter.convertFromInput(newValue)
                    }
                    .focused($isInputFieldFocused)
                
                if !inputText.isEmpty {
                    Button(action: {
                        inputText = ""
                        converter.conversionResults = []
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(secondaryTextColor)
                            .font(.system(size: 16))
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 16)
    }
    
    // 转换结果区域
    private var resultsSectionView: some View {
        VStack(alignment: .leading, spacing: 0) {
            if !converter.conversionResults.isEmpty || converter.isConverting {
                HStack {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                        .foregroundColor(.green)
                        .font(.system(size: 14, weight: .medium))
                    
                    Text("转换结果")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(primaryTextColor)
                    
                    Spacer()
                    
                    if !converter.conversionResults.isEmpty {
                        Button(action: {
                            converter.copyAllResults()
                        }) {
                            HStack(spacing: 4) {
                                Image(systemName: "doc.on.doc")
                                    .font(.system(size: 12))
                                Text("复制")
                                    .font(.system(size: 12, weight: .medium))
                            }
                            .foregroundColor(.blue)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(Color.blue.opacity(0.2))
                            )
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 12)
            }
            
            ScrollView {
                LazyVStack(spacing: 8) {
                    if converter.isConverting {
                        conversionLoadingView
                    } else if converter.conversionResults.isEmpty && !inputText.isEmpty {
                        conversionErrorView
                    } else {
                        ForEach(converter.conversionResults, id: \.targetCurrency.code) { result in
                            ModernConversionResultCard(result: result)
                        }
                    }
                }
                .padding(.horizontal, 20)
            }
            .frame(maxHeight: 280)
        }
    }
    
    // 加载视图
    private var conversionLoadingView: some View {
        HStack(spacing: 12) {
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle(tint: .blue))
                .scaleEffect(0.8)
            
            Text("正在转换...")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(secondaryTextColor)
        }
        .padding(.vertical, 20)
    }
    
    // 错误视图
    private var conversionErrorView: some View {
        VStack(spacing: 8) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 24))
                .foregroundColor(.orange)
            
            Text("无法解析输入格式")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(primaryTextColor)
            
            Text("请尝试: 100 美元, $100, 100 USD")
                .font(.system(size: 12))
                .foregroundColor(secondaryTextColor)
        }
        .padding(.vertical, 20)
    }
    
    // 底部状态栏
    private var bottomStatusView: some View {
        HStack {
            HStack(spacing: 6) {
                Circle()
                    .fill(exchangeService.lastUpdated != nil ? Color.green : Color.orange)
                    .frame(width: 8, height: 8)
                
                if let lastUpdated = exchangeService.lastUpdated {
                    Text("更新于 \(lastUpdated, formatter: timeFormatter)")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(tertiaryTextColor)
                } else {
                    Text("正在获取汇率...")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(tertiaryTextColor)
                }
            }
            
            Spacer()
            
            HStack(spacing: 8) {
                Text("API: ExchangeRate")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(tertiaryTextColor)
                
                if exchangeService.isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: tertiaryTextColor))
                        .scaleEffect(0.6)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(statusBarBackgroundColor)
    }
    
    // 现代按钮样式
    private func modernButton(systemName: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(color)
                .frame(width: 32, height: 32)
                .background(
                    Circle()
                        .fill(color.opacity(0.15))
                        .overlay(
                            Circle()
                                .stroke(color.opacity(0.3), lineWidth: 1)
                        )
                )
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private var timeFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter
    }
    
    // MARK: - Color Scheme Support
    
    private var backgroundGradient: LinearGradient {
        if colorScheme == .dark {
            return LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.12, green: 0.15, blue: 0.25),
                    Color(red: 0.08, green: 0.10, blue: 0.18)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        } else {
            return LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.98, green: 0.98, blue: 1.0),
                    Color(red: 0.95, green: 0.96, blue: 0.98)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }
    
    private var primaryTextColor: Color {
        colorScheme == .dark ? .white : Color(red: 0.1, green: 0.1, blue: 0.15)
    }
    
    private var secondaryTextColor: Color {
        colorScheme == .dark ? .white.opacity(0.8) : Color(red: 0.3, green: 0.3, blue: 0.4)
    }
    
    private var tertiaryTextColor: Color {
        colorScheme == .dark ? .white.opacity(0.6) : Color(red: 0.5, green: 0.5, blue: 0.6)
    }
    
    private var placeholderTextColor: Color {
        colorScheme == .dark ? .white.opacity(0.9) : Color(red: 0.6, green: 0.6, blue: 0.7)
    }
    
    private var inputBackgroundColor: Color {
        colorScheme == .dark ? Color.white.opacity(0.1) : Color.white.opacity(0.8)
    }
    
    private var inputBorderColor: Color {
        colorScheme == .dark ? Color.white.opacity(0.2) : Color.gray.opacity(0.3)
    }
    
    private var statusBarBackgroundColor: Color {
        colorScheme == .dark ? Color.black.opacity(0.2) : Color.white.opacity(0.3)
    }
    

}

struct ModernConversionResultCard: View {
    let result: ConversionResult
    @State private var isHovered = false
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        HStack(spacing: 16) {
            // 货币国旗和代码
            VStack(spacing: 4) {
                Text(getCurrencyFlag(result.targetCurrency.code))
                    .font(.system(size: 32))
                    .frame(width: 50, height: 50)
                    .background(
                        Circle()
                            .fill(currencyColor.opacity(0.2))
                            .overlay(
                                Circle()
                                    .stroke(currencyColor.opacity(0.4), lineWidth: 1)
                            )
                    )
                
                Text(result.targetCurrency.code)
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundColor(cardSecondaryTextColor)
            }
            
            // 转换结果
            VStack(alignment: .leading, spacing: 4) {
                Text(formattedAmount)
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundColor(cardPrimaryTextColor)
                
                Text(result.targetCurrency.name)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(cardSecondaryTextColor)
                
                Text("1 \(result.originalCurrency.code) = \(formattedRate)")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(cardTertiaryTextColor)
            }
            
            Spacer()
            
            // 操作按钮
            VStack(spacing: 8) {
                Button(action: {
                    CurrencyConverter.shared.copyResult(result)
                }) {
                    Image(systemName: "doc.on.doc")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.blue)
                        .frame(width: 28, height: 28)
                        .background(
                            Circle()
                                .fill(Color.blue.opacity(isHovered ? 0.3 : 0.15))
                                .overlay(
                                    Circle()
                                        .stroke(Color.blue.opacity(0.4), lineWidth: 1)
                                )
                        )
                }
                .buttonStyle(PlainButtonStyle())
                .help("复制结果")
                
                // 趋势指示器 (可以后续添加汇率变化)
                Image(systemName: "chart.line.uptrend.xyaxis")
                    .font(.system(size: 12))
                    .foregroundColor(.green.opacity(0.7))
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(cardBackgroundGradient)
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(cardBorderColor, lineWidth: 1)
                )
        )
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.2)) {
                isHovered = hovering
            }
        }
    }
    
    // 获取货币对应的国旗
    private func getCurrencyFlag(_ currencyCode: String) -> String {
        switch currencyCode {
        case "CNY": return "🇨🇳"
        case "USD": return "🇺🇸"
        case "EUR": return "🇪🇺"
        case "JPY": return "🇯🇵"
        case "GBP": return "🇬🇧"
        case "HKD": return "🇭🇰"
        case "KRW": return "🇰🇷"
        case "SGD": return "🇸🇬"
        case "AUD": return "🇦🇺"
        case "CAD": return "🇨🇦"
        case "CHF": return "🇨🇭"
        case "SEK": return "🇸🇪"
        case "NOK": return "🇳🇴"
        case "DKK": return "🇩🇰"
        case "PLN": return "🇵🇱"
        case "CZK": return "🇨🇿"
        case "HUF": return "🇭🇺"
        case "RUB": return "🇷🇺"
        case "INR": return "🇮🇳"
        case "THB": return "🇹🇭"
        case "MYR": return "🇲🇾"
        case "IDR": return "🇮🇩"
        case "PHP": return "🇵🇭"
        case "VND": return "🇻🇳"
        case "BRL": return "🇧🇷"
        case "MXN": return "🇲🇽"
        case "ARS": return "🇦🇷"
        case "CLP": return "🇨🇱"
        case "ZAR": return "🇿🇦"
        case "TRY": return "🇹🇷"
        case "ILS": return "🇮🇱"
        case "SAR": return "🇸🇦"
        case "AED": return "🇦🇪"
        case "EGP": return "🇪🇬"
        case "NZD": return "🇳🇿"
        default: return "🌍" // 默认地球图标
        }
    }
    
    private var currencyColor: Color {
        switch result.targetCurrency.code {
        case "CNY":
            return .red
        case "JPY":
            return .orange
        case "USD":
            return .green
        case "EUR":
            return .blue
        case "GBP":
            return .purple
        case "KRW":
            return .pink
        default:
            return .gray
        }
    }
    
    private var formattedAmount: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        
        return formatter.string(from: NSNumber(value: result.convertedAmount)) ?? String(format: "%.2f", result.convertedAmount)
    }
    
    private var formattedRate: String {
        return String(format: "%.4f", result.rate)
    }
    
    // MARK: - Card Color Support
    
    private var symbolTextColor: Color {
        .white // Symbol always white for good contrast
    }
    
    private var cardPrimaryTextColor: Color {
        colorScheme == .dark ? .white : Color(red: 0.1, green: 0.1, blue: 0.15)
    }
    
    private var cardSecondaryTextColor: Color {
        colorScheme == .dark ? .white.opacity(0.8) : Color(red: 0.3, green: 0.3, blue: 0.4)
    }
    
    private var cardTertiaryTextColor: Color {
        colorScheme == .dark ? .white.opacity(0.6) : Color(red: 0.5, green: 0.5, blue: 0.6)
    }
    
    private var cardBackgroundGradient: LinearGradient {
        if colorScheme == .dark {
            return LinearGradient(
                gradient: Gradient(colors: [
                    Color.white.opacity(isHovered ? 0.12 : 0.08),
                    Color.white.opacity(isHovered ? 0.08 : 0.04)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        } else {
            return LinearGradient(
                gradient: Gradient(colors: [
                    Color.white.opacity(isHovered ? 0.9 : 0.7),
                    Color.white.opacity(isHovered ? 0.7 : 0.5)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }
    
    private var cardBorderColor: Color {
        colorScheme == .dark ? Color.white.opacity(0.15) : Color.gray.opacity(0.2)
    }
}

#Preview {
    MenuBarView()
}
