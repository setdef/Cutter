# frozen_string_literal: true

require "stringio"
require "support/tagged_repository"
require "support/terminal"
require "cutter/command_line/init"
require "cutter/command_line/program"

class InitTestCase < Minitest::Test
  SETTINGS = ".config/cutter.yml"
  PIN = "0123456789abcdef0123456789abcdef01234567"
  SCHEMA = "# yaml-language-server: $schema=https://raw.githubusercontent.com/setdef/Cutter/#{PIN}/" \
           "schema/cutter.schema.json\n".freeze

  # The jobs cutter init says to add, for a project whose workflows call
  # none of Cutter's, and what it says to do next.
  JOBS = <<~TEXT.freeze

    Add these jobs to your CI workflow, under jobs:, with each job that tests in the cut job's needs:, and each one that builds or tests in the release job's needs:

      cut:
        uses: setdef/Cutter/.github/workflows/cut.yml@#{PIN} # unreleased
        permissions:
          contents: write

      release:
        needs: [cut]
        if: ${{ !cancelled() }}
        uses: setdef/Cutter/.github/workflows/release.yml@#{PIN} # unreleased
        permissions:
          contents: write
          actions: write
          issues: write

    Next, add those jobs, run cutter lint to check .config/cutter.yml, then commit your changes and push them.
  TEXT

  def initialize(name)
    super
    # Each test runs `cutter init` in a repository of these files, with a
    # commit these tags name, as a build of Cutter at PIN, with this standard
    # input.
    @files = { "CHANGELOG.md" => "# Changelog\n" }
    @tags = []
    @input = StringIO.new
    @build = Cutter::CommandLine::Build.new(commit: PIN)
  end

  private

  def add(files) = @files.merge!(files)

  def remove(path) = @files.delete(path)

  def tag(*names) = @tags.concat(names)

  def retag(*names) = @tags.replace(names)

  def open_repository(&) = TaggedRepository.open(@files, @tags, &)

  def built(build)
    @build = build
  end

  def answer(text)
    # A person at a terminal, who types `text`.
    @input = Terminal.new(text)
  end

  def init(*words) = init_in(".", *words)

  def init_in(folder, *words)
    open_repository do |root|
      status, out, err = cutter("init", "-C", File.join(root, folder), *words)
      # The exit status, what cutter wrote on standard output and standard
      # error, and the settings file it left, or nil.
      [status, out, err, TaggedRepository.read(root, SETTINGS)]
    end
  end

  def cutter(*words)
    out = StringIO.new
    err = StringIO.new
    status = Cutter::CommandLine::Program.new({}, out, err, @input, commands: commands).run(words)
    [status, out.string, err.string]
  end

  def commands = { "init" => Cutter::CommandLine::Init.new(@build), "lint" => Cutter::CommandLine::Lint.new }
end
