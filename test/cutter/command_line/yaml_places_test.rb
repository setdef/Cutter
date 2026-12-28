# frozen_string_literal: true

require "test_helper"
require "cutter/command_line/yaml_places"

class YamlPlacesTest < Minitest::Test
  TEXT = "packages:\n  - prefix: a/\n    changelog: b\ntitle: 'x'\n"

  def initialize(name)
    super
    @text = TEXT
  end

  def test_gives_the_place_of_a_key_and_of_an_item
    assert_equal [[4, 1], [2, 5], [3, 5]], [place("title"), place("packages", 0), place("packages", 0, "changelog")]
  end

  def test_gives_no_place_for_no_steps
    assert_equal [nil, nil], place
  end

  def test_gives_no_place_for_a_step_the_text_has_no_node_for
    assert_equal [[nil, nil]] * 5, [place("nope"), place("packages", 1), place("packages", "x"),
                                    place("title", "x"), place("packages", 0, 0)]
  end

  def test_gives_no_place_for_a_text_of_no_document
    @text = ""

    assert_equal [nil, nil], place("title")
  end

  private

  def place(*steps) = Cutter::CommandLine::YamlPlaces.new(@text).at(steps).to_h.values
end
