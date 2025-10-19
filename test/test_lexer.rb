# frozen_string_literal: true

require_relative 'test_helper'

class TestLexer < Minitest::Test
  def test_simple_word
    lexer = ShellParser::Lexer.new("echo")
    tokens = lexer.tokenize

    assert_equal 2, tokens.length
    assert_equal :word, tokens[0].type
    assert_equal :eof, tokens[1].type
  end

  def test_multiple_words
    lexer = ShellParser::Lexer.new("echo hello world")
    tokens = lexer.tokenize

    assert_equal 4, tokens.length
    assert_equal :word, tokens[0].type
    assert_equal :word, tokens[1].type
    assert_equal :word, tokens[2].type
  end

  def test_operators
    lexer = ShellParser::Lexer.new("cmd1 | cmd2 && cmd3 || cmd4 ; cmd5 &")
    tokens = lexer.tokenize

    types = tokens[0..-2].map(&:type)  # Exclude EOF
    assert_equal [:word, :pipe, :word, :and_if, :word, :or_if, :word, :semi, :word, :background], types
  end

  def test_redirections
    lexer = ShellParser::Lexer.new("< input.txt > output.txt >> append.log")
    tokens = lexer.tokenize

    types = tokens[0..-2].map(&:type)
    assert_equal [:less, :word, :great, :word, :dgreat, :word], types
  end

  def test_single_quoted_string
    lexer = ShellParser::Lexer.new("echo 'hello world'")
    tokens = lexer.tokenize

    word = tokens[1].value
    assert_equal 1, word.parts.length
    assert_instance_of ShellParser::Literal, word.parts[0]
    assert_equal :single, word.parts[0].quote_style
    assert_equal "hello world", word.parts[0].value
  end

  def test_double_quoted_string
    lexer = ShellParser::Lexer.new('echo "hello world"')
    tokens = lexer.tokenize

    word = tokens[1].value
    assert_equal 1, word.parts.length
    assert_instance_of ShellParser::Literal, word.parts[0]
    assert_equal :double, word.parts[0].quote_style
    assert_equal "hello world", word.parts[0].value
  end

  def test_variable_expansion
    lexer = ShellParser::Lexer.new("echo $HOME")
    tokens = lexer.tokenize

    word = tokens[1].value
    assert_equal 1, word.parts.length
    assert_instance_of ShellParser::Variable, word.parts[0]
    assert_equal "HOME", word.parts[0].name
    assert_equal false, word.parts[0].braced
  end

  def test_braced_variable
    lexer = ShellParser::Lexer.new("echo ${USER}")
    tokens = lexer.tokenize

    word = tokens[1].value
    assert_equal 1, word.parts.length
    assert_instance_of ShellParser::Variable, word.parts[0]
    assert_equal "USER", word.parts[0].name
    assert_equal true, word.parts[0].braced
  end

  def test_command_substitution
    lexer = ShellParser::Lexer.new("echo $(date)")
    tokens = lexer.tokenize

    word = tokens[1].value
    assert_equal 1, word.parts.length
    assert_instance_of ShellParser::CommandSub, word.parts[0]
    assert_equal "date", word.parts[0].command
    assert_equal :dollar, word.parts[0].style
  end

  def test_backtick_substitution
    lexer = ShellParser::Lexer.new("echo `whoami`")
    tokens = lexer.tokenize

    word = tokens[1].value
    assert_equal 1, word.parts.length
    assert_instance_of ShellParser::CommandSub, word.parts[0]
    assert_equal "whoami", word.parts[0].command
    assert_equal :backtick, word.parts[0].style
  end

  def test_composite_word
    lexer = ShellParser::Lexer.new("prefix_${VAR}_suffix")
    tokens = lexer.tokenize

    word = tokens[0].value
    assert_equal 3, word.parts.length
    assert_instance_of ShellParser::Literal, word.parts[0]
    assert_instance_of ShellParser::Variable, word.parts[1]
    assert_instance_of ShellParser::Literal, word.parts[2]
    assert_equal "prefix_", word.parts[0].value
    assert_equal "VAR", word.parts[1].name
    assert_equal "_suffix", word.parts[2].value
  end

  def test_double_quoted_with_expansion
    lexer = ShellParser::Lexer.new('echo "Hello $USER"')
    tokens = lexer.tokenize

    word = tokens[1].value
    assert_equal 2, word.parts.length
    assert_instance_of ShellParser::Literal, word.parts[0]
    assert_instance_of ShellParser::Variable, word.parts[1]
    assert_equal :double, word.parts[0].quote_style
    assert_equal :double, word.parts[1].quote_style
    assert_equal "Hello ", word.parts[0].value
    assert_equal "USER", word.parts[1].name
  end

  def test_nested_command_substitution
    lexer = ShellParser::Lexer.new("echo $(echo $(whoami))")
    tokens = lexer.tokenize

    word = tokens[1].value
    assert_equal 1, word.parts.length
    assert_instance_of ShellParser::CommandSub, word.parts[0]
    assert_equal "echo $(whoami)", word.parts[0].command
  end

  def test_position_tracking
    lexer = ShellParser::Lexer.new("echo hello")
    tokens = lexer.tokenize

    assert_equal 0, tokens[0].pos
    assert_equal 4, tokens[0].len
    assert_equal 5, tokens[1].pos
    assert_equal 5, tokens[1].len
  end
end
