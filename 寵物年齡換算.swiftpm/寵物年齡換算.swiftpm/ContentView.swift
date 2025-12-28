import SwiftUI

struct PetAgeApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

// MARK: - Pet Type
enum PetType: String, CaseIterable, Identifiable {
    case dog = "狗狗"
    case cat = "貓咪"
    
    var id: String { rawValue }
    
    var emoji: String {
        switch self {
        case .dog: return "🐶"
        case .cat: return "🐱"
        }
    }
    
    var gradient: LinearGradient {
        switch self {
        case .dog:
            return LinearGradient(
                colors: [Color.orange.opacity(0.35), Color.black.opacity(0.2), Color.black],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .cat:
            return LinearGradient(
                colors: [Color.purple.opacity(0.35), Color.black.opacity(0.2), Color.black],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }
}

// MARK: - Main View
struct ContentView: View {
    
    @State private var selectedPet: PetType = .dog
    
    @State private var dogAgeText: String = ""
    @State private var catAgeText: String = ""
    
    private var currentAgeTextBinding: Binding<String> {
        Binding<String>(
            get: { selectedPet == .dog ? dogAgeText : catAgeText },
            set: { newValue in
                if selectedPet == .dog {
                    dogAgeText = newValue
                } else {
                    catAgeText = newValue
                }
            }
        )
    }
    
    private var currentPetAge: Double? {
        let text = selectedPet == .dog ? dogAgeText : catAgeText
        return Double(text)
    }
    
    private var humanAge: Int? {
        guard let age = currentPetAge, age >= 0 else { return nil }
        switch selectedPet {
        case .dog: return calculateDogAge(age)
        case .cat: return calculateCatAge(age)
        }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                // 漸層
                selectedPet.gradient
                    .ignoresSafeArea()
                RadialGradient(
                    colors: [Color.white.opacity(0.12), Color.clear],
                    center: .top,
                    startRadius: 10,
                    endRadius: 420
                )
                .ignoresSafeArea()
                
                VStack(spacing: 22) {
                    
                    // 標題
                    VStack(spacing: 8) {
                        Text("寵物年齡換算")
                            .font(.system(size: 34, weight: .heavy))
                        
                        Text("把毛孩年齡換算成人類年齡")
                            .font(.callout)
                            .foregroundStyle(.secondary)
                    }
                    .multilineTextAlignment(.center)
                    .padding(.top, 6)
                    
                    // 選擇寵物
                    Picker("寵物類型", selection: $selectedPet) {
                        ForEach(PetType.allCases) { pet in
                            Text("\(pet.emoji) \(pet.rawValue)")
                                .tag(pet)
                        }
                    }
                    .pickerStyle(.segmented)
                    
                    // 輸入年齡
                    VStack(alignment: .leading, spacing: 8) {
                        Text("寵物年齡（年）")
                            .font(.headline)
                        
                        TextField("例如：3 或 0.5", text: currentAgeTextBinding)
                            .keyboardType(.decimalPad)
                            .textFieldStyle(.roundedBorder)
                    }
                    
                    resultCard
                    
                    Spacer()
                    
                    Text("＊使用簡化換算模型，僅供參考")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .padding(.bottom, 6)
                }
                .padding()
                .navigationTitle("換算器")
                .navigationBarTitleDisplayMode(.inline)
            }
        }
    }
    
    // MARK: - Result Card
    private var resultCard: some View {
        VStack(spacing: 12) {
            
            Text(selectedPet.emoji)
                .font(.system(size: 76))
                .padding(.top, 6)
            
            Text("約等於人類")
                .font(.callout)
                .foregroundStyle(.secondary)
            
            if let humanAge {
                Text("\(humanAge) 歲")
                    .font(.system(size: 42, weight: .heavy))
            } else {
                Text("—")
                    .font(.system(size: 42, weight: .heavy))
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 22)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(.thinMaterial)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(.quaternary)
        )
        .shadow(radius: 14, y: 6)
        .animation(.easeInOut(duration: 0.2), value: selectedPet)
    }
    
    // MARK: - 換算邏輯
    private func calculateDogAge(_ age: Double) -> Int {
        if age <= 1 {
            return Int(age * 15)
        } else if age <= 2 {
            return Int(15 + (age - 1) * 9)
        } else {
            return Int(24 + (age - 2) * 5)
        }
    }
    
    private func calculateCatAge(_ age: Double) -> Int {
        if age <= 1 {
            return Int(age * 15)
        } else if age <= 2 {
            return Int(15 + (age - 1) * 9)
        } else {
            return Int(24 + (age - 2) * 4)
        }
    }
}
