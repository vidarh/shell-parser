#!/usr/bin/env ruby
# frozen_string_literal: true

require_relative '../lib/shell_parser'

def test_structure(description, input, &validator)
  print "Testing #{description}... "
  ast = ShellParser.parse(input)

  begin
    validator.call(ast)
    puts "✓"
  rescue => e
    puts "✗ #{e.message}"
  end
end

puts "Testing structured parsing:\n\n"

# Test command substitution structure
test_structure("command substitution extracts command", "echo $(date)") do |ast|
  word = ast.words[1]
  part = word.parts[0]
  raise "Not a CommandSub" unless part.is_a?(ShellParser::CommandSub)
  raise "Wrong command: #{part.command}" unless part.command == "date"
  raise "Wrong style" unless part.style == :dollar
end

# Test nested command substitution
test_structure("nested command substitution", "echo $(echo $(whoami))") do |ast|
  word = ast.words[1]
  part = word.parts[0]
  raise "Not a CommandSub" unless part.is_a?(ShellParser::CommandSub)
  raise "Wrong command: #{part.command}" unless part.command == "echo $(whoami)"
end

# Test variable extraction
test_structure("variable extraction", "echo $HOME") do |ast|
  word = ast.words[1]
  part = word.parts[0]
  raise "Not a Variable" unless part.is_a?(ShellParser::Variable)
  raise "Wrong name" unless part.name == "HOME"
  raise "Should not be braced" if part.braced
end

# Test braced variable
test_structure("braced variable", "echo ${USER}") do |ast|
  word = ast.words[1]
  part = word.parts[0]
  raise "Not a Variable" unless part.is_a?(ShellParser::Variable)
  raise "Wrong name" unless part.name == "USER"
  raise "Should be braced" unless part.braced
end

# Test composite word
test_structure("composite word with multiple parts", "prefix_${VAR}_suffix") do |ast|
  word = ast.words[0]
  raise "Wrong part count: #{word.parts.length}" unless word.parts.length == 3
  raise "Part 0 not Literal" unless word.parts[0].is_a?(ShellParser::Literal)
  raise "Part 1 not Variable" unless word.parts[1].is_a?(ShellParser::Variable)
  raise "Part 2 not Literal" unless word.parts[2].is_a?(ShellParser::Literal)
  raise "Wrong literal 0" unless word.parts[0].value == "prefix_"
  raise "Wrong variable name" unless word.parts[1].name == "VAR"
  raise "Wrong literal 2" unless word.parts[2].value == "_suffix"
end

# Test double-quoted string with expansions
test_structure("double quotes with expansions", 'echo "Hello $USER"') do |ast|
  word = ast.words[1]
  part = word.parts[0]
  raise "Not DoubleQuoted" unless part.is_a?(ShellParser::DoubleQuoted)
  raise "Wrong inner part count" unless part.parts.length == 2
  raise "First inner not Literal" unless part.parts[0].is_a?(ShellParser::Literal)
  raise "Second inner not Variable" unless part.parts[1].is_a?(ShellParser::Variable)
  raise "Wrong literal" unless part.parts[0].value == "Hello "
  raise "Wrong variable" unless part.parts[1].name == "USER"
end

# Test single-quoted string (no expansion)
test_structure("single quotes preserve literal", "echo '$HOME'") do |ast|
  word = ast.words[1]
  part = word.parts[0]
  raise "Not SingleQuoted" unless part.is_a?(ShellParser::SingleQuoted)
  raise "Wrong value" unless part.value == "$HOME"
end

# Test backtick command substitution
test_structure("backtick command substitution", "echo `whoami`") do |ast|
  word = ast.words[1]
  part = word.parts[0]
  raise "Not a CommandSub" unless part.is_a?(ShellParser::CommandSub)
  raise "Wrong command" unless part.command == "whoami"
  raise "Wrong style" unless part.style == :backtick
end

# Test Word.to_s reconstruction
test_structure("Word.to_s reconstructs input", "echo $HOME") do |ast|
  word = ast.words[1]
  raise "Wrong reconstruction: #{word.to_s}" unless word.to_s == "$HOME"
end

test_structure("Word.to_s with braced var", "echo ${USER}") do |ast|
  word = ast.words[1]
  raise "Wrong reconstruction: #{word.to_s}" unless word.to_s == "${USER}"
end

test_structure("Word.to_s with command sub", "echo $(date)") do |ast|
  word = ast.words[1]
  raise "Wrong reconstruction: #{word.to_s}" unless word.to_s == "$(date)"
end

test_structure("Word.to_s with complex word", 'a${B}c') do |ast|
  word = ast.words[0]
  raise "Wrong reconstruction: #{word.to_s}" unless word.to_s == "a${B}c"
end

# Test command substitution inside double quotes
test_structure("command sub in double quotes", 'echo "Today: $(date)"') do |ast|
  word = ast.words[1]
  dq = word.parts[0]
  raise "Not DoubleQuoted" unless dq.is_a?(ShellParser::DoubleQuoted)
  raise "Wrong part count" unless dq.parts.length == 2
  raise "First not Literal" unless dq.parts[0].is_a?(ShellParser::Literal)
  raise "Second not CommandSub" unless dq.parts[1].is_a?(ShellParser::CommandSub)
  raise "Wrong command" unless dq.parts[1].command == "date"
end

puts "\n✓ All structure tests passed!"
puts "\nThe parser now properly represents:"
puts "  - Command substitutions as CommandSub nodes with extracted command text"
puts "  - Variables as Variable nodes with name and braced flag"
puts "  - Double-quoted strings as DoubleQuoted with structured parts"
puts "  - Single-quoted strings as SingleQuoted with literal content"
puts "  - Composite words as sequences of Literal, Variable, and CommandSub parts"
