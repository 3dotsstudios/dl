--[[
    Stage7_MiniProjects.lua
    ========================
    Stage 7: Mini Projects

    This stage applies all learned concepts:
    - Maze solving algorithms
    - Logic puzzles
    - Automation challenges
    - Problem decomposition

    Location: ReplicatedStorage/LevelData/Stage7_MiniProjects.lua
]]

local Stage7 = {}

--============================================================================
-- STAGE METADATA
--============================================================================

Stage7.StageInfo = {
    number = 7,
    name = "Mini Projects",
    description = "Apply your skills to solve complex challenges",

    learningObjectives = {
        "Decompose complex problems into steps",
        "Implement algorithmic solutions",
        "Debug and refine code",
        "Think systematically about challenges",
    },

    concepts = {
        "algorithms",
        "problem decomposition",
        "debugging",
        "code design",
        "systematic thinking",
    },

    unlockedCommands = {},  -- Uses all previous commands

    estimatedMinutes = 45,
}

--============================================================================
-- TUTORIAL CONTENT
--============================================================================

Stage7.Tutorials = {
    intro = {
        title = "Real Programming Challenges",
        pages = {
            {
                title = "Time to Build!",
                content = [[
You've learned all the basics:
• Variables
• Conditions
• Loops
• Functions
• Lists

Now it's time to COMBINE everything
to solve real challenges!

These projects will test all your skills.]],
            },
            {
                title = "Problem Decomposition",
                content = [[
Big problems are solved by breaking them into
smaller pieces:

1. Understand the goal
2. Identify the steps needed
3. Write functions for each step
4. Connect them together
5. Test and debug

This is how professional programmers work!]],
            },
            {
                title = "The Maze Algorithm",
                content = [[
The "Wall Follower" algorithm:

1. If you can turn right, turn right
2. If you can go forward, go forward
3. Otherwise, turn left
4. Repeat until you reach the goal

This simple rule solves many mazes!
Try to understand WHY it works.]],
            },
        },
    },

    debugging = {
        title = "Debugging Tips",
        content = [[
When code doesn't work:

1. READ the error message carefully
2. Use print() to see what's happening
3. Check your logic step by step
4. Test small parts separately
5. Take a break and look again fresh

print("Position:", get_position())
print("Blocked?", is_blocked())
print("At goal?", at_goal())

These debug prints help you understand
what your code is actually doing!]],
    },
}

--============================================================================
-- LEVEL DEFINITIONS (PROJECTS)
--============================================================================

