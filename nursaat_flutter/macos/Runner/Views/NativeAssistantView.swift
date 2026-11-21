import SwiftUI

struct NativeAssistantView: View {
    @ObservedObject var state = AppState.shared
    @State private var inputText: String = ""
    
    var body: some View {
        let isDark = state.themeMode == "dark"
        let accentColor = Color.themeAccent(isDark: isDark)
        
        VStack(spacing: 0) {
            // Scrollable Chat Window
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        // Welcome Message
                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: "sparkles")
                                .font(.system(size: 16))
                                .foregroundColor(accentColor)
                                .padding(.top, 4)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                  Text("НұрСаат Көмекшісі")
                                    .font(.system(size: 14, weight: .bold))
                                Text("Әссәләму әлейкум! Мен исламдық дұға, зікір және шариғат бағытындағы сұрақтарыңызға сахих дереккөздермен жауап беремін. Не туралы білгіңіз келеді?")
                                    .font(.system(size: 13))
                                    .lineSpacing(4)
                            }
                            .padding()
                            .background(Color.primary.opacity(0.03))
                            .cornerRadius(12)
                            Spacer()
                        }
                        
                        ForEach(state.chatMessages) { msg in
                            HStack {
                                if msg.role == "user" {
                                    Spacer()
                                    Text(msg.content)
                                        .font(.system(size: 13))
                                        .padding()
                                        .background(accentColor)
                                        .foregroundColor(.white)
                                        .cornerRadius(12)
                                } else {
                                    HStack(alignment: .top, spacing: 10) {
                                        Image(systemName: "sparkles")
                                            .font(.system(size: 14))
                                            .foregroundColor(accentColor)
                                            .padding(.top, 4)
                                        
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(msg.content)
                                                .font(.system(size: 13))
                                                .lineSpacing(4)
                                        }
                                        .padding()
                                        .background(Color.primary.opacity(0.03))
                                        .cornerRadius(12)
                                    }
                                    Spacer()
                                }
                            }
                            .id(msg.id)
                        }
                        
                        if state.isAssistantTyping {
                            HStack(spacing: 8) {
                                ProgressView()
                                    .controlSize(.small)
                                Text("Көмекші жауап дайындауда...")
                                    .font(.system(size: 12))
                                    .foregroundColor(.secondary)
                            }
                            .padding()
                        }
                    }
                    .padding()
                }
                .onChange(of: state.chatMessages) { _ in
                    if let last = state.chatMessages.last {
                        withAnimation {
                            proxy.scrollTo(last.id, anchor: .bottom)
                        }
                    }
                }
            }
            
            Divider()
            
            // Quick suggestions
            HStack(spacing: 8) {
                SuggestionChip(text: "Сәйидул-истиғфар дұғасы") {
                    state.askDeepSeek(message: "Сәйидул-истиғфар дұғасы қандай?")
                }
                SuggestionChip(text: "Сапар дұғасы") {
                    state.askDeepSeek(message: "Сапарға шығарда оқылатын қандай дұға бар?")
                }
                SuggestionChip(text: "Ата-анаға арналған дұға") {
                    state.askDeepSeek(message: "Ата-анама қалай дұға жасасам болады?")
                }
                Spacer()
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
            .background(Color.primary.opacity(0.01))
            
            // Input field
            HStack {
                TextField("Сұрағыңызды жазыңыз...", text: $inputText, onCommit: {
                    sendMessage()
                })
                .textFieldStyle(.roundedBorder)
                
                Button(action: { sendMessage() }) {
                    Image(systemName: "paperplane.fill")
                        .font(.system(size: 14))
                }
                .controlSize(.regular)
            }
            .padding()
        }
    }
    
    private func sendMessage() {
        if !inputText.isEmpty {
            state.askDeepSeek(message: inputText)
            inputText = ""
        }
    }
}

struct SuggestionChip: View {
    let text: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(text)
                .font(.system(size: 11))
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color.primary.opacity(0.04))
                .cornerRadius(8)
        }
        .buttonStyle(.plain)
    }
}
