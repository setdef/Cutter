# frozen_string_literal: true

module Cutter
  class Prerelease
    include Comparable

    # An identifier is digits with no leading zero, or holds a letter or a
    # hyphen, as Semantic Versioning 2.0.0's section 9 says. Digits before
    # the first letter or hyphen are matched apart, so that a name that
    # fails to match backtracks no more than its length.
    IDENTIFIER = /0|[1-9]\d*|\d*[A-Za-z-][0-9A-Za-z-]*/
    FORM = /(?:#{IDENTIFIER})(?:\.(?:#{IDENTIFIER}))*/

    def self.read(text) = new(text.to_s.split("."))

    def initialize(identifiers)
      @identifiers = identifiers
    end

    NONE = new([]).freeze

    def empty? = @identifiers.empty?

    def <=>(other) = rank <=> other.rank

    def built(number)
      return Prerelease.new([number.to_s]) if empty?

      # After a prerelease part, the number joins its last identifier with a
      # hyphen, which Semantic Versioning compares as text, so ten digits
      # keep the order of the numbers.
      *others, last = @identifiers
      Prerelease.new([*others, format("%<last>s-%<number>010d", last:, number:)])
    end

    def to_s = empty? ? "" : "-#{@identifiers.join('.')}"

    protected

    def rank
      # Gem::Version can't stand in: it ranks 1.0.0-1 above 1.0.0-alpha, and
      # 1.0.0-alpha.beta below 1.0.0-alpha, where Semantic Versioning ranks
      # each the other way. A version without a prerelease part ranks above
      # each with one, and digits alone compare as a number.
      empty? ? [1] : [0, *@identifiers.map { identifier_rank(it) }]
    end

    private

    def identifier_rank(identifier) = /\A\d+\z/.match?(identifier) ? [0, Integer(identifier, 10)] : [1, identifier]
  end
end
