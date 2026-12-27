# frozen_string_literal: true

require "support/first_try"
require "support/version_packages_test_case"

class OwnCutPackagesTestCase < VersionPackagesTestCase
  # A run of both gems' repository, whose releases have no artifact.
  CUT = "7c6b5a4#{'0' * 33}".freeze
  UNTESTED = "tag-tested-commits-only: false\n#{PACKAGES}".freeze
  TAGS = %w[invoice/v0.4.0 receipt/v1.3.0].freeze

  private

  def created = github.created.map { [it.tag, it.commit] }

  def run_own(tags, versions, **state)
    # The commit that the run makes states `versions`, and the tags `tags` are
    # in its message.
    held = { **BillingRepository::HELD, tags: BillingRepository::HELD.fetch(:tags).except("invoice/v0.4.0") }
    run_in(commits: FirstTry.commits(CUT => tags), files: texts(CUT => versions), **held.except(:files), **state)
  end

  def run_in(**state)
    @github = FakeGitHub.new(jobs: PASSED, **state)
    run_untagged({ "CUTTER_ARTIFACT" => "" }, record: { tags: TAGS, packages: BillingRepository::PACKAGES.chomp })
  end

  def texts(versions)
    # Each commit's files, from the versions of both gems by its SHA.
    { SHA => %w[0.3.2 1.2.0], **versions }.map { |commit, numbers| stated(numbers, commit) }.reduce(:merge)
  end

  def stated(versions, commit)
    texts = [INVOICE_GEM, RECEIPT_GEM].zip(versions).to_h { |path, number| [path, version(number)] }
    files(texts).merge([".config/cutter.yml", SHA] => UNTESTED).transform_keys do |path, at|
      [path, at == SHA ? commit : at]
    end
  end
end
