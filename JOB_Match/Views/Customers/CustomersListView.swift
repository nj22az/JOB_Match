// CustomersListView.swift
// List of all customers with their equipment.

import SwiftUI
import SwiftData

struct CustomersListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Customer.name) private var customers: [Customer]
    @State private var showingAddCustomer = false

    var body: some View {
        NavigationStack {
            List {
                ForEach(customers) { customer in
                    NavigationLink(destination: CustomerDetailView(customer: customer)) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(customer.name)
                            Text("\(customer.equipment.count) machine\(customer.equipment.count == 1 ? "" : "s")")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .onDelete(perform: deleteCustomers)
            }
            .navigationTitle("Customers")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button { showingAddCustomer = true } label: {
                        Label("Add", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddCustomer) {
                CustomerFormView()
            }
        }
    }

    private func deleteCustomers(offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(customers[index])
        }
    }
}
