# claude-switch

A simple CLI tool to toggle Claude Code between different API backends.

## Description

`claude-switch` allows you to easily switch Claude Code between using the standard Anthropic API and alternative providers (like z.ai). It modifies the Claude settings file (`~/.claude/settings.json`) to add or remove the necessary environment variables.

## Installation

### Quick Install (Latest Release)

```bash
curl -sSL https://raw.githubusercontent.com/pilotso11/claude-switch/main/install.sh | bash
```

### Install Specific Version

```bash
curl -sSL https://raw.githubusercontent.com/pilotso11/claude-switch/main/install.sh | bash -s -- --version 1.0.0
```

### Manual Install

1. Download the latest release from the [releases page](https://github.com/pilotso11/claude-switch/releases)
2. Make the script executable:
   ```bash
   chmod +x claude-switch
   ```
3. Move it to your PATH:
   ```bash
   mv claude-switch ~/.local/bin/
   ```
4. Ensure `~/.local/bin` is in your PATH (the install script handles this automatically)

## Usage

```bash
# Show current status and help
claude-switch

# Switch to z.ai API
claude-switch -zai

# Switch back to standard Claude API
claude-switch -claude
```

## Configuration

Before using `claude-switch -zai` for the first time, edit the `claude-switch` script and replace `YOUR_Z_AI_API_TOKEN` with your actual z.ai API token in the `ZAI_VARS` dictionary:

```python
ZAI_VARS = {
    "ANTHROPIC_AUTH_TOKEN": "your_actual_token_here",
    "ANTHROPIC_BASE_URL": "https://api.z.ai/api/anthropic",
    "API_TIMEOUT_MS": "3000000"
}
```

Alternatively, after running `claude-switch -zai`, you can edit `~/.claude/settings.json` directly to set your token.

## Development

### Running Tests

```bash
./tests/test.sh
```

### Building

No build process is required. The script is a standalone Python executable.

## License

MIT License - see [LICENSE](LICENSE) for details.

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.
