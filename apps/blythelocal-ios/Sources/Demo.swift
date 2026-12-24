import SwiftUI

// Made-up people and messages for the pictures the build machine takes. None of this is in the app people install.
enum Demo {
#if DEBUG
    static let screen: String = {
        let args = ProcessInfo.processInfo.arguments
        guard let at = args.firstIndex(of: "-demo"), at + 1 < args.count else { return "" }
        return args[at + 1]
    }()
    static let on = ["messages", "chat", "person", "profile", "msgpost", "msglisting"].contains(screen)

    static func inbox() -> [Conversation] {
        let now = Date().timeIntervalSince1970 * 1000, min = 60_000.0
        func m(_ t: String, _ mine: Bool, _ ago: Double, _ text: String, _ r: String = "") -> Message { Message(id: t + "\(ago)", thread: t, mine: mine, text: text, ts: now - ago * min, theirReact: r) }
        return [
            Conversation(id: "t1", topic: "2014 Chevy Silverado 1500", with: "Marco", started: false, unread: 2, closed: false, ts: now - 2 * min,
                         messages: [m("t1", false, 180, "Is the truck still for sale?"), m("t1", true, 150, "Yes it is. I am around after 4 most days.", "👍"), m("t1", false, 6, "Great. Would you take $13,500 cash?"), m("t1", false, 2, "I can come by tomorrow evening.")],
                         person: "p1", known: true, theySaw: now, typing: true, about: "listing"),
            Conversation(id: "t2", topic: "Duck and chicken eggs", with: "Rosa", started: true, unread: 0, closed: false, ts: now - 1300 * min,
                         messages: [m("t2", true, 1400, "Do you have two dozen duck eggs this week?"), m("t2", false, 1300, "Saturday works. The gate is open after 8.")], person: "p2", known: true, theySaw: now, about: "listing"),
            Conversation(id: "t3", topic: "Looking for a used chest freezer", with: "", started: true, unread: 0, closed: false, ts: now - 8000 * min, messages: [m("t3", true, 8000, "I have one in the garage.")], person: "p3", about: "listing")
        ]
    }
    static let person = Person(name: "Rosa", town: "Blythe", since: "1998", work: "Duck and chicken eggs", likes: "Gardening and the river at sunrise", bio: "Third generation in the valley. I keep ducks, chickens and one very loud goose.", canMessage: true, points: 12, top: true, counts: "3 posts · 2 reviews")
    static let mine = MyProfile(bio: "i raze duks and chikens on are farm sence 1998", work: "Egg stand", likes: "Fishing", town: "Ripley", since: "1998")
#else
    static let screen = ""
    static let on = false
#endif
}

struct DemoScreens: ViewModifier {
#if DEBUG
    @State private var chat: ChatTarget?
    @State private var person = false
    @State private var profile = false
    @State private var aboutPost = false
    @State private var aboutListing = false
    @State private var asking = false
    @State private var answering = false
    @EnvironmentObject var store: Store
    func body(content: Content) -> some View {
        content
            .fullScreenCover(item: $chat) { ChatView(start: $0) }
            .sheet(isPresented: $person) { PersonView(name: "Rosa", title: "Rosa") }
            .fullScreenCover(isPresented: $profile) { NavigationStack { ProfileForm() } }
            .fullScreenCover(isPresented: $aboutPost) { MessageCover(title: "Does the light look even prettier this time of year?", name: "Josh", who: true, post: "demo") }
            .fullScreenCover(isPresented: $aboutListing) { MessageCover(title: "Duck eggs, a dozen", listing: "demo") }
            .fullScreenCover(isPresented: $asking) {
                ScrollView { VStack(spacing: 12) { AskCard(); NewOnSiteCard(); OnThisDayCard(); HundredYearsCard(); ForEach(["Places to eat", "Health", "Shops"], id: \.self) { g in if let p = store.places.first(where: { $0.group == g && !$0.phone.isEmpty }) { PlaceCard(place: p) } } }.padding(14) }.background(Look.page.ignoresSafeArea())
            }
            .fullScreenCover(isPresented: $answering) { if let a = store.asks.first { AskForm(ask: a) {} } }
            .task {
                if ["ask", "askform"].contains(Demo.screen) {
                    try? await Task.sleep(nanoseconds: 6_000_000_000)
                    if Demo.screen == "ask" { asking = true } else { answering = true }
                }
                if !Demo.on { return }
                UserDefaults.standard.set("Brian", forKey: "firstName")
                try? await Task.sleep(nanoseconds: 3_000_000_000)
                if Demo.screen == "chat" { chat = ChatTarget(person: "p1") }
                if Demo.screen == "person" { person = true }
                if Demo.screen == "profile" { profile = true }
                if Demo.screen == "msgpost" { aboutPost = true }
                if Demo.screen == "msglisting" { aboutListing = true }
            }
    }
#else
    func body(content: Content) -> some View { content }
#endif
}
