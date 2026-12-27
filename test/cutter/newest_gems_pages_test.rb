# frozen_string_literal: true

require "test_helper"
require "support/newest_gems_test_case"

class NewestGemsPagesTest < NewestGemsTestCase
  FIRST = RELEASE.call("v1.0.0", "invoice-1.0.0.gem").freeze

  def test_leaves_out_a_pre_release
    beta = RELEASE.call("v2.0.0-beta.1", "invoice-2.0.0.pre.beta.1.gem").merge("prerelease" => true)

    assert_equal([%w[invoice 1.0.0]], found { it.on(RELEASES, [beta, FIRST]) }.map { it.first(2) })
  end

  def test_reads_every_page
    gems = found do |stand_in|
      stand_in.paginate(RELEASES, [FIRST], "/more")
      stand_in.on("GET /more", [RELEASE.call("v1.1.0", "invoice-1.1.0.gem")])
    end

    assert_equal([%w[invoice 1.1.0]], gems.map { it.first(2) })
  end

  def test_sends_no_token_when_it_has_none
    asked = nil
    found { |stand_in| asked = stand_in.on(RELEASES, []) && stand_in.requests }

    refute_includes asked.first.headers, "authorization"
  end
end
