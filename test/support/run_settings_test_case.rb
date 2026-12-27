# frozen_string_literal: true

require "cutter/settings"
require "support/step_environment"

class RunSettingsTestCase < Minitest::Test
  # GitHub with the settings file's text at each commit or branch, and the one
  # branch that holds the run's commit.
  Held = Struct.new(:files, :branch, :asked) do
    def file(_path, ref)
      asked << ref
      files[ref]
    end

    def on_branch?(_commit, name) = name == branch
  end

  SHA = StepEnvironment::SHA
  RUN = Cutter::InputSettings::DEFAULTS.merge("GITHUB_SHA" => SHA, "GITHUB_REF_TYPE" => "branch",
                                              "CUTTER_DEFAULT_BRANCH" => "production").freeze
  NAMED = "trunk: main\nstable: production\n"

  def initialize(name)
    super
    @github = Held.new({ SHA => "title: Invoice\n", "production" => "title: Receipt\n#{NAMED}" }, "release/1.0", [])
  end

  private

  attr_reader :github

  def hold(files) = github.files.merge!(files)

  def read(name, changed = {})
    Cutter::Settings.read(RUN.merge("GITHUB_REF_NAME" => name, **changed), @github)
  end

  def names(settings) = settings.branches.then { [it.trunk, it.stable] }
end
