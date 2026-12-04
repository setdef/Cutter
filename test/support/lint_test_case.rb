# frozen_string_literal: true

require "stringio"
require "support/scratch_repository"
require "support/symbolic_links"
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
    # Each test runs `cutter lint` in a git repository of these files and
    # symbolic links, with this standard input and these environment
    # variables.
    @files = { "CHANGELOG.md" => CHANGELOG }
    @links = {}
    @input = ""
    @env = {}
  end

  private

  def add(files) = @files.merge!(files)

  def remove(path) = @files.delete(path)

  def link(name, target) = @links.store(name, target)

  def pipe(text)
    @input = text
  end

  def set(variables)
    @env = variables
  end

  def lint(*words) = lint_in(".", *words)

  def lint_in(folder, *words) = in_repository { |root| cutter("lint", "-C", File.join(root, folder), *words) }

  def options_first(*words) = in_repository { |root| cutter("-C", root, *words, "lint") }

  def in_repository
    ScratchRepository.open(@files) do |root|
      SymbolicLinks.make(root, @links)
      yield root
    end
  end

  def cutter(*words)
    out = StringIO.new
    err = StringIO.new
    status = Cutter::CommandLine::Program.new(@env, out, err, StringIO.new(@input)).run(words)
    # The exit status, and what cutter wrote on standard output and standard
    # error.
    [status, out.string, err.string]
  end
end
