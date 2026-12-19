import SwiftUI

struct StatItem { // blueprint for a single stat
    var name = "" // name of the stat
    var type = "Attempt vs Success" // which kind of stat it is
    var hits = 0 // keeps track of makes or counter total
    var attempts = 0 // total tries or how many entries were logged
    var currentStreak = 0 // current streak in a row
    var bestStreak = 0 // highest streak reached
    var totalMeasured = 0 // sum of all logged numbers for average math
    var bestMeasured = 0 // biggest number logged so far
    var inputText = "" // whatever the user types into the text box
    var elapsedSeconds = 0 // how many seconds the stopwatch has been running
    var isStopwatchRunning = false // checks if the stopwatch is on or paused
}

struct Session { // blueprint for one practice/game session
    var title = "" // title of the session
    var isExpanded = false // tracks if the dropdown is open
    var isRenaming = false // tracks if the rename box is showing
    var renameText = "" // holds the new name while typing
    var stats = [StatItem]() // list of stats inside this session
}

struct CustomButtonStyle: ButtonStyle { // reusable style for our buttons
    var color: Color // lets us pick a different color for each button
    
    func makeBody(configuration: Configuration) -> some View { // builds how the button looks
        configuration.label // the text inside the button
            .font(.headline) // sets the font size/weight
            .padding(.vertical, 10) // space on top and bottom
            .padding(.horizontal, 14) // space on left and right
            .background(color) // sets the background color
            .opacity(configuration.isPressed ? 0.8 : 1.0) // slightly fades when tapped
            .foregroundColor(.white) // white text
            .clipShape(RoundedRectangle(cornerRadius: 10)) // rounds the corners
    }
}

// - Home Page -
struct ContentView: View { // first screen the user sees
    @State private var sessions = [ // starter list of 5 sessions kept here so they don't reset, this was a problem we were having, so we had to ask chatgpt how to fix it, and it told us to store the sessions in their own struct.
        Session(title: "Session 1"),
        Session(title: "Session 2"),
        Session(title: "Session 3"),
        Session(title: "Session 4"),
        Session(title: "Session 5")
    ]
    
    var body: some View { // draws the home screen
        NavigationStack { // lets us move between screens
            ZStack { // stacks background behind the content
                Color.black.opacity(0.9).ignoresSafeArea() // dark background covering the whole screen
                
                VStack(spacing: 25) { // stacks everything vertically with space between
                    Spacer() // pushes stuff toward the center
                    
                    Text("All-Sport Stat Tracker") // app title
                        .font(.largeTitle)
                        .bold()
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center) // centers the text if it wraps
                    
                    Text("Track any stat, for any sport, in one place.") // short subtitle
                        .font(.headline) // smaller bold-ish font
                        .foregroundColor(.teal) // teal color
                        .multilineTextAlignment(.center) // centers the text
                        .padding(.horizontal) // gives some breathing room on the sides
                    
                    NavigationLink("Start") { // button that takes you to the sessions list
                        SessionsView(sessions: $sessions) // passes our sessions list over
                    }
                    .buttonStyle(CustomButtonStyle(color: .indigo)) // indigo button style
                    
                    NavigationLink("App Description") { // button that opens the info page
                        DescriptionView() // goes to DescriptionView
                    }
                    .buttonStyle(CustomButtonStyle(color: .teal)) // teal button style
                    
                    Spacer() // balances out the top spacer
                }
                .padding() // padding around the edges
            }
        }
    }
}

