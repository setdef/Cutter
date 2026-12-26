# frozen_string_literal: true

require "stringio"
require "support/tagged_repository"
require "cutter/command_line/program"

class LintEntriesTestCase < Minitest::Test
  CHANGELOG = "# Changelog\n\n## [Unreleased]\n"
  # Two gems, one of which pins the other in a file of the project's.
  SETTINGS = <<~YAML
    packages:
      - {prefix: invoice/, changelog: CHANGELOG.md}
      - {prefix: receipt/, changelog: CHANGELOG.md}
    version-files:
      - {paths: gems/*/needs.yml, before: '{package}: "', after: '"'}
  YAML
  NEEDS = "gems/receipt/needs.yml"
  PINS = %(tax: "0.3.2"\n  invoice: "0.3.2" # invoice: "0.3.2"\n)

  def initialize(name)
    super
    # Each test runs `cutter lint` in a commit of these files, with these
    # tags.
    @files = { "CHANGELOG.md" => CHANGELOG, ".config/cutter.yml" => SETTINGS, NEEDS => PINS }
    @tags = ["invoice/v0.3.1", "invoice/v0.3.2", "receipt/v1.2.0"]
  end

  private

  def hold(files) = @files.merge!(files)

  def lint(*)
    TaggedRepository.open(@files, @tags) do |root|
      yield root if block_given?
      out = StringIO.new
      status = Cutter::CommandLine::Program.new({}, out, StringIO.new, StringIO.new).run(["lint", "-C", root, *])
      [status, out.string]
    end
  end
end
