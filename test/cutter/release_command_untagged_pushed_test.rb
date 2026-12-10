# frozen_string_literal: true

require "test_helper"
require "support/untagged_test_case"

class ReleaseCommandUntaggedPushedTest < UntaggedTestCase
  # acme/invoice once a person pushed v1.0.0 on trunk's commit 4f2a9c1, and
  # the run for that tag published it, with no record on trunk yet.
  PUSHED = InvoiceRepository::UNRECORDED.merge(tags: { "v0.3.2" => InvoiceRepository::RELEASED, "v1.0.0" => SHA },
                                               releases: %w[v0.3.2 v1.0.0]).freeze

  def test_goes_on_to_record_a_published_tag_a_person_pushed_on_the_commit
    held(**PUSHED)
    run_untagged({}, record: { tags: ["v1.0.0"] })

    assert_equal [[], "", "tag=v1.0.0\n", "record-tag=v1.0.0\n"],
                 [github.published, annotations, *outputs.lines.values_at(2, 3)]
  end
end
