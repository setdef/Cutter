# frozen_string_literal: true

require "test_helper"
require "support/init_test_case"

class InitTrunkTest < InitTestCase
  def self.fetch(root, heads:, default:)
    # What a clone knows of its origin, without one.
    refs = "refs/remotes/origin/"
    heads.each { system("git", "-C", root, "update-ref", "#{refs}#{it}", "HEAD", exception: true) }
    system("git", "-C", root, "symbolic-ref", "#{refs}HEAD", "#{refs}#{default}", exception: true) if default
  end

  def initialize(name)
    super
    @origin = { heads: [], default: nil }
  end

  def test_writes_the_default_branch_of_a_project_with_no_trunk
    origin("main", "feature/csv", default: "main")

    assert_equal "#{SCHEMA}trunk: \"main\"\n", written
  end

  def test_leaves_the_key_out_when_the_project_has_a_trunk
    origin("trunk", "main", default: "main")

    assert_equal "#{SCHEMA}{}\n", written
  end

  def test_takes_the_one_branch_left_when_the_default_is_stable
    origin("stable", "main", "release/1.0", "bisect/#{'a' * 40}", default: "stable")

    assert_equal "#{SCHEMA}trunk: \"main\"\n", written
  end

  def test_leaves_the_key_out_when_the_clone_leaves_more_than_one_answer
    origin("main", "develop")

    assert_equal "#{SCHEMA}{}\n", written
  end

  def test_goes_by_the_clones_own_branch_when_there_is_no_origin
    renamed = init_with { |root| system("git", "-C", root, "branch", "-m", "trunk", "main", exception: true) }

    assert_equal "#{SCHEMA}trunk: \"main\"\n", renamed
  end

  def test_writes_the_key_beside_the_inputs_that_move
    add(".github/workflows/ci.yml" => <<~YAML)
      jobs:
        release:
          uses: setdef/Cutter/.github/workflows/release.yml@v2.2.0
          with:
            title: Invoice
    YAML
    origin("main", default: "main")

    assert_includes written, "trunk: \"main\"\ntitle: \"Invoice\"\n"
  end

  def test_keeps_both_keys_of_the_file_it_writes_over
    add(SETTINGS => "stable: production\ntrunk: develop\n")
    origin("main", default: "main")

    assert_includes written("--force"), "trunk: \"develop\"\nstable: \"production\"\n"
  end

  private

  def origin(*heads, default: nil) = @origin = { heads:, default: }

  def written(*words) = init_with(*words) { |root| self.class.fetch(root, **@origin) }

  def init_with(*words)
    open_repository do |root|
      yield root
      cutter("init", "-C", root, *words)
      TaggedRepository.read(root, SETTINGS)
    end
  end
end
