# frozen_string_literal: true

require "test_helper"
require "cutter/build_form"
require "cutter/tag"

class BuildFormTest < Minitest::Test
  def test_reads_a_build_and_the_version_it_is_of
    names = %w[4.1.0-1 4.1.0-12 4.1.0-dev-0000000001 4.1.0-rc.1-0000000012]
    tags = names.map { tag(it) }

    stated = %w[4.1.0 4.1.0 4.1.0-dev 4.1.0-rc.1]

    assert_equal [names, stated], [tags.map { it.version.to_s }, tags.map { it.stated.to_s }]
  end

  def test_reads_only_the_form_it_writes
    names = %w[4.1.0 4.1.0-0 4.1.0-01 4.1.0-dev 4.1.0-dev-1 4.1.0-dev-0000000000 4.1.0-dev-00000000001 v4.1.0-1]

    assert_equal([nil] * names.size, names.map { tag(it).version })
  end

  def test_takes_its_mark_and_says_what_its_tags_look_like
    tag = Cutter::Tag.new("4.1.0-1", "", Cutter::BuildForm.new)

    assert_equal ["4.1.0-1 is not v plus a version such as v0.4.0-1", "4.1.0"],
                 [tag.problem, Cutter::Tag.new("v4.1.0-1", "", Cutter::BuildForm.new).stated.to_s]
  end

  private

  def tag(name) = Cutter::Tag.new(name, "", Cutter::BuildForm.new(mark: ""))
end
