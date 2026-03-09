//
//  ContentView.swift
//  flyer
//
//  Created by Farhan on 07/03/2026.
//

import SwiftUI
import SwiftData
import Combine

struct ContentView: View {
    @EnvironmentObject private var session: SessionManager
    @StateObject private var brandService: BrandService
    @Environment(\.modelContext) private var modelContext
    @Query private var items: [Item]

    init() {
        _brandService = StateObject(wrappedValue: BrandService())
    }

    var body: some View {
        Group {
            switch session.state {
            case .unauthenticated:
                LoginView(viewModel: AuthLoginViewModel())
            case .authenticated, .guest:
                NavigationStack {
                    Group {
                        if brandService.isLoading && brandService.brands.isEmpty {
                            ProgressView("Loading brands…")
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                        } else if let message = brandService.errorMessage, brandService.brands.isEmpty {
                            VStack(spacing: 12) {
                                Image(systemName: "exclamationmark.triangle")
                                    .imageScale(.large)
                                    .foregroundStyle(.secondary)
                                Text(message)
                                    .multilineTextAlignment(.center)
                                    .foregroundStyle(.secondary)
                                Button("Retry") { Task { await brandService.fetchBrands() } }
                            }
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .padding()
                        } else {
                            List {
                                ForEach(brandService.brands) { brand in
                                    NavigationLink(value: brand) {
                                        BrandRow(brand: brand)
                                    }
                                    .buttonStyle(.plain)
                                    .listRowSeparator(.hidden)
                                    .listRowBackground(Color.clear)
                                }
                            }
                            .listStyle(.plain)
                            .refreshable { await brandService.fetchBrands() }
                        }
                    }
                    .navigationTitle("Brands")
                    .toolbar {
                        ToolbarItem(placement: .primaryAction) {
                            Button(action: { Task { await brandService.fetchBrands() } }) {
                                Label("Refresh", systemImage: "arrow.clockwise")
                            }
                        }
                        ToolbarItem(placement: .cancellationAction) {
                            if case .authenticated = session.state {
                                Button("Sign Out") { session.signOut() }
                            }
                            if case .guest = session.state {
                                Button("Sign In") { session.signOut() }
                            }
                        }
                    }
                    .task { await brandService.fetchBrands() }
                    .animation(.default, value: brandService.brands)
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
