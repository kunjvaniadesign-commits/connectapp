import SwiftUI

struct LoveLetterSheet: View {
    @Environment(\.dismiss) var dismiss
    @State private var letterText = ""
    @State private var appeared = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                // Decorative header
                ZStack {
                    RoundedRectangle(cornerRadius: 20)
                        .fill(LinearGradient.connectWarmSplash)
                        .frame(height: 100)
                    VStack(spacing: 4) {
                        Text("💌")
                            .font(.system(size: 36))
                        Text("Write from the heart")
                            .font(.connectCaption)
                            .foregroundStyle(.connectTextSecondary)
                    }
                }
                .padding(.horizontal, 24)

                // Text editor
                ZStack(alignment: .topLeading) {
                    TextEditor(text: $letterText)
                        .font(.system(size: 16, design: .serif))
                        .padding(16)
                        .background(Color.white)
                        .cornerRadius(20)
                        .shadow(color: .black.opacity(0.06), radius: 8)

                    if letterText.isEmpty {
                        Text("Dear Alex,\n\nI've been thinking about you...")
                            .font(.system(size: 16, design: .serif))
                            .foregroundStyle(.gray.opacity(0.4))
                            .padding(24)
                            .allowsHitTesting(false)
                    }
                }
                .padding(.horizontal, 24)
                .frame(minHeight: 220)

                Text("\(letterText.count) characters")
                    .font(.connectCaption)
                    .foregroundStyle(.connectTextSecondary)

                Spacer()

                HStack(spacing: 12) {
                    Button("Cancel") { dismiss() }
                        .font(.connectButton)
                        .foregroundStyle(.connectTextSecondary)
                        .frame(maxWidth: .infinity, minHeight: 50)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(14)

                    Button {
                        successHaptic()
                        dismiss()
                    } label: {
                        HStack {
                            Image(systemName: "paperplane.fill")
                            Text("Send Letter")
                        }
                        .font(.connectButton)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, minHeight: 50)
                        .background(letterText.isEmpty ? Color.gray.opacity(0.3) : Color.connectPink)
                        .cornerRadius(14)
                    }
                    .disabled(letterText.isEmpty)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
            }
            .padding(.top, 16)
            .navigationTitle("Love Letter 💌")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

#Preview { LoveLetterSheet() }
