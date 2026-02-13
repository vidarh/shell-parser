# frozen_string_literal: true

require_relative 'test_helper'
require 'open3'

# Symlink verification note:
# If ~/src/shell-parser is a symlink, File.realpath('~/src/shell-parser')
# should resolve to ~/Desktop/Projects/ShellParser. This is a filesystem
# assertion verified manually at execution time.

class TestGemIntegration < Minitest::Test
  # --- 1. Gemspec validity ---

  def test_gemspec_loads_valid_spec
    spec = Gem::Specification.load(gemspec_path)
    refute_nil spec, "Gemspec should load successfully"
    assert_equal 'shell_parser', spec.name
    assert_equal Gem::Version.new('0.1.0'), spec.version
    refute_empty spec.files, "Gemspec files list should not be empty"
    assert_includes spec.require_paths, 'lib'
  end

  def test_gemspec_excludes_test_files
    spec = Gem::Specification.load(gemspec_path)
    test_files = spec.files.select { |f| f.start_with?('test/') }
    assert_empty test_files, "Gem should not include test files: #{test_files.inspect}"
  end

  def test_gemspec_includes_documentation_files
    spec = Gem::Specification.load(gemspec_path)
    %w[README.md LICENSE.txt CHANGELOG.md].each do |doc_file|
      assert_includes spec.files, doc_file, "Gem should include #{doc_file}"
    end
  end

  # --- 2. Require path works ---

  def test_require_shell_parser_succeeds
    # shell_parser is already loaded via test_helper, so require returns false
    # The key assertion is that it doesn't raise LoadError
    assert_nothing_raised { require 'shell_parser' }
  end

  def test_version_is_defined
    assert_equal '0.1.0', ShellParser::VERSION
  end

  def test_all_ast_node_classes_defined
    ast_classes = %i[Literal Variable CommandSub Word Redirect Command Pipeline List]
    ast_classes.each do |klass|
      assert ShellParser.const_defined?(klass),
        "ShellParser::#{klass} should be defined"
    end
  end

  # --- 3. Parse entry point returns correct AST types ---

  def test_parse_simple_command
    result = ShellParser.parse('ls -la')
    assert_instance_of ShellParser::Command, result
    assert_equal 2, result.words.length
  end

  def test_parse_pipeline
    result = ShellParser.parse('ls | grep foo')
    assert_instance_of ShellParser::Pipeline, result
    assert_equal 2, result.commands.length
  end

  def test_parse_and_list
    result = ShellParser.parse('a && b')
    assert_instance_of ShellParser::List, result
    assert_equal :and, result.op
  end

  def test_parse_empty_input
    # Should not raise; returns a Command with empty words
    result = ShellParser.parse('')
    assert_instance_of ShellParser::Command, result
  end

  # --- 4. Gem builds without errors ---

  def test_gem_builds_successfully
    gem_file = File.join(project_root, 'shell_parser-0.1.0.gem')

    begin
      stdout, stderr, status = Open3.capture3(
        'gem', 'build', 'shell_parser.gemspec',
        chdir: project_root
      )
      assert status.success?, "gem build failed:\nstdout: #{stdout}\nstderr: #{stderr}"
      assert File.exist?(gem_file), "Expected #{gem_file} to exist after gem build"
      assert File.size(gem_file) > 0, "Built gem file should be non-empty"
    ensure
      File.delete(gem_file) if File.exist?(gem_file)
    end
  end

  private

  def project_root
    File.expand_path('..', __dir__)
  end

  def gemspec_path
    File.join(project_root, 'shell_parser.gemspec')
  end

  def assert_nothing_raised
    yield
  rescue => e
    flunk "Expected no exception, but got #{e.class}: #{e.message}"
  end
end
