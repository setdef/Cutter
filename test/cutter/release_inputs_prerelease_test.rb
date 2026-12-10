# frozen_string_literal: true

require "test_helper"
require "stringio"
require "support/fake_github"
require "support/invoice_repository"
require "cutter/project"
require "cutter/release_inputs"
require "cutter/settings"
require "cutter/tag_form"

class ReleaseInputsPrereleaseTest < Minitest::Test
  COMMIT = InvoiceRepository::TAGGED
  # A run whose inputs are left at their defaults.
  RUN = Cutter::InputSettings::DEFAULTS.merge("GITHUB_SHA" => COMMIT, "CUTTER_ARTIFACT" => "").freeze
  # The settings file at the run's commit, which a test gives.
  Contents = Data.define(:text) do
    def file(_path, _commit) = text
  end
  # What the run's environment gives the release.
  Env = Data.define(:settings) do
    def fetch(name) = RUN.fetch(name)

    def title = "Invoice"
  end

  def test_marks_the_release_of_a_prerelease_as_one_unless_the_settings_file_says_not_to
    files = ["title: Invoice\n", "mark-prereleases: true\n", "mark-prereleases: false\n"]

    assert_equal([true, true, false], files.map { published(it) })
  end

  private

  def published(text)
    github = FakeGitHub.new(**InvoiceRepository::HELD)
    settings = Cutter::Settings.read(RUN, Contents.new(text))
    form = Cutter::TagForm.new(versions: Cutter::TagForm::WITH_PRERELEASE)
    project = Cutter::Project.new("CHANGELOG.md", Cutter::UndeclaredFiles.new, form)
    inputs = Cutter::ReleaseInputs.new(Env.new(settings), github, project)
    inputs.release(project.tag("v0.4.0-alpha.1")).publish(github, StringIO.new)
    github.published.fetch(0).prerelease
  end
end
