import SwiftUI

struct ConfettiParticle: Identifiable, Equatable {
    let id: UUID
    var x: CGFloat
    var y: CGFloat
    var color: Color
    var size: CGFloat
    var speed: CGFloat
    var rotation: Double
    var rotationSpeed: Double
    
    static func == (lhs: ConfettiParticle, rhs: ConfettiParticle) -> Bool {
        lhs.id == rhs.id
    }
}

struct NativeTasbihView: View {
    @ObservedObject var state = AppState.shared
    @State private var showCustomDhikrSheet = false
    @State private var customText = ""
    @State private var customTarget = 33
    
    // Bead animation states
    @State private var movingProgress: CGFloat = 0
    @State private var isAnimating = false
    @State private var impactIndex: Int? = nil
    @State private var impactScale: CGFloat = 1.0
    @State private var tapStartIndex: Int = 0
    @State private var currentPulse: Bool = false
    
    // Reset animation states
    @State private var isResetting = false
    @State private var resetScale: CGFloat = 1.0
    @State private var resetOpacity: Double = 1.0
    @State private var resetShake: CGFloat = 0
    @State private var showParticles = false
    @State private var particleOffsets: [(CGFloat, CGFloat)] = (0..<12).map { _ in
        (CGFloat.random(in: -120...120), CGFloat.random(in: -120...120))
    }
    
    // Celebration states
    @State private var showCelebration = false
    @State private var confettiParticles: [ConfettiParticle] = []
    @State private var celebrationScale: CGFloat = 0.5
    @State private var celebrationTimer: Timer? = nil
    
    private let beadCount: Int = 33
    
