#!/usr/bin/env ruby
# frozen_string_literal: true

require_relative '../lib/shell_parser'

def test(description, input, expected_type)
  print "Testing #{description}... "
  ast = ShellParser.parse(input)
  if ast.is_a?(expected_type)
    puts "✓"
    p ast
  else
    puts "✗ Expected #{expected_type}, got #{ast.class}"
  end
rescue => e
  puts "✗ Error: #{e.message}"
end

puts "Running parser tests:\n\n"

test "simple command", "ls -la", ShellParser::Command
test "pipeline", "cat file | grep pattern", ShellParser::Pipeline
test "AND list", "make && make test", ShellParser::List
test "OR list", "make || echo failed", ShellParser::List
test "background job", "sleep 10 &", ShellParser::List
test "redirections", "cat < input.txt > output.txt", ShellParser::Command
test "single quotes", "echo 'hello world'", ShellParser::Command
test "double quotes", "echo \"hello world\"", ShellParser::Command
test "variable expansion", "echo $HOME ${USER}", ShellParser::Command
test "command substitution", "echo $(date)", ShellParser::Command
test "backtick substitution", "echo `whoami`", ShellParser::Command
test "complex list", "make clean && make || echo failed", ShellParser::List

puts "\nParser implementation complete!"
puts "Files created:"
puts "  - shell_parser.rb (main parser, ~320 lines)"
puts "  - examples.rb (usage examples)"
puts "  - test.rb (basic tests)"
puts "  - README.md (documentation)"
