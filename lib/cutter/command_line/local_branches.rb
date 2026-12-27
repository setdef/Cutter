# frozen_string_literal: true

module Cutter
  module CommandLine
    class LocalBranches
      ORIGIN = "refs/remotes/origin/"
      OWN = "refs/heads/"

      def initialize(git)
        @git = git
      end

      def names
        # The clone's own branches may be ones nobody else has, so they count
        # only where there is no origin.
        origin = under(ORIGIN) - ["HEAD"]
        origin.empty? ? under(OWN) : origin
      end

      def default
        out, found, = @git.try(["symbolic-ref", "--quiet", "#{ORIGIN}HEAD"])
        out.chomp.delete_prefix(ORIGIN) if found
      end

      private

      def under(folder)
        @git.run(["for-each-ref", "--format=%(refname)", folder]).lines(chomp: true).map { it.delete_prefix(folder) }
      end
    end
  end
end
