//
//  Currency.swift
//  FastCurrency
//
//  Created by 申学 on 2025/8/17.
//

import Foundation

struct Currency: Codable, Identifiable, Hashable {
    let id: UUID = UUID()
    let code: String
    let name: String
    let symbol: String
    
    private enum CodingKeys: String, CodingKey {
        case code, name, symbol
    }
    
    static let supportedCurrencies: [Currency] = [
        Currency(code: "USD", name: "美元", symbol: "$"),
        Currency(code: "CNY", name: "人民币", symbol: "¥"),
        Currency(code: "JPY", name: "日元", symbol: "¥"),
        Currency(code: "EUR", name: "欧元", symbol: "€"),
        Currency(code: "GBP", name: "英镑", symbol: "£"),
        Currency(code: "KRW", name: "韩元", symbol: "₩"),
        Currency(code: "HKD", name: "港币", symbol: "HK$"),
        Currency(code: "SGD", name: "新加坡元", symbol: "S$"),
        Currency(code: "AUD", name: "澳元", symbol: "A$"),
        Currency(code: "CAD", name: "加元", symbol: "C$")
    ]
    
    static func currency(for code: String) -> Currency? {
        return supportedCurrencies.first { $0.code == code }
    }
}

struct ExchangeRateResponse: Codable {
    let rates: [String: Double]
    let base: String
    let date: String
}

struct ConversionResult {
    let originalAmount: Double
    let originalCurrency: Currency
    let targetCurrency: Currency
    let convertedAmount: Double
    let rate: Double
    
    var formattedResult: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        
        let amountString = formatter.string(from: NSNumber(value: convertedAmount)) ?? String(format: "%.2f", convertedAmount)
        return "\(amountString) \(targetCurrency.name)"
    }
}
