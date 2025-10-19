#!/usr/bin/env ruby
# frozen_string_literal: true

require_relative '../lib/shell_parser'

def show_word_structure(word, depth = 0)
  indent = "  " * depth

  word.parts.each do |part|
    case part
    when ShellParser::Literal
      puts "#{indent}Literal: #{part.value.inspect}"
    when ShellParser::Variable
      puts "#{indent}Variable: $#{part.braced ? '{' : ''}#{part.name}#{part.braced ? '}' : ''}"
    when ShellParser::CommandSub
      puts "#{indent}CommandSub (#{part.style}): #{part.command.inspect}"
    when ShellParser::SingleQuoted
      puts "#{indent}SingleQuoted: #{part.value.inspect}"
    when ShellParser::DoubleQuoted
      puts "#{indent}DoubleQuoted:"
      part.parts.each do |inner_part|
        case inner_part
        when ShellParser::Literal
          puts "#{indent}  Literal: #{inner_part.value.inspect}"
        when ShellParser::Variable
          puts "#{indent}  Variable: $#{inner_part.braced ? '{' : ''}#{inner_part.name}#{inner_part.braced ? '}' : ''}"
        when ShellParser::CommandSub
          puts "#{indent}  CommandSub (#{inner_part.style}): #{inner_part.command.inspect}"
        end
      end
    end
  end
end

def demo(description, input)
  puts "=" * 70
  puts description
  puts "=" * 70
  puts "Input: #{input.inspect}\n\n"

  ast = ShellParser.parse(input)

  case ast
  when ShellParser::Command
    puts "Command with #{ast.words.length} word(s):\n\n"
    ast.words.each_with_index do |word, i|
      puts "Word #{i + 1}:"
      show_word_structure(word, 1)
      puts
    end
  when ShellParser::Pipeline
    puts "Pipeline with #{ast.commands.length} command(s):\n\n"
    ast.commands.each_with_index do |cmd, i|
      puts "Command #{i + 1}:"
      cmd.words.each_with_index do |word, j|
        puts "  Word #{j + 1}:"
        show_word_structure(word, 2)
      end
      puts
    end
  end

  puts
end

# Demonstrate structured parsing

demo(
  "Simple command substitution",
  "echo $(date)"
)

demo(
  "Variable expansion (braced and unbraced)",
  "echo $HOME and ${USER}"
)

demo(
  "Command substitution inside double quotes",
  'echo "Today is $(date)"'
)

demo(
  "Multiple expansions in one word",
  'echo $USER@$HOSTNAME'
)

demo(
  "Mixed quoting and expansions",
  'echo "Hello $USER, your home is $HOME"'
)

demo(
  "Nested command substitution",
  'echo $(echo $(whoami))'
)

demo(
  "Complex word with multiple parts",
  'prefix_${VAR}_$(cmd)_suffix'
)

demo(
  "Backtick style command substitution",
  'echo `date`'
)

demo(
  "Single quotes (no expansion)",
  "echo 'Literal $HOME text'"
)

demo(
  "Double quotes with escaped characters",
  'echo "Quote: \" and dollar: \$"'
)
