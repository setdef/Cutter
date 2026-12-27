# frozen_string_literal: true

require "test_helper"
require "support/artifact_folder"
require "support/reverted_trunk"
require "support/untagged_packages_test_case"
require "support/version_packages_test_case"

class CutPackagesTest < VersionPackagesTestCase
  # One cut commit states the version of both gems.
  CUT = "7c6b5a4#{'0' * 33}".freeze
  TAGS = %w[invoice/v0.4.0 receipt/v1.3.0].freeze
  COMMITS = { CUT => ["chore: write #{TAGS.join(', ')} into the version files", [SHA]] }.freeze
  RECORD = { cut: CUT, tags: TAGS, packages: BillingRepository::PACKAGES.chomp }.freeze
  # A revert, on trunk after the run's commit, of what that one changed in
  # the invoice gem.
  REVERTED = { trunk: [*BillingRepository::HELD.fetch(:trunk), RevertedTrunk::REVERT],
               changed: { SHA => [INVOICE_GEM] },
               messages: { RevertedTrunk::REVERT => RevertedTrunk.reverting(SHA) } }.freeze

  def test_releases_every_package_from_the_one_cut_commit
    run_cut

    assert_equal(TAGS.map { [it, CUT] }, created)
  end

  def test_hands_each_release_to_the_record_step_with_the_cut_commit
    run_cut

    assert_includes outputs, "record-tag=#{TAGS.join(' ')}\nrecord-commit=#{CUT} #{CUT}\n"
  end

  def test_reads_the_cut_commit_once_for_every_package
    run_cut

    assert_equal({ commit: 1, entries: 2 }, github.requests.tally.slice(:commit, :entries))
  end

  def test_releases_the_other_package_when_one_is_reverted_after_the_cut
    run_cut(**REVERTED)

    assert_equal [["receipt/v1.3.0", CUT]], created
  end

  private

  def created = github.created.map { [it.tag, it.commit] }

  def run_cut(**state)
    tags = BillingRepository::HELD.fetch(:tags).except("invoice/v0.4.0")
    held = { **BillingRepository::HELD, tags:, files: both, commits: COMMITS }
    @github = FakeGitHub.new(jobs: PASSED, **held, **state)
    ArtifactFolder.open(UntaggedPackagesTestCase::FILES) { |folder| run_untagged({ "CUTTER_ARTIFACT_PATH" => folder }, record: RECORD) }
  end

  def both = [[SHA, "0.3.2", "1.2.0"], [CUT, "0.4.0", "1.3.0"]].map { stating_at(*it) }.reduce(:merge)

  def stating_at(commit, invoice, receipt)
    files(INVOICE_GEM => version(invoice), RECEIPT_GEM => version(receipt)).to_h do |(path, held), text|
      [[path, held == SHA ? commit : held], text]
    end
  end
end
