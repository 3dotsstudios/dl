# Python Learning Game for Roblox

A comprehensive educational game that teaches Python programming from absolute zero to expert level through interactive gameplay.

## Overview

This Roblox game teaches real Python programming concepts through a safe, sandboxed Python-like interpreter built in Luau. Players learn by controlling a character using Python commands, progressing from simple movement to complex algorithms.

## Features

### Core Systems

- **Python Interpreter**: A safe Python-like interpreter in Luau with:
  - Full lexer and parser for Python-like syntax
  - Variable and scope management
  - Support for functions, loops, and conditions
  - Python-style error messages (SyntaxError, NameError, etc.)

- **Command Whitelist**: Security-focused command system where only approved commands can execute, mapped to game actions.

- **Input Controller**: Full support for:
  - Keyboard typing (primary)
  - Controller command picker (secondary)
  - Seamless switching between input methods

- **Progression System**: DataStore-backed save system tracking:
  - Completed levels and stages
  - Unlocked commands
  - Achievements and statistics

- **UI System**: Complete user interface including:
  - Main menu with animated decorations
  - Level select with stage/level grids
  - Code editor with line numbers
  - Achievement notifications and list view
  - Tutorial dialog system

- **Sound Manager**: Full audio support for:
  - Background music with crossfade
  - UI sound effects
  - Gameplay feedback sounds

### Learning Stages (50+ Levels)

| Stage | Name | Levels | Concepts |
|-------|------|--------|----------|
| 0 | Introduction | 2 | What is code, execution order |
| 1 | Basic Commands | 8 | Function calls, sequential execution |
| 2 | Variables | 7 | Assignment, numbers, data types |
| 3 | Conditions | 7 | if/else, booleans, comparison |
| 4 | Loops | 8 | for, while, range, iteration |
| 5 | Functions | 7 | def, parameters, return values |
| 6 | Data Structures | 7 | Lists, indexing, nested data |
| 7 | Mini Projects | 4 | Algorithms, problem solving |
| 8 | Advanced | 5 | Optimization, complex logic |

### Available Commands

**Stage 1 (Movement)**:
- `move_forward()` - Walk one step forward
- `move_backward()` - Walk one step backward
- `turn_left()` - Turn 90° left
- `turn_right()` - Turn 90° right
- `jump()` - Jump over obstacles
- `wait(seconds)` - Pause execution

**Stage 2+ (Output)**:
- `print()` - Display values in console

**Stage 3+ (Sensing)**:
- `is_blocked()` - Check if path is blocked
- `can_move(direction)` - Check movement possibility
- `at_goal()` - Check if at goal
- `sense_color()` - Detect floor color

**Stage 5+ (Interaction)**:
- `pick_up()` - Pick up items
- `put_down()` - Put down items
- `use_item()` - Use held item
- `has_item()` - Check if holding item

**Stage 6+ (Advanced)**:
- `get_position()` - Get current coordinates
- `get_direction()` - Get facing direction

**Stage 8+ (Expert)**:
- `measure_distance()` - Measure distance to object
- `send_message()` - Communication for multiplayer

### Built-in Functions

- `print()` - Output to console
- `len()` - Get length of list/string
- `range()` - Generate number sequences
- `int()` - Convert to integer
- `str()` - Convert to string
- `abs()` - Absolute value
- `min()` / `max()` - Find minimum/maximum
- `type()` - Get value type

## Project Structure

