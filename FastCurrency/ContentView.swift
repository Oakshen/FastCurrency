//
//  ContentView.swift
//  FastCurrency
//
//  Created by 申学 on 2025/8/17.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "dollarsign.circle.fill")
                .font(.system(size: 80))
                .foregroundStyle(.tint)
            
            Text("FastCurrency")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text("快捷汇率转换器")
                .font(.title2)
                .foregroundColor(.secondary)
            
            VStack(alignment: .leading, spacing: 8) {
                Text("使用说明：")
                    .font(.headline)
                
                Text("• 点击菜单栏图标打开转换器")
                Text("• 使用快捷键 ⌘⇧C 快速呼出")
                Text("• 输入格式如：100 美元、$100、100 USD")
                Text("• 在设置中配置本国货币和关注货币")
            }
            .padding()
            .background(Color(NSColor.controlBackgroundColor))
            .cornerRadius(10)
            
            Button("打开设置") {
                NSApp.sendAction(Selector(("showPreferencesWindow:")), to: nil, from: nil)
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(40)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(NSColor.windowBackgroundColor))
    }
}

#Preview {
    ContentView()
}
