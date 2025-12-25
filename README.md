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

# Show version
claude-switch --version
# or
claude-switch -v

# Switch to z.ai API
claude-switch -zai

# Switch back to standard Claude API
claude-switch -claude
```

### Advanced Usage

You can override the home directory by setting `CLAUDE_SWITCH_HOME` (useful for testing):

```bash
export CLAUDE_SWITCH_HOME="/custom/path"
claude-switch -zai
```

## Configuration

`claude-switch` requires your z.ai API token to be set as the `Z_API_TOKEN` environment variable.

### Setting your z.ai API token

Add the following to your shell profile (~/.bashrc, ~/.zshrc, ~/.profile, or ~/.cshrc):

**For bash/zsh:**
```bash
export Z_API_TOKEN='your_z_ai_api_token_here'
```

**For csh/tcsh:**
```csh
setenv Z_API_TOKEN 'your_z_ai_api_token_here'
```

After adding this, reload your shell configuration:
```bash
source ~/.bashrc   # or ~/.zshrc, ~/.profile, etc.
```

The install script will prompt you for your token if `Z_API_TOKEN` is not already set.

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