Stage7.Levels = {
    --========================================
    -- Project 7-1: Maze Solver
    --========================================
    ["7-1"] = {
        name = "Maze Solver",
        description = "Build an algorithm to solve any maze",

        type = "project",
        allowEditing = true,

        preWrittenCode = [[
# PROJECT: Maze Solver
# Build an algorithm that can solve the maze!

# Hint: Use the "wall follower" algorithm
# 1. Try to turn right
# 2. If blocked, try to go forward
# 3. If still blocked, turn left
# 4. Repeat until at goal

def solve_maze():
    steps = 0
    max_steps = 100  # Safety limit

    while not at_goal() and steps < max_steps:
        # Your algorithm here!

        # Hint: Check directions and decide what to do
        # Turn right and check if you can move?
        # Or keep a wall on your right side?

        steps += 1
        pass  # Remove this when you add code

    if at_goal():
        print("Maze solved in", steps, "steps!")
    else:
        print("Couldn't solve maze")

# Run the solver
solve_maze()
]],

        objectives = {
            "Implement a maze-solving algorithm",
            "Navigate from start to finish",
            "Handle any wall configuration",
        },

        hints = {
            "Try the right-hand rule: keep wall on your right",
            "Use is_blocked() to check for walls",
            "Turn right, check, turn left, check, move if clear",
        },

        successMessage = "You built a maze solver!",

        gridSize = {10, 10},
        startPosition = {0, 0},
        startDirection = "north",
        goalPosition = {9, 9},

        walls = {
            -- Maze walls
            {1, 0}, {1, 1}, {1, 2}, {1, 3},
            {3, 1}, {3, 2}, {3, 3}, {3, 4}, {3, 5},
            {5, 3}, {5, 4}, {5, 5}, {5, 6}, {5, 7},
            {7, 5}, {7, 6}, {7, 7}, {7, 8},
            {2, 5}, {4, 7}, {6, 9},
            {8, 1}, {8, 2}, {8, 3},
        },
        obstacles = {},

        preTutorial = "intro",
    },

    --========================================
    -- Project 7-2: Pattern Drawer
    --========================================
    ["7-2"] = {
        name = "Pattern Drawer",
        description = "Draw patterns by visiting specific tiles",

        type = "project",
        allowEditing = true,

        preWrittenCode = [[
# PROJECT: Pattern Drawer
# Visit all green tiles in order to draw a pattern!

# The pattern is a spiral!
# Start from center and spiral outward.

def draw_spiral(size):
    # Draw a square spiral pattern
    # Start with size 1, then 2, then 3, etc.

    for layer in range(1, size + 1):
        # Move forward 'layer' times
        for i in range(layer):
            move_forward()

        turn_right()

        # Move forward 'layer' times again
        for i in range(layer):
            move_forward()

        turn_right()

# Draw a spiral of size 3
draw_spiral(3)

print("Pattern complete!")
]],

        objectives = {
            "Understand the spiral pattern",
            "Use nested loops for complex patterns",
            "Visit all target tiles",
        },

        hints = {
            "A spiral increases distance each time",
            "Turn right after each side",
            "Use nested loops: outer for layers, inner for steps",
        },

        successMessage = "You drew a perfect pattern!",

        gridSize = {8, 8},
        startPosition = {3, 3},
        startDirection = "east",
        goalPosition = {6, 0},

        walls = {},
        obstacles = {},
    },

    --========================================
    -- Project 7-3: Item Sorter
    --========================================
    ["7-3"] = {
        name = "Item Sorter",
        description = "Collect items and sort them to correct locations",

        type = "project",
        allowEditing = true,

        preWrittenCode = [[
# PROJECT: Item Sorter
# Collect items and deliver them to the correct zones!

# Items are at positions: [1,0], [2,0], [3,0]
# Drop zones are at: [1,4], [2,4], [3,4]

def collect_and_deliver(item_pos, drop_pos):
    # Navigate to item
    # Pick it up
    # Navigate to drop zone
    # Put it down
    pass  # Your code here!

# Collect all items
items = [[1, 0], [2, 0], [3, 0]]
drops = [[1, 4], [2, 4], [3, 4]]

for i in range(len(items)):
    print("Collecting item", i + 1)
    collect_and_deliver(items[i], drops[i])

print("All items sorted!")
]],

        objectives = {
            "Navigate to multiple locations",
            "Pick up and deliver items",
            "Use functions for repeated tasks",
        },

        hints = {
            "Write a navigation function first",
            "Then write collect_and_deliver using it",
            "Track your position with get_position()",
        },

        successMessage = "Master sorter!",

        gridSize = {6, 6},
        startPosition = {0, 2},
        startDirection = "east",
        goalPosition = {5, 2},

        walls = {},
        obstacles = {},
        pickables = {{1, 0}, {2, 0}, {3, 0}},
    },

    --========================================
    -- Project 7-4: The Ultimate Challenge
    --========================================
    ["7-4"] = {
        name = "The Gauntlet",
        description = "Complete all challenges in sequence",

        type = "project",
        allowEditing = true,

        preWrittenCode = [[
# PROJECT: The Gauntlet
# Complete multiple challenges in one run!

# Challenge 1: Navigate the maze section
# Challenge 2: Collect the key
# Challenge 3: Use key to open the door
# Challenge 4: Reach the final goal

def phase_1_maze():
    print("Phase 1: Navigating maze...")
    # Navigate through the maze
    pass

def phase_2_collect():
    print("Phase 2: Collecting key...")
    # Find and pick up the key
    pass

def phase_3_door():
    print("Phase 3: Opening door...")
    # Use the key at the door
    pass

def phase_4_goal():
    print("Phase 4: Reaching goal...")
    # Navigate to the final goal
    pass

# Run all phases
phase_1_maze()
phase_2_collect()
phase_3_door()
phase_4_goal()

if at_goal():
    print("GAUNTLET COMPLETE!")
]],

        objectives = {
            "Complete all four phases",
            "Navigate maze, collect item, use item, reach goal",
            "Combine all skills learned",
        },

        hints = {
            "Break it into separate functions",
            "Test each phase individually",
            "Use print() to debug each phase",
        },

        successMessage = "You completed The Gauntlet!",

        gridSize = {12, 12},
        startPosition = {0, 0},
        startDirection = "north",
        goalPosition = {11, 11},

        walls = {
            -- Maze section
            {2, 0}, {2, 1}, {2, 2}, {2, 3},
            {4, 2}, {4, 3}, {4, 4},
            -- Door section
            {6, 5}, {6, 6}, {6, 7}, {6, 8}, {6, 9}, {6, 10},
        },
        obstacles = {},
        pickables = {{5, 5}},  -- The key
        doors = {{6, 4}},  -- Requires key
    },
}

--============================================================================
-- HELPER FUNCTIONS
--============================================================================

function Stage7.getLevelCount()
    local count = 0
    for _ in pairs(Stage7.Levels) do
        count = count + 1
    end
    return count
end

function Stage7.getLevel(levelId)
    return Stage7.Levels[levelId]
end

function Stage7.getAllLevelIds()
    local ids = {}
    for id in pairs(Stage7.Levels) do
        table.insert(ids, id)
    end
    table.sort(ids)
    return ids
end

return Stage7
