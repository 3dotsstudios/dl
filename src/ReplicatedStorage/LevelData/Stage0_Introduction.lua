--[[
    Stage0_Introduction.lua
    ========================
    Stage 0: Introduction to Code

    This stage teaches the absolute fundamentals:
    - What is code/programming?
    - What is Python?
    - How does code execute (top to bottom)?
    - Cause and effect relationship

    NO CODING REQUIRED - Observation only

    Location: ReplicatedStorage/LevelData/Stage0_Introduction.lua
]]

local Stage0 = {}

--============================================================================
-- STAGE METADATA
--============================================================================

Stage0.StageInfo = {
    number = 0,
    name = "Introduction to Code",
    description = "Discover what programming is and how code controls computers",

    learningObjectives = {
        "Understand what Python is",
        "See how commands control a character",
        "Observe code running top-to-bottom",
        "Understand cause and effect in programming",
    },

    concepts = {
        "code",
        "programming",
        "commands",
        "execution order",
        "cause and effect",
    },

    -- No commands unlocked in Stage 0 (observation only)
    unlockedCommands = {},

    -- Estimated completion time
    estimatedMinutes = 5,
}

--============================================================================
-- TUTORIAL CONTENT
--============================================================================

Stage0.Tutorials = {
    -- Introduction to programming
    intro = {
        title = "Welcome, Future Programmer!",
        pages = {
            {
                title = "What is Programming?",
                content = [[
Programming is how we talk to computers!

Just like you use words to tell a friend what to do,
we use CODE to tell computers what to do.

Code is just instructions written in a special language
that computers can understand.]],
                image = nil,
            },
            {
                title = "What is Python?",
                content = [[
Python is one of many programming languages.

It's called Python not because of the snake,
but because its creator liked Monty Python! 🐍

Python is great for beginners because:
• It reads almost like English
• It's used by real companies like Google and NASA
• It's perfect for learning how to think like a programmer]],
                image = nil,
            },
            {
                title = "How Code Works",
                content = [[
Code runs ONE LINE AT A TIME.

Imagine reading a recipe:
1. First, get the ingredients
2. Then, mix them together
3. Finally, put it in the oven

Computers follow code the same way -
from the TOP of the page to the BOTTOM.]],
                image = nil,
            },
            {
                title = "Let's Watch Code in Action!",
                content = [[
In the next level, you'll see real Python code!

Don't worry - you don't need to write anything yet.
Just watch and observe what happens.

Press the RUN button and see how the code
controls the character on screen!]],
                image = nil,
            },
        },
    },

    -- After level 0-1
    afterLevel1 = {
        title = "Great Job Watching!",
        content = [[
You just saw code in action!

Notice how each command did something:
• move_forward() - made the character walk
• turn_right() - made the character turn

In Python, we call these FUNCTION CALLS.
They tell the computer to DO something.]],
    },

    -- After level 0-2
    afterLevel2 = {
        title = "Order Matters!",
        content = [[
Did you notice the order?

The character did exactly what the code said,
in exactly the order it was written.

If we swapped two lines of code,
the character would move differently!

This is why the ORDER of your code matters.]],
    },
}

--============================================================================
-- LEVEL DEFINITIONS
--============================================================================

Stage0.Levels = {
    --========================================
    -- Level 0-1: First Code Observation
    --========================================
    ["0-1"] = {
        name = "What is Code?",
        description = "Watch your first Python code in action!",

        -- Level type
        type = "observation",  -- Player cannot edit, just watches
        allowEditing = false,
        showRunButton = true,

        -- The code to show (read-only)
        preWrittenCode = [[
# This is Python code!
# Lines starting with # are comments (notes for humans)

# Watch what happens when this code runs:

move_forward()
move_forward()
turn_right()
move_forward()
]],

        -- Objectives for completion
        objectives = {
            "Watch the character follow the code",
            "Notice how each command does something",
        },

        -- Hints to display
        hints = {
            "Press the green RUN button to see the code work!",
            "Watch the character - it follows the instructions!",
        },

        -- Success message
        successMessage = "You just watched your first program run!",

        -- Grid setup
        gridSize = {5, 5},
        startPosition = {0, 0},
        startDirection = "north",
        goalPosition = {1, 2},

        -- No walls for simple introduction
        walls = {},
        obstacles = {},

        -- Tutorial to show before level
        preTutorial = "intro",

        -- Tutorial to show after completion
        postTutorial = "afterLevel1",
    },

    --========================================
    -- Level 0-2: Execution Order
    --========================================
    ["0-2"] = {
        name = "Code Runs Top to Bottom",
        description = "See how code executes line by line",

        type = "observation",
        allowEditing = false,
        showRunButton = true,

        preWrittenCode = [[
# Code runs one line at a time
# From TOP to BOTTOM!

# Line 1: Move forward
move_forward()

# Line 2: Turn left
turn_left()

# Line 3: Move forward again
move_forward()

# Line 4: Jump!
jump()
]],

        objectives = {
            "Watch the execution order",
            "Notice how Line 1 runs before Line 2",
        },

        hints = {
            "Pay attention to the order of actions!",
            "The character does exactly what each line says",
        },

        successMessage = "Now you understand execution order!",

        gridSize = {5, 5},
        startPosition = {2, 2},
        startDirection = "north",
        goalPosition = {1, 1},

        walls = {},
        obstacles = {},

        postTutorial = "afterLevel2",
    },
}

--============================================================================
-- QUIZ QUESTIONS (Optional knowledge checks)
--============================================================================

Stage0.QuizQuestions = {
    {
        question = "What is Python?",
        options = {
            "A type of snake",
            "A programming language",
            "A video game",
            "A type of computer",
        },
        correctAnswer = 2,
        explanation = "Python is a programming language - a way to give instructions to computers!",
    },
    {
        question = "In what order does code run?",
        options = {
            "From bottom to top",
            "In random order",
            "From top to bottom",
            "All at once",
        },
        correctAnswer = 3,
        explanation = "Code runs from TOP to BOTTOM, one line at a time!",
    },
    {
        question = "What does move_forward() do?",
        options = {
            "Makes the character jump",
            "Makes the character turn",
            "Makes the character walk forward",
            "Does nothing",
        },
        correctAnswer = 3,
        explanation = "move_forward() is a command that makes the character walk forward one step!",
    },
}

--============================================================================
-- HELPER FUNCTIONS
--============================================================================

function Stage0.getLevelCount()
    local count = 0
    for _ in pairs(Stage0.Levels) do
        count = count + 1
    end
    return count
end

function Stage0.getLevel(levelId)
    return Stage0.Levels[levelId]
end

function Stage0.getAllLevelIds()
    local ids = {}
    for id in pairs(Stage0.Levels) do
        table.insert(ids, id)
    end
    table.sort(ids)
    return ids
end

return Stage0
