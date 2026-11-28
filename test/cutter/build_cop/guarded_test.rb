# frozen_string_literal: true

require "test_helper"
require "cutter/build_cop/guarded"

class BuildCopGuardedTest < Minitest::Test
  GUARDED = Cutter::BuildCop::Guarded.new("trunk release/*")

  def test_guards_a_branch_it_names
    assert_includes GUARDED, "trunk"
  end

  def test_guards_a_branch_a_star_matches
    assert_includes GUARDED, "release/1.0"
  end

  def test_doesnt_guard_a_branch_a_star_would_match_only_across_a_slash
    refute_includes GUARDED, "release/1.0/fix"
  end

  def test_doesnt_guard_a_branch_it_doesnt_name
    refute_includes GUARDED, "bisect/4f2a9c1"
  end

  def test_reads_patterns_separated_by_any_spaces
    assert_equal "trunk release/*", Cutter::BuildCop::Guarded.new("  trunk\n release/*  ").to_s
  end
end
