--[[
    Stage2_Variables.lua
    =====================
    Stage 2: Variables

    This stage teaches:
    - What variables are
    - Assigning values to variables
    - Using variables in commands
    - Modifying variable values

    Location: ReplicatedStorage/LevelData/Stage2_Variables.lua
]]

local Stage2 = {}

--============================================================================
-- STAGE METADATA
--============================================================================

Stage2.StageInfo = {
    number = 2,
    name = "Variables",
    description = "Store and use data with variables",

    learningObjectives = {
        "Understand what a variable is",
        "Create variables with numbers",
        "Use variables to control repetition",
        "Modify variable values",
    },

    concepts = {
        "variables",
        "assignment operator (=)",
        "variable names",
        "numbers",
        "using variables",
    },

    unlockedCommands = {
        "print",  -- For debugging and seeing variable values
    },

    estimatedMinutes = 20,
}

--============================================================================
-- TUTORIAL CONTENT
--============================================================================

Stage2.Tutorials = {
    intro = {
        title = "Welcome to Variables!",
        pages = {
            {
                title = "What is a Variable?",
                content = [[
A VARIABLE is like a labeled box that holds information.

You give it a name, and put a value inside:

    steps = 5

Now "steps" holds the number 5!
You can use it later in your code.]],
            },
            {
                title = "Creating Variables",
                content = [[
To create a variable, use the = sign:

    my_number = 10
    distance = 3
    count = 0

The name goes on the LEFT.
The value goes on the RIGHT.

Names can use letters, numbers, and underscores.
But they can't start with a number!]],
            },
            {
                title = "Using Variables",
                content = [[
Once you have a variable, you can USE it!

    steps = 3
    print(steps)  # Shows: 3

Variables make code flexible.
Change the variable, change the behavior!]],
            },
            {
                title = "The print() Command",
                content = [[
print() shows a value in the console:

    print("Hello!")    # Shows: Hello!
    print(42)          # Shows: 42

    x = 10
    print(x)           # Shows: 10

Use print() to check your variables!]],
            },
        },
    },

    changingVariables = {
        title = "Changing Variables",
        content = [[
Variables can CHANGE their value!

    count = 1
    print(count)  # Shows: 1

    count = 2
    print(count)  # Shows: 2

The old value is replaced by the new one.
That's why they're called "variables" - they can vary!]],
    },

    mathOperations = {
        title = "Math with Variables",
        content = [[
You can do math with variables:

    x = 5
    y = x + 3      # y is now 8
    z = x * 2      # z is now 10

You can even use a variable to update itself:

    count = 1
    count = count + 1  # count is now 2]],
    },
}

--============================================================================
-- LEVEL DEFINITIONS
--============================================================================

Stage2.Levels = {
    --========================================
    -- Level 2-1: First Variable
    --========================================
    ["2-1"] = {
        name = "Your First Variable",
        description = "Create a variable and use print() to see its value",

        type = "guided",
        allowEditing = true,

        preWrittenCode = [[
# Create a variable called "steps" with value 3
# Then use print() to show it

steps = 3
print(steps)
]],

        objectives = {
            "Create a variable named 'steps'",
            "Set its value to 3",
            "Use print() to display it",
        },

        hints = {
            "The code is already written for you!",
            "Just press RUN to see what happens",
            "Look at the console output",
        },

        successMessage = "You created your first variable!",

        gridSize = {3, 3},
        startPosition = {1, 1},
        startDirection = "north",
        goalPosition = {1, 1},  -- No movement needed

        walls = {},
        obstacles = {},

        preTutorial = "intro",
        expectedOutput = {"3"},
    },

    --========================================
    -- Level 2-2: Using Variables
    --========================================
    ["2-2"] = {
        name = "Using Variables",
        description = "Use a variable to control how many times you move",

        type = "guided",
        allowEditing = true,

        preWrittenCode = [[
# This variable controls how many times we move
steps = 3

# We'll learn loops soon, but for now:
# Move forward 'steps' times manually
move_forward()
move_forward()
move_forward()

print("I moved", steps, "times!")
]],

        objectives = {
            "Understand how variables store values",
            "Reach the goal 3 steps away",
        },

        hints = {
            "Run the code to see it work",
            "The variable 'steps' holds the number 3",
            "We move forward 3 times to match",
        },

        successMessage = "Variables store data for later use!",

        gridSize = {5, 3},
        startPosition = {0, 1},
        startDirection = "east",
        goalPosition = {3, 1},

        walls = {},
        obstacles = {},
    },

    --========================================
    -- Level 2-3: Change the Variable
    --========================================
    ["2-3"] = {
        name = "Change the Value",
        description = "Modify the variable to reach a different goal",

        type = "practice",
        allowEditing = true,

        preWrittenCode = [[
# Change this number to reach the goal!
steps = 2  # <-- Change this value

# Don't change the code below
move_forward()
move_forward()
move_forward()
move_forward()
move_forward()

print("Moved forward!")
]],

        objectives = {
            "Change the 'steps' variable",
            "Figure out the right number to reach the goal",
        },

        hints = {
            "Count how many steps to the goal",
            "The goal is 4 steps away",
            "Change steps = 2 to steps = 4",
        },

        successMessage = "You changed a variable to control behavior!",

        gridSize = {6, 3},
        startPosition = {0, 1},
        startDirection = "east",
        goalPosition = {4, 1},

        walls = {},
        obstacles = {},

        postTutorial = "changingVariables",
    },

    --========================================
    -- Level 2-4: Multiple Variables
    --========================================
    ["2-4"] = {
        name = "Multiple Variables",
        description = "Use multiple variables to plan your path",

        type = "practice",
        allowEditing = true,

        preWrittenCode = [[
# Use these variables to plan your moves
forward_steps = 2
right_turns = 1
more_steps = 2

# Your movement code here:

]],

        objectives = {
            "Create a path using the variables as a guide",
            "Move forward, turn, move again",
        },

        hints = {
            "Move forward 2 times first",
            "Then turn right once",
            "Then move forward 2 more times",
        },

        successMessage = "You used multiple variables to plan!",

        gridSize = {5, 5},
        startPosition = {0, 0},
        startDirection = "north",
        goalPosition = {2, 2},

        walls = {},
        obstacles = {},
    },

    --========================================
    -- Level 2-5: Variable Math
    --========================================
    ["2-5"] = {
        name = "Variable Math",
        description = "Use math to calculate values",

        type = "practice",
        allowEditing = true,

        preWrittenCode = [[
# Calculate the total steps needed
first_part = 2
second_part = 3
total = first_part + second_part

print("Total steps:", total)

# Now move that many times!

]],

        objectives = {
            "Use addition to calculate total steps",
            "Move the calculated number of times",
        },

        hints = {
            "2 + 3 = 5 total steps",
            "Move forward 5 times",
            "print() shows you the calculated value",
        },

        successMessage = "You did math with variables!",

        gridSize = {7, 3},
        startPosition = {0, 1},
        startDirection = "east",
        goalPosition = {5, 1},

        walls = {},
        obstacles = {},

        preTutorial = "mathOperations",
    },

    --========================================
    -- Level 2-6: Update a Variable
    --========================================
    ["2-6"] = {
        name = "Updating Variables",
        description = "Change a variable's value during the program",

        type = "practice",
        allowEditing = true,

        preWrittenCode = [[
# Start with position 0
position = 0
print("Starting at:", position)

# Move and update position
move_forward()
position = position + 1
print("Now at:", position)

# Keep going!

]],

        objectives = {
            "Track your position with a variable",
            "Update the variable as you move",
            "Reach position 3",
        },

        hints = {
            "Each move_forward() should add 1 to position",
            "Use: position = position + 1",
            "Print the position to track progress",
        },

        successMessage = "You tracked state with a variable!",

        gridSize = {5, 3},
        startPosition = {0, 1},
        startDirection = "east",
        goalPosition = {3, 1},

        walls = {},
        obstacles = {},
    },

    --========================================
    -- Level 2-7: Challenge - The Calculator
    --========================================
    ["2-7"] = {
        name = "The Path Calculator",
        description = "Calculate a complex path using variables",

        type = "challenge",
        allowEditing = true,

        preWrittenCode = [[
# Calculate your path!
width = 3   # How far to go right
height = 2  # How far to go up

# Your job: use these variables to reach the goal
# The goal is at position (width, height)

]],

        objectives = {
            "Use the width and height variables",
            "Navigate to the goal position",
        },

        hints = {
            "Go forward 'width' times (3)",
            "Turn left to face up",
            "Go forward 'height' times (2)",
        },

        successMessage = "You're thinking like a programmer!",

        gridSize = {5, 5},
        startPosition = {0, 0},
        startDirection = "east",
        goalPosition = {3, 2},

        walls = {},
        obstacles = {},
    },
}

--============================================================================
-- HELPER FUNCTIONS
--============================================================================

function Stage2.getLevelCount()
    local count = 0
    for _ in pairs(Stage2.Levels) do
        count = count + 1
    end
    return count
end

function Stage2.getLevel(levelId)
    return Stage2.Levels[levelId]
end

function Stage2.getAllLevelIds()
    local ids = {}
    for id in pairs(Stage2.Levels) do
        table.insert(ids, id)
    end
    table.sort(ids)
    return ids
end

return Stage2
