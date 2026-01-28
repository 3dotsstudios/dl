--[[
    Stage1_BasicCommands.lua
    =========================
    Stage 1: Basic Commands

    This stage teaches basic movement commands:
    - move_forward()
    - move_backward()
    - turn_left()
    - turn_right()
    - jump()
    - wait()

    Players START writing code in this stage!

    Location: ReplicatedStorage/LevelData/Stage1_BasicCommands.lua
]]

local Stage1 = {}

--============================================================================
-- STAGE METADATA
--============================================================================

Stage1.StageInfo = {
    number = 1,
    name = "Basic Commands",
    description = "Learn to control your character with Python commands",

    learningObjectives = {
        "Use move_forward() to walk",
        "Use turn_left() and turn_right() to change direction",
        "Use jump() to hop over obstacles",
        "Combine multiple commands to navigate",
    },

    concepts = {
        "function calls",
        "parentheses ()",
        "sequential execution",
        "multiple commands",
    },

    unlockedCommands = {
        "move_forward",
        "move_backward",
        "turn_left",
        "turn_right",
        "jump",
        "wait",
    },

    estimatedMinutes = 15,
}

--============================================================================
-- TUTORIAL CONTENT
--============================================================================

Stage1.Tutorials = {
    -- Introduction to commands
    intro = {
        title = "Time to Write Code!",
        pages = {
            {
                title = "Your First Commands",
                content = [[
Now YOU get to write code!

A COMMAND tells the computer to do something.
In Python, we write commands like this:

    move_forward()

The parentheses () at the end tell Python
"run this command now!"]],
            },
            {
                title = "Available Commands",
                content = [[
Here are the commands you can use:

move_forward()  - Walk one step forward
move_backward() - Walk one step backward
turn_left()     - Turn 90° to the left
turn_right()    - Turn 90° to the right
jump()          - Jump up

Try them out!]],
            },
            {
                title = "Tips for Success",
                content = [[
Remember:
• Spelling matters! move_forward not moveforward
• Don't forget the parentheses ()
• Each command goes on its own line
• Press RUN to test your code

If something goes wrong, read the error message!]],
            },
        },
    },

    -- After completing first level
    firstCommand = {
        title = "You Wrote Code!",
        content = [[
Congratulations! 🎉

You just wrote your first line of Python code!

move_forward() told the character to walk forward.

This is how all programming works:
You write commands, the computer follows them.]],
    },

    -- Explaining turns
    turningIntro = {
        title = "Changing Direction",
        content = [[
Sometimes you need to go a different way!

Use turn_left() or turn_right() to face
a new direction BEFORE moving.

Think about it like this:
1. First, FACE where you want to go
2. Then, WALK in that direction]],
    },

    -- Explaining multiple commands
    combiningCommands = {
        title = "Combining Commands",
        content = [[
Real programs have MANY commands!

Each command goes on its own line:

move_forward()
move_forward()
turn_right()
move_forward()

The computer runs them in order, one by one.]],
    },

    -- Jump introduction
    jumpIntro = {
        title = "Jumping Over Obstacles",
        content = [[
Sometimes there's something in your way!

Use jump() to hop over low obstacles.

Some obstacles need you to:
1. Walk up to them
2. Jump over them
3. Keep walking

Plan your path before coding!]],
    },
}

--============================================================================
-- LEVEL DEFINITIONS
--============================================================================

