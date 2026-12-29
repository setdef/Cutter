# frozen_string_literal: true

require "test_helper"
require "cutter/build_cop/concerns"
require "cutter/late_report"
require "cutter/build_cop/watch_concerns"
require "cutter/line_concerns"
require "cutter/mainline_concern"
require "cutter/per_push_concern"
require "cutter/release_concerns"
require "cutter/stable_concerns"
require "cutter/tag"

class IssueTitlesTest < Minitest::Test
  # The page that lists every issue, and the headings that issues link to.
  DOCS = File.expand_path("../../docs", __dir__)
  PAGE = File.read(File.join(DOCS, "reference/issues.md"))
  LINK = %r{https://github\.com/setdef/Cutter/blob/trunk/docs/([\w/.-]+\.md)(?:#([\w-]+))?}

  ALL = [
    Cutter::ReleaseConcerns.branch("main", "x"), Cutter::ReleaseConcerns.release(Cutter::Tag.new("v0.4.0"), "x"),
    Cutter::ReleaseConcerns.unpassed("main", "x"),
    Cutter::BuildCop::Concerns.branch("main", ["x"]), Cutter::BuildCop::Concerns.refused("x"),
    Cutter::BuildCop::Concerns.stopped("x"), Cutter::MainlineConcern.of("x"),
    Cutter::StableConcerns.behind("stable", "x"), Cutter::LateReport.concern("## [0.4.0] in `CHANGELOG.md`", []),
    Cutter::BuildCop::WatchConcerns.refused("x"), Cutter::PerPushConcern.of("per-push.yml", "main", "x"),
    *%i[red refused unread app].map { Cutter::LineConcerns.public_send(it, "release/1.0", "x") }
  ].freeze
  # Its title is that of another version, and its links are its own.
  FIRST_STABLE = Cutter::ReleaseConcerns.release(Cutter::Tag.new("v1.0.0"), "x")

  def test_the_page_lists_the_title_of_each_issue
    assert_empty(ALL.map(&:title).uniq.reject { PAGE.include?(it) })
  end

  def test_each_link_leads_to_a_heading_that_is_there
    links = [*ALL, FIRST_STABLE].flat_map { it.body("the run").scan(LINK) }.uniq

    assert_empty(links.reject { |page, anchor| [nil, *IssueTitlesTest.anchors(page)].include?(anchor) })
    refute_empty links
  end

  def self.anchors(page)
    File.read(File.join(DOCS, page)).scan(/^#+ (.+)$/).flatten.map { it.downcase.delete("^a-z0-9 _-").tr(" ", "-") }
  end
end
