--[[
    Stage6_DataStructures.lua
    ==========================
    Stage 6: Data Structures

    This stage teaches:
    - Lists (arrays)
    - Indexing and slicing
    - List methods (append, pop, etc.)
    - Iterating over lists
    - Nested lists

    Location: ReplicatedStorage/LevelData/Stage6_DataStructures.lua
]]

local Stage6 = {}

--============================================================================
-- STAGE METADATA
--============================================================================

Stage6.StageInfo = {
    number = 6,
    name = "Data Structures",
    description = "Work with lists and collections",

    learningObjectives = {
        "Create and use lists",
        "Access elements by index",
        "Modify lists with methods",
        "Loop through list elements",
        "Understand nested lists",
    },

    concepts = {
        "lists",
        "indexing",
        "zero-based indexing",
        "list methods",
        "iteration",
        "nested lists",
    },

    unlockedCommands = {
        "get_position",
        "get_direction",
    },

    estimatedMinutes = 35,
}

--============================================================================
-- TUTORIAL CONTENT
--============================================================================

Stage6.Tutorials = {
    intro = {
        title = "Lists: Collections of Data",
        pages = {
            {
                title = "What is a List?",
                content = [[
A LIST holds multiple values in order:

    my_list = [1, 2, 3, 4, 5]
    colors = ["red", "green", "blue"]
    empty = []

Lists use square brackets [ ]
Items are separated by commas.]],
            },
            {
                title = "Accessing Items",
                content = [[
Use INDEX numbers to access items:

    fruits = ["apple", "banana", "cherry"]
    #         index 0    index 1    index 2

    print(fruits[0])  # "apple"
    print(fruits[1])  # "banana"
    print(fruits[2])  # "cherry"

IMPORTANT: Indexing starts at 0, not 1!]],
            },
            {
                title = "Negative Indexing",
                content = [[
Negative indexes count from the end:

    nums = [10, 20, 30, 40, 50]

    print(nums[-1])  # 50 (last item)
    print(nums[-2])  # 40 (second to last)

This is useful when you don't know
how long the list is!]],
            },
            {
                title = "List Length",
                content = [[
len() tells you how many items:

    my_list = [1, 2, 3, 4, 5]
    length = len(my_list)  # 5

    print(length)  # 5

You can use this in loops:

    for i in range(len(my_list)):
        print(my_list[i])]],
            },
        },
    },

    modifying = {
        title = "Modifying Lists",
        content = [[
Change items by index:
    nums = [1, 2, 3]
    nums[0] = 10      # [10, 2, 3]

Add items:
    nums.append(4)    # Adds to end

Remove items:
    nums.pop()        # Remove last
    nums.pop(0)       # Remove first

Combine lists:
    a = [1, 2]
    b = [3, 4]
    c = a + b         # [1, 2, 3, 4]]],
    },

    iterating = {
        title = "Looping Through Lists",
        content = [[
Loop through items directly:

    commands = ["forward", "left", "forward"]

    for cmd in commands:
        print(cmd)

Or with index:

    for i in range(len(commands)):
        print(i, commands[i])

The first way is simpler.
The second way gives you the index too.]],
    },
}

--============================================================================
-- LEVEL DEFINITIONS
--============================================================================

Stage6.Levels = {
    --========================================
    -- Level 6-1: First List
    --========================================
    ["6-1"] = {
        name = "Making a List",
        description = "Create and explore your first list",

        type = "guided",
        allowEditing = true,

        preWrittenCode = [[
# Create a list of moves

moves = ["forward", "forward", "right", "forward"]

# Print the whole list
print("My moves:", moves)

# Print individual items
print("First move:", moves[0])
print("Second move:", moves[1])
print("Last move:", moves[-1])
print("Total moves:", len(moves))
]],

        objectives = {
            "Create a list",
            "Access items by index",
            "Use len() to get list length",
        },

        hints = {
            "Run the code to see list indexing",
            "Notice [0] is the FIRST item",
            "[-1] is the LAST item",
        },

        successMessage = "You created your first list!",

        gridSize = {3, 3},
        startPosition = {1, 1},
        startDirection = "north",
        goalPosition = {1, 1},

        walls = {},
        obstacles = {},

        preTutorial = "intro",
    },

    --========================================
    -- Level 6-2: List of Commands
    --========================================
    ["6-2"] = {
        name = "Command List",
        description = "Execute commands from a list",

        type = "practice",
        allowEditing = true,

        preWrittenCode = [[
# Store commands in a list and execute them!

commands = ["forward", "forward", "right", "forward", "forward"]

for cmd in commands:
    if cmd == "forward":
        move_forward()
    elif cmd == "right":
        turn_right()
    elif cmd == "left":
        turn_left()

print("All commands executed!")
]],

        objectives = {
            "Loop through a list",
            "Execute different actions based on list items",
        },

        hints = {
            "Each item in the list is a command name",
            "The for loop goes through each command",
            "If-elif checks which command it is",
        },

        successMessage = "You executed commands from a list!",

        gridSize = {5, 5},
        startPosition = {0, 0},
        startDirection = "north",
        goalPosition = {2, 2},

        walls = {},
        obstacles = {},

        preTutorial = "iterating",
    },

    --========================================
    -- Level 6-3: Modify the List
    --========================================
    ["6-3"] = {
        name = "Fix the Route",
        description = "Modify the list to reach the goal",

        type = "practice",
        allowEditing = true,

        preWrittenCode = [[
# This route is wrong! Fix it by modifying the list.

route = ["forward", "forward", "left", "forward"]
# Hint: Change "left" to "right"!

# Change an item:
# route[2] = "right"  # Uncomment and modify this!

# Execute the route
for move in route:
    if move == "forward":
        move_forward()
    elif move == "right":
        turn_right()
    elif move == "left":
        turn_left()
]],

        objectives = {
            "Identify the wrong command",
            "Modify the list to fix it",
        },

        hints = {
            "The current route goes wrong direction",
            "Change index 2 from 'left' to 'right'",
            "Uncomment the route[2] = 'right' line",
        },

        successMessage = "You fixed the route by modifying the list!",

        gridSize = {5, 5},
        startPosition = {0, 0},
        startDirection = "east",
        goalPosition = {2, 2},

        walls = {},
        obstacles = {},

        preTutorial = "modifying",
    },

    --========================================
    -- Level 6-4: Building a List
    --========================================
    ["6-4"] = {
        name = "Build Your Route",
        description = "Create a list of moves dynamically",

        type = "practice",
        allowEditing = true,

        preWrittenCode = [[
# Build a route by adding commands

route = []  # Start with empty list

# Add commands to the route
route.append("forward")
route.append("forward")
route.append("right")
route.append("forward")

print("Route:", route)
print("Length:", len(route))

# Execute the route
for move in route:
    if move == "forward":
        move_forward()
    elif move == "right":
        turn_right()
]],

        objectives = {
            "Build a list using append()",
            "Execute the built list",
        },

        hints = {
            "append() adds to the end of the list",
            "Add more commands to reach the goal",
            "The goal requires going forward and right",
        },

        successMessage = "You built a route dynamically!",

        gridSize = {5, 5},
        startPosition = {0, 2},
        startDirection = "east",
        goalPosition = {2, 1},

        walls = {},
        obstacles = {},
    },

    --========================================
    -- Level 6-5: Position Tracking
    --========================================
    ["6-5"] = {
        name = "Where Am I?",
        description = "Track position using get_position()",

        type = "practice",
        allowEditing = true,

        preWrittenCode = [[
# Track your position as a list [x, z]

pos = get_position()
print("Starting position:", pos)

move_forward()
move_forward()

pos = get_position()
print("Current position:", pos)

# Position is a list: [x, z]
x = pos[0]
z = pos[1]
print("X coordinate:", x)
print("Z coordinate:", z)
]],

        objectives = {
            "Use get_position() to get coordinates",
            "Access list elements for x and z",
        },

        hints = {
            "get_position() returns [x, z]",
            "pos[0] is the x coordinate",
            "pos[1] is the z coordinate",
        },

        successMessage = "You tracked your position!",

        gridSize = {5, 5},
        startPosition = {0, 0},
        startDirection = "east",
        goalPosition = {2, 0},

        walls = {},
        obstacles = {},
    },

    --========================================
    -- Level 6-6: Coordinate Navigation
    --========================================
    ["6-6"] = {
        name = "Go To Coordinates",
        description = "Navigate to specific coordinates",

        type = "challenge",
        allowEditing = true,

        preWrittenCode = [[
# Navigate to target coordinates

target = [3, 2]  # Where we want to go

current = get_position()
print("Current:", current)
print("Target:", target)

# Calculate how far to go
x_diff = target[0] - current[0]
z_diff = target[1] - current[1]

print("Need to move X:", x_diff)
print("Need to move Z:", z_diff)

# Move in X direction
for i in range(x_diff):
    move_forward()

# Turn and move in Z direction
turn_right()
for i in range(z_diff):
    move_forward()
]],

        objectives = {
            "Calculate distance to target",
            "Navigate using coordinates",
        },

        hints = {
            "Subtract current from target to get distance",
            "Move in X direction first",
            "Then turn and move in Z direction",
        },

        successMessage = "Coordinate navigation complete!",

        gridSize = {6, 6},
        startPosition = {0, 0},
        startDirection = "east",
        goalPosition = {3, 2},

        walls = {},
        obstacles = {},
    },

    --========================================
    -- Level 6-7: Waypoint Path
    --========================================
    ["6-7"] = {
        name = "Waypoint Navigator",
        description = "Follow a list of waypoints",

        type = "challenge",
        allowEditing = true,

        preWrittenCode = [[
# Navigate through multiple waypoints

waypoints = [
    [2, 0],
    [2, 2],
    [4, 2],
    [4, 4]
]

def go_to(target):
    current = get_position()
    x_diff = target[0] - current[0]
    z_diff = target[1] - current[1]

    # Navigate to target (simplified)
    for i in range(abs(x_diff)):
        move_forward()

    turn_right()
    for i in range(abs(z_diff)):
        move_forward()

# Visit each waypoint
for waypoint in waypoints:
    print("Going to:", waypoint)
    go_to(waypoint)

print("All waypoints visited!")
]],

        objectives = {
            "Use nested lists for waypoints",
            "Iterate through waypoint list",
            "Navigate to each waypoint",
        },

        hints = {
            "Each waypoint is a [x, z] list",
            "The outer list holds all waypoints",
            "Loop through and visit each one",
        },

        successMessage = "Master navigator!",

        gridSize = {6, 6},
        startPosition = {0, 0},
        startDirection = "east",
        goalPosition = {4, 4},

        walls = {},
        obstacles = {},
    },
}

--============================================================================
-- HELPER FUNCTIONS
--============================================================================

function Stage6.getLevelCount()
    local count = 0
    for _ in pairs(Stage6.Levels) do
        count = count + 1
    end
    return count
end

function Stage6.getLevel(levelId)
    return Stage6.Levels[levelId]
end

function Stage6.getAllLevelIds()
    local ids = {}
    for id in pairs(Stage6.Levels) do
        table.insert(ids, id)
    end
    table.sort(ids)
    return ids
end

return Stage6
