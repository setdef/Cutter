# frozen_string_literal: true

require "test_helper"
require "support/lowered_test_case"

class VersionLoweredPersonTest < LoweredTestCase
  def test_leaves_a_version_that_a_person_wrote_after_the_version_commit
    past({ GEM => { RELEASED => "0.3.2", WROTE => "0.5.0", AGAIN => "0.3.2", LAST => "0.5.0" } })

    assert_untouched "lib/invoice/version.rb states 0.5.0, higher than 0.4.0"
  end

  def test_leaves_a_version_that_it_raised_over_a_persons_choice
    past({ GEM => { RELEASED => "0.3.2", BREAKING => "0.4.5", WROTE => "0.5.0" } })

    assert_untouched "it lowers only a version that it wrote, and never below one that a person wrote"
  end

  def test_leaves_every_place_while_a_person_raised_one
    past({ "docs/a.md" => { RELEASED => "0.3.2", WROTE => "0.5.0", LAST => "1.0.0" },
           "docs/b.md" => { RELEASED => "0.3.2", WROTE => "0.5.0" } }, settings: PLACES)

    assert_untouched "docs/a.md states 1.0.0"
  end

  def test_says_which_place_states_its_version_when_it_cant_tell_who_wrote_it
    past({ GEM => { RELEASED => "0.3.2", WROTE => "0.5.0", LAST => "0.3.2" },
           "docs/a.md" => { RELEASED => "0.3.2" }, "docs/new.md" => { AGAIN => "0.5.0" } }, settings: BOTH)

    assert_untouched "docs/new.md states 0.5.0 on line 1, a version that Cutter wrote"
  end

  def test_passes_over_a_page_that_mentions_a_version_nobody_wrote
    past({ GEM => { RELEASED => "0.3.2" }, "docs/a.md" => { RELEASED => "0.3.2" },
           "docs/plan.md" => { AGAIN => "0.9.0" } }, settings: BOTH)

    assert_equal([page("0.9.0")], pushed.map { it.fetch("docs/plan.md") })
  end

  def test_reads_no_history_while_no_file_states_a_higher_version
    past({ GEM => { RELEASED => "0.3.2" } })

    assert_equal 0, checkout.pasts
  end
end
