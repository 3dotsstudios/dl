--[[
    Stage4_Loops.lua
    =================
    Stage 4: Loops

    This stage teaches:
    - for loops with range()
    - while loops
    - Loop control (break, continue)
    - Nested loops

    Location: ReplicatedStorage/LevelData/Stage4_Loops.lua
]]

local Stage4 = {}

--============================================================================
-- STAGE METADATA
--============================================================================

Stage4.StageInfo = {
    number = 4,
    name = "Loops",
    description = "Repeat actions with for and while loops",

    learningObjectives = {
        "Use for loops with range()",
        "Use while loops with conditions",
        "Control loops with break and continue",
        "Understand when to use each type of loop",
    },

    concepts = {
        "for loops",
        "while loops",
        "range()",
        "break",
        "continue",
        "iteration",
        "loop variables",
    },

    unlockedCommands = {},  -- Uses existing commands

    estimatedMinutes = 30,
}

--============================================================================
-- TUTORIAL CONTENT
--============================================================================

Stage4.Tutorials = {
    intro = {
        title = "The Power of Loops",
        pages = {
            {
                title = "Why Loops?",
                content = [[
Without loops:
    move_forward()
    move_forward()
    move_forward()
    move_forward()
    move_forward()

With loops:
    for i in range(5):
        move_forward()

Loops let you repeat code without copying it!]],
            },
            {
                title = "The for Loop",
                content = [[
for repeats code a specific number of times:

    for i in range(3):
        move_forward()

This moves forward 3 times!

range(3) means: 0, 1, 2 (three numbers)
The variable 'i' counts each repetition.]],
            },
            {
                title = "Understanding range()",
                content = [[
range() creates a sequence of numbers:

    range(5)        → 0, 1, 2, 3, 4
    range(1, 5)     → 1, 2, 3, 4
    range(0, 10, 2) → 0, 2, 4, 6, 8

The loop runs once for each number!

    for i in range(3):
        print(i)
    # Prints: 0, then 1, then 2]],
            },
            {
                title = "Indentation in Loops",
                content = [[
Everything INDENTED under the for runs in the loop:

    for i in range(2):
        move_forward()  # Runs twice
        print("Step!")  # Runs twice

    turn_right()        # Runs once (not in loop)

The indentation defines what repeats!]],
            },
        },
    },

    whileLoops = {
        title = "While Loops",
        content = [[
while repeats AS LONG AS a condition is True:

    while not at_goal():
        move_forward()

This keeps moving until you reach the goal!

WARNING: Make sure the condition eventually
becomes False, or the loop runs forever!]],
    },

    breakContinue = {
        title = "Break and Continue",
        content = [[
break - Exit the loop immediately:

    while True:
        if at_goal():
            break  # Stop looping!
        move_forward()

continue - Skip to the next iteration:

    for i in range(5):
        if is_blocked():
            continue  # Skip this iteration
        move_forward()]],
    },

    nestedLoops = {
        title = "Nested Loops",
        content = [[
Loops inside loops! Great for grids:

    for row in range(3):
        for col in range(3):
            move_forward()
        turn_right()
        move_forward()
        turn_right()

The inner loop runs completely for each
iteration of the outer loop.]],
    },
}

--============================================================================
-- LEVEL DEFINITIONS
--============================================================================

Stage4.Levels = {
    --========================================
    -- Level 4-1: First Loop
    --========================================
    ["4-1"] = {
        name = "Repeat After Me",
        description = "Use a for loop to move multiple times",

        type = "guided",
        allowEditing = true,

        preWrittenCode = [[
# Move forward 4 times using a loop!

for i in range(4):
    move_forward()
    print("Step", i)
]],

        objectives = {
            "Understand the for loop syntax",
            "See how range() controls repetition",
        },

        hints = {
            "Run the code and watch it repeat",
            "Notice how 'i' changes each time",
            "range(4) means repeat 4 times",
        },

        successMessage = "You used your first loop!",

        gridSize = {6, 3},
        startPosition = {0, 1},
        startDirection = "east",
        goalPosition = {4, 1},

        walls = {},
        obstacles = {},

        preTutorial = "intro",
    },

    --========================================
    -- Level 4-2: Changing the Count
    --========================================
    ["4-2"] = {
        name = "Count It Up",
        description = "Modify the range to reach the goal",

        type = "practice",
        allowEditing = true,

        preWrittenCode = [[
# Change the number in range() to reach the goal

for i in range(3):  # <-- Change this number!
    move_forward()
]],

        objectives = {
            "Figure out how many steps to the goal",
            "Change range() to the right number",
        },

        hints = {
            "Count the squares to the goal",
            "The goal is 5 steps away",
            "Change range(3) to range(5)",
        },

        successMessage = "You controlled the loop count!",

        gridSize = {7, 3},
        startPosition = {0, 1},
        startDirection = "east",
        goalPosition = {5, 1},

        walls = {},
        obstacles = {},
    },

    --========================================
    -- Level 4-3: Loop with Actions
    --========================================
    ["4-3"] = {
        name = "Repeat Pattern",
        description = "Loop through a pattern of actions",

        type = "practice",
        allowEditing = true,

        preWrittenCode = [[
# Move in a square pattern using loops

for side in range(4):
    move_forward()
    move_forward()
    turn_right()

# You should end up back where you started!
]],

        objectives = {
            "Move in a square pattern",
            "Return to the starting position",
        },

        hints = {
            "The loop repeats 4 times (once per side)",
            "Each iteration: move forward twice, turn right",
            "You'll trace out a square!",
        },

        successMessage = "You looped a pattern!",

        gridSize = {5, 5},
        startPosition = {1, 1},
        startDirection = "north",
        goalPosition = {1, 1},  -- Back to start

        walls = {},
        obstacles = {},
    },

    --========================================
    -- Level 4-4: While Loop Introduction
    --========================================
    ["4-4"] = {
        name = "Keep Going",
        description = "Use while to keep moving until you arrive",

        type = "guided",
        allowEditing = true,

        preWrittenCode = [[
# while loops repeat until a condition is False

while not at_goal():
    move_forward()
    print("Still going...")

print("Arrived!")
]],

        objectives = {
            "Understand while loop syntax",
            "Use at_goal() as a condition",
        },

        hints = {
            "while continues as long as condition is True",
            "at_goal() returns True when you reach the goal",
            "not at_goal() means 'while NOT at the goal'",
        },

        successMessage = "You used a while loop!",

        gridSize = {7, 3},
        startPosition = {0, 1},
        startDirection = "east",
        goalPosition = {5, 1},

        walls = {},
        obstacles = {},

        preTutorial = "whileLoops",
    },

    --========================================
    -- Level 4-5: While with Conditions
    --========================================
    ["4-5"] = {
        name = "Smart While",
        description = "Combine while with wall detection",

        type = "practice",
        allowEditing = true,

        preWrittenCode = [[
# Keep moving until blocked OR at goal

while not is_blocked() and not at_goal():
    move_forward()

# What happened?
if at_goal():
    print("Made it!")
else:
    print("Hit a wall!")
]],

        objectives = {
            "Combine conditions in while loop",
            "Handle both walls and goals",
        },

        hints = {
            "The loop stops for walls OR goal",
            "After the loop, check WHY it stopped",
        },

        successMessage = "You combined while with conditions!",

        gridSize = {6, 3},
        startPosition = {0, 1},
        startDirection = "east",
        goalPosition = {4, 1},

        walls = {},
        obstacles = {},
    },

    --========================================
    -- Level 4-6: Break Out
    --========================================
    ["4-6"] = {
        name = "Break Free",
        description = "Use break to exit a loop early",

        type = "practice",
        allowEditing = true,

        preWrittenCode = [[
# Use break to exit when you hit a wall

for i in range(10):  # Could go up to 10 steps
    if is_blocked():
        print("Wall! Breaking out of loop")
        break

    move_forward()
    print("Step", i)

print("Loop ended")
]],

        objectives = {
            "Understand how break works",
            "Exit the loop when hitting a wall",
        },

        hints = {
            "break immediately exits the loop",
            "Code after the loop still runs",
            "The wall is not at step 10!",
        },

        successMessage = "You used break!",

        gridSize = {6, 3},
        startPosition = {0, 1},
        startDirection = "east",
        goalPosition = {3, 1},

        walls = {{4, 1}},
        obstacles = {},

        preTutorial = "breakContinue",
    },

    --========================================
    -- Level 4-7: The Staircase
    --========================================
    ["4-7"] = {
        name = "Staircase",
        description = "Use nested loops to climb stairs",

        type = "challenge",
        allowEditing = true,

        preWrittenCode = [[
# Climb a staircase pattern
# Each step: move forward, jump up, repeat

steps = 3

for step in range(steps):
    move_forward()
    jump()
    print("Climbed step", step + 1)

print("At the top!")
]],

        objectives = {
            "Navigate a staircase pattern",
            "Use a loop to repeat the climb",
        },

        hints = {
            "Each stair needs: forward + jump",
            "Repeat for each step",
            "Count the stairs to set the number",
        },

        successMessage = "You climbed with loops!",

        gridSize = {6, 6},
        startPosition = {0, 0},
        startDirection = "east",
        goalPosition = {3, 3},

        walls = {},
        obstacles = {{1, 0}, {2, 1}, {3, 2}},  -- Stair pattern
    },

    --========================================
    -- Level 4-8: Maze Runner
    --========================================
    ["4-8"] = {
        name = "Maze Runner",
        description = "Use loops to navigate a maze",

        type = "challenge",
        allowEditing = true,

        preWrittenCode = [[
# Navigate the maze using while loops!
# Hint: Use the "wall follower" strategy

while not at_goal():
    if not is_blocked():
        move_forward()
    else:
        turn_right()
        # Keep turning until you find an open path
        while is_blocked():
            turn_left()

print("Escaped the maze!")
]],

        objectives = {
            "Navigate a complex maze",
            "Use while loops effectively",
        },

        hints = {
            "The wall-following algorithm works here",
            "Turn when blocked, move when clear",
            "Keep going until at_goal() is True",
        },

        successMessage = "You escaped the maze with loops!",

        gridSize = {8, 8},
        startPosition = {0, 0},
        startDirection = "north",
        goalPosition = {7, 7},

        walls = {
            {1, 0}, {1, 1}, {1, 2}, {1, 3},
            {3, 2}, {3, 3}, {3, 4}, {3, 5},
            {5, 0}, {5, 1}, {5, 2},
            {5, 4}, {5, 5}, {5, 6},
            {2, 5}, {6, 2},
        },
        obstacles = {},
    },
}

--============================================================================
-- HELPER FUNCTIONS
--============================================================================

function Stage4.getLevelCount()
    local count = 0
    for _ in pairs(Stage4.Levels) do
        count = count + 1
    end
    return count
end

function Stage4.getLevel(levelId)
    return Stage4.Levels[levelId]
end

function Stage4.getAllLevelIds()
    local ids = {}
    for id in pairs(Stage4.Levels) do
        table.insert(ids, id)
    end
    table.sort(ids)
    return ids
end

return Stage4
