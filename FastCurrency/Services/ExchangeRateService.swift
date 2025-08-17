//
//  ExchangeRateService.swift
//  FastCurrency
//
//  Created by 申学 on 2025/8/17.
//

import Foundation
import Combine

class ExchangeRateService: ObservableObject {
    static let shared = ExchangeRateService()
    
    @Published var exchangeRates: [String: Double] = [:]
    @Published var lastUpdated: Date?
    @Published var isLoading = false
    
    // 使用免费的汇率API服务
    private let baseURL = "https://api.exchangerate-api.com/v4/latest"
    // 备用API服务
    private let backupURL = "https://open.er-api.com/v6/latest"
    
    private init() {
        // 加载缓存的汇率数据
        loadCachedRates()
        
        // 如果没有缓存数据，先设置默认汇率
        if exchangeRates.isEmpty {
            setupDefaultRates()
        }
        
        // 启动时更新汇率
        fetchExchangeRates()
    }
    
    private func setupDefaultRates() {
        // 默认汇率数据（基于USD），用于离线或API失败时
        exchangeRates = [
            "CNY": 7.2,
            "JPY": 147.5,
            "EUR": 0.85,
            "GBP": 0.75,
            "KRW": 1320.0,
            "HKD": 7.8,
            "SGD": 1.35,
            "AUD": 1.45,
            "CAD": 1.32
        ]
        lastUpdated = Date()
        print("使用默认汇率数据")
    }
    
    func fetchExchangeRates(baseCurrency: String = "USD") {
        isLoading = true
        
        // 首先尝试主要API
        fetchFromAPI(url: "\(baseURL)/\(baseCurrency)") { [weak self] success in
            if !success {
                // 如果失败，尝试备用API
                self?.fetchFromAPI(url: "\(self?.backupURL ?? "")/\(baseCurrency)") { _ in
                    // 如果两个都失败，至少结束loading状态
                    DispatchQueue.main.async {
                        self?.isLoading = false
                    }
                }
            }
        }
    }
    
    private func fetchFromAPI(url urlString: String, completion: @escaping (Bool) -> Void) {
        guard let url = URL(string: urlString) else {
            completion(false)
            return
        }
        
        var request = URLRequest(url: url)
        request.timeoutInterval = 10.0 // 10秒超时
        request.cachePolicy = .reloadIgnoringLocalCacheData
        
        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    print("汇率获取失败: \(error.localizedDescription)")
                    completion(false)
                    return
                }
                
                guard let data = data else {
                    print("没有收到数据")
                    completion(false)
                    return
                }
                
                // 打印原始数据以便调试
                if let jsonString = String(data: data, encoding: .utf8) {
                    print("收到的JSON数据: \(jsonString.prefix(200))...")
                }
                
                do {
                    let result = try JSONDecoder().decode(ExchangeRateResponse.self, from: data)
                    self?.exchangeRates = result.rates
                    self?.lastUpdated = Date()
                    self?.cacheRates()
                    self?.isLoading = false
                    print("汇率更新成功，共 \(result.rates.count) 种货币")
                    completion(true)
                } catch {
                    print("汇率数据解析失败: \(error.localizedDescription)")
                    completion(false)
                }
            }
        }.resume()
    }
    
    func convert(amount: Double, from: String, to: String) -> Double? {
        // 如果是相同货币，直接返回原金额
        if from == to {
            return amount
        }
        
        // 如果基础货币是USD
        if from == "USD" {
            return exchangeRates[to].map { amount * $0 }
        } else if to == "USD" {
            return exchangeRates[from].map { amount / $0 }
        } else {
            // 通过USD进行中转
            guard let fromRate = exchangeRates[from],
                  let toRate = exchangeRates[to] else {
                return nil
            }
            return amount / fromRate * toRate
        }
    }
    
    private func cacheRates() {
        if let data = try? JSONSerialization.data(withJSONObject: exchangeRates) {
            UserDefaults.standard.set(data, forKey: "cached_exchange_rates")
            UserDefaults.standard.set(lastUpdated, forKey: "last_updated")
        }
    }
    
    private func loadCachedRates() {
        if let data = UserDefaults.standard.data(forKey: "cached_exchange_rates"),
           let rates = try? JSONSerialization.jsonObject(with: data) as? [String: Double] {
            exchangeRates = rates
            lastUpdated = UserDefaults.standard.object(forKey: "last_updated") as? Date
        }
    }
}
