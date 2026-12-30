#!/bin/sh
# Claude Code with the claude.ai login, ignoring any Bedrock variables inherited
# from the parent process. OpenCode's claude-agent provider runs this.
exec env -u CLAUDE_CODE_USE_BEDROCK -u ANTHROPIC_MODEL \
  -u ANTHROPIC_DEFAULT_OPUS_MODEL -u ANTHROPIC_DEFAULT_SONNET_MODEL \
  -u ANTHROPIC_DEFAULT_HAIKU_MODEL \
  -u ANTHROPIC_CUSTOM_MODEL_OPTION -u ANTHROPIC_CUSTOM_MODEL_OPTION_NAME \
  -u ANTHROPIC_CUSTOM_MODEL_OPTION_DESCRIPTION \
  -u ANTHROPIC_API_KEY -u ANTHROPIC_BASE_URL \
  "$HOME/.local/bin/claude" "$@"
