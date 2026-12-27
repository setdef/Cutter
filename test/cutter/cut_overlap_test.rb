# frozen_string_literal: true

require "test_helper"
require "support/cut_test_case"

class CutOverlapTest < CutTestCase
  # The runs of two commits, 4f2a9c1 and OTHER, each cut v0.4.0 before either
  # released it, and the run of OTHER was the first to release.
  OTHER = "5b0c1d2".ljust(40, "0").freeze
  OTHERS_CUT = "9c8b7a6".ljust(40, "0").freeze
  READS = "### Added\n\n- `invoice import` reads a CSV file.\n"
  MORE = InvoiceChangelog::TAGGED.sub("### Added\n", READS.chomp).freeze
  RELEASED = InvoiceRepository::RELEASED

  def test_leaves_what_the_older_release_lacks_to_the_next_run
    release_beside(trunk: [RELEASED, OTHER, SHA], mine: MORE, others: InvoiceChangelog::TAGGED)

    assert_released_nothing_and_warns("the cut workflow cut no v0.4.1 in this run, as the summary of its job says, " \
                                      "so Cutter releases nothing: a later commit's run releases 4f2a9c1's changes")
  end

  def test_records_the_older_release_that_its_own_run_left_unrecorded
    release_beside(trunk: [RELEASED, OTHER, SHA], mine: MORE, others: InvoiceChangelog::TAGGED)

    assert_includes outputs, "record-tag=v0.4.0\nrecord-commit=#{OTHERS_CUT}\npublished=false\nrecord=true\n"
  end

  def test_releases_nothing_after_the_newer_release
    release_beside(trunk: [RELEASED, SHA, OTHER], mine: InvoiceChangelog::TAGGED, others: MORE)

    assert_equal [[], []], [github.created, github.published]
    assert_includes summary, "4f2a9c1 can't release as v0.4.0: the tag v0.4.0 exists already."
  end

  private

  def release_beside(trunk:, mine:, others:)
    parent = { ".config/cutter.yml" => SETTINGS, "CHANGELOG.md" => mine }
    files = [at(SHA, { **parent, GEM => version("0.3.2") }), at(CUT, { **parent, GEM => version("0.4.0") }),
             at(OTHERS_CUT, { "CHANGELOG.md" => others }), at("trunk", { "CHANGELOG.md" => MORE })]
    held(files: HELD.fetch(:files).merge(*files), commits: { CUT => [SUBJECT, [SHA]] }, trunk:,
         beside: { CUT => SHA, OTHERS_CUT => OTHER }, releases: %w[v0.3.2 v0.4.0],
         tags: { "v0.3.2" => RELEASED, "v0.4.0" => OTHERS_CUT })
    run_untagged({}, record: { cut: CUT })
  end
end
