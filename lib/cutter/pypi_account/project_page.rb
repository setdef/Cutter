# frozen_string_literal: true

module Cutter
  module PyPIAccount
    class ProjectPage
      def initialize(url, project, publisher)
        @link = "#{url}/manage/project/#{project}/settings/publishing/?#{publisher.query}"
        @workflow = publisher.workflow
      end

      # @dynamic workflow
      attr_reader :workflow

      def todo = "wait while you open its page on PyPI, with the values filled in, and click Add"

      def steps
        ["Open #{@link}", "Click Add. If the page lists #{@workflow} of this repository already, with the same " \
                          "environment, leave it.",
         "If PyPI finds no such page, the project isn't yours, or your account isn't one of its owners."]
      end
    end
  end
end
