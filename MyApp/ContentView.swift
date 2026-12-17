// Universal sport tracker alowes you to track any sport all in one app also alowing you to keep time.


import SwiftUI
// sets up all the stats into the variable and can refrence later.
struct StatItem {
    var name = ""
    var type = "Attempt vs Success" // "Attempt vs Success", "Counter", "Streak", "Measured", or "Stopwatch"
    var hits = 0
    var attempts = 0
    var currentStreak = 0
    var bestStreak = 0
    var totalMeasured = 0
    var bestMeasured = 0
    var inputText = ""
    var elapsedSeconds = 0
    var isStopwatchRunning = false
}

struct Session {
    var title = ""
    var isExpanded = false
    var isRenaming = false
    var renameText = ""
    var stats = [StatItem]()
}
// sets a custom button style also makes it so when pressed it becomes slightly dimed
struct CustomButtonStyle: ButtonStyle {
    var color: Color
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .padding(.vertical, 10)
            .padding(.horizontal, 14)
            .background(color)
            .opacity(configuration.isPressed ? 0.8 : 1.0)
            .foregroundColor(.white)
            .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

// - Home Page - 
struct ContentView: View {
    @State private var sessions = [
        Session(title: "Session 1"),
        Session(title: "Session 2"),
        Session(title: "Session 3"),
        Session(title: "Session 4"),
        Session(title: "Session 5")
    ]
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.opacity(0.9).ignoresSafeArea()
                
                VStack(spacing: 25) {
                    Spacer()
                    
                    Text("All-Sport Stat Tracker")
                        .font(.largeTitle)
                        .bold()
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                    
                    Text("Track any stat, for any sport, in one place.")
                        .font(.headline)
                        .foregroundColor(.teal)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                    
                    NavigationLink("Start") {
                        SessionsView(sessions: $sessions)
                    }
                    .buttonStyle(CustomButtonStyle(color: .indigo))
                    
                    NavigationLink("App Description") {
                        DescriptionView()
                    }
                    .buttonStyle(CustomButtonStyle(color: .teal))
                    
                    Spacer()
                }
                .padding()
            }
        }
    }
}

// - App Description Page explains the 5 diffrent stat types. 
struct DescriptionView: View {
    var body: some View {
        ZStack {
            Color.black.opacity(0.9).ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 16) {
                Text("How It Works")
                    .font(.title)
                    .bold()
                    .foregroundColor(.teal)
                
                Text("This app lets you track performance for any sport by creating custom practice or game sessions.")
                    .foregroundColor(.white)
                
                Text("Inside any session, you can add five universal types of stats:")
                    .bold()
                    .foregroundColor(.teal)
                
                VStack(alignment: .leading, spacing: 12) {
                    Text("1. Attempt vs Success: Track makes and misses (like free throws or penalty kicks) to automatically calculate your success percentage.")
                    
                    Text("2. Counter: Track single events (like rebounds, saves, or laps).")
                    
                    Text("3. Streak: Track consecutive hits and record your best unbroken streak.")
                    
                    Text("4. Measured: Log numbers (like sprint times or weights) to track your average and personal best.")
                    
                    Text("5. Stopwatch: Use a built in stopwatch (with Start, Pause, and Reset) to time drills, sessions, or quarters.")
                }
                .padding()
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 10))
                
                Spacer()
            }
            .padding()
        }
    }
}

