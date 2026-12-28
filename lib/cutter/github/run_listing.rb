# frozen_string_literal: true

require "uri"
require_relative "../trigger"

module Cutter
  module GitHub
    class RunListing
      def initialize(connection, repository, workflow)
        @connection = connection
        @path = "#{repository}/actions/workflows/#{URI.encode_uri_component(workflow)}/runs"
      end

      def releasing(**query)
        # GitHub filters by one event at a time. Asking it to, and not leaving
        # runs out of one page of all of them, keeps the runs of other events,
        # such as a fork's pull requests, from pushing these off the page.
        Trigger::EVENTS.flat_map { of_any_event(**query, event: it) }.sort_by { it.fetch("id") }.reverse
      end

      def of_any_event(**query)
        @connection.request("GET", "#{@path}?#{URI.encode_www_form(query)}").json.fetch("workflow_runs")
      end
    end
  end
end
