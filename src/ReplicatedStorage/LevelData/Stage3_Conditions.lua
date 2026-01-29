--[[
    Stage3_Conditions.lua
    ======================
    Stage 3: Conditions

    This stage teaches:
    - Boolean values (True/False)
    - if statements
    - else clauses
    - elif (else if)
    - Comparison operators
    - Logical operators (and, or, not)

    Location: ReplicatedStorage/LevelData/Stage3_Conditions.lua
]]

local Stage3 = {}

--============================================================================
-- STAGE METADATA
--============================================================================

Stage3.StageInfo = {
    number = 3,
    name = "Conditions",
    description = "Make decisions with if/else statements",

    learningObjectives = {
        "Understand True and False (booleans)",
        "Use if statements to make decisions",
        "Use else for alternative actions",
        "Use elif for multiple conditions",
        "Combine conditions with and/or",
    },

    concepts = {
        "booleans",
        "if statements",
        "else",
        "elif",
        "comparison operators",
        "logical operators",
        "indentation",
    },

    unlockedCommands = {
        "is_blocked",
        "can_move",
        "at_goal",
        "sense_color",
    },

    estimatedMinutes = 25,
}

--============================================================================
-- TUTORIAL CONTENT
--============================================================================

Stage3.Tutorials = {
    intro = {
        title = "Making Decisions",
        pages = {
            {
                title = "True and False",
                content = [[
Computers make decisions using TRUE and FALSE.

These are called BOOLEANS:
    True   - Yes, correct, on
    False  - No, incorrect, off

Examples of things that are True or False:
    is_blocked()  - Is there a wall ahead?
    at_goal()     - Have I reached the goal?]],
            },
            {
                title = "The if Statement",
                content = [[
Use "if" to run code only when something is True:

    if is_blocked():
        turn_left()

Notice the COLON (:) after the condition!
Notice the INDENTATION (4 spaces) on the next line!

The indented code only runs IF the condition is True.]],
            },
            {
                title = "The else Clause",
                content = [[
Use "else" for what to do when the condition is False:

    if is_blocked():
        turn_left()
    else:
        move_forward()

If blocked → turn left
If NOT blocked → move forward]],
            },
            {
                title = "Indentation Matters!",
                content = [[
Python uses INDENTATION to group code:

    if is_blocked():
        print("Can't go!")    # Part of if
        turn_left()           # Part of if
    move_forward()            # NOT part of if

The move_forward() ALWAYS runs because it's
not indented under the if statement.]],
            },
        },
    },

    comparisons = {
        title = "Comparison Operators",
        content = [[
Compare values with these operators:

    ==    equals (is the same as)
    !=    not equals (is different)
    <     less than
    >     greater than
    <=    less than or equal
    >=    greater than or equal

Examples:
    if steps == 3:      # if steps equals 3
    if health > 0:      # if health is positive
    if score != 0:      # if score is not zero]],
    },

    elif = {
        title = "Multiple Conditions with elif",
        content = [[
Use "elif" (else if) for multiple conditions:

    color = sense_color()

    if color == "red":
        jump()
    elif color == "blue":
        turn_left()
    elif color == "green":
        move_forward()
    else:
        wait(1)

Python checks each condition in order.
It runs the FIRST one that's True.]],
    },

    logicalOps = {
        title = "Combining Conditions",
        content = [[
Combine conditions with and, or, not:

    # Both must be true
    if can_move("forward") and not at_goal():
        move_forward()

    # At least one must be true
    if is_blocked() or at_goal():
        turn_left()

    # Reverse the condition
    if not is_blocked():
        move_forward()]],
    },
}

--============================================================================
-- LEVEL DEFINITIONS
--============================================================================

Stage3.Levels = {
    --========================================
    -- Level 3-1: First Condition
    --========================================
    ["3-1"] = {
        name = "Is It Blocked?",
        description = "Use is_blocked() to check for walls",

        type = "guided",
        allowEditing = true,

        preWrittenCode = [[
# is_blocked() returns True if there's a wall ahead

if is_blocked():
    print("There's a wall!")
else:
    print("Path is clear!")
    move_forward()
]],

        objectives = {
            "Understand how is_blocked() works",
            "See the if/else in action",
        },

        hints = {
            "Just run the code to see what happens",
            "There's no wall ahead, so it will move",
        },

        successMessage = "You used your first condition!",

        gridSize = {4, 3},
        startPosition = {0, 1},
        startDirection = "east",
        goalPosition = {1, 1},

        walls = {},
        obstacles = {},

        preTutorial = "intro",
    },

    --========================================
    -- Level 3-2: Wall Detection
    --========================================
    ["3-2"] = {
        name = "Wall Ahead!",
        description = "Navigate around a wall using conditions",

        type = "guided",
        allowEditing = true,

        preWrittenCode = [[
# Check for wall and navigate around it

if is_blocked():
    print("Wall detected! Turning...")
    turn_left()
    move_forward()
    turn_right()
    move_forward()
    move_forward()
else:
    move_forward()
    move_forward()
]],

        objectives = {
            "Use is_blocked() to detect walls",
            "Take different actions based on the result",
        },

        hints = {
            "There IS a wall ahead",
            "The if branch will execute",
        },

        successMessage = "You navigated using conditions!",

        gridSize = {5, 5},
        startPosition = {0, 2},
        startDirection = "east",
        goalPosition = {3, 2},

        walls = {{1, 2}},
        obstacles = {},
    },

    --========================================
    -- Level 3-3: Check Before Moving
    --========================================
    ["3-3"] = {
        name = "Look Before You Leap",
        description = "Always check before moving",

        type = "practice",
        allowEditing = true,

        preWrittenCode = [[
# Complete the pattern: check, then move

if not is_blocked():
    move_forward()

# Add more checks and moves to reach the goal!

]],

        objectives = {
            "Check is_blocked() before each move",
            "Reach the goal safely",
        },

        hints = {
            "Copy the if pattern for each move",
            "The goal is 3 steps away",
            "Always check before moving",
        },

        successMessage = "Safe navigation with conditions!",

        gridSize = {5, 3},
        startPosition = {0, 1},
        startDirection = "east",
        goalPosition = {3, 1},

        walls = {},
        obstacles = {},
    },

    --========================================
    -- Level 3-4: Color Detection
    --========================================
    ["3-4"] = {
        name = "Color Codes",
        description = "React to different floor colors",

        type = "practice",
        allowEditing = true,

        preWrittenCode = [[
# sense_color() tells you the floor color

color = sense_color()
print("Floor color:", color)

if color == "red":
    print("Red means stop!")
elif color == "green":
    print("Green means go!")
    move_forward()
else:
    print("Unknown color")
]],

        objectives = {
            "Use sense_color() to detect floor color",
            "Use elif for multiple conditions",
        },

        hints = {
            "Check what color the floor is",
            "Add more moves based on colors",
        },

        successMessage = "You used elif for multiple conditions!",

        gridSize = {5, 3},
        startPosition = {0, 1},
        startDirection = "east",
        goalPosition = {3, 1},

        walls = {},
        obstacles = {},
        floorColors = {
            {1, 1, "green"},
            {2, 1, "green"},
            {3, 1, "green"},
        },

        preTutorial = "elif",
    },

    --========================================
    -- Level 3-5: Combining Conditions
    --========================================
    ["3-5"] = {
        name = "And / Or",
        description = "Combine conditions with and/or",

        type = "practice",
        allowEditing = true,

        preWrittenCode = [[
# Combine conditions with 'and' / 'or'

# Move only if NOT blocked AND NOT at goal
if not is_blocked() and not at_goal():
    move_forward()
    print("Moved!")

# Check if we've arrived
if at_goal():
    print("Made it!")
]],

        objectives = {
            "Use 'and' to combine conditions",
            "Use 'not' to reverse conditions",
        },

        hints = {
            "Add more conditional moves",
            "Keep moving while not at goal",
        },

        successMessage = "You combined conditions!",

        gridSize = {5, 3},
        startPosition = {0, 1},
        startDirection = "east",
        goalPosition = {3, 1},

        walls = {},
        obstacles = {},

        preTutorial = "logicalOps",
    },

    --========================================
    -- Level 3-6: The Maze Navigator
    --========================================
    ["3-6"] = {
        name = "Smart Navigator",
        description = "Use conditions to navigate a maze",

        type = "challenge",
        allowEditing = true,

        preWrittenCode = [[
# Navigate the maze using conditions!
# Hint: Check each direction before moving

# Example pattern:
if is_blocked():
    turn_right()

if not is_blocked():
    move_forward()

# Continue navigating to the goal...

]],

        objectives = {
            "Navigate a maze using conditions",
            "Check for walls at each step",
        },

        hints = {
            "Check is_blocked() frequently",
            "Turn when blocked",
            "Keep trying until you reach the goal",
        },

        successMessage = "You navigated a maze with conditions!",

        gridSize = {6, 6},
        startPosition = {0, 0},
        startDirection = "north",
        goalPosition = {5, 5},

        walls = {
            {1, 0}, {1, 1},
            {3, 1}, {3, 2}, {3, 3},
            {1, 3}, {1, 4},
            {4, 4},
        },
        obstacles = {},
    },

    --========================================
    -- Level 3-7: Challenge - Color Maze
    --========================================
    ["3-7"] = {
        name = "Color Maze",
        description = "Follow the green path, avoid red!",

        type = "challenge",
        allowEditing = true,

        preWrittenCode = [[
# Follow ONLY green tiles!
# Red tiles are dangerous!

color = sense_color()

if color == "green":
    move_forward()
elif color == "red":
    print("Danger! Turn away!")
    turn_left()

# Continue until you reach the goal...

]],

        objectives = {
            "Follow only green tiles",
            "Avoid red tiles",
            "Reach the goal",
        },

        hints = {
            "Check color before each move",
            "Turn away from red tiles",
            "Green tiles lead to the goal",
        },

        successMessage = "Master of conditional navigation!",

        gridSize = {6, 6},
        startPosition = {0, 0},
        startDirection = "east",
        goalPosition = {5, 5},

        walls = {},
        obstacles = {},
        floorColors = {
            {0, 0, "green"}, {1, 0, "green"}, {2, 0, "red"},
            {1, 1, "green"}, {2, 1, "green"}, {3, 1, "green"},
            {3, 2, "green"}, {4, 2, "green"},
            {4, 3, "green"}, {4, 4, "green"},
            {5, 4, "green"}, {5, 5, "green"},
        },
    },
}

--============================================================================
-- HELPER FUNCTIONS
--============================================================================

function Stage3.getLevelCount()
    local count = 0
    for _ in pairs(Stage3.Levels) do
        count = count + 1
    end
    return count
end

function Stage3.getLevel(levelId)
    return Stage3.Levels[levelId]
end

function Stage3.getAllLevelIds()
    local ids = {}
    for id in pairs(Stage3.Levels) do
        table.insert(ids, id)
    end
    table.sort(ids)
    return ids
end

return Stage3
