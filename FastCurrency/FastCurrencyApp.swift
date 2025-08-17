//
//  FastCurrencyApp.swift
//  FastCurrency
//
//  Created by 申学 on 2025/8/17.
//

import SwiftUI
import AppKit

@main
struct FastCurrencyApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        Settings {
            SettingsView()
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem?
    var popover: NSPopover?
    private let hotKeyManager = HotKeyManager.shared
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        // 创建菜单栏图标
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        
        if let button = statusItem?.button {
            button.image = NSImage(systemSymbolName: "dollarsign.circle", accessibilityDescription: "FastCurrency")
            button.action = #selector(togglePopover)
            button.target = self
            
            // 添加右键菜单
            let menu = NSMenu()
            menu.addItem(NSMenuItem(title: "打开设置", action: #selector(openSettings), keyEquivalent: ""))
            menu.addItem(NSMenuItem.separator())
            menu.addItem(NSMenuItem(title: "退出", action: #selector(quit), keyEquivalent: "q"))
            button.menu = menu
        }
        
        // 创建弹窗
        popover = NSPopover()
        popover?.contentSize = NSSize(width: 420, height: 500)
        popover?.behavior = .transient
        
        let hostingController = NSHostingController(rootView: MenuBarView())
        popover?.contentViewController = hostingController
        
        // 隐藏 Dock 图标
        NSApp.setActivationPolicy(.accessory)
    }
    
    @objc func togglePopover() {
        guard let button = statusItem?.button else { return }
        
        if let popover = popover {
            if popover.isShown {
                popover.performClose(nil)
            } else {
                popover.show(relativeTo: button.bounds, of: button, preferredEdge: NSRectEdge.minY)
                // 激活应用程序以便接收键盘输入
                NSApp.activate(ignoringOtherApps: true)
                
                // 自动聚焦到输入框
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    if let hostingController = popover.contentViewController as? NSHostingController<MenuBarView> {
                        hostingController.view.window?.makeFirstResponder(hostingController.view)
                    }
                }
            }
        }
    }
    
    @objc func openSettings() {
        NSApp.sendAction(Selector(("showPreferencesWindow:")), to: nil, from: nil)
    }
    
    @objc func quit() {
        NSApp.terminate(nil)
    }
}
