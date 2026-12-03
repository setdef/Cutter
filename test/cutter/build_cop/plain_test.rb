# frozen_string_literal: true

require "test_helper"
require "cutter/build_cop/plain"
require "cutter/build_cop/verbatim"

class BuildCopPlainTest < Minitest::Test
  def test_takes_off_the_bold_and_writes_a_link_as_its_text_and_address
    assert_equal "trunk: CI run 2 (https://example.test/2) failed.",
                 Cutter::BuildCop::Plain.new("**trunk**: CI run [2](https://example.test/2) failed.").to_s
  end

  def test_gives_back_a_name_in_bold_that_the_summary_escaped_as_it_was
    name = 'a\*\*b [c](d) **e** @f #1 \\'

    assert_equal name, Cutter::BuildCop::Plain.new("**#{Cutter::BuildCop::Verbatim.new(name)}**").to_s
  end
end
