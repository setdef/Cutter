# frozen_string_literal: true

require "cutter/changelog"
require "cutter/recorded_changelog"
require "cutter/release_record"
require "cutter/tag"

class RecordTestCase < Minitest::Test
  # What the tagged commit listed, every entry of it new.
  Listed = Data.define(:listed) do
    def changes = listed
  end

  TAGGED = <<~MARKDOWN
    ## [Unreleased]

    ### Added

    - `invoice export` writes a CSV file.

    ### Changed

    - **Breaking:** `invoice total` rounds to cents, where it kept every digit before.
  MARKDOWN

  # The dated section of v0.4.0, as the record commit writes it.
  SECTION = <<~MARKDOWN
    ## [0.4.0] - 2026-11-27

    ### Added

    - `invoice export` writes a CSV file.

    ### Changed

    - **Breaking:** `invoice total` rounds to cents, where it kept every digit before.
  MARKDOWN

  RELEASED = <<~MARKDOWN
    ## [0.3.2] - 2026-11-02

    ### Fixed

    - `invoice void` no longer fails on an invoice with no lines.
  MARKDOWN

  UNRELEASED_LINK = "[Unreleased]: https://github.com/acme/invoice/compare/v0.4.0...HEAD"
  RELEASE_LINK = "[0.4.0]: https://github.com/acme/invoice/releases/tag/v0.4.0"

  def initialize(name)
    super
    @tagged = TAGGED
  end

  private

  def tagged(markdown) = @tagged = markdown

  def record
    # Published at ten past one in the morning in UTC+05:00, which is the
    # evening before in UTC.
    Cutter::ReleaseRecord.new(tag: Cutter::Tag.new("v0.4.0"), date: Time.new(2026, 11, 28, 1, 10, 0, "+05:00"),
                              news:, repository_url: "https://github.com/acme/invoice")
  end

  def news = Listed.new(Cutter::Changelog.new(@tagged).changes)

  def recorded(markdown) = Cutter::RecordedChangelog.new(markdown, record)
end