    var body: some View {
        let isDark = state.themeMode == "dark"
        let accentColor = Color.themeAccent(isDark: isDark)
        let currentBeadIdx = state.tasbihCount % beadCount
        
        ZStack {
            VStack(spacing: 12) {
                // Header with Selector
                HStack {
                    let allDhikrs = defaultDhikrs + state.customDhikrs
                    
                    Picker("Зікірлер:", selection: $state.selectedDhikrIndex) {
                        ForEach(0..<allDhikrs.count, id: \.self) { index in
                            let item = allDhikrs[index]
                            Text("\(item.text) (\(item.target))").tag(index)
                        }
                    }
                    .pickerStyle(.menu)
                    .frame(width: 280)
                    .onChange(of: state.selectedDhikrIndex) { newValue in
                        state.tasbihCount = state.sharedDefaults?.integer(forKey: "tasbihCount_\(newValue)") ?? 0
                        state.saveSettings()
                    }
                    
                    Button("Қосу") {
                        showCustomDhikrSheet = true
                    }
                    .controlSize(.regular)
                    
                    let allDhikrsList = defaultDhikrs + state.customDhikrs
                    if selectedDhikrIndex >= defaultDhikrs.count && selectedDhikrIndex < allDhikrsList.count {
                        Button("Өшіру") {
                            let active = allDhikrsList[selectedDhikrIndex]
                            state.deleteCustomDhikr(id: active.id)
                        }
                        .controlSize(.regular)
                    }
                }
                .padding(.top)
                
                Spacer()
                
                // === BEAD CIRCLE ===
                GeometryReader { geometry in
                    let size = min(geometry.size.width, geometry.size.height)
                    let center = CGPoint(x: geometry.size.width / 2, y: geometry.size.height / 2)
                    let radius = size * 0.38
                    let beadDiameter: CGFloat = max(14, min(22, (2 * .pi * radius) / CGFloat(beadCount) * 0.55))
                    
                    ZStack {
                        // Static beads
                        ForEach(0..<beadCount, id: \.self) { index in
                            // Hide the bead that is currently sliding
                            if !(isAnimating && index == tapStartIndex) {
                                beadView(
                                    index: index,
                                    currentBeadIdx: currentBeadIdx,
                                    center: center,
                                    radius: radius,
                                    beadDiameter: beadDiameter,
                                    isDark: isDark,
                                    accentColor: accentColor
                                )
                            }
                        }
                        
                        // Moving bead (slides along the arc during animation)
                        if isAnimating {
                            let startAngle = angleForBead(index: tapStartIndex)
                            let angularStep = 2.0 * .pi / Double(beadCount)
                            let currentAngle = startAngle + angularStep * Double(movingProgress)
                            let pos = beadPosition(angle: currentAngle, radius: radius, center: center)
                            
                            Circle()
                                .fill(
                                    RadialGradient(
                                        colors: [accentColor, accentColor.opacity(0.7)],
                                        center: .topLeading,
                                        startRadius: 0,
                                        endRadius: beadDiameter * 0.8
                                    )
                                )
                                .frame(width: beadDiameter * 1.15, height: beadDiameter * 1.15)
                                .shadow(color: accentColor.opacity(0.6), radius: 8)
                                .position(pos)
                        }
                        
                        // Center counter & dhikr info (long-press to reset)
                        ZStack {
                            // Scatter particles (shown during reset)
                            if showParticles {
                                ForEach(0..<12, id: \.self) { i in
                                    Circle()
                                        .fill(accentColor)
                                        .frame(width: 6, height: 6)
                                        .offset(
                                            x: showParticles ? particleOffsets[i].0 : 0,
                                            y: showParticles ? particleOffsets[i].1 : 0
                                        )
                                        .opacity(showParticles ? 0 : 1)
                                }
                            }
                            
                            VStack(spacing: 4) {
                                let activeDhikr = (defaultDhikrs + state.customDhikrs)[selectedDhikrIndex]
                                
                                Text("\(state.tasbihCount)")
                                    .font(.system(size: 52, weight: .bold, design: .rounded))
                                    .foregroundColor(isDark ? .white : Color(white: 0.1))
                                    .scaleEffect(resetScale)
                                    .opacity(resetOpacity)
                                    .offset(x: resetShake)
                                
                                Text(activeDhikr.text)
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundColor(accentColor)
                                    .opacity(resetOpacity)
                                
                                Text("/ \(activeDhikr.target)")
                                    .font(.system(size: 11, weight: .regular, design: .rounded))
                                    .foregroundColor(.secondary)
                                    .opacity(resetOpacity)
                            }
                        }
                        .position(center)
                    }
                    .contentShape(Circle())
                    .onLongPressGesture(minimumDuration: 0.5) {
                        performResetAnimation()
                    }
                }
                .aspectRatio(1, contentMode: .fit)
                .frame(maxWidth: 420, maxHeight: 420)
                
                Spacer()
            }
            
            // Celebration overlay
            if showCelebration {
                ZStack {
                    // Dark background overlay
                    Color.black.opacity(isDark ? 0.75 : 0.45)
                        .edgesIgnoringSafeArea(.all)
                    
                    // Falling Confetti
                    ForEach(confettiParticles) { p in
                        RoundedRectangle(cornerRadius: 2)
                            .fill(p.color)
                            .frame(width: p.size, height: p.size * 1.5)
                            .rotationEffect(.degrees(p.rotation))
                            .position(x: p.x, y: p.y)
                    }
                    .allowsHitTesting(false)
                    
                    // Celebration Card
                    VStack(spacing: 22) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 64))
                            .foregroundColor(.yellow)
                            .scaleEffect(celebrationScale)
                            .shadow(color: .yellow.opacity(0.5), radius: 12)
                        
                        VStack(spacing: 8) {
                            Text("Құттықтаймыз! 🎉")
                                .font(.system(size: 26, weight: .bold, design: .rounded))
                                .foregroundColor(isDark ? .white : .black)
                            
                            Text("Зікір орындалды")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.secondary)
                            
                            Text("Қабыл болсын! 🤲")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(accentColor)
                        }
                        
                        Text("Тағы айту үшін түртіңіз")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(accentColor.opacity(0.9))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(accentColor.opacity(0.12))
                            )
                            .scaleEffect(celebrationScale)
                    }
                    .padding(32)
                    .background(
                        RoundedRectangle(cornerRadius: 24)
                            .fill(isDark ? Color(white: 0.12) : Color.white)
                            .shadow(color: Color.black.opacity(0.4), radius: 24)
                    )
                    .frame(maxWidth: 340)
                    .scaleEffect(celebrationScale)
                }
                .transition(.opacity)
                .contentShape(Rectangle())
                .onTapGesture {
                    dismissCelebration()
                }
            }
        }
        .sheet(isPresented: $showCustomDhikrSheet) {
            VStack(spacing: 16) {
                Text("Жеке зікір қосу")
                    .font(.headline)
                
                TextField("Зікір атауы", text: $customText)
                    .textFieldStyle(.roundedBorder)
                
                Stepper("Мақсат саны: \(customTarget)", value: $customTarget, in: 1...1000)
                
                HStack {
                    Button("Бас тарту") {
                        showCustomDhikrSheet = false
                    }
                    Spacer()
                    Button("Қосу") {
                        if !customText.isEmpty {
                            state.addCustomDhikr(text: customText, target: customTarget)
                            customText = ""
                            showCustomDhikrSheet = false
                        }
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            .padding()
            .frame(width: 300, height: 200)
        }
        .onAppear {
            let all = defaultDhikrs + state.customDhikrs
            if state.selectedDhikrIndex >= all.count {
                state.selectedDhikrIndex = 0
            }
            // Start pulsing animation for the current bead
            withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) {
                currentPulse = true
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .contentShape(Rectangle())
        .onTapGesture {
            if showCelebration {
                dismissCelebration()
                return
            }
            guard !isAnimating && !isResetting else { return }
            performBeadTap(currentIndex: state.tasbihCount % beadCount)
        }
    }
    
    // MARK: - Bead geometry helpers
    
    private func angleForBead(index: Int) -> Double {
        (2.0 * .pi / Double(beadCount)) * Double(index) - .pi / 2
    }
    
    private func beadPosition(angle: Double, radius: CGFloat, center: CGPoint) -> CGPoint {
        CGPoint(
            x: center.x + radius * CGFloat(cos(angle)),
            y: center.y + radius * CGFloat(sin(angle))
        )
    }
    
    private func isBeadActive(index: Int, currentBeadIdx: Int) -> Bool {
        if state.tasbihCount == 0 { return false }
        let currentRoundCount = state.tasbihCount % beadCount
        if currentRoundCount == 0 && state.tasbihCount > 0 {
            return true
        }
        return index < currentRoundCount
    }
    
    // MARK: - Bead view
    
    @ViewBuilder
    private func beadView(index: Int, currentBeadIdx: Int, center: CGPoint, radius: CGFloat, beadDiameter: CGFloat, isDark: Bool, accentColor: Color) -> some View {
        let angle = angleForBead(index: index)
        let pos = beadPosition(angle: angle, radius: radius, center: center)
        let active = isBeadActive(index: index, currentBeadIdx: currentBeadIdx)
        let isCurrent = index == currentBeadIdx
        let isImpacted = impactIndex == index
        
        Circle()
            .fill(
                active || isCurrent
                ? RadialGradient(
                    colors: [accentColor, accentColor.opacity(0.65)],
                    center: .topLeading,
                    startRadius: 0,
                    endRadius: beadDiameter * 0.8
                )
                : RadialGradient(
                    colors: [
                        isDark ? Color.white.opacity(0.2) : Color.gray.opacity(0.35),
                        isDark ? Color.white.opacity(0.08) : Color.gray.opacity(0.15)
                    ],
                    center: .topLeading,
                    startRadius: 0,
                    endRadius: beadDiameter * 0.8
                )
            )
            .frame(
                width: beadDiameter * (isCurrent ? 1.1 : 1.0),
                height: beadDiameter * (isCurrent ? 1.1 : 1.0)
            )
            .shadow(
                color: (active || isCurrent) ? accentColor.opacity(0.3) : Color.clear,
                radius: isCurrent ? 6 : 3
            )
            .scaleEffect(isImpacted ? impactScale : (isCurrent && currentPulse ? 1.08 : 1.0))
            .position(pos)
    }
    
    // MARK: - Tap animation
    
    private func performBeadTap(currentIndex: Int) {
        tapStartIndex = currentIndex
        isAnimating = true
        movingProgress = 0
        
        withAnimation(.easeIn(duration: 0.22)) {
            movingProgress = 1.0
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) {
            let nextIdx = (currentIndex + 1) % beadCount
            impactIndex = nextIdx
            
            withAnimation(.spring(response: 0.15, dampingFraction: 0.3)) {
                impactScale = 1.5
            }
            
            state.incrementTasbih()
            isAnimating = false
            
            let activeDhikr = (defaultDhikrs + state.customDhikrs)[selectedDhikrIndex]
            if state.tasbihCount >= activeDhikr.target {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                    startCelebration()
                }
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                withAnimation(.spring(response: 0.25, dampingFraction: 0.5)) {
                    impactScale = 1.0
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                    impactIndex = nil
                }
            }
        }
    }
    
    // MARK: - Reset animation
    
    private func performResetAnimation() {
        guard !isResetting else { return }
        isResetting = true
        
        particleOffsets = (0..<12).map { _ in
            (CGFloat.random(in: -120...120), CGFloat.random(in: -120...120))
        }
        
        withAnimation(.easeOut(duration: 0.15)) {
            resetScale = 1.6
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            withAnimation(.linear(duration: 0.05)) { resetShake = 8 }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                withAnimation(.linear(duration: 0.05)) { resetShake = -8 }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                    withAnimation(.linear(duration: 0.05)) { resetShake = 6 }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                        withAnimation(.linear(duration: 0.05)) { resetShake = -6 }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                            withAnimation(.linear(duration: 0.03)) { resetShake = 0 }
                        }
                    }
                }
            }
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            showParticles = true
            withAnimation(.easeOut(duration: 0.35)) {
                resetScale = 2.5
                resetOpacity = 0
            }
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.85) {
            showParticles = false
            state.resetTasbih()
            resetScale = 0.5
            
            withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
                resetScale = 1.0
                resetOpacity = 1.0
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                isResetting = false
            }
        }
    }
    
    // MARK: - Celebration functions
    
    private func startCelebration() {
        showCelebration = true
        celebrationScale = 0.1
        withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
            celebrationScale = 1.0
        }
        
        let colors: [Color] = [.yellow, .orange, .green, .blue, .purple, .pink, .red]
        confettiParticles = (0..<60).map { _ in
            ConfettiParticle(
                id: UUID(),
                x: CGFloat.random(in: 0...1000),
                y: CGFloat.random(in: -200...0),
                color: colors.randomElement() ?? .yellow,
                size: CGFloat.random(in: 6...12),
                speed: CGFloat.random(in: 3...7),
                rotation: Double.random(in: 0...360),
                rotationSpeed: Double.random(in: 3...10)
            )
        }
        
        celebrationTimer?.invalidate()
        celebrationTimer = Timer.scheduledTimer(withTimeInterval: 0.02, repeats: true) { _ in
            guard showCelebration else {
                celebrationTimer?.invalidate()
                celebrationTimer = nil
                return
            }
            confettiParticles = confettiParticles.map { p in
                var particle = p
                particle.y += p.speed
                particle.rotation += p.rotationSpeed
                if particle.y > 800 {
                    particle.y = -20
                    particle.x = CGFloat.random(in: 0...1000)
                }
                return particle
            }
        }
    }
    
    private func dismissCelebration() {
        celebrationTimer?.invalidate()
        celebrationTimer = nil
        confettiParticles = []
        withAnimation(.easeIn(duration: 0.2)) {
            showCelebration = false
        }
        state.resetTasbih()
    }
    
    private var selectedDhikrIndex: Int {
        let all = defaultDhikrs + state.customDhikrs
        if state.selectedDhikrIndex < all.count {
            return state.selectedDhikrIndex
        }
        return 0
    }
}
