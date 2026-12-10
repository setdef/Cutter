# frozen_string_literal: true

require_relative "prerelease"

module Cutter
  class Version
    include Comparable

    # Semantic Versioning lets a 0.y.z version change anything, so before
    # 1.0.0 each change raises the number one place lower than it would after.
    BEFORE_STABLE = { major: :minor, minor: :patch, patch: :patch }.freeze

    # A number has no leading zero, as Semantic Versioning says.
    CORE = /(?:0|[1-9]\d*)(?:\.(?:0|[1-9]\d*)){2}/

    def self.parse(text)
      core, _, prerelease = text.partition("-")
      numbers = core.split(".").map { Integer(it, 10) }
      new(numbers.fetch(0), numbers.fetch(1), numbers.fetch(2), Prerelease.read(prerelease))
    end

    def initialize(major, minor, patch, prerelease = Prerelease::NONE)
      @major = major
      @minor = minor
      @patch = patch
      @prerelease = prerelease
    end

    # A branch of fixes to one minor version, such as `release/1.0`, whose
    # numbers have no leading zero, as a tag's don't.
    RELEASE_BRANCH = %r{\Arelease/(?:0|[1-9]\d*)\.(?:0|[1-9]\d*)\z}

    FIRST = new(0, 1, 0).freeze
    STABLE = new(1, 0, 0).freeze

    def stable?
      # A prerelease of 1.0.0 or later promises no stable interface, so it is
      # released from trunk alone and moves no `stable`.
      @major.positive? && @prerelease.empty?
    end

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

    def <=>(other) = precedence <=> other.precedence

    def to_s = "#{numbers.join('.')}#{@prerelease}"

    protected

    def numbers = [@major, @minor, @patch]

    def precedence = [@major, @minor, @patch, @prerelease]
  end
end