// Main Page (5 Sessions + Dropdowns)
struct SessionsView: View {
    @Binding var sessions: [Session]
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.9).ignoresSafeArea()
            
            VStack(spacing: 12) {
                Text("Your Sessions")
                    .font(.title)
                    .bold()
                    .foregroundColor(.white)
                
                Button("+ Add Session") {
                    let nextNumber = sessions.count + 1
                    sessions.append(Session(title: "Session \(nextNumber)"))
                }
                .buttonStyle(CustomButtonStyle(color: .teal))
                
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(0..<sessions.count, id: \.self) { i in
                            if i < sessions.count {
                                VStack(spacing: 10) {
                                    Button {
                                        if sessions[i].isExpanded {
                                            sessions[i].isExpanded = false
                                            sessions[i].isRenaming = false
                                        } else {
                                            sessions[i].isExpanded = true
                                        }
                                    } label: {
                                        HStack {
                                            Text(sessions[i].title)
                                                .font(.title3)
                                                .bold()
                                                .foregroundColor(.black)
                                            
                                            Spacer()
                                            
                                            Text("\(sessions[i].stats.count) stats")
                                                .bold()
                                                .foregroundColor(.indigo)
                                        }
                                        .padding()
                                        .background(Color.white)
                                        .clipShape(RoundedRectangle(cornerRadius: 10))
                                    }
                                    
                                    if sessions[i].isExpanded {
                                        VStack(spacing: 10) {
                                            HStack(spacing: 10) {
                                                NavigationLink("Enter / Start") {
                                                    SessionDetailView(session: $sessions[i])
                                                }
                                                .buttonStyle(CustomButtonStyle(color: .indigo))
                                                
                                                Button("Rename") {
                                                    sessions[i].renameText = sessions[i].title
                                                    if sessions[i].isRenaming {
                                                        sessions[i].isRenaming = false
                                                    } else {
                                                        sessions[i].isRenaming = true
                                                    }
                                                }
                                                .buttonStyle(CustomButtonStyle(color: .orange))
                                                
                                                Button("Delete") {
                                                    deleteSession(indexToDelete: i)
                                                }
                                                .buttonStyle(CustomButtonStyle(color: .red))
                                            }
                                            
                                            if sessions[i].isRenaming {
                                                HStack {
                                                    TextField("New session title", text: $sessions[i].renameText)
                                                        .textFieldStyle(.roundedBorder)
                                                    
                                                    Button("Save") {
                                                        if sessions[i].renameText != "" {
                                                            sessions[i].title = sessions[i].renameText
                                                        }
                                                        sessions[i].isRenaming = false
                                                    }
                                                    .buttonStyle(CustomButtonStyle(color: .teal))
                                                }
                                                .padding(.horizontal)
                                            }
                                        }
                                        .padding(.bottom, 8)
                                    }
                                }
                                .background(Color.white.opacity(0.95))
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                            }
                        }
                    }
                    .padding(.horizontal)
                }
            }
            .padding(.top, 8)
        }
    }
    
    func deleteSession(indexToDelete: Int) {
        if indexToDelete < sessions.count {
            var updatedSessions = [Session]()
            for i in 0..<sessions.count {
                if i != indexToDelete {
                    updatedSessions.append(sessions[i])
                }
            }
            sessions = updatedSessions
        }
    }
}

