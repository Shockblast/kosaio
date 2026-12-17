# Terminal HUD & Interactive Shell

KOSAIO features a custom-built interactive shell designed to maximize productivity and provide immediate visual feedback on the state of your Dreamcast development environment.

## The Dynamic Prompt

The command prompt is inspired by the iconic SEGA Dreamcast visual language:

### 🌀 Swirl (The Environment)
Shows the current project context and git branch:
- **Context**: The project folder inside `/opt/projects`, or `KOS` when outside projects.
- **Branch**: The active git branch (or short commit hash) when inside a repository.

### 🔻 Power LED (The Status)
The triangle indicates system health based on the last command's exit code:
- **Orange LED 🔻**: **HEALTHY**. Your environment is ready and the last command succeeded.
- **Red LED 🛑**: **ERROR/PANIC**. The last command execution failed.

## Shell Helpers

### Fast Navigation (`kcd`)
Stop typing long paths to your projects. 
- `kcd`: Jumps directly to the project root (`/opt/projects`).
- `kcd <name>`: Jumps to a specific project folder with tab-completion.

### Reload KOS Environment (`kreload`)
Reloads KOS environment variables and refreshes the prompt. Use this after installing or updating KOS (`kosaio build kos`, `kosaio apply kos`).

### Automated Completions
The shell includes smart tab-completions for:
- **kosaio**: Actions and targets.
- **kcd**: Project directory names.

---

## Technical Note: Asset Fidelity
KOSAIO uses standard Unicode Emojis (**🌀** and **🔻**) to provide an authentic SEGA-inspired experience across most modern terminal emulators without requiring custom icon patches (Nerd Fonts). 
