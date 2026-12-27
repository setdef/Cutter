# frozen_string_literal: true

require "test_helper"
require "tmpdir"
require "cutter/command_line/local_projects"
require "support/tagged_repository"

class LocalProjectsTest < Minitest::Test
  SETTINGS = ".config/cutter.yml"
  PACKAGES = "packages:\n  - prefix: invoice/\n    changelog: CHANGELOG.md\n"
  CLAIMS = ->(projects, tag) { projects.any? { it.tag(tag).version } }
  CALLER = <<~YAML
    jobs:
      release:
        uses: setdef/Cutter/.github/workflows/release.yml@v2.3.0
        with:
          packages: receipt/ CHANGELOG.md
  YAML

  def test_reads_the_packages_of_the_settings_file
    assert_equal [true, false], claimed(SETTINGS => PACKAGES)
  end

  def test_reads_the_input_that_a_workflow_gives_when_the_file_has_none_of_them
    assert_equal [false, true],
                 claimed(SETTINGS => "build-cop:\n  days: 5\n", ".github/workflows/ci.yml" => CALLER)
  end

  def test_finds_one_project_without_settings
    assert_equal(["v0.1.0"], projects({}) { |found| found.map { it.tag("v0.1.0").to_s } })
  end

  def test_refuses_a_file_that_cutter_cant_use
    refused = assert_raises(Cutter::CommandLine::Refusal) { projects(SETTINGS => "title: 3\n") }

    assert_equal "Cutter can't use .config/cutter.yml: title is not a string; run cutter lint", refused.message
  end

  private

  def claimed(files)
    projects(files) { |found| [found, found].zip(%w[invoice/v0.1.0 receipt/v0.1.0]).map { CLAIMS.call(*it) } }
  end

  def projects(files)
    Dir.mktmpdir do |root|
      TaggedRepository.write(root, files)
      found = Cutter::CommandLine::LocalProjects.new(root).to_a
      yield found if block_given?
    end
  end
end
