# frozen_string_literal: true

require "stringio"
require "support/tagged_repository"
require "support/terminal"
require "cutter/command_line/init"
require "cutter/command_line/program"

class InitTestCase < Minitest::Test
  # A repository of a project: its files, and the tags of its one commit.
  Clone = Struct.new(:files, :tags)
  SETTINGS = ".config/cutter.yml"
  PIN = "0123456789abcdef0123456789abcdef01234567"
  SCHEMA = "# yaml-language-server: $schema=https://raw.githubusercontent.com/setdef/Cutter/#{PIN}/" \
           "schema/cutter.schema.json\n".freeze

  # The jobs cutter init says to add, for a project whose workflows call
  # none of Cutter's, and what it says to do next.
  JOBS = <<~TEXT.gsub(/^(?=.)/, "  ").freeze
    prepare:
      uses: setdef/Cutter/.github/workflows/prepare.yml@#{PIN} # unreleased
      permissions:
        contents: write
        actions: read
        issues: write

    release:
      needs: [prepare, test]
      if: ${{ !cancelled() }}
      uses: setdef/Cutter/.github/workflows/release.yml@#{PIN} # unreleased
      permissions:
        contents: write
        actions: write
        issues: write
  TEXT
  NEXT = "Next, give each of your jobs there needs: prepare, and its checkout step " \
         "ref: ${{ needs.prepare.outputs.commit }}. Then run cutter lint.\n"

  def initialize(name)
    super
    # Each test runs `cutter init` in a repository of these files, with a
    # commit these tags name, as a build of Cutter at PIN, with this standard
    # input.
    @clone = Clone.new({ "CHANGELOG.md" => "# Changelog\n" }, [])
    @input = StringIO.new
    @build = Cutter::CommandLine::Build.new(commit: PIN)
    @cop = nil
  end

  private

  # The build cop's workflow that the last run left, or nil.
  attr_reader :cop

  def add(files) = @clone.files.merge!(files)

  def workflow(name, text) = add(".github/workflows/#{name}" => text)

  def remove(path) = @clone.files.delete(path)

  def tag(*names) = @clone.tags.concat(names)

  def retag(*names) = @clone.tags.replace(names)

  def open_repository(&) = TaggedRepository.open(@clone.files, @clone.tags, &)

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
      @cop = TaggedRepository.read(root, ".github/workflows/build-cop.yml")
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
