# frozen_string_literal: true

require_relative "../tag"
require_relative "../tag_prefix"
require_relative "package_proposal"
require_relative "printable"
require_relative "../prose"
require_relative "report"
require_relative "sole_layout"

module Cutter
  module CommandLine
    class Survey
      # A tag's prefix, before a version as Cutter's tags give it.
      PREFIXED = /\A(?<prefix>.+)#{Tag::VERSION}/

      def initialize(files, tags)
        # A path git gives in bytes that aren't UTF-8 can't be a setting.
        @changelogs = files.select { it.valid_encoding? && File.basename(it) == SoleLayout::CHANGELOG }
        @prefixes = tags.filter_map { PREFIXED.match(it)&.[](:prefix) }.uniq.reject { TagPrefix.new(it).problem }
      end

      def plain? = @changelogs.size <= 1 && @prefixes.empty?

      def sole
        changelog = @changelogs.one? ? @changelogs.first : (SoleLayout::CHANGELOG if root_or_none?)
        SoleLayout.new(changelog) if changelog
      end

      def choices = [sole, PackageProposal.new(@changelogs, @prefixes).layout].compact

      def changelogs = @changelogs.map { "  #{Printable.name(it)}\n" }.join

      def described
        tags = ", and tags with the #{@prefixes.one? ? 'prefix' : 'prefixes'} #{Prose.list(@prefixes)}" if
          @prefixes.any?
        "the repository has #{Report.count(@changelogs.size, 'changelog')}#{tags}"
      end

      private

      def root_or_none? = @changelogs.empty? || @changelogs.include?(SoleLayout::CHANGELOG)
    end
  end
end
