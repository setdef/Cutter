# frozen_string_literal: true

require "test_helper"
require "support/npm_publishers_test_case"

class NpmAccountPublishersTest < NpmPublishersTestCase
  CREATE = "trust github invoice --repository acme/invoice --file ci.yml --allow-publish --yes"

  def test_leaves_alone_a_publisher_that_a_version_came_from
    assert_equal [nil, ["trust list invoice"]], settled([list(OURS)], used: ["u1"])
  end

  def test_makes_one_where_there_is_none
    assert_equal [nil, ["trust list invoice", CREATE, "trust list invoice"]], settled(["", list(OURS)])
  end

  def test_replaces_one_that_published_nothing_since_npm_may_have_forgotten_it
    assert_equal [nil, ["trust list invoice", "trust revoke invoice --id u1", CREATE, "trust list invoice"]],
                 settled([list(OURS)])
  end

  def test_replaces_one_that_may_only_stage_a_version
    staging = OURS.merge("id" => "u2", "permissions" => ["createStagedPackage"])

    assert_includes settled([list(staging), list(OURS)], used: ["u2"]).last, "trust revoke invoice --id u2"
  end

  def test_leaves_another_workflows_publisher_alone
    other = OURS.merge("file" => "nightly.yml")

    assert_equal ["trust list invoice", CREATE, "trust list invoice"], settled([list(other), list(other, OURS)]).last
  end
end
