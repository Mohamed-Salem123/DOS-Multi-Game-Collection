# DOS Multi-Game Collection

A retro arcade-style multi-game application written entirely in x86 Assembly language, designed to run in DOSBox. Features three classic games with enhanced ASCII graphics and authentic DOS-era gameplay.

## 🎮 Games Included

### 1. Snake Game ☼
- Control a growing snake using arrow keys
- Eat the sun symbols (☼) to grow and increase your score
- Avoid walls and your own body
- Speed increases as you score more points
- Enhanced graphics with solid block snake and decorative borders

### 2. Pong Game •
- Classic paddle-and-ball game
- Control the paddle with up/down arrow keys
- Keep the ball in play by hitting it with your paddle
- Ball bounces off walls and increases speed over time
- Game ends when you miss the ball

### 3. Flappy Bird ♥
- Guide the bird through pipe obstacles
- Press any key to make the bird fly up
- Gravity pulls the bird down when no key is pressed
- Pipes get closer together as difficulty increases
- Score points by successfully passing through pipes

## 🚀 Quick Start

### Prerequisites
- DOSBox emulator
- NASM assembler (for compilation)

### Running the Game
1. Open DOSBox
2. Mount the game directory: `mount c: /path/to/game/directory`
3. Switch to C drive: `c:`
4. Run the game: `games.com`

### Compilation (Optional)
If you want to recompile from source:
```bash
nasm -f bin games.asm -o games.com
```

## 🎯 Controls

### Main Menu
- **1-4**: Select game or exit
- **Number keys**: Navigate menu options

### Snake Game
- **Arrow Keys**: Move snake (Up/Down/Left/Right)
- **P**: Pause game
- **ESC**: Return to main menu

### Pong Game
- **Up Arrow**: Move paddle up (fast movement)
- **Down Arrow**: Move paddle down (fast movement)
- **P**: Pause game
- **ESC**: Return to main menu

### Flappy Bird
- **Any Key**: Make bird fly up
- **P**: Pause game
- **ESC**: Return to main menu

## 🎨 Graphics Features

- **Enhanced ASCII Art**: Uses extended ASCII characters for better visuals
- **Color Coding**: Each game element has distinct colors
- **Box Drawing Characters**: Professional-looking borders using ╔═╗║╚═╝
- **Animated Elements**: Smooth character movement and collision detection
- **Retro Aesthetic**: Authentic DOS-era visual style

### Visual Elements
- Snake: Red head (█), green body (█)
- Food: Bright yellow sun (☼)
- Pong Paddle: Cyan blocks (█)
- Pong Ball: White bullet (•)
- Flappy Bird: Red heart (♥)
- Pipes: Green blocks (█)

## 🔧 Technical Details

### System Requirements
- DOSBox or compatible DOS environment
- 80x25 text mode display
- Standard keyboard input
- Minimal memory footprint (~2KB executable)

### Architecture
- **Language**: x86 Assembly (16-bit)
- **Format**: COM executable
- **Assembler**: NASM compatible
- **Interrupts Used**:
  - INT 10h: Video services
  - INT 16h: Keyboard services
  - INT 1Ah: System time
  - INT 21h: DOS services

### Features
- **Sound Effects**: PC speaker beeps for game events
- **Pause Functionality**: All games support pause/resume
- **Collision Detection**: Precise boundary and object collision
- **Dynamic Difficulty**: Games get harder as you progress
- **Score Tracking**: Real-time score display
- **Keyboard Buffer Management**: Prevents input lag and double-presses

## 🎵 Audio

The game includes PC speaker sound effects for:
- Snake eating food
- Pong paddle hits
- Flappy bird wing flaps
- Score increases

## 🏆 Gameplay Tips

### Snake
- Plan your path ahead to avoid trapping yourself
- Use the borders strategically to make tight turns
- The game speeds up every few points - be ready!

### Pong
- The paddle moves 2 positions per keypress for faster response
- Ball speed increases every 5 points
- Position yourself early - don't wait for the ball

### Flappy Bird
- Tap keys gently for better control
- The gap between pipes decreases over time
- Timing is everything - practice the rhythm

## 📁 Project Structure

```
├── games.asm          # Complete source code
├── games.com          # Compiled executable (generated locally)
├── .gitignore         # Ignore local binaries and artifacts
└── README.md         # This file
```

## 🛠️ Development

### Code Organization
- **Utility Functions**: Screen management, input handling, graphics
- **Game Engines**: Separate game loops for each game
- **Data Section**: Game variables, messages, and graphics data
- **Modular Design**: Easy to extend with additional games

### Key Functions
- `clear_screen`: Screen clearing and setup
- `print_char_at`: Positioned character output with colors
- `check_key`: Non-blocking keyboard input
- `play_beep`: PC speaker sound effects
- `better_random`: Improved random number generation

## 🎯 Game Balance

### Snake
- Initial speed: Moderate
- Speed increase: Every point scored
- Food placement: Always inside borders, never on snake body

### Pong
- Ball speed: Increases every 5 points
- Paddle speed: 2 positions per keypress
- Collision: Precise paddle and wall detection

### Flappy Bird
- Gravity: Constant downward pull
- Pipe gap: Decreases every 4 points
- Bird physics: Realistic up/down movement

## 🐛 Known Issues

- None currently reported
- Fully tested in DOSBox environment
- Compatible with all standard DOS systems

## 📜 License

This project is open source and available for educational and personal use.

## 🤝 Contributing

Feel free to fork this project and add your own games or enhancements! The modular design makes it easy to extend.

## 📞 Support

If you encounter any issues running the games in DOSBox, ensure you have:
1. Proper DOSBox configuration
2. Correct file mounting
3. Standard keyboard layout

---

**Enjoy your retro gaming experience! 🕹️**
