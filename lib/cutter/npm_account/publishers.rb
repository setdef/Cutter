# frozen_string_literal: true

module Cutter
  module NpmAccount
    class Publishers
      def initialize(account, workflow, list)
        @account = account
        @workflow = workflow
        @list = list
        @renewed = []
      end

      def renewed?(package) = @renewed.include?(package)

      def settle(package)
        own = @list.read(package)
        # npm forgets a publisher that published nothing within 2 days, and
        # its list doesn't say so. One that a version came from stays.
        own.problem || (renewed(package, own.ids) unless @list.kept?(package, own))
      end

      private

      def renewed(package, ids)
        @renewed << package
        # npm lets nobody change a publisher. Another one starts its 2 days.
        problem(ids.map { ["revoke", package, "--id", it] }) ||
          problem([["github", package, *@workflow.options, "--allow-publish", "--yes"]]) || @list.read(package).fault
      end

      def problem(requests) = requests.lazy.filter_map { @account.ask("trust", *it).problem }.first
    end
  end
end
