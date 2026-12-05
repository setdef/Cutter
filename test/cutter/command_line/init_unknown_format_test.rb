# frozen_string_literal: true

require "test_helper"
require "support/init_test_case"

class InitUnknownFormatTest < InitTestCase
  def test_points_to_the_help_of_init_for_a_format_it_has_never_heard_of
    assert_equal [2, "", "cutter: unknown format yaml; run cutter help init to see the formats\n", nil],
                 init("--format", "yaml")
  end

  def test_suggests_no_format_that_init_doesnt_write
    assert_equal "cutter: unknown format gith; run cutter help init to see the formats\n", init("--format", "gith")[2]
  end
end
