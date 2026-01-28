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

### Learning Stages

| Stage | Name | Concepts |
|-------|------|----------|
| 0 | Introduction | What is code, execution order |
| 1 | Basic Commands | Function calls, sequential execution |
| 2 | Variables | Assignment, numbers, data types |
| 3 | Conditions | if/else, booleans, comparison |
| 4 | Loops | for, while, range, iteration |
| 5 | Functions | def, parameters, return values |
| 6 | Data Structures | Lists, indexing |
| 7 | Mini Projects | Algorithms, problem solving |
| 8 | Advanced | Optimization, complex logic |

### Available Commands

**Stage 1 (Movement)**:
- `move_forward()` - Walk one step forward
- `move_backward()` - Walk one step backward
- `turn_left()` - Turn 90° left
- `turn_right()` - Turn 90° right
- `jump()` - Jump over obstacles
- `wait(seconds)` - Pause execution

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

## Project Structure

```
src/
├── ServerScriptService/
│   └── GameServer.server.lua      # Server initialization & level building
│
├── StarterPlayer/
│   └── StarterPlayerScripts/
│       └── GameClient.client.lua  # Client game initialization
│
├── ReplicatedStorage/
│   ├── Modules/
│   │   ├── PythonInterpreter.lua  # Python parser & executor
│   │   ├── CommandHandler.lua     # Command execution & whitelist
│   │   ├── InputController.lua    # Keyboard/controller handling
│   │   ├── GUIController.lua      # Code editor UI
│   │   ├── ProgressionSystem.lua  # Save data & progression
│   │   └── GameController.lua     # Main game orchestration
│   │
│   ├── LevelData/
│   │   ├── Stage0_Introduction.lua
│   │   └── Stage1_BasicCommands.lua
│   │
│   └── Shared/
│       └── Utils.lua              # Utility functions
│
└── StarterGui/
    └── (GUI prefabs created via code)
```

## Installation in Roblox Studio

1. Create a new Roblox place
2. Copy each `.lua` file to its corresponding location:
   - `ServerScriptService/` scripts go in ServerScriptService
   - `StarterPlayer/StarterPlayerScripts/` scripts go there
   - `ReplicatedStorage/` modules go in ReplicatedStorage
3. Rename files appropriately (remove `.lua` extension, keep `.server` or `.client` suffix for scripts)
4. Play test to verify functionality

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
- Maximum iteration limits prevent infinite loops
- Call stack depth limits prevent stack overflow

## Future Enhancements

- [ ] Add Stages 2-8 level content
- [ ] Implement multiplayer puzzle support
- [ ] Add code sharing between players
- [ ] Create achievement system UI
- [ ] Add sound effects and music
- [ ] Implement mobile touch support
- [ ] Create level editor for community content

## License

Educational use permitted. See LICENSE file for details.

## Credits

Built as an educational tool to teach Python programming through engaging gameplay.
