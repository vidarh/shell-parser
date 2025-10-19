# frozen_string_literal: true

require_relative 'test_helper'

class TestParser < Minitest::Test
  def test_simple_command
    ast = ShellParser.parse("ls -la")

    assert_instance_of ShellParser::Command, ast
    assert_equal 2, ast.words.length
    assert_equal "ls", ast.words[0].parts[0].value
    assert_equal "-la", ast.words[1].parts[0].value
  end

  def test_pipeline
    ast = ShellParser.parse("cat file.txt | grep error")

    assert_instance_of ShellParser::Pipeline, ast
    assert_equal 2, ast.commands.length
    assert_equal "cat", ast.commands[0].words[0].parts[0].value
    assert_equal "grep", ast.commands[1].words[0].parts[0].value
  end

  def test_three_stage_pipeline
    ast = ShellParser.parse("cat file | grep pattern | wc -l")

    assert_instance_of ShellParser::Pipeline, ast
    assert_equal 3, ast.commands.length
  end

  def test_and_list
    ast = ShellParser.parse("make && make test")

    assert_instance_of ShellParser::List, ast
    assert_equal :and, ast.op
    assert_instance_of ShellParser::Command, ast.left
    assert_instance_of ShellParser::Command, ast.right
  end

  def test_or_list
    ast = ShellParser.parse("make || echo failed")

    assert_instance_of ShellParser::List, ast
    assert_equal :or, ast.op
  end

  def test_sequential_list
    ast = ShellParser.parse("cmd1 ; cmd2")

    assert_instance_of ShellParser::List, ast
    assert_equal :semi, ast.op
  end

  def test_background_job
    ast = ShellParser.parse("sleep 10 &")

    assert_instance_of ShellParser::List, ast
    assert_equal :background, ast.op
    assert_nil ast.right
  end

  def test_complex_list
    ast = ShellParser.parse("make clean && make build || echo failed")

    assert_instance_of ShellParser::List, ast
    assert_equal :or, ast.op
    assert_instance_of ShellParser::List, ast.left
    assert_equal :and, ast.left.op
  end

  def test_input_redirection
    ast = ShellParser.parse("cat < input.txt")

    assert_instance_of ShellParser::Command, ast
    assert_equal 1, ast.redirects.length
    assert_equal :in, ast.redirects[0].type
    assert_equal "input.txt", ast.redirects[0].target.parts[0].value
  end

  def test_output_redirection
    ast = ShellParser.parse("echo hello > output.txt")

    assert_instance_of ShellParser::Command, ast
    assert_equal 1, ast.redirects.length
    assert_equal :out, ast.redirects[0].type
  end

  def test_append_redirection
    ast = ShellParser.parse("echo hello >> output.txt")

    assert_instance_of ShellParser::Command, ast
    assert_equal 1, ast.redirects.length
    assert_equal :append, ast.redirects[0].type
  end

  def test_multiple_redirections
    ast = ShellParser.parse("command < input.txt > output.txt")

    assert_instance_of ShellParser::Command, ast
    assert_equal 2, ast.redirects.length
    assert_equal :in, ast.redirects[0].type
    assert_equal :out, ast.redirects[1].type
  end

  def test_command_with_variable
    ast = ShellParser.parse("echo $HOME")

    word = ast.words[1]
    assert_equal 1, word.parts.length
    assert_instance_of ShellParser::Variable, word.parts[0]
    assert_equal "HOME", word.parts[0].name
  end

  def test_command_with_command_substitution
    ast = ShellParser.parse("echo $(date)")

    word = ast.words[1]
    assert_equal 1, word.parts.length
    assert_instance_of ShellParser::CommandSub, word.parts[0]
    assert_equal "date", word.parts[0].command
  end

  def test_pipeline_with_redirections
    ast = ShellParser.parse("cat < input.txt | grep pattern > output.txt")

    assert_instance_of ShellParser::Pipeline, ast
    assert_equal 1, ast.commands[0].redirects.length
    assert_equal 1, ast.commands[1].redirects.length
  end

  def test_word_to_s_reconstruction
    inputs = [
      "echo hello",
      "echo $HOME",
      'echo ${USER}',
      "echo $(date)",
      'echo "hello $USER"',
      "echo 'literal'",
      "prefix_${VAR}_suffix"
    ]

    inputs.each do |input|
      ast = ShellParser.parse(input)
      words = ast.is_a?(ShellParser::Command) ? ast.words : ast.commands[0].words
      # Just test it doesn't crash
      words.each(&:to_s)
    end
  end
end
