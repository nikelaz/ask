# Ask

Status: **Very Early Development**; not functional yet

This project is a command-line Unix-style utility to prompt LLMs. This will be a small program that integrates well with unix-style command-line workflows and could be used as a library for other projects.

The initial planned providers are:

* [ ] OpenAI Compatible API

## Configuration

If a config file doesn't exist, the program prompts for the API URL and API key and creates the file automatically.
API settings are read from `.ask.toml` in the current user's home directory.

### Current Options:

```toml
api_url = "https://openrouter.ai/api/v1/chat/completions"
api_key = "your-api-key"
```

Requests use the Chat Completions `reasoning_effort` option are currently hardcoded to `"low"`, the lowest reasoning effort level.

## Contributions

The project is still a scaffold and very early development - no contributions are welcome until the alpha version is ready and the main workflow is established.

Still, if you have ideas and suggestions - feel free to drop them in issues.

