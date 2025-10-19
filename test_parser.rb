
require_relative 'shell_parser'

str = gets

lexer = ShellParser::Lexer.new(str)

colors = {
  word: "\e[31m",
  pipe: "\e[32m",
  word_with_quotes: "\e[33m",
  and_if: "\e[34m",
  newline: "",
  eof: ""
}

lexer.tokenize.each do |token|
  if colors[token.type]
    print colors[token.type]
  else
    print token.type.to_s
  end
  print token.value
  print "\e[39m "
  p token
end
puts
