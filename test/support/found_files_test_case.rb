# frozen_string_literal: true

require "cutter/package"
require "cutter/version"
require "support/fake_github"
require "support/lockfiles"

class FoundFilesTestCase < Minitest::Test
  include Lockfiles

  COMMIT = "4f2a9c1#{'0' * 33}".freeze
  Before = Data.define(:previous_version)
  # The project released 0.3.2 before the commit.
  RELEASED = Before.new(Cutter::Version.parse("0.3.2"))

  def initialize(name)
    super
    @held = {}
    @github = FakeGitHub.new
  end

  private

  attr_reader :github

  def hold(files)
    @held = files.to_h { |path, text| [[path, COMMIT], text] }
    @github = FakeGitHub.new(files: @held)
  end

  def cut_short(files)
    hold(files)
    @github = FakeGitHub.new(files: @held, truncated: true)
  end

  def found(project = Cutter::Project.new("CHANGELOG.md"), before: RELEASED)
    project.version_files.at(@github, COMMIT, before).files.map(&:path)
  end

  def ruby(version) = %(module Invoice\n  VERSION = "#{version}"\nend\n)

  def json(version) = %({\n  "name": "invoice",\n  "version": "#{version}"\n}\n)

  def toml(table, version) = %([#{table}]\nname = "invoice"\nversion = "#{version}"\n)
end
