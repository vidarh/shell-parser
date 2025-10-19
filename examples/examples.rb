#!/usr/bin/env ruby
# frozen_string_literal: true

require_relative '../lib/shell_parser'

# Example 1: Syntax Highlighting
# The parser preserves position information for precise highlighting
def syntax_highlight(input)
  puts "=" * 60
  puts "SYNTAX HIGHLIGHTING EXAMPLE"
  puts "=" * 60
  puts "Input: #{input.inspect}\n\n"

  lexer = ShellParser::Lexer.new(input)
  tokens = lexer.tokenize

  puts "Tokens:"
  tokens.each do |token|
    next if token.type == :eof

    color = case token.type
    when :word, :word_with_quotes then "\e[37m"      # white
    when :pipe then "\e[35m"                          # magenta
    when :and_if, :or_if then "\e[33m"               # yellow
    when :semi, :background then "\e[36m"            # cyan
    when :less, :great, :dgreat, :dless then "\e[32m" # green
    else "\e[90m"                                     # gray
    end

    reset = "\e[0m"
    puts "  #{color}#{token.type.to_s.ljust(15)}#{reset} #{token.value.inspect.ljust(20)} pos=#{token.pos} len=#{token.len}"
  end
  puts
end

# Example 2: Shell Execution Helper
# The AST makes it easy to traverse and execute commands
def execute_ast(ast, depth = 0)
  indent = "  " * depth

  case ast
  when ShellParser::Command
    puts "#{indent}Execute command:"
    puts "#{indent}  Command: #{ast.words.map(&:value).join(' ')}"
    ast.redirects.each do |redir|
      puts "#{indent}  Redirect: #{redir.type} -> #{redir.target.value}"
    end

  when ShellParser::Pipeline
    puts "#{indent}Execute pipeline (#{ast.commands.length} commands):"
    ast.commands.each_with_index do |cmd, i|
      puts "#{indent}  Stage #{i + 1}:"
      execute_ast(cmd, depth + 2)
    end

  when ShellParser::List
    op_name = { and: '&&', or: '||', semi: ';', background: '&' }[ast.op]
    puts "#{indent}Execute list (operator: #{op_name}):"
    puts "#{indent}  Left side:"
    execute_ast(ast.left, depth + 2)
    if ast.right
      puts "#{indent}  Right side:"
      execute_ast(ast.right, depth + 2)
    end
  end
end

def demo_execution(input)
  puts "=" * 60
  puts "EXECUTION EXAMPLE"
  puts "=" * 60
  puts "Input: #{input.inspect}\n\n"

  ast = ShellParser.parse(input)
  puts "AST Structure:"
  puts ast.inspect
  puts "\nExecution Plan:"
  execute_ast(ast)
  puts
end

# Example 3: AST Inspection
def inspect_ast(input)
  puts "=" * 60
  puts "AST INSPECTION"
  puts "=" * 60
  puts "Input: #{input.inspect}\n\n"

  ast = ShellParser.parse(input)

  def pretty_print(node, depth = 0)
    indent = "  " * depth
    case node
    when ShellParser::Word
      "#{indent}Word(#{node.type}): #{node.value.inspect}"
    when ShellParser::Command
      result = "#{indent}Command:\n"
      result += "#{indent}  words: [\n"
      node.words.each { |w| result += "#{pretty_print(w, depth + 2)}\n" }
      result += "#{indent}  ]\n"
      unless node.redirects.empty?
        result += "#{indent}  redirects: [\n"
        node.redirects.each { |r| result += "#{indent}    #{r.type} -> #{r.target.value}\n" }
        result += "#{indent}  ]\n"
      end
      result
    when ShellParser::Pipeline
      result = "#{indent}Pipeline:\n"
      node.commands.each_with_index do |cmd, i|
        result += "#{indent}  [#{i}]:\n#{pretty_print(cmd, depth + 2)}"
      end
      result
    when ShellParser::List
      result = "#{indent}List(#{node.op}):\n"
      result += "#{indent}  left:\n#{pretty_print(node.left, depth + 2)}"
      if node.right
        result += "#{indent}  right:\n#{pretty_print(node.right, depth + 2)}"
      end
      result
    else
      "#{indent}#{node.inspect}"
    end
  end

  puts pretty_print(ast)
  puts
end

# Run examples
puts "\n"

# Simple command
syntax_highlight("ls -la /tmp")
demo_execution("ls -la /tmp")

# Pipeline
syntax_highlight("cat file.txt | grep error | wc -l")
demo_execution("cat file.txt | grep error | wc -l")

# Command with redirections
syntax_highlight("echo hello > output.txt")
inspect_ast("echo hello > output.txt")

# Complex list with && and ||
syntax_highlight("make clean && make build || echo 'Build failed'")
demo_execution("make clean && make build || echo 'Build failed'")

# Background job
syntax_highlight("sleep 10 &")
demo_execution("sleep 10 &")

# Quoted strings
syntax_highlight("echo 'single quotes' \"double quotes\" unquoted")
inspect_ast("echo 'single quotes' \"double quotes\" unquoted")

# Variable expansion
syntax_highlight("echo $HOME ${USER}")
inspect_ast("echo $HOME ${USER}")

# Command substitution
syntax_highlight("echo $(date) `whoami`")
inspect_ast("echo $(date) `whoami`")

# Multiple redirections
syntax_highlight("command < input.txt > output.txt 2>> error.log")
inspect_ast("command < input.txt > output.txt 2>> error.log")