// ---- App Description Page -----------
struct DescriptionView: View { // screen explaining how the app works
    var body: some View { // draws the description page
        ZStack { // puts dark background behind everything
            Color.black.opacity(0.9).ignoresSafeArea() // dark background
            
            VStack(alignment: .leading, spacing: 16) { // lines everything up on the left
                Text("How It Works") // page header
                    .font(.title) // title size
                    .bold() // bold text
                    .foregroundColor(.teal) // teal text
                
                Text("This app lets you track performance for any sport by creating custom practice or game sessions.") // short intro
                    .foregroundColor(.white) // white text
                
                Text("Inside any session, you can add five universal types of stats:") // lead-in text
                    .bold() // bold text
                    .foregroundColor(.teal) // teal text
                
                VStack(alignment: .leading, spacing: 12) { // white box holding the 5 descriptions
                    Text("1. Attempt vs Success: Track makes and misses (like free throws or penalty kicks) to automatically calculate your success percentage.") // explains hit/miss
                    
                    Text("2. Counter: Track single events (like rebounds, saves, or laps).") // explains counter
                    
                    Text("3. Streak: Track consecutive hits and record your best unbroken streak.") // explains streak
                    
                    Text("4. Measured: Log numbers (like sprint times or weights) to track your average and personal best.") // explains measured
                    
                    Text("5. Stopwatch: Use a built in stopwatch (with Start, Pause, and Reset) to time drills, sessions, or quarters.") // explains stopwatch
                }
                .padding() // space inside the white box
                .background(Color.white) // white card background
                .clipShape(RoundedRectangle(cornerRadius: 10)) // rounded corners
                
                Spacer() // pushes everything up to the top
            }
            .padding() // space around the screen edges
        }
    }
}

// Main Page (5 Sessions + Dropdowns) -------------------
struct SessionsView: View { // screen showing all the sessions
    @Binding var sessions: [Session] // connected to the sessions list from ContentView
    
    var body: some View { // draws the sessions screen
        ZStack { // dark background behind content
            Color.black.opacity(0.9).ignoresSafeArea() // dark background
            
            VStack(spacing: 12) { // vertical layout
                Text("Your Sessions") // header text
                    .font(.title) // title size
                    .bold() // bold text
                    .foregroundColor(.white) // white color
                
                Button("+ Add Session") { // adds a new session to the list
                    let nextNumber = sessions.count + 1 // picks the next number for the default name
                    sessions.append(Session(title: "Session \(nextNumber)")) // adds the new session
                }
                .buttonStyle(CustomButtonStyle(color: .teal)) // teal button
                
                ScrollView { // lets the list scroll if there are a lot of sessions
                    VStack(spacing: 12) { // stacks session cards vertically
                        ForEach(0..<sessions.count, id: \.self) { i in // loops through every session
                            if i < sessions.count { // safety check so the app doesn't crash on delete
                                VStack(spacing: 10) { // holds the session row and its dropdown
                                    Button { // clicking the card opens/closes the dropdown
                                        if sessions[i].isExpanded { // if it's already open
                                            sessions[i].isExpanded = false // close it
                                            sessions[i].isRenaming = false // close the rename box too
                                        } else { // if it's closed
                                            sessions[i].isExpanded = true // open it
                                        }
                                    } label: { // what the session card looks like
                                        HStack { // title on the left, stat count on the right
                                            Text(sessions[i].title) // shows session name
                                                .font(.title3) // medium-large font
                                                .bold() // bold text
                                                .foregroundColor(.black) // black text
                                            
                                            Spacer() // pushes stat count to the far right
                                            
                                            Text("\(sessions[i].stats.count) stats") // shows how many stats are in it
                                                .bold() // bold text
                                                .foregroundColor(.indigo) // indigo color
                                        }
                                        .padding() // space inside the card
                                        .background(Color.white) // white card
                                        .clipShape(RoundedRectangle(cornerRadius: 10)) // rounded corners
                                    }
                                    
                                    if sessions[i].isExpanded { // only shows when dropdown is open
                                        VStack(spacing: 10) { // stacks buttons and optional rename box
                                            HStack(spacing: 10) { // puts action buttons side by side
                                                NavigationLink("Enter / Start") { // goes inside the session
                                                    SessionDetailView(session: $sessions[i]) // passes this specific session
                                                }
                                                .buttonStyle(CustomButtonStyle(color: .indigo)) // indigo button
                                                
                                                Button("Rename") { // toggles the rename text field
                                                    sessions[i].renameText = sessions[i].title // fills in the current name
                                                    if sessions[i].isRenaming { // if rename box is open
                                                        sessions[i].isRenaming = false // hide it
                                                    } else { // if hidden
                                                        sessions[i].isRenaming = true // show it
                                                    }
                                                }
                                                .buttonStyle(CustomButtonStyle(color: .orange)) // orange button
                                                
                                                Button("Delete") { // removes this session
                                                    deleteSession(indexToDelete: i) // calls our delete function
                                                }
                                                .buttonStyle(CustomButtonStyle(color: .red)) // red button
                                            }
                                            
                                            if sessions[i].isRenaming { // only shows if user tapped Rename
                                                HStack { // text box and Save button side by side
                                                    TextField("New session title", text: $sessions[i].renameText) // type the new name here
                                                        .textFieldStyle(.roundedBorder) // rounded box around text field
                                                    
                                                    Button("Save") { // saves the new title
                                                        if sessions[i].renameText != "" { // makes sure it's not blank
                                                            sessions[i].title = sessions[i].renameText // updates the session title
                                                        }
                                                        sessions[i].isRenaming = false // hides the rename box
                                                    }
                                                    .buttonStyle(CustomButtonStyle(color: .teal)) // teal button
                                                }
                                                .padding(.horizontal) // space on the sides
                                            }
                                        }
                                        .padding(.bottom, 8) // space at the bottom of the dropdown
                                    }
                                }
                                .background(Color.white.opacity(0.95)) // slightly softer white for the expanded card
                                .clipShape(RoundedRectangle(cornerRadius: 10)) // rounded corners
                            }
                        }
                    }
                    .padding(.horizontal) // side padding for the whole list
                }
            }
            .padding(.top, 8) // small space at the top
        }
    }
    
