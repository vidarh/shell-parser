# frozen_string_literal: true

require_relative 'lib/shell_parser/version'

Gem::Specification.new do |spec|
  spec.name = 'shell_parser'
  spec.version = ShellParser::VERSION
  spec.authors = ['Vidar Hokstad']
  spec.email = ['vidar@hokstad.com']

  spec.summary = 'POSIX Shell Command Language Parser'
  spec.description = 'A compact Ruby parser for POSIX shell syntax with structured AST for syntax highlighting and shell execution'
  spec.homepage = 'https://github.com/vidarh/shell-parser'
  spec.license = 'MIT'
  spec.required_ruby_version = '>= 2.7.0'

  spec.metadata['homepage_uri'] = spec.homepage
  spec.metadata['source_code_uri'] = spec.homepage
  spec.metadata['changelog_uri'] = "#{spec.homepage}/blob/master/CHANGELOG.md"

  # Specify which files should be added to the gem when it is released.
  spec.files = Dir.glob('{lib,examples}/**/*') + %w[README.md LICENSE.txt CHANGELOG.md]
  spec.bindir = 'exe'
  spec.executables = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ['lib']

  # Development dependencies
  spec.add_development_dependency 'minitest', '~> 5.0'
  spec.add_development_dependency 'rake', '~> 13.0'
end
