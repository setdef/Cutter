# frozen_string_literal: true

require "test_helper"
require "cutter/version_file"
require "cutter/written_line"

class WrittenLineTest < Minitest::Test
  LINE = Cutter::WrittenLine.new(Cutter::VersionFile.declared("path" => "lib/invoice/version.rb",
                                                              "kind" => "version.rb").first, "0.4.0")

  def test_raises_a_lower_version_or_its_own
    raised = %w[0.3.2 0.4.0].map { LINE.raises?(ruby(it)) }

    assert_equal [true, true], raised
  end

  def test_raises_no_higher_version_one_it_cant_read_or_none
    raised = [ruby("0.5.0"), ruby("0.4.0.pre"), "module Invoice\nend\n"].map { LINE.raises?(it) }

    assert_equal [false, false, false], raised
  end

  def test_writes_its_version_on_the_line
    assert_equal ruby("0.4.0"), LINE.written(ruby("0.3.2"))
  end

  private

  def ruby(version) = %(module Invoice\n  VERSION = "#{version}"\nend\n)
end
