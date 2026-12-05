# frozen_string_literal: true

module Cutter
  class Version
    include Comparable

    # Semantic Versioning lets a 0.y.z version change anything, so before
    # 1.0.0 each change raises the number one place lower than it would after.
    BEFORE_STABLE = { major: :minor, minor: :patch, patch: :patch }.freeze

    THREE_NUMBERS = /\A\d+\.\d+\.\d+\z/

    def self.read(text) = (parse(text) if THREE_NUMBERS.match?(text))

    def self.parse(text)
      numbers = text.split(".").map { Integer(it, 10) }
      new(numbers.fetch(0), numbers.fetch(1), numbers.fetch(2))
    end

    def initialize(major, minor, patch)
      @major = major
      @minor = minor
      @patch = patch
    end

    # A branch of fixes to one minor version, such as `release/1.0`, whose
    # numbers have no leading zero, as a tag's don't.
    RELEASE_BRANCH = %r{\Arelease/(?:0|[1-9]\d*)\.(?:0|[1-9]\d*)\z}

    FIRST = new(0, 1, 0).freeze
    STABLE = new(1, 0, 0).freeze

    def stable? = @major.positive?

    def release_branch = (line_name if stable? && @patch.positive?)

    def line = Version.new(@major, @minor, 0)

    def line_name = "release/#{@major}.#{@minor}"

    def after(change)
      case stable? ? change : BEFORE_STABLE.fetch(change)
      when :major then Version.new(@major + 1, 0, 0)
      when :minor then Version.new(@major, @minor + 1, 0)
      else Version.new(@major, @minor, @patch + 1)
      end
    end

    def same_major?(other) = @major == other.numbers.first

    def <=>(other) = numbers <=> other.numbers

    def to_s = numbers.join(".")

    protected

    def numbers = [@major, @minor, @patch]
  end
end