Stage1.Levels = {
    --========================================
    -- Level 1-1: First Command
    --========================================
    ["1-1"] = {
        name = "Your First Command",
        description = "Write your first line of Python code!",

        type = "guided",  -- Guided with hints
        allowEditing = true,
        showRunButton = true,

        preWrittenCode = [[
# Write your code below:
# Type: move_forward()

]],

        -- Solution for checking (not shown to player)
        solution = "move_forward()",
        minCommands = 1,
        maxCommands = 3,

        objectives = {
            "Make the character move one step forward",
        },

        hints = {
            "Type exactly: move_forward()",
            "Make sure to include the parentheses ()",
            "Check your spelling - it's move_forward, not moveforward",
        },

        successMessage = "You wrote your first command!",

        gridSize = {5, 3},
        startPosition = {0, 1},
        startDirection = "east",
        goalPosition = {1, 1},

        walls = {},
        obstacles = {},

        preTutorial = "intro",
        postTutorial = "firstCommand",
    },

    --========================================
    -- Level 1-2: Multiple Moves
    --========================================
    ["1-2"] = {
        name = "Keep Moving",
        description = "Use multiple commands to reach the goal",

        type = "guided",
        allowEditing = true,

        preWrittenCode = [[
# Move forward three times to reach the goal!
# Each command goes on its own line.

]],

        solution = "move_forward()\nmove_forward()\nmove_forward()",
        minCommands = 3,
        maxCommands = 5,

        objectives = {
            "Reach the goal 3 steps away",
            "Use three move_forward() commands",
        },

        hints = {
            "You need THREE move_forward() commands",
            "Put each command on a new line",
            "Press Enter after each command",
        },

        successMessage = "Great job using multiple commands!",

        gridSize = {5, 3},
        startPosition = {0, 1},
        startDirection = "east",
        goalPosition = {3, 1},

        walls = {},
        obstacles = {},

        postTutorial = "combiningCommands",
    },

    --========================================
    -- Level 1-3: First Turn
    --========================================
    ["1-3"] = {
        name = "Turn Around",
        description = "Learn to change direction",

        type = "practice",  -- Less hand-holding
        allowEditing = true,

        preWrittenCode = [[
# The goal is to your right!
# First turn, then move.

]],

        solution = "turn_right()\nmove_forward()\nmove_forward()",
        minCommands = 2,
        maxCommands = 6,

        objectives = {
            "Turn to face the goal",
            "Walk to reach it",
        },

        hints = {
            "Use turn_right() to face east",
            "After turning, use move_forward() to walk",
            "You're facing north, goal is east!",
        },

        successMessage = "Now you can change direction!",

        gridSize = {5, 5},
        startPosition = {1, 1},
        startDirection = "north",
        goalPosition = {3, 1},

        walls = {},
        obstacles = {},

        preTutorial = "turningIntro",
    },

    --========================================
    -- Level 1-4: The L-Path
    --========================================
    ["1-4"] = {
        name = "The L-Path",
        description = "Navigate around a corner",

        type = "practice",
        allowEditing = true,

        preWrittenCode = [[
# There's a wall in the way!
# Go around it to reach the goal.

]],

        solution = "move_forward()\nmove_forward()\nturn_right()\nmove_forward()\nmove_forward()",
        minCommands = 4,
        maxCommands = 10,

        objectives = {
            "Navigate around the wall",
            "Reach the goal at the end",
        },

        hints = {
            "You can't go straight - there's a wall",
            "Try going forward, then turn, then forward again",
            "Think about the L-shape of the path",
        },

        successMessage = "You navigated around an obstacle!",

        gridSize = {5, 5},
        startPosition = {0, 0},
        startDirection = "north",
        goalPosition = {2, 2},

        walls = {{1, 0}, {1, 1}},
        obstacles = {},
    },

    --========================================
    -- Level 1-5: Jump Over
    --========================================
    ["1-5"] = {
        name = "Jump Over",
        description = "Learn to jump over obstacles",

        type = "practice",
        allowEditing = true,

        preWrittenCode = [[
# There's an obstacle in your path!
# Use jump() to hop over it.

]],

        solution = "move_forward()\njump()\nmove_forward()",
        minCommands = 2,
        maxCommands = 8,

        objectives = {
            "Jump over the obstacle",
            "Reach the goal on the other side",
        },

        hints = {
            "Use jump() when you're next to the obstacle",
            "You might need to move forward first",
            "jump() makes you hop over what's in front of you",
        },

        successMessage = "You learned to jump!",

        gridSize = {5, 3},
        startPosition = {0, 1},
        startDirection = "east",
        goalPosition = {3, 1},

        walls = {},
        obstacles = {{1, 1}},  -- Jumpable obstacle

        preTutorial = "jumpIntro",
    },

    --========================================
    -- Level 1-6: The Maze Begins
    --========================================
    ["1-6"] = {
        name = "The Maze Begins",
        description = "Navigate a simple maze",

        type = "challenge",  -- No hints shown automatically
        allowEditing = true,

        preWrittenCode = [[
# Find your way through the maze!
# Plan your path before you start coding.

]],

        minCommands = 8,
        maxCommands = 20,

        objectives = {
            "Navigate through the maze",
            "Reach the goal at the end",
        },

        hints = {
            "Draw out the path on paper first",
            "Count how many steps you need",
            "Remember to turn at corners",
        },

        successMessage = "You solved the maze! You're becoming a real programmer!",

        gridSize = {7, 7},
        startPosition = {0, 0},
        startDirection = "north",
        goalPosition = {6, 6},

        walls = {
            {1, 0}, {1, 1}, {1, 2},
            {3, 2}, {3, 3}, {3, 4},
            {5, 4}, {5, 5},
        },
        obstacles = {},
    },
}

