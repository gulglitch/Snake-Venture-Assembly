# Snake Venture

A classic snake game written in x86 Assembly language for DOS.

## About

This is a simple snake game I made using Assembly. The game runs in text mode and uses BIOS interrupts for keyboard input and screen display.

## How to Play

- Use the arrow keys to move the snake
- Eat the fruit (F) to grow longer
- Don't hit the walls or yourself
- Press Q to quit during gameplay
- Press ESC to exit from menus

## Features

- Welcome screen with ASCII art title
- Arrow key controls for movement
- Snake grows when eating fruit
- Random fruit generation
- Collision detection with walls and self
- Score tracking based on snake length
- Game over screen with final score
- Restart option after game over
- Green snake with yellow head
- Red fruit display
- Brown border around play area

## Requirements

- DOS environment or DOS emulator (like DOSBox)
- NASM assembler to build from source

## Building

```
nasm snake_final.asm -o snake.com
```

## Gameplay

https://github.com/user-attachments/assets/e8f396ad-17c4-4dfe-9ff5-77b3735711e4

Then run the .com file in DOS or DOSBox.