    func deleteSession(indexToDelete: Int) { // deletes one session by copying all the others
        if indexToDelete < sessions.count { // makes sure the index exists
            var updatedSessions = [Session]() // new empty list
            for i in 0..<sessions.count { // loop through current sessions
                if i != indexToDelete { // skip the one we want to delete
                    updatedSessions.append(sessions[i]) // keep the rest
                }
            }
            sessions = updatedSessions // replace old list with the new one
        }
    }
}

// Session Page (Sidebar + Stat Tracker + Calculations)
struct SessionDetailView: View { // screen inside a single session
    @Binding var session: Session // connected to the session we tapped on
    @State private var newStatName = "" // holds the name typed in the sidebar
    @State private var selectedType = "Attempt vs Success" // tracks which stat type button is active
    
    var body: some View { // draws the session page
        ZStack { // dark background behind everything
            Color.black.opacity(0.9).ignoresSafeArea() // dark background
            
            VStack(spacing: 8) { // title on top, sidebar + stats below
                Text(session.title) // shows the session's title
                    .font(.title2) // slightly smaller than large title
                    .bold() // bold text
                    .foregroundColor(.white) // white text
                
                HStack(alignment: .top, spacing: 10) { // puts sidebar on left and stats on right
                    // LEFT SIDEBAR: Add a New Stat Box
                    VStack(spacing: 8) { // stacks all the add-stat controls vertically
                        Text("Add Stat") // sidebar title
                            .font(.headline) // headline size
                            .foregroundColor(.indigo) // indigo text
                        
                        TextField("Stat name", text: $newStatName) // box to type stat name
                            .textFieldStyle(.roundedBorder) // rounded border
                        
                        Button("Hit/Miss") { // selects Attempt vs Success type
                            selectedType = "Attempt vs Success"
                        }
                        .buttonStyle(CustomButtonStyle(color: selectedType == "Attempt vs Success" ? .indigo : .gray)) // indigo if picked, gray if not
                        
                        Button("Counter") { // selects Counter type
                            selectedType = "Counter"
                        }
                        .buttonStyle(CustomButtonStyle(color: selectedType == "Counter" ? .indigo : .gray)) // indigo if picked, gray if not
                        
                        Button("Streak") { // selects Streak type
                            selectedType = "Streak"
                        }
                        .buttonStyle(CustomButtonStyle(color: selectedType == "Streak" ? .indigo : .gray)) // indigo if picked, gray if not
                        
                        Button("Measured") { // selects Measured type
                            selectedType = "Measured"
                        }
                        .buttonStyle(CustomButtonStyle(color: selectedType == "Measured" ? .indigo : .gray)) // indigo if picked, gray if not
                        
                        Button("Stopwatch") { // selects Stopwatch type
                            selectedType = "Stopwatch"
                        }
                        .buttonStyle(CustomButtonStyle(color: selectedType == "Stopwatch" ? .indigo : .gray)) // indigo if picked, gray if not
                        
                        Button("+ Add") { // creates the stat and adds it to the session
                            if newStatName != "" { // don't add if the name is empty
                                session.stats.append(StatItem(name: newStatName, type: selectedType)) // adds the new stat
                                newStatName = "" // clears the text box
                            }
                        }
                        .buttonStyle(CustomButtonStyle(color: .teal)) // teal button
                        .padding(.top, 4) // little extra space above the add button
                        
                        Spacer() // pushes controls to the top of the sidebar
                    }
                    .padding(10) // space inside the sidebar
                    .frame(width: 145) // fixed width so it stays slim on the left
                    .background(Color.white) // white sidebar background
                    .clipShape(RoundedRectangle(cornerRadius: 10)) // rounded corners
                    
                    // RIGHT SIDE: Scrollable List of Active Stats & Summary
                    ScrollView { // lets the right side scroll on its own
                        VStack(spacing: 12) { // stacks stat cards vertically
                            ForEach(0..<session.stats.count, id: \.self) { i in // loops through all stats in this session
                                if i < session.stats.count { // safety check
                                    VStack(spacing: 10) { // layout inside each stat card
                                        HStack { // stat name on left, delete X on right
                                            Text(session.stats[i].name) // shows the stat's name
                                                .font(.headline) // bold-ish font
                                                .bold() // bold
                                                .foregroundColor(.black) // black text
                                            
                                            Spacer() // pushes X to the right
                                            
                                            Button("X") { // deletes this stat
                                                session.stats[i].isStopwatchRunning = false // stops the timer first if it's running
                                                deleteStat(indexToDelete: i) // removes the stat
                                            }
                                            .foregroundColor(.red) // red X
                                            .bold() // bold X
                                        }
                                        
                                        Text(session.stats[i].type) // small label showing which type it is
                                            .font(.caption) // small font
                                            .bold() // bold
                                            .foregroundColor(.indigo) // indigo color
                                        
                                        // 1. Attempt vs Success Card
                                        if session.stats[i].type == "Attempt vs Success" { // draws hit/miss card
                                            Text("Made: \(session.stats[i].hits)/\(session.stats[i].attempts) (\(calculatePercent(hits: session.stats[i].hits, attempts: session.stats[i].attempts))%)") // shows score and %
                                                .font(.subheadline) // medium-small text
                                                .bold() // bold
                                            
                                            HStack(spacing: 8) { // Hit and Miss side by side
                                                Button("Hit") { // adds 1 hit and 1 attempt
                                                    session.stats[i].hits += 1
                                                    session.stats[i].attempts += 1
                                                }
                                                .buttonStyle(CustomButtonStyle(color: .teal)) // teal button
                                                
                                                Button("Miss") { // only adds 1 attempt
                                                    session.stats[i].attempts += 1
                                                }
                                                .buttonStyle(CustomButtonStyle(color: .red)) // red button
                                            }
                                        }
                                        
                                        // 2. Counter Card
                                        else if session.stats[i].type == "Counter" { // draws counter card
                                            Text("Total: \(session.stats[i].hits)") // shows the current count
                                                .font(.title3) // bigger number text
                                                .bold() // bold
                                            
                                            HStack(spacing: 8) { // +1 and -1 side by side
                                                Button("+1") { // adds 1
                                                    session.stats[i].hits += 1
                                                }
                                                .buttonStyle(CustomButtonStyle(color: .teal)) // teal button
                                                
                                                Button("-1") { // subtracts 1 (won't go below 0)
                                                    if session.stats[i].hits > 0 {
                                                        session.stats[i].hits -= 1
                                                    }
                                                }
                                                .buttonStyle(CustomButtonStyle(color: .orange)) // orange button
                                            }
                                        }
                                        
                                        // 3. Streak Card
                                        else if session.stats[i].type == "Streak" { // draws streak card
                                            Text("Streak: \(session.stats[i].currentStreak) | Best: \(session.stats[i].bestStreak)") // current and best streak
                                                .font(.subheadline) // medium-small text
                                                .bold() // bold
                                            
                                            Text("Acc: \(calculatePercent(hits: session.stats[i].hits, attempts: session.stats[i].attempts))% (\(session.stats[i].hits)/\(session.stats[i].attempts))") // accuracy percentage
                                                .font(.caption) // small font
                                                .foregroundColor(.gray) // gray color
                                            
                                            HStack(spacing: 8) { // Hit and Miss side by side
                                                Button("Hit") { // increases hits, attempts, and streak
                                                    session.stats[i].hits += 1
                                                    session.stats[i].attempts += 1
                                                    session.stats[i].currentStreak += 1
                                                    if session.stats[i].currentStreak > session.stats[i].bestStreak { // updates best streak if beaten
                                                        session.stats[i].bestStreak = session.stats[i].currentStreak
                                                    }
                                                }
                                                .buttonStyle(CustomButtonStyle(color: .teal)) // teal button
                                                
                                                Button("Miss") { // adds attempt and resets current streak
                                                    session.stats[i].attempts += 1
                                                    session.stats[i].currentStreak = 0
                                                }
                                                .buttonStyle(CustomButtonStyle(color: .red)) // red button
                                            }
                                        }
                                        
                                        // 4. Measured Card
                                        else if session.stats[i].type == "Measured" { // draws measured card
                                            Text("Avg: \(calculateAverage(total: session.stats[i].totalMeasured, count: session.stats[i].attempts)) | Best: \(session.stats[i].bestMeasured)") // shows average and best number
                                                .font(.subheadline) // medium-small font
                                                .bold() // bold
                                            
                                            Text("Entries: \(session.stats[i].attempts)") // how many numbers logged
                                                .font(.caption) // small font
                                                .foregroundColor(.gray) // gray text
                                            
                                            HStack(spacing: 6) { // text field and Log button
                                                TextField("#", text: $session.stats[i].inputText) // type a number here
                                                    .textFieldStyle(.roundedBorder) // rounded border
                                                
                                                Button("Log") { // saves the number if it's a valid Int
                                                    if let value = Int(session.stats[i].inputText) { // converts text to number
                                                        session.stats[i].attempts += 1 // adds 1 entry
                                                        session.stats[i].totalMeasured += value // adds to running total
                                                        if value > session.stats[i].bestMeasured { // updates best if higher
                                                            session.stats[i].bestMeasured = value
                                                        }
                                                        session.stats[i].inputText = "" // clears the text box
                                                    }
                                                }
                                                .buttonStyle(CustomButtonStyle(color: .indigo)) // indigo button
                                            }
                                        }
                                        
                                        // 5. Stopwatch Card
                                        else if session.stats[i].type == "Stopwatch" { // draws stopwatch card
                                            Text(formatTime(totalSeconds: session.stats[i].elapsedSeconds)) // displays time as M:SS
                                                .font(.title2) // big time display
                                                .bold() // bold
                                            
                                            HStack(spacing: 6) { // Start and Pause side by side
                                                Button("Start") { // starts counting if it isn't already running
                                                    if session.stats[i].isStopwatchRunning == false {
                                                        session.stats[i].isStopwatchRunning = true
                                                        runStatStopwatch(index: i) // kicks off the 1-second loop
                                                    }
                                                }
                                                .buttonStyle(CustomButtonStyle(color: .teal)) // teal button
                                                
                                                Button("Pause") { // pauses the stopwatch
                                                    session.stats[i].isStopwatchRunning = false
                                                }
                                                .buttonStyle(CustomButtonStyle(color: .orange)) // orange button
                                            }
                                            
                                            Button("Reset") { // stops and sets time back to 0
                                                session.stats[i].isStopwatchRunning = false
                                                session.stats[i].elapsedSeconds = 0
                                            }
                                            .buttonStyle(CustomButtonStyle(color: .red)) // red button
                                        }
                                    }
                                    .padding(10) // space inside each stat card
                                    .frame(maxWidth: .infinity) // stretches card to fill the right column
                                    .background(Color.white) // white card
                                    .clipShape(RoundedRectangle(cornerRadius: 10)) // rounded corners
                                }
                            }
                            
                            // Overall Session Summary Box
                            if session.stats.count > 0 { // only shows summary when there's at least 1 stat
                                VStack(spacing: 6) { // stacks summary lines
                                    Text("Summary") // summary title
                                        .font(.headline) // headline size
                                        .bold() // bold
                                        .foregroundColor(.indigo) // indigo text
                                    
                                    Text("Stats: \(session.stats.count)") // total stats created
                                        .font(.subheadline) // medium-small text
                                    Text("Accuracy: \(overallAccuracy())%") // combined hit/streak %
                                        .font(.subheadline) // medium-small text
                                        .bold() // bold
                                        .foregroundColor(.teal) // teal text
                                }
                                .padding(10) // space inside summary card
                                .frame(maxWidth: .infinity) // fills right column width
                                .background(Color.white) // white background
                                .clipShape(RoundedRectangle(cornerRadius: 10)) // rounded corners
                            }
                        }
                    }
                }
                .padding(.horizontal, 10) // padding on left and right edges of the screen
            }
        }
    }
    
