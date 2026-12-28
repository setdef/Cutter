# frozen_string_literal: true

require "test_helper"
require "support/prepare_run"

class PrepareExeTest < Minitest::Test
  def initialize(name)
    super
    @ran = PrepareRun.with
  end

  def test_pushes_one_commit_of_cutters_to_trunk
    subject, *others = @ran.log

    assert_match(/\Achore: release v0\.4\.0 </, subject)
    assert_equal 1, others.size
  end

  def test_writes_the_version_number_the_heading_and_the_record_commands_page_in_it
    version, page, changelog = @ran.files.values_at("VERSION", "page.txt", "CHANGELOG.md")

    assert_equal ["0.4.0\n", "0.4.0\n"], [version, page]
    assert_match(/\A## \[Unreleased\]\n\n## \[0\.4\.0\] - \d{4}-\d\d-\d\d\n/, changelog)
  end

  def test_gives_the_commit_to_the_other_jobs
    assert_equal [0, "kept=true\ncommit=#{commit}\nversion=0.4.0\nversions={\"\":\"0.4.0\"}\n"], @ran.given
  end

  def test_leaves_the_commit_and_its_tag_for_the_release_job
    assert_equal({ "commit" => commit, "tags" => ["v0.4.0"] }, @ran.kept)
  end

  def test_keeps_the_token_from_the_record_command_and_the_log
    [@ran.out, @ran.err, @ran.files.fetch("leaked.txt")].each { refute_includes it, PrepareRun::SECRET }
  end

  def test_releases_nothing_and_succeeds_when_no_token_arrives
    assert_predicate PrepareRun.with(""), :idle?
  end

  def test_says_that_no_token_arrived
    assert_equal "::warning::prepare got no GitHub token on standard input, so this run releases nothing\n",
                 PrepareRun.with("").out.lines.first
  end

  private

  def commit = @ran.kept.fetch("commit")
end
