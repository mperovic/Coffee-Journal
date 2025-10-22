//
//  NavigationShell.swift
//  Coffee Journal
//
//  Created by Miroslav Perovic on 23. 9. 2025..
//

import SwiftUI
import SwiftData

struct NavigationShell: View {
    var body: some View {
        #if os(macOS) || os(iOS)
        MainContainer()
        #else
        // iPadOS spada u iOS target, ali ostavljamo isti UI za iPadOS/iOS
        MainContainer()
        #endif
    }
}

private struct MainContainer: View {
    var body: some View {
        #if os(macOS) || os(iPadOS)
        NavigationSplitView {
            Sidebar()
        } detail: {
            EntriesBrowserView()
        }
        #else
        TabView {
            NavigationStack { EntriesBrowserView() }
                .tabItem { Label("Entries", systemImage: "list.bullet") }
            NavigationStack { MasterListsHub() }
                .tabItem { Label("Master Lists", systemImage: "square.stack.3d.up") }
        }
        #endif
    }
}

private struct Sidebar: View {
    var body: some View {
        List {
            NavigationLink(destination: EntriesBrowserView()) {
                Label("Entries", systemImage: "list.bullet")
            }
            Section("Master Lists") {
                NavigationLink("Coffee", destination: CoffeeListView())
                NavigationLink("Variety", destination: VarietyListView())
                NavigationLink("Process", destination: ProcessListView())
                NavigationLink("Origin", destination: OriginTagListView())
                NavigationLink("Method", destination: MethodTagListView())
                NavigationLink("Paired With", destination: PairingTagListView())
            }
        }
        .navigationTitle("Coffee Journal")
    }
}

private struct MasterListsHub: View {
    var body: some View {
        List {
            Section("Master Lists") {
                NavigationLink("Coffee", destination: CoffeeListView())
                NavigationLink("Variety", destination: VarietyListView())
                NavigationLink("Process", destination: ProcessListView())
                NavigationLink("Origin", destination: OriginTagListView())
                NavigationLink("Method", destination: MethodTagListView())
                NavigationLink("Paired With", destination: PairingTagListView())
            }
        }
        .navigationTitle("Master Lists")
    }
}
