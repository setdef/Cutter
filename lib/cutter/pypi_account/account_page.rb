# frozen_string_literal: true

module Cutter
  module PyPIAccount
    class AccountPage
      def initialize(url, project, publisher)
        @link = "#{url}/manage/account/publishing/"
        @values = { "Project Name" => project, **publisher.labeled }
        @workflow = publisher.workflow
      end

      # @dynamic workflow
      attr_reader :workflow

      def todo = "wait while you open your account's page on PyPI, paste #{@values.size} values, and click Add"

      def steps
        width = @values.keys.map(&:size).max.to_i
        ["Open #{@link}", "Under GitHub, give these values, and click Add:",
         *@values.map { |label, value| "  #{label.ljust(width)}  #{value}" }]
      end
    end
  end
end