--============================================================================
-- CHALLENGE LEVELS (Bonus)
--============================================================================

Stage1.BonusLevels = {
    --========================================
    -- Bonus 1: Speed Run
    --========================================
    ["1-B1"] = {
        name = "Speed Challenge",
        description = "Reach the goal with the fewest commands",

        type = "challenge",
        allowEditing = true,

        preWrittenCode = [[
# Can you do this in 4 commands or less?

]],

        optimalSolution = 4,  -- Best possible

        objectives = {
            "Reach the goal",
            "Use 4 or fewer commands",
        },

        gridSize = {5, 5},
        startPosition = {0, 0},
        startDirection = "east",
        goalPosition = {4, 0},

        walls = {},
        obstacles = {},

        successMessage = "Speed demon! You're thinking efficiently!",
    },

    --========================================
    -- Bonus 2: Collect the Items
    --========================================
    ["1-B2"] = {
        name = "Collection Run",
        description = "Visit all three checkpoints",

        type = "challenge",
        allowEditing = true,

        preWrittenCode = [[
# Visit all three green spots!
# Order doesn't matter.

]],

        objectives = {
            "Visit checkpoint A",
            "Visit checkpoint B",
            "Visit checkpoint C",
        },

        checkpoints = {
            {2, 0}, {0, 2}, {2, 2}
        },

        gridSize = {5, 5},
        startPosition = {0, 0},
        startDirection = "north",

        walls = {},
        obstacles = {},

        successMessage = "Perfect navigation!",
    },
}

--============================================================================
-- COMMAND REFERENCE
--============================================================================

Stage1.CommandReference = {
    move_forward = {
        syntax = "move_forward()",
        description = "Move one step in the direction you're facing",
        example = "move_forward()  # Walk forward one step",
        commonErrors = {
            "moveforward() - Missing underscore",
            "move_forward - Missing parentheses",
            "Move_Forward() - Python is case-sensitive!",
        },
    },
    move_backward = {
        syntax = "move_backward()",
        description = "Move one step backward (without turning)",
        example = "move_backward()  # Walk backward one step",
        commonErrors = {
            "movebackward() - Missing underscore",
            "move_backwards() - No 's' at the end",
        },
    },
    turn_left = {
        syntax = "turn_left()",
        description = "Turn 90 degrees to the left",
        example = "turn_left()  # Face a new direction",
        commonErrors = {
            "turnleft() - Missing underscore",
            "turn_Left() - Case sensitive",
        },
    },
    turn_right = {
        syntax = "turn_right()",
        description = "Turn 90 degrees to the right",
        example = "turn_right()  # Face a new direction",
        commonErrors = {
            "turnright() - Missing underscore",
            "turn_Right() - Case sensitive",
        },
    },
    jump = {
        syntax = "jump()",
        description = "Jump over a low obstacle",
        example = "jump()  # Hop over the obstacle",
        commonErrors = {
            "Jump() - Case sensitive, use lowercase",
        },
    },
    wait = {
        syntax = "wait(seconds)",
        description = "Pause for a number of seconds",
        example = "wait(2)  # Wait for 2 seconds",
        commonErrors = {
            "wait() - Need a number inside",
        },
    },
}

--============================================================================
-- HELPER FUNCTIONS
--============================================================================

function Stage1.getLevelCount()
    local count = 0
    for _ in pairs(Stage1.Levels) do
        count = count + 1
    end
    return count
end

function Stage1.getLevel(levelId)
    return Stage1.Levels[levelId] or Stage1.BonusLevels[levelId]
end

function Stage1.getAllLevelIds()
    local ids = {}
    for id in pairs(Stage1.Levels) do
        table.insert(ids, id)
    end
    table.sort(ids)
    return ids
end

function Stage1.isLevelComplete(levelId, commandCount)
    local level = Stage1.getLevel(levelId)
    if not level then return false end

    if level.minCommands and commandCount < level.minCommands then
        return false
    end

    return true
end

function Stage1.getOptimalRating(levelId, commandCount)
    local level = Stage1.getLevel(levelId)
    if not level then return 0 end

    local optimal = level.optimalSolution or level.minCommands or 1

    if commandCount <= optimal then
        return 3  -- 3 stars
    elseif commandCount <= optimal * 1.5 then
        return 2  -- 2 stars
    else
        return 1  -- 1 star
    end
end

return Stage1
