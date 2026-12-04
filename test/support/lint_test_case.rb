# frozen_string_literal: true

require "stringio"
require "support/lint_project"
require "support/terminal"
require "cutter/command_line/program"

class LintTestCase < Minitest::Test
  SETTINGS = ".config/cutter.yml"
  CHANGELOG = "# Changelog\n\n## [Unreleased]\n\n### Added\n\n- Reads CSV.\n"
  PACKAGES = <<~YAML
    packages:
      - prefix: invoice/
        changelog: gems/invoice/CHANGELOG.md
      - prefix: receipt/
        changelog: gems/receipt/CHANGELOG.md
  YAML

  def initialize(name)
    super
    # Each test runs `cutter lint` in this project, with this standard input
    # and these environment variables, and each of these streams a
    # terminal.
    @project = LintProject.new("CHANGELOG.md" => CHANGELOG)
    @input = ""
    @env = {}
    @terminals = []
  end

  private

  def add(files) = @project.add(files)

  def remove(path) = @project.remove(path)

  def link(name, target) = @project.link(name, target)

  def pipe(text)
    @input = text
  end

  def set(variables)
    @env = variables
  end

  def on_terminal(*streams)
    @terminals = streams
  end

  def lint(*words) = lint_in(".", *words)

  def lint_in(folder, *words) = @project.open { |root| cutter("lint", "-C", File.join(root, folder), *words) }

  def options_first(*words) = @project.open { |root| cutter("-C", root, *words, "lint") }

  def cutter(*words)
    out = stream(:out)
    err = stream(:err)
    status = Cutter::CommandLine::Program.new(@env, out, err, StringIO.new(@input)).run(words)
    # The exit status, and what cutter wrote on standard output and standard
    # error.
    [status, out.string, err.string]
  end

  def stream(name) = @terminals.include?(name) ? Terminal.new : StringIO.new
end
