# frozen_string_literal: true

require "test_helper"
require "json"
require "support/init_test_case"

class InitLayoutTest < InitTestCase
  def test_writes_the_changelog_of_one_project_whose_changelog_is_in_a_folder
    remove("CHANGELOG.md")
    add("docs/CHANGELOG.md" => "# Changelog\n")

    assert_equal "#{SCHEMA}changelog: \"docs/CHANGELOG.md\"\n", init.last
  end

  def test_reads_only_the_changelogs_git_tracks
    add(".gitignore" => "vendor/\n", "vendor/gem/CHANGELOG.md" => "# Changelog\n")

    assert_equal "#{SCHEMA}{}\n", init.last
  end

  def test_takes_a_plain_version_tag_as_one_projects
    tag("v0.1.0", "latest")

    assert_equal "#{SCHEMA}{}\n", init.last
  end

  def test_runs_from_a_folder_of_the_repository
    add("lib/invoice.rb" => "")

    assert_equal "#{SCHEMA}{}\n", init_in("lib").last
  end

  def test_refuses_a_folder_in_no_repository
    Dir.mktmpdir do |folder|
      assert_equal [2, "", "cutter: no git repository at #{folder}; run cutter init in one, or name one with -C DIR\n"],
                   cutter("init", "-C", folder)
    end
  end

  def test_refuses_an_operand
    assert_equal [2, "", "cutter: init takes no FILE; name your workflow with --workflow FILE\n", nil],
                 init("cutter.yml")
  end

  def test_refuses_the_format_of_a_github_job
    assert_equal [2, "", "cutter: init writes text or json, not github\n", nil], init("--format", "github")
  end
end
