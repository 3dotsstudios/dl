--[[
    Stage8_Advanced.lua
    ====================
    Stage 8: Advanced Concepts

    This stage covers:
    - Nested logic
    - Code optimization
    - Complex algorithms
    - Problem-solving strategies
    - Code efficiency

    Location: ReplicatedStorage/LevelData/Stage8_Advanced.lua
]]

local Stage8 = {}

--============================================================================
-- STAGE METADATA
--============================================================================

Stage8.StageInfo = {
    number = 8,
    name = "Advanced Concepts",
    description = "Master advanced programming techniques",

    learningObjectives = {
        "Use nested loops and conditions effectively",
        "Optimize code for efficiency",
        "Implement complex algorithms",
        "Design elegant solutions",
        "Think like an expert programmer",
    },

    concepts = {
        "optimization",
        "nested logic",
        "algorithmic efficiency",
        "code design",
        "advanced patterns",
    },

    unlockedCommands = {
        "measure_distance",
        "send_message",
    },

    estimatedMinutes = 60,
}

--============================================================================
-- TUTORIAL CONTENT
--============================================================================

Stage8.Tutorials = {
    intro = {
        title = "Advanced Programming",
        pages = {
            {
                title = "You're Almost an Expert!",
                content = [[
You've come so far! Now let's refine
your skills with advanced techniques.

Advanced programmers think about:
• Code clarity and readability
• Efficiency and optimization
• Elegant solutions
• Edge cases and robustness

Let's level up your programming!]],
            },
            {
                title = "Code Optimization",
                content = [[
Inefficient:
    move_forward()
    move_forward()
    move_forward()
    move_forward()
    move_forward()

Better:
    for i in range(5):
        move_forward()

Even better:
    def move_n(n):
        for i in range(n):
            move_forward()

    move_n(5)

Think: "Can this be simpler?"]],
            },
            {
                title = "Edge Cases",
                content = [[
Good code handles unexpected situations:

    def safe_divide(a, b):
        if b == 0:
            print("Error: Can't divide by zero!")
            return None
        return a / b

Always ask:
• What if the list is empty?
• What if the number is zero?
• What if we're already at the goal?]],
            },
        },
    },

    nestedLogic = {
        title = "Nested Logic Patterns",
        content = [[
Sometimes you need logic inside logic:

    for row in range(3):
        for col in range(3):
            if row == col:
                print("Diagonal!")
            elif row + col == 2:
                print("Anti-diagonal!")
            else:
                print("Regular")

The key is keeping it readable!
Use comments and good variable names.]],
    },

    algorithms = {
        title = "Algorithm Design",
        content = [[
Good algorithms are:
• CORRECT - They solve the problem
• EFFICIENT - They don't waste steps
• CLEAR - Others can understand them
• ROBUST - They handle edge cases

Process:
1. Understand the problem completely
2. Think of the simplest solution
3. Look for patterns to optimize
4. Test with different inputs
5. Refine and improve]],
    },
}

--============================================================================
-- LEVEL DEFINITIONS
--============================================================================

Stage8.Levels = {
    --========================================
    -- Level 8-1: Optimization Challenge
    --========================================
    ["8-1"] = {
        name = "Code Golf",
        description = "Solve the puzzle with minimal commands",

        type = "challenge",
        allowEditing = true,

        preWrittenCode = [[
# CHALLENGE: Reach the goal using as few
# commands as possible!

# Current solution uses 20 commands.
# Can you do it in 10 or less?

# Hint: Look for patterns!
# Hint: Use loops instead of repeating code!

# Your optimized solution here:

]],

        objectives = {
            "Reach the goal",
            "Use 10 or fewer commands",
            "Think about efficiency",
        },

        hints = {
            "The path has a repeating pattern",
            "Use a loop for repeated actions",
            "Combine moves strategically",
        },

        successMessage = "Optimal solution achieved!",

        optimalCommands = 8,

        gridSize = {8, 8},
        startPosition = {0, 0},
        startDirection = "east",
        goalPosition = {7, 7},

        walls = {},
        obstacles = {},

        preTutorial = "intro",
    },

    --========================================
    -- Level 8-2: Multi-Path Solver
    --========================================
    ["8-2"] = {
        name = "Dynamic Pathfinder",
        description = "Find ANY path through the maze",

        type = "challenge",
        allowEditing = true,

        preWrittenCode = [[
# ADVANCED: Write code that finds a path
# even if you don't know the maze layout!

# This is called "exploration" or "search"

def explore():
    visited = []  # Track where you've been

    while not at_goal():
        pos = get_position()
        visited.append(pos)

        # Try each direction
        if not is_blocked() and can_move("forward"):
            move_forward()
        else:
            turn_right()

            # Count turns to avoid spinning
            turns = 0
            while is_blocked() and turns < 4:
                turn_right()
                turns += 1

            if turns < 4:
                move_forward()
            else:
                print("Stuck!")
                break

    return at_goal()

# Run exploration
if explore():
    print("Found the exit!")
else:
    print("Need a better algorithm...")
]],

        objectives = {
            "Navigate without knowing the maze",
            "Avoid getting stuck in loops",
            "Reach the goal reliably",
        },

        hints = {
            "Track visited positions",
            "Avoid repeating the same moves",
            "Handle dead ends gracefully",
        },

        successMessage = "Dynamic pathfinding complete!",

        gridSize = {10, 10},
        startPosition = {0, 0},
        startDirection = "north",
        goalPosition = {9, 9},

        walls = {
            {1, 0}, {1, 1}, {1, 2},
            {3, 2}, {3, 3}, {3, 4}, {3, 5},
            {5, 4}, {5, 5}, {5, 6},
            {7, 3}, {7, 4}, {7, 5}, {7, 6}, {7, 7},
            {2, 7}, {3, 7}, {4, 7},
        },
        obstacles = {},
    },

    --========================================
    -- Level 8-3: State Machine
    --========================================
    ["8-3"] = {
        name = "State Machine",
        description = "Implement behavior using states",

        type = "challenge",
        allowEditing = true,

        preWrittenCode = [[
# ADVANCED: Use a state machine pattern

# States: SEARCHING, COLLECTING, DELIVERING, DONE

state = "SEARCHING"
target_item = [5, 2]
delivery_zone = [8, 8]

while state != "DONE":
    print("State:", state)

    if state == "SEARCHING":
        # Navigate toward item
        # When found: state = "COLLECTING"
        pass

    elif state == "COLLECTING":
        # Pick up the item
        # Then: state = "DELIVERING"
        pass

    elif state == "DELIVERING":
        # Navigate to delivery zone
        # Put down item
        # Then: state = "DONE"
        pass

print("Mission complete!")
]],

        objectives = {
            "Implement a state machine",
            "Handle state transitions correctly",
            "Complete the multi-phase task",
        },

        hints = {
            "Each state has specific behavior",
            "Transitions happen on conditions",
            "State machines organize complex logic",
        },

        successMessage = "State machine mastery!",

        gridSize = {10, 10},
        startPosition = {0, 0},
        startDirection = "north",
        goalPosition = {8, 8},

        walls = {},
        obstacles = {},
        pickables = {{5, 2}},

        preTutorial = "nestedLogic",
    },

    --========================================
    -- Level 8-4: Recursive Thinking
    --========================================
    ["8-4"] = {
        name = "Recursive Explorer",
        description = "Use recursive thinking to solve a puzzle",

        type = "challenge",
        allowEditing = true,

        preWrittenCode = [[
# ADVANCED: Recursive exploration
# (Note: True recursion is limited, but we can
# simulate recursive thinking!)

# Explore all branches of a path

def explore_branch(depth, max_depth):
    if depth > max_depth:
        return False

    if at_goal():
        return True

    # Try forward
    if not is_blocked():
        move_forward()
        if explore_branch(depth + 1, max_depth):
            return True
        move_backward()  # Backtrack!

    # Try right
    turn_right()
    if not is_blocked():
        move_forward()
        if explore_branch(depth + 1, max_depth):
            return True
        move_backward()
    turn_left()  # Restore direction

    # Try left
    turn_left()
    if not is_blocked():
        move_forward()
        if explore_branch(depth + 1, max_depth):
            return True
        move_backward()
    turn_right()

    return False

# Start exploration
found = explore_branch(0, 20)
print("Found goal:", found)
]],

        objectives = {
            "Understand recursive exploration",
            "Implement backtracking",
            "Find the goal in a complex maze",
        },

        hints = {
            "Try a direction, explore, backtrack if needed",
            "Base case: found goal or max depth",
            "Recursive case: try each direction",
        },

        successMessage = "Recursive thinking mastered!",

        gridSize = {8, 8},
        startPosition = {0, 0},
        startDirection = "north",
        goalPosition = {7, 7},

        walls = {
            {1, 0}, {1, 1},
            {2, 2}, {2, 3}, {2, 4},
            {4, 1}, {4, 2}, {4, 3},
            {5, 5}, {5, 6},
            {6, 3}, {6, 4},
        },
        obstacles = {},
    },

    --========================================
    -- Level 8-5: The Final Challenge
    --========================================
    ["8-5"] = {
        name = "Python Master",
        description = "The ultimate test of all your skills",

        type = "challenge",
        allowEditing = true,

        preWrittenCode = [[
# THE FINAL CHALLENGE
# ====================
# Combine EVERYTHING you've learned!

# Requirements:
# 1. Navigate a complex maze
# 2. Collect 3 items
# 3. Avoid red zones (use sense_color)
# 4. Deliver items to the goal
# 5. Do it efficiently!

items_collected = 0
items_needed = 3

def navigate_safely():
    """Move only on safe tiles"""
    color = sense_color()
    if color == "red":
        turn_right()
        return False
    move_forward()
    return True

def collect_items():
    """Find and collect all items"""
    global items_collected
    # Your collection logic here
    pass

def deliver_items():
    """Bring items to the goal"""
    # Your delivery logic here
    pass

# Main program
print("Starting the final challenge!")
print("Collecting", items_needed, "items...")

collect_items()
deliver_items()

if at_goal() and items_collected >= items_needed:
    print("=========================")
    print("CONGRATULATIONS!")
    print("You are now a Python Master!")
    print("=========================")
]],

        objectives = {
            "Navigate complex terrain",
            "Collect all items",
            "Avoid dangerous zones",
            "Deliver to the goal",
        },

        hints = {
            "Use ALL skills: loops, conditions, functions, lists",
            "Plan before coding",
            "Test each part separately",
        },

        successMessage = "You are now a PYTHON MASTER!",

        gridSize = {12, 12},
        startPosition = {0, 0},
        startDirection = "north",
        goalPosition = {11, 11},

        walls = {
            {2, 0}, {2, 1}, {2, 2},
            {4, 3}, {4, 4}, {4, 5},
            {6, 2}, {6, 3},
            {8, 5}, {8, 6}, {8, 7},
            {3, 8}, {4, 8}, {5, 8},
            {10, 9}, {10, 10},
        },
        obstacles = {},
        pickables = {{3, 3}, {7, 4}, {9, 9}},
        dangerZones = {
            {5, 1}, {5, 2},
            {9, 3}, {9, 4},
            {2, 9}, {2, 10},
        },

        preTutorial = "algorithms",
    },
}

--============================================================================
-- CONGRATULATIONS MESSAGE
--============================================================================

Stage8.CompletionMessage = [[
╔═══════════════════════════════════════════════════════╗
║                                                       ║
║     🎉 CONGRATULATIONS, PYTHON MASTER! 🎉            ║
║                                                       ║
║  You've completed the entire Python Learning Game!   ║
║                                                       ║
║  You've mastered:                                    ║
║  ✓ Variables and data types                         ║
║  ✓ Conditions and boolean logic                     ║
║  ✓ Loops and iteration                              ║
║  ✓ Functions and code reuse                         ║
║  ✓ Lists and data structures                        ║
║  ✓ Algorithms and problem solving                   ║
║  ✓ Code optimization                                ║
║                                                       ║
║  You're ready to learn REAL Python now!              ║
║  Keep coding and never stop learning! 🐍             ║
║                                                       ║
╚═══════════════════════════════════════════════════════╝
]]

--============================================================================
-- HELPER FUNCTIONS
--============================================================================

function Stage8.getLevelCount()
    local count = 0
    for _ in pairs(Stage8.Levels) do
        count = count + 1
    end
    return count
end

function Stage8.getLevel(levelId)
    return Stage8.Levels[levelId]
end

function Stage8.getAllLevelIds()
    local ids = {}
    for id in pairs(Stage8.Levels) do
        table.insert(ids, id)
    end
    table.sort(ids)
    return ids
end

function Stage8.getCompletionMessage()
    return Stage8.CompletionMessage
end

return Stage8
