//
//  ContentView.swift
//  Homework002
//
//  Created by sovanara  on 19/8/25.
//

import SwiftUI

struct ContentView: View {
    
    private var allSymbols: [[String]] = [
        ["C", "+/-", "%", "÷"],
        ["7", "8", "9", "×"],
        ["4", "5", "6", "-"],
        ["1", "2", "3", "+"],
        ["0", ".", "="]
    ]
    @State private var display = "0"
    @State private var currentInput = ""
    @State private var currentOperator: String?
    @State private var previousValue: Double?
    @State private var waitingForNewInput = false
    
    var body: some View {
        VStack {
            HStack {
                VStack {
                    Text(display)
                        .font(.system(size: 25, weight: .semibold))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .foregroundStyle(.orange)
                    Spacer()
                }
                
                VStack {
                    Group{
                        Text(currentOperator ?? "")
                            .font(.headline)
                            .foregroundColor(.mint)
                            .frame(maxWidth: .infinity, alignment: .trailing)
                        
                        Spacer()
                        
                        Text(currentInput.isEmpty ? "0" : currentInput)
                            .font(.system(size: 35))
                    }
                    .frame(maxWidth: .infinity, alignment: .trailing)
                }
            }.padding()
            
            VStack(spacing: 10) {
                ForEach(allSymbols, id: \.self) { row in
                    HStack(spacing: 10) {
                        ForEach(row, id: \.self) { symbol in
                            Button(action: {
                                handleTap(symbol)
                            }) {
                                Text(symbol)
                                    .font(.title)
                                    .frame(
                                        width: symbol == "0" ? 200 : 95,
                                        height: 120
                                    )
                                    .background(buttonBackground(for: symbol))
                                    .foregroundColor(buttonForeground(for: symbol))
                            }
                        }
                    }
                }
            }
            .padding()
        }
    }
    
    func buttonBackground(for symbol: String) -> Color {
        if symbol == "=" {
            return .blue
        } else if ["C", "+/-", "%", "÷", "×", "-", "+"].contains(symbol) {
            return Color.gray.opacity(0.2)
        } else {
            return Color.gray.opacity(0.1)
        }
    }

    func buttonForeground(for symbol: String) -> Color {
        if symbol == "C" {
            return .blue
        } else if symbol == "=" {
            return .white
        } else {
            return .black
        }
    }
    
    func handleTap(_ symbol: String) {
        switch symbol {
        case "0"..."9":
            if waitingForNewInput {
                currentInput = symbol
                waitingForNewInput = false
            } else {
                if currentInput == "0" && symbol == "0" {
                    return
                }
                if currentInput == "0" {
                    currentInput = symbol
                } else {
                    currentInput += symbol
                }
            }
            
        case ".":
            if waitingForNewInput {
                currentInput = "0."
                waitingForNewInput = false
            } else if !currentInput.contains(".") {
                if currentInput.isEmpty || currentInput == "0" {
                    currentInput = "0."
                } else {
                    currentInput += "."
                }
            }
            
        case "C":
            display = "0"
            currentInput = ""
            previousValue = nil
            currentOperator = nil
            waitingForNewInput = false
            
        case "+", "-", "×", "÷":
            if let prev = previousValue, let op = currentOperator, !waitingForNewInput {
                let current = Double(currentInput) ?? 0
                let result = performCalculation(prev, current, op)
                previousValue = result
            } else if !currentInput.isEmpty && !waitingForNewInput {
                let value = Double(currentInput) ?? 0
                previousValue = value
            } else if waitingForNewInput && previousValue != nil {
                    
            } else if previousValue == nil {
                previousValue = 0
            }
            
            currentOperator = symbol
            waitingForNewInput = true
            
        case "=":
            if let prev = previousValue,
               let op = currentOperator {
                let current = Double(currentInput) ?? 0
                let result = performCalculation(prev, current, op)
                
                display = formatResult(result)
                previousValue = result
                currentInput = ""
                currentOperator = symbol
                waitingForNewInput = true
            }
            
        case "+/-":
            if !currentInput.isEmpty {
                if let value = Double(currentInput) {
                    let result = -value
                    currentInput = formatResult(result)
                }
            } else if let prev = previousValue {
                let result = -prev
                previousValue = result
                display = formatResult(result)
            }
            
        case "%":
            if !currentInput.isEmpty, let value = Double(currentInput) {
                let result: Double
                if let prev = previousValue, currentOperator != nil {
                    result = prev * (value / 100)
                } else {
                    result = value / 100
                }
                currentInput = formatResult(result)
            }
            
        default:
            break
        }
    }
    
    func performCalculation(_ prev: Double, _ current: Double, _ operation: String) -> Double {
        switch operation {
        case "+": return prev + current
        case "-": return prev - current
        case "×": return prev * current
        case "÷": return current != 0 ? prev / current : 0
        default: return current
        }
    }
    
    func formatResult(_ value: Double) -> String {
        if value.truncatingRemainder(dividingBy: 1) == 0 {
            return String(Int(value))
        } else {
            return String(format: "%.2f", value)
        }
    }}

#Preview {
    ContentView()
}
