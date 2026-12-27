# frozen_string_literal: true

require "cutter/package"
require "cutter/project"
require "cutter/version"
require "support/fake_github"
require "support/lockfile_texts"

class FoundFilesTestCase < Minitest::Test
  include LockfileTexts

  COMMIT = "4f2a9c1#{'0' * 33}".freeze
  # The commit the project released 0.3.2 from, tagged v0.3.2.
  TAGGED = "3a1b2c0#{'0' * 33}".freeze
  Before = Data.define(:commit, :previous, :written) do
    def initialize(commit:, previous:, written: previous) = super
  end
  Release = Data.define(:version, :commit)
  # The project released 0.3.2 before the commit.
  RELEASED = Before.new(COMMIT, Release.new(Cutter::Version.parse("0.3.2"), TAGGED))

  def initialize(name)
    super
    @github = FakeGitHub.new
  end

  private

  attr_reader :github

  def hold(files, tagged = {})
    # `files` at the commit, and `tagged` in the tree of v0.3.2.
    @github = FakeGitHub.new(files: files.transform_keys { [it, COMMIT] }.merge(tagged.transform_keys { [it, TAGGED] }))
  end

  def found(project = Cutter::Project.new("CHANGELOG.md"), before: RELEASED) = files(project, before).map(&:path)

  def stated(project = Cutter::Project.new("CHANGELOG.md")) = project.files_at(@github, RELEASED, nil).versions

  def files(project = Cutter::Project.new("CHANGELOG.md"), before = RELEASED)
    project.files_at(@github, before, nil).files
  end

  def ruby(version) = %(module Invoice\n  VERSION = "#{version}"\nend\n)

  def json(version) = %({\n  "name": "invoice",\n  "version": "#{version}"\n}\n)

  def toml(table, version, name = "invoice") = %([#{table}]\nname = "#{name}"\nversion = "#{version}"\n)
end
