//
//  InputParser.swift
//  FastCurrency
//
//  Created by 申学 on 2025/8/17.
//

import Foundation

struct InputParser {
    
    struct ParsedInput {
        let amount: Double
        let currency: String
        let originalText: String
    }
    
    static func parseInput(_ input: String) -> ParsedInput? {
        let trimmedInput = input.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // 尝试各种解析模式
        if let result = parseWithCurrencyFirst(trimmedInput) {
            return result
        }
        
        if let result = parseWithCurrencyLast(trimmedInput) {
            return result
        }
        
        if let result = parseWithSymbol(trimmedInput) {
            return result
        }
        
        return nil
    }
    
    // 解析 "100 美元" 或 "100 USD" 格式
    private static func parseWithCurrencyLast(_ input: String) -> ParsedInput? {
        let components = input.components(separatedBy: .whitespaces)
        guard components.count >= 2 else { return nil }
        
        let amountString = components[0]
        let currencyString = components.dropFirst().joined(separator: " ")
        
        guard let amount = Double(amountString) else { return nil }
        
        // 尝试匹配货币代码或名称
        if let currency = matchCurrency(currencyString) {
            return ParsedInput(amount: amount, currency: currency, originalText: input)
        }
        
        return nil
    }
    
    // 解析 "美元 100" 或 "USD 100" 格式
    private static func parseWithCurrencyFirst(_ input: String) -> ParsedInput? {
        let components = input.components(separatedBy: .whitespaces)
        guard components.count >= 2 else { return nil }
        
        let currencyString = components[0]
        let amountString = components.dropFirst().joined(separator: "")
        
        guard let amount = Double(amountString) else { return nil }
        
        if let currency = matchCurrency(currencyString) {
            return ParsedInput(amount: amount, currency: currency, originalText: input)
        }
        
        return nil
    }
    
    // 解析带货币符号的格式，如 "$100" 或 "¥100"
    private static func parseWithSymbol(_ input: String) -> ParsedInput? {
        // 定义货币符号映射
        let symbolMap: [String: String] = [
            "$": "USD",
            "¥": "CNY", // 默认人民币，如果需要日元可以通过其他方式区分
            "€": "EUR",
            "£": "GBP",
            "₩": "KRW",
            "HK$": "HKD",
            "S$": "SGD",
            "A$": "AUD",
            "C$": "CAD"
        ]
        
        for (symbol, currency) in symbolMap {
            if input.hasPrefix(symbol) {
                let amountString = String(input.dropFirst(symbol.count))
                if let amount = Double(amountString) {
                    return ParsedInput(amount: amount, currency: currency, originalText: input)
                }
            } else if input.hasSuffix(symbol) {
                let amountString = String(input.dropLast(symbol.count))
                if let amount = Double(amountString) {
                    return ParsedInput(amount: amount, currency: currency, originalText: input)
                }
            }
        }
        
        return nil
    }
    
    private static func matchCurrency(_ text: String) -> String? {
        let upperText = text.uppercased()
        
        // 首先尝试匹配货币代码
        for currency in Currency.supportedCurrencies {
            if currency.code == upperText {
                return currency.code
            }
        }
        
        // 然后尝试匹配货币名称
        let currencyNameMap: [String: String] = [
            "美元": "USD",
            "人民币": "CNY",
            "日元": "JPY",
            "欧元": "EUR",
            "英镑": "GBP",
            "韩元": "KRW",
            "港币": "HKD",
            "港元": "HKD",
            "新加坡元": "SGD",
            "澳元": "AUD",
            "澳币": "AUD",
            "加元": "CAD",
            "加币": "CAD"
        ]
        
        for (name, code) in currencyNameMap {
            if text.contains(name) {
                return code
            }
        }
        
        return nil
    }
}
