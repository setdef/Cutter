# frozen_string_literal: true

require "cutter/backports"
require "cutter/project"
require "cutter/tagged_lines"
require "cutter/version"
require "support/fake_lines"

class BackportsTestCase < Minitest::Test
  NOW = Time.utc(2026, 12, 4, 12)
  # A tag of each release, up to trunk's 3.1.0, each on a commit of its own.
  TAGS = %w[v0.9.0 v1.0.0 v1.0.4 v1.1.0 v2.0.0 v2.1.0 v2.2.0 v2.2.1 v3.0.0 v3.1.0]
         .to_h { [it, it.delete("v.").ljust(40, "0")] }.freeze

  def initialize(name)
    super
    @tags = TAGS
    @published = {}
    @project = Cutter::Project.new("CHANGELOG.md")
    @released = "3.1.0"
  end

  private

  def lines
    Cutter::TaggedLines.new(FakeLines.new(tags: @tags, published: @published), @project,
                            Cutter::Version.parse(@released))
  end

  def living(policy) = Cutter::Backports.read(policy).living(lines, NOW).map { |line, kinds| [line.branch, kinds] }
end
