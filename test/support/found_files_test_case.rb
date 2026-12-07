# frozen_string_literal: true

require "cutter/package"
require "cutter/project"
require "cutter/version"
require "support/fake_github"
require "support/lockfile_texts"

class FoundFilesTestCase < Minitest::Test
  include LockfileTexts

  COMMIT = "4f2a9c1#{'0' * 33}".freeze
  Before = Data.define(:commit, :previous_version)
  # The project released 0.3.2 before the commit.
  RELEASED = Before.new(COMMIT, Cutter::Version.parse("0.3.2"))

  def initialize(name)
    super
    @github = FakeGitHub.new
  end

  private

  attr_reader :github

  def hold(files) = @github = FakeGitHub.new(files: files.transform_keys { [it, COMMIT] })

  def found(project = Cutter::Project.new("CHANGELOG.md"), before: RELEASED) = files(project, before).map(&:path)

  def files(project = Cutter::Project.new("CHANGELOG.md"), before = RELEASED) = project.files_at(@github, before).files

  def ruby(version) = %(module Invoice\n  VERSION = "#{version}"\nend\n)

  def json(version) = %({\n  "name": "invoice",\n  "version": "#{version}"\n}\n)

  def toml(table, version, name = "invoice") = %([#{table}]\nname = "#{name}"\nversion = "#{version}"\n)
end
