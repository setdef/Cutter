# frozen_string_literal: true

require_relative "unready"

module Cutter
  module WinGet
    class Assets
      def initialize(repository, tag, files)
        @repository = repository
        @tag = tag
        @files = files.to_h { [it.name, it] }
      end

      def files = @files.values

      def entry(name) = ["https://github.com/#{@repository}/releases/download/#{@tag}/#{name}", hash_of(name)]

      def own(address)
        # GitHub takes a repository's name in letters of either case.
        address[%r{\Ahttps://github\.com/#{Regexp.escape(@repository)}/releases/download/.+/([^/]+)\z}i, 1] ||
          raise(Unready, "the package installs #{address}, which is no file of a release of #{@repository}")
      end

      private

      def hash_of(name)
        file = @files.fetch(name) { raise Unready, "the release #{@tag} has no file #{name}" }
        file.digest.to_s[/\Asha256:(\h{64})\z/, 1]&.upcase ||
          raise(Unready, "GitHub gives no SHA-256 for #{name} of #{@tag}")
      end
    end
  end
end
