# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.1.0] - 2025-10-19

### Added
- Initial release
- POSIX shell command language parser
- Structured AST with Word, Command, Pipeline, and List nodes
- Word parts: Literal, Variable, CommandSub with quote_style metadata
- Support for pipes, redirections, and command lists (&&, ||, ;, &)
- Proper handling of single/double quotes and expansions
- Position tracking for syntax highlighting
- Comprehensive test suite using minitest
- Examples demonstrating syntax highlighting and execution use cases

[Unreleased]: https://github.com/vidarh/shell-parser/compare/v0.1.0...HEAD
[0.1.0]: https://github.com/vidarh/shell-parser/releases/tag/v0.1.0
