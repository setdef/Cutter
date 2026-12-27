# frozen_string_literal: true

require "test_helper"
require "support/beside_record_test_case"

class RecordStepPrereleaseTest < BesideRecordTestCase
  # Cutter released v2.0.0-beta.1 from a version commit that no branch holds.
  VARIABLES = { **BesideRecordTestCase::VARIABLES, "GITHUB_REF_NAME" => "v2.0.0-beta.1" }.freeze
  SUBJECT = "chore: write v2.0.0-beta.1 into the version files"

  def initialize(name)
    super
    @settings = "breaking: pre-release\n#{@settings}"
  end

  def test_writes_the_version_alone_in_one_commit
    record_with

    assert_equal([[SUBJECT, %(VERSION = "2.0.0.pre.beta.1"\n), InvoiceChangelog::TAGGED]],
                 pushed.map { [it.message, *it.files.values_at(GEM, "CHANGELOG.md")] })
  end

  def test_starts_ci_on_the_commit_and_says_so
    record_with

    assert_equal ["ci.yml"], started.map(&:workflow)
    assert_equal "Wrote v2.0.0-beta.1 into the version files on trunk in #{checkout.tip}, and started ci.yml there.\n",
                 summary
  end

  def test_makes_no_commit_where_the_branch_states_the_version
    record_with(GEM => %(VERSION = "2.0.0.pre.beta.1"\n), "docs/later.md" => "")

    assert_equal [[], "trunk states the version of v2.0.0-beta.1 already, so Cutter made no commit and started no " \
                      "workflow there.\n"], [pushed, summary]
  end
end
