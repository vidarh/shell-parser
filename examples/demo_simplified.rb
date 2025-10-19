#!/usr/bin/env ruby
# frozen_string_literal: true

require_relative '../lib/shell_parser'

def show_word(word)
  puts "  Word (#{word.parts.length} parts):"
  word.parts.each do |part|
    case part
    when ShellParser::Literal
      quote_info = part.quote_style == :none ? "" : " [#{part.quote_style}]"
      puts "    Literal#{quote_info}: #{part.value.inspect}"
    when ShellParser::Variable
      quote_info = part.quote_style == :none ? "" : " [#{part.quote_style}]"
      braced_info = part.braced ? "${...}" : "$..."
      puts "    Variable#{quote_info}: #{part.name} (#{braced_info})"
    when ShellParser::CommandSub
      quote_info = part.quote_style == :none ? "" : " [#{part.quote_style}]"
      style_info = part.style == :dollar ? "$()" : "`...`"
      puts "    CommandSub#{quote_info}: #{part.command.inspect} (#{style_info})"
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
    puts "Command:"
    ast.words.each { |w| show_word(w) }
  when ShellParser::Pipeline
    puts "Pipeline:"
    ast.commands.each_with_index do |cmd, i|
      puts "  Command #{i + 1}:"
      cmd.words.each { |w| show_word(w) }
    end
  end

  puts
end

puts "\nSimplified AST Structure Demo"
puts "=" * 70
puts

demo(
  "Command substitution - properly extracted",
  "echo $(date)"
)

demo(
  "Variable expansion - name extracted, braced flag set",
  "echo $HOME ${USER}"
)

demo(
  "Double-quoted with expansion - parts have quote_style metadata",
  'echo "Hello $USER, today is $(date)"'
)

demo(
  "Single-quoted - no expansion, literal preserved",
  "echo 'Literal $HOME text'"
)

demo(
  "Composite word - multiple parts in one word",
  'log_${DATE}_$(hostname).txt'
)

demo(
  "Mixed quoting - each part tracks its own quoting context",
  'echo "quoted"unquoted"quoted again"'
)

puts "=" * 70
puts "Key improvements:"
puts "  • No nested DoubleQuoted/SingleQuoted wrapper nodes"
puts "  • Quoting tracked as metadata (quote_style field)"
puts "  • Variables extracted with name and braced flag"
puts "  • Command substitutions extracted with command text"
puts "  • Clean, flat structure easy to traverse"
puts "=" * 70
