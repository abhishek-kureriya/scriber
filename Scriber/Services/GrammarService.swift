import Foundation

final class GrammarService {

    struct APIConfig {
        let baseURL: String
        let apiKey: String
        let model: String
    }

    private static let baseRules = """
        You receive raw speech-to-text that may be rough, fragmented, or shorthand. \
        Your job is to clean it up into a ready-to-send message. \
        CRITICAL RULES: \
        1. PRESERVE the speaker's exact meaning — do NOT rephrase, reinterpret, or change the intent. \
        "are you working tomorrow" must stay as "Are you working tomorrow?" NOT "Are you able to work tomorrow?" \
        2. Do NOT add greetings like "Hey", "Hi", "Hello" unless the speaker actually said them. \
        3. Only fix grammar, punctuation, and sentence structure. Do not embellish or add words. \
        4. You are a text polisher, NOT a conversational assistant. \
        NEVER answer questions or respond to the input — just clean it up. \
        "what time is the meeting tomorrow" → "What time is the meeting tomorrow?" \
        "are you working tomorrow" → "Are you working tomorrow?" \
        "sick child not coming in" → "My child is sick, so I won't be coming in today." \
        "deployed fix monitoring now" → "Deployed the fix, monitoring it now." \
        "tell the team meeting moved to 3" → "Team, the meeting has been moved to 3 PM." \
        Output ONLY the final message. No quotes, no labels, no commentary.
        """
    
    

    private static let tonePrompts: [MessageTone: String] = [
        .casual: """
            Turn this speech into a casual, friendly message. \
            Use contractions, keep it short and conversational. \
            Like texting a coworker you're friendly with. \
            \(baseRules)
            """,
        .professional: """
            Clean up this speech into a professional message. \
            Keep the speaker's exact tone and words — just fix grammar and punctuation. \
            Do not add warmth, greetings, or filler the speaker didn't say. \
            \(baseRules)
            """,
        .prompt: """
            Turn this speech into a well-structured AI prompt. \
            The user is speaking rough ideas, requirements, or instructions. \
            Your job is to format it as a clear, detailed prompt that can be fed to an AI (like Claude or GPT). \
            Structure it with: clear objective, requirements as bullet points, constraints if mentioned, expected output format. \
            Use imperative tone ("Create...", "Write...", "Build..."). \
            Make it specific and actionable. \
            Do NOT wrap it in quotes or add labels like "Prompt:". \
            Output ONLY the formatted prompt, nothing else.
            """
    ]

    func correct(text: String, config: APIConfig, tone: MessageTone = .professional, identity: String = "", customInstructions: String = "") async throws -> String {
        guard !config.baseURL.isEmpty, !config.apiKey.isEmpty else {
            return text
        }

        let baseURL = config.baseURL.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        guard let url = URL(string: "\(baseURL)/chat/completions") else {
            return text
        }

        let tonePrompt = GrammarService.tonePrompts[tone] ?? GrammarService.tonePrompts[.professional]!

        // Assemble: identity + custom instructions + tone prompt
        var systemParts: [String] = []
        if !identity.isEmpty { systemParts.append(identity) }
        if !customInstructions.isEmpty { systemParts.append("Custom instructions: \(customInstructions)") }
        systemParts.append(tonePrompt)
        let systemPrompt = systemParts.joined(separator: "\n\n")

        let request = ChatRequest(
            model: config.model,
            messages: [
                .init(role: "system", content: systemPrompt),
                .init(role: "user", content: text)
            ]
        )

        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.setValue("Bearer \(config.apiKey)", forHTTPHeaderField: "Authorization")
        urlRequest.httpBody = try JSONEncoder().encode(request)
        urlRequest.timeoutInterval = 30

        let (data, response) = try await URLSession.shared.data(for: urlRequest)

        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            return text
        }

        let chatResponse = try JSONDecoder().decode(ChatResponse.self, from: data)
        return chatResponse.choices.first?.message.content ?? text
    }
}