    func runStatStopwatch(index: Int) { // adds 1 second every second while running
        if index < session.stats.count { // makes sure stat wasn't deleted
            if session.stats[index].isStopwatchRunning { // only runs if active
                DispatchQueue.main.asyncAfter(deadline: .now() + 1) { // waits 1 second
                    if index < session.stats.count { // check again after waiting
                        if session.stats[index].isStopwatchRunning { // check it wasn't paused
                            session.stats[index].elapsedSeconds += 1 // add 1 second
                            runStatStopwatch(index: index) // call itself again for the next second
                        }
                    }
                }
            }
        }
    }
    
    func formatTime(totalSeconds: Int) -> String { // turns seconds into minutes:seconds
        let minutes = totalSeconds / 60 // whole minutes
        let seconds = totalSeconds % 60 // leftover seconds
        if seconds < 10 { // adds a leading 0 for single digits like 0:05
            return "\(minutes):0\(seconds)"
        }
        return "\(minutes):\(seconds)" // normal format like 1:24
    }
    
    func calculatePercent(hits: Int, attempts: Int) -> Int { // basic percentage math
        if attempts == 0 { // avoids dividing by 0
            return 0
        }
        return (hits * 100) / attempts // returns whole-number percent
    }
    
    func calculateAverage(total: Int, count: Int) -> Int { // basic average math
        if count == 0 { // avoids dividing by 0
            return 0
        }
        return total / count // returns whole-number average
    }
    
    func overallAccuracy() -> Int { // combines all Hit/Miss and Streak stats into one %
        var totalHits = 0 // running hit total
        var totalAttempts = 0 // running attempt total
        for i in 0..<session.stats.count { // loop through every stat
            if session.stats[i].type == "Attempt vs Success" || session.stats[i].type == "Streak" { // only count accuracy-based stats
                totalHits += session.stats[i].hits // add hits
                totalAttempts += session.stats[i].attempts // add attempts
            }
        }
        return calculatePercent(hits: totalHits, attempts: totalAttempts) // calculate final %
    }
    
    func deleteStat(indexToDelete: Int) { // deletes one stat by copying all the others
        if indexToDelete < session.stats.count { // makes sure index exists
            var updatedStats = [StatItem]() // new empty list
            for i in 0..<session.stats.count { // loop through stats
                if i != indexToDelete { // skip the one being deleted
                    updatedStats.append(session.stats[i]) // keep the rest
                }
            }
            session.stats = updatedStats // save the updated list
        }
    }
}

#Preview { // lets xcode show the live preview
    ContentView()
}
