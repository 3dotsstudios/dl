--[[
    Stage5_Functions.lua
    =====================
    Stage 5: Functions

    This stage teaches:
    - Defining functions with def
    - Parameters and arguments
    - Return values
    - Function scope
    - Code reusability

    Location: ReplicatedStorage/LevelData/Stage5_Functions.lua
]]

local Stage5 = {}

--============================================================================
-- STAGE METADATA
--============================================================================

Stage5.StageInfo = {
    number = 5,
    name = "Functions",
    description = "Create reusable code with functions",

    learningObjectives = {
        "Define functions with def",
        "Use parameters to customize behavior",
        "Return values from functions",
        "Understand function scope",
        "Write reusable, organized code",
    },

    concepts = {
        "function definition",
        "def keyword",
        "parameters",
        "arguments",
        "return values",
        "scope",
        "code reuse",
    },

    unlockedCommands = {
        "pick_up",
        "put_down",
        "use_item",
        "has_item",
    },

    estimatedMinutes = 35,
}

--============================================================================
-- TUTORIAL CONTENT
--============================================================================

Stage5.Tutorials = {
    intro = {
        title = "Functions: Your Own Commands",
        pages = {
            {
                title = "What is a Function?",
                content = [[
A FUNCTION is a reusable block of code with a name.

You've been using functions already!
    move_forward()  ← This is a function!
    print()         ← This is a function!

Now you'll learn to CREATE your own functions!]],
            },
            {
                title = "Defining a Function",
                content = [[
Use 'def' to define a new function:

    def move_twice():
        move_forward()
        move_forward()

Now you can use it:

    move_twice()  # Moves forward 2 times!
    move_twice()  # Moves forward 2 more times!]],
            },
            {
                title = "The def Syntax",
                content = [[
    def function_name():
        # code here
        # more code

Key parts:
• def - keyword to start definition
• function_name - you choose the name
• () - parentheses (required)
• : - colon at the end
• Indented code is the function body]],
            },
            {
                title = "Calling Your Function",
                content = [[
DEFINING a function doesn't run it!
You must CALL the function to run its code:

    def say_hello():
        print("Hello!")

    # Nothing happened yet!

    say_hello()  # NOW it prints "Hello!"
    say_hello()  # Prints again!]],
            },
        },
    },

    parameters = {
        title = "Function Parameters",
        content = [[
PARAMETERS let you customize function behavior:

    def move_steps(count):
        for i in range(count):
            move_forward()

    move_steps(3)  # Moves 3 times
    move_steps(5)  # Moves 5 times

The value you pass (3 or 5) is called an ARGUMENT.
Inside the function, it becomes the PARAMETER 'count'.]],
    },

    returnValues = {
        title = "Return Values",
        content = [[
Functions can RETURN a value:

    def add(a, b):
        result = a + b
        return result

    total = add(3, 4)  # total is now 7
    print(total)       # Prints: 7

'return' sends a value back to where
the function was called.]],
    },

    scope = {
        title = "Variable Scope",
        content = [[
Variables inside a function are LOCAL:

    def my_function():
        secret = 42  # Only exists inside!
        print(secret)

    my_function()  # Works: prints 42
    print(secret)  # ERROR: secret doesn't exist here!

Variables created outside functions are GLOBAL
and can be read (but not changed) inside functions.]],
    },
}

--============================================================================
-- LEVEL DEFINITIONS
--============================================================================

Stage5.Levels = {
    --========================================
    -- Level 5-1: First Function
    --========================================
    ["5-1"] = {
        name = "Your First Function",
        description = "Define and call a simple function",

        type = "guided",
        allowEditing = true,

        preWrittenCode = [[
# Define a function that moves forward twice

def move_twice():
    move_forward()
    move_forward()

# Now call it!
move_twice()
move_twice()  # Call it again!
]],

        objectives = {
            "Understand function definition",
            "Call a function multiple times",
        },

        hints = {
            "The function is already defined",
            "Each call to move_twice() moves 2 steps",
            "2 calls × 2 steps = 4 steps total",
        },

        successMessage = "You defined and used a function!",

        gridSize = {6, 3},
        startPosition = {0, 1},
        startDirection = "east",
        goalPosition = {4, 1},

        walls = {},
        obstacles = {},

        preTutorial = "intro",
    },

    --========================================
    -- Level 5-2: Create Your Own
    --========================================
    ["5-2"] = {
        name = "DIY Function",
        description = "Create your own function",

        type = "practice",
        allowEditing = true,

        preWrittenCode = [[
# Create a function called 'turn_around'
# It should turn 180 degrees (turn right twice)

def turn_around():
    # Your code here!
    pass  # Remove this line when you add code

# Test your function
move_forward()
turn_around()
move_forward()
]],

        objectives = {
            "Define the turn_around function",
            "Make it turn 180 degrees",
        },

        hints = {
            "turn_around needs to turn right twice",
            "Replace 'pass' with your turn code",
            "Use turn_right() inside the function",
        },

        successMessage = "You created your own function!",

        gridSize = {5, 3},
        startPosition = {2, 1},
        startDirection = "east",
        goalPosition = {2, 1},

        walls = {},
        obstacles = {},
    },

    --========================================
    -- Level 5-3: Parameters
    --========================================
    ["5-3"] = {
        name = "Custom Steps",
        description = "Use parameters to customize behavior",

        type = "guided",
        allowEditing = true,

        preWrittenCode = [[
# A function with a parameter!

def move_steps(count):
    for i in range(count):
        move_forward()

# Call with different arguments
move_steps(2)  # Move 2 steps
turn_right()
move_steps(3)  # Move 3 steps
]],

        objectives = {
            "Understand parameters and arguments",
            "Call function with different values",
        },

        hints = {
            "count is the parameter",
            "2 and 3 are the arguments",
            "The function adapts to whatever number you pass",
        },

        successMessage = "You used function parameters!",

        gridSize = {6, 6},
        startPosition = {0, 0},
        startDirection = "north",
        goalPosition = {3, 2},

        walls = {},
        obstacles = {},

        preTutorial = "parameters",
    },

    --========================================
    -- Level 5-4: Multiple Parameters
    --========================================
    ["5-4"] = {
        name = "Multiple Inputs",
        description = "Functions with multiple parameters",

        type = "practice",
        allowEditing = true,

        preWrittenCode = [[
# Function with multiple parameters

def move_and_turn(steps, direction):
    for i in range(steps):
        move_forward()

    if direction == "left":
        turn_left()
    elif direction == "right":
        turn_right()

# Navigate the path
move_and_turn(2, "right")
move_and_turn(3, "left")
move_and_turn(1, "right")
]],

        objectives = {
            "Use multiple parameters",
            "Pass multiple arguments",
        },

        hints = {
            "First argument is the step count",
            "Second argument is the turn direction",
            "Arguments are separated by commas",
        },

        successMessage = "Multiple parameters mastered!",

        gridSize = {6, 6},
        startPosition = {0, 0},
        startDirection = "east",
        goalPosition = {5, 3},

        walls = {},
        obstacles = {},
    },

    --========================================
    -- Level 5-5: Return Values
    --========================================
    ["5-5"] = {
        name = "Give It Back",
        description = "Functions that return values",

        type = "guided",
        allowEditing = true,

        preWrittenCode = [[
# A function that returns a value

def calculate_steps(width, height):
    total = width + height
    return total

# Use the returned value
steps_needed = calculate_steps(3, 2)
print("Steps needed:", steps_needed)

# Move that many times
for i in range(steps_needed):
    if i < 3:
        move_forward()
    else:
        if i == 3:
            turn_right()
        move_forward()
]],

        objectives = {
            "Understand return values",
            "Store returned value in a variable",
        },

        hints = {
            "return sends a value back",
            "The returned value is stored in steps_needed",
            "You can use returned values like any other value",
        },

        successMessage = "You used return values!",

        gridSize = {6, 6},
        startPosition = {0, 0},
        startDirection = "east",
        goalPosition = {3, 2},

        walls = {},
        obstacles = {},

        preTutorial = "returnValues",
    },

    --========================================
    -- Level 5-6: The Collector
    --========================================
    ["5-6"] = {
        name = "Item Collector",
        description = "Use functions to collect items",

        type = "practice",
        allowEditing = true,

        preWrittenCode = [[
# Define a function to collect an item

def collect_item():
    if has_item():
        print("Already holding something!")
        return False

    move_forward()
    pick_up()
    print("Collected item!")
    return True

# Collect and deliver items
collect_item()
move_forward()
move_forward()
put_down()
print("Delivered!")
]],

        objectives = {
            "Use has_item() to check inventory",
            "Pick up and put down items",
        },

        hints = {
            "pick_up() grabs an item in front of you",
            "put_down() places your held item",
            "has_item() checks if you're holding something",
        },

        successMessage = "You're a master collector!",

        gridSize = {6, 3},
        startPosition = {0, 1},
        startDirection = "east",
        goalPosition = {4, 1},

        walls = {},
        obstacles = {},
        pickables = {{1, 1}},  -- Item to collect
    },

    --========================================
    -- Level 5-7: Challenge - The Robot
    --========================================
    ["5-7"] = {
        name = "Robot Helper",
        description = "Build a set of helper functions",

        type = "challenge",
        allowEditing = true,

        preWrittenCode = [[
# Create helper functions for the robot!

def go_to_item():
    # Move to where the item is
    pass  # Your code here

def bring_to_goal():
    # Pick up item and bring to goal
    pass  # Your code here

def complete_task():
    go_to_item()
    bring_to_goal()
    print("Task complete!")

# Run the task
complete_task()
]],

        objectives = {
            "Implement the helper functions",
            "Collect item and bring to goal",
        },

        hints = {
            "Break the task into steps",
            "go_to_item: navigate to the item location",
            "bring_to_goal: pick up, navigate, put down",
        },

        successMessage = "Your robot helper works perfectly!",

        gridSize = {7, 7},
        startPosition = {0, 0},
        startDirection = "north",
        goalPosition = {6, 6},

        walls = {},
        obstacles = {},
        pickables = {{3, 3}},
    },
}

--============================================================================
-- HELPER FUNCTIONS
--============================================================================

function Stage5.getLevelCount()
    local count = 0
    for _ in pairs(Stage5.Levels) do
        count = count + 1
    end
    return count
end

function Stage5.getLevel(levelId)
    return Stage5.Levels[levelId]
end

function Stage5.getAllLevelIds()
    local ids = {}
    for id in pairs(Stage5.Levels) do
        table.insert(ids, id)
    end
    table.sort(ids)
    return ids
end

return Stage5
