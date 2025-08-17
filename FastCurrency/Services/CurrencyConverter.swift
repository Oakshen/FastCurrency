//
//  CurrencyConverter.swift
//  FastCurrency
//
//  Created by 申学 on 2025/8/17.
//

import Foundation
import Combine
import AppKit

class CurrencyConverter: ObservableObject {
    static let shared = CurrencyConverter()
    
    @Published var conversionResults: [ConversionResult] = []
    @Published var isConverting = false
    @Published var lastInput: String = ""
    
    private let exchangeRateService = ExchangeRateService.shared
    private let userSettings = UserSettings.shared
    
    private init() {}
    
    func convertFromInput(_ input: String) {
        guard !input.isEmpty else {
            conversionResults = []
            return
        }
        
        lastInput = input
        isConverting = true
        
        // 解析输入
        guard let parsedInput = InputParser.parseInput(input) else {
            isConverting = false
            conversionResults = []
            return
        }
        
        var results: [ConversionResult] = []
        
        // 转换到基础货币
        if parsedInput.currency != userSettings.baseCurrency {
            if let convertedAmount = exchangeRateService.convert(
                amount: parsedInput.amount,
                from: parsedInput.currency,
                to: userSettings.baseCurrency
            ) {
                if let baseCurrency = Currency.currency(for: userSettings.baseCurrency),
                   let originalCurrency = Currency.currency(for: parsedInput.currency) {
                    let rate = convertedAmount / parsedInput.amount
                    results.append(ConversionResult(
                        originalAmount: parsedInput.amount,
                        originalCurrency: originalCurrency,
                        targetCurrency: baseCurrency,
                        convertedAmount: convertedAmount,
                        rate: rate
                    ))
                }
            }
        }
        
        // 转换到关注的货币
        for watchedCurrency in userSettings.watchedCurrencies {
            if watchedCurrency != parsedInput.currency {
                if let convertedAmount = exchangeRateService.convert(
                    amount: parsedInput.amount,
                    from: parsedInput.currency,
                    to: watchedCurrency
                ) {
                    if let targetCurrency = Currency.currency(for: watchedCurrency),
                       let originalCurrency = Currency.currency(for: parsedInput.currency) {
                        let rate = convertedAmount / parsedInput.amount
                        results.append(ConversionResult(
                            originalAmount: parsedInput.amount,
                            originalCurrency: originalCurrency,
                            targetCurrency: targetCurrency,
                            convertedAmount: convertedAmount,
                            rate: rate
                        ))
                    }
                }
            }
        }
        
        conversionResults = results
        isConverting = false
    }
    
    func refreshRates() {
        exchangeRateService.fetchExchangeRates()
    }
    
    func copyResult(_ result: ConversionResult) {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(result.formattedResult, forType: .string)
    }
    
    func copyAllResults() {
        let allResults = conversionResults.map { $0.formattedResult }.joined(separator: "\n")
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(allResults, forType: .string)
    }
}
