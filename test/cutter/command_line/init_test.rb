# frozen_string_literal: true

require "test_helper"
require "support/init_test_case"

class InitTest < InitTestCase
  def test_writes_a_file_of_no_setting_for_one_project_with_its_changelog_at_the_root
    assert_equal [0, "Wrote .config/cutter.yml.\n#{JOBS}", "", "#{SCHEMA}{}\n"], init
  end

  def test_writes_the_changelog_of_one_project_whose_changelog_is_in_a_folder
    remove("CHANGELOG.md")
    add("docs/CHANGELOG.md" => "# Changelog\n")

    assert_equal "#{SCHEMA}changelog: \"docs/CHANGELOG.md\"\n", init.last
  end

  def test_takes_a_project_with_no_changelog_as_one_with_the_workflows_default
    remove("CHANGELOG.md")

    assert_equal "#{SCHEMA}{}\n", init.last
  end

  def test_reads_only_the_changelogs_git_tracks
    add(".gitignore" => "vendor/\n", "vendor/gem/CHANGELOG.md" => "# Changelog\n")

    assert_equal "#{SCHEMA}{}\n", init.last
  end

  def test_takes_a_plain_version_tag_as_one_projects
    tag("v0.1.0", "latest")

    assert_equal "#{SCHEMA}{}\n", init.last
  end

  def test_leaves_out_the_line_that_says_what_to_do_next_with_quiet
    assert_equal "Wrote .config/cutter.yml.\n#{JOBS.sub(/\n\nNext.*\n/, "\n")}", init("-q")[1]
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
    assert_equal [2, "", "cutter: init takes no FILE; name the file to write with --config FILE\n", nil],
                 init("cutter.yml")
  end

  def test_refuses_the_format_of_a_github_job
    assert_equal [2, "", "cutter: init writes text or json, not github\n", nil], init("--format", "github")
  end

  def test_points_to_the_help_of_init_for_a_format_it_has_never_heard_of
    assert_equal [2, "", "cutter: unknown format yaml; run cutter help init to see the formats\n", nil],
                 init("--format", "yaml")
  end

  def test_suggests_no_format_that_init_doesnt_write
    assert_equal "cutter: unknown format gith; run cutter help init to see the formats\n", init("--format", "gith")[2]
  end
end
