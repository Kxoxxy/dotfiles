#!/bin/bash
mkdir -p ~/.claude
cp ~/dotfiles/CLAUDE.md ~/.claude/CLAUDE.md
echo "CLAUDE.md setting done"

# MCP 등록
claude mcp add serena -- uvx --from git+https://github.com/oraios/serena serena start-mcp-server --project-from-cwd --context ide-assistant
claude mcp add --transport http context7 https://mcp.context7.com/mcp

echo "serena, context7 MCP setting done"