// Session Page (Sidebar + Stat Tracker + Calculations)
struct SessionDetailView: View {
    @Binding var session: Session
    @State private var newStatName = ""
    @State private var selectedType = "Attempt vs Success"
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.9).ignoresSafeArea()
            
            VStack(spacing: 8) {
                Text(session.title)
                    .font(.title2)
                    .bold()
                    .foregroundColor(.white)
                
                HStack(alignment: .top, spacing: 10) {
                    // LEFT SIDEBAR: Add a New Stat Box
                    VStack(spacing: 8) {
                        Text("Add Stat")
                            .font(.headline)
                            .foregroundColor(.indigo)
                        
                        TextField("Stat name", text: $newStatName)
                            .textFieldStyle(.roundedBorder)
                        
                        Button("Hit/Miss") {
                            selectedType = "Attempt vs Success"
                        }
                        .buttonStyle(CustomButtonStyle(color: selectedType == "Attempt vs Success" ? .indigo : .gray))
                        
                        Button("Counter") {
                            selectedType = "Counter"
                        }
                        .buttonStyle(CustomButtonStyle(color: selectedType == "Counter" ? .indigo : .gray))
                        
                        Button("Streak") {
                            selectedType = "Streak"
                        }
                        .buttonStyle(CustomButtonStyle(color: selectedType == "Streak" ? .indigo : .gray))
                        
                        Button("Measured") {
                            selectedType = "Measured"
                        }
                        .buttonStyle(CustomButtonStyle(color: selectedType == "Measured" ? .indigo : .gray))
                        
                        Button("Stopwatch") {
                            selectedType = "Stopwatch"
                        }
                        .buttonStyle(CustomButtonStyle(color: selectedType == "Stopwatch" ? .indigo : .gray))
                        
                        Button("+ Add") {
                            if newStatName != "" {
                                session.stats.append(StatItem(name: newStatName, type: selectedType))
                                newStatName = ""
                            }
                        }
                        .buttonStyle(CustomButtonStyle(color: .teal))
                        .padding(.top, 4)
                        
                        Spacer()
                    }
                    .padding(10)
                    .frame(width: 145)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    
                    // RIGHT SIDE: Scrollable List of Active Stats & Summary
                    ScrollView {
                        VStack(spacing: 12) {
                            ForEach(0..<session.stats.count, id: \.self) { i in
                                if i < session.stats.count {
                                    VStack(spacing: 10) {
                                        HStack {
                                            Text(session.stats[i].name)
                                                .font(.headline)
                                                .bold()
                                                .foregroundColor(.black)
                                            
                                            Spacer()
                                            
                                            Button("X") {
                                                session.stats[i].isStopwatchRunning = false
                                                deleteStat(indexToDelete: i)
                                            }
                                            .foregroundColor(.red)
                                            .bold()
                                        }
                                        
                                        Text(session.stats[i].type)
                                            .font(.caption)
                                            .bold()
                                            .foregroundColor(.indigo)
                                        
                                        // 1. Attempt vs Success Card
                                        if session.stats[i].type == "Attempt vs Success" {
                                            Text("Made: \(session.stats[i].hits)/\(session.stats[i].attempts) (\(calculatePercent(hits: session.stats[i].hits, attempts: session.stats[i].attempts))%)")
                                                .font(.subheadline)
                                                .bold()
                                            
                                            HStack(spacing: 8) {
                                                Button("Hit") {
                                                    session.stats[i].hits += 1
                                                    session.stats[i].attempts += 1
                                                }
                                                .buttonStyle(CustomButtonStyle(color: .teal))
                                                
                                                Button("Miss") {
                                                    session.stats[i].attempts += 1
                                                }
                                                .buttonStyle(CustomButtonStyle(color: .red))
                                            }
                                        }
                                        
                                        // 2. Counter Card
                                        else if session.stats[i].type == "Counter" {
                                            Text("Total: \(session.stats[i].hits)")
                                                .font(.title3)
                                                .bold()
                                            
                                            HStack(spacing: 8) {
                                                Button("+1") {
                                                    session.stats[i].hits += 1
                                                }
                                                .buttonStyle(CustomButtonStyle(color: .teal))
                                                
                                                Button("-1") {
                                                    if session.stats[i].hits > 0 {
                                                        session.stats[i].hits -= 1
                                                    }
                                                }
                                                .buttonStyle(CustomButtonStyle(color: .orange))
                                            }
                                        }
                                        
                                        // 3. Streak Card
                                        else if session.stats[i].type == "Streak" {
                                            Text("Streak: \(session.stats[i].currentStreak) | Best: \(session.stats[i].bestStreak)")
                                                .font(.subheadline)
                                                .bold()
                                            
                                            Text("Acc: \(calculatePercent(hits: session.stats[i].hits, attempts: session.stats[i].attempts))% (\(session.stats[i].hits)/\(session.stats[i].attempts))")
                                                .font(.caption)
                                                .foregroundColor(.gray)
                                            
                                            HStack(spacing: 8) {
                                                Button("Hit") {
                                                    session.stats[i].hits += 1
                                                    session.stats[i].attempts += 1
                                                    session.stats[i].currentStreak += 1
                                                    if session.stats[i].currentStreak > session.stats[i].bestStreak {
                                                        session.stats[i].bestStreak = session.stats[i].currentStreak
                                                    }
                                                }
                                                .buttonStyle(CustomButtonStyle(color: .teal))
                                                
                                                Button("Miss") {
                                                    session.stats[i].attempts += 1
                                                    session.stats[i].currentStreak = 0
                                                }
                                                .buttonStyle(CustomButtonStyle(color: .red))
                                            }
                                        }
                                        
                                        // 4. Measured Card
                                        else if session.stats[i].type == "Measured" {
                                            Text("Avg: \(calculateAverage(total: session.stats[i].totalMeasured, count: session.stats[i].attempts)) | Best: \(session.stats[i].bestMeasured)")
                                                .font(.subheadline)
                                                .bold()
                                            
                                            Text("Entries: \(session.stats[i].attempts)")
                                                .font(.caption)
                                                .foregroundColor(.gray)
                                            
                                            HStack(spacing: 6) {
                                                TextField("#", text: $session.stats[i].inputText)
                                                    .textFieldStyle(.roundedBorder)
                                                
                                                Button("Log") {
                                                    if let value = Int(session.stats[i].inputText) {
                                                        session.stats[i].attempts += 1
                                                        session.stats[i].totalMeasured += value
                                                        if value > session.stats[i].bestMeasured {
                                                            session.stats[i].bestMeasured = value
                                                        }
                                                        session.stats[i].inputText = ""
                                                    }
                                                }
                                                .buttonStyle(CustomButtonStyle(color: .indigo))
                                            }
                                        }
                                        
                                        // 5. Stopwatch Card
                                        else if session.stats[i].type == "Stopwatch" {
                                            Text(formatTime(totalSeconds: session.stats[i].elapsedSeconds))
                                                .font(.title2)
                                                .bold()
                                            
                                            HStack(spacing: 6) {
                                                Button("Start") {
                                                    if session.stats[i].isStopwatchRunning == false {
                                                        session.stats[i].isStopwatchRunning = true
                                                        runStatStopwatch(index: i)
                                                    }
                                                }
                                                .buttonStyle(CustomButtonStyle(color: .teal))
                                                
                                                Button("Pause") {
                                                    session.stats[i].isStopwatchRunning = false
                                                }
                                                .buttonStyle(CustomButtonStyle(color: .orange))
                                            }
                                            
                                            Button("Reset") {
                                                session.stats[i].isStopwatchRunning = false
                                                session.stats[i].elapsedSeconds = 0
                                            }
                                            .buttonStyle(CustomButtonStyle(color: .red))
                                        }
                                    }
                                    .padding(10)
                                    .frame(maxWidth: .infinity)
                                    .background(Color.white)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                                }
                            }
                            
                            // Overall Session Summary Box
                            if session.stats.count > 0 {
                                VStack(spacing: 6) {
                                    Text("Summary")
                                        .font(.headline)
                                        .bold()
                                        .foregroundColor(.indigo)
                                    
                                    Text("Stats: \(session.stats.count)")
                                        .font(.subheadline)
                                    Text("Accuracy: \(overallAccuracy())%")
                                        .font(.subheadline)
                                        .bold()
                                        .foregroundColor(.teal)
                                }
                                .padding(10)
                                .frame(maxWidth: .infinity)
                                .background(Color.white)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                            }
                        }
                    }
                }
                .padding(.horizontal, 10)
            }
        }
    }
    
    func runStatStopwatch(index: Int) {
        if index < session.stats.count {
            if session.stats[index].isStopwatchRunning {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                    if index < session.stats.count {
                        if session.stats[index].isStopwatchRunning {
                            session.stats[index].elapsedSeconds += 1
                            runStatStopwatch(index: index)
                        }
                    }
                }
            }
        }
    }
    
    func formatTime(totalSeconds: Int) -> String {
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        if seconds < 10 {
            return "\(minutes):0\(seconds)"
        }
        return "\(minutes):\(seconds)"
    }
    
    func calculatePercent(hits: Int, attempts: Int) -> Int {
        if attempts == 0 {
            return 0
        }
        return (hits * 100) / attempts
    }
    
    func calculateAverage(total: Int, count: Int) -> Int {
        if count == 0 {
            return 0
        }
        return total / count
    }
    
    func overallAccuracy() -> Int {
        var totalHits = 0
        var totalAttempts = 0
        for i in 0..<session.stats.count {
            if session.stats[i].type == "Attempt vs Success" || session.stats[i].type == "Streak" {
                totalHits += session.stats[i].hits
                totalAttempts += session.stats[i].attempts
            }
        }
        return calculatePercent(hits: totalHits, attempts: totalAttempts)
    }
    
    func deleteStat(indexToDelete: Int) {
        if indexToDelete < session.stats.count {
            var updatedStats = [StatItem]()
            for i in 0..<session.stats.count {
                if i != indexToDelete {
                    updatedStats.append(session.stats[i])
                }
            }
            session.stats = updatedStats
        }
    }
}

#Preview {
    ContentView()
}