```
src/
├── ServerScriptService/
│   └── GameServer.server.lua       # Server initialization & level building
│
├── StarterPlayer/
│   └── StarterPlayerScripts/
│       └── GameClient.client.lua   # Client game initialization
│
├── ReplicatedStorage/
│   ├── Modules/
│   │   ├── PythonInterpreter.lua   # Python parser & executor
│   │   ├── CommandHandler.lua      # Command execution & whitelist
│   │   ├── InputController.lua     # Keyboard/controller handling
│   │   ├── GUIController.lua       # Code editor UI
│   │   ├── ProgressionSystem.lua   # Save data & progression
│   │   ├── GameController.lua      # Main game orchestration
│   │   ├── MainMenuUI.lua          # Main menu interface
│   │   ├── LevelSelectUI.lua       # Level selection interface
│   │   ├── AchievementUI.lua       # Achievement system UI
│   │   └── SoundManager.lua        # Audio management
│   │
│   ├── LevelData/
│   │   ├── Stage0_Introduction.lua
│   │   ├── Stage1_BasicCommands.lua
│   │   ├── Stage2_Variables.lua
│   │   ├── Stage3_Conditions.lua
│   │   ├── Stage4_Loops.lua
│   │   ├── Stage5_Functions.lua
│   │   ├── Stage6_DataStructures.lua
│   │   ├── Stage7_MiniProjects.lua
│   │   └── Stage8_Advanced.lua
│   │
│   └── Shared/
│       └── Utils.lua               # Utility functions
│
└── StarterGui/
    └── (GUI created via code)
```

## Installation in Roblox Studio

1. Create a new Roblox place
2. Copy each `.lua` file to its corresponding location:
   - `ServerScriptService/` scripts go in ServerScriptService
   - `StarterPlayer/StarterPlayerScripts/` scripts go there
   - `ReplicatedStorage/` modules go in ReplicatedStorage
3. Rename files appropriately (remove `.lua` extension, keep `.server` or `.client` suffix for scripts)
4. Play test to verify functionality

## Level Types

- **Observation**: Watch code execute (Stage 0)
- **Guided**: Pre-filled code with hints
- **Practice**: Write code with objectives
- **Challenge**: Minimal guidance, complex goals
- **Project**: Multi-step real-world problems

## Achievements

20+ achievements including:
- 🎉 Hello, World! - Run your first code
- ⭐ Getting Started - Complete Stage 0
- 🔄 Loop Master - Use 10+ iterations
- 📝 Function Creator - Define a function
- 🐛 Bug Hunter - Fix 10 errors
- ⚡ Speed Coder - Complete under 30 seconds
- 💎 Perfectionist - Optimal code length
- 🐍 Python Master - Complete all stages

## Design Philosophy

### Teaching Real Python

The game teaches **real Python concepts** accurately:
- Proper syntax (parentheses, colons, indentation)
- Real error messages
- Actual programming patterns

### Keyboard-First, Controller-Supported

- Keyboard users type code naturally with autocomplete hints
- Controller users select commands from a picker UI
- Both produce identical Python code

### Progressive Skill Building

- Start with observation (Stage 0)
- Move to guided typing (Stage 1)
- Progress to free-form coding
- End with complex problem solving

## Technical Notes

### Security

- Only whitelisted commands can execute
- All code is sandboxed in Luau
- No arbitrary code execution
- Input validation at all levels

### Performance

- Command execution includes configurable delays for visual clarity
- Maximum iteration limits (1000) prevent infinite loops
- Call stack depth limits (100) prevent stack overflow

### Python Features Supported

- Variables and assignment
- Arithmetic operators (+, -, *, /, //, %, **)
- Comparison operators (==, !=, <, >, <=, >=)
- Logical operators (and, or, not)
- if/elif/else statements
- for loops with range()
- while loops
- break and continue
- Function definitions with def
- Parameters and return values
- Lists with indexing
- Comments with #

## Future Enhancements

- [ ] Implement multiplayer puzzle support
- [ ] Add code sharing between players
- [ ] Implement mobile touch support
- [ ] Create level editor for community content
- [ ] Add more mini-games and challenges
- [ ] Localization for multiple languages

## License

Educational use permitted. See LICENSE file for details.

## Credits

Built as an educational tool to teach Python programming through engaging gameplay.

---

**Total: 17 modules, 9 stage files, 50+ levels, 10,000+ lines of Luau code**
