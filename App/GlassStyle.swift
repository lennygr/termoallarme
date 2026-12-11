import SwiftUI

// Liquid Glass (API pubbliche di iOS 26: glassEffect, GlassEffectContainer, .glass / .glassProminent).
// Con "Riduci trasparenza" attivo si usano pannelli e pulsanti pieni.

/// Pannello di vetro (o pieno con Riduci trasparenza).
struct GlassPanel: ViewModifier {
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    var cornerRadius: CGFloat = 28
    var tint: Color? = nil

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        if reduceTransparency {
            content.background(Color(.secondarySystemBackground), in: shape)
        } else {
            content.glassEffect(tint.map { Glass.regular.tint($0.opacity(0.35)) } ?? .regular, in: shape)
        }
    }
}

/// Pulsante di vetro (o pieno con Riduci trasparenza).
struct GlassButton: ViewModifier {
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    var prominent = false

    func body(content: Content) -> some View {
        switch (reduceTransparency, prominent) {
        case (false, false): content.buttonStyle(.glass)
        case (false, true): content.buttonStyle(.glassProminent)
        case (true, false): content.buttonStyle(.bordered)
        case (true, true): content.buttonStyle(.borderedProminent)
        }
    }
}

extension View {
    func glassPanel(cornerRadius: CGFloat = 28, tint: Color? = nil) -> some View {
        modifier(GlassPanel(cornerRadius: cornerRadius, tint: tint))
    }

    func glassButton(prominent: Bool = false) -> some View {
        modifier(GlassButton(prominent: prominent))
    }
}

/// Sfondo a colori per stato, con passaggio morbido (dissolvenza) da un colore all'altro.
struct AnimatedHeatBackground: View {
    let level: ThermalLevel

    var body: some View {
        ZStack {
            HeatBackground(level: level)
                .id(level)
                .transition(.opacity)
        }
        .animation(.easeInOut(duration: 1.2), value: level)
        .ignoresSafeArea()
    }
}
