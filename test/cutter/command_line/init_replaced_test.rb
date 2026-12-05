# frozen_string_literal: true

require "test_helper"
require "support/init_workflows_test_case"

# What init --force does with the file it writes over.
class InitReplacedTest < InitWorkflowsTestCase
  BACKPORTS = <<~YAML
    backports:
      fixed:
        - newest-minors: 1
      security:
        - newest-majors: 2
        - released-within-days: 365
      end-of-life:
        release/1.0: 2027-06-30
  YAML

  # The same policy, as init writes every string.
  KEPT = <<~YAML
    backports:
      fixed:
        - newest-minors: 1
      security:
        - newest-majors: 2
        - released-within-days: 365
      end-of-life:
        release/1.0: "2027-06-30"
  YAML

  def test_keeps_the_backport_policy_of_the_file_it_writes_over
    add(SETTINGS => BACKPORTS)

    assert_equal [0, "#{SCHEMA}#{KEPT}"], init("--force").values_at(0, 3)
  end

  def test_writes_the_settings_it_moves_before_the_keys_it_keeps
    add(SETTINGS => "title: Receipt\n#{BACKPORTS}")
    workflow("ci.yml", RELEASE)

    assert_equal "#{CALLED_SCHEMA}changelog: \"docs/CHANGELOG.md\"\ntitle: \"Invoice\"\n" \
                 "record-command: \"sed -i x lib/v.rb\\n\"\n#{KEPT}",
                 init("--force").last
  end

  def test_shows_the_keys_it_keeps_with_dry_run
    add(SETTINGS => BACKPORTS)

    assert_equal "Would write .config/cutter.yml:\n\n#{"#{SCHEMA}#{KEPT}".gsub(/^/, '  ')}",
                 init("--force", "--dry-run")[1][/\AWould write.*?\n\n(?: {2}.*\n)+/]
  end

  def test_leaves_the_file_as_it_is_when_it_has_nothing_to_write
    workflow("ci.yml", RELEASE.sub("title: Invoice", "title: ${{ github.event.repository.name }}"))
    add(SETTINGS => BACKPORTS)

    assert_equal [1, BACKPORTS], init("--force").values_at(0, 3)
  end

  def test_keeps_the_policy_of_the_file_it_is_given_with_config
    add("tmp/policy.yml" => BACKPORTS)

    open_repository do |root|
      status, = cutter("init", "-C", root, "--force", "--config", "tmp/policy.yml")

      assert_equal [0, "#{SCHEMA}#{KEPT}"], [status, TaggedRepository.read(root, "tmp/policy.yml")]
    end
  end

  def test_refuses_a_file_cutter_cant_use
    add(SETTINGS => "title: 3\n")

    assert_equal [2, "", "cutter: can't write .config/cutter.yml over a file Cutter can't use: title is not a " \
                         "string; fix the file, or delete it, then run cutter init again\n", "title: 3\n"],
                 init("--force")
  end

  def test_refuses_a_file_that_is_no_yaml
    add(SETTINGS => "title: [\n")

    assert_equal [2, "title: [\n"], init("--force").values_at(0, 3)
  end

  def test_refuses_a_file_with_a_key_that_is_no_setting
    add(SETTINGS => "backport:\n  fixed: []\n")

    assert_includes init("--force")[2], "backport is not a setting of Cutter's"
  end

  def test_refuses_an_old_file_with_dry_run_too
    add(SETTINGS => "title: 3\n")

    assert_equal 2, init("--force", "--dry-run").first
  end

  def test_still_refuses_a_file_that_exists_without_force_before_it_reads_the_file
    add(SETTINGS => "title: 3\n")

    assert_equal 1, init.first
  end

  def test_asks_for_no_file_that_does_not_exist
    assert_equal [0, "#{SCHEMA}{}\n"], init("--force").values_at(0, 3)
  end
end
