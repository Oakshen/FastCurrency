//
//  HotKeyManager.swift
//  FastCurrency
//
//  Created by 申学 on 2025/8/17.
//

import Foundation
import Carbon
import AppKit

class HotKeyManager {
    static let shared = HotKeyManager()
    
    private var hotKeyRef: EventHotKeyRef?
    private var eventHandler: EventHandlerRef?
    
    private init() {
        setupGlobalHotKey()
    }
    
    deinit {
        removeHotKey()
    }
    
    private func setupGlobalHotKey() {
        // 设置全局快捷键 Cmd+Shift+C
        let hotKeyID = EventHotKeyID(signature: OSType(0x46617374), id: 1) // 'Fast'
        let keyCode = UInt32(kVK_ANSI_C) // C键
        let modifiers = UInt32(cmdKey | shiftKey)
        
        var eventType = EventTypeSpec()
        eventType.eventClass = OSType(kEventClassKeyboard)
        eventType.eventKind = OSType(kEventHotKeyPressed)
        
        let eventHandlerCallback: EventHandlerProcPtr = { (nextHandler, theEvent, userData) -> OSStatus in
            // 调用快捷键处理逻辑
            HotKeyManager.shared.handleHotKey()
            return noErr
        }
        
        InstallEventHandler(GetApplicationEventTarget(), eventHandlerCallback, 1, &eventType, nil, &eventHandler)
        RegisterEventHotKey(keyCode, modifiers, hotKeyID, GetApplicationEventTarget(), 0, &hotKeyRef)
    }
    
    private func removeHotKey() {
        if let hotKeyRef = hotKeyRef {
            UnregisterEventHotKey(hotKeyRef)
        }
        if let eventHandler = eventHandler {
            RemoveEventHandler(eventHandler)
        }
    }
    
    private func handleHotKey() {
        DispatchQueue.main.async {
            // 切换菜单栏弹窗显示状态
            if let appDelegate = NSApp.delegate as? AppDelegate {
                appDelegate.togglePopover()
            }
        }
    }
}
