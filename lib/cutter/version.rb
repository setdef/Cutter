# frozen_string_literal: true

require_relative "prerelease"

module Cutter
  class Version
    include Comparable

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
      # Semantic Versioning lets a prerelease break compatibility, so it is
      # released from trunk alone and moves no `stable`.
      @major.positive? && @prerelease.empty?
    end

    def prerelease? = !@prerelease.empty?

    def whole = /(?<![\d.])#{Regexp.escape(to_s)}(?!\d)/

    def release_branch = (line_name if @prerelease.empty? && @patch.positive?)

    def line = Version.new(@major, @minor, 0)

    def line_name = "release/#{@major}.#{@minor}"

    def next_major = Version.new(@major + 1, 0, 0)

    def next_minor = Version.new(@major, @minor + 1, 0)

    def next_patch = Version.new(@major, @minor, @patch + 1)

    def same_major?(other) = @major == other.numbers.first

    def <=>(other) = precedence <=> other.precedence

    def to_s = "#{numbers.join('.')}#{@prerelease}"

    protected

    def numbers = [@major, @minor, @patch]

    def precedence = [@major, @minor, @patch, @prerelease]
  end
end
