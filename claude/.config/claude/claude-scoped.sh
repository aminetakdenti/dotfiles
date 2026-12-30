#!/bin/sh
# Use the AWS work profile for Claude Code only inside ~/code and its children.
# Do not store or copy AWS credentials here; the profile reads ~/.aws/credentials.
# VS Code's process-wrapper setting passes its bundled Claude executable first.
binary="$HOME/.local/bin/claude"
case "${1-}" in
  */resources/native-binaries/*/claude|*/resources/native-binary/claude)
    if [ -x "$1" ]; then
      binary=$1
      shift
    fi
    ;;
esac

case "$PWD/" in
  "$HOME/code/"*)
    # The AWS policy explicitly denies Opus 5; Sonnet 5.6 is permitted.
    # Keep an explicit --model choice when the caller provides one.
    selected_model=sonnet
    for arg do
      case "$arg" in
        --model|--model=*) selected_model= ; break ;;
      esac
    done
    if [ -n "$selected_model" ]; then
      set -- --model "$selected_model" "$@"
    fi
    exec env -u AWS_ACCESS_KEY_ID -u AWS_SECRET_ACCESS_KEY \
      -u AWS_SESSION_TOKEN -u AWS_SECURITY_TOKEN \
      CLAUDE_CODE_USE_BEDROCK=1 AWS_PROFILE=work AWS_REGION=us-east-1 \
      ANTHROPIC_DEFAULT_SONNET_MODEL=us.anthropic.claude-sonnet-5-6 \
      ANTHROPIC_CUSTOM_MODEL_OPTION=us.sonnet5-6 \
      ANTHROPIC_CUSTOM_MODEL_OPTION_NAME="Sonnet 5.6" \
      ANTHROPIC_CUSTOM_MODEL_OPTION_DESCRIPTION=us.sonnet5-6 \
      "$binary" "$@"
    ;;
  *)
    # The parent process may already export Bedrock-specific variables.
    exec env -u CLAUDE_CODE_USE_BEDROCK -u ANTHROPIC_MODEL \
      -u ANTHROPIC_DEFAULT_OPUS_MODEL -u ANTHROPIC_DEFAULT_SONNET_MODEL \
      -u ANTHROPIC_DEFAULT_HAIKU_MODEL \
      -u ANTHROPIC_CUSTOM_MODEL_OPTION -u ANTHROPIC_CUSTOM_MODEL_OPTION_NAME \
      -u ANTHROPIC_CUSTOM_MODEL_OPTION_DESCRIPTION \
      "$binary" "$@"
    ;;
esac
