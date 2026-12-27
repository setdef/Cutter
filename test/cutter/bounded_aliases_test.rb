# frozen_string_literal: true

require "test_helper"
require "cutter/bounded_aliases"
require "cutter/settings_yaml"

class BoundedAliasesTest < Minitest::Test
  SHARED = "jobs:\n  test:\n    env: &shared {CI: always}\n  lint:\n    env: *shared\n"
  # Each line holds the one before it ten times over, so the last writes out to
  # ten billion scalars.
  BOMB = ["a0: &a0 [#{(['lol'] * 10).join(', ')}]",
          *(1..9).map { "a#{it}: &a#{it} [#{(["*a#{it - 1}"] * 10).join(', ')}]" }].join("\n")
  READ = ->(text) { Cutter::SettingsYaml.new(text, Cutter::BoundedAliases).tap(&:problem) }

  def test_reads_an_alias_as_the_node_it_refers_to
    assert_equal({ "CI" => "always" }, READ.call(SHARED).document.dig("jobs", "lint", "env"))
  end

  def test_refuses_aliases_that_would_make_the_file_huge
    assert_equal "its aliases would add more than 512 KiB to it, the most Cutter reads", READ.call(BOMB).problem
  end

  def test_refuses_an_alias_of_a_node_that_holds_it
    ["a: &a [*a]\n", "a: &a {b: {<<: *a}}\n"].each do |text|
      assert_equal "one of its aliases refers to a node that holds it", READ.call(text).problem
    end
  end

  def test_leaves_what_else_is_wrong_to_psych
    assert_match(/\APsych, Ruby's YAML reader, refuses it: /, READ.call("a: *nowhere\n").problem)
    assert_nil READ.call("").problem
  end
end
