#!/usr/bin/env bats

setup() {
  SCRIPT="$BATS_TEST_DIRNAME/../scripts/mac-maintenance.sh"
}

@test "Maintenance script exists" {
  [ -f "$SCRIPT" ]
}

@test "Maintenance script is executable" {
  [ -x "$SCRIPT" ]
}

@test "Bash syntax is valid" {
  run /bin/bash -n "$SCRIPT"
  [ "$status" -eq 0 ]
}

@test "Help command succeeds" {
  run /bin/bash "$SCRIPT" --help
  [ "$status" -eq 0 ]
  [[ "$output" == *"Usage:"* ]]
}

@test "Short help command succeeds" {
  run /bin/bash "$SCRIPT" -h
  [ "$status" -eq 0 ]
}

@test "Unknown arguments are rejected" {
  run /bin/bash "$SCRIPT" --invalid-option
  [ "$status" -eq 2 ]
  [[ "$output" == *"Unknown option"* ]]
}

@test "Help documents check mode" {
  run /bin/bash "$SCRIPT" --help
  [[ "$output" == *"--check"* ]]
}

@test "Help documents maintenance mode" {
  run /bin/bash "$SCRIPT" --help
  [[ "$output" == *"--maintain"* ]]
}

@test "Help documents MCP mode" {
  run /bin/bash "$SCRIPT" --help
  [[ "$output" == *"--mcp"* ]]
}

@test "ShellCheck passes" {
  run shellcheck -s bash "$SCRIPT"
  [ "$status" -eq 0 ]
}
